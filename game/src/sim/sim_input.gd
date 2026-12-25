class_name SimInput
extends RefCounted
## Turns held controls into presses, a buffer and stick flicks for one fighter.
## A press stays pending for `buffer` frames, or for as long as the button is held, until an action uses it.

enum {ATTACK, SPECIAL, JUMP, SHIELD, GRAB, TAUNT, CSTICK, COUNT}
const NONE := 9999

var cur := InputFrame.new()
var stick := Vector2.ZERO
var held := PackedByteArray()
var age := PackedInt32Array()         # frames since the pending press, -1 = nothing pending
var dir := PackedVector2Array()       # stick at the press (for CSTICK: the c-stick)
var pressed := PackedByteArray()      # pressed on this very tick
var flick_x := 0                      # direction of the last flick
var flick_y := 0
var flick_x_age := NONE
var flick_y_age := NONE
var tap_x_age := NONE          # the same two clocks, but starting a dash or a drop does not use them up: heavy or tilt is decided with these
var tap_y_age := NONE
var shield_age := NONE                # since the last shield press, used or not (for tech)
var attack_since := NONE              # since the last press, used or not (for the ultimate)
var special_since := NONE
var tech_lock := 0
var mash := 0                         # new presses and flicks on this tick
var stick_flick := false              # a new push of the stick in any direction (for SDI)

var _side_x := 0                      # side the stick is on, and for how long
var _side_y := 0
var _calm_x := 0
var _calm_y := 0
var _armed_x := true
var _armed_y := true
var _last_push := Vector2.ZERO

func _init() -> void:
	held.resize(COUNT); pressed.resize(COUNT); age.resize(COUNT); dir.resize(COUNT)
	age.fill(-1)

## frozen: the fighter is in a freeze. Flicks then keep their age, so that a fast fall or a platform drop during it still counts.
func update(inp: InputFrame, r: SimRules, frozen := false) -> void:
	cur = inp
	stick = inp.stick.limit_length(1.0) if is_finite(inp.stick.x) and is_finite(inp.stick.y) else Vector2.ZERO
	mash = 0
	_button(ATTACK, inp.attack, r); _button(SPECIAL, inp.special, r); _button(JUMP, inp.jump, r)
	_button(SHIELD, inp.shield, r); _button(GRAB, inp.grab, r); _button(TAUNT, inp.taunt, r)
	_button(CSTICK, inp.cstick.length() > (0.35 if held[CSTICK] else 0.55), r)
	if pressed[CSTICK]: dir[CSTICK] = inp.cstick
	shield_age = 0 if pressed[SHIELD] else mini(shield_age + 1, NONE)
	attack_since = 0 if pressed[ATTACK] else mini(attack_since + 1, NONE)
	special_since = 0 if pressed[SPECIAL] else mini(special_since + 1, NONE)
	if tech_lock > 0: tech_lock -= 1
	_flicks(r, frozen)

func _button(b: int, now: bool, r: SimRules) -> void:
	pressed[b] = 1 if now and not held[b] else 0
	if pressed[b]:
		age[b] = 0; dir[b] = stick; mash += 1
	elif age[b] >= 0:
		age[b] += 1
		if age[b] <= 2 and b != CSTICK and dir[b].length() < r.stick_dead: dir[b] = stick   # the stick may come a little late
		if age[b] > r.buffer and not now: age[b] = -1
	held[b] = 1 if now else 0

## A flick is a quick push from the middle to the edge of the stick, or straight from one side to the other.
func _flicks(r: SimRules, frozen: bool) -> void:
	if not frozen:
		flick_x_age = mini(flick_x_age + 1, NONE); flick_y_age = mini(flick_y_age + 1, NONE)
		tap_x_age = mini(tap_x_age + 1, NONE); tap_y_age = mini(tap_y_age + 1, NONE)
	var sx := 0 if absf(stick.x) < 0.3 else int(signf(stick.x)); var sy := 0 if absf(stick.y) < 0.3 else int(signf(stick.y))
	if sx != _side_x: _side_x = sx; _calm_x = 0; _armed_x = true
	if sy != _side_y: _side_y = sy; _calm_y = 0; _armed_y = true
	_calm_x += 1; _calm_y += 1
	if absf(stick.x) >= r.dash_stick and _armed_x:
		_armed_x = false
		if _calm_x <= r.flick_frames: flick_x = sx; flick_x_age = 0; tap_x_age = 0; mash += 1
	if absf(stick.y) >= 0.7 and _armed_y:
		_armed_y = false
		if _calm_y <= r.flick_frames: flick_y = sy; flick_y_age = 0; tap_y_age = 0; mash += 1
	stick_flick = false
	if stick.length() < 0.35: _last_push = Vector2.ZERO
	elif stick.length() >= 0.7 and (_last_push == Vector2.ZERO or absf(_last_push.angle_to(stick)) > 0.7): _last_push = stick; stick_flick = true

func pending(b: int) -> bool: return age[b] >= 0
## Pending and pressed within the buffer. A long hold does not count.
func fresh(b: int, r: SimRules) -> bool: return age[b] >= 0 and age[b] <= r.buffer
## Use a press. Older presses are forgotten: the newest input wins. A press of the same tick stays (jump and attack together).
func use(b: int) -> void:
	var a := age[b]
	for i in COUNT:
		if age[i] > a: age[i] = -1
	age[b] = -1
func clear() -> void: age.fill(-1)

## Pending press, newest first, out of the given buttons. Earlier in the list wins a tie. -1 = none.
func newest(buttons: Array, but_a := -1, but_b := -1) -> int:
	var best := -1
	for b: int in buttons:
		if b == but_a or b == but_b: continue
		if age[b] >= 0 and (best < 0 or age[b] < age[best]): best = b
	return best

## Attack and special pressed together.
func both_pressed(r: SimRules) -> bool:
	return maxi(attack_since, special_since) <= r.ultimate_press_window

## A flick (axis 0 = x, 1 = y) that belongs to the press of button b: at most `window` frames before it or two after it.
func flick_with(b: int, axis: int, side: int, window: int) -> bool:
	var f := flick_x if axis == 0 else flick_y; var t := (tap_x_age if axis == 0 else tap_y_age) - age[b]
	return f == side and t <= window and t >= -2

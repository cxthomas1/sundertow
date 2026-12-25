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
var shield_age := NONE                # since the last shield press, used or not (for tech)
var tech_lock := 0
var mash := 0                         # new presses and flicks on this tick
var stick_flick := false              # a new push of the stick in any direction (for SDI)

var _calm_x := 0                      # frames since the stick axis was near the middle
var _calm_y := 0
var _armed_x := true
var _armed_y := true
var _last_push := Vector2.ZERO

func _init() -> void:
	held.resize(COUNT); pressed.resize(COUNT); age.resize(COUNT); dir.resize(COUNT)
	age.fill(-1)

func update(inp: InputFrame, r: SimRules) -> void:
	cur = inp
	stick = inp.stick.limit_length(1.0) if is_finite(inp.stick.x) and is_finite(inp.stick.y) else Vector2.ZERO
	mash = 0
	_button(ATTACK, inp.attack, r); _button(SPECIAL, inp.special, r); _button(JUMP, inp.jump, r)
	_button(SHIELD, inp.shield, r); _button(GRAB, inp.grab, r); _button(TAUNT, inp.taunt, r)
	_button(CSTICK, inp.cstick.length() > (0.35 if held[CSTICK] else 0.55), r)
	if pressed[CSTICK]: dir[CSTICK] = inp.cstick
	shield_age = 0 if pressed[SHIELD] else mini(shield_age + 1, NONE)
	if tech_lock > 0: tech_lock -= 1
	_flicks(r)

func _button(b: int, now: bool, r: SimRules) -> void:
	pressed[b] = 1 if now and not held[b] else 0
	if pressed[b]:
		age[b] = 0; dir[b] = stick; mash += 1
	elif age[b] >= 0:
		age[b] += 1
		if age[b] <= 2 and b != CSTICK and dir[b].length() < r.stick_dead: dir[b] = stick   # the stick may come a little late
		if age[b] > r.buffer and not now: age[b] = -1
	held[b] = 1 if now else 0

## A flick is a quick push from the middle to the edge of the stick.
func _flicks(r: SimRules) -> void:
	flick_x_age = mini(flick_x_age + 1, NONE); flick_y_age = mini(flick_y_age + 1, NONE)
	var ax := absf(stick.x); var ay := absf(stick.y)
	if ax < 0.3 or (flick_x != 0 and signf(stick.x) == -flick_x): _calm_x = 0; _armed_x = true
	if ay < 0.3 or (flick_y != 0 and signf(stick.y) == -flick_y): _calm_y = 0; _armed_y = true
	if ax >= 0.3: _calm_x += 1
	if ay >= 0.3: _calm_y += 1
	if ax >= r.dash_stick and _armed_x:
		_armed_x = false
		if _calm_x <= r.flick_frames: flick_x = signi(int(signf(stick.x))); flick_x_age = 0; mash += 1
	if ay >= 0.7 and _armed_y:
		_armed_y = false
		if _calm_y <= r.flick_frames: flick_y = signi(int(signf(stick.y))); flick_y_age = 0; mash += 1
	if ax < 0.3: flick_x = 0 if flick_x_age > 12 else flick_x
	if ay < 0.3: flick_y = 0 if flick_y_age > 12 else flick_y
	stick_flick = false
	if stick.length() < 0.35: _last_push = Vector2.ZERO
	elif stick.length() >= 0.7 and (_last_push == Vector2.ZERO or absf(_last_push.angle_to(stick)) > 0.7): _last_push = stick; stick_flick = true

func pending(b: int) -> bool: return age[b] >= 0
## Use a press. Older presses are forgotten: the newest input wins.
func use(b: int) -> void:
	var a := age[b]
	for i in COUNT:
		if age[i] >= a: age[i] = -1
	age[b] = -1
func clear() -> void: age.fill(-1)

## Pending press, newest first, out of the given buttons. -1 = none.
func newest(buttons: Array) -> int:
	var best := -1
	for b: int in buttons:
		if age[b] >= 0 and (best < 0 or age[b] < age[best]): best = b
	return best

## Attack and special pressed together.
func both_pressed(r: SimRules) -> bool:
	return age[ATTACK] >= 0 and age[SPECIAL] >= 0 and absi(age[ATTACK] - age[SPECIAL]) <= r.ultimate_press_window

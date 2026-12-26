class_name DeviceInput
extends RefCounted
## One player's controls: the keyboard, a half of it, a gamepad or the touch controls of the web page. poll() is called once per 60 Hz tick and returns an InputFrame.
## Short taps between two ticks are kept through feed(), so no press is ever lost.
## A map is {action: [codes]}: physical key codes, or pad buttons with TRIGGER_L and TRIGGER_R for the two triggers. Players can change it: see rebind().

const ACTIONS := ["attack", "special", "jump", "shield", "grab", "taunt"]
const TRIGGER_L := 100                   # made-up button numbers for the triggers, which Godot reports as axes
const TRIGGER_R := 101
## "solo" is for one person with the whole keyboard: left hand moves, right hand acts. The halves are for two.
const KB := {
	"solo": {"left": [KEY_A], "right": [KEY_D], "up": [KEY_W], "down": [KEY_S], "attack": [KEY_J], "special": [KEY_K], "jump": [KEY_SPACE], "shield": [KEY_L], "grab": [KEY_O], "taunt": [KEY_U], "heavy": [KEY_I], "soft": [KEY_SHIFT, KEY_Q]},
	"kb1": {"left": [KEY_A], "right": [KEY_D], "up": [KEY_W], "down": [KEY_S], "attack": [KEY_F], "special": [KEY_G], "jump": [KEY_SPACE], "shield": [KEY_H], "grab": [KEY_T], "taunt": [KEY_R], "heavy": [KEY_V], "soft": [KEY_Q, KEY_SHIFT]},
	"kb2": {"left": [KEY_LEFT], "right": [KEY_RIGHT], "up": [KEY_UP], "down": [KEY_DOWN], "attack": [KEY_KP_1, KEY_COMMA], "special": [KEY_KP_2, KEY_PERIOD], "jump": [KEY_KP_0, KEY_M], "shield": [KEY_KP_3, KEY_SLASH], "grab": [KEY_KP_6, KEY_SEMICOLON], "taunt": [KEY_KP_5, KEY_APOSTROPHE], "heavy": [KEY_KP_ENTER, KEY_ENTER], "soft": [KEY_KP_ADD, KEY_N]}}
const PAD := {"attack": [JOY_BUTTON_A], "special": [JOY_BUTTON_B], "jump": [JOY_BUTTON_X, JOY_BUTTON_Y], "grab": [JOY_BUTTON_RIGHT_SHOULDER], "shield": [JOY_BUTTON_LEFT_SHOULDER, TRIGGER_L, TRIGGER_R], "taunt": [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]}
const DEAD := 0.24

# What the players have set (GameSettings.apply), the same for every device.
static var tap_jump := false             # a quick push up jumps, too
static var dead := DEAD                  # how far a stick may lean before it counts
static var touch_swipe := true           # touch screen: a heavy is a swipe on ATTACK or a long press. false = it has a button of its own
static var dir_attack := 0               # attack plus direction: 0 by feel, 1 always a tilt, 2 a heavy with every full push

var device := "kb1"          # "solo", "kb1", "kb2", "touch" or "pad0".."pad7"
var pad := -1
var map := {}
var _latch := {}
static var touch: Object = null      # the touch controls of the web page (app/web_link.gd), only for player 1
const SOFT := 0.55           # how far the "soft" key lets a keyboard direction go: walk, tilts, slow air drift

func _init(dev := "kb1", own_map := {}) -> void:
	device = dev
	if dev.begins_with("pad"): pad = int(dev.substr(3))
	map = own_map.duplicate(true) if not own_map.is_empty() else default_map(dev)

## Esc and Start always pause and go back. No action can sit on them.
static func reserved(dev: String, code: int) -> bool: return code == (int(JOY_BUTTON_START) if dev.begins_with("pad") else int(KEY_ESCAPE))
static func default_map(dev: String) -> Dictionary: return (PAD if dev.begins_with("pad") else KB["solo" if dev == "touch" else dev]).duplicate(true)
## The actions a player can put on another button, in the order they are shown.
static func actions_of(dev: String) -> Array: return ["attack", "special", "jump", "shield", "grab", "taunt"] if dev.begins_with("pad") else ["left", "right", "up", "down", "attack", "special", "jump", "shield", "grab", "taunt", "heavy", "soft"]

## Put one action on one button. If the same device already uses that button for something else, the two change places, so no action is ever lost. Changes the map, returns it.
static func rebind(m: Dictionary, action: String, code: int) -> Dictionary:
	var old: Array = m.get(action, []); var give := old.filter(func(c: int) -> bool: return c != code)
	for a: String in m:
		if a == action or not (code in m[a]): continue
		var rest: Array = m[a].filter(func(c: int) -> bool: return c != code); m[a] = rest if not rest.is_empty() else give.slice(0, 1)
	m[action] = [code]; return m

## A map from a file, made safe: unknown actions and nonsense out, missing ones back to the default.
static func clean_map(dev: String, d: Variant) -> Dictionary:
	var m := default_map(dev)
	if not d is Dictionary: return m
	for a: String in m:
		var l: Variant = (d as Dictionary).get(a); var ok: Array = []
		if not l is Array: continue
		for c: Variant in l:
			if (c is float or c is int) and is_finite(float(c)) and int(c) >= 0 and not reserved(dev, int(c)) and ok.size() < 4: ok.append(int(c))
		if not ok.is_empty(): m[a] = ok
	return m

## The button a raw event presses, or -1.
static func code_of(e: InputEvent) -> int:
	if e is InputEventKey: return (e as InputEventKey).physical_keycode if (e as InputEventKey).physical_keycode != 0 else (e as InputEventKey).keycode
	if e is InputEventJoypadButton: return (e as InputEventJoypadButton).button_index
	if e is InputEventJoypadMotion and (e as InputEventJoypadMotion).axis_value > 0.5: return {JOY_AXIS_TRIGGER_LEFT: TRIGGER_L, JOY_AXIS_TRIGGER_RIGHT: TRIGGER_R}.get((e as InputEventJoypadMotion).axis, -1)
	return -1

## Give every raw event to every device: remembers taps shorter than one tick.
func feed(e: InputEvent) -> void:
	if e is InputEventKey and pad < 0 and e.pressed and not e.echo:
		for a in map:
			if code_of(e) in map[a]: _latch[a] = true
	elif e is InputEventJoypadButton and e.device == pad and e.pressed:
		for a in map:
			if (e as InputEventJoypadButton).button_index in map[a]: _latch[a] = true

func _down(a: String) -> bool:
	if _latch.erase(a): return true
	for k: int in map.get(a, []):
		if pad >= 0:
			if k >= TRIGGER_L:
				if Input.get_joy_axis(pad, JOY_AXIS_TRIGGER_LEFT if k == TRIGGER_L else JOY_AXIS_TRIGGER_RIGHT) > 0.35: return true
			elif Input.is_joy_button_pressed(pad, k as JoyButton): return true
		elif Input.is_physical_key_pressed(k as Key): return true
	return false

func poll() -> InputFrame:
	var f := InputFrame.new()
	for a in ACTIONS: f.set(a, _down(a))
	if pad >= 0: f.stick = _stick(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y); f.cstick = _stick(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y)
	else:
		f.stick = Vector2(float(_down("right")) - float(_down("left")), float(_down("up")) - float(_down("down")))
		if _down("soft"): f.stick *= SOFT
		if _down("heavy"): # direction + heavy key = the heavy stick
			f.cstick = f.stick if f.stick != Vector2.ZERO else Vector2(0.01, 0.0); f.cstick = f.cstick if absf(f.cstick.x) > 0.5 or absf(f.cstick.y) > 0.5 else Vector2(_face, 0.0); f.stick = Vector2.ZERO
		if absf(f.stick.x) > 0.1: _face = signf(f.stick.x)
	if touch != null and device in ["touch", "solo", "kb1"]: touch.merge(f)
	if tap_jump: _up_jumps(f)
	if dir_attack > 0: _always(f)
	return f
## "Attack plus direction" as the player has set it. The simulation only sees a stick: 1 = the direction goes no further than a walk while the attack starts (a tilt), 2 = with a full push, quick or held, the attack goes to the heavy stick (a light push is still a tilt).
## Left alone: the attack without a direction, the dash attack (sideways, held since RUN frames), shield + attack (grab), attack + special (ultimate), and in 2 the key for tilts.
const RUN := 9
var _since := 99; var _attack := false; var _turned := Vector2.ZERO; var _side := 0       # ticks since the attack was pressed; heavy direction of the attack that is held; ticks the stick is held to one side
func _always(f: InputFrame) -> void:
	_side = _side + 1 if absf(f.stick.x) > SOFT else 0; var d := f.stick; var new := f.attack and not _attack; _attack = f.attack; _since = 0 if new else mini(_since + 1, 99)
	if not f.attack: _turned = Vector2.ZERO
	if dir_attack == 1:
		if _since < 3 and not (_side >= RUN and absf(d.x) >= absf(d.y)): f.stick = d.limit_length(SOFT)
		return
	if new and maxf(absf(d.x), absf(d.y)) > SOFT + 0.05 and not (f.special or f.shield or f.grab) and not (_side >= RUN and absf(d.x) >= absf(d.y)): _turned = Vector2(signf(d.x), 0.0) if absf(d.x) >= absf(d.y) else Vector2(0.0, signf(d.y))
	if _turned != Vector2.ZERO and not f.special: f.attack = false; f.cstick = _turned
var _face := 1.0
var _low := 0; var _upped := false       # ticks since the stick was last low; the jump of a push up is held as long as the stick
func _up_jumps(f: InputFrame) -> void:
	_low = 0 if f.stick.y < 0.3 else _low + 1
	if f.stick.y < 0.5: _upped = false
	elif f.stick.y >= 0.7 and _low <= 3 and not (f.attack or f.special or f.cstick != Vector2.ZERO): _upped = true
	if _upped: f.jump = true

func _stick(ax: int, ay: int) -> Vector2:
	var v := Vector2(Input.get_joy_axis(pad, ax), -Input.get_joy_axis(pad, ay)); var l := v.length()
	if l < dead: return Vector2.ZERO
	return v / l * minf(1.0, (l - dead) / (0.92 - dead))

func label() -> String: return label_of(device)
static func label_of(dev: String) -> String: return {"solo": "KEYBOARD", "kb1": "KEYBOARD LEFT", "kb2": "KEYBOARD RIGHT", "kb": "KEYBOARD", "touch": "TOUCH"}.get(dev, "GAMEPAD %d" % (int(dev.substr(3)) + 1))

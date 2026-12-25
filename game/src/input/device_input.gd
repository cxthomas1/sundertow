class_name DeviceInput
extends RefCounted
## One player's controls: a half of the keyboard or a gamepad. poll() is called once per 60 Hz tick and returns an InputFrame.
## Short taps between two ticks are kept through feed(), so no press is ever lost.
## A map is {action: [codes]}: physical key codes, or pad buttons with TRIGGER_L and TRIGGER_R for the two triggers. Players can change it: see rebind().

const ACTIONS := ["attack", "special", "jump", "shield", "grab", "taunt"]
const TRIGGER_L := 100                   # made-up button numbers for the triggers, which Godot reports as axes
const TRIGGER_R := 101
const KB := {
	"kb1": {"left": [KEY_A], "right": [KEY_D], "up": [KEY_W], "down": [KEY_S], "attack": [KEY_F], "special": [KEY_G], "jump": [KEY_SPACE], "shield": [KEY_H], "grab": [KEY_T], "taunt": [KEY_R], "heavy": [KEY_V], "soft": [KEY_Q, KEY_SHIFT]},
	"kb2": {"left": [KEY_LEFT], "right": [KEY_RIGHT], "up": [KEY_UP], "down": [KEY_DOWN], "attack": [KEY_KP_1, KEY_COMMA], "special": [KEY_KP_2, KEY_PERIOD], "jump": [KEY_KP_0, KEY_M], "shield": [KEY_KP_3, KEY_SLASH], "grab": [KEY_KP_6, KEY_SEMICOLON], "taunt": [KEY_KP_5, KEY_APOSTROPHE], "heavy": [KEY_KP_ENTER, KEY_ENTER], "soft": [KEY_KP_ADD, KEY_N]}}
const PAD := {"attack": [JOY_BUTTON_A], "special": [JOY_BUTTON_B], "jump": [JOY_BUTTON_X, JOY_BUTTON_Y], "grab": [JOY_BUTTON_RIGHT_SHOULDER], "shield": [JOY_BUTTON_LEFT_SHOULDER, TRIGGER_L, TRIGGER_R], "taunt": [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]}
const DEAD := 0.24

var device := "kb1"          # "kb1", "kb2" or "pad0".."pad7"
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
static func default_map(dev: String) -> Dictionary: return (PAD if dev.begins_with("pad") else KB[dev]).duplicate(true)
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
	if touch != null and device == "kb1": touch.merge(f)
	return f
var _face := 1.0

func _stick(ax: int, ay: int) -> Vector2:
	var v := Vector2(Input.get_joy_axis(pad, ax), -Input.get_joy_axis(pad, ay)); var l := v.length()
	if l < DEAD: return Vector2.ZERO
	return v / l * minf(1.0, (l - DEAD) / (0.92 - DEAD))

func label() -> String: return label_of(device)
static func label_of(dev: String) -> String: return {"kb1": "KEYBOARD LEFT", "kb2": "KEYBOARD RIGHT", "kb": "KEYBOARD"}.get(dev, "GAMEPAD %d" % (int(dev.substr(3)) + 1))

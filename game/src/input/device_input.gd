class_name DeviceInput
extends RefCounted
## One player's controls: a half of the keyboard or a gamepad. poll() is called once per 60 Hz tick and returns an InputFrame.
## Short taps between two ticks are kept through feed(), so no press is ever lost.

const ACTIONS := ["attack", "special", "jump", "shield", "grab", "taunt"]
const KB := {
	"kb1": {"left": [KEY_A], "right": [KEY_D], "up": [KEY_W], "down": [KEY_S], "attack": [KEY_F], "special": [KEY_G], "jump": [KEY_SPACE], "shield": [KEY_H], "grab": [KEY_T], "taunt": [KEY_R], "smash": [KEY_V]},
	"kb2": {"left": [KEY_LEFT], "right": [KEY_RIGHT], "up": [KEY_UP], "down": [KEY_DOWN], "attack": [KEY_KP_1, KEY_COMMA], "special": [KEY_KP_2, KEY_PERIOD], "jump": [KEY_KP_0, KEY_SHIFT], "shield": [KEY_KP_3, KEY_SLASH], "grab": [KEY_KP_6, KEY_SEMICOLON], "taunt": [KEY_KP_5, KEY_APOSTROPHE], "smash": [KEY_KP_ENTER, KEY_ENTER]}}
const PAD := {"attack": [JOY_BUTTON_A], "special": [JOY_BUTTON_B], "jump": [JOY_BUTTON_X, JOY_BUTTON_Y], "grab": [JOY_BUTTON_RIGHT_SHOULDER], "shield": [JOY_BUTTON_LEFT_SHOULDER], "taunt": [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]}
const DEAD := 0.24

var device := "kb1"          # "kb1", "kb2" or "pad0".."pad7"
var pad := -1
var map := {}
var _latch := {}
var _held_ticks := {}        # keyboard direction -> ticks held, turns a key into walk or run
var walk_key_held := false

func _init(dev := "kb1") -> void:
	device = dev
	if dev.begins_with("pad"): pad = int(dev.substr(3)); map = PAD.duplicate(true)
	else: map = KB[dev].duplicate(true)

## Give every raw event to every device: remembers taps shorter than one tick.
func feed(e: InputEvent) -> void:
	if e is InputEventKey and pad < 0 and e.pressed and not e.echo:
		for a in map: if (e as InputEventKey).physical_keycode in map[a]: _latch[a] = true
	elif e is InputEventJoypadButton and e.device == pad and e.pressed:
		for a in map: if (e as InputEventJoypadButton).button_index in map[a]: _latch[a] = true

func _down(a: String) -> bool:
	if _latch.erase(a): return true
	for k in map.get(a, []):
		if pad >= 0: if Input.is_joy_button_pressed(pad, k): return true
		else: continue
		elif Input.is_physical_key_pressed(k): return true
	return false

func poll() -> InputFrame:
	var f := InputFrame.new()
	for a in ACTIONS: f.set(a, _down(a))
	if pad >= 0:
		f.stick = _stick(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y); f.cstick = _stick(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y)
		if Input.get_joy_axis(pad, JOY_AXIS_TRIGGER_LEFT) > 0.35 or Input.get_joy_axis(pad, JOY_AXIS_TRIGGER_RIGHT) > 0.35: f.shield = true
	else:
		f.stick = Vector2(float(_down("right")) - float(_down("left")), float(_down("up")) - float(_down("down")))
		if _down("smash"): # direction + smash key = the smash stick
			f.cstick = f.stick if f.stick != Vector2.ZERO else Vector2(0.01, 0.0); f.cstick = f.cstick if absf(f.cstick.x) > 0.5 or absf(f.cstick.y) > 0.5 else Vector2(_face, 0.0); f.stick = Vector2.ZERO
		if absf(f.stick.x) > 0.1: _face = signf(f.stick.x)
	return f
var _face := 1.0

func _stick(ax: int, ay: int) -> Vector2:
	var v := Vector2(Input.get_joy_axis(pad, ax), -Input.get_joy_axis(pad, ay)); var l := v.length()
	if l < DEAD: return Vector2.ZERO
	return v / l * minf(1.0, (l - DEAD) / (0.92 - DEAD))

func label() -> String: return {"kb1": "KEYBOARD LEFT", "kb2": "KEYBOARD RIGHT"}.get(device, "GAMEPAD %d" % (pad + 1))

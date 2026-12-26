class_name MenuInput
extends RefCounted
## Turns raw events of every device into menu presses: {act, dev, again}. act: up down left right ok back start prev next any.
## dev: "solo" (the keyboard of one person), "kb1", "kb2" (its halves), "kb" (keys that belong to nobody, such as Enter), "pad0".., "touch" or "mouse". again = repeated by holding.
## As long as nobody shares the keyboard (split), the keys of its left half and those of the one-person layout both belong to "solo".
## Enter and Esc, and on a pad the lower and right face button, always work, whatever a player has changed. Nobody can lock himself out.

const FIRST := 18; const NEXT := 5       # ticks until a held direction repeats, and between repeats
const FIXED := {KEY_ENTER: "ok", KEY_KP_ENTER: "ok", KEY_SPACE: "ok", KEY_ESCAPE: "back", KEY_BACKSPACE: "back", KEY_LEFT: "left", KEY_RIGHT: "right", KEY_UP: "up", KEY_DOWN: "down", KEY_PAGEUP: "prev", KEY_PAGEDOWN: "next", KEY_Q: "prev", KEY_E: "next", KEY_TAB: "next"}
const PAD := {JOY_BUTTON_A: "ok", JOY_BUTTON_B: "back", JOY_BUTTON_START: "start", JOY_BUTTON_DPAD_UP: "up", JOY_BUTTON_DPAD_DOWN: "down", JOY_BUTTON_DPAD_LEFT: "left", JOY_BUTTON_DPAD_RIGHT: "right", JOY_BUTTON_LEFT_SHOULDER: "prev", JOY_BUTTON_RIGHT_SHOULDER: "next"}
const DIRS := ["up", "down", "left", "right"]

var settings: GameSettings
var split := false                       # two people at one keyboard. Set by the fighter select
var _held := {}                          # "dev/act/code" -> ticks
var _stick := {}                         # pad -> direction word or ""
var _axis := {}                          # pad -> Vector2

func _init(s: GameSettings) -> void: settings = s

static func is_press(e: InputEvent) -> bool: return (e is InputEventKey and e.pressed and not e.echo) or (e is InputEventJoypadButton and e.pressed) or (e is InputEventMouseButton and e.pressed and e.button_index <= 3)

func feed(e: InputEvent) -> Array:
	var out := []
	if e is InputEventKey:
		if e.echo: return out
		var c := DeviceInput.code_of(e); var hit := ["", ""]
		for dev: String in (["kb1", "kb2"] if split else ["solo", "kb1", "kb2"]):
			var m := settings.get_map(dev)
			for a: String in ["up", "down", "left", "right", "attack", "special"]:
				if hit[0] == "" and c in m[a]: hit = [{"attack": "ok", "special": "back"}.get(a, a), dev]
		if hit[0] == "" and FIXED.has(c): hit = [FIXED[c], "kb"]
		if c == KEY_ESCAPE: hit = ["back", "kb"]
		if hit[1] == "kb1" and not split: hit[1] = "solo"
		if DeviceInput.touch != null: hit[1] = "touch"          # on a phone every key counts as the finger, for example the back button of some Android phones
		_push(out, hit[0] if hit[0] != "" else "any", hit[1] if hit[0] != "" else "kb", c, e.pressed); return out
	if e is InputEventJoypadButton:
		var dev := "pad%d" % e.device; var c: int = e.button_index; var act: String = PAD.get(c, "")
		if act == "": var m := settings.get_map(dev); act = "ok" if c in m.attack else ("back" if c in m.special else "any")
		_push(out, act, dev, c, e.pressed); return out
	if e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y]:
		var s: Vector2 = _axis.get(e.device, Vector2.ZERO)
		if e.axis == JOY_AXIS_LEFT_X: s.x = e.axis_value
		else: s.y = e.axis_value
		_axis[e.device] = s; var old: String = _stick.get(e.device, ""); var now := old; var big := absf(s.x) > absf(s.y); var far := maxf(absf(s.x), absf(s.y))
		if far < 0.35: now = ""
		elif far > 0.6: now = ("right" if s.x > 0.0 else "left") if big else ("down" if s.y > 0.0 else "up")
		if now != old:
			_stick[e.device] = now; var dev := "pad%d" % e.device
			if old != "": _push(out, old, dev, -9, false)
			if now != "": _push(out, now, dev, -9, true)
	return out

func _push(out: Array, act: String, dev: String, code: int, down: bool) -> void:
	var k := "%s/%s/%d" % [dev, act, code]
	if not down: _held.erase(k); return
	if act in DIRS: _held[k] = 0
	out.append({"act": act, "dev": dev, "again": false, "code": code})

## Once per tick: repeats of held directions.
func tick() -> Array:
	var out := []
	for k: String in _held:
		_held[k] += 1; var n: int = _held[k] - FIRST
		if n >= 0 and n % NEXT == 0: var p := k.split("/"); out.append({"act": p[1], "dev": p[0], "again": true})
	return out
func clear() -> void: _held.clear()

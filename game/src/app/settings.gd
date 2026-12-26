class_name GameSettings
extends RefCounted
## Everything a player can set, kept in user://settings.json. A missing, damaged or strange file never stops the game: every value is checked, and what does not fit goes back to its default.

const PATH := "user://settings.json"
## name -> [default, kind, lowest, highest], for "step" also the list of values it can have
const RULES := {
	"music": [0.8, "num", 0.0, 1.0], "effects": [1.0, "num", 0.0, 1.0], "voice": [1.0, "num", 0.0, 1.0],
	"shake": [1.0, "num", 0.0, 1.0], "fewer_flashes": [false, "flag"], "hud_size": [1.0, "step", 1.0, 1.5, [1.0, 1.25, 1.5]], "tags": [true, "flag"], "full_screen": [false, "flag"],
	"tap_jump": [false, "flag"], "dead_zone": [0.24, "step", 0.14, 0.36, [0.14, 0.24, 0.36]], "vibration": [true, "flag"], "dir_attack": [0, "int", 0, 2], "touch_heavy": [0, "int", 0, 1],
	"stocks": [3, "int", 1, 5], "time_sec": [420, "int", 0, 420], "stage": [0, "int", 0, 99],
	# training
	"dummy": [0, "int", 0, 3], "dummy_damage": [0, "int", 0, 2], "dummy_percent": [0, "int", 0, 150], "frame_numbers": [false, "flag"], "full_meter": [false, "flag"] }

var path := PATH
var v := {}
var maps := {}                           # device -> own map, only for devices that were changed
var damaged := false                     # the file was there but could not be used

func _init(p := PATH) -> void: path = p; reset()
func reset() -> void: for k: String in RULES: v[k] = RULES[k][0]

static func open(p := PATH) -> GameSettings:
	var s := GameSettings.new(p)
	if not FileAccess.file_exists(p): return s
	var j := JSON.new(); var txt := FileAccess.get_file_as_string(p)
	if j.parse(txt) != OK or not j.data is Dictionary: s.damaged = true; return s
	var d: Dictionary = j.data
	for k: String in RULES: if d.has(k): s.v[k] = _checked(k, d[k])
	if d.get("maps") is Dictionary:
		for dev: Variant in d.maps: if dev is String and _is_device(dev): s.maps[dev] = DeviceInput.clean_map(dev, d.maps[dev])
	return s

static func _is_device(dev: String) -> bool: return dev in ["solo", "kb1", "kb2"] or (dev.length() == 4 and dev.begins_with("pad") and dev[3] in "01234567")
static func _checked(k: String, x: Variant) -> Variant:
	var r: Array = RULES[k]
	match r[1]:
		"flag": return x if x is bool else r[0]
		"num": return clampf(float(x), r[2], r[3]) if (x is float or x is int) and is_finite(float(x)) else r[0]
		"step":
			if not (x is float or x is int) or not is_finite(float(x)): return r[0]
			var best: float = r[4][0]
			for q: float in r[4]: if absf(q - float(x)) < absf(best - float(x)): best = q
			return best
	return clampi(int(x), r[2], r[3]) if (x is float or x is int) and is_finite(float(x)) else r[0]

func put(k: String, x: Variant) -> void: v[k] = _checked(k, x); save()
func get_map(dev: String) -> Dictionary:
	if dev == "touch": dev = "solo"          # a keyboard beside the touch screen works, too
	return maps[dev] if maps.has(dev) else DeviceInput.default_map(dev)
func put_map(dev: String, m: Dictionary) -> void: maps[dev] = DeviceInput.clean_map(dev, m); save()
func reset_map(dev: String) -> void: maps.erase(dev); save()

## Written beside the old file first, then swapped, so a crash in the middle cannot damage it.
func save() -> bool:
	var d := v.duplicate(); d["maps"] = maps; var tmp := path + ".new"; var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: push_warning("settings: cannot write " + path); return false
	f.store_string(JSON.stringify(d, " ")); f.close(); return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path)) == OK

## Sound and window. The match reads the rest itself (MatchView.options).
func apply(audio: AudioDirector) -> void:
	audio.set_volume("Music", v.music); audio.set_volume("SFX", v.effects); audio.set_volume("UI", v.effects)
	var i := AudioServer.get_bus_index("Calls")          # the announcer: under the effects slider, with its own on top
	if i >= 0: AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, float(v.voice) * float(v.voice)))); AudioServer.set_bus_mute(i, v.voice <= 0.001)
	DeviceInput.tap_jump = v.tap_jump; DeviceInput.dead = v.dead_zone; DeviceInput.dir_attack = v.dir_attack; Rumble.on = v.vibration; DeviceInput.touch_swipe = v.touch_heavy == 0
	if DisplayServer.get_name() == "headless": return
	var full := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	if full != bool(v.full_screen): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if v.full_screen else DisplayServer.WINDOW_MODE_WINDOWED)

func match_options() -> Dictionary: return {"shake": v.shake, "fewer_flashes": v.fewer_flashes, "hud_size": v.hud_size, "tags": v.tags}

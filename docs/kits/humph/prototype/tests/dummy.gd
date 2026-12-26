class_name Dummy
extends RefCounted
## The weight-100 all-rounder of 03-mechanics.md, 11.9 row C and 11.10, as test data. id "test_c".

const HITS := {"f_heavy": [16, 361, 30, 100], "u_heavy": [14, 88, 35, 97], "d_heavy": [12, 30, 35, 90], "f_tilt": [9, 361, 35, 90], "n_air": [8, 361, 25, 90], "f_air": [11, 45, 25, 95], "b_air": [12.5, 361, 22, 100], "u_air": [8, 80, 15, 120],
	"u_tilt": [6.5, 92, 35, 115], "dash_attack": [9, 55, 60, 70], "f_throw": [8, 45, 60, 60], "b_throw": [10, 45, 65, 70], "u_throw": [7, 90, 70, 62]}
const KO := {"f_heavy": [95, 71], "u_heavy": [103, 103], "d_heavy": [132, 101], "f_tilt": [187, 144], "f_air": [169, 133], "b_air": [132, 103], "u_air": [164, 164], "u_tilt": [174, 174], "b_throw": [194, 141], "u_throw": [243, 243], "dash_attack": [224, 198], "n_air": [223, 177]}

static func hit(k: String) -> Dictionary: var h: Array = HITS[k]; return {"damage": h[0], "angle": h[1], "bkb": h[2], "kbg": h[3]}

static func data() -> FighterData:
	if FighterData._cache.has("test_c"): return FighterData._cache["test_c"]
	var mv := {}
	for k: String in HITS:
		var h := hit(k); h.merge({"frames": [5, 6], "offset": [9, 9], "radius": 5}); mv[k] = {"total": 20, "hitboxes": [h]}
	mv["jab1"] = {"total": 18, "hitboxes": [{"frames": [3, 4], "offset": [8, 9], "radius": 4, "damage": 2.5, "angle": 361, "bkb": 20, "kbg": 25}]}
	for k in ["n_air", "f_air", "b_air", "u_air"]: mv[k].air = true; mv[k].landing_lag = 8
	mv["grab"] = {"total": 36, "grab": {"frames": [7, 8], "offset": [8, 9], "radius": 4}}
	var d := FighterData.make("test_c", {"weight": 100, "walk": 1.1, "dash": 1.95, "run": 1.8, "dash_frames": 12, "traction": 0.1, "air_speed": 1.18, "air_accel": 0.08, "gravity": 0.095, "fall": 1.6, "fast_fall": 2.56, "jump": 36, "short_hop": 17.5,
		"height": 18, "width": 8, "hurtboxes": [{"a": [0, 4], "b": [0, 14], "r": 4}]}, mv)
	FighterData.register(d); return d

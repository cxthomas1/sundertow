extends SceneTree
## Feeds every event of the contract to the director, one by one, and says what it plays. godot --headless --path game -s res://src/tools/audio_events.gd
## Fails (exit 1) if a planned sound does not start, if a file is missing, or if the same take plays twice in a row.
var heard: Array = []
func _initialize() -> void:
	var sim := MatchSim.new(); sim.setup({"seed": 1, "stage": "open_palm", "stocks": 3, "fighters": [{"id": "skip"}, {"id": "skip"}]}); var d := AudioDirector.new(); d.auto_music = false; root.add_child(d); await process_frame
	d.setup(sim); d.sounded.connect(func(s: String, k: int, _x: float) -> void: heard.append([s, k])); var at := Vector2(20, 5); var bad := 0
	var list := []
	for fx in ["normal", "blunt", "slash", "steam", "beam", "electric", "bite"]:
		for lv in 4: list.append([{"type": "hit", "attacker": 0, "victim": 1, "at": at, "effect": fx, "level": lv, "big": false}, "hit_%s_%d" % ["blunt" if fx == "normal" else fx, lv]])
	for p in [["block", "block"], ["parry", "parry"], ["clash", "clash"], ["ko", "ko_boom"], ["final_hit", "final_hit"], ["respawn", "respawn"], ["jump", "jump"], ["double_jump", "double_jump"], ["dash", "dash"], ["skid", "skid"], ["fast_fall", "fast_fall"], ["footstep", "step_"], ["tech", "tech"], ["knockdown", "knockdown"], ["dodge", "dodge"], ["ledge_grab", "ledge_grab"], ["shield_on", "shield_on"], ["shield_off", "shield_off"], ["shield_break", "shield_break"], ["grab", "grab"], ["throw", "throw"], ["grab_break", "tech"], ["bounce", "land_heavy"], ["big", "go_big"], ["meter_full", "meter_full"], ["ult_start", "ult_start"], ["ult_hit", ""]]: list.append([{"type": p[0], "fighter": 0, "victim": 1, "attacker": 0, "a": 0, "b": 1, "at": at}, p[1]])
	list.append([{"type": "land", "fighter": 0, "at": at, "heavy": false}, "land"]); list.append([{"type": "land", "fighter": 0, "at": at, "heavy": true}, "land_heavy"])
	for q in [[85.0, "launch_1"], [120.0, "launch_2"], [180.0, "launch_3"]]: list.append([{"type": "launch", "victim": 0, "kb": q[0], "at": at}, q[1]])
	for m in ["jab1", "f_tilt", "f_heavy", "d_air", "grab"]: list.append([{"type": "swing", "fighter": 0, "id": m, "at": at}, "whiff_"])
	for n in ["skip_boot_kick", "skip_lace_yank", "skip_whistle", "skip_rocket", "skip_skim", "skip_heel_fall", "skip_heel_land", "skip_giant_stomp", "skip_boot_on", "boot_bounce"]: list.append([{"type": "fx", "fighter": 0, "name": n, "at": at}, n])
	for c: Array in list:
		for k in 40: d.tick(sim)
		for v in d._voices: v.player.stop()                      # this test runs faster than sound
		heard.clear(); d.on_events(sim, [c[0]])
		if c[1] == "":                                         # silent on purpose: Skip's skip_giant_stomp comes on the same tick
			if not heard.is_empty(): bad += 1; print("FAIL ", c[0], " played ", heard)
			continue
		if heard.size() != 1 or not String(heard[0][0]).begins_with(c[1]): bad += 1; print("FAIL ", c[0], " played ", heard)
	for n: String in ["move", "confirm", "back", "error", "slide", "lock", "pause", "start", "tick", "ready", "go", "game"]:
		heard.clear(); d.play_ui(n)
		if heard.size() != 1: bad += 1; print("FAIL ui ", n)
	var last := -1
	for i in 40:
		for k in 8: d.tick(sim)
		heard.clear(); d.on_events(sim, [{"type": "hit", "victim": 1, "at": at, "effect": "blunt", "level": 0}])
		if heard.is_empty() or heard[0][1] == last: bad += 1; print("FAIL repeat ", heard)
		else: last = heard[0][1]
	for i in 60: d.on_events(sim, [{"type": "jump", "fighter": 0, "at": at}]); d.on_events(sim, [{"type": "hit", "victim": 1, "at": at, "effect": "slash", "level": 3}]); d.tick(sim)
	if d.voices_playing() > 28: bad += 1
	print(list.size() + 12 + 40, " checks, ", bad, " failed. Voices after a flood: ", d.voices_playing(), ". Missing: ", d.missing.keys(), ". Unplanned: ", d.unmapped.keys()); quit(1 if bad > 0 else 0)

extends SceneTree
## godot --headless --path game -s res://tests/run_tests.gd [-- part-of-a-name ...]
## Runs every test_* function of the files below. Each gets a fresh TestRig. Exit code 1 if one fails.

## A script error inside a test fails that test.
class Watch extends Logger:
	var found: Array[String] = []
	func _log_error(_fn: String, file: String, line: int, code: String, why: String, _ed: bool, _type: int, _bt: Array[ScriptBacktrace]) -> void:
		if found.size() < 20: found.append("%s  (%s:%d)" % [why if why != "" else code, file, line])

const FILES := ["t_math", "t_mesh", "t_move", "t_finger", "t_fight", "t_defence", "t_ledge", "t_skip", "t_humph", "t_qualm", "t_body", "t_practice", "t_match", "t_loops", "t_app", "t_regress", "t_brawl", "t_view", "t_cpu", "t_soak"]

func _initialize() -> void:
	await process_frame                  # the root window has to be in the tree for the app tests
	var only := OS.get_cmdline_user_args(); var good := 0; var bad := 0; var t0 := Time.get_ticks_msec(); var watch := Watch.new(); OS.add_logger(watch)
	for file: String in FILES:
		var path := "res://tests/%s.gd" % file
		if not FileAccess.file_exists(path): continue
		var script: GDScript = load(path)
		if script == null or not script.can_instantiate(): print("FAIL  %s does not load" % file); bad += 1; continue
		var o: RefCounted = script.new()
		for m in script.get_script_method_list():
			var n: String = m.name
			if not n.begins_with("test_"): continue
			if not only.is_empty() and not Array(only).any(func(q: String) -> bool: return (file + "." + n).contains(q)): continue
			var rig := TestRig.new(); watch.found.clear(); var t := Time.get_ticks_msec(); var note: Variant = o.call(n, rig); var ms := Time.get_ticks_msec() - t; rig.fails.append_array(watch.found)
			if rig.fails.is_empty(): good += 1; print("pass  %s.%s  %s%s" % [file.substr(2), n.substr(5), str(note) if note is String else "", "  (%d ms)" % ms if ms > 500 else ""])
			else:
				bad += 1; print("FAIL  %s.%s" % [file.substr(2), n.substr(5)])
				for x in rig.fails.slice(0, 6): print("      ", x)
	print("%d passed, %d failed, %.1f s" % [good, bad, (Time.get_ticks_msec() - t0) / 1000.0])
	quit(1 if bad > 0 else 0)

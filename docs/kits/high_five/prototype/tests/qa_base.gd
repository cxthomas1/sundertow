extends SceneTree
## Base of the qa_*.gd checks: runs every qa_* function with a fresh TestRig. Exit code 1 if one fails.
## godot --headless --path game -s res://tests/qa_<name>.gd [-- part of a function name]

func _initialize() -> void:
	var only := OS.get_cmdline_user_args(); var bad := 0; var good := 0; var t0 := Time.get_ticks_msec(); var watch: Logger = (load("res://tests/run_tests.gd") as GDScript).Watch.new(); OS.add_logger(watch)
	for m in (get_script() as GDScript).get_script_method_list():
		var n: String = m.name
		if not n.begins_with("qa_") or (not only.is_empty() and not Array(only).any(func(q: String) -> bool: return n.contains(q))): continue
		var rig := TestRig.new(); watch.found.clear(); var t := Time.get_ticks_msec(); var note: Variant = call(n, rig); rig.fails.append_array(watch.found); var ms := Time.get_ticks_msec() - t
		if rig.fails.is_empty(): good += 1
		else: bad += 1
		print("%s  %s  %s (%d ms)" % ["pass" if rig.fails.is_empty() else "FAIL", n.substr(3), str(note) if note != null else "", ms])
		for x in rig.fails.slice(0, 8): print("      ", x)
	print("%d passed, %d failed, %.1f s" % [good, bad, (Time.get_ticks_msec() - t0) / 1000.0]); quit(1 if bad > 0 else 0)

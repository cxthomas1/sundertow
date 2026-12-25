extends SceneTree
## Plays a scripted or CPU match with the full view and saves pictures.
## art/shot.sh res://src/tools/capture.gd -- <out_dir> <script.json|cpu> <from> <to> <every> [WxH] [stage] [fighters,comma]
## script.json: {"p1": [[frame, frames_held, {"attack": true, "stick": [1, 0]}], ...], "p2": [...], "set": [{"i": 0, "percent": 80, "x": 10}]}. Frames count from the start of the fight.
func _initialize() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args(); var out := a[0]; var from := int(a[2]); var to := int(a[3]); var every := int(a[4]); var wh := (a[5] if a.size() > 5 else "1280x720").split("x"); var stage := a[6] if a.size() > 6 else "open_palm"; var ids := (a[7] if a.size() > 7 else "skip,skip").split(",")
	DirAccess.make_dir_recursive_absolute(out)
	var vp := SubViewport.new(); vp.size = Vector2i(int(wh[0]), int(wh[1])); vp.size_2d_override = Vector2i(1920, 1080); vp.size_2d_override_stretch = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; vp.own_world_3d = true; root.add_child(vp)
	var cpu: bool = a[1] == "cpu"; var scr: Dictionary = {} if cpu else JSON.parse_string(FileAccess.get_file_as_string(a[1]))
	var fs := []; var ctr := []
	for i in ids.size(): fs.append({"id": ids[i], "palette": i, "team": i, "cpu_level": 7 if cpu else 0}); ctr.append(load("res://src/ai/cpu_player.gd").new(7) if cpu else null)
	var ms := MatchScene.new(); ms.auto_step = false; vp.add_child(ms); ms.start({"seed": 7, "stage": stage, "stocks": 3, "time_sec": 420, "launch_rate": 1.0, "fighters": fs}, ctr)
	while ms.sim.phase == "ready": _step(ms, ctr, [], 0)
	for s in scr.get("set", []):
		var f = ms.sim.fighters[int(s.i)]
		if s.has("percent"): f.percent = float(s.percent)
		if s.has("meter"): f.meter = float(s.meter)
		if s.has("x"): f.pos.x = float(s.x)
		if s.has("facing"): f.facing = int(s.facing)
		if s.has("stocks"): f.stocks = int(s.stocks)
	var shots := 0; var t0 := Time.get_ticks_msec()
	for fr in range(0, to + 1):
		var ins := []
		for i in ids.size():
			var inp := InputFrame.new()
			for k in scr.get("p%d" % (i + 1), []):
				if fr >= int(k[0]) and fr < int(k[0]) + int(k[1]):
					for key in k[2]: inp.set(key, Vector2(k[2][key][0], k[2][key][1]) if k[2][key] is Array else k[2][key])
			ins.append(inp)
		_step(ms, ctr, ins, fr)
		if fr >= from and (fr - from) % every == 0:
			vp.render_target_update_mode = SubViewport.UPDATE_ONCE; await process_frame; await RenderingServer.frame_post_draw
			vp.get_texture().get_image().save_png("%s/f%05d.png" % [out, fr]); shots += 1
		if ms.sim.phase == "done": break
	print("ok ", shots, " pictures, ", (Time.get_ticks_msec() - t0) / maxi(1, shots), " ms each, phase ", ms.sim.phase); quit()
func _step(ms: MatchScene, ctr: Array, ins: Array, _fr: int) -> void:
	var u := []
	for i in ctr.size(): u.append(ctr[i].decide(ms.sim, i) if ctr[i] != null else (ins[i] if i < ins.size() else InputFrame.new()))
	ms.sim.tick(u); ms.view.tick()

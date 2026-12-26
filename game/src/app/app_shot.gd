extends SceneTree
## Drives the whole program with made-up button presses and saves pictures. Not part of the exported game.
## art/shot.sh res://src/app/app_shot.gd -- <abs out dir> <steps, comma list> [WxH]
## steps: <n> = n ticks, name.png = picture, key names as in OS.find_keycode_from_string (F, Enter, Kp 1) press and let go, pad:<n>:<button>, quick = no rehearsal, set:<option>=<value>, sim:<field of fighter>:<i>:<value>, unplug:<pad>, until:<screen>, phase:<phase>
## kill:<i> = the last life of this fighter is lost
## tap:<x>:<y> = a finger on this point of the 1920x1080 screen, touch = a phone (the page gives us its buttons), roster:<n> = as if there were n fighters
## WxH other than 16:9 shows more of the picture at the sides or above, as the page around the game can do: 844x390 is a phone, 693x390 the same phone with the picture cut to 16:9.
class Glass extends RefCounted:
	func merge(_f: InputFrame) -> void: pass
var app: App; var vp: SubViewport
func _initialize() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args(); DirAccess.make_dir_recursive_absolute(a[0]); var wh := (a[2] if a.size() > 2 else "1920x1080").split("x"); App.settings_path = "user://shot_settings.json"
	if FileAccess.file_exists(App.settings_path): DirAccess.remove_absolute(ProjectSettings.globalize_path(App.settings_path))
	vp = SubViewport.new(); vp.size = Vector2i(int(wh[0]), int(wh[1])); var k := minf(vp.size.x / 1920.0, vp.size.y / 1080.0); vp.size_2d_override = Vector2i((Vector2(vp.size) / k).round()) if absf(vp.size.aspect() - 16.0 / 9.0) > 0.01 else Vector2i(1920, 1080); vp.size_2d_override_stretch = true; vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; root.add_child(vp)
	app = App.new(); app.auto = false; app.quick = true; vp.add_child(app)
	for s in a[1].split(","):
		if s.is_valid_int(): for i in int(s): app.tick()
		elif s.ends_with(".png"):
			vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; for i in 3: await process_frame
			await RenderingServer.frame_post_draw; vp.get_texture().get_image().save_png(a[0] + "/" + s); print(s, "  smallest letters: %.1f in \"%s\"" % UiKit.least); UiKit.least = [999.0, ""]; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		elif s == "full": app.quick = false
		elif s.begins_with("until:"):
			var n := 0; while (app.top_name() != s.substr(6) or app.blades.visible) and n < 4000: app.tick(); n += 1
			if n >= 4000: print("NOT REACHED ", s)
		elif s.begins_with("phase:"):
			var n := 0; while app.match_scene != null and app.match_scene.sim.phase != s.substr(6) and n < 30000: app.tick(); n += 1
		elif s.begins_with("set:"): var q := s.substr(4).split("="); app.settings.put(q[0], str_to_var(q[1]))
		elif s.begins_with("sim:"): var q := s.split(":"); app.match_scene.sim.fighters[int(q[2])].set(q[1], str_to_var(q[3]))
		elif s.begins_with("pad:"): var q := s.split(":"); for d in [true, false]: var e := InputEventJoypadButton.new(); e.device = int(q[1]); e.button_index = int(q[2]) as JoyButton; e.pressed = d; app._input(e); app.tick()
		elif s.begins_with("unplug:"): app._pad_changed(int(s.substr(7)), false); app.tick()
		elif s.begins_with("kill:"): # the last life of a fighter is lost, and the match ends
			var f := app.match_scene.sim.fighters[int(s.substr(5))]; f.stocks = 1
			for i in 200: if app.match_scene != null and app.match_scene.sim.phase == "fight": SimMotion.leave_ground(f); f.set_state("fall"); f.pos = Vector2(0, -900); f.prev_pos = f.pos; app.tick()
		elif s == "touch": DeviceInput.touch = Glass.new(); app.dev = "touch"
		elif s.begins_with("roster:"): Roster.pretend(int(s.substr(7)), ["HUMPH", "HIGH FIVE", "QUALM", "MORSEL"])
		elif s.begins_with("tap:"): var q := s.split(":"); for d in [true, false]: var e := InputEventMouseButton.new(); e.device = InputEvent.DEVICE_ID_EMULATION; e.button_index = MOUSE_BUTTON_LEFT; e.pressed = d; e.position = Vector2(float(q[1]), float(q[2])) * app.zoom + app.room; app._input(e); app.tick()
		elif s.begins_with("mouse:"): var q := s.split(":"); var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; e.position = Vector2(float(q[1]), float(q[2])) * app.zoom + app.room; app._input(e); app.tick()
		else: for d in [true, false]: var e := InputEventKey.new(); e.physical_keycode = OS.find_keycode_from_string(s); e.keycode = e.physical_keycode; e.pressed = d; app._input(e); app.tick()
	DeviceInput.touch = null; Roster.pretend(0); print("ok, at ", app.top_name()); quit()

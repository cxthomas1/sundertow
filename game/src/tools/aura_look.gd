extends SceneTree
## A fighter close up on a sky colour, to judge the aura. -- <fighter> <anim:frame,anim:frame...> out.png [palette] [aura power] [big]      ...:left = facing left, <anim>:<frame>:<left or right>:<drawing> = a later drawing of the fire
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var its := a[1].split(","); var vp := SubViewport.new(); vp.size = Vector2i(440 * its.size(), 620); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; root.add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("cfe6ea"); var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 2.7; cam.position = Vector3(its.size() * 0.96, 1.0, 20); vp.add_child(cam); cam.current = true; var lib := AnimLibrary.get_for(a[0])
	for i in its.size():
		var k := its[i].split(":"); var m := FighterModel.new(); vp.add_child(m); m.setup(a[0], int(a[3]) if a.size() > 3 else 0); m.position = Vector3((i + 0.5) * 1.92, 0, 0); m.floor_y = 0.0 if not k[0].contains("air") else -100.0; m.ink.set_shader_parameter("width_px", 4.0)
		m.aura_power = float(a[4]) if a.size() > 4 else 0.7; m.facing = -1 if k.size() > 2 and k[2] == "left" else 1; if k.size() > 3: m._aura_clock = 6.0 * float(k[3])
		if m.has_tag("noboot"): m.set_tag_visible("noboot", false)
		for n in 30:
			var p := lib.sample(k[0], maxf(0.0, float(k[1]) - 29 + n)).duplicate(); if a.size() > 5: p.sc = {"foot_n": float(a[5])}
			m.apply(p, true)
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	var err := vp.get_texture().get_image().save_png(a[2]); print("ok" if err == OK else "NOT SAVED, use an absolute path: " + a[2]); quit(0 if err == OK else 1)

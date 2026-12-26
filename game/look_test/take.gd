extends SceneTree
## Takes pictures of the look test: art/shot.sh res://look_test/take.gd -- <out folder> <view,view,...> [WxH] [key=value,...]   key=value sets a number of an arena material (planet.soft=4). For trying out: HIDE=hair hides nodes by name, HUD=1 display, TOUCH=1 with it the phone display with the real touch buttons, T=0.2 shows the hit so many seconds later, SET="key.light_energy=1.5 env.ambient_light_energy=0.2" sets lights. A free look is name:figure:pose:turn:x:y:height
func _initialize() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args(); DirAccess.make_dir_recursive_absolute(a[0]); var wh := (a[2] if a.size() > 2 else "1920x1080").split("x")
	for id: String in a[1].split(","):
		var vp := SubViewport.new(); vp.size = Vector2i(int(wh[0]), int(wh[1])); vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
		var s: Node3D = load("res://look_test/scene.gd").new(); vp.add_child(s); var so := {"light": OS.has_environment("LIGHT"), "display": OS.has_environment("HUD"), "touch": OS.has_environment("TOUCH"), "big": float(OS.get_environment("HUD")) if OS.has_environment("HUD") else 1.0}
		if OS.has_environment("T"): so["t"] = float(OS.get_environment("T"))
		s.show_view(id, so)
		if OS.has_environment("HIDE"):
			for n: Node in s.find_children("*", "GeometryInstance3D", true, false): if str(n.name) in OS.get_environment("HIDE").split(","): (n as Node3D).visible = false
		if OS.has_environment("NOFIG"): for k: String in s.figures: (s.figures[k] as Node3D).visible = false      # the same place without fighters, to measure how far they stand out (grey.py)
		if OS.has_environment("SET"):      # T=0.2 shows the hit so many seconds later, SET="key.light_energy=1.5 env.ambient_light_energy=0.2"
			for kv: String in OS.get_environment("SET").split(" "): var q := kv.split("="); var w := q[0].split("."); s.road.get(w[0]).set(w[1], str_to_var(q[1]))
		if a.size() > 3:
			for kv: String in a[3].split(","): var q := kv.split("="); var w := q[0].split("."); s.road.mats[w[0]].set_shader_parameter(w[1], str_to_var(q[1]))
		var t0 := Time.get_ticks_msec()
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw; var f := "%s/%s.png" % [a[0], id.split(":")[0]]; vp.get_texture().get_image().save_png(f)
		print(f, "  ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), " triangles, ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), " draws, shadow ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), " triangles, textures ", int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0), " MB, buffers ", int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576.0), " MB, ", Time.get_ticks_msec() - t0, " ms"); 
		if OS.has_environment("TEXLIST"): list_pictures(s)
		vp.queue_free(); await process_frame
	quit()
## what the pictures of a scene take in memory, largest first
func list_pictures(s: Node) -> void:
	var seen := {}; var mats := []
	for g: GeometryInstance3D in s.find_children("*", "GeometryInstance3D", true, false):
		mats.append(g.material_override)
		if g is MeshInstance3D: for i in g.get_surface_override_material_count(): mats.append(g.get_active_material(i))
	for m: Variant in mats:
		while m is Material:
			if m is ShaderMaterial and m.shader != null: for u: Dictionary in m.shader.get_shader_uniform_list(): var t: Variant = m.get_shader_parameter(u.name); if t is Texture2D: seen[t] = 1
			if m is BaseMaterial3D: for k in BaseMaterial3D.TEXTURE_MAX: var t2: Texture2D = m.get_texture(k); if t2 != null: seen[t2] = 1
			m = m.next_pass
	var l := []; var sum := 0
	for t: Texture2D in seen: var im := t.get_image(); if im != null: l.append([im.get_data_size(), "%dx%d format %d %s" % [im.get_width(), im.get_height(), im.get_format(), t.resource_path]]); sum += im.get_data_size()
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0]); print("  pictures of the scene: ", sum / 1048576, " MB in ", l.size())
	for x: Array in l.slice(0, 40): print("  ", snappedf(x[0] / 1048576.0, 0.1), " MB  ", x[1])

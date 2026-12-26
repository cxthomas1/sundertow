extends SceneTree
## pictures of SKIP. art/shot.sh res://look_test/skip/look.gd -- <out folder> name:pose:turn:x:y:height[:up][:studio] ...   x, y, height in u; up = camera above (u)
func _initialize() -> void:
	await process_frame
	RenderingServer.render_loop_enabled = false # only the last frames before a picture are drawn
	var a := OS.get_cmdline_user_args(); DirAccess.make_dir_recursive_absolute(a[0])
	for s: String in a.slice(1):
		var p := s.split(":"); var o := p.slice(6); var wh := Vector2i(1920, 1080)
		for q: String in o: if "x" in q and q.split("x")[0].is_valid_int(): wh = Vector2i(int(q.split("x")[0]), int(q.split("x")[1]))
		var vp := SubViewport.new(); vp.size = wh; vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
		var road: Node3D = load("res://look_test/arena/ice_road.gd").new(); vp.add_child(road); road.setup({}); road.view(Vector2(float(p[3]), float(p[4])), float(p[5]), 0.0); road.advance(1.5)
		var n: Node3D = load("res://look_test/skip/skip.gd").new(p[1]); n.rotation.y = deg_to_rad(float(p[2])); n.position = Vector3(0, 0.0 if p[1] == "stand" else 0.35, 0); n.build(); road.enter(n, n.soles())
		if "tight" in o: road.key.directional_shadow_max_distance = road.cam.position.length() + 2.0
		await process_frame; RenderingServer.render_loop_enabled = true
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw; var f := "%s/%s.png" % [a[0], p[0]]; vp.get_texture().get_image().save_png(f); RenderingServer.render_loop_enabled = false
		print(f, " ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), " triangles, ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), " draws, shadow ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), ", textures ", int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0), " MB"); vp.queue_free(); await process_frame
	quit()

extends SceneTree
## Test balls in the arena light: mirror, white, grey, dark gloss, gold
func _initialize() -> void:
	await process_frame
	var vp := SubViewport.new(); vp.size = Vector2i(1600, 500); vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var road: Node3D = load("res://look_test/arena/ice_road.gd").new(); vp.add_child(road); road.setup({"ice": false}); road.view(Vector2(0, 10), 44)
	var i := 0
	for q: Array in [[Color.WHITE, 1.0, 0.03], [Color(.8,.8,.8), 0.0, 0.9], [Color(.18,.18,.18), 0.0, 0.7], [Color(.03,.03,.04), 0.0, 0.12], [Color(1,.78,.45), 1.0, 0.3], [Color(.05,.12,.6), 0.0, 0.3]]:
		var m := MeshInstance3D.new(); m.mesh = SphereMesh.new(); (m.mesh as SphereMesh).radius = 0.9; (m.mesh as SphereMesh).height = 1.8; var s := StandardMaterial3D.new(); s.albedo_color = q[0]; s.metallic = q[1]; s.roughness = q[2]; m.material_override = s; m.position = Vector3(-5.5 + 2.2 * i, 1.0, 0); i += 1; road.enter(m, [])
	for k in 4: await process_frame
	await RenderingServer.frame_post_draw; vp.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]); quit()

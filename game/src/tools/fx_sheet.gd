extends SceneTree
## art/shot.sh res://src/tools/fx_sheet.gd -- books <name[@family],...> out.png [px_per_u] [cell]   : the raw drawings of a book, one row each
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a[0] == "books": await _books(a)
	quit()

func _books(a: PackedStringArray) -> void:
	var names := a[1].split(","); var ppu := float(a[3]) if a.size() > 3 else 11.25; var cell := int(a[4]) if a.size() > 4 else 220; var cols := 1
	for n in names: cols = maxi(cols, FxArt.book(n.split("@")[0])[0].size())
	var vp := SubViewport.new(); vp.size = Vector2i(cols * cell, names.size() * cell); vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.93, 0.72, 0.62); var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var span := cell / ppu * 0.1; var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = names.size() * span; cam.position = Vector3(cols * span * 0.5, -names.size() * span * 0.5, 20); vp.add_child(cam)
	for r in names.size():
		var q := names[r].split("@"); var b := FxArt.book(q[0]); var fam := q[1] if q.size() > 1 else "skip"
		for i in b[0].size(): var m := MeshInstance3D.new(); m.mesh = b[0][i]; m.material_override = FxMat.family(fam); m.scale = Vector3.ONE * 0.1; m.position = Vector3((i + 0.5) * span, -(r + 0.5) * span, 0); vp.add_child(m)
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(a[2]); print("ok ", a[2], " bake ms ", FxArt.bake_usec / 1000.0)

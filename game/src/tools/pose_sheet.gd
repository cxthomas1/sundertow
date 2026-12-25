extends SceneTree
## godot --path game -s res://src/tools/pose_sheet.gd -- <fighter> <poses|anim:name|all> out.png [cols] [cell_px] [palette] [span units per cell, 2.9] [height of the feet above the cell bottom, 0.62; negative = look higher]
## Draws poses (or every nth frame of an animation) with the real game shader. Needs a display (xvfb-run).
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var fid := a[0]; var cols := int(a[3]) if a.size() > 3 else 6; var cell := int(a[4]) if a.size() > 4 else 300; var pal := int(a[5]) if a.size() > 5 else 0
	var lib := AnimLibrary.get_for(fid); var items := []
	if a[1].begins_with("anim:"):
		for an in a[1].substr(5).split(","):
			var L := lib.length(an); var st := maxi(1, int(ceil(L / 12.0)))
			for f in range(0, L + 1, st): items.append([an + " " + str(f), lib.sample(an, f)])
	else:
		var ns: PackedStringArray = PackedStringArray(AnimLibrary._read("res://data/fighters/%s/anim.json" % fid).poses.keys()) if a[1] == "all" else a[1].split(",")
		for n in ns: items.append([n, lib.poses.get(n, lib.poses.default)])
	var rows := int(ceil(items.size() / float(cols))); var vp := SubViewport.new(); vp.size = Vector2i(cols * cell, rows * cell); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; root.add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("e9ded0"); var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var span := float(a[6]) if a.size() > 6 else 2.9; var ylift := float(a[7]) if a.size() > 7 else 0.62; var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = rows * span; cam.position = Vector3(cols * span / 2.0, -rows * span / 2.0, 20); vp.add_child(cam); cam.current = true
	for i in items.size():
		var m := FighterModel.new(); vp.add_child(m); m.setup(fid, pal); m.position = Vector3((i % cols + 0.5) * span, -(int(i / float(cols)) + 1) * span + ylift, 0); m.ink.set_shader_parameter("width_px", maxf(1.5, cell / span * 1.8 * 0.0105))
		if m.has_tag("noboot"): m.set_tag_visible("noboot", false)
		for k in 24: m.apply(items[i][1], true)
		var lb := Label3D.new(); lb.text = items[i][0]; lb.font_size = 36; lb.pixel_size = 0.004; lb.modulate = Color("30203c"); lb.outline_size = 0; lb.position = m.position + Vector3(0, -0.5, 1); vp.add_child(lb)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(a[2]); print("ok ", a[2], " ", items.size()); quit()

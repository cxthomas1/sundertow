extends SceneTree
## Animator's sheet: chosen frames of animations with floor line, hitboxes and a real run-up for the lace.
## art/shot.sh res://src/tools/anim_sheet.gd -- <fighter> <spec> out.png [cols] [cell_px] [flags]
## spec: items split by ";". "f_smash" = its key frames, "f_smash@0,5,14" = these frames, "run/2" = every 2nd frame, "=stand" = one pose.
## flags, split by ",": box (draw hitboxes), sil (black shape), off (boot off), span=3.4 (world units per cell), flip (face left)
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var fid := a[0]; var cols := int(a[3]) if a.size() > 3 else 6; var cell := int(a[4]) if a.size() > 4 else 300
	var flags := {}
	if a.size() > 5:
		for fl in a[5].split(","): flags[fl.get_slice("=", 0)] = float(fl.get_slice("=", 1)) if fl.contains("=") else 1.0
	var lib := AnimLibrary.get_for(fid); var items := []; var mv = JSON.parse_string(FileAccess.get_file_as_string("res://data/fighters/%s/moves.json" % fid)); var moves: Dictionary = mv if mv is Dictionary else {}
	for sp in a[1].split(";"):
		if sp.begins_with("="):
			for n in sp.substr(1).split(","): items.append([n, "", 0, lib.poses.get(n, lib.poses.default)])
			continue
		var an := sp.get_slice("@", 0).get_slice("/", 0)
		if not lib.has(an): push_error("no anim " + an); continue
		var fr := []
		if sp.contains("@"):
			for q in sp.get_slice("@", 1).split(","): fr.append(int(q))
		elif sp.contains("/"): fr = range(0, lib.length(an) + 1, int(sp.get_slice("/", 1)))
		else:
			for k in lib.anims[an]._k:
				if not fr.has(k.f): fr.append(k.f)
		for f in fr: items.append([an + " " + str(f), an, f, {}])
	var rows := int(ceil(items.size() / float(cols))); var vp := SubViewport.new(); vp.size = Vector2i(cols * cell, rows * cell); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; root.add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("e9ded0"); var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var span: float = flags.get("span", 2.9); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = rows * span; cam.position = Vector3(cols * span / 2.0, -rows * span / 2.0, 20); vp.add_child(cam); cam.current = true
	for i in items.size():
		var it: Array = items[i]; var m := FighterModel.new(); vp.add_child(m); m.setup(fid, 0); m.position = Vector3((i % cols + 0.5) * span, -(int(i / float(cols)) + 1) * span + 0.62, 0); m.ink.set_shader_parameter("width_px", maxf(1.5, cell / span * 1.8 * 0.0105))
		if flags.has("flip"): m.facing = -1
		if m.has_tag("noboot"): m.set_tag_visible("noboot", flags.has("off")); m.set_tag_visible("boot", not flags.has("off"))
		if flags.has("sil"): m.set_flash(Color(0.012, 0.008, 0.02), 1.0)
		if it[1] == "":
			for k in 24: m.apply(it[3], true)
		else:
			var L := lib.length(it[1])
			for k in range(14, -1, -1):
				var f: int = it[2] - k
				if lib.anims[it[1]].get("loop", false): f = posmod(f, L)
				m.apply(lib.sample(it[1], maxi(f, 0)), true)
		_line(vp, m.position + Vector3(-span * 0.47, 0, -2), m.position + Vector3(span * 0.47, 0, -2), Color("b9a994"))
		_line(vp, m.position + Vector3(0, -0.06, -2), m.position + Vector3(0, 0.0, -2), Color("80705c"))
		if flags.has("box") and moves.has(it[1]):
			var md: Dictionary = moves[it[1]]; var bx: Array = md.get("hitboxes", []).duplicate()
			if md.has("grab"): bx.append(md.grab)
			for h in bx:
				if it[2] >= int(h.frames[0]) and it[2] <= int(h.frames[1]):
					var p := Vector2(h.offset[0], h.offset[1]) * 0.1; var q := p
					if h.has("offset2"): q = Vector2(h.offset2[0], h.offset2[1]) * 0.1
					_capsule(vp, m.position + Vector3(0, 0, 2), p, q, float(h.radius) * 0.1)
		var lb := Label3D.new(); lb.text = it[0]; lb.font_size = 36; lb.pixel_size = 0.004; lb.modulate = Color("30203c"); lb.outline_size = 0; lb.position = m.position + Vector3(0, -0.5, 3); vp.add_child(lb)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(a[2]); print("ok ", a[2], " ", items.size()); quit()

func _strip(vp: Node, pts: PackedVector3Array, w: float, c: Color) -> void:
	var im := ImmediateMesh.new(); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = c; mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, mt)
	for i in pts.size() - 1:
		var d := (pts[i + 1] - pts[i]).normalized(); var n := Vector3(-d.y, d.x, 0) * w * 0.5
		for v in [pts[i] + n, pts[i + 1] + n, pts[i] - n, pts[i] - n, pts[i + 1] + n, pts[i + 1] - n]: im.surface_add_vertex(v)
	im.surface_end(); var mi := MeshInstance3D.new(); mi.mesh = im; vp.add_child(mi)
func _line(vp: Node, a: Vector3, b: Vector3, c: Color) -> void: _strip(vp, PackedVector3Array([a, b]), 0.015, c)
func _capsule(vp: Node, o: Vector3, p: Vector2, q: Vector2, r: float) -> void:
	var pts := PackedVector3Array(); var d := (q - p).angle() if p != q else 0.0
	for i in 21: var t := d + PI / 2 + PI * i / 20.0; pts.append(o + Vector3(p.x + cos(t) * r, p.y + sin(t) * r, 0))
	for i in 21: var t := d - PI / 2 + PI * i / 20.0; pts.append(o + Vector3(q.x + cos(t) * r, q.y + sin(t) * r, 0))
	pts.append(pts[0]); _strip(vp, pts, 0.022, Color("e0209a"))

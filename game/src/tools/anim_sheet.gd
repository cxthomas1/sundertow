extends SceneTree
## Animator's sheet: chosen frames of animations with floor line, hitboxes and a real run-up for the lace.
## art/shot.sh res://src/tools/anim_sheet.gd -- <fighter> <spec> out.png [cols] [cell_px] [flags]
## spec: items split by ";". "f_smash" = its key frames, "f_smash@0,5,14" = these frames, "run/2" = every 2nd frame, "=stand" = one pose.
## flags, split by ",": box (draw hitboxes), sil (black shape), off (boot off), span=3.4 (world units per cell), flip (face left)
## <fighter> may be "_mech", "_alien" or "_jaw": box dolls with very different proportions, to judge the shared animations.
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var fid := a[0]; var cols := int(a[3]) if a.size() > 3 else 6; var cell := int(a[4]) if a.size() > 4 else 300
	var flags := {}
	if a.size() > 5:
		for fl in a[5].split(","): flags[fl.get_slice("=", 0)] = float(fl.get_slice("=", 1)) if fl.contains("=") else 1.0
	if fid.begins_with("_"): _doll(fid)
	var lib := AnimLibrary.get_for(fid); var items := []; var mv = null if fid.begins_with("_") else JSON.parse_string(FileAccess.get_file_as_string("res://data/fighters/%s/moves.json" % fid)); var moves: Dictionary = mv if mv is Dictionary else {}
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

## bone: [x (near is -), y, half width x, half height, half depth, box centre up, box centre forward, material]
const DOLL := {
	"_mech": {"pelvis":[0,1.05,.17,.12,.14,0,0,2],"chest":[0,1.25,.27,.22,.2,.2,0,2],"head":[0,1.72,.13,.14,.15,.12,.02,4],"uarm_n":[-.36,1.6,.1,.15,.1,-.13,0,3],"farm_n":[-.36,1.32,.11,.15,.11,-.13,0,2],"hand_n":[-.36,1.02,.13,.12,.13,-.08,0,4],"uarm_f":[.36,1.6,.1,.15,.1,-.13,0,3],"farm_f":[.36,1.32,.1,.15,.1,-.13,0,2],"hand_f":[.36,1.02,.1,.1,.1,-.06,0,3],"thigh_n":[-.14,1.0,.1,.22,.11,-.2,0,3],"shin_n":[-.14,.57,.12,.22,.13,-.2,0,2],"foot_n":[-.14,.13,.12,.07,.2,-.06,.07,3],"thigh_f":[.14,1.0,.1,.22,.11,-.2,0,3],"shin_f":[.14,.57,.12,.22,.13,-.2,0,2],"foot_f":[.14,.13,.12,.07,.2,-.06,.07,3]},
	"_alien": {"pelvis":[0,.42,.2,.13,.18,.02,0,2],"chest":[0,.52,.22,.16,.2,.1,0,2],"head":[0,.8,.36,.27,.3,.24,0,1],"uarm_n":[-.2,.7,.06,.09,.06,-.07,0,2],"farm_n":[-.2,.56,.06,.08,.06,-.06,0,2],"hand_n":[-.2,.43,.07,.07,.07,-.03,0,1],"uarm_f":[.2,.7,.06,.09,.06,-.07,0,2],"farm_f":[.2,.56,.06,.08,.06,-.06,0,2],"hand_f":[.2,.43,.07,.07,.07,-.03,0,1],"thigh_n":[-.1,.38,.07,.09,.07,-.07,0,3],"shin_n":[-.1,.23,.06,.09,.06,-.07,0,3],"foot_n":[-.1,.07,.07,.05,.13,-.02,.05,4],"thigh_f":[.1,.38,.07,.09,.07,-.07,0,3],"shin_f":[.1,.23,.06,.09,.06,-.07,0,3],"foot_f":[.1,.07,.07,.05,.13,-.02,.05,4]},
	"_jaw": {"pelvis":[0,.55,.34,.16,.26,.02,0,3],"chest":[0,.7,.5,.22,.36,.12,.06,3],"head":[0,1.0,.46,.2,.4,.14,.12,2],"uarm_n":[-.52,.92,.12,.15,.12,-.13,0,3],"farm_n":[-.52,.64,.13,.15,.13,-.13,0,3],"hand_n":[-.52,.36,.15,.12,.15,-.08,0,2],"uarm_f":[.52,.92,.12,.15,.12,-.13,0,3],"farm_f":[.52,.64,.13,.15,.13,-.13,0,3],"hand_f":[.52,.36,.15,.12,.15,-.08,0,2],"thigh_n":[-.24,.5,.13,.12,.14,-.1,0,3],"shin_n":[-.24,.3,.12,.12,.13,-.1,0,3],"foot_n":[-.24,.09,.14,.06,.2,-.03,.06,2],"thigh_f":[.24,.5,.13,.12,.14,-.1,0,3],"shin_f":[.24,.3,.12,.12,.13,-.1,0,3],"foot_f":[.24,.09,.14,.06,.2,-.03,.06,2]}}
func _doll(id: String) -> void:
	var d: Dictionary = DOLL[id]; var src: Dictionary = FighterModel.load_model("skip").meta; var par := {"chest":"pelvis","head":"chest","uarm_n":"chest","farm_n":"uarm_n","hand_n":"farm_n","uarm_f":"chest","farm_f":"uarm_f","hand_f":"farm_f","thigh_n":"pelvis","shin_n":"thigh_n","foot_n":"shin_n","thigh_f":"pelvis","shin_f":"thigh_f","foot_f":"shin_f"}
	var bones := []; var v := PackedVector3Array(); var n := PackedVector3Array(); var c0 := PackedFloat32Array(); var c1 := PackedFloat32Array(); var c2 := PackedFloat32Array(); var bi := PackedInt32Array(); var bw := PackedFloat32Array(); var ix := PackedInt32Array(); var k := 0
	for b in d:
		var q: Array = d[b]; bones.append({"name": b, "parent": par.get(b), "pos": [q[0], q[1], 0.0]}); var ce := Vector3(q[0], q[1] + q[5], q[6]); var h := Vector3(q[2], q[3], q[4])
		for ax in 3:
			for sg in [-1.0, 1.0]:
				var nn := Vector3(); nn[ax] = sg; var u := Vector3(); u[(ax + 1) % 3] = 1.0; var w := Vector3(); w[(ax + 2) % 3] = 1.0; var o := v.size()
				for cr in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
					var pt: Vector3 = (nn + u * cr[0] + w * cr[1]); v.append(ce + pt * h); n.append(nn); c0.append_array([pt.x * h.x, pt.y * h.y, pt.z * h.z, 90.0]); c1.append_array([1.0, 1.0, float(q[7]), 0.0]); var sm := pt.normalized(); c2.append_array([sm.x, sm.y, sm.z, 0.0]); bi.append_array([k, 0, 0, 0]); bw.append_array([1.0, 0.0, 0.0, 0.0])
				ix.append_array([o, o + 2, o + 1, o, o + 3, o + 2] if sg > 0.0 else [o, o + 1, o + 2, o, o + 2, o + 3])
		k += 1
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_CUSTOM0] = c0; a[Mesh.ARRAY_CUSTOM1] = c1; a[Mesh.ARRAY_CUSTOM2] = c2; a[Mesh.ARRAY_BONES] = bi; a[Mesh.ARRAY_WEIGHTS] = bw; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT))
	FighterModel._cache[id] = {"mesh": m, "meta": {"bones": bones, "materials": src.materials, "palettes": [], "paint": "", "tags": {}, "chains": {}}}

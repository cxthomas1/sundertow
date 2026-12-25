extends SceneTree
## godot --headless --path game -s res://src/tools/anim_check.gd -- <fighter> [anim,anim]
## "poses" instead of the anim list: lowest point of each foot and of the body for every pose (JSON), stretch included.
## Numbers for the animator: missing anims, feet through the floor, feet that miss their target, striking part against hitbox, foot slide in loops.
const NEED := "idle walk dash run skid turn jumpsquat jump double_jump fall fast_fall land land_heavy special_fall crouch shield shield_hit dizzy roll_f roll_b spot_dodge air_dodge tech getup getup_attack down hurt_light hurt_heavy hurt_air launch tumble held ledge_hang ledge_climb ledge_roll ledge_attack grab dash_grab grab_hold pummel f_throw b_throw u_throw d_throw respawn entrance taunt win lose"
const AIR := ["jump","double_jump","fall","fast_fall","special_fall","air_dodge","hurt_air","launch","tumble","held","ledge_hang","ledge_climb","ledge_roll","ledge_attack","u_special","u_special_off","d_special","s_special"]
var st: Array = [0, 0]
var pts := {} # bone index -> PackedVector3Array (bone-local sample points)
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var fid := a[0]; var lib := AnimLibrary.get_for(fid); var md := FighterModel.load_model(fid); var s := PoseSolver.new(); s.setup(md.meta.bones)
	var moves: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/fighters/%s/moves.json" % fid)); var need := NEED.split(" ")
	for m in moves:
		need.append(moves[m].get("anim", m))
		if moves[m].has("charge"): need.append(m + "_charge")
	var miss := []
	for n in need:
		if not lib.has(n) and not miss.has(n): miss.append(n)
	print("missing: ", miss)
	var ar: Array = (md.mesh as ArrayMesh).surface_get_arrays(0); var vs: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var bi = ar[Mesh.ARRAY_BONES]; var bw = ar[Mesh.ARRAY_WEIGHTS]
	var bb := {}
	for i in range(0, vs.size(), 3):
		var bs := 0
		for q in 4:
			if bw[i * 4 + q] > bw[i * 4 + bs]: bs = q
		var b := int(bi[i * 4 + bs]); var v := vs[i] - s.rest[b]
		if not bb.has(b): bb[b] = AABB(v, Vector3.ZERO)
		bb[b] = (bb[b] as AABB).expand(v)
	for b in bb:
		var P := PackedVector3Array(); var bx: AABB = bb[b]
		for x in [0.1, 0.9]:
			for y in [0.0, 0.5, 1.0]:
				for z in [0.0, 0.25, 0.5, 0.75, 1.0]: P.append(bx.position + bx.size * Vector3(x, y, z))
		pts[b] = P
	if a.size() > 1 and a[1] == "poses":
		var o := {}
		for pn in lib.poses: s.solve(lib.poses[pn]); st = lib.poses[pn].st; o[pn] = [snappedf(_low(s, ["foot_n", "shin_n"])[0], .001), snappedf(_low(s, ["foot_f", "shin_f"])[0], .001), snappedf(_low(s, ["head", "hand_n", "hand_f", "chest", "pelvis"])[0], .001)]
		print("POSES ", JSON.stringify(o)); quit(); return
	var only := a[1].split(",") if a.size() > 1 else PackedStringArray(lib.anims.keys())
	for an in only:
		if not lib.has(an): continue
		var L := lib.length(an); var air: bool = an in AIR or bool(moves.get(an, {}).get("air", false)); var low := 9.0; var lf := 0; var lb := ""; var far := 0.0; var ff := 0; var fw := ""; var up := 0.0
		for f in range(0, L + 1):
			var p := lib.sample(an, f); s.solve(p); st = p.st; var m := _low(s, ["foot_n", "foot_f", "shin_n"])
			if m[0] < low: low = m[0]; lf = f; lb = m[1]
			up = maxf(up, m[0])
			var o := _low(s, ["head", "hand_n", "hand_f", "chest", "pelvis"])
			if o[0] < low: low = o[0]; lf = f; lb = o[1]
			if p.spin == 0.0 and p.off[0] == 0.0 and p.off[1] == 0.0:
				for k in ["n", "f"]:
					var ft: int = s.idx["foot_" + k]; var fv: Array = p["f" + k]; var t := PoseSolver.fun([fv[0] * s.leg, s.rest[ft].y + fv[1] * s.leg, fv[2] * s.leg]); var e := t.distance_to(s.out[ft].origin)
					if e > far: far = e; ff = f; fw = k
		var msg := ""
		if not air and low < -0.03: msg += "  FLOOR %s %.2f at f%d" % [lb, low, lf]
		if not air and up > 0.05: msg += "  hop %.2f" % up
		if far > 0.05: msg += "  short leg_%s %.2f at f%d" % [fw, far, ff]
		if moves.has(an):
			var hb: Array = moves[an].get("hitboxes", []).duplicate()
			if moves[an].has("grab"): hb.append(moves[an].grab)
			for h in hb:
				for f in [int(h.frames[0]), int(h.frames[1])]:
					s.solve(lib.sample(an, f)); var A := Vector2(h.offset[0], h.offset[1]) * 0.1; var B := A
					if h.has("offset2"): B = Vector2(h.offset2[0], h.offset2[1]) * 0.1
					var r := float(h.radius) * 0.1; var best := 9.0; var bn := ""; var cx := 0.0; var bpt := Vector2()
					for b in pts:
						var nm: String = s.names[b]
						if nm.begins_with("lace"): continue
						for q in pts[b]:
							var w: Vector3 = s.out[b] * (q as Vector3); var P := Vector2(w.z, w.y); var c := Geometry2D.get_closest_point_to_segment(P, A, B); var d := P.distance_to(B)
							if d < best: best = d; bn = nm; bpt = P
							if P.distance_to(c) <= r: cx += 1
					msg += "\n      box f%d: nearest to far end %s %.2f away (r %.2f) at (%.1f, %.1f)u, points inside %d" % [f, bn, best, r, bpt.x * 10, bpt.y * 10, cx]
		if an == "ledge_hang": # hands against the ledge corner
			var fj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/fighters/%s/fighter.json" % fid)); s.solve(lib.sample(an, L))
			for hn in ["hand_n", "hand_f"]: var hp: Vector3 = s.out[s.idx[hn]].origin; msg += "  %s (%.1f, %.1f)u" % [hn, hp.z * 10, hp.y * 10]
			msg += "  ledge corner %s" % str(fj.get("ledge_reach"))
		if msg != "": print(an, msg)
	quit()
func _low(s: PoseSolver, bn: Array) -> Array:
	var lo := 9.0; var wn := ""
	for n in bn:
		var i: int = s.idx[n]
		if not pts.has(i): continue
		for q in pts[i]:
			var w: Vector3 = s.out[i] * (q as Vector3); var y := w.y
			if st[1] != 0.0: # same stretch as FighterModel.apply: along a screen angle, around the hip
				var r := Vector2(w.z, w.y - s.hy).rotated(-deg_to_rad(st[0])); var k := 1.0 + float(st[1]); y = s.hy + Vector2(r.x * k, r.y / sqrt(k)).rotated(deg_to_rad(st[0])).y
			if y < lo: lo = y; wn = n
	return [lo, wn]

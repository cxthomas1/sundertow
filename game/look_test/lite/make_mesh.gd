extends SceneTree
## Bodies for the light version: fewer triangles, same shape, same bones and faces. art/shot.sh res://look_test/lite/make_mesh.gd -- <who,who,...>
## The thinning is the one of Godot itself (meshoptimizer, the same that makes its distance steps).
const KEEP := {"skip_stand": 0.45, "skip_kick": 0.45, "high_five": 0.40, "humph": 0.32, "deck": 0.45, "small": 0.35}
func _initialize() -> void:
	await process_frame
	for id: String in OS.get_cmdline_user_args()[0].split(","):
		var n: Node3D
		match id:
			"skip_stand", "skip_kick": n = load("res://look_test/skip/skip.gd").new(id.trim_prefix("skip_"))
			"high_five": n = load("res://look_test/high_five/high_five.gd").new()
			"humph": n = load("res://look_test/humph/humph.gd").new()
			_: n = (load("res://look_test/arena/mesh/%s.glb" % id) as PackedScene).instantiate()
		root.add_child(n); await process_frame; var was := 0; var now := 0
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			if not m.mesh is ArrayMesh or str(m.name).begins_with("@"): continue
			if id.begins_with("skip") and str(m.name) == "gear": continue      # boots and hands carry their shape in the normal picture, which fits only this body: they stay as they are
			var r := thin(m.mesh, KEEP[id] * (1.5 if "hair" in str(m.name) or "head" in str(m.name) or str(m.name) == "skin" else 1.0), id in ["deck", "small"]); was += r[1]; now += r[2]
			ResourceSaver.save(r[0], "res://look_test/lite/mesh/%s_%s.res" % [id, str(m.name).to_lower()], ResourceSaver.FLAG_COMPRESS)
		print(id, " ", was, " -> ", now); n.queue_free()
	quit()
func thin(m: ArrayMesh, keep: float, whole := false) -> Array:
	var out := ArrayMesh.new(); var was := 0; var now := 0; for b in m.get_blend_shape_count(): out.add_blend_shape(m.get_blend_shape_name(b))
	out.blend_shape_mode = m.blend_shape_mode
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s); var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var best := ix; was += ix.size() / 3
		best = PackedInt32Array()
		for part: PackedInt32Array in ([ix] if whole else pieces(a)):      # piece by piece: over the whole, the thinning throws small parts away (a hand, a knee pad)
			var im := ImporterMesh.new(); var pa := a.duplicate(); pa[Mesh.ARRAY_INDEX] = part; im.add_surface(Mesh.PRIMITIVE_TRIANGLES, pa); im.generate_lods(25.0, 60.0, []); var pick_ := part
			for l in im.get_surface_lod_count(0): var q := im.get_surface_lod_indices(0, l); if q.size() >= part.size() * keep * 0.72 and q.size() < pick_.size() and (part.size() > 1500 or im.get_surface_lod_size(0, l) < 0.02): pick_ = q
			best.append_array(pick_)
		now += best.size() / 3; var to := {}; var from := PackedInt32Array(); var ni := PackedInt32Array(); ni.resize(best.size())
		for i in best.size(): var v := best[i]; if not to.has(v): to[v] = from.size(); from.append(v)
		for i in best.size(): ni[i] = to[best[i]]
		var na := pick(a, from, (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()); na[Mesh.ARRAY_INDEX] = ni; var bl := []
		for b: Array in m.surface_get_blend_shape_arrays(s): bl.append(pick(b, from, (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()))
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, na, bl); out.surface_set_material(s, m.surface_get_material(s)); out.surface_set_name(s, m.surface_get_name(s))
	return [out, was, now]
## the separate parts of a surface: triangles that hang together; all small ones go into one piece
func pieces(a: Array) -> Array:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var up := PackedInt32Array(); up.resize(v.size()); var at := {}
	for i in v.size():
		var k := v[i].snapped(Vector3.ONE * 0.00002)
		if not at.has(k): at[k] = i
		up[i] = at[k]
	for t in range(0, ix.size(), 3):
		for j in [1, 2]:
			var r := root_of(up, ix[t]); var o := root_of(up, ix[t + j])
			if o != r: up[o] = r
	var g := {}
	for t in range(0, ix.size(), 3):
		var r := root_of(up, ix[t]); if not g.has(r): g[r] = PackedInt32Array()
		var l: PackedInt32Array = g[r]; l.append_array(PackedInt32Array([ix[t], ix[t + 1], ix[t + 2]])); g[r] = l
	var big := []; var small := PackedInt32Array()
	for r: int in g:
		if (g[r] as PackedInt32Array).size() > 600: big.append(g[r])
		else: small.append_array(g[r])
	if small.size() > 0: big.append(small)
	return big
func root_of(up: PackedInt32Array, i: int) -> int:
	while up[i] != i: i = up[i]
	return i
func pick(a: Array, from: PackedInt32Array, n: int) -> Array:
	var o := []; o.resize(Mesh.ARRAY_MAX)
	for k in a.size():
		if a[k] == null or k == Mesh.ARRAY_INDEX: continue
		var src: Variant = a[k]; var w: int = src.size() / n; var d: Variant = src.duplicate(); d.resize(from.size() * w)
		for i in from.size(): for j in w: d[i * w + j] = src[from[i] * w + j]
		o[k] = d
	return o

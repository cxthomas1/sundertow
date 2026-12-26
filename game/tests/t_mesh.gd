extends RefCounted
## The compact mesh file (art/sculpt/mesh_bin.mjs writes it, src/view/mesh_bin.gd reads it) against the old one, and all meshes of the game.
## tests/data/mesh_1.bin and mesh_2.bin hold the same made-up mesh in both forms. New ones: node art/sculpt/mesh_bin.mjs sample game/tests/data
const MESH_BIN := preload("res://src/view/mesh_bin.gd")
const OLD := "res://tests/data/mesh_1.bin"
const NEW := "res://tests/data/mesh_2.bin"

func _step(path: String) -> float:
	var f := FileAccess.open(path, FileAccess.READ); f.seek(20); var n := f.get_32(); return f.get_buffer(f.get_length() - 24).decompress(n, FileAccess.COMPRESSION_BROTLI).decode_float(16)

func _compare(t: TestRig, a: Array, b: Array, step: float, name: String) -> String:
	if not t.same(b[Mesh.ARRAY_VERTEX].size(), a[Mesh.ARRAY_VERTEX].size(), name + ": vertices"): return ""
	var va: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var vb: PackedVector3Array = b[Mesh.ARRAY_VERTEX]; var na: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var nb: PackedVector3Array = b[Mesh.ARRAY_NORMAL]
	var la: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM0]; var lb: PackedFloat32Array = b[Mesh.ARRAY_CUSTOM0]; var ca: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM1]; var cb: PackedByteArray = b[Mesh.ARRAY_CUSTOM1]; var ma: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM2]; var mb: PackedByteArray = b[Mesh.ARRAY_CUSTOM2]
	var far := 0.0; var lean := 0.0; var place := 0.0; var part := 0.0; var shade := 0.0; var table := 0.0; var local := 0.0
	for i in va.size():
		var d := (va[i] - vb[i]).abs(); far = maxf(far, maxf(d.x, maxf(d.y, d.z))); lean = maxf(lean, na[i].angle_to(nb[i])); part = maxf(part, absf(la[i*4+3] - lb[i*4+3])); shade = maxf(shade, absf(ca[i*4] - cb.decode_half(i * 8)))
		for k in 3: place = maxf(place, absf(la[i*4+k] - lb[i*4+k])); table = maxf(table, absf(ca[i*4+1+k] - cb.decode_half(i * 8 + 2 + k * 2))); local = maxf(local, absf(ma[i*4+k] - mb.decode_half(i * 8 + k * 2)))
	t.check(far <= step * 1.5 + 1e-6, "%s: a point is %.7f away, the step is %.7f" % [name, far, step]); t.check(place <= step * 0.5 + 1e-6, "%s: a local place is %.7f away" % [name, place])
	t.check(rad_to_deg(lean) < 0.12, "%s: a normal leans by %.3f degrees" % [name, rad_to_deg(lean)]); t.check(local < 0.002, "%s: a local normal is off by %.4f" % [name, local])
	t.same(part, 0.0, name + ": parts"); t.check(table < 0.0005, "%s: ink, material or mirror changed by %.4f" % [name, table]); t.check(shade <= 1.0 / 512.0 + 1e-6, "%s: shade is off by %.4f" % [name, shade]); t.same(b[Mesh.ARRAY_INDEX], a[Mesh.ARRAY_INDEX], name + ": triangles")
	return "points within %.6f, normals within %.2f degrees" % [far, rad_to_deg(lean)]

func test_compact_gives_the_same_mesh(t: TestRig) -> String:
	var a := MESH_BIN.arrays(OLD, true); var b := MESH_BIN.arrays(NEW, true); var s := _step(NEW)
	if not t.check(not a.is_empty() and not b.is_empty(), "both forms can be read"): return ""
	t.check(s < 1.0 / 7000.0, "the step fits the largest part: %f" % s); t.same(b[Mesh.ARRAY_BONES], a[Mesh.ARRAY_BONES], "bones"); t.same(b[Mesh.ARRAY_WEIGHTS], a[Mesh.ARRAY_WEIGHTS], "weights")
	t.check(FileAccess.get_file_as_bytes(NEW).size() * 3 < FileAccess.get_file_as_bytes(OLD).size(), "the compact file is much smaller"); return _compare(t, a, b, s, "sample")

## The writer of today, not the one that made the sample. Only where Node is installed.
func test_writer_of_today(t: TestRig) -> String:
	var tool_path := ProjectSettings.globalize_path("res://").path_join("../art/sculpt/mesh_bin.mjs").simplify_path(); var tmp := OS.get_temp_dir().path_join("hg_mesh_%d.bin" % OS.get_process_id())
	if not FileAccess.file_exists(tool_path) or OS.execute("node", ["--version"]) != 0: return "skipped, no Node here"
	DirAccess.copy_absolute(ProjectSettings.globalize_path(OLD), tmp); var out := []; var code := OS.execute("node", [tool_path, "pack", tmp], out, true)
	if t.check(code == 0, "the writer failed: " + str(out)): _compare(t, MESH_BIN.arrays(OLD, true), MESH_BIN.arrays(tmp, true), _step(tmp), "packed now")
	DirAccess.remove_absolute(tmp); return ""

func _files(dir: String) -> PackedStringArray:
	var l := PackedStringArray(); if FileAccess.file_exists(dir + "/model.bin"): l.append(dir)
	for d in DirAccess.get_directories_at(dir): l.append_array(_files(dir + "/" + d))
	return l

func test_all_models_can_be_drawn(t: TestRig) -> String:
	var n := 0; var bytes := 0; var fat: Array[String] = []
	for dir in _files("res://data"):
		var skin := dir.contains("/fighters/"); var a := MESH_BIN.arrays(dir + "/model.bin", skin); n += 1; bytes += FileAccess.get_file_as_bytes(dir + "/model.bin").size()
		if not t.check(not a.is_empty(), dir + " cannot be read"): continue
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var ids: PackedInt32Array = ix.duplicate(); ids.sort(); var lo := Vector3.INF; var hi := -Vector3.INF
		t.check(v.size() > 0 and ids.size() % 3 == 0 and ids[0] >= 0 and ids[-1] < v.size(), dir + ": triangles point at vertices that are not there")
		for p in v: lo = lo.min(p); hi = hi.max(p)
		var size := hi - lo; t.check(size.is_finite() and size.length() > 0.05 and size.length() < 200.0, "%s: size %s" % [dir, size])
		if not a[Mesh.ARRAY_CUSTOM1] is PackedByteArray: fat.append(dir.trim_prefix("res://data/"))
	return "%d models, %.2f MB%s" % [n, bytes / 1e6, "" if fat.is_empty() else ", still in the old, large form: " + ", ".join(fat)]

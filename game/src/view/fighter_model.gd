class_name FighterModel
extends Node3D
## Draws one fighter: loads the sculpted mesh, applies poses, simulates trailing chains, owns the materials. Reads the simulation, never writes to it.

static var _cache := {}          # id -> {mesh, meta}
static var _shaders := {}        # id -> Shader
static var _ink: Shader = null
var id := ""
var meta := {}
var solver := PoseSolver.new()
var mat: ShaderMaterial
var ink: ShaderMaterial
var mi: MeshInstance3D
var skel: RID
var facing := 1
var aura: Array[ShaderMaterial] = []     # outer and inner layer, empty without an aura
var aura_power := 0.6             # 0 = off, 0.6 = resting, 1 = attacking with it
var _aura_at := Vector2.ZERO; var _aura_lean := Vector2(0, 1); var _aura_clock := 0.0
var chains := {}                 # name -> {bones:[idx], len, pts:[Vector3], prev:[...], cfg}
var hidden := {}                 # bone name -> true: collapsed to zero size
var chain_time_scale := 1.0
var floor_y := -1000.0            # world height of the ground under a standing fighter: nothing is drawn or hangs below it
var sole := 0.0                   # height of the ankle over the sole
var turn := 0.0                   # extra body rotation in degrees (thrown fighters)

static func load_model(fid: String) -> Dictionary:
	if _cache.has(fid): return _cache[fid]
	var base := "res://data/fighters/%s/" % fid
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(base + "model.json"))
	var f := FileAccess.open(base + "model.bin", FileAccess.READ)
	f.get_buffer(8); var nv := f.get_32(); var ni := f.get_32()
	var pos := f.get_buffer(nv * 12).to_float32_array(); var nor := f.get_buffer(nv * 12).to_float32_array(); var loc := f.get_buffer(nv * 16).to_float32_array(); var col := f.get_buffer(nv * 16).to_float32_array()
	var bi := f.get_buffer(nv * 16).to_int32_array(); var bw := f.get_buffer(nv * 16).to_float32_array(); var ix := f.get_buffer(ni * 4).to_int32_array()
	var v := PackedVector3Array(); v.resize(nv); var n := PackedVector3Array(); n.resize(nv); var nl := PackedFloat32Array(); nl.resize(nv * 4)
	for i in nv:
		v[i] = Vector3(pos[i*3], pos[i*3+1], pos[i*3+2]); n[i] = Vector3(nor[i*3], nor[i*3+1], nor[i*3+2])
		nl[i*4] = nor[i*3] * col[i*4+3]; nl[i*4+1] = nor[i*3+1]; nl[i*4+2] = nor[i*3+2]
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_CUSTOM0] = loc; a[Mesh.ARRAY_CUSTOM1] = col; a[Mesh.ARRAY_CUSTOM2] = nl; a[Mesh.ARRAY_BONES] = bi; a[Mesh.ARRAY_WEIGHTS] = bw
	# Godot front faces wind clockwise
	for i in range(0, ni, 3): var t := ix[i+1]; ix[i+1] = ix[i+2]; ix[i+2] = t
	a[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new(); var fl := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, fl)
	_cache[fid] = {"mesh": mesh, "meta": m}
	return _cache[fid]

static func _shader(fid: String, paint: String) -> Shader:
	if not _shaders.has(fid):
		var s := Shader.new(); var src := FileAccess.get_file_as_string("res://shaders/toon.gdshader.txt")
		s.code = src.replace("//PAINT", paint if paint != "" else "vec4 paint(int part, vec3 p, vec3 n, int expr){ return vec4(0.0); }"); _shaders[fid] = s
	return _shaders[fid]

func setup(fid: String, palette := 0) -> void:
	id = fid; var d := load_model(fid); meta = d.meta; solver.setup(meta.bones)
	sole = maxf(0.0, solver.rest[solver.idx.foot_n].y)
	mi = MeshInstance3D.new(); mi.mesh = d.mesh; mi.custom_aabb = AABB(Vector3(-4, -4, -4), Vector3(8, 8, 8)); add_child(mi)
	mat = ShaderMaterial.new(); mat.shader = _shader(fid, meta.get("paint", ""))
	if _ink == null: _ink = load("res://shaders/ink.gdshader")
	ink = ShaderMaterial.new(); ink.shader = _ink; mat.next_pass = ink; mi.material_override = mat
	if meta.has("aura") and meta.aura != null: # the giant's power shows round this part
		var on := PackedInt32Array(); on.resize(96)
		for i in meta.get("tags", {}).get(meta.aura.tag, []):
			if not (meta.parts[int(i)] in meta.aura.get("without", [])): on[int(i)] = 1
		for k in 2:
			var am := ShaderMaterial.new(); am.shader = load("res://shaders/aura.gdshader"); am.set_shader_parameter("aura_part", on); am.set_shader_parameter("push", 0.34 - 0.08 * k); aura.append(am)
		ink.next_pass = aura[0]; aura[0].next_pass = aura[1]
	set_palette(palette)
	var l: Dictionary = meta.get("light", {})
	if l.has("key"): mat.set_shader_parameter("key_dir", Vector3(l.key[0], l.key[1], l.key[2]))
	skel = RenderingServer.skeleton_create(); RenderingServer.skeleton_allocate_data(skel, solver.names.size()); _attach(); mi.tree_entered.connect(_attach)
	for cn in meta.get("chains", {}):
		var c: Dictionary = meta.chains[cn]; var ids := []
		for b in c.bones: ids.append(solver.idx[b])
		chains[cn] = {"bones": ids, "len": float(c.len), "pts": [], "prev": [], "cfg": c}

var _off := PackedInt32Array()
## Show or hide all parts with a tag from the model file (for example "boot" / "noboot").
func set_tag_visible(tag: String, on: bool) -> void:
	if _off.is_empty(): _off.resize(96)
	for i in meta.get("tags", {}).get(tag, []): _off[int(i)] = 0 if on else 1
	mat.set_shader_parameter("part_off", _off); ink.set_shader_parameter("part_off", _off)
func has_tag(tag: String) -> bool: return meta.get("tags", {}).has(tag)

## Full-body colour flash (rgb in linear light, amount 0..1).
func set_flash(c: Color, a: float) -> void:
	var v := Vector4(c.r, c.g, c.b, a); mat.set_shader_parameter("flash", v); ink.set_shader_parameter("flash", v)

func set_palette(k: int) -> void:
	var pals: Array = meta.get("palettes", []); var ms: Array = pals[k % pals.size()].materials if pals.size() > 0 else meta.materials
	var g := {"base": PackedVector3Array(), "s1": PackedVector3Array(), "s2": PackedVector3Array(), "hi": PackedVector3Array(), "line": PackedVector3Array()}; var ty := PackedInt32Array()
	for i in 24:
		var m: Dictionary = ms[mini(i, ms.size() - 1)]
		for key in g: g[key].append(Vector3(m[key][0], m[key][1], m[key][2]))
		ty.append(int(m.type))
	for key in g: mat.set_shader_parameter(key + "_c", g[key])
	if not aura.is_empty():
		var own = pals[k % pals.size()].get("aura") if pals.size() > 0 else null; var gl := Color(str(own) if own != null else str(meta.aura.color)).srgb_to_linear(); var gc := Vector3(gl.r, gl.g, gl.b)
		aura[0].set_shader_parameter("col", gc); aura[1].set_shader_parameter("col", gc.lerp(Vector3.ONE, 0.72))
	mat.set_shader_parameter("type_c", ty); ink.set_shader_parameter("line_c", g.line)

## MeshInstance3D drops a hand-made skeleton when it enters the tree, so attach again each time.
func _attach() -> void: RenderingServer.instance_attach_skeleton(mi.get_instance(), skel)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and skel.is_valid(): RenderingServer.free_rid(skel)

const TURN := Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)) # model -> world: front to +x, near side to +z

## Apply a pose dictionary (already merged with the defaults). simulate: advance trailing parts by one tick.
func apply(p: Dictionary, simulate := true) -> void:
	solver.solve(p)
	var st: Array = p.get("st", [0, 0]); var stretch := Basis()
	if st[1] != 0.0: # squash and stretch along a screen angle, volume kept
		var an := deg_to_rad(st[0]); var r := Basis(Vector3.BACK, an); var k := 1.0 + float(st[1]); stretch = r * Basis.from_scale(Vector3(k, 1.0 / sqrt(k), 1.0 / sqrt(k))) * r.inverse()
	var piv := Vector3(0, solver.hy, 0)
	mi.transform = Transform3D(Basis.from_scale(Vector3(facing, 1, 1)) * stretch * TURN, Vector3()) ; mi.position = piv - (Basis.from_scale(Vector3(facing, 1, 1)) * stretch * TURN) * piv
	if turn != 0.0: var rb := Basis(Vector3.BACK, deg_to_rad(turn)); mi.transform = Transform3D(rb, piv - rb * piv) * mi.transform
	mat.set_shader_parameter("floor_y", floor_y); ink.set_shader_parameter("floor_y", floor_y)
	_chains(p, simulate); _aura(simulate)
	mat.set_shader_parameter("u_expr", _expr(p.get("x", 0)))
	for i in solver.out.size():
		var t := solver.out[i]
		if hidden.has(solver.names[i]): t.basis = Basis.from_scale(Vector3.ONE * 0.0001)
		RenderingServer.skeleton_bone_set_transform(skel, i, t * solver.inv_rest[i])

func _aura(simulate: bool) -> void:
	if aura.is_empty(): return
	var g := mi.global_transform if mi.is_inside_tree() else mi.transform; var o := g * solver.out[solver.idx.foot_n].origin; var at := Vector2(o.x, o.y)
	if simulate and chain_time_scale > 0.5: # flames lean away from the motion, and change shape every third frame like drawn ones
		var v := (at - _aura_at).limit_length(0.5); _aura_lean = _aura_lean.lerp((Vector2(-0.75 * facing, 0.75) - v * 14.0).normalized(), 0.35); _aura_clock += 1.0
	var fw := (g.basis * solver.out[solver.idx.foot_n].basis * Vector3(0, -0.02, 0.07)); var heart := at + Vector2(fw.x, fw.y)
	_aura_at = at; var c := floorf(_aura_clock / 3.0) * 1.1; var k := aura_power
	for i in 2:
		var m := aura[i]; m.set_shader_parameter("clock", c + i * 0.7); m.set_shader_parameter("lean", _aura_lean); m.set_shader_parameter("heart", heart); m.set_shader_parameter("power", k); m.set_shader_parameter("floor_y", floor_y)
		m.set_shader_parameter("size", 0.046 if i == 0 else 0.024); m.set_shader_parameter("tip", 0.34 if i == 0 else 0.17)

const EXPR := {"idle": 0, "attack": 1, "hurt": 2, "ko": 3, "happy": 4, "blink": 5, "shout": 6}
func _expr(x) -> int: return EXPR.get(x, 0) if x is String else int(x)

func _chains(p: Dictionary, simulate: bool) -> void:
	var g := mi.global_transform if mi.is_inside_tree() else mi.transform
	for cn in chains:
		var c: Dictionary = chains[cn]; var ids: Array = c.bones; var cfg: Dictionary = c.cfg; var n := ids.size(); var root: int = ids[0]; var par: int = solver.parent[root]
		var anchor := g * (solver.out[par] * (solver.rest[root] - solver.rest[par])); var L: float = c.len
		var ch = p.get("ch"); var hint = null
		if ch is Array: hint = ch
		elif ch is Dictionary: hint = ch.get(cn)
		var dirs := []; var hd: Array = hint if hint != null else cfg.get("rest", [-0.6, -0.8, 0, 0])
		var ang := 0.0
		for i in n: dirs.append((g.basis * PoseSolver.fun(hd.slice(0, 3)).rotated(Vector3.RIGHT, -deg_to_rad(ang))).normalized()); ang += float(hd[3]) if hd.size() > 3 else 0.0
		if c.pts.size() != n + 1 or (c.pts[0] as Vector3).distance_to(anchor) > 3.0:
			c.pts = [anchor]; for i in n: c.pts.append(c.pts[i] + dirs[i] * L)
			c.prev = c.pts.duplicate()
		var pts: Array = c.pts; var prev: Array = c.prev
		if simulate and chain_time_scale > 0.0:
			var k := (0.30 if hint != null else float(cfg.get("stiff", 0.10))) ; var dr := 1.0 - float(cfg.get("drag", 0.10)); var gv := Vector3(0, -float(cfg.get("gravity", 0.6)) * 0.012, 0)
			pts[0] = anchor
			for i in range(1, n + 1):
				var cur: Vector3 = pts[i]; var vel := (cur - (prev[i] as Vector3)) * dr; prev[i] = cur; pts[i] = cur + (vel + gv) * chain_time_scale
				pts[i] = (pts[i] as Vector3).lerp((pts[i-1] as Vector3) + (dirs[i-1] as Vector3) * L, k * chain_time_scale)
			for it in 3:
				for i in range(1, n + 1):
					var d: Vector3 = pts[i] - pts[i-1]; pts[i] = pts[i-1] + d.normalized() * L
					if pts[i].y < floor_y + 0.03: pts[i].y = floor_y + 0.03
		else:
			var off: Vector3 = anchor - pts[0]
			for i in n + 1: pts[i] += off; prev[i] += off
		var gi := g.affine_inverse(); var up := Vector3(0, 1, 0.2)
		for i in n:
			var a := gi * (pts[i] as Vector3); var b := gi * (pts[i+1] as Vector3); solver.out[ids[i]] = Transform3D(PoseSolver.limb(b - a, up), a)

func bone_global(bn: String) -> Transform3D: return mi.global_transform * solver.out[solver.idx[bn]]
func reset_chains() -> void: for c in chains.values(): c.pts = []

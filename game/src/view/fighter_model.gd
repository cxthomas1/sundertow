class_name FighterModel
extends Node3D
## Draws one fighter: loads the sculpted mesh, applies poses, simulates trailing chains, owns the materials. Reads the simulation, never writes to it.

const MESH_BIN := preload("res://src/view/mesh_bin.gd")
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
var aura: ShaderMaterial = null   # flames of the giant's power round one part, null without
var aura_power := 0.7             # 0 = off, 0.7 = resting, 1 = attacking with it, 1.5 = Go Big
var aura_back := 0.0              # how much further behind the body the flames stand (world units), so that they never cover the one who is struck
var _aura_card: MeshInstance3D = null; var _aura_bone := 0; var _aura_mid := Vector3.ZERO; var _aura_long := Vector3.ZERO; var _aura_high := Vector3.ZERO; var _aura_d := {}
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
	var mesh: ArrayMesh = MESH_BIN.load_mesh(base + "model.bin", true).get("mesh")     # reads the old and the compact file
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
	var au := aura_data(fid, meta)
	if not au.is_empty() and solver.idx.has(au.bone): _make_aura(au)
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
	for m: ShaderMaterial in [_xray, _rim]: if m != null: m.set_shader_parameter("part_off", _off)
func has_tag(tag: String) -> bool: return meta.get("tags", {}).has(tag)

## Full-body colour flash (rgb in linear light, amount 0..1).
func set_flash(c: Color, a: float) -> void:
	var v := Vector4(c.r, c.g, c.b, a); mat.set_shader_parameter("flash", v); ink.set_shader_parameter("flash", v)

## Struck: for as long as it is set the body is drawn in three flat tones of one strong colour, the ink line stays. amount 0 = off.
func set_pop(c: Color, a: float) -> void: var l := c.srgb_to_linear(); mat.set_shader_parameter("pop", Vector4(l.r, l.g, l.b, a))
## Colour of the ink line for a moment (protected fighters). amount 0 = ink.
func set_line(c: Color, a: float) -> void: var l := c.srgb_to_linear(); ink.set_shader_parameter("line", Vector4(l.r, l.g, l.b, a))
## Draw what is hidden behind the stage in this colour. A third pass over the mesh, so only while something can be in the way.
func set_xray(on: bool, c := Color.WHITE) -> void:
	if on == _xray_on: return
	if on and _xray == null: _xray = ShaderMaterial.new(); _xray.shader = load("res://shaders/xray.gdshader"); _xray.render_priority = 30
	if on: _xray.set_shader_parameter("col", Vector3(c.r, c.g, c.b))
	_xray_on = on; _chain_passes()
## The thin pale line outside the ink, px wide, for a dark picture behind. 0 = none, and then it costs nothing.
func set_rim(c: Color, px: float, ink_px: float) -> void:
	var on := px > 0.05
	if on and _rim == null: _rim = ShaderMaterial.new(); _rim.shader = load("res://shaders/rim.gdshader"); _rim.render_priority = 20
	if on: var l := c.srgb_to_linear(); _rim.set_shader_parameter("col", Vector3(l.r, l.g, l.b)); _rim.set_shader_parameter("px", px); _rim.set_shader_parameter("width_px", ink_px)
	if on != _rim_on: _rim_on = on; _chain_passes()
var _xray: ShaderMaterial = null; var _rim: ShaderMaterial = null; var _xray_on := false; var _rim_on := false
func _chain_passes() -> void:
	var last := ink; ink.next_pass = null
	for q: Array in [[_rim, _rim_on], [_xray, _xray_on]]:
		if not q[1]: continue
		var m: ShaderMaterial = q[0]; m.next_pass = null; m.set_shader_parameter("part_off", _off if _off.size() == 96 else PackedInt32Array(range(96).map(func(_i: int) -> int: return 0))); last.next_pass = m; last = m

## The close-up of an ultimate draws only what is on its own layer: this fighter and the dark picture behind.
func set_alone(on: bool) -> void:
	for m: MeshInstance3D in [mi, _aura_card]: if m != null: m.layers = 1 | (CLOSE_LAYER if on else 0)
const CLOSE_LAYER := 1 << 18

func set_palette(k: int) -> void:
	var pals: Array = meta.get("palettes", []); var ms: Array = pals[k % pals.size()].materials if pals.size() > 0 else meta.materials
	var g := {"base": PackedVector3Array(), "s1": PackedVector3Array(), "s2": PackedVector3Array(), "hi": PackedVector3Array(), "line": PackedVector3Array()}; var ty := PackedInt32Array()
	for i in 24:
		var m: Dictionary = ms[mini(i, ms.size() - 1)]
		for key in g: g[key].append(Vector3(m[key][0], m[key][1], m[key][2]))
		ty.append(int(m.type))
	for key in g: mat.set_shader_parameter(key + "_c", g[key])
	if aura != null:
		var own = pals[k % pals.size()].get("aura") if pals.size() > 0 else null; var gl := Color(str(own) if own != null else str((_aura_d.colors as Array)[k % (_aura_d.colors as Array).size()] if _aura_d.has("colors") else _aura_d.color)).srgb_to_linear(); var gc := Vector3(gl.r, gl.g, gl.b)
		aura.set_shader_parameter("col", gc); aura.set_shader_parameter("core", Vector3(pow(gc.x, 0.35), pow(gc.y, 0.35), pow(gc.z, 0.35)).lerp(Vector3.ONE, 0.30))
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
	if _xray_on: _xray.set_shader_parameter("floor_y", floor_y)
	if _rim_on: _rim.set_shader_parameter("floor_y", floor_y)
	_chains(p, simulate); _aura(simulate)
	mat.set_shader_parameter("u_expr", _expr(p.get("x", 0)))
	for i in solver.out.size():
		var t := solver.out[i]
		if hidden.has(solver.names[i]): t.basis = Basis.from_scale(Vector3.ONE * 0.0001)
		RenderingServer.skeleton_bone_set_transform(skel, i, t * solver.inv_rest[i])

## Everything about the fire of one fighter: data/aura.json `default`, then `aura` of the model file, then its own entry in data/aura.json. {} = none.
static var _aura_all := {}
static func aura_data(fid: String, m: Dictionary) -> Dictionary:
	if _aura_all.is_empty(): _aura_all = JSON.parse_string(FileAccess.get_file_as_string("res://data/aura.json"))
	var own: Variant = m.get("aura")
	if own == null and not _aura_all.has(fid): return {}
	var d: Dictionary = (_aura_all.default as Dictionary).duplicate(true)
	for o: Variant in [own, _aura_all.get(fid)]:
		if not o is Dictionary: continue
		for k: String in o:
			if d.get(k) is Dictionary: d[k].merge(o[k], true)
			else: d[k] = o[k]
	return d

## The card the fire is drawn on, and the size of the part it burns round, measured in the rest pose.
func _make_aura(d: Dictionary) -> void:
	_aura_bone = solver.idx[d.bone]; _aura_d = d; var box := AABB()
	if d.has("box"): var b := Vector3(d.box[0], d.box[1], d.box[2]); var c := Vector3(d.at[0], d.at[1], d.at[2]) if d.has("at") else Vector3.ZERO; box = AABB(c - b, b * 2.0)
	else:
		var on := {}; var first := true
		for i in meta.get("tags", {}).get(d.tag, []):
			if not (meta.parts[int(i)] in d.without): on[int(i)] = true
		var ar := (mi.mesh as ArrayMesh).surface_get_arrays(0); var vs: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var part: PackedFloat32Array = ar[Mesh.ARRAY_CUSTOM0]; var bi = ar[Mesh.ARRAY_BONES]
		for i in range(0, vs.size(), 7):
			if (not on.is_empty() and not on.has(int(part[i * 4 + 3] + 0.5))) or int(bi[i * 4]) != _aura_bone: continue      # no tag: the whole bone
			var v := vs[i] - solver.rest[_aura_bone]
			if first: box = AABB(v, Vector3.ZERO); first = false
			box = box.expand(v)
	_aura_mid = box.get_center(); var k := box.size.max_axis_index(); _aura_long = Vector3.ZERO; _aura_long[k] = box.size[k] * 0.5; var q := 1 if k != 1 else 2; _aura_high = Vector3.ZERO; _aura_high[q] = box.size[q] * 0.5
	aura = ShaderMaterial.new(); aura.shader = load("res://shaders/aura.gdshader"); var qm := QuadMesh.new(); qm.size = Vector2.ONE
	_aura_card = MeshInstance3D.new(); _aura_card.mesh = qm; _aura_card.material_override = aura; _aura_card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _aura_card.visible = false; add_child(_aura_card)

## At rest one main tongue and small ones beside it, drawn on sixes; wild on threes when she strikes with the part. In between both lists are mixed.
func _aura(simulate: bool) -> void:
	if aura == null: return
	_aura_card.visible = aura_power > 0.01
	if not _aura_card.visible: return
	var out := global_transform if is_inside_tree() else transform; var t := mi.transform * solver.out[_aura_bone]; var m := t * _aura_mid; var w := out * m; var at := Vector2(w.x, w.y); var a := t.basis * _aura_long; var h := t.basis * _aura_high; var size := t.basis.y.length(); var wild := clampf((aura_power - 0.7) / 0.3, 0.0, 1.0)
	var r: Dictionary = _aura_d.rest; var s: Dictionary = _aura_d.strike; var num := func(k: String) -> float: return lerpf(r[k], s[k], wild)
	if simulate and chain_time_scale > 0.5: # the fire leans away from the motion
		var v := (at - _aura_at).limit_length(0.5); _aura_lean = _aura_lean.lerp((Vector2(-0.22 * facing, 1.0) - v * (7.0 + 7.0 * wild)).normalized(), 0.3).normalized(); _aura_clock += 1.0
	_aura_at = at; var near: Dictionary = s if wild > 0.5 else r; var pic := floorf(_aura_clock / float(near.step)); var pc: Array = near.piece; var nth := fposmod(pic, float(pc[0])); var bit := nth / maxf(1.0, float(pc[1]) - 1.0) if nth < float(pc[1]) and pic >= float(pc[0]) else -1.0
	var fire := pow(size, 0.45) * minf(aura_power / 0.7, 1.45 if wild > 0.0 else 1.0); var tall: float = num.call("tall") * fire; var root := Vector2(a.x, a.y) * float(_aura_d.root[0]) + Vector2(h.x, h.y) * float(_aura_d.root[1]); var reach := 2.0 * (a.length() + tall * 1.75)
	var tg := PackedVector4Array(); tg.resize(6); var n := mini(6, maxi(r.tongues.size(), s.tongues.size()))
	for i in n: var p := _tongue(r.tongues, i).lerp(_tongue(s.tongues, i), wild); p.w = deg_to_rad(p.w); tg[i] = p
	var l := out.basis.inverse() * Vector3(_aura_lean.x, _aura_lean.y, 0.0); _aura_card.transform = Transform3D(Basis.from_scale(Vector3(reach, reach, 1.0)), Vector3(m.x, m.y, m.z - float(num.call("behind")) * size - aura_back))
	var th := absf(h.y) + absf(h.x)
	for q: Array in [["reach", reach], ["root", root], ["axis", Vector2(a.x, a.y)], ["thick", th * 0.80], ["tongue", tg], ["count", n], ["lean", Vector2(l.x, l.y)], ["side", float(facing)], ["tall", tall], ["wide", num.call("wide") * pow(size, 0.75)], ["curl", num.call("curl")], ["sway", num.call("sway")], ["clock", pic * (0.9 + 0.5 * wild)], ["hug", num.call("hug") * size], ["along", num.call("along")], ["wild", wild], ["piece", bit], ["floor_y", floor_y]]: aura.set_shader_parameter(q[0], q[1])
static func _tongue(l: Array, i: int) -> Vector4: return Vector4(l[i][0], l[i][1], l[i][2], l[i][3]) if i < l.size() else Vector4(l[0][0], 0.0, 0.4, 0.0)      # one that is not there yet grows out of the root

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

## Go Big: bones grow by k times their share (parts: bone -> share, fighter.json "big_bones"). A swollen foot stands on its sole and no part of it goes into the floor.
func swell(pose: Dictionary, k: float, parts: Dictionary, grounded: bool) -> void:
	var sc: Dictionary = (pose.get("sc", {}) as Dictionary).duplicate()
	for b in parts: sc[b] = float(sc.get(b, 1.0)) * (1.0 + (k - 1.0) * float(parts[b]))
	pose.sc = sc
	if not grounded: return
	for s in ["n", "f"]:
		var g := float(sc.get("foot_" + s, 1.0)); var ft: Array = pose["f" + s]
		if g <= 1.01: continue
		if ft[1] < 0.35: ft = [ft[0], maxf(ft[1], (g - 1.0) * sole / solver.leg), ft[2]]; pose["f" + s] = ft
		for i in 3: # the leg lifts it, and the hip follows as far as it can
			solver.solve(pose); var low := lowest("foot_" + s)
			if low > -0.02: break
			var lift := -low / solver.leg; ft = pose["f" + s]; pose["f" + s] = [ft[0], ft[1] + lift, ft[2]]; var hip: Array = pose.p; pose.p = [hip[0], maxf(hip[1], minf(hip[1] + lift, 0.98)), hip[2]]

## Lowest point of the skin of one bone in the pose just solved, in world units over the feet.
var _skin := {}
func lowest(bn: String) -> float:
	var b: int = solver.idx[bn]
	if not _skin.has(bn):
		var ar := (mi.mesh as ArrayMesh).surface_get_arrays(0); var vs: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var bi = ar[Mesh.ARRAY_BONES]; var bw = ar[Mesh.ARRAY_WEIGHTS]; var pt := PackedVector3Array()
		for i in range(0, vs.size(), 23):
			for q in 4:
				if int(bi[i * 4 + q]) == b and bw[i * 4 + q] > 0.6: pt.append(vs[i] - solver.rest[b])
		_skin[bn] = pt
	var lo := 99.0; var t: Transform3D = solver.out[b]
	for v: Vector3 in _skin[bn]: lo = minf(lo, (t * v).y)
	return lo

func bone_global(bn: String) -> Transform3D: return mi.global_transform * solver.out[solver.idx[bn]]
func reset_chains() -> void: for c in chains.values(): c.pts = []

extends StageView
## The Ice Road: a landing deck glides over the ring of a striped giant planet while a small white star rises behind it. The ice of the ring turns into a road of light.
## Two parts. The arena stands in the world and is one mesh with an outline. Everything else is the far picture: real bodies, a ball and a flat ring, seen through a lens of its own.
## It hangs on the camera, so planet and ring keep their size while the arena shrinks before them, and moves a little against it, near ice more than the planet.
## Everything moves on the tick counter t, so pictures repeat exactly. Meshes: art/props/arena_b/build.mjs. Maps: art/props/arena_b/maps.py. Shaders: shaders/arena_b*.

const DIR := "res://data/props/arena_b/"
const MESH_BIN := preload("res://src/view/mesh_bin.gd")
const SIZE := 50.0                      # Godot units for one radius of the planet. Only the depth order depends on it
const SHIFT := 0.00024                  # how far (in radii) the eye moves through the far picture when the camera moves 1 u
const NEAREST := 0.60; const FARTHEST := 9.0      # depths of the far picture in radii, laid between 62 and 396 Godot units
const PIECES := 240                     # loose ice on the ring
static var _files := {}                 # the numbers and pictures stay loaded: title screen and match use the same ones
var t := 0
var far := Node3D.new()
var mats: Array[ShaderMaterial] = []    # all that need the time
var eyes: Array[ShaderMaterial] = []    # all that need to know where the eye is
var deck_m: ShaderMaterial; var ink_m: ShaderMaterial; var glow_m: ShaderMaterial; var near_m: ShaderMaterial; var planet_m: ShaderMaterial
var near_ice: MultiMeshInstance3D
var beat := 0.0
var _g := {}; var _dark := 0.0; var _tris := 0

func setup(sim_stage: SimStage) -> void:
	super(sim_stage); rim = 1.0; _load(); _g = _files.far; add_child(far)
	var c := _v(_g.c); var maps: Dictionary = _files.maps; var info: Dictionary = _files.info; var span := Vector2(info.ri, info.ro)
	var basis3 := {"nrm": _v(_g.nrm), "ax": _v(_g.ax), "az": _v(_g.az), "sun": _v(_g.sun), "star": _v(_g.star)}
	_mesh("sky", _sky(), "space", {"grain": maps.grain, "star": Vector2(_g.star_px[0], _g.star_px[1])}, Vector3.ZERO)
	_mesh("things", null, "things", basis3.merged({"centre": c, "burst": Vector3((_g.burst_px[0] - 960.0) / _g.f, (540.0 - _g.burst_px[1]) / _g.f, -1.0)}), Vector3.ZERO)
	planet_m = _mesh("planet", null, "planet", basis3.merged({"field": maps.field, "bands": maps.bands, "grain": maps.grain, "glow": _v(_g.glow), "span": Vector4(info.s0, info.s1, info.t0, info.t1)}), c); eyes.append(planet_m)
	for k: String in ["ring", "veil"]: var m := _mesh(k, null, k, basis3.merged({"lanes": maps.lanes, "grain": maps.grain, "span": span}), c); eyes.append(m); if k == "veil": m.render_priority = -21
	_mesh("air", null, "air", {}, c).render_priority = -20
	_ice()
	deck_m = _mesh("deck", null, "deck", {}, Vector3.ZERO, self); ink_m = _material("ink", {}); mats.erase(ink_m); deck_m.next_pass = ink_m; glow_m = _mesh("glow", null, "glow", {}, Vector3.ZERO, self); mats.erase(glow_m); glow_m.render_priority = -5
	_move()

static func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])

static func _load() -> void:
	if not _files.is_empty(): return
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + "maps.json")); var raw := FileAccess.get_file_as_bytes(DIR + "maps.bin").decompress(int(info.size), FileAccess.COMPRESSION_DEFLATE); var maps := {}
	for k: String in info.maps:
		var m: Array = info.maps[k]; var im := Image.create_from_data(m[0], m[1], false, Image.FORMAT_RH if m[2] == "rh" else Image.FORMAT_RGBA8, raw.slice(int(m[3]), int(m[3]) + int(m[4])))
		if k in ["bands", "lanes", "grain"]: im.generate_mipmaps()
		maps[k] = ImageTexture.create_from_image(im)
	_files = {"info": info, "maps": maps, "far": JSON.parse_string(FileAccess.get_file_as_string(DIR + "far.json"))}

func _material(sh: String, o: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/arena_b_%s.gdshader" % sh); for k in o: m.set_shader_parameter(k, o[k])
	var a := 1.0 / (SIZE * NEAREST); var b := 1.0 / (SIZE * FARTHEST); var k2 := (1.0 / 62.0 - 1.0 / 396.0) / (a - b); m.set_shader_parameter("far_k", Vector2(1.0 / 396.0 - k2 * b, k2)); mats.append(m); return m

func _mesh(id: String, mesh: Mesh, sh: String, o: Dictionary, at: Vector3, to: Node3D = far) -> ShaderMaterial:
	var mi := MeshInstance3D.new(); mi.name = id
	if mesh == null: var d: Dictionary = MESH_BIN.load_mesh(DIR + id + ".bin", false); mi.mesh = d.mesh; _tris += int(d.tris)
	else: mi.mesh = mesh
	mi.material_override = _material(sh, o); mi.position = at; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if to == far: mi.custom_aabb = AABB(Vector3.ONE * -8.0, Vector3.ONE * 16.0)
	to.add_child(mi); return mi.material_override

## The far wall of space, wide enough for the widest window. UV = pixels of the painted picture.
func _sky() -> ArrayMesh:
	var m := ArrayMesh.new(); var a := []; a.resize(Mesh.ARRAY_MAX); var v := PackedVector3Array(); var u := PackedVector2Array(); var d := 8.0
	for p: Vector2 in [Vector2(-900, -300), Vector2(2820, -300), Vector2(2820, 1380), Vector2(-900, 1380)]: v.append(Vector3((p.x - 960.0) / _g.f * d, (540.0 - p.y) / _g.f * d, -d)); u.append(p)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3]); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); _tris += 2; return m

## Loose ice: one stone, many copies. On the ring they stand where the eye looks (190 to 10 degrees), under the arena there are ten large ones.
func _ice() -> void:
	var stone: Dictionary = MESH_BIN.load_mesh(DIR + "stone.bin", false); var g := RandomNumberGenerator.new(); g.seed = 77; var arc := Vector3(deg_to_rad(192.0), deg_to_rad(182.0), 0.028)
	for near in [false, true]:
		var n := 10 if near else PIECES; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = stone.mesh; mm.instance_count = n; _tris += int(stone.tris) * n
		for i in n:
			mm.set_instance_transform(i, Transform3D.IDENTITY)
			if near: mm.set_instance_custom_data(i, Color(-250.0 + 53.0 * i + g.randf_range(-14, 14), g.randf_range(-62.0, -44.0), g.randf_range(-34.0, -10.0), g.randf_range(2.6, 6.0)))
			else:
				var r := 1.375 + 0.86 * pow(g.randf(), 1.25); if r > 1.85 and r < 1.945: r += 0.10
				mm.set_instance_custom_data(i, Color(r, arc.y * (i + g.randf()) / n, 0.0030 + 0.0125 * pow(g.randf(), 2.8), g.randf()))
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m := _material("ice", {"is_near": near, "nrm": _v(_g.nrm), "ax": _v(_g.ax), "az": _v(_g.az), "sun": _v(_g.sun), "star": _v(_g.star), "arc": arc}); mi.material_override = m
		if near: mi.custom_aabb = AABB(Vector3(-40, -12, -6), Vector3(80, 12, 12)); near_ice = mi; near_m = m; add_child(mi)
		else: mi.custom_aabb = AABB(Vector3.ONE * -8.0, Vector3.ONE * 16.0); mi.position = _v(_g.c); eyes.append(m); far.add_child(mi)

func tick(sim) -> void:
	t += 1; beat = maxf(0.0, beat - 0.035); _shades(sim); _move()
	if sim != null and not sim.fighters.is_empty():      # one line width for all, until the view asks rim_at() for each fighter
		var sum := 0.0; var n := 0
		for f in sim.fighters: if not f.dead: sum += rim_at(f.pos + Vector2(0, 8)); n += 1
		if n > 0: rim = lerpf(rim, sum / n, 0.12)

## Width of the pale line a fighter at p (in u) needs: 1 (0.12 u) in front of the bright planet, 2.4 (0.28 u) in front of space, ring, storm and night.
func rim_at(p: Vector2) -> float:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null: return 1.0
	var k := 1080.0 / (2.0 * cam.global_position.z * tan(deg_to_rad(cam.fov * 0.5)) * 10.0); var s := Vector2(960.0 + (p.x - cam.global_position.x * 10.0) * k, 540.0 - (p.y - cam.global_position.y * 10.0) * k)
	var inside := 752.0 - s.distance_to(Vector2(1105, 640)); var day := 1700.0 - maxf(0.0, s.y - 560.0) * 0.32 - s.x; var calm := s.y - (90.0 + maxf(0.0, s.x - 1150.0) * 0.28)      # edge of the disc, line of dusk, foot of the storm
	return lerpf(2.4, 1.0, clampf(minf(inside, minf(day, calm)) / 70.0 + 0.4, 0.0, 1.0))

## The far picture follows the camera. All motion is a function of the counter t.
func _move() -> void:
	var s := t / 60.0
	for m in mats: m.set_shader_parameter("u_t", s)
	planet_m.set_shader_parameter("drift", fposmod(0.31 + s * 0.00135, 1.0)); deck_m.set_shader_parameter("beat", Vector4(beat, 0, 0, 0)); glow_m.set_shader_parameter("power", 0.62 + 0.03 * sin(s * 1.1) + 0.30 * beat)
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null: return
	var k := tan(deg_to_rad(cam.fov * 0.5)) / tan(deg_to_rad(17.0)); var h := 2.0 * cam.global_position.z * tan(deg_to_rad(cam.fov * 0.5)) * 10.0
	var eye := Vector3(cam.global_position.x * 10.0 * SHIFT, (cam.global_position.y * 10.0 - 28.0) * SHIFT, clampf((h - 100.0) * 0.0005, -0.03, 0.05))
	far.transform = Transform3D(Basis.from_scale(Vector3(k * SIZE, k * SIZE, SIZE)), cam.global_position - Vector3(eye.x * k, eye.y * k, eye.z) * SIZE)
	for m in eyes: m.set_shader_parameter("eye", eye - _v(_g.c))
	ink_m.set_shader_parameter("w", clampf(0.26, 1.3 * h / _screen_h(), 0.34) * 0.1)
func _screen_h() -> float: return maxf(200.0, float((get_viewport() as Viewport).get_visible_rect().size.y))

## A flat shadow on whatever lies under each fighter: it says where somebody in the air will land.
func _shades(sim) -> void:
	var a := PackedVector4Array(); a.resize(4)
	if sim != null and stage != null:
		for i in mini(4, sim.fighters.size()):
			var f = sim.fighters[i]
			if f.dead: continue
			var y := -INF
			for p: Dictionary in stage.platforms: if f.pos.x > p.x0 and f.pos.x < p.x1 and p.y <= f.pos.y + 0.5: y = maxf(y, p.y)
			for p: Dictionary in stage.ground: if f.pos.x > p.x0 and f.pos.x < p.x1 and p.y <= f.pos.y + 0.5: y = maxf(y, p.y)
			if y > -INF: var up := clampf((f.pos.y - y) / 60.0, 0.0, 1.0); a[i] = Vector4(f.pos.x, y, lerpf(8.0, 3.5, up), lerpf(1.0, 0.45, up))
	deck_m.set_shader_parameter("shade", a)

func react(e: Dictionary) -> void:
	match e.type:
		"hit": if int(e.get("level", 0)) >= 3: beat = maxf(beat, 0.6)
		"ko", "final_hit": beat = 1.0

func set_dark(a: float, c: Color) -> void:
	if a == _dark: return
	_dark = a; var v := Vector4(c.r, c.g, c.b, a * 0.62)
	for m: ShaderMaterial in [deck_m, ink_m, near_m]: m.set_shader_parameter("calm", v)
	near_ice.visible = a < 0.5; far.visible = a < 0.99      # behind the closed dark picture nothing has to be drawn

func report() -> String: return "%d triangles, %d pieces of ice" % [_tris, PIECES]

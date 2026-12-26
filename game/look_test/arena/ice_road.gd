extends Node3D
## Look test: The Ice Road with real materials and light. Same places as game/data/stages/arena_b.json, 1 u = 0.1 Godot units, floor at y 0, fight at z 0.
## Use:  var a = load("res://look_test/arena/ice_road.gd").new(); viewport.add_child(a); a.setup(); a.view(Vector2(0, 28), 108); then put fighters in with a.enter(node, feet).
## Everything runs in the Compatibility renderer (WebGL 2). Pictures and meshes come from make/*.py. How to put a fighter in: ../README.md

const DIR := "res://look_test/arena/"
const Q := preload("res://look_test/quality.gd")
const FOV := 20.0                       # the lens of the match camera, game/data/camera.json
const SIZE := 50.0                      # one radius of the planet in Godot units
const SHIFT := 0.00024                  # how far the eye moves through the far picture when the camera moves 1 u, as in arena_b.gd
const LAYER_WORLD := 1; const LAYER_FIGHTER := 2      # render layers (bits). Fighters sit on both: seen by the eye and by the mirror in the floor
const F_PX := 1766.26; const C := Vector3(0.20853354, -0.14381624, -2.54016925); const NRM := Vector3(0.18954446, 0.97512171, 0.11493715); const AX := Vector3(0.98162718, -0.190809, 0.0); const AZ := Vector3(-0.02193104, -0.11282543, 0.99337277)
const STAR := Vector3(-0.28096, 0.15549314, -0.94703925); const SUN := Vector3(-0.6260, 0.4550, 0.6330)      # on the planet
const KEY_DIR := Vector3(-0.30, 1.05, 0.46)      # where the key light stands, seen from the fight: left, high, in front. So high that a cast shadow stays within one body width

const DAY := 0.42      # how bright the planet is
const PLANET_HAZE := 0.05; const DAY_END := 0.90      # a dark, rich, calm planet: every fighter is lighter than what lies behind him. Large cloud banks, and the light falls off early to the right, so that one sees a ball
const PLANET_SOFT := 1.4; const PLANET_CALM := 0.0; const RING_GAIN := 0.62; const RING_SOFT := 1.1; const RING_HAZE := 0.42      # far things are quieter than near ones: by haze, not by blur
const LINES := 1.15; const WINDOWS := 1.0; const CORE := 0.95; const LINE_SHINE := 0.55      # how strong the lamps of the deck are, and what of it lies on the hull. Only the two ends of a floor burn bright
const RIM_DIR := Vector3(0.80, 0.42, -0.62); const RIM_COLOR := Color("#8fd4ff"); const STAR_DIR := Vector3(-0.62, 0.34, -0.80); const STAR_COLOR := Color("#ffc489")      # the two edges of light

const BOARD_DIR := Vector3(-0.35, 0.25, 0.90)

var cam: Camera3D; var env: Environment; var key: DirectionalLight3D; var rim: DirectionalLight3D; var under: Array[OmniLight3D] = []; var flash: OmniLight3D; var board: DirectionalLight3D; var edge: DirectionalLight3D
var far := Node3D.new(); var mats := {}; var hulls: Array[ShaderMaterial] = []; var eyes: Array[ShaderMaterial] = []
var mirror: SubViewport; var mirror_cam: Camera3D; var t := 0.0; var lamp := 1.0; var _feet := []; var _drops := []; var _fly := []; var _cast := {}; var bold := 0.0; var far_k := 0.0
var opt := {"mirror": false, "ssao": false, "glow": true, "shadow": true, "soft": true, "ice": true}

func setup(o := {}) -> void:
	opt.merge(o, true)
	RenderingServer.directional_shadow_atlas_set_size(2048 if Q.on else 4096, true); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH if opt.soft and not Q.on else RenderingServer.SHADOW_QUALITY_SOFT_LOW)      # only while this test runs
	_camera(); _air_and_light(); _far(); _deck(); _ice()
	if opt.mirror: _mirror()
	for x: float in [-41.0, 41.0, 0.0]: spot(x, 0.0, 19.0, 0.16)
	advance(0.0)

func tex(n: String) -> Texture2D: return Q.tex(DIR + "tex/" + n)
func _shader(n: String, p: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load(DIR + "shaders/%s.gdshader" % n)
	for k: String in p: m.set_shader_parameter(k, p[k])
	return m

# ---------------------------------------------------------------- camera
func _camera() -> void: cam = Camera3D.new(); cam.fov = FOV; cam.keep_aspect = Camera3D.KEEP_HEIGHT; cam.near = 4.0; cam.far = 400.0; cam.current = true; add_child(cam)
## The match camera: middle of the picture and height of the picture, both in u. roll in radians, as in a hit.
func view(at: Vector2, h: float, roll := 0.0) -> void:
	var d := h * 0.1 / (2.0 * tan(deg_to_rad(FOV * 0.5))); cam.position = Vector3(at.x * 0.1, at.y * 0.1, d); cam.rotation = Vector3(0, 0, roll); cam.near = 4.0 if d > 8.0 else 0.5
	if key != null: key.directional_shadow_max_distance = d + 7.0
	bold = smoothstep(34.0, 58.0, h); far_k = smoothstep(80.0, 170.0, h); for m in _cast: m.set_shader_parameter("bold", bold); m.set_shader_parameter("far_k", far_k)
	_place()

# ---------------------------------------------------------------- light
func _air_and_light() -> void:
	env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#0b0d26")
	var sm := PanoramaSkyMaterial.new(); sm.panorama = tex("sky_light.hdr"); var sky := Sky.new(); sky.sky_material = sm; sky.radiance_size = Sky.RADIANCE_SIZE_128 if Q.on else Sky.RADIANCE_SIZE_512; sky.process_mode = Sky.PROCESS_MODE_QUALITY; env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.ambient_light_sky_contribution = 1.0; env.ambient_light_energy = 0.24
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.12; env.tonemap_agx_contrast = 1.32
	env.glow_enabled = opt.glow; env.glow_intensity = 0.7; env.glow_strength = 1.0; env.glow_bloom = 0.0; env.glow_hdr_threshold = 1.0; env.glow_hdr_scale = 2.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.adjustment_enabled = true; env.adjustment_saturation = 1.22; env.adjustment_contrast = 1.03
	env.ssao_enabled = opt.ssao; env.ssao_radius = 0.35; env.ssao_intensity = 2.5
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	key = _sun(KEY_DIR, Color("#ffe6c8"), 1.6, opt.shadow); rim = _sun(STAR_DIR, STAR_COLOR, 1.5, false); _sun(RIM_DIR, RIM_COLOR, 1.1, false)
	# the light line at the front edge shines up at whoever stands behind it
	for x: float in [-5.0, 0.0, 5.0]: under.append(_omni(Vector3(x, -0.15, 1.75), Color("#ffb765"), 0.55, 4.2))
	flash = _omni(Vector3.ZERO, Color.WHITE, 0.0, 6.0)
	# light for the fighters alone, as on a film set: a soft board near the camera and a stronger cold edge. The arena does not see them
	board = _sun(BOARD_DIR, Color("#fff1e2"), 0.55, false); edge = _sun(RIM_DIR, RIM_COLOR, 0.9, false); board.light_specular = 0.35
	for l: Light3D in [board, edge]: l.light_cull_mask = LAYER_FIGHTER
func _sun(to: Vector3, c: Color, e: float, shadow: bool) -> DirectionalLight3D:
	var l := DirectionalLight3D.new(); l.light_color = c; l.light_energy = e; l.shadow_enabled = shadow; add_child(l); l.look_at_from_position(to * 10.0, Vector3.ZERO); l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; l.shadow_blur = 1.0; l.shadow_bias = 0.05; l.shadow_normal_bias = 2.0; l.directional_shadow_fade_start = 0.95; l.light_specular = 1.0 if shadow else 0.8; return l
func _omni(at: Vector3, c: Color, e: float, r: float) -> OmniLight3D: var l := OmniLight3D.new(); l.position = at; l.light_color = c; l.light_energy = e; l.omni_range = r; l.omni_attenuation = 1.3; l.light_specular = 0.3; add_child(l); return l

# ---------------------------------------------------------------- the far picture
func _far_mesh(id: String, mesh: Mesh, m: ShaderMaterial, order: int, at := Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new(); mi.name = id; mi.mesh = mesh; mi.material_override = m; m.render_priority = order; mi.position = at; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3.ONE * -9.0, Vector3.ONE * 18.0); far.add_child(mi); mats[id] = m
func _card(x0: float, y0: float, x1: float, y1: float, z: float) -> ArrayMesh:      # a flat picture across the view, corners in painted pixels
	var a := []; a.resize(Mesh.ARRAY_MAX); var v := PackedVector3Array(); var u := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	for p: Vector2 in [Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)]: v.append(Vector3((p.x - 960.0) / F_PX * z, (540.0 - p.y) / F_PX * z, -z))
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3]); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
func _far() -> void:
	add_child(far); var ball := SphereMesh.new(); ball.radius = 1.0; ball.height = 2.0; ball.radial_segments = 72 if Q.on else 112; ball.rings = 36 if Q.on else 56
	_far_mesh("space", _card(-520, -90, 2440, 1170, 7.0), _shader("plate", {"pic": tex("space.png"), "layer": 0.0, "gain": 1.0}), -100)
	_far_mesh("star", _card(436 - 760, 250 - 760, 436 + 760, 250 + 760, 6.5), _shader("star", {"layer": 0.1}), -95)
	_far_mesh("air", ball, _shader("air", {"layer": 0.2, "nrm": NRM, "sun": SUN, "star": STAR}), -90, C)
	_far_mesh("planet", ball, _shader("planet", {"layer": 0.3, "clouds": tex("planet.png"), "lanes": tex("lanes.png"), "nrm": NRM, "ax": AX, "az": AZ, "sun": SUN, "star": STAR, "calm": PLANET_CALM, "haze_k": PLANET_HAZE, "fine": tex("ice.png"), "fine_k": 0.0, "soft": PLANET_SOFT, "rich": 1.18, "day_gain": DAY, "day_end": DAY_END}), -85, C)
	_far_mesh("ring", _card(-520, -90, 2440, 1170, 2.25), _shader("plate", {"pic": tex("ring.png"), "layer": 0.5, "see_through": true, "gain": RING_GAIN, "haze_k": RING_HAZE, "soft": RING_SOFT}), -80)
	eyes = [mats.air, mats.planet]
func _place() -> void:
	if cam == null: return
	var vs := get_viewport().get_visible_rect().size; var wide := maxf(1.0, vs.x / vs.y / 2.02)      # the painted picture is 2240 x 1260. On a wider phone it is made a little larger, else its end would show
	var k := tan(deg_to_rad(cam.fov * 0.5)) / tan(deg_to_rad(17.0)) * wide; var h := 20.0 * cam.position.z * tan(deg_to_rad(cam.fov * 0.5))
	var eye := Vector3(cam.position.x * 10.0 * SHIFT, (cam.position.y * 10.0 - 28.0) * SHIFT, clampf((h - 100.0) * 0.0005, -0.03, 0.05))
	far.transform = Transform3D(Basis.from_scale(Vector3(k * SIZE, k * SIZE, SIZE)), cam.position - Vector3(eye.x * k, eye.y * k, eye.z) * SIZE)
	for m in eyes: m.set_shader_parameter("eye", eye - C)
	if mirror_cam != null: mirror_cam.transform = Transform3D(Basis.from_euler(Vector3(0, 0, -cam.rotation.z)), cam.position * Vector3(1, -1, 1)); mirror_cam.near = cam.near

# ---------------------------------------------------------------- the deck
func _hull(o: Dictionary, baked: String) -> ShaderMaterial: var m := _shader("hull", o); m.set_shader_parameter("shine", LINE_SHINE); m.set_shader_parameter("baked", tex(baked)); hulls.append(m); return m
func _dress(root: Node, baked: String, id: String) -> void:
	var set := {
		"ceramic": _hull({"surf": tex("ceramic.png"), "tint_a": Color("#c4c7d6"), "tint_b": Color("#9da3ba"), "rough": 0.24, "rough_swing": 0.6, "relief": 0.40, "grime": 0.55, "floor_tone": 0.40, "floor_mirror": true}, baked),
		"graphite": _hull({"surf": tex("metal.png"), "tint_a": Color("#4a4d63"), "tint_b": Color("#34374b"), "metal": 0.75, "rough": 0.42, "rough_swing": 0.35, "relief": 0.7, "grime": 0.6, "mottle": 0.18, "tile": 1.6}, baked),
		"steel": _hull({"surf": tex("metal.png"), "tint_a": Color("#85839a"), "tint_b": Color("#6d6b80"), "metal": 1.0, "rough": 0.30, "rough_swing": 0.6, "relief": 0.6, "grime": 0.7}, baked),
		"slate": _hull({"surf": tex("ceramic.png"), "tint_a": Color("#3a4058"), "tint_b": Color("#2f3550"), "rough": 0.20, "rough_swing": 0.45, "relief": 0.14, "grime": 0.2, "floor_mirror": true}, baked),
		"seal": _hull({"surf": tex("metal.png"), "tint_a": Color("#1b1c27"), "tint_b": Color("#14151e"), "rough": 0.9, "relief": 0.8, "grime": 0.3, "spec": 0.12}, baked),
		"glow": _shader("glow", {"power": LINES, "half_w": 8.0 if id == "deck" else 1.9}), "window": _shader("glow", {"power": WINDOWS, "flat_on": 1.0}), "core": _shader("core", {"surf": tex("ice.png"), "power": CORE})}
	for k: String in set: mats[id + "_" + k] = set[k]
	for n: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		n.layers = LAYER_WORLD
		if str(n.name).begins_with("backing") or n.mesh is BoxMesh: continue
		for i in n.mesh.get_surface_count(): var k: String = n.mesh.surface_get_material(i).resource_name; n.set_surface_override_material(i, set[k])
func _deck() -> void:
	var d: Node3D = (load(DIR + "mesh/deck.glb") as PackedScene).instantiate(); add_child(d); Q.swap(d, "deck"); _dress(d, "deck_light.png", "deck")
	if Q.on: for n: MeshInstance3D in d.find_children("*", "MeshInstance3D", true, false): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # light version: only the fighters are drawn a second time for the shadow; the shade below the deck is baked anyway
	_backing(d, Vector3(150, 0.50, 1.0), Vector3(0, -0.31, 13.42))
	for x: float in [-50.0, -26.0, 0.0, 26.0, 50.0]: _backing(d, Vector3(0.6, 0.30, 19.0), Vector3(x, -0.21, -4.4), Color("#34364f"), 0.95)      # and the joints in the middle row, else one looks straight down into a black slot
	var first: Node3D = null
	for p: Vector2 in [Vector2(-41, 27), Vector2(41, 27), Vector2(0, 54)]:
		var s: Node3D = (load(DIR + "mesh/small.glb") as PackedScene).instantiate(); s.position = Vector3(p.x, p.y, 0) * 0.1; add_child(s); Q.swap(s, "small"); _backing(s, Vector3(34, 0.36, 1.0), Vector3(0, -0.24, 5.04))
		for n: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # their hard shadow on the deck looked like a stain; the soft spot below stays
		if first == null: first = s; _dress(s, "small_light.png", "small")
		else:
			for n: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
				var o: MeshInstance3D = first.find_child(n.name, true, false)
				for i in n.mesh.get_surface_count(): n.set_surface_override_material(i, o.get_surface_override_material(i))

## closes the joints in the bright front edge from behind: seen from afar they looked like small posts on the edge
func _backing(to: Node3D, size: Vector3, at: Vector3, c := Color("#b4b6c8"), rough := 0.35) -> void:
	var b := MeshInstance3D.new(); b.name = "backing"; var q := BoxMesh.new(); q.size = size * 0.1; b.mesh = q; b.position = at * 0.1; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = rough; m.metallic_specular = 0.5 if rough < 0.9 else 0.05; b.material_override = m; to.add_child(b)

# ---------------------------------------------------------------- loose ice between the ring and the arena
func _ice() -> void:
	if not opt.ice: return
	var stones: Array = [[], []]
	for band in 2:
		var pack: Node = (load(DIR + ["mesh/ice.glb", "mesh/ice_far.glb"][band]) as PackedScene).instantiate()
		for n: MeshInstance3D in pack.find_children("*", "MeshInstance3D", true, false): stones[band].append(n.mesh)
		pack.free()
	var g := RandomNumberGenerator.new(); g.seed = 5
	for band in 2:      # 0: around the arena, 1: a drifting lane behind it, small and hazy
		for s in 3:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = stones[band][s]; var n := 3 if band == 0 else 24; mm.instance_count = n
			for i in n:
				var p := Vector3.ZERO; var r := 0.0
				if band == 0:
					var side := -1.0 if (i + s) % 2 == 0 else 1.0; p = Vector3(side * g.randf_range(6.5, 15.0), g.randf_range(-5.4, -3.4), g.randf_range(-14.0, -7.0)); r = 0.10 + 0.30 * pow(g.randf(), 2.6)      # behind and below the place where fighters come back to the edge
				else: var a := g.randf(); p = Vector3(lerpf(-17.0, 17.0, a), -3.4 - 1.6 * a + g.randf_range(-1.3, 0.9), g.randf_range(-22.0, -9.0)); r = 0.05 + 0.26 * pow(g.randf(), 3.2)
				mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * r), p)); mm.set_instance_custom_data(i, Color(g.randf(), 0, 0, 0))
			var m := _shader("ice", {"surf": tex("ice.png"), "haze_k": 0.66 if band == 0 else 0.76, "through": 0.35, "haze": Color(0.15, 0.15, 0.36)}); var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-20, -8, -24), Vector3(40, 9, 28)); add_child(mi); mats["ice%d%d" % [band, s]] = m

# ---------------------------------------------------------------- the floor mirrors the fighters
func _mirror() -> void:
	mirror = SubViewport.new(); mirror.transparent_bg = true; mirror.size = Vector2i(960, 540); mirror.msaa_3d = Viewport.MSAA_DISABLED; mirror.render_target_update_mode = SubViewport.UPDATE_ALWAYS; mirror_cam = Camera3D.new(); mirror_cam.fov = FOV; mirror_cam.far = 60.0; mirror_cam.cull_mask = LAYER_FIGHTER
	var e: Environment = env.duplicate(); e.glow_enabled = false; e.ssao_enabled = false; e.tonemap_mode = Environment.TONE_MAPPER_LINEAR; e.tonemap_exposure = 1.0; e.adjustment_enabled = false; e.background_mode = Environment.BG_CLEAR_COLOR; mirror_cam.environment = e
	add_child(mirror); mirror.add_child(mirror_cam); mirror_cam.current = true
	for m in hulls: m.set_shader_parameter("mirror", mirror.get_texture()); m.set_shader_parameter("mirror_on", 1.0)

# ---------------------------------------------------------------- fighters
## Puts a fighter in. feet: places where a sole touches, in u, each with half its width: [Vector3(x, y, half)]. Without feet there is only the cast shadow.
## under: where the middle of the body stands (u), how high the lowest point is above the floor below it, and which floor that is: gives the soft spot straight below.
func enter(n: Node3D, feet: Array = [], under := Vector3(1e6, 0, 0), wide := 4.6) -> void:
	add_child(n)
	for m: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		m.layers = LAYER_WORLD | LAYER_FIGHTER; var all: Array = [m.material_override]
		if m is MeshInstance3D: for i in (m as MeshInstance3D).get_surface_override_material_count(): all.append((m as MeshInstance3D).get_surface_override_material(i))
		for q: Variant in all:
			while q is ShaderMaterial: _cast[q] = true; (q as ShaderMaterial).set_shader_parameter("bold", bold); (q as ShaderMaterial).set_shader_parameter("far_k", far_k); q = (q as ShaderMaterial).next_pass
	if under.x < 1e5 and under.y > 0.5:      # his cast shadow falls away from him: it fades with his height, so that nobody has two
		var at := Vector2(under.x, 0.0) - Vector2(KEY_DIR.x, KEY_DIR.z) / KEY_DIR.y * (under.y + 8.0 - under.z); _fly.append(Vector4((at.x - wide) * 0.1, at.y * 0.1, (at.x + wide) * 0.1, smoothstep(1.0, 9.0, under.y))); var fl := PackedVector4Array(_fly); fl.resize(4)
		for m in hulls: m.set_shader_parameter("fly", fl)
	if under.x < 1e5: var hi := clampf(under.y / 40.0, 0.0, 1.0); spot(under.x, under.z, wide * lerpf(1.0, 0.70, hi), lerpf(0.80, 0.50, hi))
	if n is GeometryInstance3D: (n as GeometryInstance3D).layers = LAYER_WORLD | LAYER_FIGHTER
	for f: Vector3 in feet: _feet.append(Vector4(f.x * 0.1, f.y * 0.1, 0.0, f.z * 0.1))
	set_feet(_feet)
func spot(x: float, floor_y: float, wide: float, k: float) -> void: _drops.append(Vector4(x * 0.1, floor_y * 0.1, wide * 0.1, k)); var p := PackedVector4Array(_drops); p.resize(8); for m in hulls: m.set_shader_parameter("drops", p)
## A thin ring on the deck in the colour of the player. Under somebody in the air it is fainter
var _rings := []; var _ring_cols := []
func ring(x: float, y: float, wide: float, c: Color) -> void:
	_rings.append(Vector4(x * 0.1, 0.0, wide * 0.1, lerpf(1.0, 0.55, clampf(y / 12.0, 0.0, 1.0)))); _ring_cols.append(Vector3(c.r, c.g, c.b)); var a := PackedVector4Array(_rings); a.resize(4); var b := PackedColorArray(); for q: Vector3 in _ring_cols: b.append(Color(q.x, q.y, q.z)); 
	b.resize(4)
	for m in hulls: m.set_shader_parameter("rings", a); m.set_shader_parameter("ring_cols", b)
func set_feet(a: Array) -> void: _feet = a; var p := PackedVector4Array(a); p.resize(8); for m in hulls: m.set_shader_parameter("feet", p)
## A blow: a short light at the place of the hit. The light lines of the deck answer.
func blow(at: Vector3, c: Color, e: float) -> void: flash.position = at * 0.1; flash.light_color = c; flash.light_energy = e

## A camera that stands close sees the far things out of focus. k = 1 as in the match, 2 and more for portraits.
func depth(k: float) -> void: mats.planet.set_shader_parameter("soft", PLANET_SOFT * k * 0.9); mats.ring.set_shader_parameter("soft", RING_SOFT * k); mats.space.set_shader_parameter("soft", 0.9 * k)
## The picture behind the fight goes down for a moment, so that a flash has something to stand against. 1 = as always.
func dim(k: float) -> void: mats.space.set_shader_parameter("gain", k); mats.ring.set_shader_parameter("gain", RING_GAIN * k); mats.star.set_shader_parameter("power", k); mats.planet.set_shader_parameter("day_gain", DAY * k); mats.planet.set_shader_parameter("haze_k", PLANET_HAZE * k)

func advance(dt: float) -> void:
	t += dt; mats.planet.set_shader_parameter("drift", fposmod(0.0 + t * 0.00135, 1.0))
	for k: String in mats:
		if k.begins_with("ice"): (mats[k] as ShaderMaterial).set_shader_parameter("spin", t * 0.12)
		elif k.ends_with("_core"): (mats[k] as ShaderMaterial).set_shader_parameter("now", t)
	for k: String in mats: if not k.begins_with("ice"): (mats[k] as ShaderMaterial).set_shader_parameter("lamp", lamp)

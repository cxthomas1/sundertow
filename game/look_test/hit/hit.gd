extends Node3D
## One blow in the modern look: white-hot flash, splinters of star crystal, sparks, a torn band of light behind the boot, smoke that takes light, dust on the deck, two lamps that light bodies and floor.
## Everything is a function of the time since the hit, so it can stand still for a picture or play.  var h = load(".../hit.gd").new(); h.setup(road, contact in u, direction); road.add_child(h); h.at_time(0.05)
const DIR := "res://look_test/hit/"
const Q := preload("res://look_test/quality.gd")
var road: Node3D; var p := Vector3.ZERO; var dir := Vector3.RIGHT; var floor_y := 0.0; var color := Color("#2f86ff")
var flash: MeshInstance3D; var heart: MeshInstance3D; var glow: OmniLight3D; var fire: OmniLight3D; var near: OmniLight3D; var trail: MeshInstance3D; var sets: Array[Dictionary] = []
var g := RandomNumberGenerator.new()

func setup(r: Node3D, contact: Vector2, d: Vector2, floor_u := 0.0) -> void:
	road = r; p = Vector3(contact.x, contact.y, 0) * 0.1; dir = Vector3(d.x, d.y, 0).normalized(); floor_y = floor_u * 0.1; g.seed = 12
	var card := QuadMesh.new(); card.size = Vector2.ONE
	# smoke behind the bodies, a little in front, dust along the deck
	var back := []; var front := []; var dust := []; var splits := []; var sparks := []
	for i in 22:      # one dark cloud, driven out the way he flies: narrow at the blow, wide and torn far behind him. All of it stands behind the bodies: the light needs something dark to stand on
		var far := float(i) / 21.0; var side := g.randf_range(-1.0, 1.0); back.append({"v": dir * lerpf(0.6, 8.6, pow(far, 0.85)) + Vector3(-dir.y, dir.x, 0) * side * lerpf(0.5, 2.3, far), "z": g.randf_range(-1.25, -0.85), "s": lerpf(0.55, 1.25, far) * g.randf_range(0.85, 1.2), "k": i % 8, "r": g.randf() * TAU, "a": lerpf(0.92, 0.60, far), "w": lerpf(0.02, 0.42, far) * g.randf_range(0.7, 1.2)})
	for i in 2: var a := g.randf() * TAU; front.append({"v": dir * g.randf_range(0.6, 2.0) + Vector3(cos(a), sin(a), 0) * g.randf_range(0.8, 1.5), "z": g.randf_range(0.35, 0.55), "s": g.randf_range(0.35, 0.70), "k": (i * 3 + 1) % 8, "r": g.randf() * TAU, "a": g.randf_range(0.10, 0.16), "w": g.randf_range(0.30, 0.55)})
	for i in 14: var x := g.randf_range(-1.0, 1.0); dust.append({"x": x * 1.7 + dir.x * 0.5, "v": Vector3(signf(x) * g.randf_range(0.8, 2.4), g.randf_range(0.1, 0.5), 0), "z": g.randf_range(-0.85, 0.55), "s": g.randf_range(0.6, 1.2) * (1.1 - 0.4 * absf(x)), "k": (i * 5 + 2) % 8, "r": g.randf_range(-0.5, 0.5), "a": g.randf_range(0.06, 0.17) * (1.0 - 0.5 * absf(x)), "w": g.randf_range(0.0, 0.30)})
	for i in 20: splits.append({"z": -0.55 if i % 4 != 0 else 0.35, "v": _fan(0.55) * (2.0 + 9.0 * pow(g.randf(), 1.7)), "s": 0.024 + 0.045 * pow(g.randf(), 2.0), "ax": Vector3(g.randfn(), g.randfn(), g.randfn()).normalized(), "w": g.randf_range(4.0, 26.0), "h": g.randf_range(0.15, 1.0)})
	for i in 58: sparks.append({"z": -0.6 if i % 5 != 0 else 0.4, "v": _fan(0.62) * (3.0 + 17.0 * pow(g.randf(), 1.5)), "w": g.randf_range(0.006, 0.018), "h": g.randf_range(0.35, 1.2), "c": 1.0 if g.randf() < 0.38 else g.randf_range(0.0, 0.25), "l": g.randf_range(0.012, 0.030)})
	for i in 3: sparks.append({"v": _fan(0.9) * g.randf_range(4.0, 9.0), "w": g.randf_range(0.030, 0.050), "h": g.randf_range(0.20, 0.45), "c": 0.1, "l": 0.05, "z": 1.6})      # a few big ones near the lens
	var smoke := {"from_a": Q.tex(DIR + "tex/smoke_a.png"), "from_b": Q.tex(DIR + "tex/smoke_b.png")}
	_swarm("back", back, card, _m("smoke", smoke.merged({"tone": Color("#4b3c6e"), "gain": 1.05})), 4); _swarm("dust", dust, card, _m("smoke", smoke.merged({"tone": Color("#8f8ba6"), "gain": 1.15})), 6); _swarm("front", front, card, _m("smoke", smoke.merged({"tone": Color("#565070"), "gain": 1.2})), 22)
	_swarm("splits", splits, _stone(), _m("splinter", {"color": color}), 0); _swarm("sparks", sparks, card, _m("spark", {"cool": color}), 24)
	flash = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(2, 2); flash.mesh = q; flash.material_override = _m("flash", {"color": color, "lean": atan2(dir.y, dir.x)}); flash.material_override.render_priority = 23; flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; flash.position = p + Vector3(0, 0, -0.62); flash.scale = Vector3.ONE * 2.6; add_child(flash)
	heart = MeshInstance3D.new(); heart.mesh = q; heart.material_override = _m("flash", {"color": color, "lean": atan2(dir.y, dir.x), "part": 1.0}); heart.material_override.render_priority = 25; heart.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; heart.position = p + Vector3(-0.10, -0.03, 0.55); heart.scale = Vector3.ONE * 0.42; add_child(heart)
	glow = _lamp(color.lerp(Color.WHITE, 0.45), 2.4); fire = _lamp(Color("#ffb070"), 1.6); near = _lamp(color.lerp(Color.WHITE, 0.35), 1.1)
func _fan(wide: float) -> Vector3: var a := g.randfn() * wide; var z := g.randfn() * 0.35; var v := (dir.rotated(Vector3.BACK, a) + Vector3(0, 0, z)).normalized(); return v if g.randf() > 0.22 else Vector3(g.randfn(), g.randfn() + 0.4, g.randfn() * 0.4).normalized() * 0.7
func _lamp(c: Color, r: float) -> OmniLight3D: var l := OmniLight3D.new(); l.light_color = c; l.omni_range = r; l.omni_attenuation = 1.2; l.light_specular = 0.7; l.light_energy = 0.0; add_child(l); return l
func _m(n: String, o: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load(DIR + n + ".gdshader")
	for k: String in o: m.set_shader_parameter(k, o[k])
	return m
func _swarm(id: String, list: Array, mesh: Mesh, m: ShaderMaterial, order: int) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = list.size(); var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = m; m.render_priority = order; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.custom_aabb = AABB(p - Vector3.ONE * 9.0, Vector3.ONE * 18.0); add_child(i); sets.append({"id": id, "list": list, "mm": mm})
func _stone() -> ArrayMesh:      # a long crystal with five sides and flat facets
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(-1); var top := Vector3(0.10, 2.3, 0); var low := Vector3(-0.08, -1.2, 0.05); var ring := []
	for i in 5: var a := TAU * i / 5.0; ring.append(Vector3(cos(a) * [0.42, 0.34, 0.46, 0.38, 0.40][i], [0.10, -0.12, 0.22, 0.0, -0.18][i], sin(a) * 0.36))
	for i in 5: for t: Array in [[top, ring[(i + 1) % 5], ring[i]], [low, ring[i], ring[(i + 1) % 5]]]: for v: Vector3 in t: st.add_vertex(v)
	st.generate_normals(); return st.commit()
func _slow(t: float, k: float) -> float: return (1.0 - exp(-k * t)) / k      # way covered when the air brakes

## The band behind the boot (it hangs behind both bodies, never over a belt or a face): points of the way in u, oldest first, and how wide the band is
func band(way: PackedVector2Array, wide: float, z := -0.95) -> void:
	var c := Curve2D.new(); c.bake_interval = 0.5
	for i in way.size(): var t := (way[mini(i + 1, way.size() - 1)] - way[maxi(i - 1, 0)]) / 6.0 * 1.6; c.add_point(way[i], -t, t)
	var a := []; a.resize(Mesh.ARRAY_MAX); var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array(); var n := 40; var l := c.get_baked_length()
	for i in n + 1:
		var s := float(i) / n; var q := c.sample_baked(l * s, true); var d := (c.sample_baked(minf(l * s + 0.4, l), true) - c.sample_baked(maxf(l * s - 0.4, 0.0), true)).normalized(); var o := Vector2(d.y, -d.x); var w := wide * (0.35 + 0.65 * s)
		for k in 2: var e := q + o * (w * (0.5 if k == 1 else -0.5)); v.append(Vector3(e.x * 0.1, e.y * 0.1, z)); u.append(Vector2(s, k))
		if i < n: var b := i * 2; ix.append_array([b, b + 1, b + 2, b + 1, b + 3, b + 2])
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); trail = MeshInstance3D.new(); trail.mesh = m; trail.material_override = _m("trail", {"color": color}); trail.material_override.render_priority = 8; trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(trail)

## t = seconds since the hit
func at_time(t: float) -> void:
	var fade := clampf(1.0 - t / 0.20, 0.0, 1.0); flash.visible = fade > 0.0; heart.visible = fade > 0.0; var hm := heart.material_override as ShaderMaterial; hm.set_shader_parameter("power", 1.5 if t < 0.03 else fade * 1.35); heart.scale = Vector3.ONE * (0.40 if t < 0.03 else lerpf(0.27, 0.12, t / 0.20))      # wide white for two frames only
	(flash.material_override as ShaderMaterial).set_shader_parameter("power", fade * (1.0 if t > 0.02 else 1.3)); (flash.material_override as ShaderMaterial).set_shader_parameter("age", clampf(0.15 + t / 0.18, 0.0, 1.0))
	glow.position = p + Vector3(-0.42, 0.05, 0.42); glow.light_energy = 3.4 * exp(-t * 9.0); fire.position = p + Vector3(0, -0.25, -0.10) + dir * 0.45; fire.light_energy = 0.8 * exp(-t * 7.0); near.position = p + Vector3(-0.22, 0.02, 0.30); near.light_energy = 1.0 * exp(-t * 9.0)
	if trail != null: trail.visible = t < 0.22; (trail.material_override as ShaderMaterial).set_shader_parameter("power", clampf(1.0 - t / 0.22, 0.0, 1.0))
	road.dim(lerpf(0.50, 1.0, smoothstep(0.08, 0.40, t)))
	for s: Dictionary in sets:
		var mm: MultiMesh = s.mm; var i := 0
		for e: Dictionary in s.list:
			match s.id:
				"back", "front": var d := _slow(t + 0.05, 9.0); var z := e.s * (0.55 + 2.4 * _slow(t + 0.05, 7.0) * 2.2) as float; mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(z, z, 1)), p + (e.v as Vector3) * d * 1.7 + Vector3(0, t * 0.25, e.z))); mm.set_instance_custom_data(i, Color(e.k, e.a * clampf(1.0 - t / 0.75, 0.0, 1.0), e.r + t * 0.6, clampf(e.w + t * 0.7, 0.0, 0.98)))
				"dust": var d := _slow(t + 0.05, 5.0); var z := e.s * (0.70 + 3.2 * d) as float; mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(z * 1.9, z * 0.75, 1)), Vector3(p.x + e.x + (e.v as Vector3).x * d, floor_y + z * 0.20 + (e.v as Vector3).y * d, e.z))); mm.set_instance_custom_data(i, Color(e.k, e.a * clampf(1.0 - t / 0.9, 0.0, 1.0), e.r, clampf(e.w + t * 0.55, 0.0, 0.98)))
				"splits": var x := p + (e.v as Vector3) * _slow(t, 3.5) + Vector3(0, -4.0 * t * t, e.z); var k := e.s * clampf(1.4 - t / 0.55, 0.0, 1.0) as float; mm.set_instance_transform(i, Transform3D(Basis(e.ax, e.w * (t + 0.3)).scaled(Vector3.ONE * k), x)); mm.set_instance_custom_data(i, Color(e.h * exp(-t * 4.0), 0, 0, 0))
				"sparks": var v := (e.v as Vector3) * exp(-4.5 * t) + Vector3(0, -5.0 * t, 0); var x := p + (e.v as Vector3) * _slow(t, 4.5) + Vector3(0, -2.5 * t * t, e.get("z", 0.0)); var y := Vector3(v.x, v.y, 0); var l := maxf(y.length() * e.l * 1.6, 0.02) as float; y = y.normalized(); mm.set_instance_transform(i, Transform3D(Basis(y * l, Vector3(-y.y, y.x, 0) * e.w * clampf(1.2 - t / 0.5, 0.0, 1.0), Vector3(0, 0, 1)), x - y * l * 0.5)); mm.set_instance_custom_data(i, Color(e.h * clampf(1.3 - t / 0.45, 0.0, 1.0), e.c, 0, 0))
			i += 1

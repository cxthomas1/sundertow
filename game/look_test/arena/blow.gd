extends RefCounted
## A still of one hit for the look test: flash, chips, dust, a light of its own. Real effects will move; this shows how they look in the new light.
const DIR := "res://look_test/arena/"
static func put(road: Node3D, at: Vector2, dir: Vector2, c: Color, floor_y := 0.0) -> void:
	var g := RandomNumberGenerator.new(); g.seed = 9; var p := Vector3(at.x, at.y, 0) * 0.1; var d3 := Vector3(dir.x, dir.y, 0).normalized()
	var q := QuadMesh.new(); q.size = Vector2(4.0, 4.0); _put(road, q, _m("burst", {"color": c, "lean": -dir.angle()}), p + Vector3(0, 0, 0.45), 20)
	var card := QuadMesh.new(); card.size = Vector2.ONE; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = card; mm.instance_count = 90
	for i in 90:
		var v := (d3 * g.randf_range(0.1, 1.3) + Vector3(g.randfn(), g.randfn() + 0.15, g.randfn() * 0.7) * 0.55).normalized(); var far := 0.25 + 1.9 * pow(g.randf(), 1.4); var l := lerpf(0.10, 0.42, g.randf()) * (0.4 + far * 0.4); var x := Vector3(v.x, v.y, 0).normalized(); var b := Basis(x * l, Vector3(-x.y, x.x, 0) * g.randf_range(0.010, 0.030), Vector3(0, 0, 1)); mm.set_instance_transform(i, Transform3D(b, p + v * far + Vector3(0, 0, 0.35))); mm.set_instance_custom_data(i, Color(clampf(1.4 - far * 0.55, 0.15, 1.0), 0, 0, 0))
	_multi(road, mm, _m("spark", {"color": c.lightened(0.1)}), 21)
	var dust := MultiMesh.new(); dust.transform_format = MultiMesh.TRANSFORM_3D; dust.use_custom_data = true; dust.mesh = card; dust.instance_count = 16
	for i in 16: var u := i / 15.0; var x := lerpf(-1.5, 1.7, u) + g.randf_range(-0.1, 0.1); var s := lerpf(0.55, 0.22, absf(u - 0.5) * 2.0) * g.randf_range(0.8, 1.3); dust.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(s * 1.7, s, 1)), Vector3(p.x + x, floor_y * 0.1 + s * 0.30, g.randf_range(-0.6, 0.5)))); dust.set_instance_custom_data(i, Color(g.randf(), clampf(1.0 - absf(x) * 0.6, 0.0, 1.0), 0, 0))
	_multi(road, dust, _m("puff", {"surf": load(DIR + "tex/ice.png"), "color": c}), 5)
	road.blow(Vector3(at.x, at.y, 5.0), c.lerp(Color.WHITE, 0.25), 2.0)
static func _m(n: String, o: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load(DIR + "shaders/%s.gdshader" % n)
	for k: String in o: m.set_shader_parameter(k, o[k])
	return m
static func _put(road: Node3D, mesh: Mesh, m: ShaderMaterial, at: Vector3, order: int) -> void: var i := MeshInstance3D.new(); i.mesh = mesh; i.material_override = m; m.render_priority = order; i.position = at; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; road.add_child(i)
static func _multi(road: Node3D, mm: MultiMesh, m: ShaderMaterial, order: int) -> void: var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = m; m.render_priority = order; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; road.add_child(i)

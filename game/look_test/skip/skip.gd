extends Node3D
## SKIP for the look test. Feet at the origin, y up, she looks to +z. Set `pose` ("stand" or "kick") before she enters the tree.
## Same scale as the game: 1 u = 0.1 Godot units, she is about 16 u high. `road.enter(skip, skip.soles())` puts her on the deck of the arena.
@export var pose := "stand"
const DIR := "res://look_test/skip/"
const Q := preload("res://look_test/quality.gd")
static var _cache := {}
var info: Dictionary
var gaze := Vector2.ZERO; var eyes: ShaderMaterial
var glow_lights: Array[OmniLight3D] = []

func _init(p := "") -> void:
	if p != "": pose = p

func _ready() -> void: build()

func build() -> void:
	if get_child_count() > 0: return
	info = JSON.parse_string(FileAccess.get_file_as_string(DIR + "mesh/%s.json" % pose))
	for p: Dictionary in info.parts:
		var m := MeshInstance3D.new(); m.name = p.name; m.mesh = load(DIR + "mesh/" + p.mesh + ".res"); m.transform = _xf(p.get("xf")); m.material_override = _mat(p); add_child(m)
		if p.get("noshadow", false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Q.swap(self, "skip_" + pose)
	for l: Dictionary in info.lights: # the star shard in the boot lights leg and floor
		var o := OmniLight3D.new(); o.position = Vector3(l.at[0], l.at[1], l.at[2]) * 0.01; o.light_color = Color(l.color); o.light_energy = l.energy; o.omni_range = l.range; o.omni_attenuation = 1.4; o.light_specular = 0.0; add_child(o); glow_lights.append(o)
	for j: Dictionary in info.jets: # star fire at the heel
		var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE; m.mesh = q; m.name = "jet"; m.position = Vector3(j.at[0], j.at[1], j.at[2]) * 0.01; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 1.0
		var k := ShaderMaterial.new(); k.shader = load("res://look_test/plasma.gdshader"); k.set_shader_parameter("axis", Vector3(j.dir[0], j.dir[1], j.dir[2])); k.set_shader_parameter("len", j.len); k.set_shader_parameter("wide", j.wide); k.set_shader_parameter("seed", j.seed); k.set_shader_parameter("power", j.power); m.material_override = k; add_child(m)

## where the soles touch the floor, for the soft contact shadow: x, y, half width in u, already turned with the node
func soles() -> Array:
	var a := []
	if info.is_empty(): info = JSON.parse_string(FileAccess.get_file_as_string(DIR + "mesh/%s.json" % pose))
	for s: Array in info.soles: var v := basis * (Vector3(s[0], s[1], s[2]) * 0.01) + position; a.append(Vector3(v.x * 10.0, v.y * 10.0, s[3] * 0.1))
	return a

func _xf(a: Variant) -> Transform3D:
	if a == null: return Transform3D()
	return Transform3D(Basis(Vector3(a[0], a[3], a[6]), Vector3(a[1], a[4], a[7]), Vector3(a[2], a[5], a[8])), Vector3(a[9], a[10], a[11]) * 0.01)

func _mat(p: Dictionary) -> ShaderMaterial:
	var key := JSON.stringify([Q.on, p.shader, p.get("tex", {}), p.get("par", {})])
	if _cache.has(key) and p.shader != "eye": return _cache[key]      # the eyes are her own: else one Skip looks where another one looks
	if p.shader == "eye" and eyes != null: return eyes
	var m := ShaderMaterial.new(); m.shader = load(DIR + p.shader + ".gdshader")
	for q: String in p.get("tex", {}): m.set_shader_parameter(q, Q.tex(DIR + "tex/" + p.tex[q]))
	for q: String in p.get("par", {}): m.set_shader_parameter(q, p.par[q])
	if p.shader == "hair": var n := ShaderMaterial.new(); n.shader = load(DIR + "hair_soft.gdshader"); n.set_shader_parameter("strands", m.get_shader_parameter("strands")); n.render_priority = 2; m.next_pass = n
	if p.shader == "eye": m.set_shader_parameter("gaze", gaze); eyes = m
	_cache[key] = m; return m

## where she looks, as a direction in the world; the eyes turn at most as far as real eyes do
func look_to(dir: Vector3) -> void:
	if eyes == null: return
	var h := (find_child("eye_l*", false, false) as Node3D).global_transform.basis.orthonormalized(); var d := h.inverse() * dir.normalized(); gaze = Vector2(clampf(atan2(d.x, maxf(d.z, 0.05)), -0.42, 0.42), clampf(asin(clampf(d.y, -1.0, 1.0)), -0.25, 0.22)); eyes.set_shader_parameter("gaze", gaze)

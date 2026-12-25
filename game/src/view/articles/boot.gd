extends ArticleView
## Skip's boot on its own: her own model with everything but the boot hidden, held by the foot bone.
const SIZE := 1.5                 # off her foot the boot grows a little: it is a thing to see, dodge and steal
var m := FighterModel.new()
func build() -> void:
	add_child(m); m.setup(owner_view.f.id, owner_view.f.palette)
	var on := {}
	for i in m.meta.tags.boot: on[int(i)] = true
	m._off.resize(96)
	for i in 96: m._off[i] = 0 if on.has(i) else 1
	m.mat.set_shader_parameter("part_off", m._off); m.ink.set_shader_parameter("part_off", m._off)
func tick(_sim, px_u: float) -> void:
	m.facing = a.facing; var p: Dictionary = owner_view.lib.poses["default"].duplicate(); p.fn = [0, 0, 0]; p.tn = [0, 0]; p.p = [0, 1.0, 0]; p.pr = [0, 0, 0]; p.kn = [1, 0, 0]
	m.position = Vector3.ZERO; m.rotation = Vector3.ZERO; m.apply(p, true)
	var foot: Vector3 = m.mi.transform * m.solver.out[m.solver.idx.foot_n].origin; var piv := Vector3(foot.x, m.sole, foot.z)
	rotation = Vector3.ZERO; position = Vector3(a.pos.x * 0.1, a.pos.y * 0.1 + (0.0 if a.vars.get("resting", false) else 0.0), 0.05)
	m.rotation.z = deg_to_rad(a.angle); m.scale = Vector3.ONE * SIZE; m.aura_power = 0.9; m.position = Vector3(0, m.sole * SIZE, 0) - m.basis * piv
	m.ink.set_shader_parameter("width_px", clampf(px_u * 0.17, 1.5, 6.0))

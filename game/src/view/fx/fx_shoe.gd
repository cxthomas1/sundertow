class_name FxShoe
extends Node3D
## The other shoe: Skip's own boot model at the size of the giant, with a fat ink line and speed streaks above it while it falls.
## FxLayer shows it for the article `other_shoe`, unless a picture for that article exists in res://src/view/articles/.
const HALF := 30.0                                  # half the length of the sole in u, as in the simulation
var m := FighterModel.new(); var ov: FighterView; var k := 1.0; var piv := Vector3.ZERO; var top := 60.0

func setup(view: FighterView) -> void:
	ov = view; add_child(m); m.setup(ov.f.id, ov.f.palette); var on := {}
	for i in m.meta.tags.boot: on[int(i)] = true
	m._off.resize(96)
	for i in 96: m._off[i] = 0 if on.has(i) else 1
	m.mat.set_shader_parameter("part_off", m._off); m.ink.set_shader_parameter("part_off", m._off)
	m.facing = 1; var p: Dictionary = ov.lib.poses["default"].duplicate(); p.fn = [0, 0, 0]; p.tn = [0, 0]; p.p = [0, 1.0, 0]; p.pr = [0, 0, 0]; p.kn = [1, 0, 0]
	m.position = Vector3.ZERO; m.apply(p, true); var foot: Vector3 = m.mi.transform * m.solver.out[m.solver.idx.foot_n].origin; piv = Vector3(foot.x + 0.10, 0.0, foot.z)
	k = HALF * 0.1 / 0.42; m.scale = Vector3.ONE * k; m.position = -piv * k; m.ink.set_shader_parameter("width_px", 9.0)
## p = middle of the sole in u. px_u = pixels per u.
func place(p: Vector2, facing: int, px_u: float, squash: float) -> void:
	position = Vector3(p.x * 0.1, p.y * 0.1, -0.35); scale = Vector3(float(facing) * (1.0 + squash * 0.5), 1.0 - squash, 0.45); m.ink.set_shader_parameter("width_px", clampf(px_u * 0.55, 4.0, 16.0))

class_name FxGhost
extends MeshInstance3D
## A picture of a fighter's body as it was a moment ago, in two flat tones, that is cut away in strips. Needs the FighterModel that it copies.

var skel: RID; var mat: ShaderMaterial; var left := 0; var total := 1; var bones := 0; var vel := Vector2.ZERO

func _init() -> void: mat = FxMat.plain("ghost", 0); material_override = mat; custom_aabb = AABB(Vector3(-4, -4, -4), Vector3(8, 8, 8)); visible = false; tree_entered.connect(_attach)
func _attach() -> void: if skel.is_valid(): RenderingServer.instance_attach_skeleton(get_instance(), skel)
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and skel.is_valid(): RenderingServer.instance_attach_skeleton(get_instance(), RID()); RenderingServer.free_rid(skel)

func prepare(n: int) -> void:
	if bones == n: return
	if skel.is_valid(): RenderingServer.free_rid(skel)
	skel = RenderingServer.skeleton_create(); RenderingServer.skeleton_allocate_data(skel, n); bones = n; _attach()

func snap(m: FighterModel, a: Color, b: Color, frames: int, z: float, seed_v: float, drift := Vector2.ZERO) -> void:
	var n := m.solver.out.size(); prepare(n); mesh = m.mi.mesh; _attach()
	for i in n: RenderingServer.skeleton_bone_set_transform(skel, i, RenderingServer.skeleton_bone_get_transform(m.skel, i))
	global_transform = m.mi.global_transform; global_position.z = z; mat.set_shader_parameter("tone_a", FxMat.rgb(a)); mat.set_shader_parameter("tone_b", FxMat.rgb(b)); mat.set_shader_parameter("seed", seed_v); mat.set_shader_parameter("lean", 0.55 * signf(drift.x) if drift.x != 0.0 else 0.4)
	if m._off.size() == 96: mat.set_shader_parameter("part_off", m._off)
	left = frames; total = frames; vel = drift; visible = true; mat.set_shader_parameter("cut", 0.12)

func step() -> void:
	if left <= 0: return
	left -= 1; global_position += Vector3(vel.x, vel.y, 0.0) * 0.1; vel *= 0.85
	if left <= 0: visible = false; return
	var k := 1.0 - float((left / 2) * 2) / total; mat.set_shader_parameter("cut", 0.12 + 0.95 * k * k)

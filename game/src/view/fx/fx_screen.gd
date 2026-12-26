class_name FxScreen
extends Node3D
## The two whole-picture effects: another background for an ultimate or the last hit, and the two-tone impact frame.

const Z := -4.3                # behind the whole deck and the platforms: grass, posts and boxes keep their place on it, houses, fingers and sky give way
var back := MeshInstance3D.new(); var ink := MeshInstance3D.new(); var bm: ShaderMaterial; var im: ShaderMaterial
var mode := -1; var age := 0; var len := 0; var at := Vector2.ZERO; var ink_left := 0; var ink_age := 0; var ink_at := Vector2.ZERO; var ink_flip := 1.0

func _init() -> void:
	var q := QuadMesh.new(); q.size = Vector2.ONE; back.mesh = q; ink.mesh = q; bm = FxMat.plain("backdrop", -9); im = FxMat.plain("inkframe", 120); back.material_override = bm; ink.material_override = im; ink.custom_aabb = AABB(Vector3(-900, -900, -900), Vector3(1800, 1800, 1800)); ink.extra_cull_margin = 9000.0
	back.layers = 1 | FighterModel.CLOSE_LAYER; back.visible = false; ink.visible = false; add_child(back); add_child(ink)

## kind: "ult" or "final". frames = until it is gone.
func backdrop(kind: String, p: Vector2, frames: int) -> void: mode = 0 if kind == "ult" else 1; at = p; age = -1; len = frames; bm.set_shader_parameter("mode", mode)
## 0..1: how far the world has gone dark. The stage in front of the backdrop follows it.
func dark() -> float: return 0.0 if mode < 0 or age < 0 else minf(clampf((age + 1) / 7.0, 0.0, 1.0), clampf((len - age - 1) / 10.0, 0.0, 1.0))
func hold(frames: int) -> void: if mode >= 0 and len - age < frames: len = age + frames
func impact(p: Vector2, frames: int, dark_first := true) -> void: ink_left = frames; ink_age = -1; ink_at = p; ink_flip = 1.0 if dark_first else 0.0

## c = middle of the view in u, hv = its height in u at the fight plane, cam_z = distance.
func tick(c: Vector2, hv: float, aspect: float, cam_z: float, ortho: bool, roll: float) -> void:
	if mode >= 0:
		age += 1; back.visible = true
		if age >= len: mode = -1; back.visible = false
		else:
			var k := 1.0 if ortho else (cam_z - Z) / cam_z; var h := hv * 0.1 * k * 1.12; back.transform = Transform3D(Basis(Vector3.BACK, roll).scaled(Vector3(h * aspect, h, 1.0)), Vector3(c.x * 0.1, c.y * 0.1, Z)); var d := age / 2
			bm.set_shader_parameter("aspect", aspect); bm.set_shader_parameter("centre", (at - c) / hv); bm.set_shader_parameter("t", float(d)); bm.set_shader_parameter("reveal", [0.16, 0.42, 0.75, 1.2][mini(d, 3)]); var rest := len - age; bm.set_shader_parameter("hole", 0.0 if rest > 10 else FxPen.out((10 - rest) / 10.0) * 0.95)
			bm.set_shader_parameter("turn", 0.20 - 0.35 * FxPen.out(d / 5.0) - 0.035 * d)
	if ink_left > 0:
		ink_age += 1
		if ink_age >= ink_left: ink_left = 0; ink.visible = false
		else:
			ink.visible = true; ink.global_position = Vector3(c.x * 0.1, c.y * 0.1, 0.0); im.set_shader_parameter("aspect", aspect); im.set_shader_parameter("centre", Vector2(0.5 + (ink_at.x - c.x) / (hv * aspect), 0.5 + (ink_at.y - c.y) / hv)); im.set_shader_parameter("flip", ink_flip if ink_age < 2 else 1.0 - ink_flip); im.set_shader_parameter("seed", float(ink_age / 2))

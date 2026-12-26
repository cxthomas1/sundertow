@tool
extends Node3D
## HIGH FIVE for the look test. Put high_five.tscn into any scene: feet at the origin, 2.0 high, looks to +z. One pose at a time: ready, strike, guard, stand.
## sky: the panorama that also lights the scene (for the mirror picture in the clear coat). rim_dir / rim_col: where the light from behind comes from.
const DIR := "res://look_test/high_five/"
const Q := preload("res://look_test/quality.gd")
@export_enum("ready", "strike", "guard", "stand") var pose := "ready": set = _set_pose
@export var sky: Texture2D
@export var rim_dir := Vector3(.8, .35, -.5)
@export var rim_col := Color(.56, .88, 1.)
@export var lights := true
@export var blade_power := 1.0
## plasma round the shard: 0 = off, .7 = at rest, 1 = attack
@export var aura := .85
const LAMPS := [Color("ff3a2c"), Color("ffb01a"), Color("28cf6a"), Color("1fa6ff"), Color("ff6cbc")]
var fx: Array[Node3D] = []
var mats := {}
var rig: Node3D
var skel: Skeleton3D
func _ready() -> void: build()
func _set_pose(p: String) -> void:
	pose = p
	if rig: _pose()
func _mat(n: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load(DIR + n + ".gdshader"); mats[n] = m; return m
func build() -> void:
	for c in get_children(): c.queue_free()
	rig = (load(DIR + "high_five.glb") as PackedScene).instantiate(); add_child(rig)
	if sky == null: sky = load(DIR + "tex/studio_sky.hdr")
	for n: String in ["hull", "visor", "stone", "blade", "halo", "cape"]:
		var m := _mat(n); m.set_shader_parameter("t_sky", sky); m.set_shader_parameter("rim_dir", rim_dir); m.set_shader_parameter("rim_col", rim_col)
	for k: String in ["albedo", "orm", "normal"]: mats["hull"].set_shader_parameter("t_" + k, Q.tex(DIR + "tex/hf_" + k + ".png"))
	Q.swap(rig, "high_five")
	mats["visor"].set_shader_parameter("t_eye", load(DIR + "tex/eye.png")); mats["cape"].set_shader_parameter("t_weave", load(DIR + "tex/weave.png"))
	skel = rig.find_children("*", "Skeleton3D", true, false)[0]
	for mi: MeshInstance3D in rig.find_children("*", "MeshInstance3D", true, false):
		mi.extra_cull_margin = 2.0; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		for i in mi.mesh.get_surface_count():
			var nm := str(mi.mesh.surface_get_material(i).resource_name); mi.set_surface_override_material(i, mats["hull" if nm == "body" else nm])
	if lights:
		_lamp("blade", Vector3(0, 0, .22), Color(1., .16, .30), 0.40, 1.0); _lamp("blade", Vector3(0, 0, .40), Color(1., .16, .30), 0.45, .95); _lamp("faR", Vector3(-.125, -.096, 0), Color(1., .18, .32), .26, .34)
	if blade_power > 0.:
		var hb := BoneAttachment3D.new(); hb.bone_name = "blade"; skel.add_child(hb); var hq := MeshInstance3D.new(); var hm := QuadMesh.new(); hm.size = Vector2.ONE; hq.mesh = hm; hq.extra_cull_margin = 2.; hq.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; hq.material_override = mats["halo"]; hb.add_child(hq)
	if aura > 0.:
		var b := BoneAttachment3D.new(); b.bone_name = "faR"; skel.add_child(b); var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2.ONE; q.mesh = qm; q.position = Vector3(-.075, -.096, 0); q.extra_cull_margin = 2.; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := _mat("aura"); q.material_override = m; b.add_child(q)
	_pose()
func _streaks() -> void:
	for f in fx: f.queue_free()
	fx.clear()
	if pose != "strike" or aura <= 0.: return
	var hd := skel.get_bone_global_pose(skel.find_bone("head")); var tx: Array[float] = [.26, .80, 1.34, 1.87, 2.38]
	for i in 5: # place of the lamp on the crest, then a ribbon against the direction of the dash
		var u: float = tx[i]; var p := hd * (Vector3(-.03, 3.35 + u * .42, .30 - u * .90) * .0787); var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(1.5 - i * .12, .030); q.mesh = qm; var m := ShaderMaterial.new(); m.shader = load(DIR + "streak.gdshader"); m.set_shader_parameter("col", LAMPS[i]); q.material_override = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		skel.add_child(q); q.position = p + Vector3(qm.size.x * .5, .012 * i, -.06); q.rotation_degrees.z = 3. + i * 1.2; fx.append(q)
func _lamp(bone: String, at: Vector3, col: Color, e: float, r: float) -> void:
	var b := BoneAttachment3D.new(); b.bone_name = bone; skel.add_child(b); var l := OmniLight3D.new(); l.position = at; l.light_color = col; l.light_energy = e * blade_power; l.omni_range = r; l.omni_attenuation = 1.3; l.light_specular = .6; l.shadow_enabled = false; b.add_child(l)
func _pose() -> void:
	var ap: AnimationPlayer = rig.find_children("*", "AnimationPlayer", true, false)[0]; ap.play(pose); ap.seek(.2, true); ap.pause()
	for mi: MeshInstance3D in rig.find_children("cape_*", "MeshInstance3D", true, false): mi.visible = mi.name == "cape_" + pose
	if mats.has("aura"): mats["aura"].set_shader_parameter("lean", Vector2(-.53, .85) if pose != "strike" else Vector2(.80, .60)); mats["aura"].set_shader_parameter("power", aura * (1.4 if pose == "strike" else 1.))
	_streaks()

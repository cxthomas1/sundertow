extends Node3D
## HUMPH for the look test. One skinned figure, two texture sets, poses and faces as data (humph.json, humph.bin, made by build/).
## Set `pose` ("hover" or "hit") before adding it to the tree. Feet of the stage are at y = 0, he looks to the left of the picture like in the approved drawing.
const D := "res://look_test/humph/"
const Q := preload("res://look_test/quality.gd")
var pose := "hover"
var unit := 0.1            ## size of one game unit
var level := 0.74          ## fuel in the glass, 0 to 1
var face := {}             ## expression weights: hurt, stern, blink, wide. empty = the one that belongs to the pose
var jet := 1.0
var tex_size := 2048       ## 1024 or 512 to see the phone version
var skel: Skeleton3D
var mats := {}
var parts := {}
static var _data := {}
static var _bin: PackedByteArray
static var _tex := {}
const FACE := {"hover": {"stern": 0.45}, "hit": {"wide": 0.85, "hurt": 0.20}}
func _ready() -> void:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string(D + "humph.json")); _bin = FileAccess.get_file_as_bytes(D + "humph.bin")
	scale = Vector3.ONE * unit
	skel = Skeleton3D.new(); add_child(skel); var skin := Skin.new(); var bones: Array = _data["bones"]
	for i in bones.size():
		var b: Dictionary = bones[i]; skel.add_bone(b["name"]); if int(b["parent"]) >= 0: skel.set_bone_parent(i, int(b["parent"]))
		skin.add_bind(i, _x(b["bind"]).affine_inverse())
	var glob: Array = _data["poses"][pose]
	for i in bones.size():
		var g := _x(glob[i]); var p := int(bones[i]["parent"]); var l := _x(glob[p]).affine_inverse() * g if p >= 0 else g
		skel.set_bone_pose_position(i, l.origin); skel.set_bone_pose_rotation(i, l.basis.get_rotation_quaternion()); skel.set_bone_pose_scale(i, l.basis.get_scale())
	_mat("skin", {"t_albedo": "skin_albedo", "t_normal": "skin_normal", "t_orm": "skin_orm"}); _mat("gear", {"t_albedo": "gear_albedo", "t_normal": "gear_normal", "t_orm": "gear_orm", "t_weave": "weave"}); _mat("eye", {}); _mat("glass", {}); _mat("liquid", {}); _mat("shard", {})
	var h := StandardMaterial3D.new(); h.albedo_texture = tex("hose_albedo"); h.normal_enabled = true; h.normal_texture = tex("hose_normal"); h.roughness_texture = tex("hose_orm"); h.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN; h.ao_enabled = true; h.ao_texture = tex("hose_orm"); h.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED; h.albedo_color = Color(.62, .60, .60); h.metallic_specular = .22; h.normal_scale = 1.25; mats["hose"] = h      # rubber: matte, no shine
	for n: String in ["skin", "gear", "eye", "hose", "shard"]: _part(n, n, skin)
	_part("liquid", "glass", skin); _part("glass", "glass", skin); Q.swap(self, "humph"); mats["liquid"].render_priority = 0; mats["glass"].render_priority = 1
	for n: String in ["shard", "liquid", "glass"]: (parts[n] as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var f: Dictionary = face if not face.is_empty() else FACE.get(pose, {})
	for k: String in f: var m := parts["skin"] as MeshInstance3D; m.set_blend_shape_value(m.find_blend_shape_by_name(k), f[k])
	var up := 1.0; var low := 1.0
	if f.has("hurt"): up = lerpf(1, .40, f["hurt"]); low = lerpf(1, .62, f["hurt"]); mats["skin"].set_shader_parameter("hurt_flush", .8 * float(f["hurt"]))
	if f.has("stern") : up = lerpf(1, .80, f["stern"]); low = lerpf(1, .88, f["stern"])
	mats["eye"].set_shader_parameter("open_up", up); mats["eye"].set_shader_parameter("open_low", low); mats["eye"].set_shader_parameter("look", Vector2(0.03, -.03) if pose == "hover" else Vector2(-.02, -.02))
	if pose == "hit": jet = 0.0
	if jet > 0.0: _jets()
	_aura()
	_fuel()
func _process(_d: float) -> void: _fuel()
func bone(n: String) -> Transform3D: return skel.global_transform * skel.get_bone_global_pose(skel.find_bone(n))
func _fuel() -> void:
	# the surface of the liquid stays level while he tilts
	var g := bone("pack"); var ax := func(v: Vector3) -> Vector3: return g * (Basis(Vector3.UP, 0.80) * v)
	mats["liquid"].set_shader_parameter("surface_point", ax.call(Vector3(1.22, lerpf(-1.0, 1.0, level), 0))); mats["liquid"].set_shader_parameter("shard_point", ax.call(Vector3(1.22, -.50, 0))); mats["liquid"].set_shader_parameter("unit", unit)
func _x(a: Array) -> Transform3D: return Transform3D(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8]), Vector3(a[9], a[10], a[11]))
func tex(n: String) -> Texture2D:
	var key := n + str(tex_size) + str(Q.on)
	if Q.on and not _tex.has(key) and ResourceLoader.exists(Q.LITE + "tex/humph_" + n + ".png"): _tex[key] = load(Q.LITE + "tex/humph_" + n + ".png")      # light version
	if not _tex.has(key) and ResourceLoader.exists(D + "tex/" + n + ".png"): _tex[key] = Q.tex(D + "tex/" + n + ".png")      # imported (in the web build)
	if not _tex.has(key):
		var im := Image.new(); im.load_png_from_buffer(FileAccess.get_file_as_bytes(D + "tex/" + n + ".png")); if im.get_width() > tex_size: im.resize(tex_size, tex_size, Image.INTERPOLATE_LANCZOS)
		im.generate_mipmaps(); _tex[key] = ImageTexture.create_from_image(im)
	return _tex[key]
func _mat(n: String, t: Dictionary) -> void:
	var m := ShaderMaterial.new(); m.shader = load(D + n + ".gdshader"); mats[n] = m
	for k: String in t: m.set_shader_parameter(k, tex(t[k]))
func _f(a: Array) -> PackedFloat32Array: return _bin.slice(int(a[0]), int(a[0]) + int(a[1]) * 4).to_float32_array()
func _i(a: Array) -> PackedInt32Array: return _bin.slice(int(a[0]), int(a[0]) + int(a[1]) * 4).to_int32_array()
func _v3(f: PackedFloat32Array) -> PackedVector3Array:
	var o := PackedVector3Array(); o.resize(f.size() / 3); for k in o.size(): o[k] = Vector3(f[3*k], f[3*k+1], f[3*k+2])
	return o
func _part(n: String, src: String, skin: Skin) -> void:
	var s: Dictionary = _data["surfaces"][src]; var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = _v3(_f(s["v"])); a[Mesh.ARRAY_NORMAL] = _v3(_f(s["n"])); a[Mesh.ARRAY_TANGENT] = _f(s["t"]); a[Mesh.ARRAY_BONES] = _i(s["j"]); a[Mesh.ARRAY_WEIGHTS] = _f(s["w"]); a[Mesh.ARRAY_INDEX] = _i(s["i"])
	var u := _f(s["uv"]); var uv := PackedVector2Array(); uv.resize(u.size() / 2); for k in uv.size(): uv[k] = Vector2(u[2*k], u[2*k+1])
	a[Mesh.ARRAY_TEX_UV] = uv; var me := ArrayMesh.new(); var bl := []; me.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	for k: String in s["morphs"]:
		me.add_blend_shape(k); var b := []; b.resize(Mesh.ARRAY_MAX); var dv := _v3(_f(s["morphs"][k][0])); var dn := _v3(_f(s["morphs"][k][1])); for q in dv.size(): dv[q] += a[Mesh.ARRAY_VERTEX][q]; dn[q] = (dn[q] + a[Mesh.ARRAY_NORMAL][q]).normalized()
		b[Mesh.ARRAY_VERTEX] = dv; b[Mesh.ARRAY_NORMAL] = dn; b[Mesh.ARRAY_TANGENT] = a[Mesh.ARRAY_TANGENT]; bl.append(b)
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, bl); var mi := MeshInstance3D.new(); mi.mesh = me; mi.material_override = mats[n]; mi.name = n; mi.skin = skin; skel.add_child(mi); mi.skeleton = NodePath(".."); mi.custom_aabb = AABB(Vector3(-12, -4, -12), Vector3(24, 24, 24)); parts[n] = mi
## The light of the shard in the tank, as on the sheet: tongues of plasma that stand out behind his back. It is there in every pose
func _aura() -> void:
	var x := skel.get_bone_global_pose(skel.find_bone("pack")); var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE; mi.mesh = q; var m := ShaderMaterial.new(); m.shader = load("res://look_test/high_five/aura.gdshader"); var hurt := pose == "hit"
	for o: Array in [["lean", Vector2(.80, .60) if not hurt else Vector2(.93, .36)], ["from", Vector2(.18, .12) if hurt else Vector2.ZERO], ["size", Vector2(.92, .74) * (9.0 if not hurt else 12.5) * unit], ["power", .95], ["seed", 6.3], ["edge", Color(.0, .42, .34)], ["body", Color(.03, .88, .58)], ["heart", Color(.60, 1., .84)]]: m.set_shader_parameter(o[0], o[1])
	mi.name = "aura"; mi.sorting_offset = 4.0; m.render_priority = 12 if hurt else 0; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.extra_cull_margin = 2.0; add_child(mi); mi.position = x * (Basis(Vector3.UP, 0.80) * Vector3(1.25, .1, 0))
func _jets() -> void:
	for k in ["n", "f"]:
		var x := skel.get_bone_global_pose(skel.find_bone("noz_" + k)); var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE; mi.mesh = q; var m := ShaderMaterial.new(); m.shader = load("res://look_test/plasma.gdshader")
		for o: Array in [["axis", -x.basis.y.normalized()], ["len", 6.6 * unit], ["wide", 1.05 * unit], ["power", jet], ["seed", 3.7 if k == "n" else 1.1], ["deep", Color(.0, .42, .34)], ["body", Color(.03, .92, .60)], ["heart", Color(.68, 1., .87)]]: m.set_shader_parameter(o[0], o[1])
		mi.name = "jet_" + k; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.extra_cull_margin = 2.0; add_child(mi); mi.position = x * Vector3(0, -.55, 0); mi.sorting_offset = 5.0
	var g := skel.get_bone_global_pose(skel.find_bone("noz_n")); var l := OmniLight3D.new(); l.light_color = Color(.20, 1., .66); l.light_energy = 2.4 * jet; l.omni_range = 5.0 * unit; l.omni_attenuation = 1.6; add_child(l); l.position = g * Vector3(-.4, -1.8, 0)
	var p := skel.get_bone_global_pose(skel.find_bone("pack")); var l2 := OmniLight3D.new(); l2.light_color = Color(.30, 1., .76); l2.light_energy = .22; l2.omni_range = 2.6 * unit; l2.omni_attenuation = 1.4; add_child(l2); l2.position = p * (Basis(Vector3.UP, 0.80) * Vector3(2.2, -.35, 0))

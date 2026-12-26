extends SceneTree
## Test pictures of HIGH FIVE in the renderer of the browser (Compatibility, WebGL 2). art/shot.sh res://look_test/high_five/look.gd -- <picture> <out.png> [width height]
## Own small stand: a round piece of deck, a planet out of focus, one key light with real shadow, one blue light from behind, the sky panorama for soft light and mirror pictures.
const D := "res://look_test/high_five/"
const K := .0787
const U := Vector3(K, K, K)
var deck: ShaderMaterial
var shadow_far := 9.
var figures: Array = []
# picture: pose, turn of the figure, eye, target (units of the drawing), fov, backdrop shift
var P := {
	"ready": ["ready", 0., Vector3(-1.6, 4.5, 36), Vector3(-.4, 11.7, 0), 41.5, Vector2(.0, .0)],
	"strike": ["strike", 0., Vector3(-7.3, 5.5, 74), Vector3(-9.0, 11.6, 0), 24., Vector2(.05, .0)],
	"face": ["ready", 0., Vector3(-6.5, 17.2, 26), Vector3(-1.2, 19.2, .5), 22., Vector2(-.1, .1)],
	"arm": ["ready", 0., Vector3(-6., 9.4, 27), Vector3(-7.4, 10.6, 0), 22., Vector2(.0, .1)],
	"back": ["ready", 0., Vector3(22, 9, -28), Vector3(1.6, 11.4, -1), 41.5, Vector2(-.1, .0)],
	"cape": ["ready", 0., Vector3(16, 7, 27), Vector3(4.5, 11.0, 0), 28., Vector2(.0, .0)],
	"legs": ["ready", 0., Vector3(-3, 5.5, 26), Vector3(-1.2, 4.6, 0), 24., Vector2(.0, -.1)],
	"game": ["", 0., Vector3(0, 20, 150), Vector3(0, 15, 0), 24., Vector2(.0, .0)],
}
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var name := a[0]; var out := a[1]; var w := int(a[2]) if a.size() > 2 else 1920; var h := int(a[3]) if a.size() > 3 else 1080
	var p: Array = P[name]; var vp := SubViewport.new(); vp.size = Vector2i(w, h); vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	RenderingServer.directional_shadow_atlas_set_size(4096, true); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	shadow_far = (p[3] as Vector3).distance_to(p[2]) * K + (4. if name == "game" else 1.6); var s := Node3D.new(); vp.add_child(s); world(s, p[5])
	if name == "game":
		var f1 := fighter(s, "strike", 0); f1.position = Vector3(1.3, 0, 0); var f2 := fighter(s, "ready", 0); f2.position = Vector3(-1.5, 0, 0)
	else: fighter(s, p[0], p[1])
	var c := Camera3D.new(); s.add_child(c); c.transform = Transform3D(Basis.looking_at(((p[3] - p[2]) as Vector3).normalized()), p[2] * U); c.fov = p[4]; c.near = .1; c.far = 60.; c.current = true
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); var dist := 45.; var hh := 2. * dist * tan(deg_to_rad(p[4] / 2.)) * 1.12; qm.size = Vector2(hh * 16. / 9., hh); q.mesh = qm; var bm := StandardMaterial3D.new(); bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; bm.albedo_texture = load(D + "tex/backdrop.png"); bm.disable_receive_shadows = true; q.material_override = bm; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.add_child(q); q.position = Vector3((p[5] as Vector2).x * hh * .5, (p[5] as Vector2).y * hh * .5, -dist)
	for i in 3: await process_frame
	feet(figures)
	for i in 3: await process_frame
	var t := Time.get_ticks_msec(); await RenderingServer.frame_post_draw; t = Time.get_ticks_msec() - t
	vp.get_texture().get_image().save_png(out if out.begins_with("/") else ProjectSettings.globalize_path("res://").path_join("..").path_join(out))
	print(name, " ms on this machine without graphics card: ", t, "  triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), "  draw calls ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), "  texture MB ", snappedf(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576., .1)); quit()
func fighter(s: Node3D, pose: String, turn: float) -> Node3D:
	var f: Node3D = load(D + "high_five.gd").new(); f.set("pose", pose); s.add_child(f); f.rotation_degrees.y = turn; figures.append(f); return f
func world(s: Node3D, _shift: Vector2) -> void:
	var e := Environment.new(); var sky := Sky.new(); var pm := PanoramaSkyMaterial.new(); pm.panorama = load(D + "tex/studio_sky.hdr"); sky.sky_material = pm; sky.radiance_size = Sky.RADIANCE_SIZE_256
	e.background_mode = Environment.BG_SKY; e.sky = sky; e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_energy = .62; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; e.tonemap_exposure = 1.0; e.tonemap_white = 5.0; e.glow_enabled = true; e.glow_intensity = .9; e.glow_strength = 1.0; e.glow_bloom = .0; e.glow_hdr_threshold = 2.0; e.glow_hdr_scale = 2.; e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	var we := WorldEnvironment.new(); we.environment = e; s.add_child(we)
	var k := DirectionalLight3D.new(); s.add_child(k); k.basis = Basis.looking_at(-Vector3(-.52, .70, .50).normalized()); k.light_color = Color(1., .95, .87); k.light_energy = 3.0; k.shadow_enabled = true; k.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; k.directional_shadow_max_distance = shadow_far; k.shadow_blur = 1.6; k.shadow_bias = .04; k.shadow_normal_bias = 1.6; k.light_angular_distance = 1.0
	var b := DirectionalLight3D.new(); s.add_child(b); b.basis = Basis.looking_at(-Vector3(.80, .42, -.62).normalized()); b.light_color = Color(.55, .80, 1.); b.light_energy = 1.7; b.light_specular = .45
	var g := DirectionalLight3D.new(); s.add_child(g); g.basis = Basis.looking_at(-Vector3(.35, -.55, .76).normalized()); g.light_color = Color(.80, .74, 1.); g.light_energy = .55; g.light_specular = .0 # light that comes back from the deck
	var d := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 2.6; cy.bottom_radius = 2.54; cy.height = .12; cy.radial_segments = 96; d.mesh = cy; d.position.y = -.06; var m := ShaderMaterial.new(); m.shader = load(D + "deck.gdshader")
	for k2: String in ["albedo", "orm", "normal"]: m.set_shader_parameter("t_" + k2, load(D + "tex/deck_" + k2 + ".png"))
	d.material_override = m; s.add_child(d); deck = m
func feet(list: Array) -> void:
	var a: Array[Vector4] = []
	for f: Node3D in list:
		var sk: Skeleton3D = f.get("skel")
		for b: String in ["foR", "foL"]: var g := sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)); var z := g.basis.z; a.append(Vector4(g.origin.x, g.origin.z, atan2(z.x, z.z), clampf(1. - (g.origin.y - .115) * 9., 0., 1.)))
	while a.size() < 4: a.append(Vector4.ZERO)
	deck.set_shader_parameter("foot", PackedVector4Array(a))

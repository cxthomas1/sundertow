extends SceneTree
## Test pictures of HUMPH in the renderer of the browser. art/shot.sh res://look_test/humph/look.gd -- <view> <out.png> [WxH] [options joined with +]
const D := "res://look_test/humph/"
# view: pose, turn, eye, target (game units), angle of view
var V := {
	"hover": ["hover", 0.0, Vector3(0, 9.5, 41), Vector3(.9, 7.2, 0), 21.5], "hit": ["hit", 0.0, Vector3(0, 9.0, 41), Vector3(.4, 7.4, 0), 22.5],
	"face": ["hover", 0.0, Vector3(-2.2, 12.2, 19), Vector3(-.9, 11.7, 0), 19.0], "hitface": ["hit", 0.0, Vector3(1.2, 10.6, 20), Vector3(1.6, 10.9, 0), 20.0],
	"pack": ["hover", 232.0, Vector3(.6, 9.6, 24), Vector3(.6, 9.3, 0), 27.0], "gun": ["hover", 0.0, Vector3(-6, 8.6, 18), Vector3(-2.6, 7.4, 1), 22.0], "legs": ["hover", 0.0, Vector3(-3, 5.6, 22), Vector3(.8, 3.6, 0), 22.0],
	"game": ["", 0.0, Vector3(0, 16, 84), Vector3(0, 9.5, 0), 24.0]}
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var out := a[1]; var wh := (a[2] if a.size() > 2 else "1920x1080").split("x"); var opt := (a[3] if a.size() > 3 else "").split("+"); var p: Array = V[a[0]]
	var vp := SubViewport.new(); vp.size = Vector2i(int(wh[0]), int(wh[1])); vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	RenderingServer.directional_shadow_atlas_set_size(4096, true); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
	if "road" in opt: await _road(a, vp, opt); return
	var s := Node3D.new(); vp.add_child(s); var deck := world(s, opt, (p[2] as Vector3).distance_to(p[3]) * .1 + 1.3); var t0 := Time.get_ticks_msec(); var figs := []
	for w: Array in ([["hover", 1.35, 0.0], ["hit", -1.5, 0.35]] if a[0] == "game" else [[p[0], 0.0, 0.0]]):
		var f: Node3D = load(D + "humph.gd").new(); f.pose = w[0]; if "small" in opt: f.tex_size = 1024
		s.add_child(f); f.position = Vector3(w[1], w[2], 0); f.rotation_degrees.y = p[1]; figs.append(f)
	if "clay" in opt: await process_frame
	if "clay" in opt: for f: Node3D in figs: for n: String in ["skin", "gear"]: var m := StandardMaterial3D.new(); m.albedo_color = Color(.6, .6, .6); (f.parts[n] as MeshInstance3D).material_override = m
	var c := Camera3D.new(); s.add_child(c); c.transform = Transform3D(Basis.looking_at(((p[3] - p[2]) as Vector3).normalized()), p[2] * .1); c.fov = p[4]; c.near = maxf((p[2] as Vector3).distance_to(p[3]) * .1 - 1.6, .05); c.far = 60.0; c.current = true
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); var hh := 2.0 * 40.0 * tan(deg_to_rad(p[4] / 2.0)) * 1.04; qm.size = Vector2(hh * 16.0 / 9.0, hh); q.mesh = qm; var bm := StandardMaterial3D.new(); bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; bm.albedo_texture = png("stand/backdrop.png"); q.material_override = bm; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.add_child(q); q.position = Vector3(0, 0, -40)
	deck.set_shader_parameter("spot", Vector4(0.0, 0.0, .55, .5)); var t1 := Time.get_ticks_msec()
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw; vp.get_texture().get_image().save_png(out if out.begins_with("/") else ProjectSettings.globalize_path("res://").path_join("..").path_join(out))
	print(a[0], ": build ", t1 - t0, " ms, picture ", Time.get_ticks_msec() - t1, " ms, triangles ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), ", draws ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), ", shadow triangles ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), " draws ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), ", textures ", snappedf(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, .1), " MB"); quit()
## The same figure in the arena of the look test (../arena), with its camera and its light
var R := {"hover": [.2, 7.7, 17.0], "hit": [.9, 7.2, 17.6], "game": [0.0, 12.0, 46.0], "pack": [-.2, 9.2, 15.5]}
func _road(a: PackedStringArray, vp: SubViewport, opt: PackedStringArray) -> void:
	await process_frame
	var road: Node3D = load("res://look_test/arena/ice_road.gd").new(); vp.add_child(road); road.setup({"mirror": "mirror" in opt, "glow": not "noglow" in opt, "shadow": not "noshadow" in opt}); var p: Array = V[a[0]]
	var c: Array = R.get(a[0], [0.0, 8.0, 22.0]); road.view(Vector2(c[0], c[1]), c[2], -.03 if a[0] == "hit" else 0.0)
	if not R.has(a[0]): road.cam.transform = Transform3D(Basis.looking_at(((p[3] - p[2]) as Vector3).normalized()), p[2] * .1); road.cam.fov = p[4]; road.key.directional_shadow_max_distance = (p[2] as Vector3).distance_to(p[3]) * .1 + 1.5; road.cam.near = maxf((p[2] as Vector3).distance_to(p[3]) * .1 - 1.6, .05)
	road.key.shadow_normal_bias = 2.6; road.key.shadow_bias = .05; road.advance(1.5)
	for w: Array in ([["hover", 13.5, 0.0], ["hit", -13.5, 3.5]] if a[0] == "game" else [[p[0], 0.0, 0.0]]):
		var f: Node3D = load(D + "humph.gd").new(); f.pose = w[0]; if "small" in opt: f.tex_size = 1024
		f.position = Vector3(w[1], w[2], 0) * .1; f.rotation_degrees.y = p[1]; road.enter(f, [Vector3(w[1] - 1.2, 0, 1.6), Vector3(w[1] + 1.6, 0, 1.6)] if w[0] == "hover" else [])
	var t1 := Time.get_ticks_msec()
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw; vp.get_texture().get_image().save_png(a[1] if a[1].begins_with("/") else ProjectSettings.globalize_path("res://").path_join("..").path_join(a[1]))
	print(a[0], " in the arena: picture ", Time.get_ticks_msec() - t1, " ms, triangles ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), ", draws ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), ", textures ", snappedf(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, .1), " MB"); quit()
func png(f: String) -> Texture2D: var im := Image.new(); im.load_png_from_buffer(FileAccess.get_file_as_bytes(D + f)); im.generate_mipmaps(); return ImageTexture.create_from_image(im)
func world(s: Node3D, opt: PackedStringArray, reach: float) -> ShaderMaterial:
	var im := Image.create_from_data(1024, 512, false, Image.FORMAT_RGBAH, FileAccess.get_file_as_bytes(D + "stand/sky.f16")); var e := Environment.new(); var sky := Sky.new(); var pm := PanoramaSkyMaterial.new(); pm.panorama = ImageTexture.create_from_image(im); sky.sky_material = pm; sky.radiance_size = Sky.RADIANCE_SIZE_256
	e.background_mode = Environment.BG_SKY; e.sky = sky; e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_energy = .50; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_ACES if "aces" in opt else (Environment.TONE_MAPPER_AGX if "agx" in opt else Environment.TONE_MAPPER_FILMIC); e.tonemap_exposure = 1.0; e.tonemap_white = 6.0
	if not "noglow" in opt: e.glow_enabled = true; e.glow_intensity = .55; e.glow_strength = 1.0; e.glow_bloom = .0; e.glow_hdr_threshold = 1.0; e.glow_hdr_scale = 2.0; e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	var we := WorldEnvironment.new(); we.environment = e; s.add_child(we)
	var k := DirectionalLight3D.new(); s.add_child(k); k.basis = Basis.looking_at(-Vector3(-.52, .70, .50).normalized()); k.light_color = Color(1., .93, .82); k.light_energy = 1.75; k.shadow_enabled = not "noshadow" in opt; k.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; k.directional_shadow_max_distance = reach; k.shadow_blur = 1.4; k.shadow_bias = .06; k.shadow_normal_bias = 2.2; k.light_angular_distance = 1.0
	var b := DirectionalLight3D.new(); s.add_child(b); b.basis = Basis.looking_at(-Vector3(.80, .42, -.62).normalized()); b.light_color = Color(.66, .84, 1.); b.light_energy = 1.7; b.light_specular = 1.1
	var d := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 2.3; cy.bottom_radius = 2.24; cy.height = .10; cy.radial_segments = 128; d.mesh = cy; d.position.y = -.05; var m := ShaderMaterial.new(); m.shader = load(D + "stand/deck.gdshader"); m.set_shader_parameter("t_deck", png("stand/deck.png")); m.set_shader_parameter("t_n", png("stand/deck_normal.png")); d.material_override = m; s.add_child(d); return m

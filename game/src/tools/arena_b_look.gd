extends SceneTree
## The Ice Road with the four approved figures in play, at the real camera, plus the tests of the style guide. Pictures only, no match (for a match: capture.gd ... arena_b).
## art/shot.sh res://src/tools/arena_b_look.gd -- <out_dir> <views> [WxH] [tick] [options]
## views: name:x:y:h[:close] (centre and height in u), joined with commas; close = the figures stand together. options, joined with +: none (no figures), dark (the picture of an ultimate), grey (also 320 x 180 in lightness), norim, seq (4 pictures, 2 s apart), nums
const FIG := {"skip": ["../out/concepts/v3/skip_c_figure.png", 0.0], "high_five": ["../out/concepts/v2/approved/high_five_figure.png", 0.0], "humph": ["../out/concepts/v2/approved/humph_figure.png", 0.0], "qualm": ["../out/concepts/v3/qualm_b_figure.png", 0.0]}
const PLAY := [["skip", -41, 27, 1], ["high_five", -18, 0, 1], ["qualm", 24, 3.0, 1], ["humph", 50, 44, 1]]
const NEAR := [["skip", -26, 0, 1], ["high_five", -5, 0, 1], ["qualm", 24, 3.0, 1], ["humph", 3, 54, 1]]
const LINE := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D art : filter_linear_mipmap; uniform vec2 px = vec2(0.01); uniform float line = 1.0;
void fragment(){ vec4 c = texture(art, UV); float a = c.a; float b = 0.0; for (int i = 0; i < 16; i++) { float r = float(i) * 0.3927; b = max(b, texture(art, UV + vec2(cos(r), sin(r)) * px).a); } vec3 k = mix(vec3(0.875, 0.910, 1.0), c.rgb, a); if (max(a, b * line) < 0.5) discard; ALBEDO = k; }
"""
func _initialize() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args(); var out := a[0]; var wh := (a[2] if a.size() > 2 else "1920x1080").split("x"); var frame := int(a[3]) if a.size() > 3 else 90; var opt := (a[4] if a.size() > 4 else "").split("+"); DirAccess.make_dir_recursive_absolute(out)
	var vp := SubViewport.new(); vp.size = Vector2i(int(wh[0]), int(wh[1])); vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; root.add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#ff00ff"); var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var ss := SimStage.load_id("arena_b"); var sv: StageView = load("res://src/view/stages/arena_b.gd").new(); vp.add_child(sv); sv.setup(ss); var cam := CameraRig.new(); vp.add_child(cam); cam.setup(ss.camera); cam.current = true
	sv.t = frame; var screen := FxScreen.new(); vp.add_child(screen); if "dark" in opt: screen.backdrop("ult", Vector2(-41, 38), 60)
	for v: String in a[1].split(","):
		var p := v.split(":"); var at := Vector2(float(p[1]), float(p[2])); var h := float(p[3]); cam.snap(at, h); var cast: Array = [] if "none" in opt else (NEAR if p.size() > 4 else PLAY); var crew := []
		for c: Array in cast: crew.append(_figure(vp, c, h, 0.0 if "norim" in opt else float(sv.rim)))
		if "dark" in opt: for i in 12: screen.tick(at, h, float(vp.size.x) / vp.size.y, cam.position.z, false, 0.0)
		sv.set_dark(screen.dark(), Color(0.165, 0.071, 0.31)); sv.tick(_fake(ss, cast))
		for k in (4 if "seq" in opt else 1):
			if k > 0: for i in 120: sv.tick(_fake(ss, cast))
			var img := await _shoot(vp); var file := "%s/%s%s.png" % [out, p[0], "_%d" % k if "seq" in opt else ""]; img.save_png(file); print(file, "  ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), " triangles, ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), " draws")
			if "grey" in opt or "nums" in opt:
				for m in crew: m.visible = false
				var bare := await _shoot(vp); for m in crew: m.visible = true
				_numbers(img, bare, cast, at, h)
				if "grey" in opt: var g3 := img.duplicate(); g3.resize(int(180.0 * vp.size.x / vp.size.y), 180, Image.INTERPOLATE_LANCZOS); _grey(g3); g3.save_png(file.replace(".png", "_grey.png"))
		for m in crew: m.queue_free()
	quit()
func _grey(g: Image) -> void:
	for y in g.get_height():
		for x in g.get_width(): var l := _l(g.get_pixel(x, y)) / 100.0; g.set_pixel(x, y, Color(l, l, l))
class Man:
	var pos := Vector2.ZERO
	var dead := false
class Sim:
	var fighters := []
func _fake(_s, cast: Array) -> Sim:
	var s := Sim.new()
	for c: Array in cast: var m := Man.new(); m.pos = Vector2(c[1], c[2]); s.fighters.append(m)
	return s
func _figure(vp: Node, c: Array, h: float, rim: float) -> MeshInstance3D:
	var im := Image.load_from_file(ProjectSettings.globalize_path("res://").path_join(FIG[c[0]][0])); im.convert(Image.FORMAT_RGBA8); var r := im.get_used_rect(); var big := Image.create_empty(r.size.x + 40, r.size.y + 40, false, Image.FORMAT_RGBA8); big.blit_rect(im, r, Vector2i(20, 20)); im = big; im.generate_mipmaps(); var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(im.get_size()) / 400.0; m.mesh = q
	var mt := ShaderMaterial.new(); var sh := Shader.new(); sh.code = LINE; mt.shader = sh; mt.set_shader_parameter("art", ImageTexture.create_from_image(im)); mt.set_shader_parameter("px", Vector2(0.117 * rim * 40.0, 0.117 * rim * 40.0) / Vector2(im.get_size())); mt.set_shader_parameter("line", 1.0 if rim > 0.0 else 0.0); m.material_override = mt
	m.position = Vector3(c[1] * 0.1, c[2] * 0.1 + q.size.y * 0.5 - 0.05, 0); m.scale.x = c[3]; vp.add_child(m); return m
func _shoot(vp: SubViewport) -> Image: vp.render_target_update_mode = SubViewport.UPDATE_ONCE; await process_frame; await RenderingServer.frame_post_draw; return vp.get_texture().get_image()
static func _l(c: Color) -> float: var q := c.srgb_to_linear(); var y := 0.2126 * q.r + 0.7152 * q.g + 0.0722 * q.b; return 116.0 * pow(y, 1.0 / 3.0) - 16.0 if y > 0.008856 else 903.3 * y
## Lightness behind the fight (x -90..90, y 2..85 u) and how far every figure is from what is behind it.
func _numbers(img: Image, bare: Image, cast: Array, c: Vector2, h: float) -> void:
	var k := img.get_height() / h; var o := Vector2(img.get_width(), img.get_height()) * 0.5; var all := []; var mid := 0; var dark := 0
	for y in range(maxi(0, int(o.y - (85 - c.y) * k)), mini(img.get_height(), int(o.y - (2 - c.y) * k)), 4):
		for x in range(maxi(0, int(o.x + (-90 - c.x) * k)), mini(img.get_width(), int(o.x + (90 - c.x) * k)), 4): var l := _l(bare.get_pixel(x, y)); all.append(l); mid += 1 if l > 45.0 and l < 65.0 else 0; dark += 1 if l <= 42.0 else 0
	all.sort(); print("  behind the fight: L* 5/50/95 %%: %.0f %.0f %.0f, 45 to 65: %.1f %%, 42 or less: %.1f %%" % [all[all.size() / 20], all[all.size() / 2], all[all.size() * 19 / 20], 100.0 * mid / all.size(), 100.0 * dark / all.size()])
	for f: Array in cast:
		var p := Vector2(o.x + (f[1] - c.x) * k, o.y - (f[2] - c.y) * k); var n := 0; var ok := 0; var sf := 0.0; var sb := 0.0
		for y in range(maxi(0, int(p.y - 26 * k)), mini(img.get_height(), int(p.y + 2)), 2):
			for x in range(maxi(0, int(p.x - 15 * k)), mini(img.get_width(), int(p.x + 15 * k)), 2):
				var a := img.get_pixel(x, y); var b := bare.get_pixel(x, y)
				if absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.05: var lf := _l(a); var lb := _l(b); n += 1; ok += 1 if absf(lf - lb) >= 15.0 else 0; sf += lf; sb += lb
		if n > 0: print("  %-10s L* %.0f, behind %.0f, %.0f %% of it is 15 or more away" % [f[0], sf / n, sb / n, 100.0 * ok / n])

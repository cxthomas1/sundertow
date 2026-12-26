extends SceneTree
## The small pictures of the faces for the display, taken from the bodies themselves: art/shot.sh res://look_test/portrait.gd -- <who,who>
const SHOT := {"skip": ["kick", 0.0, Vector2(-2.9, 14.0), 4.3], "high_five": ["ready", 10.0, Vector2(0.7, 16.2), 4.8], "humph": ["hover", 10.0, Vector2(-2.2, 12.1), 7.0]}
func _initialize() -> void:
	await process_frame
	for who: String in OS.get_cmdline_user_args()[0].split(","):
		var a: Array = SHOT[who]; var vp := SubViewport.new(); vp.size = Vector2i(512, 512); vp.msaa_3d = Viewport.MSAA_8X; vp.own_world_3d = true; vp.transparent_bg = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
		var s: Node3D = load("res://look_test/scene.gd").new(); vp.add_child(s); s.show_view("p:%s:%s:%s:%s:%s:%s" % [who, a[0], a[1], (a[2] as Vector2).x, (a[2] as Vector2).y, a[3]]); var r: Node3D = s.road
		r.env.background_mode = Environment.BG_CLEAR_COLOR; r.env.glow_enabled = false; r.far.visible = false; r.env.adjustment_saturation = 1.3
		for c: Node in r.get_children(): if c is Node3D and c != s.figures[who] and not c is Light3D and not c is Camera3D: c.visible = false
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw; var im := vp.get_texture().get_image(); im.resize(256, 256, Image.INTERPOLATE_LANCZOS); im.save_png("res://look_test/tex/face_%s.png" % who); print(who); vp.queue_free()
	quit()

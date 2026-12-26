extends SceneTree
## Pictures of the look test. art/shot.sh res://look_test/arena/shot.gd -- <out folder> <views> [WxH] [options joined with +]
## views: match, far, close, hit, empty, name:x:y:h. options: mirror, noglow, noshadow, ssao, nofig, agx / aces / filmic
const VIEW := {"match": [0.0, 28.0, 108.0], "far": [0.0, 30.0, 170.0], "close": [-30.0, 13.0, 58.0], "empty": [0.0, 28.0, 108.0], "hit": [2.0, 13.5, 50.0]}
var road: Node3D; var pack: Node
func _initialize() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args(); var wh := (a[2] if a.size() > 2 else "1920x1080").split("x"); var opt := (a[3] if a.size() > 3 else "").split("+"); DirAccess.make_dir_recursive_absolute(a[0])
	for v: String in a[1].split(","):
		var vp := SubViewport.new(); vp.size = Vector2i(int(wh[0]), int(wh[1])); vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
		road = load("res://look_test/arena/ice_road.gd").new(); vp.add_child(road); road.setup({"mirror": "mirror" in opt, "glow": not "noglow" in opt, "shadow": not "noshadow" in opt, "ssao": "ssao" in opt, "ice": not "noice" in opt, "soft": not "hardshadow" in opt})
		if "aces" in opt: road.env.tonemap_mode = Environment.TONE_MAPPER_ACES
		if "filmic" in opt: road.env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		var p := v.split(":"); var c: Array = VIEW.get(p[0], [0, 28, 108]) if p.size() < 4 else [float(p[1]), float(p[2]), float(p[3])]; road.view(Vector2(c[0], c[1]), c[2], -0.035 if p[0] == "hit" else 0.0); road.advance(1.5)
		if "guest" in opt: _guests(p[0] == "hit")
		elif p[0] != "empty" and not "nofig" in opt: _figures(p[0] == "hit")
		var t0 := Time.get_ticks_msec(); for i in 4: await process_frame
		await RenderingServer.frame_post_draw; var f := "%s/%s.png" % [a[0], p[0]]; vp.get_texture().get_image().save_png(f)
		print(f, "  ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), " triangles, ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), " draws, shadow ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), " triangles ", vp.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), " draws, textures ", int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0), " MB, ", Time.get_ticks_msec() - t0, " ms"); vp.queue_free(); await process_frame
	if pack != null: pack.free()
	quit()
## High Five as he stands in ../high_five, to try the light on a real fighter
func _guest(at: Vector2, pose: String, turn: float, feet: Array) -> void:
	var n: Node3D = load("res://look_test/high_five/high_five.gd").new(); n.pose = pose; n.sky = load("res://look_test/arena/tex/sky_light.hdr"); n.rim_dir = road.RIM_DIR; n.rim_col = road.RIM_COLOR; n.position = Vector3(at.x, at.y, 0) * 0.1; n.rotation.y = turn; road.enter(n, feet)
func _guests(hit: bool) -> void:
	if not hit: _guest(Vector2(-16, 0), "ready", 0.0, [Vector3(-19.5, 0, 2.6), Vector3(-12.5, 0, 2.6)]); _figures(false, "high_five"); return
	_guest(Vector2(17, 0), "strike", 0.0, []); _figures(false, "all"); _one("hit_b", -5.5, 3.6, [], true); _blow(Vector2(-1.4, 10.4), Vector2(-1.0, 0.18))
func _blow(at: Vector2, dir: Vector2) -> void: load("res://look_test/arena/blow.gd").put(road, at, dir, Color("#ff4f6e")); road.dim(0.72)
func _figures(hit: bool, without := "") -> void:
	var who: Array = [["hit_a", -9.0, 0.0, [[-15.0, 3.0], [-4.0, 3.2]]], ["hit_b", 6.8, 3.6, []]] if hit else [["skip", -41.0, 27.0, [[-41.5, 2.2], [-38.5, 2.2]]], ["high_five", -16.0, 0.0, [[-19.3, 3.0], [-11.9, 3.2]]], ["qualm", 22.0, 3.0, []], ["humph", 47.0, 40.0, []]]
	for w: Array in who: if w[0] != without and without != "all": _one(w[0], w[1], w[2], w[3])
	if hit: _blow(Vector2(2.6, 14.4), Vector2(1.0, 0.18))
func _one(id: String, x: float, y: float, soles: Array, flip := false) -> void:
	if pack == null: pack = (load("res://look_test/arena/mesh/figures.glb") as PackedScene).instantiate()
	var n: MeshInstance3D = pack.find_child(id, true, false).duplicate(); n.position = Vector3(x, y, 0) * 0.1; n.scale.x = -1.0 if flip else 1.0; var m := StandardMaterial3D.new(); m.albedo_color = Color(0.30, 0.30, 0.32); m.roughness = 0.55; n.material_override = m
	var feet := []; for q: Array in soles: feet.append(Vector3(q[0], y, q[1]))
	road.enter(n, feet)

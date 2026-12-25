extends SceneTree
## Pictures of a stage with Skip for scale, plus numbers. Needs a display: use art/shot.sh.
## art/shot.sh res://src/tools/stage_shot.gd -- <stage> <out_dir> [views] [WxH] [frame] [options]
## views: comma list of names from VIEWS, or name:x:y:h (centre and picture height in u). frame: how many ticks the stage has lived before the picture.
## options, joined with +: noskip (no fighter), crowd (four fighters on their spawns), sim (the stage lives through a real MatchSim: both fighters walk off the edge, so it gets every event), grey (also writes <view>_grey.png), seq (three pictures 40 ticks apart), nolum
const VIEWS := {
	"fight": [0, 28, 108], "close": [0, 22, 82], "left": [-102, 20, 82], "right": [102, 20, 82], "high": [0, 99, 82], "low": [0, -29, 82],
	"wide": [0, 36, 196.8], "start": [0, 26, 118], "lt": [-102, 99, 82], "rb": [102, -29, 82], "lb": [-102, -29, 82], "rt": [102, 99, 82], "detail": [-52, 8, 40], "detail2": [50, 8, 40], "plat": [-40, 34, 40], "top": [0, 58, 40], "far": [0, 44, 60] }

func _initialize() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args(); var sid := a[0]; var out := a[1]; var names := (a[2] if a.size() > 2 else "fight,left,right,wide").split(","); var wh := (a[3] if a.size() > 3 else "1920x1080").split("x")
	var frame := int(a[4]) if a.size() > 4 else 90; var opt := (a[5] if a.size() > 5 else "").split("+"); DirAccess.make_dir_recursive_absolute(out)
	var vp := SubViewport.new(); vp.size = Vector2i(int(wh[0]), int(wh[1])); vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; root.add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#ff00ff"); var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we) # magenta = a hole in the scenery
	var t0 := Time.get_ticks_msec(); var sim_stage := SimStage.load_id(sid); var sv: StageView = load("res://src/view/stages/%s.gd" % sid).new(); vp.add_child(sv); sv.setup(sim_stage); print("setup ", Time.get_ticks_msec() - t0, " ms")
	var cam := CameraRig.new(); vp.add_child(cam); cam.setup(sim_stage.camera); cam.current = true
	var crew: Array[FighterModel] = []; var lib := AnimLibrary.get_for("skip"); var at := [Vector2(0, 0)]
	if "crowd" in opt: at = []; for s in sim_stage.spawns: at.append(s)
	if not "noskip" in opt:
		for i in at.size():
			var m := FighterModel.new(); vp.add_child(m); m.setup("skip", i); m.position = Vector3(at[i].x * 0.1, at[i].y * 0.1, 0); if m.has_tag("noboot"): m.set_tag_visible("noboot", false)
			m.facing = 1 if at[i].x <= 0.0 else -1; crew.append(m); for k in 20: m.apply(lib.poses.get("stand", lib.poses.get("idle", lib.poses.default)), true)
	if "sim" in opt:
		var ms = load("res://src/sim/match_sim.gd").new(); ms.setup({"seed": 3, "stage": sid, "stocks": 9, "time_sec": 0, "launch_rate": 1.0, "fighters": [{"id": "skip", "palette": 0, "team": 0, "cpu_level": 0}, {"id": "skip", "palette": 1, "team": 1, "cpu_level": 0}]}); var seen := {}; var worst := 0; var walk := InputFrame.new(); walk.stick = Vector2(1, 0)
		for i in frame:
			ms.tick([walk, walk]); for e: Dictionary in ms.events: sv.react(e); seen[e.type] = int(seen.get(e.type, 0)) + 1
			var u0 := Time.get_ticks_usec(); sv.tick(ms); worst = maxi(worst, Time.get_ticks_usec() - u0)
		print("real match, ", frame, " ticks, slowest stage tick ", worst, " us, events ", seen)
	else:
		for i in frame: sv.tick(null)
	await process_frame
	for n in names:
		var p := n.split(":"); var v: Array = VIEWS.get(p[0], VIEWS.fight) if p.size() < 4 else [float(p[1]), float(p[2]), float(p[3])]
		cam.snap(Vector2(v[0], v[1]), v[2]); sv.tick(null); var pxu := float(vp.size.y) / float(v[2])
		for m in crew: m.ink.set_shader_parameter("width_px", clampf(18.0 * pxu * 0.0105, 1.5, 6.0))
		for k in (3 if "seq" in opt else 1):
			if k > 0: for i in 40: sv.tick(null)
			var img := await _shoot(vp); var file := "%s/%s%s.png" % [out, p[0], "_%d" % k if "seq" in opt else ""]; img.save_png(file)
			if "grey" in opt: var g := img.duplicate(); g.convert(Image.FORMAT_L8); g.save_png(file.replace(".png", "_grey.png"))
			var info := "%s  %d tris, %d draws" % [file, vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)]
			if not "nolum" in opt:
				for m in crew: m.visible = false
				info += "  " + _lum(await _shoot(vp), Vector2(v[0], v[1]), float(v[2])); for m in crew: m.visible = true
			print(info)
	print("texture memory ", snappedf(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, 0.1), " MB (with the picture targets), stage reports ", sv.call("report") if sv.has_method("report") else "-"); quit()

func _shoot(vp: SubViewport) -> Image:
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE; await process_frame; await RenderingServer.frame_post_draw; return vp.get_texture().get_image()

## Lightness of what stands behind the fight: x -80..80, y 2..85 u, as far as it is in the picture.
func _lum(img: Image, c: Vector2, h: float) -> String:
	var k := img.get_height() / h; var o := Vector2(img.get_width(), img.get_height()) * 0.5; var x0 := maxi(0, int(o.x + (-80 - c.x) * k)); var x1 := mini(img.get_width() - 1, int(o.x + (80 - c.x) * k)); var y0 := maxi(0, int(o.y - (85 - c.y) * k)); var y1 := mini(img.get_height() - 1, int(o.y - (2 - c.y) * k))
	var sum := 0.0; var n := 0; var dead := 0; var low := 0; var hole := 0 # hole: magenta anywhere in the picture
	for y in range(y0, y1, 4):
		for x in range(x0, x1, 4):
			var p := img.get_pixel(x, y)
			var l := p.srgb_to_linear(); var Y := 0.2126 * l.r + 0.7152 * l.g + 0.0722 * l.b; var L := 116.0 * pow(Y, 1.0 / 3.0) - 16.0 if Y > 0.008856 else 903.3 * Y
			sum += L; n += 1; if L >= 45.0 and L <= 65.0: dead += 1
			if L < 70.0: low += 1
	for y in range(0, img.get_height(), 6):
		for x in range(0, img.get_width(), 6): var q := img.get_pixel(x, y); hole += 1 if q.r > 0.99 and q.g < 0.01 and q.b > 0.99 else 0
	return "behind the fight: L* %.1f, below 70: %.1f%%, in 45..65: %.1f%%%s" % [sum / maxi(n, 1), 100.0 * low / maxi(n, 1), 100.0 * dead / maxi(n, 1), "  HOLES " + str(hole) if hole > 0 else ""]

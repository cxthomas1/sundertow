extends SceneTree
## Contact sheets of the match picture (camera, HUD, effects, stage) from small scripted scenes. Needs a display: use art/shot.sh.
## art/shot.sh res://src/tools/view_shot.gd -- <case> <abs out.png> <frames, comma list> [WxH] [options, joined with +]
## frames count from the start of the fight. r30 = tick 30 of READY.
## options: cols=4, cell=640 (width of one picture in the sheet, 0 = as drawn), grey, crop=x:y:w:h (share of the picture 0..1), keep (letter-box 16:9 as on a computer), nohud, set.<option of MatchView>=<value>, sizes (prints how large the fighters are), size=1.2 (as large as on a phone)
const ATK := {"attack": true}; const F_TILT := {"attack": true, "stick": [0.5, 0]}
const CASES := {
	"ready": {"at": []},
	"close": {"at": [[-9, 0, 1], [9, 0, -1]]},
	"jab": {"at": [[-7, 0, 1], [4.5, 0, -1]], "pc": [0, 60], "p1": [[60, 2, ATK]]},
	"tilt": {"at": [[-9, 0, 1], [5, 0, -1]], "pc": [0, 60], "p1": [[56, 8, {"stick": [0.5, 0]}], [60, 2, F_TILT]]},
	"heavy": {"at": [[-9, 0, 1], [7, 0, -1]], "pc": [0, 60], "p1": [[60, 2, {"cstick": [1, 0]}]]},
	"big": {"at": [[-9, 0, 1], [9, 0, -1]], "pc": [0, 60], "p1": [[60, 60, {"cstick": [1, 0]}]]},
	"final": {"at": [[-9, 0, 1], [7, 0, -1]], "pc": [0, 170], "stocks": [1, 1], "p1": [[60, 2, {"cstick": [1, 0]}]]},
	"uheavy": {"at": [[-2, 0, 1], [4, 0, -1]], "pc": [0, 90], "p1": [[60, 2, {"cstick": [0, 1]}]]},
	"launch": {"at": [[-30, 0, -1], [-44, 0, 1]], "pc": [0, 62], "p1": [[60, 2, {"cstick": [0, 1]}]]},
	"behind": {"at": [[-20, 0, 1], [-41, 0, 1]], "p2": [[4, 24, {"jump": true}]]},
	"ult": {"at": [[-24, 0, 1], [22, 0, -1]], "meter": [100, 0], "p1": [[20, 3, {"attack": true, "special": true}]]},
	"shield": {"at": [[-11, 0, 1], [6, 0, -1]], "p2": [[10, 200, {"shield": true}]], "p1": [[60, 2, F_TILT], [52, 8, {"stick": [0.5, 0]}]]},
	"block": {"at": [[-9, 0, 1], [5, 0, -1]], "p2": [[10, 200, {"shield": true}]], "p1": [[60, 2, {"cstick": [1, 0]}]]},
	"break": {"at": [[-30, 0, 1], [5, 0, -1]], "p2": [[4, 900, {"shield": true}]]},
	"out": {"at": [[-9, 0, 1], [-1, 0, -1]], "pc": [0, 150], "p1": [[20, 2, {"cstick": [1, 0]}]]},
	"walk": {"at": [[-30, 0, 1], [30, 0, -1]], "p1": [[10, 90, {"stick": [0.5, 0]}]], "p2": [[10, 90, {"stick": [-1, 0]}]]},
	"far": {"at": [[-70, 0, 1], [70, 0, -1]]},
	"low": {"at": [[-60, 0, 1], [10, 0, -1]], "p1": [[2, 60, {"stick": [-1, 0]}]]},
	"cpu": {"cpu": 7}, "four": {"cpu": 7, "n": 4}, "trio": {"n": 3, "mixed": true, "at": [[-10, 0, 1], [0, 0, 1], [8, 0, -1]]} }

func _initialize() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args(); var c: Dictionary = CASES[a[0]]; var wh := (a[3] if a.size() > 3 else "1280x720").split("x"); var o := {}
	for q in (a[4] if a.size() > 4 else "").split("+", false): var kv := q.split("="); o[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var size := Vector2i(int(wh[0]), int(wh[1])); var vp := SubViewport.new(); vp.size = size; vp.size_2d_override = Vector2i(1920, 1080) if o.has("keep") else Vector2i(roundi(1080.0 * size.x / size.y), 1080); vp.size_2d_override_stretch = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; vp.own_world_3d = true; root.add_child(vp)
	var n := int(c.get("n", 2)); var fs := []; var ctr := []; var cpu := int(c.get("cpu", 0))
	for i in n: var lv := cpu if cpu > 0 else (5 if c.has("mixed") and i > 0 else 0); fs.append({"id": o.get("who", "skip"), "palette": i, "team": i, "cpu_level": lv}); ctr.append(load("res://src/ai/cpu_player.gd").new(lv) if cpu > 0 else null)
	var opt := {}; CameraRig.fighter_size = float(o.get("size", 0.0))
	for k: String in o: if k.begins_with("set."): opt[k.substr(4)] = str_to_var(o[k])
	var ms := MatchScene.new(); ms.auto_step = false; vp.add_child(ms); ms.view.with_hud = not o.has("nohud"); ms.start({"seed": int(o.get("seed", 7)), "stage": o.get("stage", "open_palm"), "stocks": 3, "time_sec": 420, "launch_rate": 1.0, "fighters": fs}, ctr, null, opt)
	if o.has("phone"): _phone(vp, Vector2(size), float(o.phone) if String(o.phone) != "1" else 0.0, ms)
	var want := (a[2] as String).split(","); var pics: Array[Image] = []; var fr := 0
	while ms.sim.phase == "ready":
		_step(ms, ctr, []); fr += 1
		if "r%d" % fr in want: pics.append(await _shoot(vp, ms, o, "r%d" % fr))
	for i in n:
		var f: SimFighter = ms.sim.fighters[i]; var at: Array = c.get("at", [])
		if i < at.size():
			var s := ms.sim.stage.below(at[i][0], at[i][1] + 0.1); f.pos = Vector2(at[i][0], at[i][1]); f.prev_pos = f.pos; f.facing = at[i][2]; SimMotion.stand_on(f, int(s.x), s.y); f.go_free()
		if c.has("pc"): f.percent = c.pc[i]
		if c.has("meter"): f.meter = c.meter[i]
		if c.has("stocks"): f.stocks = c.stocks[i]
	var last := 0
	for w in want: if w.is_valid_int(): last = maxi(last, int(w))
	fr = 0
	while fr <= last and ms.sim.phase != "done":
		var ins := []
		for i in n:
			var inp := InputFrame.new()
			for k: Array in c.get("p%d" % (i + 1), []):
				if fr >= int(k[0]) and fr < int(k[0]) + int(k[1]):
					for key: String in k[2]: inp.set(key, Vector2(k[2][key][0], k[2][key][1]) if k[2][key] is Array else k[2][key])
			ins.append(inp)
		_step(ms, ctr, ins)
		if str(fr) in want: pics.append(await _shoot(vp, ms, o, str(fr)))
		fr += 1
	var cell := int(o.get("cell", 640)); var cols := mini(int(o.get("cols", 4)), pics.size())
	for p in pics: if cell > 0: p.resize(cell, roundi(float(cell) * p.get_height() / p.get_width()), Image.INTERPOLATE_LANCZOS)
	var pw := pics[0].get_width(); var ph := pics[0].get_height(); var sheet := Image.create(cols * (pw + 4) - 4, ceili(float(pics.size()) / cols) * (ph + 4) - 4, false, pics[0].get_format()); sheet.fill(Color(0.1, 0.06, 0.14))
	for i in pics.size(): sheet.blit_rect(pics[i], Rect2i(0, 0, pw, ph), Vector2i((i % cols) * (pw + 4), (i / cols) * (ph + 4)))
	if o.has("grey"): sheet.convert(Image.FORMAT_L8)
	DirAccess.make_dir_recursive_absolute((a[1] as String).get_base_dir()); sheet.save_png(a[1]); print("ok ", a[1], "  ", sheet.get_size()); quit()

func _shoot(vp: SubViewport, ms: MatchScene, o: Dictionary, tag: String) -> Image:
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE; await process_frame; await RenderingServer.frame_post_draw; var img := vp.get_texture().get_image(); img.convert(Image.FORMAT_RGB8)
	if o.has("sizes"):
		var cam := ms.view.cam; var t := []
		for f in ms.sim.fighters: if not f.dead: var y := cam.unproject_position(Vector3(f.pos.x * 0.1, f.pos.y * 0.1, 0.0)).y / vp.size_2d_override.y; t.append("%.1f%% feet at %.1f%%" % [100.0 * (f.data.height if f.data != null else 16.0) / cam.view_height(), 100.0 * y])
		print(tag, "  view height %.1f  centre %s  " % [cam.view_height(), cam.view_center().snapped(Vector2(0.1, 0.1))], t)
	if o.has("crop"): var q := (o.crop as String).split(":"); img = img.get_region(Rect2i(int(float(q[0]) * img.get_width()), int(float(q[1]) * img.get_height()), int(float(q[2]) * img.get_width()), int(float(q[3]) * img.get_height())))
	return img

## The same places as web/pad.js: points of a phone 390 high, k = this phone against that one.
func _phone(vp: SubViewport, size: Vector2, notch: float, ms: MatchScene) -> void:
	var p := size.y / (size.y if size.y <= 900.0 else size.y / 2.0); var h := size.y / p; var w := size.x / p; var k := clampf(h / 390.0, 0.8, 1.25); var u := 1080.0 / h; var d := UiParts.touch_keys(); var at := UiParts.touch_places(); var left := maxf(0.0, notch - 48.0 * k)
	var st := Vector2(left + float(d.stick.at[0]) * k, h - float(d.stick.at[1]) * k); var r := float(d.stick.size) * 0.5 * k; var to := 1.0; var low := h * 0.82; var far := [0.0, 0.0]
	for a: String in d.keys:
		if a == "ultimate" or not at.has(a): continue
		var q: Array = at[a]; var in_: float = (float(q[0]) + float(q[2]) * 0.5) * k
		if h - (float(q[1]) - float(q[2]) * 0.5) * k > low: to = minf(to, 1.0 - in_ / w - 0.008)
		if in_ > far[0]: far = [in_, (float(q[1]) + float(q[2]) * 0.5) * k / h]
	ScreenRoom.take({"safe": [notch / w, 0.0, 14.0 / w if notch > 0.0 else 0.0, 21.0 / h if notch > 0.0 else 0.0], "thumbs": [(st.x + r * 0.92) / w + 0.008, to], "low": far[1]})
	if CameraRig.fighter_size == 0.0: CameraRig.fighter_size = clampf(468.0 / h, 1.0, 1.35)
	var l := CanvasLayer.new(); l.layer = 90; vp.add_child(l); var c := Control.new(); l.add_child(c); c.draw.connect(func() -> void:
		UiParts.disc(c, st * u, r * u, Color(UiKit.INK, 0.22)); UiParts.ring(c, st * u, r * u, 4.0, UiKit.PAPER2); UiParts.disc(c, st * u, r * u * 0.48, Color(UiKit.PAPER, 0.8))
		for a: String in d.keys:
			if not at.has(a): continue
			var q: Dictionary = d.keys[a]; var m := Vector2(w - float(at[a][0]) * k, h - float(at[a][1]) * k) * u; var kr := float(at[a][2]) * 0.5 * k * u
			if a != "ultimate" or ms.sim.fighters[0].meter >= 100.0: UiParts.disc(c, m, kr, Color(UiKit.INK, float(d.fill))); UiParts.ring(c, m, kr - 3.0, 6.0, Color(String(q.colour))); UiKit.fill(c, UiParts.p2(q.sign, Transform2D(0.0, Vector2(kr, kr) * 0.42, 0.0, m)), Color(String(q.colour))))

func _step(ms: MatchScene, ctr: Array, ins: Array) -> void:
	var u := []
	for i in ctr.size(): u.append(ctr[i].decide(ms.sim, i) if ctr[i] != null else (ins[i] if i < ins.size() else InputFrame.new()))
	ms.sim.tick(u); ms.view.tick()

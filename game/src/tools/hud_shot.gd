extends SceneTree
## Pictures of the HUD over a stand-in fight. A real MatchSim is set up but not stepped: each case writes the values it wants to see.
## art/shot.sh res://src/tools/hud_shot.gd -- </abs/out_dir> <case,case|all> [WxH, 1920x1080] [backdrop: peach|blue|dark|night|grey|stage (The Open Palm), overrides the case]
## live:<players>:<frames>:<stocks> plays a real match with a simple built-in brawler per player, saves live_<frame>.png at every event worth seeing (12 at most) and prints what the HUD costs.
## A case may ask for several frames of one animation: they are saved as <case>_<frame>.png. "sheet" puts those frames in one contact sheet.
const CASES := {
	"zero": {"bg": "peach", "f": [{"x": -45}, {"x": 45, "facing": -1}], "at": [60]},
	"mid": {"bg": "blue", "f": [{"x": -38, "percent": 87, "meter": 62, "stocks": 3}, {"x": 38, "y": 27, "percent": 36, "meter": 18, "stocks": 2, "facing": -1}], "at": [140]},
	"hot": {"bg": "peach", "f": [{"x": -12, "percent": 112, "meter": 84, "stocks": 2, "anim": "f_smash", "frame": 14}, {"x": 8, "percent": 147, "meter": 71, "stocks": 2, "facing": -1, "anim": "hurt", "frame": 1}], "at": [83], "ev": {"82": [{"type": "hit", "attacker": 0, "victim": 1, "level": 3, "angle": 40.0, "add": 16.0, "lag": 14}]}},
	"full": {"bg": "blue", "f": [{"x": -45, "percent": 124, "meter": 100, "stocks": 1}, {"x": 45, "percent": 163, "meter": 100, "stocks": 2, "facing": -1, "boot": false}], "at": [150]},
	"last": {"bg": "peach", "f": [{"x": -30, "percent": 64, "meter": 40, "stocks": 2}, {"x": 40, "percent": 171, "meter": 55, "stocks": 2, "facing": -1}], "at": [104, 135], "ev": {"100": [{"type": "ko", "victim": 1, "attacker": 0}]}},
	"ready": {"bg": "peach", "phase": "ready", "f": [{"x": -45}, {"x": 45, "facing": -1}], "at": [80]},
	"go": {"bg": "blue", "f": [{"x": -45}, {"x": 45, "facing": -1}], "at": [115], "ev": {"100": [{"type": "match_start"}]}},
	"game": {"bg": "blue", "phase": "over", "f": [{"x": -20, "percent": 92, "meter": 30, "stocks": 1, "anim": "taunt"}, {"x": 40, "percent": 0, "stocks": 0, "dead": true}], "at": [190], "ev": {"100": [{"type": "ko", "victim": 1, "attacker": 0}, {"type": "match_end", "winner": 0}]}},
	"four": {"bg": "peach", "f": [{"x": -62, "percent": 8, "meter": 20, "stocks": 4}, {"x": -22, "percent": 99, "meter": 100, "stocks": 3}, {"x": 22, "percent": 188, "meter": 44, "stocks": 1, "facing": -1}, {"x": 62, "percent": 999, "meter": 66, "stocks": 2, "facing": -1, "cpu": 5, "boot": false}], "at": [90]},
	"off": {"bg": "blue", "f": [{"x": -200, "y": 40, "percent": 133, "stocks": 2, "tumble": true}, {"x": 45, "facing": -1}, {"x": 110, "y": 150, "stocks": 2, "percent": 58}], "at": [90], "cam": [0, 26, 118]},
	"behind": {"bg": "peach", "f": [{"x": -58, "y": -30, "percent": 45}, {"x": 45, "facing": -1}], "at": [90]},
	"names": {"bg": "blue", "names": ["HIGH FIVE", "KING CAPUT", "MISS DIRECT", "MORSEL"], "f": [{"x": -62, "percent": 28, "meter": 20}, {"x": -22, "percent": 111, "meter": 90, "stocks": 2}, {"x": 22, "percent": 150, "meter": 44, "stocks": 1, "cpu": 5}, {"x": 62, "percent": 7, "meter": 100, "stocks": 5}], "at": [90]},
	"clock": {"bg": "blue", "f": [{"x": -45, "percent": 45}, {"x": 45, "facing": -1}], "time": 415, "at": [90]},
	"a_ready": {"bg": "peach", "phase": "ready", "f": [{"x": -45}, {"x": 45, "facing": -1}], "at": [24, 25, 27, 29, 31, 32, 33, 35, 60, 138, 140, 143], "sheet": true},
	"a_go": {"bg": "blue", "f": [{"x": -45}, {"x": 45, "facing": -1}], "at": [100, 101, 102, 104, 105, 106, 109, 113, 130, 145, 147, 150], "sheet": true, "ev": {"100": [{"type": "match_start"}]}},
	"a_game": {"bg": "blue", "phase": "over", "f": [{"x": -20, "percent": 92, "stocks": 1}, {"x": 40, "stocks": 0, "dead": true}], "at": [100, 101, 103, 105, 107, 108, 109, 111, 113, 127, 130, 140], "sheet": true, "ev": {"100": [{"type": "ko", "victim": 1, "attacker": 0}, {"type": "match_end", "winner": 0}]}},
	"a_hit": {"bg": "peach", "crop": [740, 700, 1240, 380], "f": [{"x": -12}, {"x": 8, "percent": 92, "facing": -1}], "at": [81, 82, 83, 84, 86, 88, 91, 95, 100, 106, 112, 120], "sheet": true, "ev": {"82": [{"type": "hit", "attacker": 0, "victim": 1, "level": 3, "angle": 40.0, "add": 62.0, "lag": 14}]}},
	"a_ko": {"bg": "peach", "crop": [740, 560, 1240, 520], "f": [{"x": -12, "stocks": 3}, {"x": 8, "percent": 162, "stocks": 3, "facing": -1}], "at": [80, 81, 83, 86, 89, 92, 96, 102, 112, 142, 150, 170], "sheet": true, "ev": {"81": [{"type": "ko", "victim": 1, "attacker": 0}], "141": [{"type": "respawn", "fighter": 1}]}},
}
const SKY := {"peach": ["#F6CDB6", "#FCE3CC", "#F3B79E", "#E9A48E"], "blue": ["#CFE6F2", "#EAF6FA", "#B5D6E8", "#9CC3DB"], "dark": ["#3B2C5C", "#4A3A70", "#2C2048", "#241A3C"], "night": ["#1E2A52", "#2B3A6B", "#17204A", "#121A3C"], "grey": ["#BDBDBD", "#D0D0D0", "#ABABAB", "#9A9A9A"]}
var wh := Vector2i(1920, 1080)

func _initialize() -> void:
	await process_frame
	var a := OS.get_cmdline_user_args(); var out := a[0]; var names: Array = CASES.keys().filter(func(k: String) -> bool: return not k.begins_with("a_")) if a[1] == "all" else Array(a[1].split(","))
	if a.size() > 2: var s := a[2].split("x"); wh = Vector2i(int(s[0]), int(s[1]))
	DirAccess.make_dir_recursive_absolute(out)
	if String(names[0]).begins_with("live"): await _live(names[0].split(":"), out); quit(); return
	for n: String in names: await _case(n, CASES[n], out, a[3] if a.size() > 3 else String(CASES[n].bg))
	print("ok ", names.size(), " cases"); quit()

func _case(n: String, c: Dictionary, out: String, bg: String) -> void:
	var vp := SubViewport.new(); vp.size = wh; vp.size_2d_override = Vector2i(1920, 1080); vp.size_2d_override_stretch = true; vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; root.add_child(vp)
	# the match: real classes, forced values
	var fs := []; var sim := MatchSim.new()
	for i in c.f.size(): fs.append({"id": "skip", "palette": i, "team": i, "cpu_level": int(c.f[i].get("cpu", 0))})
	sim.setup({"seed": 7, "stage": "test_trio" if bg != "stage" else "open_palm", "stocks": 3, "time_sec": 420, "fighters": fs, "ready": 150}); sim.phase = c.get("phase", "fight"); sim.time_left = int(c.get("time", 167 * 60))
	var cam := CameraRig.new(); vp.add_child(cam); cam.current = true; var cm: Array = c.get("cam", [0, 24, 122]); cam.snap(Vector2(cm[0], cm[1]), cm[2])
	var sky := Backdrop.new(); sky.cols = SKY.get(bg, SKY.blue); sky.cam = cam; var bv := SubViewport.new(); bv.size = wh; bv.size_2d_override = Vector2i(1920, 1080); bv.size_2d_override_stretch = true; bv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; bv.add_child(sky); root.add_child(bv)
	# the picture hangs behind the fight on a board (a canvas background is left out by the Compatibility renderer in some frames)
	var board := MeshInstance3D.new(); var qm := QuadMesh.new(); var dist := cam.position.z + 30.0; var bh := 2.0 * dist * tan(deg_to_rad(cam.fov * 0.5)); qm.size = Vector2(bh * 16.0 / 9.0, bh); board.mesh = qm; board.position = Vector3(cam.position.x, cam.position.y, -30.0)
	var bm := StandardMaterial3D.new(); bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; bm.albedo_texture = bv.get_texture(); board.material_override = bm; vp.add_child(board)
	if bg == "stage": board.visible = false; var sv: Node3D = load("res://src/view/stages/open_palm.gd").new(); vp.add_child(sv); sv.setup(sim.stage)
	var hud := Hud.new(); vp.add_child(hud)
	for i in c.f.size(): sim.fighters[i].stocks = maxi(3, int(c.f[i].get("stocks", 3)))
	hud.setup(sim)
	for i in c.get("names", []).size(): hud.blocks[i].name_text = c.names[i]
	for i in c.f.size():
		var f := sim.fighters[i]; var d: Dictionary = c.f[i]; f.pos = Vector2(d.get("x", 0), d.get("y", 0)); f.facing = int(d.get("facing", 1)); f.percent = float(d.get("percent", 0)); f.meter = float(d.get("meter", 0)); f.stocks = int(d.get("stocks", 3)); f.dead = bool(d.get("dead", false)); f.tumble = bool(d.get("tumble", false)); f.set_state("idle")
		if d.has("boot"): f.vars.boot = d.boot
		if f.dead: continue
		var m := FighterModel.new(); vp.add_child(m); m.setup("skip", i); m.facing = f.facing; m.position = Vector3(f.pos.x * 0.1, f.pos.y * 0.1, 0); m.ink.set_shader_parameter("width_px", 3.0); m.set_tag_visible("noboot", not f.vars.get("boot", true)); m.set_tag_visible("boot", f.vars.get("boot", true))
		var lib := AnimLibrary.get_for("skip"); var an: String = d.get("anim", "idle")
		if not lib.has(an): an = "idle"
		m.scale = Vector3.ONE * 0.95
		for k in 20: m.apply(lib.sample(an, float(d.get("frame", 4))), true)
	await process_frame; await process_frame
	var shots: Array = []; var last: int = c.at[-1]
	for t in range(1, last + 1):
		var evs: Array = c.get("ev", {}).get(str(t), [])
		for e: Dictionary in evs:
			if e.type == "hit": var v := sim.fighters[e.victim]; v.percent += float(e.add); v.hitlag = int(e.lag); v.hitlag_total = v.hitlag; v.hitlag_victim = true; v.hitstun = 30
			if e.type == "ko" and not sim.fighters[e.victim].dead: sim.fighters[e.victim].dead = true; sim.fighters[e.victim].stocks -= 1
			if e.type == "respawn": sim.fighters[e.fighter].dead = false; sim.fighters[e.fighter].percent = 0.0
		hud.on_events(sim, evs); hud.tick(sim)
		for f in sim.fighters: f.hitlag = maxi(0, f.hitlag - 1)
		if c.at.has(t): shots.append([t, await _shoot(vp)])
	if c.has("sheet"):
		var cr: Array = c.get("crop", [0, 0, 1920, 1080]); var k := wh.x / 1920.0; var w := 640; var h := int(w * float(cr[3]) / cr[2]); var sheet := Image.create(w * 3, h * 4, false, Image.FORMAT_RGB8)
		for i in shots.size(): var im: Image = shots[i][1]; im = im.get_region(Rect2i(int(cr[0] * k), int(cr[1] * k), int(cr[2] * k), int(cr[3] * k))); im.resize(w, h, Image.INTERPOLATE_LANCZOS); im.convert(Image.FORMAT_RGB8); sheet.blit_rect(im, Rect2i(0, 0, w - 4, h - 4), Vector2i(i % 3 * w, i / 3 * h))
		sheet.save_png("%s/%s.png" % [out, n])
	else:
		for s: Array in shots: s[1].save_png("%s/%s%s.png" % [out, n, "" if shots.size() == 1 else "_%d" % s[0]])
	vp.queue_free(); bv.queue_free(); await process_frame
## Runs at the nearest opponent and swings. Enough to make every kind of event.
func _brawl(sim: MatchSim, i: int, rng: RandomNumberGenerator) -> InputFrame:
	var o := InputFrame.new(); var f := sim.fighters[i]; var best: SimFighter = null
	for q in sim.fighters: if q != f and not q.dead and (best == null or absf(q.pos.x - f.pos.x) < absf(best.pos.x - f.pos.x)): best = q
	if f.dead or best == null: return o
	var d := best.pos - f.pos; var s := signf(d.x)
	if absf(f.pos.x) > 74.0: o.stick = Vector2(-signf(f.pos.x), 0.0); o.jump = sim.frame % 24 < 3; o.special = f.pos.y < -4.0 and sim.frame % 30 < 3; o.stick.y = 1.0 if o.special else 0.0; return o
	if absf(d.x) > 11.0: o.stick = Vector2(s, 0)
	elif sim.frame % 14 < 2 and rng.randf() < 0.7: o.stick = Vector2(s, 0); o.attack = sim.frame % 3 != 0; o.special = not o.attack and f.meter >= 100.0
	if d.y > 14.0 and sim.frame % 30 < 3: o.jump = true
	return o
func _live(a: PackedStringArray, out: String) -> void:
	var n := int(a[1]); var frames := int(a[2]); var fs := []; var rng := RandomNumberGenerator.new(); var sim := MatchSim.new()
	for i in n: fs.append({"id": "skip", "palette": i, "team": i, "cpu_level": 0 if i == 0 else 5})
	sim.setup({"seed": 11, "stage": "test_trio", "stocks": int(a[3]), "time_sec": 420, "fighters": fs})
	var vp := SubViewport.new(); vp.size = wh; vp.size_2d_override = Vector2i(1920, 1080); vp.size_2d_override_stretch = true; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; root.add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#CFE6F2"); var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var cam := CameraRig.new(); vp.add_child(cam); cam.current = true; cam.setup(sim.stage.camera); cam.snap(Vector2(0, 26), 118.0); var ms: Array[FighterModel] = []; var lib := AnimLibrary.get_for("skip")
	for i in n: var m := FighterModel.new(); vp.add_child(m); m.setup("skip", i); m.set_tag_visible("noboot", false); ms.append(m)
	var hud := Hud.new(); vp.add_child(hud); hud.setup(sim); await process_frame; HudPart.costs = {"on": true}
	var tick_sum := 0; var tick_max := 0; var draw_max := 0; var draw_sum := 0; var done := 0; var shots := 0; var next := -1; var kinds := {}
	for t in frames:
		var ins := []
		for i in n: ins.append(_brawl(sim, i, rng))
		sim.tick(ins); cam.tick(sim); HudPart.spent_usec = 0
		var t0 := Time.get_ticks_usec(); hud.on_events(sim, sim.events); hud.tick(sim); var d := Time.get_ticks_usec() - t0; tick_sum += d; tick_max = maxi(tick_max, d) if t > 3 else 0; done += 1
		for e in sim.events:
			var k: String = e.type
			if k in ["ko", "match_start", "match_end", "respawn", "meter_full"] or (k == "hit" and int(e.get("level", 0)) >= 2):
				if int(kinds.get(k, 0)) < 3 and next < t: kinds[k] = int(kinds.get(k, 0)) + 1; next = t + 6
		await process_frame
		draw_sum += HudPart.spent_usec; draw_max = maxi(draw_max, HudPart.spent_usec) if t > 3 else 0
		if t == next and shots < 14:
			for i in n: var f := sim.fighters[i]; ms[i].visible = not f.dead; ms[i].facing = f.facing; ms[i].position = Vector3(f.pos.x * 0.1, f.pos.y * 0.1, 0); ms[i].ink.set_shader_parameter("width_px", 3.0); ms[i].apply(lib.sample(f.anim if lib.has(f.anim) else "idle", f.anim_frame), false)
			await _shoot(vp); (await _shoot(vp)).save_png("%s/live_%04d.png" % [out, t]); shots += 1
		if sim.phase == "done": break
	print("live: ", done, " frames, phase ", sim.phase, ", tick mean ", tick_sum / done, " us, max ", tick_max, " us; draw mean ", draw_sum / done, " us, max ", draw_max, " us; ", kinds)
	for k: String in HudPart.costs: if k != "on": var e: Array = HudPart.costs[k]; print("  ", k, ": ", e[0], " draws, mean ", e[1] / e[0], " us, max ", e[2], " us")
func _shoot(vp: SubViewport) -> Image:
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE; await process_frame; await RenderingServer.frame_post_draw; return vp.get_texture().get_image()

## A quiet stand-in picture: sky, two cloud banks, the three-platform layout.
class Backdrop extends Node2D:
	var cols: Array; var cam: CameraRig
	func _p(x: float, y: float) -> Vector2: return cam.unproject_position(Vector3(x * 0.1, y * 0.1, 0))
	func _slab(x0: float, x1: float, y: float, th: float, c: Color, top: Color) -> void:
		var a := _p(x0, y); var b := _p(x1, y - th); draw_colored_polygon(PackedVector2Array([a, Vector2(b.x, a.y), Vector2(b.x - 30, b.y), Vector2(a.x + 30, b.y)]), c); draw_rect(Rect2(a, Vector2(b.x - a.x, 9)), top)
	func _draw() -> void:
		draw_rect(Rect2(0, 0, 1920, 1080), Color(cols[0])); draw_circle(Vector2(1460, 300), 210, Color(cols[1])); draw_circle(Vector2(1510, 270), 180, Color(cols[0]))
		for i in 9: draw_circle(Vector2(i * 260 - 60, 760 + 60 * sin(i * 1.7)), 190, Color(cols[1]))
		for i in 8: draw_circle(Vector2(i * 300 + 40, 960 + 50 * sin(i * 2.3)), 210, Color(cols[2]))
		var top := Color("#FFF6E2"); _slab(-80, 80, 0, 22, Color(cols[3]).darkened(0.12), top); _slab(-60, -22, 27, 4, Color(cols[3]).darkened(0.05), top); _slab(22, 60, 27, 4, Color(cols[3]).darkened(0.05), top); _slab(-19, 19, 54, 4, Color(cols[3]).darkened(0.05), top)

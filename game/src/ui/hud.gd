class_name Hud
extends CanvasLayer
## The match HUD. Reads the simulation, never writes to it.
## setup(sim) once, then after every MatchSim.tick(): on_events(sim, sim.events) and tick(sim).
## Parts: HudBlock (one per player), HudTimer, HudBanner (announcements), HudMarks (tags and edge bubbles). Look and helpers: UiKit.
const BASE := 1036.0                     # base line of the blocks
const CENTERS := {1: [960.0], 2: [560.0, 1360.0], 3: [400.0, 960.0, 1520.0], 4: [282.0, 734.0, 1186.0, 1638.0]}
const SCALES := {1: 1.0, 2: 1.0, 3: 0.86, 4: 0.68}

var blocks: Array[HudBlock] = []; var marks: Array[HudMarks] = []
var timer := HudTimer.new(); var banner := HudBanner.new()
var user_scale := 1.0                    # option: HUD size, 1.0 to 1.5
var show_tags := true                    # option
var project := Callable()                # world point in u -> HUD units. Empty: the active Camera3D of the viewport
var hide_f := 0                          # the blocks step aside while an ultimate is shown
var base := BASE; var _seen_room := []      # base line in this window; the window it was laid out for
var _cinema := false; var _said_final := {}; var _seen_phase := ""; var _t := 0

func _init() -> void: layer = 10

func setup(sim: MatchSim) -> void:
	for b in blocks: b.queue_free()
	for m in marks: m.queue_free()
	blocks.clear(); marks.clear(); _said_final.clear(); _t = 0
	UiKit.measure(self)
	var n := sim.fighters.size()
	for f in sim.fighters:
		var m := HudMarks.new(); var b := HudBlock.new(); add_child(m); marks.append(m); add_child(b); blocks.append(b)
		b.name_cap = [28.0, 28.0, 32.6, 41.2][clampi(n, 1, 4) - 1]; b.compact = n >= 4; b.setup(f); m.setup(f, b.col, b.tag); m.hold_tag(240)
	for x: Node in [timer, banner]:
		if x.get_parent() == null: add_child(x)
	move_child(timer, -1); move_child(banner, -1); timer.position = Vector2(960, 0); banner.stop(); banner.warm(); _warm(); _seen_phase = ""; _layout(); _pixels(); tick(sim)

func _warm() -> void:
	for bw: float in [7.0, HudBlock.KEY, HudBlock.KEY_INK]: UiKit.warm_text("0123456789", HudBlock.CAP, bw)
	for bw: float in [HudBlock.KEY - 1.0, HudBlock.KEY_INK - 1.0]: UiKit.warm_text("%", HudBlock.CAP * 0.44, bw, true)
	UiKit.warm_text("%", HudBlock.CAP * 0.44, 6.0, true); UiKit.warm_text("0123456789M", 28.0, 6.0, true); UiKit.warm_text("0123456789:", 40.0); UiKit.warm_text("ULTIMATECPSKN×", 28.0, 0.0, true)

func _layout() -> void:
	var n := clampi(blocks.size(), 1, 4); var s: float = SCALES[n] * minf(user_scale, 1880.0 / n / ((HudBlock.WIDTH + 40.0) * SCALES[n]))
	var room := ScreenRoom.hud(self); var c: Array = CENTERS[n]; var wide := HudBlock.WIDTH - 40.0; var span: float = float(c[-1]) - float(c[0]); var squeeze := 1.0          # a window that is not 16:9, a home line, and on a phone two thumbs
	var over := 0.0
	if ScreenRoom.touched(): over = 116.0; s = minf(s, (room.size.x - 12.0 * (n - 1)) / n / (wide + over)); squeeze = clampf((room.size.x - (wide + over) * s) / maxf(1.0, span), 0.0, 1.0)          # over = what a block draws beyond its width
	base = room.end.y - (1080.0 - BASE)
	for i in blocks.size(): blocks[i].scale = Vector2(s, s); blocks[i].position = Vector2(room.get_center().x + (float(c[mini(i, 3)]) - 960.0) * squeeze - (wide * 0.5 - over * 0.07) * s, base)
	timer.position.x = ScreenRoom.size(self).x * 0.5; banner.middle = ScreenRoom.size(self) * 0.5; _seen_room = [ScreenRoom.size(self), ScreenRoom.stamp]

func _pixels() -> void:
	for b in blocks: b.px = UiKit.pixel / b.scale.x; b.redraw()
	for m in marks: m.px = UiKit.pixel; m.redraw()
	timer.px = UiKit.pixel; timer.redraw(); banner.px = UiKit.pixel; banner.redraw()

func on_events(sim: MatchSim, events: Array) -> void:
	for e: Dictionary in events:
		match String(e.type):
			"hit": blocks[e.victim].hit(int(e.get("level", 0)), float(e.get("angle", 0.0)))
			"ko":
				blocks[e.victim].ko(); var a := int(e.get("attacker", -1))
				if a >= 0 and a != e.victim: blocks[a].scored()
				if sim.fighters[e.victim].stocks == 1 and not _said_final.has(e.victim) and sim.phase == "fight": _said_final[e.victim] = true; banner.show_word("final", blocks[e.victim].tag, blocks[e.victim].col)
			"respawn": blocks[e.fighter].back(); marks[e.fighter].hold_tag(150)
			"match_start": banner.show_word("go")
			"sudden_death":
				banner.show_word("sudden")
				for b in blocks: b.back()
			"match_end":
				var w := int(e.get("winner", -1)); var by_time: bool = sim.timed and sim.time_left <= 0
				banner.show_word("time" if by_time else "game", ("%s  %s WINS" % [blocks[w].tag, blocks[w].name_text]) if w >= 0 else "", blocks[w].col if w >= 0 else UiKit.PAPER)
				if w >= 0: blocks[w].scored()

func tick(sim: MatchSim) -> void:
	_t += 1
	if _t % 15 == 0:
		if _seen_room != [ScreenRoom.size(self), ScreenRoom.stamp]: _layout(); UiKit.measure(self); _pixels()
		elif UiKit.measure(self): _pixels()
	if sim.phase == "ready" and _seen_phase != "ready" and not sim.sudden_death: _t = 0
	_seen_phase = sim.phase
	if sim.phase == "ready" and not sim.sudden_death and _t == 24: banner.show_word("ready")
	timer.tick(sim.time_left, sim.timed); banner.tick()
	var scr := Vector2(1920, 1080)
	if is_inside_tree(): scr = get_viewport().get_visible_rect().size
	var on := not sim.cinema.is_empty() or ((sim.phase == "over" or sim.phase == "done") and banner.f > 12); hide_f = clampi(hide_f + (1 if on else -1), 0, UiKit.SLIDE); var aside := pow(hide_f / float(UiKit.SLIDE), 1.6) * 320.0
	timer.position.y = -aside * 0.5
	var rects: Array[Rect2] = []; var cam := get_viewport().get_camera_3d() if is_inside_tree() and not project.is_valid() else null
	var early := sim.phase == "ready" and not sim.sudden_death and (_t < 24 or banner.id == "ready")      # no tags behind the word READY
	if early:
		for m in marks: m.hold_tag(150)
	for i in blocks.size():
		var f: SimFighter = sim.fighters[i]; var h: float = f.data.height if f.data != null else 16.0
		var foot := _at(f.pos, cam); var head := _at(f.pos + Vector2(0, h + 1.5), cam); var u_px := absf(foot.y - head.y) / (h + 1.5)
		marks[i].visible = show_tags and sim.phase != "done" and not early; marks[i].tick(head, _at(f.pos + Vector2(0, h * 0.5), cam), scr, u_px)
		if not f.dead: rects.append(Rect2(Vector2(foot.x - h * 0.4 * u_px, head.y), Vector2(h * 0.8 * u_px, foot.y - head.y)))
	HudMarks.spread(marks, scr.x)
	for b in blocks:
		b.position.y = base + aside; b.tick()
		# see-through while somebody is behind it
		var r := Rect2(b.position + Vector2(-10, -HudBlock.HEIGHT) * b.scale, Vector2(HudBlock.WIDTH, HudBlock.HEIGHT) * b.scale); var hit := false
		for q in rects: if r.intersects(q): hit = true
		b.set_fade(0.35 if hit else 1.0)

func _at(u: Vector2, cam: Camera3D) -> Vector2:
	if project.is_valid(): return project.call(u)
	return cam.unproject_position(Vector3(u.x * 0.1, u.y * 0.1, 0.0)) if cam != null else Vector2(-1, -1)

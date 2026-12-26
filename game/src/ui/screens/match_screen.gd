extends UiScreen
## The fight itself. It has its own HUD, so this screen draws only the short count after a pause, and in training the numbers of the last hit. Hands the devices to the players and goes on to the results.
const COUNT := 45                        # frames of the count after a pause: three cores, a quarter of a second each. In training one
var ms: MatchScene; var over_f := 0; var fight_f := 0; var wait := 0; var count: HudPart; var _sent := false
var facts: HudPart; var _said := ""         # training: frame numbers

func has_back() -> bool: return false
func _open(a: Dictionary) -> void:
	app.set_place(false); app.audio.stop_music(0.1); var ctrls := []
	for i in a.crew.size(): var c: Dictionary = a.crew[i]; ctrls.append((DummyPlayer.new(app.dummy_kind()) if a.get("training", false) else CpuPlayer.new(c.level)) if c.dev == "" else DeviceInput.new(c.dev, app.settings.get_map(c.dev)))
	ms = MatchScene.new(); ms.auto_step = false; app.match_scene = ms; app.add_child(ms); app.move_child(ms, 0); ms.start(a.cfg, ctrls, app.audio, app.settings.match_options())
	ms.finished.connect(_finished); count = layer(_count); count.visible = false; facts = layer(_facts); facts.visible = false; app.refresh_match()

func _tick() -> void:
	if app.top() != self: return
	if wait > 0:
		wait -= 1; count.queue_redraw()
		if wait % 15 == 0: sound("tick")
		if wait > 0: return
		count.visible = false; app.audio.set_paused(false)
	ms.step(); _shake()
	if app.in_training(): _facts_now()
	if ms.sim.phase == "fight": fight_f += 1
	elif ms.sim.phase == "over": over_f += 1
func count_in() -> void: wait = COUNT if not app.in_training() else COUNT / 3; count.visible = true; count.queue_redraw()
func _count(ci: CanvasItem) -> void:
	UiKit.enamel(ci, UiKit.plate(Rect2(770, 110, 380, 116), [0, 0, 0, 0], true, true), UiKit.SHEET2, {"edge": 3.0, "edge_col": UiKit.RIM, "lit": false})
	for i in 3:
		var c := Vector2(866 + i * 96, 168)
		if i < ceili(wait / 15.0): UiParts.core(ci, c, 38.0)
		else: UiParts.core(ci, c, 32.0, false)

func press(e: Dictionary) -> bool:
	if ms.sim.phase in ["over", "done"]:
		if over_f > 45 and e.act in ["ok", "start"]: _finished({"winner": ms.sim.winner, "sim": ms.sim}); return true
		return false
	if e.act == "start" or int(e.get("code", 0)) == KEY_ESCAPE: app.pause(_player_of(e.dev)); return true
	return false
## Whose match is it to pause: the player with this device. Esc belongs to the first player at the keyboard.
func _player_of(d: String) -> int:
	for i in ms.controllers.size():
		var c: Variant = ms.controllers[i]
		if c is DeviceInput and (c.device == d or (d == "kb" and c.pad < 0)): return i
	return -1
func _finished(r: Dictionary) -> void:
	if _sent: return
	_sent = true; var s: MatchSim = r.sim; var rows := []
	for f: SimFighter in s.fighters: rows.append({"index": f.index, "id": f.id, "palette": f.palette, "cpu": f.cpu_level, "stats": f.stats.duplicate(), "stocks": f.stocks, "ko_frame": f.ko_frame, "percent": f.percent})
	var w: int = s.winner; app.audio.play_music("victory", 0.0); app.go("results", {"winner": w, "rows": rows, "time": fight_f, "sudden": s.sudden_death}, true, UiKit.player(w, s.fighters[w].cpu_level > 0) if w >= 0 else UiKit.INK2)

## What each person feels in the hand.
func _shake() -> void:
	if not Rumble.on: return
	for e: Dictionary in ms.sim.events:
		for i in ms.controllers.size(): if ms.controllers[i] is DeviceInput: Rumble.event(_hand(ms.controllers[i]), e, i)
## The person at the keyboard of a phone has only the glass.
static func _hand(c: DeviceInput) -> String: return "touch" if DeviceInput.touch != null and c.device in ["solo", "kb1"] else c.device

# ---------- training: the numbers of the last hit of player 1
const FACTS := Rect2(620, 28, 680, 124)
func _facts_now() -> void:
	facts.visible = app.settings.v.frame_numbers and ms.sim.phase == "fight" and app.practice() != null
	if not facts.visible: return
	var n := str(_numbers()); if n != _said: _said = n; facts.queue_redraw()
## [[words, value], ...] of the move that runs, or of the last hit.
func _numbers() -> Array:
	var p: Variant = app.practice(); var d: Dictionary = p.frame_data(0); var l: Dictionary = p.last; var adv: Variant = l.get("advantage")
	return [["FRAME", "%d/%d" % [d.frame, d.total] if not d.is_empty() else "-"], ["HITS ON", str(d.get("first_hit", l.get("first_hit", "-")))], ["DAMAGE", ("%.1f" % float(l.damage)).trim_suffix(".0") if l.has("damage") else "-"], ["AHEAD", ("%+d" % int(adv)) if adv != null else "-"]]
func _facts(ci: CanvasItem) -> void:
	if app.match_scene == null or app.practice() == null: return
	UiKit.enamel(ci, UiKit.plate(FACTS, [20, 20, 20, 20]), UiKit.SHEET2, {"edge": 3.0, "edge_col": UiKit.RIM, "lit": false}); var l := _numbers(); var w := FACTS.size.x / l.size()
	for i in l.size(): var x := FACTS.position.x + (i + 0.5) * w; UiKit.text(ci, l[i][1], Vector2(x, FACTS.position.y + 60), 40.0, UiKit.PAPER, {"align": 0.5, "max_w": w - 12.0}); UiKit.text(ci, l[i][0], Vector2(x, FACTS.position.y + 108), UiParts.SMALL, UiKit.PAPER2, {"align": 0.5, "small": true, "max_w": w - 16.0})

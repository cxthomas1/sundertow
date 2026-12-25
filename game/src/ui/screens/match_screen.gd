extends UiScreen
## The fight itself. It has its own HUD, so this screen draws only the short count after a pause. Hands the devices to the players and goes on to the results.
const COUNT := 45                        # frames of the count after a pause: three bolts, a quarter of a second each
var ms: MatchScene; var over_f := 0; var fight_f := 0; var wait := 0; var bolts: HudPart; var _sent := false

func _open(a: Dictionary) -> void:
	app.set_place(false); app.audio.stop_music(0.1); var ctrls := []
	for i in a.crew.size(): var c: Dictionary = a.crew[i]; ctrls.append(CpuPlayer.new(c.level) if c.dev == "" else DeviceInput.new(c.dev, app.settings.get_map(c.dev)))
	ms = MatchScene.new(); ms.auto_step = false; app.match_scene = ms; app.add_child(ms); app.move_child(ms, 0); ms.start(a.cfg, ctrls, app.audio, app.settings.match_options())
	ms.finished.connect(_finished); bolts = layer(_count); bolts.visible = false

func _tick() -> void:
	if app.top() != self: return
	if wait > 0:
		wait -= 1; bolts.queue_redraw()
		if wait % 15 == 0: sound("tick")
		if wait > 0: return
		bolts.visible = false; app.audio.set_paused(false)
	ms.step()
	if ms.sim.phase == "fight": fight_f += 1
	elif ms.sim.phase == "over": over_f += 1
func count_in() -> void: wait = COUNT; bolts.visible = true; bolts.queue_redraw()
func _count(ci: CanvasItem) -> void:
	UiKit.enamel(ci, UiKit.plate(Rect2(770, 110, 380, 116), [0, 0, 0, 0], true, true), UiKit.INK, {"edge": 0.0, "lit": false})
	for i in 3:
		var c := Vector2(866 + i * 96, 168)
		if i < ceili(wait / 15.0): UiKit.bolt(ci, c, 36.0, wait * 0.2, 6.0)
		else: UiKit.hole(ci, c, 32.0)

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

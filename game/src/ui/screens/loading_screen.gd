extends UiScreen
## The only wait in the game: everything is read and drawn once here, so nothing has to be made later. One job per picture. Every finished job paints a part of the boot or turns a bolt in.
const PARTS := [["CUFF", "#FBF2DE", Vector2(4, -30)], ["LEG", "#FFC928", Vector2.ZERO], ["TOE", "#CDEBF2", Vector2(20, 2)], ["SOLE", "#38405A", Vector2(2, 24)]]
var jobs: Array[Callable] = []; var done := 0; var _seen := -1; var _hold := 0; var join := 0
var trial: MatchScene = null
var art: HudPart; var row: HudPart

func _open(_a: Dictionary) -> void:
	layer(_paper); art = layer(_boot); row = layer(_row)
	jobs = [_words, _sounds, _fighters, _place, _pictures]
	if not app.quick: jobs.append(_trial)
	jobs.append(_wait)

func _tick() -> void:
	if app.auto and Engine.get_process_frames() == _seen: return          # one job per drawn picture
	_seen = Engine.get_process_frames(); if t < 3: return
	if done < jobs.size():
		if jobs[done].call() != false: done += 1; art.queue_redraw(); row.queue_redraw()
	elif join < 12:                              # everything is there: the parts lock together
		join += 1; art.queue_redraw(); if join == 6: sound("lock")
		if join == 12: app.go("title", {}, true, UiKit.TOMATO)

func _words() -> void:
	UiKit.warm_text("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,:!-/+×&'", 28.0, 0.0, true); UiKit.warm_text("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!", 90.0); UiLogo.build(); UiKit.body_font(); UiKit.body_font("Medium"); load("res://src/ui/screens/credits_screen.gd").build()
func _sounds() -> void: AudioDirector.warm_up(); for m: String in ["theme", "menu", "victory", "results"]: AudioDirector._get_music(m)
func _fighters() -> void:
	for f: Dictionary in Roster.fighters():
		AnimLibrary.get_for(f.id)
		for k: int in f.costumes: for face: String in ["_s", "_s_happy", "_s_hurt"]: UiKit.portrait(f.id, k, face)
func _place() -> void: app.backdrop = MenuBackdrop.new(); app.backdrop.setup(Roster.stages()[0])
func _pictures() -> void:
	app.hero.setup(Rect2(0, 0, 1920, 1080)); app.hero.add(Roster.fighters()[0].id, 0)
## A short match with four fighters behind this picture: every effect, word and material is drawn once.
func _trial() -> Variant:
	if trial == null:
		var fs := []; var r := Roster.fighters(); for i in 4: fs.append({"id": r[i % r.size()].id, "palette": i, "team": i})
		AudioServer.set_bus_mute(0, true); trial = MatchScene.new(); trial.auto_step = false; app.add_child(trial); trial.start({"seed": 1, "stage": Roster.stages()[0], "stocks": 3, "time_sec": 60, "ready": 2, "fighters": fs}, [null, null, null, null])
		_hold = 0
	_hold += 1; trial.step()
	if _hold == 3: trial.sim.start_cinema(trial.sim.fighters[0], "", 1)
	if _hold < 8: return false
	trial.queue_free(); app.remove_child(trial); trial = null; AudioServer.set_bus_mute(0, false); return true
func _wait() -> void: app.backdrop.show_here(true, app)

func _paper(ci: CanvasItem) -> void: UiKit.fill(ci, PackedVector2Array([Vector2(-10, -10), Vector2(1930, -10), Vector2(1930, 1090), Vector2(-10, 1090)]), UiKit.PAPER)
func _boot(ci: CanvasItem) -> void:
	var k := 7.4; var at := Vector2(700, 300); if join == 0: UiParts.boot_drawing(ci, at, k, 5.0, UiKit.PAPER2)
	for i in PARTS.size():
		if done <= i: continue
		var p := UiParts.p2({"CUFF": HudKit.CUFF, "LEG": HudKit.LEG, "TOE": HudKit.TOE, "SOLE": HudKit.SOLE}[PARTS[i][0]], Transform2D(0.0, Vector2(k, k), 0.0, at + _off(i) * k)); UiKit.enamel(ci, p, Color(PARTS[i][1]), {"edge": 10.0, "split": 0.62, "lit": false})
	if done > 1: UiKit.bolt(ci, at + Vector2(21, 31) * k, 6.5 * k, -0.4, 8.0)
func _off(i: int) -> Vector2: return PARTS[i][2] * UiKit.away(join, 6)
func _row(ci: CanvasItem) -> void:
	UiKit.text(ci, "LOADING", Vector2(96, 984), 44.0, UiKit.INK); var x := 96.0 + UiKit.width("LOADING", 44.0) + 60.0
	for i in jobs.size():
		if i < done: UiKit.bolt(ci, Vector2(x + i * 58.0, 962), 20.0, -0.4, 4.0)
		else: UiKit.hole(ci, Vector2(x + i * 58.0, 962), 20.0)

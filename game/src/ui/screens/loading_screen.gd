extends UiScreen
## The only wait in the game: everything is read and drawn once here, so nothing has to be made later. One job per picture. Every finished job puts one more body on its orbit, and at the end the star in the middle lights up.
var jobs: Array[Callable] = []; var done := 0; var _seen := -1; var _hold := 0; var join := 0
var trial: MatchScene = null
var art: HudPart; var row: HudPart

func has_back() -> bool: return false
func _open(_a: Dictionary) -> void:
	layer(_sheet); art = layer(_system); row = layer(_row)
	jobs = [_words, _sounds, _fighters, _place, _pictures]
	if not app.quick: jobs.append(_trial)
	jobs.append(_wait)

func _tick() -> void:
	if app.auto and Engine.get_process_frames() == _seen: return          # one job per drawn picture
	_seen = Engine.get_process_frames(); if t < 3: return
	if done < jobs.size():
		if jobs[done].call() != false: done += 1; art.queue_redraw(); row.queue_redraw()
	elif join < 12:                              # everything is there: the star lights up
		join += 1; art.queue_redraw(); if join == 6: sound("lock")
		if join == 12: app.go("title", {})

func _words() -> void:
	UiKit.warm_text("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,:!-/+×&'%?", 28.0, 0.0, true); UiKit.warm_text("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!", 90.0); UiLogo.build(); UiKit.body_font(); UiKit.body_font("Medium"); load("res://src/ui/screens/credits_screen.gd").build()
func _sounds() -> void: AudioDirector.warm_up(); for m: String in ["theme", "menu", "victory", "results"]: AudioDirector._get_music(m)
func _fighters() -> void:
	for f: Dictionary in Roster.fighters():
		AnimLibrary.get_for(Roster.folder(f.id))
		for k: int in f.costumes: for face: String in ["_s", "_s_happy", "_s_hurt"]: UiKit.portrait(f.id, k, face)
func _place() -> void: app.backdrop = MenuBackdrop.new(); app.backdrop.setup(Roster.stages()[0])
func _pictures() -> void:
	app.hero.setup(Rect2(-app.room, Vector2(1920, 1080) + app.room * 2.0)); app.hero.add(Roster.fighters()[0].id, 0)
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

func _sheet(ci: CanvasItem) -> void: UiKit.fill(ci, UiParts.all(), UiKit.SHEET)
func _system(ci: CanvasItem) -> void:
	var c := Vector2(960, 470); var n := jobs.size(); var x := Transform2D(-0.3, c)
	for i in n:
		var r := 170.0 + i * 78.0; var on := i < done; var last := x * Vector2(r, 0)
		for q in range(1, 65): var a := TAU * q / 64.0; var p := x * Vector2(cos(a) * r, sin(a) * r * 0.36); UiParts.stroke(ci, last, p, 4.0, UiKit.RIM if on else UiKit.TRACE); last = p
		if on: var a := 0.9 + i * 2.1; UiParts.core(ci, x * Vector2(cos(a) * r, sin(a) * r * 0.36), 20.0 + (i * 7) % 16, true, [UiKit.TOMATO, UiKit.PICK, UiKit.PLAYER[1], UiKit.CHARGE][i % 4])
	UiParts.core(ci, c, 62.0 + UiKit.knock(join - 4) * 8.0 if join > 3 else 56.0, join > 3)
func _row(ci: CanvasItem) -> void:
	UiKit.text(ci, "LOADING", Vector2(96, 984), 44.0, UiKit.PAPER); var x := 96.0 + UiKit.width("LOADING", 44.0) + 60.0
	for i in jobs.size():
		if i < done: UiParts.core(ci, Vector2(x + i * 58.0, 962), 22.0)
		else: UiParts.core(ci, Vector2(x + i * 58.0, 962), 22.0, false)

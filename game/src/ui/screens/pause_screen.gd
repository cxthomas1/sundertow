extends UiScreen
## The match stands still behind a sheet of dark enamel. Also comes by itself when a player's gamepad has gone: any other device can then take over.
const ITEMS := ["RESUME", "CONTROLS", "LEAVE MATCH"]
var who := -1; var lost := false; var sel := 0; var sure := false; var sheet: HudPart; var rows: HudPart

func _open(a: Dictionary) -> void: who = a.get("who", -1); lost = a.get("lost", false); sheet = layer(_sheet); rows = layer(_rows); _slide(); _zones()
func _zones() -> void:
	zones = []
	if lost: zones.append([Rect2(60, 930, 760, 130), "menu"]); return
	for i in ITEMS.size(): zones.append([_rect(i), i])
func _slide() -> void: sheet.position.x = UiKit.away(t, 7) * -1300.0; rows.position.x = sheet.position.x
func _tick() -> void: if t <= 8: _slide()
func _col() -> Color: return UiKit.player(who) if who >= 0 else UiKit.TOMATO
func _rect(i: int) -> Rect2: return Rect2(112 - i * 34, 470 + i * 112, 700, 96)

## Only the player who stopped the match moves the cursor. The keyboard's own Enter, Esc and arrows always work.
func _mine(e: Dictionary) -> bool:
	if who < 0 or e.dev in ["kb", "mouse"]: return true
	var c: Variant = app.match_scene.controllers[who]; return not c is DeviceInput or c.device == e.dev or (c.pad < 0 and not e.dev.begins_with("pad"))
func press(e: Dictionary) -> bool:
	if lost: return _take_over(e)
	if not _mine(e): return false
	match e.act:
		"up": _to(step(sel, -1, 3))
		"down": _to(step(sel, 1, 3))
		"back", "start": sound("back"); app.resume()
		"ok": _do()
		_: return false
	return true
func _to(i: int) -> void: sel = i; sure = false; sound("move"); rows.queue_redraw()
func hover(id: Variant, _p: Vector2) -> void: if not lost and id != sel: _to(id)
func click(id: Variant, _p: Vector2) -> void:
	if id == null: return
	if lost: _menu()
	else: _do()
## Nobody has a device to spare: the usual lines, and everybody may use them. The gamepad works again as soon as it is back.
func _menu() -> void: lost = false; who = -1; sel = 0; sound("move"); _zones(); redraw()
func _do() -> void:
	match sel:
		0: sound("confirm"); app.resume()
		1: sound("panel"); app.push("controls", {"dev": _dev()})
		2:
			if sure: sound("confirm"); app.audio.set_paused(false); app.go("select", {"again": true})
			else: sure = true; sound("move"); rows.queue_redraw()
func _dev() -> String: var c: Variant = app.match_scene.controllers[who] if who >= 0 else null; return c.device if c is DeviceInput else app.dev
## Coming back from the controls page: the match uses the new buttons at once.
func cover(on: bool) -> void:
	super(on)
	if on: return
	for c: Variant in app.match_scene.controllers: if c is DeviceInput: c.map = app.settings.get_map(c.device).duplicate(true)

func _take_over(e: Dictionary) -> bool:
	if e.act == "back": _menu(); return true
	if not e.act in ["ok", "start"]: return false
	var d: String = app.half if e.dev == "kb" else e.dev
	if _taken(d) or d == "mouse": sound("error"); return true
	app.match_scene.controllers[who] = DeviceInput.new(d, app.settings.get_map(d)); app.last_match.crew[who].dev = d; lost = false; sound("lock"); _zones(); redraw(); return true
## Does somebody else in this match play with it?
func _taken(d: String) -> bool:
	for i in app.match_scene.controllers.size():
		var c: Variant = app.match_scene.controllers[i]
		if i != who and c is DeviceInput and c.device == d: return true
	return false

func _sheet(ci: CanvasItem) -> void:
	UiKit.fill(ci, UiParts.p2([-10, -10, 1200, -10, 870, 1090, -10, 1090]), UiKit.INK); UiKit.fill(ci, UiParts.p2([1200, -10, 1236, -10, 906, 1090, 870, 1090]), _col())
	UiKit.text(ci, "PAUSE", Vector2(84, 296), 176.0, UiKit.PAPER)
	if lost:
		var y := 400.0; for s: String in ["THE GAMEPAD OF P%d HAS GONE." % (who + 1), "PLUG IT IN AGAIN, OR TAKE", "ANOTHER GAMEPAD OR HALF OF", "THE KEYBOARD AND PRESS ATTACK."]: UiKit.text(ci, s, Vector2(84, y), 34.0, UiKit.PAPER); y += 62.0
		var x := 150.0
		for d: String in ["kb1", "kb2", "pad0"]:              # what is still free, and its attack button. A gamepad can always be another one.
			if d != "pad0" and _taken(d): continue
			UiParts.device(ci, d, Vector2(x, 752), 56.0, UiKit.INK if d == "pad0" else UiKit.PAPER, UiKit.PAPER if d == "pad0" else UiKit.INK2); var ic: Dictionary = app.icon("ok", d)[0]
			if ic.pad: UiParts.pad_button(ci, ic.code, Vector2(x + 106, 752), 34.0, UiKit.TOMATO, UiKit.PAPER)
			else: UiParts.key(ci, ic.code, Vector2(x + 74, 720), 62.0, UiKit.PAPER, 0.0)
			x += 280.0
	elif who >= 0: UiKit.text(ci, "BY P%d" % (who + 1), Vector2(88, 380), 40.0, _col())
func _rows(ci: CanvasItem) -> void:
	if lost: UiParts.prompts(ci, Vector2(84, 1010), [[app.icon("back"), "MATCH MENU"]], UiKit.PAPER); return
	for i in ITEMS.size():
		var r := _rect(i); var on := i == sel; UiKit.enamel(ci, UiKit.plate(r, [0, 0, 0, 0], true, true), _col() if on else UiKit.INK2, {"edge": 0.0, "lit": false}); var s: String = "REALLY LEAVE?" if i == 2 and sure else ITEMS[i]
		UiKit.text(ci, s, Vector2(r.position.x + 62, r.position.y + 71), 46.0, UiKit.INK if on else UiKit.PAPER)
	UiParts.prompts(ci, Vector2(84, 1010), [[app.icon("ok", _dev()), "CHOOSE"], [app.icon("back", _dev()), "RESUME"]], UiKit.PAPER)

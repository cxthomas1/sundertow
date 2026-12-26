extends UiScreen
## Main menu. The plates hang on one straight rail. Only the chosen plate is painted.
const ALL := [["FIGHT", "UP TO FOUR, PEOPLE OR CPU"], ["TRAINING", "ALONE WITH A DUMMY"], ["CONTROLS", "SEE AND CHANGE YOUR BUTTONS"], ["OPTIONS", "SOUND, PICTURE, HOW IT PLAYS"], ["CREDITS", "WHO MADE IT, AND LICENCES"], ["QUIT", "BACK TO YOUR DESKTOP"]]
var items: Array = ALL.filter(func(i: Array) -> bool: return i[0] != "QUIT" or not OS.has_feature("web"))      # a web page cannot be quit
const X := 272.0                         # the rail
const LX := 190.0                        # left end of the plates, right of the way back
const VIEW := {"at": [-0.92, 0.93, 0], "dist": 4.5, "fov": 24.0, "yaw": 16.0, "pitch": -4.0, "roll": -3.0}
const ASK := Rect2(980, 640, 800, 330)
static var last := 0
var sel := 0; var push_: Array = []; var sheet: HudPart; var rack: HudPart; var foot: HudPart; var moved := 99; var gone := -1; var ask := -1      # ask: 0 no, 1 yes: "really quit?"

func _open(a: Dictionary) -> void:
	leave = 8; sel = 0 if a.get("fresh", true) else mini(last, items.size() - 1); app.set_place(true); app.backdrop.look(Vector2(-52, 48), 150.0); app.audio.play_music("menu"); app.input.split = false
	app.hero.visible = true; app.hero.position = app.hero.area.position; app.hero.look(VIEW, 12); var h := app.hero.actors[0]; h.play("win", 32.0); h.aura = 0.9
	sheet = layer(_sheet, true); rack = layer(_rack); foot = layer(_foot); push_ = items.map(func(i: Array) -> float: return 1.0 if i == items[sel] else 0.0); _tick(); _zones()

func cover(on: bool) -> void:
	super(on)
	if not on: t = 0; _tick(); app.hero.look(VIEW, 10); app.backdrop.look(Vector2(-52, 48), 150.0); app.hero.actors[0].play("win", 32.0)
## CREDITS and QUIT share one line.
func rect(i: int) -> Rect2:
	if i == 0: return Rect2(LX, 52, 830, 236)
	var k := mini(i, 4); var y := 318.0 + (k - 1) * (TAP + GAP + 2.0)
	if items.size() < 6 or i < 4: return Rect2(LX, y, 640, TAP)
	return Rect2(LX, y, 536, TAP) if i == 4 else Rect2(LX + 536 + GAP, y, 236, TAP)

func _tick() -> void:
	var k := UiKit.away(t, 9) * -1500.0
	if out >= 0: k = -pow(out / 8.0, 1.6) * 1500.0
	sheet.position.x = k; rack.position.x = k; foot.position.x = k
	if t == 9: sound("lock")
	if moved < 6:
		moved += 1; for i in push_.size(): push_[i] = lerpf(push_[i], 1.0 if i == sel else 0.0, 0.55 if moved < 5 else 1.0)
		rack.queue_redraw()
	if gone >= 0:
		gone += 1; rack.queue_redraw()
		if gone == 7: gone = -1; _go()

func _zones() -> void: zones = []; for i in items.size(): zones.append([rect(i), i])
func choose(i: int) -> void:
	if i == sel or gone >= 0: return
	sel = i; last = i; moved = 0; sound("move"); foot.queue_redraw()
func press(e: Dictionary) -> bool:
	if out >= 0 or gone >= 0: return false
	if ask >= 0:
		match e.act:
			"left", "right", "up", "down": ask = 1 - ask; sound("move")
			"back": ask = -1; sound("back")
			"ok", "start":
				if ask == 1: app.quit()
				else: ask = -1; sound("back")
		foot.queue_redraw(); _ask_zones(); return true
	match e.act:
		"up": choose(step(sel, -1, items.size()))
		"down": choose(step(sel, 1, items.size()))
		"left", "right":
			if sel < 4 or items.size() < 6: return false
			choose(9 - sel)
		"ok", "start": gone = 0; sound("confirm")
		"back": sound("back"); app.go("title", {"back": true}, false)
		_: return false
	return true
func hover(id: Variant, _p: Vector2) -> void:
	if id is int: choose(id)
	elif id is String and ask >= 0 and ask != int(id == "yes"): ask = int(id == "yes"); foot.queue_redraw()
func click(id: Variant, p: Vector2) -> void: if id != null: hover(id, p); press({"act": "ok", "dev": "mouse"})

func _go() -> void:
	match items[sel][0]:
		"FIGHT": app.go("select", {"dev": app.dev})
		"TRAINING": app.go("select", {"dev": app.dev, "training": true})
		"QUIT": ask = 0; foot.queue_redraw(); _ask_zones(); rack.queue_redraw()
		_: app.push(String(items[sel][0]).to_lower())
func _answer(i: int) -> Rect2: return Rect2(ASK.get_center().x - 12.0 - 270.0 + i * 294.0, ASK.end.y - TAP - 44.0, 270, TAP)
func _ask_zones() -> void:
	_zones()
	if ask >= 0: zones = [[_answer(0), "no"], [_answer(1), "yes"]]

func _sheet(ci: CanvasItem) -> void:
	UiParts.page(ci, PackedVector2Array([Vector2(-600, -400), Vector2(1304, -400), Vector2(740, 1480), Vector2(-600, 1480)]))
	UiParts.orbits(ci, Vector2(530, 640), 400.0)
func _rack(ci: CanvasItem) -> void:
	UiParts.rail(ci, Vector2(X, rect(0).get_center().y), Vector2(X, rect(4).end.y + 44.0), -1.0, 26.0)
	for i in items.size():
		var on := i == sel; var big: bool = i == 0; var r := rect(i); var h := r.size.y; var push_in := UiKit.knock(gone) * 9.0 if on and gone >= 0 else 0.0
		r.position.x += push_[i] * (36.0 if i < 4 else 0.0) + push_in; r.size.x += 24.0 if on and i < 4 else 0.0; var c := UiKit.PICK if on else UiKit.GLASS
		if gone in [1, 2] and on: c = UiKit.PAPER
		UiKit.enamel(ci, UiKit.plate(r, [22, 0, 0, 22], false, true), c, {"edge": 7.0 if on else 3.0, "edge_col": UiKit.INK if on else UiKit.RIM, "lit": false, "split": 0.70 if on and big else -1.0, "dark": UiKit.PICK2}); var ink := UiParts.on_col(c)
		if i == 5: UiParts.label(ci, r, items[i][0], 48.0, ink); continue
		var cap := 146.0 if big else 50.0; UiKit.text(ci, items[i][0], Vector2(r.position.x + 172.0, r.get_center().y + cap * 0.5), cap, ink)
		UiParts.core(ci, Vector2(X, r.get_center().y), 34.0, on)
func _foot(ci: CanvasItem) -> void:
	UiKit.text(ci, items[sel][1], Vector2(LX, 1016), 34.0, UiKit.PAPER, {"max_w": 640.0})
	if ask < 0: return
	UiKit.enamel(ci, UiKit.plate(ASK, [30, 0, 30, 0]), UiKit.SHEET2, {"edge": 5.0, "edge_col": UiKit.RIM, "lit": false}); UiKit.text(ci, "LEAVE THE GAME?", Vector2(ASK.get_center().x, ASK.position.y + 108.0), 52.0, UiKit.PAPER, {"align": 0.5})
	for i in 2: var b := _answer(i); UiParts.label(ci, b, ["NO", "YES"][i], 48.0, UiParts.plate(ci, b, ask == i))

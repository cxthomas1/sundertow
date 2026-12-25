extends UiScreen
## Main menu. Five plates hang on one long brass bolt, pulled apart as in an exploded drawing. Only the chosen plate is painted; the others are still pencil and paper.
const ALL := [["FIGHT", "UP TO FOUR, PEOPLE OR CPU"], ["CONTROLS", "SEE AND CHANGE YOUR BUTTONS"], ["OPTIONS", "SOUND, SHAKE, FLASHES, HUD"], ["CREDITS", "WHO MADE IT, AND LICENCES"], ["QUIT", "BACK TO YOUR DESKTOP"]]
var items: Array = ALL.filter(func(i: Array) -> bool: return i[0] != "QUIT" or not OS.has_feature("web"))      # a web page cannot be quit
const X := 178.0                         # the bolt
const VIEW := {"at": [-0.92, 0.93, 0], "dist": 4.5, "fov": 24.0, "yaw": 16.0, "pitch": -4.0, "roll": -3.0}
static var last := 0
var sel := 0; var pos: Array = []; var sheet: HudPart; var rack: HudPart; var foot: HudPart; var moved := 99; var gone := -1; var ask := -1      # ask: 0 no, 1 yes: "really quit?"

func _open(a: Dictionary) -> void:
	leave = 8; sel = 0 if a.get("fresh", true) else last; app.set_place(true); app.backdrop.look(Vector2(-52, 48), 150.0); app.audio.play_music("menu")
	app.hero.visible = true; app.hero.position = app.hero.area.position; app.hero.look(VIEW, 12); var h := app.hero.actors[0]; h.play("win", 32.0); h.aura = 0.9
	sheet = layer(_sheet, true); rack = layer(_rack); foot = layer(_foot); pos = _goal(); _tick(); _zones()

func cover(on: bool) -> void:
	super(on)
	if not on: t = 0; _tick(); app.hero.look(VIEW, 10); app.backdrop.look(Vector2(-52, 48), 150.0); app.hero.actors[0].play("win", 32.0)
func _heights() -> Array: return items.map(func(i: Array) -> float: return 246.0 if i[0] == "FIGHT" else 96.0)
## Where the plates hang: more room round the chosen one.
func _goal() -> Array:
	var y := 176.0; var g := []; var h := _heights()
	for i in items.size():
		y += 26.0 if i == sel else (26.0 if i == sel + 1 else 6.0); g.append(Vector2(56.0 if i == sel else 0.0, y)); y += h[i] + 16.0
	return g

func _tick() -> void:
	var k := UiKit.away(t, 9) * -1500.0
	if out >= 0: k = -pow(out / 8.0, 1.6) * 1500.0
	sheet.position.x = k; rack.position.x = k; foot.position.x = k
	if t == 9: sound("lock")
	if moved < 6:
		moved += 1; var g := _goal(); for i in pos.size(): pos[i] = (pos[i] as Vector2).lerp(g[i], 0.55 if moved < 5 else 1.0)
		rack.queue_redraw(); if moved == 6: _zones()
	if gone >= 0:
		gone += 1; rack.queue_redraw()
		if gone == 7: gone = -1; _go()

func _zones() -> void: zones = []; var h := _heights(); for i in items.size(): zones.append([Rect2(40, pos[i].y - 6, 900, h[i] + 14), i])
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
		"QUIT": ask = 0; foot.queue_redraw(); _ask_zones(); rack.queue_redraw()
		_: app.push(String(items[sel][0]).to_lower())
func _ask_zones() -> void:
	_zones()
	if ask >= 0: zones = [[Rect2(1130, 852, 210, 96), "no"], [Rect2(1370, 852, 210, 96), "yes"]]

func _sheet(ci: CanvasItem) -> void:
	UiParts.paper(ci, PackedVector2Array([Vector2(-40, -20), Vector2(1190, -20), Vector2(860, 1100), Vector2(-40, 1100)]), 11.0)
	UiParts.boot_drawing(ci, Vector2(330, 250), 6.6)
func _rack(ci: CanvasItem) -> void:
	var h := _heights(); var end: float = pos[-1].y + h[-1]; var turn := gone * 0.9 if gone >= 0 else 0.0
	UiKit.bolt_side(ci, Vector2(X, end + 44.0), end + 44.0 - 150.0, turn + sel * 0.5, 62.0)
	for i in items.size():
		var p: Vector2 = pos[i]; var on := i == sel; var big: bool = i == 0; var w := 850.0 if big else 610.0; var push_in := UiKit.knock(gone) * 9.0 if on and gone >= 0 else 0.0
		var r := Rect2(84.0 + p.x + push_in, p.y, w + (40.0 if on else 0.0), h[i]); var c := UiKit.TOMATO if on else UiKit.PAPER
		if gone in [1, 2] and on: c = UiKit.PAPER
		UiKit.enamel(ci, UiKit.plate(r, [22, 0, 0, 22], false, true), c, {"edge": 9.0 if on else 6.0, "lit": false, "split": 0.70 if on and big else -1.0})
		var cap := 146.0 if big else 46.0; UiKit.text(ci, items[i][0], Vector2(r.position.x + 178.0, r.position.y + h[i] * 0.5 + cap * 0.5), cap, UiKit.PAPER if on and c != UiKit.PAPER else UiKit.INK, {"back": UiKit.INK, "back_w": 11.0, "drop": Vector2(5, 9)} if on and big and c != UiKit.PAPER else {})
		# the collar the bolt goes through
		var y := r.position.y; UiKit.enamel(ci, UiKit.plate(Rect2(X - 56, y + h[i] * 0.5 - 30, 112, 60), [12, 12, 12, 12]), UiKit.BRASS if on else UiKit.PAPER2, {"edge": 6.0, "lit": false}); UiParts.stroke(ci, Vector2(X - 36, y + h[i] * 0.5), Vector2(X + 36, y + h[i] * 0.5), 6.0, UiKit.INK)
func _foot(ci: CanvasItem) -> void:
	UiKit.text(ci, items[sel][1], Vector2(84, 1032), 28.0, UiKit.INK)
	if ask < 0: return
	var r := Rect2(980, 700, 760, 290); UiKit.enamel(ci, UiKit.plate(r, [30, 0, 30, 0]), UiKit.PAPER, {"edge": 10.0, "lit": false}); UiKit.text(ci, "LEAVE THE GAME?", Vector2(r.get_center().x - UiKit.width("LEAVE THE GAME?", 46.0) * 0.5, 794), 46.0, UiKit.INK)
	for i in 2:
		var b := Rect2(1130 + i * 240, 852, 210, 96); UiKit.enamel(ci, UiKit.plate(b, [0, 0, 0, 0], true, true), UiKit.TOMATO if ask == i else UiKit.PAPER2, {"edge": 7.0, "lit": false}); UiKit.text(ci, ["NO", "YES"][i], Vector2(b.get_center().x, 922), 44.0, UiKit.PAPER if ask == i else UiKit.INK, {"align": 0.5})

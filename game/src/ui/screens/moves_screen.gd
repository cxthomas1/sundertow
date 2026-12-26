extends UiScreen
## Every move of one fighter: name, how to press it on the device in use, and one line what it is good for. The fighter on the right does the chosen move, over and over.
## Opened from the fighter select, the pause and the training. Data: MoveGuide.
const AREA := Rect2(1320, 321, 572, 708)
const COLS := 2; const CW := 620.0; const Y0 := 321.0
static var last_tab := 0
var id := ""; var palette := 0; var dev := ""
var tabs: Array = []; var tab := 0; var sel := 0; var rows: Array = []
var page: HudPart; var list: HudPart; var side: HudPart; var demo := Showcase.new(); var hold := 0

func _open(a: Dictionary) -> void:
	leave = 8; id = a.get("id", Roster.fighters()[0].id); palette = a.get("palette", 0); dev = a.get("dev", app.dev); tabs = MoveGuide.tabs(); tab = mini(last_tab, tabs.size() - 1)
	page = layer(_page); add_child(demo); list = layer(_list); side = layer(_side)
	demo.setup(Rect2(AREA.position + Vector2(8, 8), Vector2(AREA.size.x - 16, 520)), {"at": [0.12, 0.86, 0], "dist": 5.3, "fov": 24.0, "yaw": 0.0, "pitch": 2.0}); demo.add(id, palette); _tab_to(tab, false); _tick()
func _place() -> void:
	var k := UiKit.away(t, 9) * -2600.0
	if out >= 0: k = -pow(out / 8.0, 1.6) * 2600.0
	for p: Node2D in [page, list, side]: p.position.x = k
	demo.position.x = demo.area.position.x + k
func _tick() -> void:
	if t <= 10 or out >= 0: _place()
	if t == 9: sound("lock")
	demo.tick()
	var a := demo.actors[0]; var r := _row(); if r.is_empty(): return
	var n: Array = MoveGuide.numbers(id, r.move); var first: int = n[0] if not n.is_empty() else -1
	a.speed = 1.0
	if int(a.f) == first and hold < 10: hold += 1; a.speed = 0.0          # the hit stands still for a moment
	if a.f > a.lib.length(a.anim) + 24.0: _show()
func _row() -> Dictionary: return rows[sel] if sel >= 0 and sel < rows.size() else {}
func _show() -> void: var r := _row(); hold = 0; if not r.is_empty(): demo.actors[0].play(r.anim); demo.actors[0].aura = 1.0

func _dev() -> String: return app.dev if app.dev not in ["kb", "mouse"] else (dev if dev not in ["", "kb", "mouse"] else ("touch" if DeviceInput.touch != null else app.half))
func _tab_rect(i: int) -> Rect2: var w := (1864.0 - GAP * (tabs.size() - 1)) / tabs.size(); return Rect2(28.0 + i * (w + GAP), 175, w, TAP)
func _cell(i: int) -> Rect2: return Rect2(28.0 + (i / 5) * (CW + GAP), Y0 + (i % 5) * (TAP + GAP), CW, TAP)
func _tab_to(i: int, noisy := true) -> void:
	tab = i; last_tab = i; rows = MoveGuide.of_tab(id, tabs[i]); sel = 0; zones = []
	for k in tabs.size(): zones.append([_tab_rect(k), ["tab", k]])
	for k in rows.size(): zones.append([_cell(k), ["row", k]])
	if noisy: sound("slide")
	_show(); redraw()
func _to(i: int) -> void:
	if i == sel or i >= rows.size() or i < -1: return
	sel = i; sound("move"); _show(); list.queue_redraw(); page.queue_redraw(); side.queue_redraw()
func press(e: Dictionary) -> bool:
	match e.act: # sel -1 = the cursor is on the tabs
		"up": _to(-1 if sel % 5 == 0 or sel < 0 else sel - 1)
		"down": _to(0 if sel < 0 else (sel + 1 if sel % 5 < 4 else sel))
		"left":
			if sel < 5: _tab_by(-1)
			else: _to(sel - 5)
		"right":
			if sel >= 0 and sel < 5 and rows.size() > 5: _to(mini(sel + 5, rows.size() - 1))
			else: _tab_by(1)
		"next": _tab_by(1)
		"prev": _tab_by(-1)
		"ok": _show(); sound("confirm")
		"back", "start": sound("back"); app.pop()
		_: return false
	return true
func _tab_by(d: int) -> void: var was := sel; _tab_to(step(tab, d, tabs.size())); if was < 0: sel = -1; redraw()
func hover(z: Variant, _p: Vector2) -> void: if z[0] == "row" and app.dev != "touch": _to(z[1])
func click(z: Variant, _p: Vector2) -> void:
	if z == null: return
	if z[0] == "tab": _tab_to(z[1])
	elif z[1] == sel: _show()
	else: _to(z[1])

func _page(ci: CanvasItem) -> void:
	UiParts.page(ci)
	var f := Roster.find(id); UiKit.text(ci, "%s'S MOVES" % f.name, Vector2(HEAD, 124), 76.0, UiKit.PAPER)
	for i in tabs.size(): var r := _tab_rect(i); UiParts.label(ci, r, tabs[i], 42.0, UiParts.plate(ci, r, i == tab, UiKit.PICK, sel < 0 and i == tab))
	UiKit.enamel(ci, UiKit.plate(AREA, [26, 26, 26, 26]), UiKit.SHEET2, {"edge": 3.0, "edge_col": UiKit.RIM, "lit": false}); UiParts.orbits(ci, AREA.position + Vector2(AREA.size.x * 0.5, 280), 250.0, 3.0)
func _list(ci: CanvasItem) -> void:
	var d := _dev()
	for i in rows.size():
		var r := _cell(i); var q: Dictionary = rows[i]; var on := i == sel; var ink := UiParts.plate(ci, r, on, UiKit.PICK, false, true)
		var how := MoveGuide.resolve(q.how, d, app.settings.v.dir_attack); var h := 56.0; var w := MoveGuide.how_width(how, d, app.settings, h); MoveGuide.draw_how(ci, how, d, app.settings, Vector2(r.end.x - 20.0 - w, r.position.y + 40.0), h, ink)
		UiKit.text(ci, q.name, Vector2(r.position.x + 24.0, r.position.y + 56.0), 33.0, ink, {"max_w": r.size.x - w - 64.0, "small": true}); UiKit.body(ci, q.text, Vector2(r.position.x + 24.0, r.position.y + 107.0), 32, ink, "SemiBold")
func _side(ci: CanvasItem) -> void:
	var r := _row(); if r.is_empty(): return
	var n: Array = MoveGuide.numbers(id, r.move); var y := AREA.end.y - 160.0; UiKit.fill(ci, PackedVector2Array([Vector2(AREA.position.x + 8, y - 10), Vector2(AREA.end.x - 8, y - 10), Vector2(AREA.end.x - 8, y - 4), Vector2(AREA.position.x + 8, y - 7)]), UiKit.TRACE)
	if n.is_empty(): UiParts.label(ci, Rect2(AREA.position.x, y, AREA.size.x, 160), r.name, 44.0, UiKit.PAPER); return
	var w := AREA.size.x / 3.0
	for i in 3:
		var x := AREA.position.x + w * (i + 0.5); var s: String = [str(n[0]) if n[0] > 0 else "-", str(n[1]), ("%.1f" % n[2]).trim_suffix(".0") if n[2] > 0.0 else "-"][i]
		UiKit.text(ci, s, Vector2(x, y + 74.0), 52.0, UiKit.PAPER, {"align": 0.5}); UiKit.text(ci, ["START", "TOTAL", "DAMAGE"][i], Vector2(x, y + 128.0), UiParts.SMALL, UiKit.PAPER2, {"align": 0.5, "small": true, "max_w": w - 34.0})

extends UiScreen
## Who won, a few true numbers, and straight back into the next fight: REMATCH is chosen already and works after a sixth of a second.
const ITEMS := ["REMATCH", "FIGHTER SELECT", "MAIN MENU"]
const LOCK := 10                         # frames before the first press counts, so that the last attack does not choose
const HEADS := [["KOS", 548.0], ["FALLS", 676.0], ["DEALT", 830.0], ["TAKEN", 992.0]]
const TOP := 446.0; const HIGH := 236.0      # the table
var win := -1; var rows: Array = []; var time := 0; var sel := 0; var sudden := false
var field: HudPart; var word: HudPart; var table: HudPart; var menu: HudPart

func _open(a: Dictionary) -> void:
	app.end_match(); app.set_place(false); win = a.winner; rows = a.rows; time = a.time; sudden = a.get("sudden", false)
	rows.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.index == win if (x.index == win) != (y.index == win) else (x.stocks > y.stocks if x.stocks != y.stocks else x.ko_frame > y.ko_frame))
	var w := _winner(); app.hero.clear(); app.hero.visible = true; app.hero.position = app.hero.area.position; var h := app.hero.add(w.id, w.palette); h.play("win", 0.0); h.aura = 1.1
	app.hero.look({"at": [-0.78, 0.84, 0], "dist": 4.1, "fov": 24.0, "yaw": 20.0, "pitch": -9.0, "roll": -4.0}); app.hero.look({"at": [-0.80, 0.88, 0], "dist": 4.3, "yaw": 14.0, "pitch": -5.0, "roll": -3.0}, 40)
	var k := 0                               # the others stand small behind the winner, and clap or not
	for r: Dictionary in rows:
		if r == w: continue
		var l := app.hero.add(r.id, r.palette, LOSERS[k], -1 if LOSERS[k].x > 0.0 else 1); l.play("lose", 40.0 + k * 13.0); l.aura = 0.45; k += 1
	field = layer(_field, true); word = layer(_word, true); table = layer(_table); menu = layer(_menu); _tick(); _zones()
func _winner() -> Dictionary: return rows.filter(func(r: Dictionary) -> bool: return r.index == win)[0] if win >= 0 else rows[0]
func _color() -> Color: return UiKit.player(win, _winner().cpu > 0) if win >= 0 else UiKit.CPU
func close() -> void: super(); app.hero.clear(); app.hero.add(Roster.fighters()[0].id, 0); app.hero.visible = false
func _tick() -> void:
	if t % 3 == 0 and t < 24: field.queue_redraw()
	word.position.x = UiKit.away(t - 2, 7) * -1500.0; table.position.x = UiKit.away(t - 5, 7) * -1300.0
	if t == 9: sound("lock")
	if t == 60 * 7: app.audio.play_music("results", 1.5)

func _rect(i: int) -> Rect2: return Rect2(64, 706, 880, 162) if i == 0 else Rect2(34 + (i - 1) * 451, 893, 428, TAP)
func _zones() -> void:
	zones = []
	for i in 3: zones.append([_rect(i), i])
func press(e: Dictionary) -> bool:
	if t < LOCK: return false
	match e.act:
		"up", "left": _to(step(sel, -1, 3))
		"down", "right": _to(step(sel, 1, 3))
		"ok", "start": _do()
		"back": sound("back"); app.go("select", {"again": true})
		_: return false
	return true
func _to(i: int) -> void: sel = i; sound("move"); menu.queue_redraw()
func hover(id: Variant, _p: Vector2) -> void: if id != sel: _to(id)
func click(id: Variant, _p: Vector2) -> void: if id != null and t >= LOCK: _do()
func _do() -> void:
	sound("start" if sel == 0 else "confirm")
	match sel:
		0: app.rematch()
		1: app.go("select", {"again": true})
		2: app.go("menu")

const LOSERS := [Vector3(0.66, 0, -3.2), Vector3(1.30, 0, -5.0), Vector3(-0.30, 0, -5.6)]
const MID := Vector2(1440, 560)
## Night, and a star that breaks out behind the winner in the winner's colour.
func _field(ci: CanvasItem) -> void:
	var c := _color(); var all := UiParts.all(); UiKit.fill(ci, all, UiKit.SHEET2); UiKit.rays(ci, all, MID, UiKit.SHEET, 13, 0.2 + minf(t, 24) * 0.004); UiParts.burst(ci, MID, 420.0, c, t)
	UiKit.fill(ci, UiParts.p2([-600, 972, 2520, 930, 2520, 1480, -600, 1480]), UiKit.SHEET2); UiKit.fill(ci, UiParts.p2([-600, 966, 2520, 924, 2520, 936, -600, 978]), UiKit.shade(c, 0.30))
func _word(ci: CanvasItem) -> void:
	var w := _winner(); var name_: String = Roster.find(w.id).name; var s := "%s WINS" % name_ if win >= 0 else "A DRAW"; var tag := ("CPU" if w.cpu > 0 else "P%d" % (win + 1)) if win >= 0 else "NOBODY"
	var tw := UiKit.width(tag, 46.0) + 76.0; UiKit.enamel(ci, UiKit.plate(Rect2(HEAD, 50, tw, 80), [0, 0, 0, 0], true, true), _color(), {"edge": 8.0, "lit": false}); UiKit.text(ci, tag, Vector2(HEAD + tw * 0.5, 113), 46.0, UiKit.INK, {"align": 0.5})
	var sec := time / 60; UiKit.text(ci, "%s%d:%02d" % ["SUDDEN DEATH AFTER " if sudden else "IN ", sec / 60, sec % 60], Vector2(HEAD + tw + 34.0, 108), 34.0, UiKit.PAPER)
	var cap := minf(196.0, 1040.0 / UiKit.width(s, 1.0)); UiKit.text(ci, s, Vector2(56, 184 + cap), cap, UiKit.PAPER, {"back": UiKit.INK, "back_w": 14.0, "drop": Vector2(7, 12)})
func _table(ci: CanvasItem) -> void:
	for h: Array in HEADS: UiKit.text(ci, h[0], Vector2(h[1], TOP - 14.0), UiParts.SMALL, UiKit.PAPER, {"align": 0.5, "small": true})
	var y := TOP; var hh := minf(118.0, HIGH / rows.size())
	for i in rows.size():
		var r: Dictionary = rows[i]; var c := UiKit.player(r.index, r.cpu > 0); var first: bool = r.index == win; var b := Rect2(64.0, y, 1010.0, hh - 9.0); var p := UiKit.plate(b, [0, 0, 0, 0], true, true); var cap := 38.0 if hh > 70.0 else 32.0
		UiKit.enamel(ci, p, UiKit.PAPER if first else UiKit.GLASS, {"edge": 4.0, "edge_col": UiKit.INK if first else UiKit.RIM, "lit": false}); var ink := UiKit.INK if first else UiKit.PAPER; var by := b.get_center().y + cap * 0.5
		var slot := Rect2(b.position.x, b.position.y, 232, b.size.y); UiKit.fill(ci, UiKit.plate(slot, [0, 0, 0, 0], true, true), c); UiParts.bust(ci, r.id, r.palette, UiKit.plate(slot, [0, 0, 0, 0], true, true), Rect2(slot.position.x + 98, slot.position.y, 134, slot.size.y), "_s_happy" if first else "_s")
		UiKit.text(ci, "CPU" if r.cpu > 0 else "P%d" % (r.index + 1), Vector2(b.position.x + 62, b.get_center().y + 16.0), UiParts.SMALL, UiKit.INK, {"align": 0.5, "small": true})
		UiKit.text(ci, Roster.find(r.id).name, Vector2(b.position.x + 252, by), cap, ink, {"max_w": 190.0})
		var v := [str(r.stats.kos), str(r.stats.falls), str(roundi(r.stats.dealt)), str(roundi(r.stats.taken))]
		for k in 4: UiKit.text(ci, v[k], Vector2(HEADS[k][1], by), cap, ink, {"align": 0.5})
		y += hh
func _menu(ci: CanvasItem) -> void:
	for i in 3: var r := _rect(i); UiParts.label(ci, r, ITEMS[i], 88.0 if i == 0 else 40.0, UiParts.plate(ci, r, i == sel))

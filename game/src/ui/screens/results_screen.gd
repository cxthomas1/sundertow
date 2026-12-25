extends UiScreen
## Who won, a few true numbers, and straight back into the next fight: REMATCH is chosen already and works after a sixth of a second.
const ITEMS := ["REMATCH", "FIGHTER SELECT", "MAIN MENU"]
const LOCK := 10                         # frames before the first press counts, so that the last attack does not choose
const HEADS := [["KOS", 508.0], ["FALLS", 634.0], ["DEALT", 782.0], ["TAKEN", 934.0]]
var win := -1; var rows: Array = []; var time := 0; var sel := 0; var sudden := false
var field: HudPart; var word: HudPart; var table: HudPart; var menu: HudPart

func _open(a: Dictionary) -> void:
	app.end_match(); app.set_place(false); win = a.winner; rows = a.rows; time = a.time; sudden = a.get("sudden", false)
	rows.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.index == win if (x.index == win) != (y.index == win) else (x.stocks > y.stocks if x.stocks != y.stocks else x.ko_frame > y.ko_frame))
	var w := _winner(); app.hero.clear(); app.hero.visible = true; app.hero.position = app.hero.area.position; var h := app.hero.add(w.id, w.palette); h.play("win", 0.0); h.aura = 1.1
	app.hero.look({"at": [-0.78, 0.84, 0], "dist": 4.3, "fov": 24.0, "yaw": 20.0, "pitch": -9.0, "roll": -4.0}); app.hero.look({"at": [-0.86, 0.90, 0], "dist": 4.5, "yaw": 14.0, "pitch": -5.0, "roll": -3.0}, 40)
	field = layer(_field, true); word = layer(_word, true); table = layer(_table); menu = layer(_menu); _tick(); _zones()
func _winner() -> Dictionary: return rows.filter(func(r: Dictionary) -> bool: return r.index == win)[0] if win >= 0 else rows[0]
func _color() -> Color: return UiKit.player(win, _winner().cpu > 0) if win >= 0 else UiKit.CPU
func close() -> void: super(); app.hero.clear(); app.hero.add(Roster.fighters()[0].id, 0); app.hero.visible = false
func _tick() -> void:
	word.position.x = UiKit.away(t - 2, 7) * -1500.0; table.position.x = UiKit.away(t - 5, 7) * -1300.0
	if t == 9: sound("lock")
	if t == 60 * 7: app.audio.play_music("results", 1.5)

func _rect(i: int) -> Rect2: return Rect2(76, 700, 800, 140) if i == 0 else Rect2(44 + (i - 1) * 452, 864, 436, 92)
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

func _field(ci: CanvasItem) -> void:
	var c := _color(); var all := UiParts.p2([-10, -10, 1930, -10, 1930, 1090, -10, 1090]); UiKit.fill(ci, all, c); UiKit.rays(ci, all, Vector2(1480, 620), UiKit.shade(c, 0.12), 11, 0.2)
	UiKit.fill(ci, UiParts.p2([-10, 960, 1930, 960, 1930, 1090, -10, 1090]), UiKit.shade(c, 0.36))
	UiParts.paper(ci, UiParts.p2([-40, -20, 1250, -20, 920, 1100, -40, 1100]), 12.0)
func _word(ci: CanvasItem) -> void:
	var w := _winner(); var name_: String = Roster.find(w.id).name; var s := "%s WINS" % name_ if win >= 0 else "A DRAW"; var tag := ("CPU" if w.cpu > 0 else "P%d" % (win + 1)) if win >= 0 else "NOBODY"
	var tw := UiKit.width(tag, 46.0) + 76.0; UiKit.enamel(ci, UiKit.plate(Rect2(60, 34, tw, 76), [0, 0, 0, 0], true, true), _color(), {"edge": 8.0, "lit": false}); UiKit.text(ci, tag, Vector2(60 + tw * 0.5, 95), 46.0, UiKit.INK, {"align": 0.5})
	var cap := minf(186.0, 1075.0 / UiKit.width(s, 1.0)); UiKit.text(ci, s, Vector2(66, 142 + cap), cap, UiKit.PAPER, {"back": UiKit.INK, "back_w": 14.0, "drop": Vector2(7, 12)})
func _table(ci: CanvasItem) -> void:
	var sec := time / 60; UiKit.text(ci, "TIME %d:%02d" % [sec / 60, sec % 60], Vector2(84, 408), 28.0, UiKit.INK)
	for h: Array in HEADS: UiKit.text(ci, h[0], Vector2(h[1], 408), 28.0, UiKit.INK, {"align": 0.5, "small": true})
	var y := 424.0; var hh := minf(112.0, 252.0 / rows.size())
	for i in rows.size():
		var r: Dictionary = rows[i]; var c := UiKit.player(r.index, r.cpu > 0); var first: bool = r.index == win; var x0 := 84.0; var w := 936.0; var p := UiKit.plate(Rect2(x0, y, w, hh - 8.0), [0, 0, 0, 0], true, true)
		UiKit.enamel(ci, p, UiKit.INK if first else UiKit.PAPER, {"edge": 5.0, "lit": false}); var ink := UiKit.PAPER if first else UiKit.INK; var by := y + (hh - 8.0) * 0.5 + 16.0
		UiKit.fill(ci, UiKit.plate(Rect2(x0, y, 140, hh - 8.0), [0, 0, 0, 0], true, true), c); UiKit.text(ci, "CPU" if r.cpu > 0 else "P%d" % (r.index + 1), Vector2(x0 + 72, by), 32.0, UiKit.INK, {"align": 0.5})
		var tx := UiKit.portrait(r.id, r.palette, "_s_happy" if first else "_s")
		if tx != null: var s := maxf(84.0, hh); var clip := UiKit.plate(Rect2(x0 + 148, y + 2, 92, hh - 12.0), [0, 0, 0, 0], true, true); ci.draw_colored_polygon(clip, Color.WHITE, _uv(clip, Rect2(x0 + 148 + 46 - s * 1.02, y - s * 0.5, s * 1.55, s * 1.55)), tx)
		UiKit.text(ci, Roster.find(r.id).name, Vector2(x0 + 264, by), 32.0, ink, {"max_w": 120.0})
		var v := [str(r.stats.kos), str(r.stats.falls), str(roundi(r.stats.dealt)), str(roundi(r.stats.taken))]
		for k in 4: UiKit.text(ci, v[k], Vector2(HEADS[k][1], by), 32.0, ink, {"align": 0.5})
		y += hh
static func _uv(p: PackedVector2Array, r: Rect2) -> PackedVector2Array:
	var o := PackedVector2Array(); for q in p: o.append((q - r.position) / r.size)
	return o
func _menu(ci: CanvasItem) -> void:
	for i in 3:
		var r := _rect(i); var on := i == sel; UiKit.enamel(ci, UiKit.plate(r, [0, 0, 0, 0], true, true), UiKit.TOMATO if on else UiKit.PAPER, {"edge": 9.0 if on else 6.0, "lit": false}); var cap := 78.0 if i == 0 else 36.0
		UiKit.text(ci, ITEMS[i], Vector2(r.get_center().x, r.get_center().y + cap * 0.5), cap, UiKit.PAPER if on else UiKit.INK, {"align": 0.5, "max_w": r.size.x - 70.0})
	UiParts.prompts(ci, Vector2(60, 1022), [[app.icon("ok"), "CHOOSE"], [app.icon("back"), "FIGHTER SELECT"]], UiKit.INK)

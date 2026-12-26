extends UiScreen
## Options, on three sheets. Every change is heard or seen at once and saved at once. The place on the right is the test bench: it shakes, flashes and shows the instrument at the chosen size. From the pause the match itself is the bench.
const TABS := ["SOUND", "PICTURE", "PLAY"]
## [setting, words, kind, names of the places]. kind: gauge (0 to 100), switch, pick (one of a few values)
const ALL := [
	[["music", "MUSIC", "gauge"], ["effects", "EFFECTS", "gauge"], ["voice", "ANNOUNCER", "gauge"]],
	[["hud_size", "HUD SIZE", "pick", ["S", "M", "L"]], ["shake", "SCREEN SHAKE", "gauge"], ["fewer_flashes", "FEWER FLASHES", "switch"], ["tags", "NAME TAGS", "switch"], ["full_screen", "FULL SCREEN", "switch"]],
	[["touch_heavy", "HEAVY ATTACK", "pick", ["SWIPE", "BUTTON"]], ["dir_attack", "DIRECTION + ATTACK", "pick", ["BY FEEL", "TILT", "HEAVY"]], ["tap_jump", "PUSH UP TO JUMP", "switch"], ["dead_zone", "STICK DEAD ZONE", "pick", ["S", "M", "L"]], ["vibration", "VIBRATION", "switch"]]]
const HINTS := {"touch_heavy": ["Swipe on ATTACK for a heavy, hold to charge it.", "HEAVY has a button of its own again."], "dir_attack": ["A quick push is a heavy attack, a light one a tilt.", "Always the quick, light attack. Heavies have their own button.", "Every full push is a heavy attack, a light one a tilt."], "dead_zone": ["The stick answers at once.", "The stick needs a small push.", "For an old stick that drifts by itself, or a thumb that rests on the glass."]}
const Y0 := 321.0; const VX := 520.0; const VW := 560.0
const VIEW := {"at": [-0.98, 0.72, 0], "dist": 6.2, "fov": 24.0, "yaw": 14.0, "pitch": -4.0, "roll": 0.0}
static var last_tab := 0
var tab := 0; var sel := 0; var rows: Array = []; var sheet: HudPart; var list: HudPart; var bench := Node2D.new(); var block: HudBlock = null; var tag: HudMarks = null; var flash: HudPart
var shake := 0.0; var flash_f := 99; var from_match := false

func _open(_a: Dictionary) -> void:
	leave = 8; from_match = app.match_scene != null; sheet = layer(_sheet, not from_match); add_child(bench); flash = layer(_flash); list = layer(_list)
	if not from_match:
		app.hero.look(VIEW, 10); app.hero.actors[0].play("idle"); app.backdrop.look(Vector2(-64, 40), 190.0)
		var f := SimFighter.new(); f.id = Roster.folder(app.hero.actors[0].id); f.data = FighterData.get_for(f.id); f.percent = 87.0; f.meter = 60.0; f.stocks = 3; block = HudBlock.new(); tag = HudMarks.new(); bench.add_child(block); bench.add_child(tag); block.setup(f); tag.setup(f, UiKit.player(0), "P1"); block.redraw(); _bench()
	_tab_to(last_tab, false); _tick()

func _tick() -> void:
	var k := UiKit.away(t, 9) * -1900.0
	if out >= 0: k = -pow(out / 8.0, 1.6) * 1900.0
	sheet.position.x = k; list.position.x = k; bench.modulate.a = clampf((t - 6) / 6.0, 0.0, 1.0) if out < 0 else 0.0
	if t == 9: sound("lock")
	flash_f += 1; flash.visible = flash_f < 5
	if from_match: return
	shake *= 0.86; var s := Vector2(sin(t * 2.1), cos(t * 1.7)) * shake * 26.0; app.hero.position = app.hero.area.position + s; bench.position = s * 0.5
	block.tick(); tag.pin.visible = app.settings.v.tags; tag.pointer.visible = false; tag.pin.position = app.hero.on_screen(Vector3(0.02, 1.62, 0)) + s
func _bench() -> void:
	var k: float = app.settings.v.hud_size * 0.80; block.scale = Vector2(k, k); block.px = UiKit.pixel / k; block.position = Vector2(1888.0 - HudBlock.WIDTH * k, 1036.0); block.redraw()

func _hint(r: Array) -> String:
	if r[0] == "dir_attack" and _place_now(r) == 1 and DeviceInput.touch != null and DeviceInput.touch_swipe: return "Always the quick, light attack. A heavy is a swipe."
	return HINTS[r[0]][_place_now(r)]
func _tab_rect(i: int) -> Rect2: return Rect2(28.0 + i * (360.0 + GAP), 175, 360, TAP)
func _row_y(i: int) -> float: return Y0 + i * (TAP + GAP)
func _value(i: int) -> Rect2: return Rect2(VX, _row_y(i), VW, TAP)
func _places(r: Array) -> Array: return ["OFF", "ON"] if r[2] == "switch" else r[3]
func _place(i: int, k: int) -> Rect2: var n := _places(rows[i]).size(); var w := (VW - GAP * (n - 1)) / n; return Rect2(VX + k * (w + GAP), _row_y(i), w, TAP)
func _tab_to(i: int, noisy := true) -> void:
	tab = i; last_tab = i; sel = 0 if sel >= 0 else -1
	rows = ALL[i].filter(func(r: Array) -> bool: return (r[0] != "vibration" or Rumble.possible()) and (r[0] != "full_screen" or DeviceInput.touch == null) and (r[0] != "touch_heavy" or DeviceInput.touch != null))
	zones = []; for k in TABS.size(): zones.append([_tab_rect(k), ["tab", k]])
	for k in rows.size():
		if rows[k][2] == "gauge": var e := UiParts.ends(_value(k)); zones.append([e[0], ["step", k, -1]]); zones.append([e[1], ["step", k, 1]]); zones.append([_gauge(k).grow_individual(-GAP, 46, -GAP, 26), ["gauge", k]])
		else: for q in _places(rows[k]).size(): zones.append([_place(k, q), ["place", k, q]])
	if noisy: sound("slide")
	redraw()
func press(e: Dictionary) -> bool:
	match e.act: # sel -1 = the cursor is on the tabs
		"up": _to(sel - 1 if sel >= 0 else rows.size() - 1)
		"down": _to(sel + 1 if sel < rows.size() - 1 else -1)
		"left", "right", "ok":
			var d := -1 if e.act == "left" else 1
			if sel < 0: _tab_to(step(tab, d, TABS.size()))
			else: change(d, e.act == "ok")
		"next": _tab_to(step(tab, 1, TABS.size()))
		"prev": _tab_to(step(tab, -1, TABS.size()))
		"back", "start": sound("back"); app.pop()
		_: return false
	return true
func _to(i: int) -> void:
	if i == sel: return
	sel = i; sound("move"); redraw()
func hover(id: Variant, _p: Vector2) -> void: if id[0] != "tab" and id[1] != sel: _to(id[1])
func click(id: Variant, p: Vector2) -> void:
	if id == null: return
	match id[0]:
		"tab": _tab_to(id[1])
		"step": change(id[2], false)
		"gauge": drag(id, p)
		"place": _store(rows[id[1]][0], _place_value(rows[id[1]], id[2]))
func drag(id: Variant, p: Vector2) -> void:
	if id[0] != "gauge": return
	var g := _gauge(id[1]); var x := snappedf(clampf((p.x - g.position.x - g.size.y * 0.15) / (g.size.x - g.size.y * 0.3), 0.0, 1.0), 0.1)
	if not is_equal_approx(x, app.settings.v[rows[id[1]][0]]): _store(rows[id[1]][0], x)
func wheel(n: int) -> void: if sel >= 0: change(-n, false)
func _place_value(r: Array, k: int) -> Variant: return k == 1 if r[2] == "switch" else (GameSettings.RULES[r[0]][4][k] if GameSettings.RULES[r[0]][1] == "step" else k)
func _place_now(r: Array) -> int:
	for k in _places(r).size(): if _place_value(r, k) == app.settings.v[r[0]]: return k
	return 0
## around: past the end it starts again, for the one-button way.
func change(d: int, around: bool) -> void:
	var r: Array = rows[sel]
	if r[2] == "gauge":
		var n: float = snappedf(app.settings.v[r[0]] + d * 0.1, 0.1); _store(r[0], 0.0 if around and n > 1.01 else n); return
	var n := _places(r).size(); var k := _place_now(r) + d; _store(r[0], _place_value(r, posmod(k, n) if around or r[2] == "switch" else clampi(k, 0, n - 1)))
func _store(k: String, x: Variant) -> void:
	var was: Variant = app.settings.v[k]; app.settings.put(k, x); var now: Variant = app.settings.v[k]
	if was == now: sound("error"); return
	app.settings.apply(app.audio); list.queue_redraw()
	if from_match: app.refresh_match()
	match k:
		"voice": app.audio.play("call_ready")
		"shake": shake = float(now); sound("move")
		"fewer_flashes": flash_f = 99 if now else 0; sound("confirm")
		"vibration": Rumble.play(app.dev, 0.7, 120); sound("confirm")
		"hud_size":
			if not from_match: _bench()
			sound("move")
		_: sound("confirm" if now is bool else "move")

func _gauge(i: int) -> Rect2: return Rect2(VX + TAP + 4.0, _row_y(i) + 46.0, VW - 2.0 * TAP - 8.0, 51.0)
func _sheet(ci: CanvasItem) -> void:
	UiParts.page(ci, UiParts.p2([-1200, -400, 1540, -400, 1010, 1480, -1200, 1480]))
func _flash(ci: CanvasItem) -> void: UiKit.fill(ci, UiParts.all(), Color(1, 1, 1, 0.75))
func _list(ci: CanvasItem) -> void:
	UiKit.text(ci, "OPTIONS", Vector2(HEAD, 130), 84.0, UiKit.PAPER)
	for i in TABS.size(): var r := _tab_rect(i); UiParts.label(ci, r, TABS[i], 42.0, UiParts.plate(ci, r, i == tab, UiKit.PICK, sel < 0 and i == tab))
	for i in rows.size():
		var q: Array = rows[i]; var v: Variant = app.settings.v[q[0]]; var y := _row_y(i); var on := i == sel; var name_ := Rect2(28, y, VX - 28 - 16, TAP)
		if on: UiKit.fill(ci, UiKit.plate(name_, [0, 0, 0, 0], true, true), UiKit.PICK)
		var two: bool = UiKit.width(q[1], 38.0) > name_.size.x - 70.0; var cut: int = String(q[1]).rfind(" "); var words: Array = [String(q[1]).substr(0, cut), String(q[1]).substr(cut + 1)] if two and cut > 0 else [q[1]]
		for k in words.size(): UiKit.text(ci, words[k], Vector2(name_.position.x + 48.0 - k * 14.0, name_.get_center().y + 19.0 + (k - (words.size() - 1) * 0.5) * 50.0), 38.0, UiKit.INK if on else UiKit.PAPER)
		if q[2] == "gauge":
			UiParts.gauge(ci, _gauge(i), float(v), UiKit.PICK, 10); UiKit.text(ci, "%d" % roundi(float(v) * 100.0), Vector2(_gauge(i).get_center().x, y + 34.0), UiParts.SMALL, UiKit.PAPER, {"align": 0.5, "small": true})
			for s in 2: var e: Rect2 = UiParts.ends(_value(i))[s]; var full: bool = (float(v) <= 0.0) if s == 0 else (float(v) >= 1.0); UiKit.enamel(ci, UiKit.plate(e.grow(-10.0), [14, 14, 14, 14]), UiKit.GLASS, {"edge": 3.0, "edge_col": UiKit.TRACE if full else UiKit.RIM, "lit": false}); var ink := UiKit.PAPER if not full else UiKit.RIM; UiParts.stroke(ci, e.get_center() - Vector2(20, 0), e.get_center() + Vector2(20, 0), 9.0, ink); if s == 1: UiParts.stroke(ci, e.get_center() - Vector2(0, 20), e.get_center() + Vector2(0, 20), 9.0, ink)
		else: for k in _places(q).size(): var r := _place(i, k); UiParts.label(ci, r, _places(q)[k], 40.0 if q[2] == "switch" or String(q[3][k]).length() < 3 else 32.0, UiParts.plate(ci, r, k == _place_now(q), UiKit.PAPER), 27.0)
	if sel >= 0 and HINTS.has(rows[sel][0]): # below the last row, or, when five rows fill the sheet, in two lines beside the head
		if rows.size() < 5: UiKit.body(ci, _hint(rows[sel]), Vector2(40, _row_y(rows.size()) + 34.0), 34, UiKit.PAPER, "SemiBold")
		else: ci.draw_multiline_string(UiKit.body_font("SemiBold"), Vector2(764, 78), _hint(rows[sel]), HORIZONTAL_ALIGNMENT_LEFT, 372.0, 31, 3, UiKit.PAPER)

extends UiScreen
## Options. Every change is heard or seen at once and saved at once. The place on the right is the test bench: it shakes, flashes and shows the instrument at the chosen size.
const ROWS := [["music", "MUSIC"], ["effects", "EFFECTS"], ["voice", "ANNOUNCER"], ["shake", "SCREEN SHAKE"], ["fewer_flashes", "FEWER FLASHES"], ["hud_size", "HUD SIZE"], ["tags", "NAME TAGS"], ["full_screen", "FULL SCREEN"]]
const Y0 := 196.0; const STEP := 96.0
const VIEW := {"at": [-0.86, 0.72, 0], "dist": 6.2, "fov": 24.0, "yaw": 14.0, "pitch": -4.0, "roll": 0.0}
var sel := 0; var sheet: HudPart; var rows: HudPart; var bench := Node2D.new(); var block := HudBlock.new(); var tag := HudMarks.new(); var flash: HudPart
var shake := 0.0; var flash_f := 99; var _was := {}

func _open(_a: Dictionary) -> void:
	leave = 8; sheet = layer(_sheet, true); add_child(bench); flash = layer(_flash); rows = layer(_rows); app.hero.look(VIEW, 10); app.hero.actors[0].play("idle"); app.backdrop.look(Vector2(-64, 40), 190.0); _was = app.settings.v.duplicate()
	var f := SimFighter.new(); f.id = app.hero.actors[0].id; f.percent = 87.0; f.meter = 60.0; f.stocks = 3; bench.add_child(block); bench.add_child(tag); block.setup(f); tag.setup(f, UiKit.player(0), "P1"); block.name_text = String(Roster.find(f.id).name); block.redraw(); _bench(); _tick()
	for i in ROWS.size(): zones.append([Rect2(40, Y0 + i * STEP, 1080, STEP - 4.0), i])

func _tick() -> void:
	var k := UiKit.away(t, 9) * -1700.0
	if out >= 0: k = -pow(out / 8.0, 1.6) * 1700.0
	sheet.position.x = k; rows.position.x = k; bench.modulate.a = clampf((t - 6) / 6.0, 0.0, 1.0) if out < 0 else 0.0
	if t == 9: sound("lock")
	shake *= 0.86; var s := Vector2(sin(t * 2.1), cos(t * 1.7)) * shake * 26.0; app.hero.position = app.hero.area.position + s; bench.position = s * 0.5
	flash_f += 1; flash.visible = flash_f < 5
	block.tick(); tag.pin.visible = app.settings.v.tags; tag.pointer.visible = false; tag.pin.position = app.hero.on_screen(Vector3(0.02, 1.62, 0)) + s

func _bench() -> void:
	var k: float = app.settings.v.hud_size * 0.86; block.scale = Vector2(k, k); block.px = UiKit.pixel / k; block.position = Vector2(1868.0 - HudBlock.WIDTH * k, 1036.0); block.redraw()

func press(e: Dictionary) -> bool:
	match e.act:
		"up": _to(step(sel, -1, ROWS.size()))
		"down": _to(step(sel, 1, ROWS.size()))
		"left": change(-1, false)
		"right": change(1, false)
		"ok": change(1, true)
		"back", "start": sound("back"); app.pop()
		_: return false
	return true
func _to(i: int) -> void: sel = i; sound("move"); rows.queue_redraw()
func hover(id: Variant, _p: Vector2) -> void: if id != sel: _to(id)
func click(id: Variant, p: Vector2) -> void:
	if id == null: return
	var k: String = ROWS[id][0]; var r := _value(id)
	if GameSettings.RULES[k][1] == "num" and p.x > r.position.x - 10.0: _store(k, snappedf(lerpf(GameSettings.RULES[k][2], GameSettings.RULES[k][3], clampf((p.x - r.position.x) / r.size.x, 0.0, 1.0)), 0.1))
	else: change(1, true)
func wheel(n: int) -> void: change(-n, false)
## around: past the end it starts again, for the one-button way.
func change(d: int, around: bool) -> void:
	var k: String = ROWS[sel][0]; var r: Array = GameSettings.RULES[k]; var v: Variant = app.settings.v[k]
	if r[1] == "flag": _store(k, not v); return
	var n: float = snappedf(v + d * 0.1, 0.1)
	if around and n > r[3] + 0.01: n = r[2]
	_store(k, n)
func _store(k: String, x: Variant) -> void:
	var was: Variant = app.settings.v[k]; app.settings.put(k, x); var now: Variant = app.settings.v[k]
	if was == now: sound("error"); return
	app.settings.apply(app.audio); rows.queue_redraw()
	match k:
		"voice": app.audio.play("call_ready")
		"shake": shake = float(now) ; sound("move")
		"fewer_flashes": flash_f = 99 if now else 0; sound("confirm")
		"hud_size": _bench(); sound("move")
		_: sound("confirm" if now is bool else "move")

func _value(i: int) -> Rect2: return Rect2(606, Y0 + i * STEP + 22.0, 330, 46)
func _sheet(ci: CanvasItem) -> void:
	UiParts.paper(ci, UiParts.p2([-40, -20, 1330, -20, 1000, 1100, -40, 1100]), 11.0)
func _flash(ci: CanvasItem) -> void: UiKit.fill(ci, UiParts.p2([-10, -10, 1930, -10, 1930, 1090, -10, 1090]), Color(1, 1, 1, 0.75))
func _rows(ci: CanvasItem) -> void:
	UiKit.text(ci, "OPTIONS", Vector2(80, 144), 92.0, UiKit.INK)
	for i in ROWS.size():
		var k: String = ROWS[i][0]; var v: Variant = app.settings.v[k]; var on := i == sel; var y := Y0 + i * STEP; var r := _value(i)
		if on: UiParts.pick(ci, Rect2(48, y + 2, 1064, STEP - 12.0), UiKit.BRASS)
		UiKit.text(ci, ROWS[i][1], Vector2(94, y + 64), 38.0, UiKit.INK)
		if v is bool:
			for q in 2: # a switch with two places
				var b := Rect2(r.position.x + q * 158.0, y + 14.0, 150, 60); var is_: bool = v == (q == 1); UiKit.enamel(ci, UiKit.plate(b, [0, 0, 0, 0], true, true), UiKit.INK if is_ else UiKit.PAPER2, {"edge": 5.0 if is_ else 0.0, "lit": false}); UiKit.text(ci, ["OFF", "ON"][q], Vector2(b.get_center().x, y + 60), 32.0, UiKit.PAPER if is_ else Color(UiKit.INK, 0.55), {"align": 0.5})
		else:
			var a: float = GameSettings.RULES[k][2]; var z: float = GameSettings.RULES[k][3]; UiParts.gauge(ci, r, (float(v) - a) / (z - a), UiKit.TOMATO, 5 if k == "hud_size" else 10); UiKit.text(ci, "%d" % roundi(float(v) * 100.0), Vector2(1068, y + 62), 34.0, UiKit.INK, {"align": 1.0})
	UiParts.prompts(ci, Vector2(80, 1018), [[app.icon("left") + app.icon("right"), "CHANGE"], [app.icon("back"), "BACK"]], UiKit.INK)

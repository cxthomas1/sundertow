extends UiScreen
## The real buttons of every device, drawn from the maps the match uses, and the place to change them. One page per half of the keyboard and per gamepad.
## Same colour on the drawing and in the list = same action.
const NAMES := {"left": "LEFT", "right": "RIGHT", "up": "UP", "down": "DOWN", "attack": "ATTACK", "special": "SPECIAL", "jump": "JUMP", "shield": "SHIELD", "grab": "GRAB", "taunt": "TAUNT", "heavy": "HEAVY ATTACK", "soft": "WALK"}
const COLORS := {"left": "#FBF2DE", "right": "#FBF2DE", "up": "#FBF2DE", "down": "#FBF2DE", "attack": "#FF5A4E", "special": "#4FA3FF", "jump": "#FFC928", "shield": "#4CCB86", "grab": "#FF9A3C", "taunt": "#F58CB4", "heavy": "#C2142B", "soft": "#B9B2CC", "fixed": "#FBF2DE"}
const COBALT := Color("#2B4FD0")
# a keyboard: rows of [physical key, width in keys]; 0 = gap
const BOARD := [
	[[KEY_ESCAPE, 1.0], [0, 1.0], [KEY_F1, 1.0], [KEY_F2, 1.0], [KEY_F3, 1.0], [KEY_F4, 1.0], [0, 0.5], [KEY_F5, 1.0], [KEY_F6, 1.0], [KEY_F7, 1.0], [KEY_F8, 1.0], [0, 0.5], [KEY_F9, 1.0], [KEY_F10, 1.0], [KEY_F11, 1.0], [KEY_F12, 1.0]],
	[[KEY_QUOTELEFT, 1.0], [KEY_1, 1.0], [KEY_2, 1.0], [KEY_3, 1.0], [KEY_4, 1.0], [KEY_5, 1.0], [KEY_6, 1.0], [KEY_7, 1.0], [KEY_8, 1.0], [KEY_9, 1.0], [KEY_0, 1.0], [KEY_MINUS, 1.0], [KEY_EQUAL, 1.0], [KEY_BACKSPACE, 2.0], [0, 0.4], [KEY_INSERT, 1.0], [KEY_HOME, 1.0], [KEY_PAGEUP, 1.0], [0, 0.4], [KEY_NUMLOCK, 1.0], [KEY_KP_DIVIDE, 1.0], [KEY_KP_MULTIPLY, 1.0], [KEY_KP_SUBTRACT, 1.0]],
	[[KEY_TAB, 1.5], [KEY_Q, 1.0], [KEY_W, 1.0], [KEY_E, 1.0], [KEY_R, 1.0], [KEY_T, 1.0], [KEY_Y, 1.0], [KEY_U, 1.0], [KEY_I, 1.0], [KEY_O, 1.0], [KEY_P, 1.0], [KEY_BRACKETLEFT, 1.0], [KEY_BRACKETRIGHT, 1.0], [KEY_BACKSLASH, 1.5], [0, 0.4], [KEY_DELETE, 1.0], [KEY_END, 1.0], [KEY_PAGEDOWN, 1.0], [0, 0.4], [KEY_KP_7, 1.0], [KEY_KP_8, 1.0], [KEY_KP_9, 1.0], [KEY_KP_ADD, 1.0]],
	[[KEY_CAPSLOCK, 1.75], [KEY_A, 1.0], [KEY_S, 1.0], [KEY_D, 1.0], [KEY_F, 1.0], [KEY_G, 1.0], [KEY_H, 1.0], [KEY_J, 1.0], [KEY_K, 1.0], [KEY_L, 1.0], [KEY_SEMICOLON, 1.0], [KEY_APOSTROPHE, 1.0], [KEY_ENTER, 2.25], [0, 3.8], [KEY_KP_4, 1.0], [KEY_KP_5, 1.0], [KEY_KP_6, 1.0]],
	[[KEY_SHIFT, 2.25], [KEY_Z, 1.0], [KEY_X, 1.0], [KEY_C, 1.0], [KEY_V, 1.0], [KEY_B, 1.0], [KEY_N, 1.0], [KEY_M, 1.0], [KEY_COMMA, 1.0], [KEY_PERIOD, 1.0], [KEY_SLASH, 1.0], [-1, 2.75], [0, 1.4], [KEY_UP, 1.0], [0, 1.4], [KEY_KP_1, 1.0], [KEY_KP_2, 1.0], [KEY_KP_3, 1.0], [KEY_KP_ENTER, 1.0]],
	[[KEY_CTRL, 1.4], [-1, 1.2], [KEY_ALT, 1.4], [KEY_SPACE, 6.2], [-1, 1.6], [-1, 1.6], [-1, 1.6], [0, 0.4], [KEY_LEFT, 1.0], [KEY_DOWN, 1.0], [KEY_RIGHT, 1.0], [0, 0.4], [KEY_KP_0, 2.0], [KEY_KP_PERIOD, 1.0]]]
const COLS := 4
const GX := 72.0; const GY := 652.0; const GW := 448.0; const GH := 84.0

var tabs: Array = []; var tab := 0; var sel := 0; var wait := false; var msg := ""; var from_match := false
var page: HudPart; var draw_: HudPart; var grid: HudPart

func _open(a: Dictionary) -> void:
	from_match = app.match_scene != null; leave = 8; tabs = ["kb1", "kb2"]; var pads := Input.get_connected_joypads().slice(0, 4).map(func(p: int) -> String: return "pad%d" % p); tabs += pads if not pads.is_empty() else ["pad0"]
	var d: String = a.get("dev", app.dev); d = app.half if d in ["kb", "mouse"] else d; tab = maxi(0, tabs.find(d)); page = layer(_page); draw_ = layer(_draw_device); grid = layer(_grid); _tick(); _zones()
func _tick() -> void:
	var k := UiKit.away(t, 9) * -2300.0
	if out >= 0: k = -pow(out / 8.0, 1.6) * 2300.0
	for p: HudPart in [page, draw_, grid]: p.position.x = k
	if t == 9: sound("lock")
	if wait and t % 12 == 0: grid.queue_redraw()

func device() -> String: return tabs[tab]
func actions() -> Array: return DeviceInput.actions_of(device())
func cells() -> int: return actions().size() + 1                 # the last one: standard buttons
func _tab_rect(i: int) -> Rect2: var w := 1180.0 / tabs.size(); return Rect2(692 + i * w, 44, w - 14.0, 84)
func _cell(i: int) -> Rect2:
	if i == actions().size(): return Rect2(GX, GY + 3 * GH + 14.0, 560, 72)
	return Rect2(GX + (i % COLS) * GW, GY + (i / COLS) * GH + (46.0 if device().begins_with("pad") else 0.0), GW - 14.0, GH - 8.0)
func _zones() -> void:
	zones = []
	for i in tabs.size(): zones.append([_tab_rect(i), ["tab", i]])
	for i in cells(): zones.append([_cell(i), ["cell", i]])

func press(e: Dictionary) -> bool:
	if wait: return true
	var n := actions().size()
	match e.act:
		"left": _to(sel - 1 if sel % COLS > 0 and sel < n else sel)
		"right": _to(mini(sel + 1, n - 1) if sel < n and sel % COLS < COLS - 1 else sel)
		"up": _to((n - 1) / COLS * COLS if sel == n else (sel - COLS if sel >= COLS else sel))
		"down": _to(sel + COLS if sel + COLS < n else n)
		"ok": _do()
		"next": _tab_to(step(tab, 1, tabs.size()))
		"prev": _tab_to(step(tab, -1, tabs.size()))
		"back", "start": sound("back"); app.pop()
		_: return false
	return true
func _to(i: int) -> void:
	if i == sel: return
	sel = i; msg = ""; sound("move"); redraw()
func _tab_to(i: int) -> void: tab = i; sel = mini(sel, cells() - 1); msg = ""; sound("slide"); redraw(); _zones()
func hover(id: Variant, _p: Vector2) -> void: if id[0] == "cell" and not wait: _to(id[1])
func click(id: Variant, _p: Vector2) -> void:
	if wait: wait = false; redraw(); return
	if id == null: return
	if id[0] == "tab": _tab_to(id[1])
	else: _do()
func _do() -> void:
	if sel == actions().size(): app.settings.reset_map(device()); msg = "STANDARD BUTTONS ARE BACK"; sound("confirm")
	else: wait = true; msg = ""; sound("confirm")
	redraw()

## While waiting, the next button of this device is taken. Esc and Start give up.
func raw(e: InputEvent) -> bool:
	if not wait: return false
	var d := device(); var c := DeviceInput.code_of(e)
	if e is InputEventKey:
		if not e.pressed or e.echo: return true
		if c == KEY_ESCAPE: _stop("NOTHING CHANGED"); return true
		if d.begins_with("pad"): return true
	elif d.begins_with("pad") and (e is InputEventJoypadButton or e is InputEventJoypadMotion):
		if c < 0 or not (e is InputEventJoypadMotion or e.pressed) or "pad%d" % e.device != d: return true
		if c == JOY_BUTTON_START: _stop("NOTHING CHANGED"); return true
	else: return e is InputEventJoypadButton or e is InputEventJoypadMotion
	take(c); return true
func _stop(m: String) -> void: wait = false; msg = m; sound("back"); redraw()
func take(c: int) -> void:
	var d := device(); var a: String = actions()[sel]; wait = false
	if d in ["kb1", "kb2"]: # both halves can be in the same match: a key has one owner
		var other := "kb2" if d == "kb1" else "kb1"; var om := app.settings.get_map(other)
		for q: String in om:
			if c in om[q]: msg = "%s USES THIS KEY" % DeviceInput.label_of(other); sound("error"); redraw(); return
	var m := app.settings.get_map(d).duplicate(true); var had := ""
	for q: String in m: if q != a and c in m[q]: had = q
	app.settings.put_map(d, DeviceInput.rebind(m, a, c)); msg = "%s IS SET" % NAMES[a] if had == "" else "%s AND %s HAVE CHANGED PLACES" % [NAMES[a], NAMES[had]]; sound("lock"); redraw()

# ---------- picture
func _page(ci: CanvasItem) -> void:
	UiKit.fill(ci, UiParts.p2([-300, -10, 2260, -10, 1930, 1090, -300, 1090]), UiKit.PAPER); UiParts.stroke(ci, Vector2(2262, -10), Vector2(1932, 1090), 12.0, UiKit.INK); UiKit.text(ci, "CONTROLS", Vector2(72, 122), 70.0, UiKit.INK)
	for i in tabs.size():
		var r := _tab_rect(i); var on := i == tab; UiKit.enamel(ci, UiKit.plate(r, [0, 0, 0, 0], true, true), COBALT if on else UiKit.PAPER, {"edge": 8.0 if on else 5.0, "lit": false}); UiKit.text(ci, DeviceInput.label_of(tabs[i]), Vector2(r.get_center().x, r.position.y + 58), 32.0, UiKit.PAPER if on else UiKit.INK, {"align": 0.5, "max_w": r.size.x - 60.0})
func _color_of(m: Dictionary, c: int) -> Color:
	for a: String in m: if c in m[a]: return Color(COLORS[a])
	return Color.TRANSPARENT
func _chosen() -> Array: return app.settings.get_map(device())[actions()[sel]] if sel < actions().size() else []

func _draw_device(ci: CanvasItem) -> void:
	if device().begins_with("pad"): _pad(ci); return
	var u := 77.0; var x0 := 74.0; var y0 := 168.0; var m := app.settings.get_map(device()); var other := app.settings.get_map("kb2" if device() == "kb1" else "kb1"); var ch := _chosen()
	UiKit.enamel(ci, UiKit.plate(Rect2(x0 - 22, y0 - 16, 1812, 474), [26, 26, 26, 26]), UiKit.INK2, {"edge": 8.0, "lit": false})
	for y in BOARD.size():
		var x := x0; var yy := y0 + y * 74.0 + (6.0 if y > 0 else 0.0)
		for k: Array in BOARD[y]:
			var w: float = k[1] * u
			if int(k[0]) != 0:
				var c := _color_of(m, k[0]); var h := 62.0 if y > 0 else 52.0
				if k[0] in ch: UiKit.fill(ci, UiKit.plate(Rect2(x - 11, yy - 20, w + 14, h * 1.1 + 22), [16, 16, 16, 16]), UiKit.PAPER)      # the chosen action stands out
				if c.a > 0.0: UiParts.key(ci, k[0], Vector2(x, yy - (9.0 if k[0] in ch else 0.0)), h, c, w - 8.0, _short(k[0]))
				else: var taken := _color_of(other, k[0]).a > 0.0; UiKit.fill(ci, UiKit.plate(Rect2(x, yy, w - 8.0, h), [9, 9, 9, 9]), Color("#5A4A78") if taken else Color("#43325F"))
			x += w
func _short(c: int) -> String: # the pad of numbers is recognised by its place
	if c >= KEY_KP_0 and c <= KEY_KP_9: return str(c - KEY_KP_0)
	return {KEY_KP_ENTER: "↵", KEY_KP_ADD: "+", KEY_KP_SUBTRACT: "-", KEY_KP_MULTIPLY: "×", KEY_KP_DIVIDE: "/", KEY_KP_PERIOD: "."}.get(c, "")

func _pad(ci: CanvasItem) -> void:
	var m := app.settings.get_map(device()); var ch := _chosen(); var c := Vector2(960, 428)
	# seen from the player: body, two grips, shoulders behind
	for s: float in [-1.0, 1.0]:
		for q: Array in [[DeviceInput.TRIGGER_L if s < 0 else DeviceInput.TRIGGER_R, [190, -238, 350, -238, 384, -206, 384, -120, 190, -120]], [JOY_BUTTON_LEFT_SHOULDER if s < 0 else JOY_BUTTON_RIGHT_SHOULDER, [120, -172, 356, -160, 398, -112, 398, -70, 120, -70]]]:
			var on := _color_of(m, q[0]); var p := UiParts.p2(q[1], Transform2D(Vector2(s, 0), Vector2(0, 1), c))
			if q[0] in ch: UiKit.shape(ci, UiShape.poly(p).backing(15.0), COBALT)
			UiKit.enamel(ci, p, on if on.a > 0.0 else Color("#5A4A78"), {"edge": 7.0, "lit": false})
	UiKit.enamel(ci, UiParts.p2([-380, -120, 380, -120, 440, -60, 500, 130, 470, 214, 400, 226, 290, 110, -290, 110, -400, 226, -470, 214, -500, 130, -440, -60], Transform2D(0.0, c)), UiKit.INK2, {"edge": 9.0, "lit": false})
	var stick := func(p: Vector2, col: Color) -> void: UiParts.disc(ci, p, 66.0, UiKit.INK); UiParts.disc(ci, p, 52.0, col); UiParts.disc(ci, p, 34.0, UiKit.shade(col, 0.2))
	stick.call(c + Vector2(-300, -30), Color(COLORS.fixed)); stick.call(c + Vector2(140, 50), Color(COLORS.heavy))
	var dp := c + Vector2(-140, 50); for q: Array in [[JOY_BUTTON_DPAD_UP, Vector2.UP], [JOY_BUTTON_DPAD_DOWN, Vector2.DOWN], [JOY_BUTTON_DPAD_LEFT, Vector2.LEFT], [JOY_BUTTON_DPAD_RIGHT, Vector2.RIGHT]]:
		var on := _color_of(m, q[0]); var o: Vector2 = q[1]; var big := 1.12 if q[0] in ch else 1.0; UiKit.enamel(ci, UiKit.plate(Rect2(dp + o * 42.0 - Vector2(22, 22) * big, Vector2(44, 44) * big), [6, 6, 6, 6]), on if on.a > 0.0 else Color("#5A4A78"), {"edge": 6.0, "lit": false}); UiParts.arrow(ci, dp + o * 42.0, 12.0, o.angle(), UiKit.INK)
	for q: Array in [[JOY_BUTTON_A, Vector2.DOWN], [JOY_BUTTON_B, Vector2.RIGHT], [JOY_BUTTON_X, Vector2.LEFT], [JOY_BUTTON_Y, Vector2.UP]]:
		var on := _color_of(m, q[0]); var p := c + Vector2(300, -30) + (q[1] as Vector2) * 62.0; UiParts.disc(ci, p, 41.0 if q[0] in ch else 36.0, UiKit.PAPER if q[0] in ch else UiKit.INK); UiParts.disc(ci, p, 32.0, UiKit.INK); UiParts.disc(ci, p, 27.0, on if on.a > 0.0 else Color("#5A4A78"))
	for s: float in [-1.0, 1.0]: UiKit.bolt(ci, c + Vector2(s * 428.0, 166), 26.0, s * 0.5, 5.0)
	UiParts.pad_button(ci, JOY_BUTTON_START, c + Vector2(54, -56), 26.0, Color(COLORS.fixed), UiKit.INK); UiParts.disc(ci, c + Vector2(-54, -56), 20.0, UiKit.INK)
	for q: Array in [["MOVE", Vector2(-300, -30), Vector2(-560, 30), 1.0], ["HEAVY ATTACK", Vector2(140, 50), Vector2(556, 104), 0.0], ["PAUSE", Vector2(54, -80), Vector2(54, -190), 0.5]]:
		var a: Vector2 = c + q[1]; var b: Vector2 = c + q[2]; UiParts.stroke(ci, a, b, 5.0, UiKit.PAPER); UiParts.stroke(ci, a + (b - a) * 0.0, b, 3.0, UiKit.INK); UiParts.disc(ci, a, 8.0, UiKit.INK); UiKit.text(ci, q[0], b + Vector2([12.0, 0.0, -12.0][int(q[3] * 2.0)], 14.0 if q[3] != 0.5 else -8.0), 28.0, UiKit.INK, {"align": q[3], "small": true})

func _grid(ci: CanvasItem) -> void:
	var d := device(); var m := app.settings.get_map(d); var acts := actions(); var pad := d.begins_with("pad")
	for i in acts.size():
		var a: String = acts[i]; var r := _cell(i); var on := i == sel; var w8 := on and wait
		UiKit.enamel(ci, UiKit.plate(r, [0, 0, 0, 0], true, true), (UiKit.TOMATO if (t / 12) % 2 == 0 else UiKit.INK) if w8 else (COBALT if on else UiKit.PAPER), {"edge": 8.0 if on else 0.0, "lit": false}); var ink := UiKit.PAPER if on else UiKit.INK
		if w8: UiKit.text(ci, "PRESS A BUTTON" if pad else "PRESS A KEY", Vector2(r.get_center().x + 4, r.position.y + 53), 30.0, UiKit.PAPER, {"align": 0.5, "max_w": r.size.x - 66.0}); continue
		var x := r.end.x - 34.0
		for q in range((m[a] as Array).size() - 1, -1, -1):
			var c: int = m[a][q]
			if pad: x -= 56.0; UiParts.pad_button(ci, c, Vector2(x + 28, r.get_center().y), 27.0, Color(COLORS[a]), UiKit.INK)
			else: var tx: String = {KEY_ENTER: "↵", KEY_KP_ENTER: "NUM ↵"}.get(c, ""); var w := minf(150.0, UiParts.key_width(c, 52.0)) if tx == "" else (56.0 if c == KEY_ENTER else 132.0); x -= w; UiParts.key(ci, c, Vector2(x, r.position.y + 9), 52.0, Color(COLORS[a]), w, tx)
			x -= 8.0
		var room := x - r.position.x - 48.0; var two: PackedStringArray = NAMES[a].split(" ")
		if two.size() == 2 and UiKit.width(NAMES[a], 32.0) > room: UiKit.text(ci, two[0], Vector2(r.position.x + 44, r.position.y + 34), 28.0, ink, {"max_w": room}); UiKit.text(ci, two[1], Vector2(r.position.x + 36, r.position.y + 68), 28.0, ink, {"max_w": room})
		else: UiKit.text(ci, NAMES[a], Vector2(r.position.x + 40, r.position.y + 54), 32.0, ink, {"max_w": room})
	var r := _cell(acts.size()); var on := sel == acts.size(); UiKit.enamel(ci, UiKit.plate(r, [0, 0, 0, 0], true, true), COBALT if on else UiKit.PAPER, {"edge": 8.0 if on else 5.0, "lit": false}); UiKit.text(ci, "STANDARD BUTTONS", Vector2(r.get_center().x, r.position.y + 52), 32.0, UiKit.PAPER if on else UiKit.INK, {"align": 0.5})
	if msg != "": UiKit.text(ci, msg, Vector2(r.end.x + 40, r.position.y + 52), 32.0, UiKit.TOMATO2, {"max_w": 1180.0})
	UiParts.prompts(ci, Vector2(72, 1030), [[app.icon("ok"), "CHANGE"], [app.icon("prev") + app.icon("next"), "OTHER DEVICE"], [app.icon("back"), "BACK"]] if not wait else [[app.icon("start"), "GIVE UP"]], UiKit.INK)

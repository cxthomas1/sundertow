extends UiScreen
## The real buttons of every device, drawn from the maps the match uses, and the place to change them. One page for the whole keyboard (one person), one per half (two people), one per gamepad, and one that shows the buttons on a touch screen.
## Same colour on the drawing and in the list = same action. The pages change with one tap, with left and right on the row of devices, and with the shoulder buttons.
const NAMES := {"left": "LEFT", "right": "RIGHT", "up": "UP", "down": "DOWN", "attack": "ATTACK", "special": "SPECIAL", "jump": "JUMP", "shield": "SHIELD", "grab": "GRAB", "taunt": "TAUNT", "heavy": "HEAVY", "soft": "WALK, TILT"}
const COLORS := {"left": "#F5F5FB", "right": "#F5F5FB", "up": "#F5F5FB", "down": "#F5F5FB", "attack": "#FF5A4E", "special": "#4FA3FF", "jump": "#FFC928", "shield": "#4CCB86", "grab": "#FF9A3C", "taunt": "#F58CB4", "heavy": "#E0304A", "soft": "#B9B2CC", "fixed": "#F5F5FB"}
## One line about each action, shown while it is chosen.
const SAYS := {"attack": "ALONE A JAB, WITH A DIRECTION A TILT OR A HEAVY ATTACK", "special": "WITH EACH DIRECTION SOMETHING ELSE", "jump": "TAP IT FOR A LOW JUMP", "shield": "WITH A DIRECTION: ROLL OR DODGE", "grab": "GOES THROUGH A SHIELD", "taunt": "FOR FUN", "heavy": "WITH A DIRECTION: THE STRONG HITS", "soft": "HOLD IT AND YOU WALK. WITH ATTACK: A TILT"}
const TAB_WORDS := {"touch": "TOUCH", "solo": "KEYS", "kb1": "LEFT", "kb2": "RIGHT"}
# a keyboard: rows of [physical key, width in keys]; 0 = gap
const BOARD := [
	[[KEY_ESCAPE, 1.0], [0, 1.0], [KEY_F1, 1.0], [KEY_F2, 1.0], [KEY_F3, 1.0], [KEY_F4, 1.0], [0, 0.5], [KEY_F5, 1.0], [KEY_F6, 1.0], [KEY_F7, 1.0], [KEY_F8, 1.0], [0, 0.5], [KEY_F9, 1.0], [KEY_F10, 1.0], [KEY_F11, 1.0], [KEY_F12, 1.0]],
	[[KEY_QUOTELEFT, 1.0], [KEY_1, 1.0], [KEY_2, 1.0], [KEY_3, 1.0], [KEY_4, 1.0], [KEY_5, 1.0], [KEY_6, 1.0], [KEY_7, 1.0], [KEY_8, 1.0], [KEY_9, 1.0], [KEY_0, 1.0], [KEY_MINUS, 1.0], [KEY_EQUAL, 1.0], [KEY_BACKSPACE, 2.0], [0, 0.4], [KEY_INSERT, 1.0], [KEY_HOME, 1.0], [KEY_PAGEUP, 1.0], [0, 0.4], [KEY_NUMLOCK, 1.0], [KEY_KP_DIVIDE, 1.0], [KEY_KP_MULTIPLY, 1.0], [KEY_KP_SUBTRACT, 1.0]],
	[[KEY_TAB, 1.5], [KEY_Q, 1.0], [KEY_W, 1.0], [KEY_E, 1.0], [KEY_R, 1.0], [KEY_T, 1.0], [KEY_Y, 1.0], [KEY_U, 1.0], [KEY_I, 1.0], [KEY_O, 1.0], [KEY_P, 1.0], [KEY_BRACKETLEFT, 1.0], [KEY_BRACKETRIGHT, 1.0], [KEY_BACKSLASH, 1.5], [0, 0.4], [KEY_DELETE, 1.0], [KEY_END, 1.0], [KEY_PAGEDOWN, 1.0], [0, 0.4], [KEY_KP_7, 1.0], [KEY_KP_8, 1.0], [KEY_KP_9, 1.0], [KEY_KP_ADD, 1.0]],
	[[KEY_CAPSLOCK, 1.75], [KEY_A, 1.0], [KEY_S, 1.0], [KEY_D, 1.0], [KEY_F, 1.0], [KEY_G, 1.0], [KEY_H, 1.0], [KEY_J, 1.0], [KEY_K, 1.0], [KEY_L, 1.0], [KEY_SEMICOLON, 1.0], [KEY_APOSTROPHE, 1.0], [KEY_ENTER, 2.25], [0, 3.8], [KEY_KP_4, 1.0], [KEY_KP_5, 1.0], [KEY_KP_6, 1.0]],
	[[KEY_SHIFT, 2.25], [KEY_Z, 1.0], [KEY_X, 1.0], [KEY_C, 1.0], [KEY_V, 1.0], [KEY_B, 1.0], [KEY_N, 1.0], [KEY_M, 1.0], [KEY_COMMA, 1.0], [KEY_PERIOD, 1.0], [KEY_SLASH, 1.0], [-1, 2.75], [0, 1.4], [KEY_UP, 1.0], [0, 1.4], [KEY_KP_1, 1.0], [KEY_KP_2, 1.0], [KEY_KP_3, 1.0], [KEY_KP_ENTER, 1.0]],
	[[KEY_CTRL, 1.4], [-1, 1.2], [KEY_ALT, 1.4], [KEY_SPACE, 6.2], [-1, 1.6], [-1, 1.6], [-1, 1.6], [0, 0.4], [KEY_LEFT, 1.0], [KEY_DOWN, 1.0], [KEY_RIGHT, 1.0], [0, 0.4], [KEY_KP_0, 2.0], [KEY_KP_PERIOD, 1.0]]]
const TX := 640.0                        # the row of devices begins here
const PAD_HOME := Vector2(960, 430)
const MOVE_ROW := 929.0                  # touch: the row of the two plates below the phone

var tabs: Array = []; var tab := 0; var sel := 0; var wait := false; var msg := ""; var from_match := false      # sel -1 = the cursor is on the row of devices
var page: HudPart; var draw_: HudPart; var grid: HudPart

func _open(a: Dictionary) -> void:
	from_match = app.match_scene != null; leave = 8; var pads := Input.get_connected_joypads().slice(0, 4).map(func(p: int) -> String: return "pad%d" % p); tabs = ["solo", "kb1", "kb2"] + (pads if not pads.is_empty() else ["pad0"])
	if DeviceInput.touch != null or app.dev == "touch": tabs.push_front("touch")
	var d: String = a.get("dev", app.dev); d = app.half if d in ["kb", "mouse"] else d; tab = maxi(0, tabs.find(d)); page = layer(_page); draw_ = layer(_draw_device); grid = layer(_grid); _tick(); _zones()
func _tick() -> void:
	var k := UiKit.away(t, 9) * -2700.0
	if out >= 0: k = -pow(out / 8.0, 1.6) * 2700.0
	for p: HudPart in [page, draw_, grid]: p.position.x = k
	if t == 9: sound("lock")
	if wait and t % 12 == 0: grid.queue_redraw()

func device() -> String: return tabs[tab]
func actions() -> Array: return DeviceInput.actions_of(device()) if device() != "touch" else []
func cells() -> int: return actions().size() + 1 if device() != "touch" else 2                 # the last one: standard buttons
func cols() -> int: return 4 if device().begins_with("pad") else (2 if device() == "touch" else 5)
func _tab_rect(i: int) -> Rect2: var w := (1892.0 - TX - GAP * (tabs.size() - 1)) / tabs.size(); return Rect2(TX + i * (w + GAP), 28, w, 124)
func _cell(i: int) -> Rect2:
	if device() == "touch": return Rect2(330.0 + i * (618.0 + GAP), MOVE_ROW, 618.0, TAP)
	var n := cols(); var w := (1864.0 - GAP * (n - 1)) / n; var rows := ceili(cells() / float(n)); var y := 1052.0 - rows * TAP - (rows - 1) * GAP; return Rect2(28.0 + (i % n) * (w + GAP), y + (i / n) * (TAP + GAP), w, TAP)
func _zones() -> void:
	zones = []
	for i in tabs.size(): zones.append([_tab_rect(i), ["tab", i]])
	for i in cells(): zones.append([_cell(i), ["cell", i]])

func press(e: Dictionary) -> bool:
	if wait: return true
	var n := cells(); var c := cols()
	match e.act:
		"left", "right":
			var d := -1 if e.act == "left" else 1
			if sel < 0 or n == 0: _tab_to(step(tab, d, tabs.size()))
			elif sel / c == (sel + d + c) / c - 1 and sel + d >= 0 and sel + d < n: _to(sel + d)
		"up": _to(maxi(-1, sel - c) if sel >= c else -1)
		"down": if n > 0: _to(0 if sel < 0 else (sel + c if sel + c < n else (n - 1 if sel / c < (n - 1) / c else sel)))
		"ok":
			if sel >= 0 and n > 0: _do()
		"next": _tab_to(step(tab, 1, tabs.size()))
		"prev": _tab_to(step(tab, -1, tabs.size()))
		"back", "start": sound("back"); app.pop()
		_: return false
	return true
func _to(i: int) -> void:
	if i == sel: return
	sel = i; msg = ""; sound("move"); redraw()
func _tab_to(i: int) -> void: tab = i; sel = clampi(sel, -1, cells() - 1); msg = ""; sound("slide"); redraw(); _zones()
func hover(id: Variant, _p: Vector2) -> void: if id[0] == "cell" and not wait: _to(id[1])
func click(id: Variant, _p: Vector2) -> void:
	if wait: _stop("NOTHING CHANGED"); return
	if id == null: return
	if id[0] == "tab": _tab_to(id[1])
	else: _do()
func _do() -> void:
	if device() == "touch": # the page around the game does it: it has the buttons (web/pad.js)
		var web := app.web(); msg = "" if sel == 0 else "STANDARD PLACES ARE BACK"; sound("confirm")
		if web != null: web.call("edit_pad" if sel == 0 else "reset_pad")
		redraw(); return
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
func _tab_word(d: String) -> String: return TAB_WORDS.get(d, "PAD" if tabs.filter(func(x: String) -> bool: return x.begins_with("pad")).size() < 2 else "PAD %d" % (int(d.substr(3)) + 1))
func _page(ci: CanvasItem) -> void:
	UiParts.page(ci); UiKit.text(ci, "CONTROLS", Vector2(HEAD, 116), 56.0, UiKit.PAPER, {"max_w": TX - HEAD - 40.0})
	for i in tabs.size():
		var r := _tab_rect(i); var on := i == tab; var ink := UiParts.plate(ci, r, on, UiKit.PICK, on and sel < 0); UiParts.device(ci, tabs[i], Vector2(r.get_center().x + 6, r.position.y + 42), 52.0, UiKit.PICK if on else UiKit.GLASS, ink)
		UiKit.text(ci, _tab_word(tabs[i]), Vector2(r.get_center().x - 5, r.position.y + 108), UiParts.SMALL, ink, {"align": 0.5, "max_w": r.size.x - 48.0, "small": true})
func _color_of(m: Dictionary, c: int) -> Color:
	for a: String in m: if c in m[a]: return Color(COLORS[a])
	return Color.TRANSPARENT
func _chosen() -> Array: return app.settings.get_map(device())[actions()[sel]] if sel >= 0 and sel < actions().size() else []

func _draw_device(ci: CanvasItem) -> void:
	if device() == "touch": _touch(ci); return
	if device().begins_with("pad"): _pad(ci); return
	var u := 77.0; var x0 := 66.0; var y0 := 186.0; var row := 70.0; var m := app.settings.get_map(device()); var other := app.settings.get_map("kb2" if device() == "kb1" else "kb1") if device() != "solo" else {}; var ch := _chosen()
	UiKit.enamel(ci, UiKit.plate(Rect2(28, y0 - 14, 1864, 446), [26, 26, 26, 26]), UiKit.SHEET2, {"edge": 3.0, "edge_col": UiKit.TRACE, "lit": false})
	for y in BOARD.size():
		var x := x0; var yy := y0 + y * row + (6.0 if y > 0 else 0.0)
		for k: Array in BOARD[y]:
			var w: float = k[1] * u
			if int(k[0]) != 0:
				var c := _color_of(m, k[0]); var h := 59.0 if y > 0 else 50.0
				if k[0] in ch: UiKit.fill(ci, UiKit.plate(Rect2(x - 11, yy - 20, w + 14, h * 1.1 + 22), [16, 16, 16, 16]), UiKit.PAPER)      # the chosen action stands out
				if c.a > 0.0: UiParts.key(ci, k[0], Vector2(x, yy - (9.0 if k[0] in ch else 0.0)), h, c, w - 8.0, _short(k[0]))
				else: var taken := _color_of(other, k[0]).a > 0.0; UiKit.fill(ci, UiKit.plate(Rect2(x, yy, w - 8.0, h), [9, 9, 9, 9]), UiKit.KEY2 if taken else UiKit.KEY)
			x += w
func _short(c: int) -> String: # the pad of numbers is recognised by its place
	if c >= KEY_KP_0 and c <= KEY_KP_9: return str(c - KEY_KP_0)
	return {KEY_KP_ENTER: "↵", KEY_KP_ADD: "+", KEY_KP_SUBTRACT: "-", KEY_KP_MULTIPLY: "×", KEY_KP_DIVIDE: "/", KEY_KP_PERIOD: "."}.get(c, "")

func _pad(ci: CanvasItem) -> void:
	var m := app.settings.get_map(device()); var ch := _chosen(); var c := PAD_HOME
	# seen from the player: body, two grips, shoulders behind
	for s: float in [-1.0, 1.0]:
		for q: Array in [[DeviceInput.TRIGGER_L if s < 0 else DeviceInput.TRIGGER_R, [190, -238, 350, -238, 384, -206, 384, -120, 190, -120]], [JOY_BUTTON_LEFT_SHOULDER if s < 0 else JOY_BUTTON_RIGHT_SHOULDER, [120, -172, 356, -160, 398, -112, 398, -70, 120, -70]]]:
			var on := _color_of(m, q[0]); var p := UiParts.p2(q[1], Transform2D(Vector2(s, 0), Vector2(0, 1), c))
			if q[0] in ch: UiKit.shape(ci, UiShape.poly(p).backing(15.0), UiKit.PICK)
			UiKit.enamel(ci, p, on if on.a > 0.0 else UiKit.KEY2, {"edge": 7.0, "lit": false})
	UiKit.enamel(ci, UiParts.p2([-380, -120, 380, -120, 440, -60, 500, 130, 470, 214, 400, 226, 290, 110, -290, 110, -400, 226, -470, 214, -500, 130, -440, -60], Transform2D(0.0, c)), UiKit.INK2, {"edge": 9.0, "lit": false})
	var stick := func(p: Vector2, col: Color) -> void: UiParts.disc(ci, p, 66.0, UiKit.INK); UiParts.disc(ci, p, 52.0, col); UiParts.disc(ci, p, 34.0, UiKit.shade(col, 0.2))
	stick.call(c + Vector2(-300, -30), Color(COLORS.fixed)); stick.call(c + Vector2(140, 50), Color(COLORS.heavy))
	var dp := c + Vector2(-140, 50); for q: Array in [[JOY_BUTTON_DPAD_UP, Vector2.UP], [JOY_BUTTON_DPAD_DOWN, Vector2.DOWN], [JOY_BUTTON_DPAD_LEFT, Vector2.LEFT], [JOY_BUTTON_DPAD_RIGHT, Vector2.RIGHT]]:
		var on := _color_of(m, q[0]); var o: Vector2 = q[1]; var big := 1.12 if q[0] in ch else 1.0; UiKit.enamel(ci, UiKit.plate(Rect2(dp + o * 42.0 - Vector2(22, 22) * big, Vector2(44, 44) * big), [6, 6, 6, 6]), on if on.a > 0.0 else UiKit.KEY2, {"edge": 6.0, "lit": false}); UiParts.arrow(ci, dp + o * 42.0, 12.0, o.angle(), UiKit.INK)
	for q: Array in [[JOY_BUTTON_A, Vector2.DOWN], [JOY_BUTTON_B, Vector2.RIGHT], [JOY_BUTTON_X, Vector2.LEFT], [JOY_BUTTON_Y, Vector2.UP]]:
		var on := _color_of(m, q[0]); var p := c + Vector2(300, -30) + (q[1] as Vector2) * 62.0; UiParts.disc(ci, p, 41.0 if q[0] in ch else 36.0, UiKit.PAPER if q[0] in ch else UiKit.INK); UiParts.disc(ci, p, 32.0, UiKit.INK); UiParts.disc(ci, p, 27.0, on if on.a > 0.0 else UiKit.KEY2)
	UiParts.pad_button(ci, JOY_BUTTON_START, c + Vector2(54, -56), 26.0, Color(COLORS.fixed), UiKit.INK); UiParts.disc(ci, c + Vector2(-54, -56), 20.0, UiKit.INK)
	for q: Array in [["MOVE", Vector2(-300, -30), Vector2(-560, 30), 1.0], ["HEAVY ATTACK", Vector2(140, 50), Vector2(556, 104), 0.0], ["PAUSE", Vector2(54, -80), Vector2(54, -190), 0.5]]:
		var a: Vector2 = c + q[1]; var b: Vector2 = c + q[2]; UiParts.stroke(ci, a, b, 9.0, UiKit.SHEET); UiParts.stroke(ci, a, b, 3.0, UiKit.PAPER); UiParts.disc(ci, a, 8.0, UiKit.INK); UiKit.text(ci, q[0], b + Vector2([12.0, 0.0, -12.0][int(q[3] * 2.0)], 14.0 if q[3] != 0.5 else -8.0), UiParts.SMALL, UiKit.PAPER, {"align": q[3], "small": true})

## A phone with our buttons on it, at the places where they are in a fight: the standard ones (data/ui/touch.json) or where the player has put them.
func _touch(ci: CanvasItem) -> void:
	var k := 1.60; var r := Rect2(960 - 422 * k, 200, 844 * k, 390 * k); UiKit.enamel(ci, UiKit.plate(r.grow(24), [50, 50, 50, 50]), UiKit.INK, {"edge": 4.0, "edge_col": UiKit.RIM, "lit": false}); UiKit.fill(ci, UiKit.plate(r, [28, 28, 28, 28]), UiKit.GLASS)
	UiKit.fill(ci, UiKit.plate(Rect2(960 - 180 * k, r.position.y + 236 * k, 360 * k, 16 * k), [0, 0, 14, 14]), UiKit.PAPER2)          # the stage
	for q: Array in [[-112.0, UiKit.player(0)], [36.0, UiKit.player(1)]]: UiParts.disc(ci, Vector2(960 + q[0] * k, r.position.y + 190 * k), 11 * k, q[1]); UiKit.fill(ci, UiKit.plate(Rect2(960 + (q[0] - 13.0) * k, r.position.y + 203 * k, 26 * k, 33 * k), [8, 8, 2, 2]), q[1])
	var all := UiParts.touch_keys(); var own := UiParts.touch_places(); var s: Array = own.stick; var st := Vector2(r.position.x + float(s[0]) * k, r.end.y - float(s[1]) * k)
	UiParts.disc(ci, st, float(s[2]) * 0.5 * k, Color(UiKit.INK, 0.5)); UiParts.ring(ci, st, float(s[2]) * 0.5 * k, 4.0, UiKit.PAPER2); UiParts.disc(ci, st, float(s[2]) * 0.25 * k, UiKit.PAPER)
	for a: String in all.keys: if own.has(a): var p: Array = own[a]; UiParts.touch_button(ci, a, r.end - Vector2(float(p[0]), float(p[1])) * k, float(p[2]) * k * 0.5)
	var i := 0                               # what they are called, in the sky
	for a: String in ["attack", "swipe", "hold"] + all.keys.keys().filter(func(q: String) -> bool: return q != "attack"):
		if (a == "heavy") if DeviceInput.touch_swipe else (a in ["swipe", "hold"]): continue
		var p := Vector2(r.position.x + [70.0, 420.0, 830.0][i % 3], r.position.y + 58.0 + (i / 3) * 84.0); i += 1
		match a:
			"swipe": UiParts.swipe(ci, p, 80.0, Vector2(1, 0))
			"hold": UiParts.swipe(ci, p, 88.0, Vector2.ZERO)
			_: UiParts.touch_button(ci, a, p, 38.0)
		UiKit.text(ci, {"swipe": "SWIPE: HEAVY", "hold": "HOLD: CHARGE"}.get(a, all.keys.get(a, {}).get("name", "")), p + Vector2(72 if a == "swipe" else 56, 14), 32.0, UiKit.PAPER, {"max_w": 270.0, "small": true})
	UiKit.body(ci, "Flick the stick to dash, with ATTACK for a heavy hit, too. Push it a little to walk and for quick hits." if DeviceInput.touch_swipe else "Flick the stick to dash, with ATTACK for a heavy hit. Push it a little to walk and for quick hits.", Vector2(28, 896), 36, UiKit.PAPER, "SemiBold", HORIZONTAL_ALIGNMENT_CENTER, 1864)
	for n in 2: var c := _cell(n); UiParts.label(ci, c, ["MOVE THE BUTTONS", "STANDARD PLACES"][n], 40.0, UiParts.plate(ci, c, n == sel, UiKit.PICK, n == sel))
	if msg != "": UiKit.text(ci, msg, Vector2(960, 172), 32.0, UiKit.PICK, {"align": 0.5})
func _grid(ci: CanvasItem) -> void:
	if device() == "touch": return
	var d := device(); var m := app.settings.get_map(d); var acts := actions(); var pad := d.begins_with("pad")
	for i in acts.size():
		var a: String = acts[i]; var r := _cell(i); var on := i == sel; var w8 := on and wait; var c := UiKit.PAPER if w8 and (t / 12) % 2 == 0 else UiKit.PICK
		var ink := UiParts.plate(ci, r, on, c, on); var cx := r.get_center().x
		if w8: UiParts.label(ci, r, "PRESS A BUTTON" if pad else "PRESS A KEY", 38.0, UiKit.INK); continue
		UiKit.text(ci, NAMES[a], Vector2(cx + 7.0, r.position.y + 45), 32.0, ink, {"align": 0.5, "max_w": r.size.x - 46.0, "small": true}); var ws := []; var all := 0.0; var words := []
		for k: int in m[a]: var tx: String = {KEY_ENTER: "↵", KEY_KP_ENTER: "NUM ↵"}.get(k, ""); var w := 54.0 if pad else (minf(150.0, UiParts.key_width(k, 52.0)) if tx == "" else (56.0 if k == KEY_ENTER else 132.0)); ws.append(w); words.append(tx); all += w + 8.0
		var x := cx - 7.0 - (all - 8.0) * 0.5
		for q in ws.size():
			if pad: UiParts.pad_button(ci, m[a][q], Vector2(x + 27, r.position.y + 85), 27.0, Color(COLORS[a]), UiKit.INK)
			else: UiParts.key(ci, m[a][q], Vector2(x, r.position.y + 58), 52.0, Color(COLORS[a]), ws[q], words[q])
			x += ws[q] + 8.0
	var r := _cell(acts.size()); UiParts.label(ci, r, "STANDARD BUTTONS", 34.0, UiParts.plate(ci, r, sel == acts.size(), UiKit.PICK, sel == acts.size()), 30.0)
	var s := msg if msg != "" else ("ESC: LEAVE IT AS IT IS" if wait else (String(SAYS.get(acts[sel], "")) if sel >= 0 and sel < acts.size() else "")); var box := Rect2(r.end.x + 24.0, r.position.y, 1892.0 - r.end.x - 24.0, TAP) if not pad else Rect2(28, 668, 1864, TAP)
	if s != "": UiParts.label(ci, box, s, 32.0, UiKit.PICK if msg != "" else UiKit.PAPER, 10.0)

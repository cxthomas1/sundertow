class_name UiParts
extends RefCounted
## Bigger parts for the menus, drawn with UiKit: paper, key caps, the gamepad, arrows, gauges, button prompts.
## Lengths are 1920x1080 units. Letters are never under 31 units high (capitals), except licence texts: 11 points on a phone that is 390 points high.

const SMALL := 31.0
const SLANT := 0.3                       # the angle of the letters: sideways per unit of height

static func p2(a: Array, xf := Transform2D()) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in range(0, a.size(), 2): p.append(xf * Vector2(a[i], a[i + 1]))
	return p
## The whole picture and what a wide or tall window shows beyond it (App.room).
static func all(y0 := -400.0, y1 := 1480.0) -> PackedVector2Array: return PackedVector2Array([Vector2(-600, y0), Vector2(2520, y0), Vector2(2520, y1), Vector2(-600, y1)])
static func stroke(ci: CanvasItem, a: Vector2, b: Vector2, w: float, col: Color) -> void:
	var n := (b - a).normalized().orthogonal() * w * 0.5; UiKit.fill(ci, PackedVector2Array([a + n, b + n, b - n, a - n]), col)
static func outline(ci: CanvasItem, p: PackedVector2Array, w: float, col: Color) -> void:
	for i in p.size(): var a := p[i]; var b := p[(i + 1) % p.size()]; var d := (b - a).normalized() * w * 0.5; stroke(ci, a - d, b + d, w, col)
static func ring(ci: CanvasItem, c: Vector2, r: float, w: float, col: Color, n := 40) -> void:
	for i in n: var a := TAU * i / n; var b := TAU * (i + 1.06) / n; stroke(ci, c + Vector2.from_angle(a) * r, c + Vector2.from_angle(b) * r, w, col)
static func disc(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void: UiKit.shape(ci, UiKit._bolt_parts().face, col, Transform2D(0.0, Vector2(r, r), 0.0, c))

# ---------- shapes that carry the look of the menus. A new look only has to change these and the colours in theme_kit.gd: page, plate, back, core, orbits, call_plate, lid, burst, rail
## A page of the menus. poly: its outline, with a thin line of light along the slanted right side.
static func page(ci: CanvasItem, poly := PackedVector2Array()) -> void:
	if poly.is_empty(): poly = p2([-1200, -400, 2700, -400, 2380, 1480, -1200, 1480])
	var s := UiShape.poly(poly); UiKit.shape(ci, s.backing(11.0), UiKit.INK); UiKit.shape(ci, s, UiKit.SHEET); var d := (poly[2] - poly[1]).normalized(); stroke(ci, poly[1] - Vector2(18, 0) + d, poly[2] - Vector2(18, 0), 4.0, UiKit.RIM)
## One life, one step, one mark: a lit core. on = false: the empty place of one.
static func core(ci: CanvasItem, c: Vector2, r: float, on := true, col := UiKit.PICK) -> void:
	disc(ci, c, r, UiKit.INK)
	if on: disc(ci, c, r * 0.84, col); disc(ci, c, r * 0.46, UiKit.light(col, 0.75))
	else: disc(ci, c, r * 0.84, UiKit.RIM); disc(ci, c, r * 0.70, UiKit.SHEET2)
## The quiet drawing behind a page or a fighter: three orbits and what runs on them. c = middle, r = the longest one.
static func orbits(ci: CanvasItem, c: Vector2, r: float, w := 4.0, col := UiKit.TRACE) -> void:
	for q: Array in [[1.0, 0.36, -0.42, 2.7, 0.050], [0.70, 0.27, -0.42, 0.7, 0.034], [0.44, 0.18, -0.42, 4.4, 0.026]]:
		var x := Transform2D(q[2], c); var n := 56; var last := x * Vector2(r * q[0], 0)
		for i in range(1, n + 1): var a := TAU * i / n; var p := x * Vector2(cos(a) * r * q[0], sin(a) * r * q[1]); stroke(ci, last, p, w, col); last = p
		disc(ci, x * Vector2(cos(q[3]) * r * q[0], sin(q[3]) * r * q[1]), r * q[4], col)
	disc(ci, c, r * 0.085, col)
## The large plate that starts something. on = the cursor is on it, down = just pressed.
static func call_plate(ci: CanvasItem, r: Rect2, on: bool, down := false) -> void:
	UiKit.enamel(ci, UiKit.plate(r, [24, 24, 24, 24]), UiKit.light(UiKit.PICK, 0.6) if down else UiKit.PICK, {"edge": 11.0 if on else 7.0, "edge_col": UiKit.PAPER if on else UiKit.INK, "lit": false, "split": 0.62, "dark": UiKit.PICK2})
## A place is closed: a lid over it, held by two bars that shoot in from the sides. k = 0 open bars .. 1 shut.
static func lid(ci: CanvasItem, r: Rect2, col: Color, k: float, s: String) -> void:
	UiKit.enamel(ci, UiKit.plate(r, [20, 20, 20, 20]), col, {"edge": 9.0, "lit": false, "split": 0.66}); var w := lerpf(14.0, 78.0, k)
	for x: float in [r.position.x, r.end.x - w]: UiKit.fill(ci, UiKit.plate(Rect2(x, r.get_center().y - 21.0, w, 42.0)), UiKit.INK); UiKit.fill(ci, UiKit.plate(Rect2(x + 5.0, r.get_center().y - 8.0, w - 10.0, 16.0)), UiKit.light(col, 0.75) if k >= 1.0 else UiKit.INK2)
	UiKit.text(ci, s, r.get_center() + Vector2(0, 30), minf(60.0, (r.size.x - 210.0) / UiKit.width(s, 1.0)), UiKit.INK, {"align": 0.5})
## A star breaks out behind the winner. c = middle, r = its body, f = frames since it began.
static func burst(ci: CanvasItem, c: Vector2, r: float, col: Color, f: int) -> void:
	var k := 1.0 - UiKit.away(f, 8) * 0.4; var turn := 0.12 + minf(f, 24) * 0.006
	UiKit.fill(ci, UiKit.star(c, r * 1.75 * k, 9, 0.62, turn), UiKit.shade(col, 0.50)); UiKit.fill(ci, UiKit.star(c, r * 1.42 * k, 9, 0.70, turn + 0.35), UiKit.shade(col, 0.22)); disc(ci, c, r * k, col); disc(ci, c + Vector2(-0.05, -0.06) * r, r * 0.80 * k, UiKit.light(col, 0.28)); disc(ci, c + Vector2(-0.09, -0.11) * r, r * 0.56 * k, UiKit.light(col, 0.62))
## A straight rail from a to b, on which things hang. k = 0..1: where its mark stands, -1 = none.
static func rail(ci: CanvasItem, a: Vector2, b: Vector2, k := -1.0, w := 14.0) -> void:
	stroke(ci, a, b, w, UiKit.INK); stroke(ci, a, b, w * 0.34, UiKit.PICK)
	if k >= 0.0: core(ci, a.lerp(b, k), 30.0)

## The bust of a fighter inside a plate, the whole face in it. clip = the plate, r = its box.
static func bust(ci: CanvasItem, id: String, pal: int, clip: PackedVector2Array, r: Rect2, face := "_s", inset := 0.0) -> void:
	var tx := UiKit.portrait(id, pal, face); if tx == null: return
	var s := minf(r.size.y * 1.16, r.size.x * 1.24); var o := Vector2(r.get_center().x - s * 0.54, r.end.y - inset - s * 0.98); var box := UiKit._ccw(PackedVector2Array([o, o + Vector2(s, 0), o + Vector2(s, s), o + Vector2(0, s)])); ci.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for g: PackedVector2Array in Geometry2D.intersect_polygons(UiKit._ccw(clip), box):
		var uv := PackedVector2Array()
		for v in g: uv.append((v - o) / s)
		ci.draw_colored_polygon(g, Color.WHITE, uv, tx)

# ---------- keys and buttons
static func key_word(code: int) -> String:
	match code:
		KEY_ENTER: return "ENTER"
		KEY_KP_ENTER: return "NUM ENTER"
		KEY_ESCAPE: return "ESC"
		KEY_SPACE: return "SPACE"
		KEY_KP_ADD: return "NUM +"
		KEY_KP_SUBTRACT: return "NUM -"
		KEY_KP_MULTIPLY: return "NUM ×"
		KEY_KP_DIVIDE: return "NUM /"
		KEY_KP_PERIOD: return "NUM ."
		KEY_SHIFT: return "SHIFT"
		KEY_CTRL: return "CTRL"
		KEY_ALT: return "ALT"
		KEY_CAPSLOCK: return "CAPS"
		KEY_BACKSPACE: return "BACK"
		KEY_TAB: return "TAB"
		KEY_DELETE: return "DEL"
		KEY_INSERT: return "INS"
		KEY_PAGEUP: return "PG UP"
		KEY_PAGEDOWN: return "PG DN"
	if code >= KEY_KP_0 and code <= KEY_KP_9: return "NUM %d" % (code - KEY_KP_0)
	var k := code
	if DisplayServer.get_name() != "headless" and not OS.has_feature("web"): # the letter printed on this keyboard, not the one of an American keyboard
		var l := DisplayServer.keyboard_get_label_from_physical(code as Key); k = l if l != 0 and not (code == KEY_COMMA and l == KEY_PERIOD) else code      # X11 mixes up the comma with the one of the number pad
	if k > 32 and k < 256: return char(k).to_upper()
	return OS.get_keycode_string(k as Key).to_upper()

const ARROWS := {KEY_LEFT: PI, KEY_RIGHT: 0.0, KEY_UP: -PI * 0.5, KEY_DOWN: PI * 0.5}
static func arrow(ci: CanvasItem, c: Vector2, r: float, a: float, col: Color) -> void:
	UiKit.fill(ci, Transform2D(a, c) * PackedVector2Array([Vector2(r, 0), Vector2(-r * 0.62, r * 0.9), Vector2(-r * 0.62, -r * 0.9)]), col)
static func drawable(s: String) -> bool:
	UiKit._load()
	for ch in s: if ch != " " and not UiKit._adv.has(ch): return false
	return true
static func key_width(code: int, h: float) -> float: return h if code in ARROWS else maxf(h, UiKit.width(key_word(code), h * 0.54) + h * 0.46)

## One key cap: top left corner at, height h. Returns its width. col = enamel colour.
static func key(ci: CanvasItem, code: int, at: Vector2, h: float, col := UiKit.PAPER, w := 0.0, text := "") -> float:
	if w <= 0.0: w = key_width(code, h)
	var c := h * 0.16; var r := Rect2(at, Vector2(w, h)); UiKit.enamel(ci, UiKit.plate(Rect2(r.position + Vector2(0, h * 0.10), r.size), [c, c, c, c]), UiKit.shade(col, 0.32), {"edge": h * 0.07, "lit": false}); UiKit.enamel(ci, UiKit.plate(r, [c, c, c, c]), col, {"edge": h * 0.07, "lit": false})
	var ink := UiKit.INK if col.get_luminance() > 0.24 else UiKit.PAPER; var word := key_word(code) if text == "" else text
	if code in ARROWS and text == "": arrow(ci, r.get_center(), h * 0.26, ARROWS[code], ink)
	elif word in [",", ".", "'", ";", ":"]: # small marks, cut like the letters and large enough to tell one from the other
		var m := at + Vector2(w * 0.5, h * (0.36 if word == "'" else 0.62)); var q := h * 0.105
		if word in [";", ":", "."]: UiKit.fill(ci, p2([-q, -q, q, -q, q, q, -q, q], Transform2D(0.0, m + Vector2(0, -h * 0.26 if word != "." else 0.0))), ink)
		if word == ":": UiKit.fill(ci, p2([-q, -q, q, -q, q, q, -q, q], Transform2D(0.0, m)), ink)
		if word in [",", "'", ";"]: UiKit.fill(ci, p2([-q, -q, q, -q, q, q * 0.9, -q * 0.5, q * 2.9, -q * 1.4, q * 2.4, -q * 0.2, q, -q, q], Transform2D(0.0, m)), ink)
	elif word.length() == 1 and word in "-/": UiKit.body(ci, word, Vector2(at.x, at.y + h * 0.80), int(h * 0.9), ink, "ExtraBold", HORIZONTAL_ALIGNMENT_CENTER, w)
	elif drawable(word): UiKit.text(ci, word, Vector2(at.x + w * 0.5, at.y + h * 0.77), h * 0.54, ink, {"align": 0.5, "max_w": w - h * 0.2, "small": true})
	else: UiKit.body(ci, word, Vector2(at.x, at.y + h * 0.76), int(h * 0.7), ink, "ExtraBold", HORIZONTAL_ALIGNMENT_CENTER, w)
	return w

## A button of a gamepad as a picture of where it is, so it is right for every maker. c = centre, r = half height.
static func pad_button(ci: CanvasItem, b: int, c: Vector2, r: float, col := UiKit.PAPER, ink := UiKit.INK) -> void:
	match b:
		JOY_BUTTON_A, JOY_BUTTON_B, JOY_BUTTON_X, JOY_BUTTON_Y:
			var o: Vector2 = {JOY_BUTTON_A: Vector2.DOWN, JOY_BUTTON_B: Vector2.RIGHT, JOY_BUTTON_X: Vector2.LEFT, JOY_BUTTON_Y: Vector2.UP}[b]
			for d: Vector2 in [Vector2.DOWN, Vector2.RIGHT, Vector2.LEFT, Vector2.UP]:
				disc(ci, c + d * r * 0.62, r * 0.42, ink)
				if d == o: disc(ci, c + d * r * 0.62, r * 0.42 - 2.0, col)
				else: disc(ci, c + d * r * 0.62, r * 0.42 - r * 0.11, UiKit.PAPER)
		JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, DeviceInput.TRIGGER_L, DeviceInput.TRIGGER_R:
			var left := b == JOY_BUTTON_LEFT_SHOULDER or b == DeviceInput.TRIGGER_L; var low := b == DeviceInput.TRIGGER_L or b == DeviceInput.TRIGGER_R; var s := -1.0 if left else 1.0
			var top := [-0.9, -0.95, 0.5, -0.95, 0.95, -0.45, 0.95, -0.1, -0.9, -0.1]; var bot := [-0.9, 0.1, 0.95, 0.1, 0.8, 0.95, -0.55, 0.95]      # the bumper, and the trigger under it
			for q: Array in [[top, not low], [bot, low]]: var p := p2(q[0], Transform2D(Vector2(s * r, 0), Vector2(0, r), c)); UiKit.fill(ci, p, ink); UiKit.fill(ci, p2(q[0], Transform2D(Vector2(s * r * 0.8, 0), Vector2(0, r * 0.76), c + Vector2(0, (-0.125 if q[0] == top else 0.125) * r))), col if q[1] else UiKit.PAPER)
		JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT:
			var a: float = {JOY_BUTTON_DPAD_UP: -PI * 0.5, JOY_BUTTON_DPAD_DOWN: PI * 0.5, JOY_BUTTON_DPAD_LEFT: PI, JOY_BUTTON_DPAD_RIGHT: 0.0}[b]; var t := r * 0.32
			UiKit.fill(ci, PackedVector2Array([c + Vector2(-r, -t), c + Vector2(r, -t), c + Vector2(r, t), c + Vector2(-r, t)]), ink); UiKit.fill(ci, PackedVector2Array([c + Vector2(-t, -r), c + Vector2(t, -r), c + Vector2(t, r), c + Vector2(-t, r)]), ink); arrow(ci, c + Vector2.from_angle(a) * r * 0.62, r * 0.3, a, col)
		JOY_BUTTON_LEFT_STICK, JOY_BUTTON_RIGHT_STICK: disc(ci, c, r, ink); disc(ci, c, r * 0.8, col); disc(ci, c, r * 0.45, ink)
		_: # start and the other small ones: three bars
			UiKit.fill(ci, UiKit.plate(Rect2(c - Vector2(r, r) * 0.95, Vector2(r, r) * 1.9), [r * 0.3, r * 0.3, r * 0.3, r * 0.3]), ink)
			for i in 3: UiKit.fill(ci, UiKit.plate(Rect2(c.x - r * 0.5, c.y - r * 0.45 + i * r * 0.36, r, r * 0.17)), col)

## A row of prompts: [[what, "WORD"], ...]. what = [key code] or [pad button] as given by App.icon(). Returns the end x.
static func prompts(ci: CanvasItem, at: Vector2, list: Array, col := UiKit.PAPER, align := 0.0) -> float:
	var h := 52.0; var total := 0.0; list = list.filter(func(q: Array) -> bool: return q[0].is_empty() or q[0][0].get("touch", "") == "")      # a finger has plates to press, it needs no list of buttons
	for q: Array in list: total += _prompt_w(q, h) + 40.0
	var x := at.x - (total - 40.0) * align
	for q: Array in list:
		for ic: Dictionary in q[0]: x += icon(ci, ic, Vector2(x, at.y), h, UiKit.TOMATO if ic.pad else UiKit.PAPER) + 8.0
		x += 6.0; UiKit.text(ci, q[1], Vector2(x, at.y + SMALL * 0.5), SMALL, col, {"small": true}); x += UiKit.width(q[1], SMALL) + 40.0
	return x - 40.0
static func _prompt_w(q: Array, h: float) -> float:
	var w := 6.0 + UiKit.width(q[1], SMALL)
	for ic: Dictionary in q[0]: w += icon_width(ic, h) + 8.0
	return w

## One button of any device, as given by App.icon(): left end and middle of the line, height. Returns the width.
static func icon_width(ic: Dictionary, h: float) -> float: return h if ic.pad or ic.get("touch", "") != "" else key_width(ic.code, h)
static func icon(ci: CanvasItem, ic: Dictionary, at: Vector2, h: float, col := UiKit.PAPER, ink := UiKit.INK) -> float:
	if ic.get("touch", "") != "": finger(ci, at + Vector2(h * 0.5, 0), h, ic.touch, col, ink); return h
	if ic.pad: pad_button(ci, ic.code, at + Vector2(h * 0.5, 0), h * 0.5, col, ink); return h
	return key(ci, ic.code, at - Vector2(0, h * 0.52), h, col)

# ---------- fingers
const HAND := [9.6, 23, 6.6, 18.6, 3.4, 15.2, 2.6, 13.2, 4.2, 12.0, 6.4, 12.8, 8.6, 15.0, 8.6, 4.6, 9.4, 3.2, 10.6, 2.8, 11.8, 3.2, 12.6, 4.6, 12.6, 11.0, 14.6, 10.4, 16.2, 11.6, 18.0, 11.4, 19.2, 12.8, 20.8, 13.0, 21.6, 14.8, 21.4, 18.6, 19.6, 23]
## A hand that taps, slides (arrows on both sides) or goes back. c = middle, h = height.
static func finger(ci: CanvasItem, c: Vector2, h: float, what := "tap", col := UiKit.PAPER, ink := UiKit.INK) -> void:
	if what == "back": back_arrow(ci, c, h * 0.44, ink); return
	var k := h / 24.0; var o := c - Vector2(12, 11) * k; var tip := o + Vector2(10.6, 4.4) * k
	if what == "slide": for s: float in [-1.0, 1.0]: arrow(ci, tip + Vector2(s * 7.4, 0.6) * k, 2.6 * k, 0.0 if s > 0.0 else PI, ink)
	else: for i in 5: var u := Vector2.from_angle(-PI * (0.02 + i * 0.24)); stroke(ci, tip + u * 4.2 * k, tip + u * 7.4 * k, 1.7 * k, ink)
	var p := UiShape.poly(p2(HAND, Transform2D(0.0, Vector2(k, k), 0.0, o))); UiKit.shape(ci, p.backing(1.9 * k), ink); UiKit.shape(ci, p, col)
	for x: float in [14.6, 18.0]: stroke(ci, o + Vector2(x, 12.0) * k, o + Vector2(x, 16.2) * k, 1.2 * k, ink)
static func back_arrow(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	UiKit.fill(ci, p2([-1.0, 0, -0.1, -0.86, -0.1, -0.34, 1.0, -0.34, 1.0, 0.34, -0.1, 0.34, -0.1, 0.86], Transform2D(0.0, Vector2(r, r), 0.0, c)), col)
## The way back: always the same plate at the same place. A key or pad button shows which one does it.
static func back(ci: CanvasItem, r: Rect2, ic: Dictionary, hot := false) -> void:
	UiKit.enamel(ci, UiKit.plate(r, [22, 22, 22, 22]), UiKit.PICK if hot else UiKit.GLASS, {"edge": 4.0, "edge_col": UiKit.RIM, "lit": false}); var c := r.get_center(); var ink := UiKit.INK if hot else UiKit.PAPER
	if ic.get("touch", "") != "": back_arrow(ci, c, 38.0, ink); return
	back_arrow(ci, c + Vector2(0, -32), 24.0, ink); var h := 56.0; icon(ci, ic, Vector2(c.x - icon_width(ic, h) * 0.5, c.y + 26), h, UiKit.PAPER2 if not ic.pad else UiKit.TOMATO)

## The buttons the page shows in a match. Look and standard places: data/ui/touch.json, the same file the page is built with.
static var _touch := {}
static func touch_keys() -> Dictionary:
	if _touch.is_empty(): _touch = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/touch.json"))
	return _touch
## Where they are: where the player has put them (the page says so), else the standard places. Without a button for HEAVY when a swipe on ATTACK does it.
static func touch_places() -> Dictionary:
	var out := {}; var all := touch_keys(); var own := ScreenRoom.places; out["stick"] = own.get("stick", [all.stick.at[0], all.stick.at[1], all.stick.size])
	for a: String in all.keys:
		if a == "heavy" and DeviceInput.touch_swipe: continue
		var q: Dictionary = all.keys[a]; var w: Array = [q.at[0], q.at[1], q.size] if DeviceInput.touch_swipe else q.get("own", [q.at[0], q.at[1], q.size]); out[a] = own.get(a, w.slice(0, 3))
	return out
## A swipe over ATTACK to the side d, in a box of the height h. d = zero: the finger stays down
static func swipe(ci: CanvasItem, c: Vector2, h: float, d: Vector2, ink := UiKit.INK) -> void:
	var gold := Color(String(touch_keys().keys.heavy.colour))
	if d == Vector2.ZERO:
		touch_button(ci, "attack", c, h * 0.36, ink)
		for q: Array in [[h * 0.10, ink], [h * 0.055, gold]]: for i in 22: var a := -PI * 0.5 + TAU * 0.78 * i / 22.0; var b := a + TAU * 0.78 / 21.0; stroke(ci, c + Vector2.from_angle(a) * h * 0.44, c + Vector2.from_angle(b) * h * 0.44, q[0], q[1])
		return
	var side := d.x != 0.0; var o := c - d * h * (0.24 if side else 0.10); var end := c + d * h * (0.50 if side else 0.36); touch_button(ci, "attack", o, h * (0.46 if side else 0.38), ink)
	stroke(ci, o, end, h * 0.19, ink); arrow(ci, end, h * 0.29, d.angle(), ink); stroke(ci, o + d * h * 0.04, end - d * h * 0.02, h * 0.09, gold); arrow(ci, end, h * 0.19, d.angle(), gold)
static func touch_button(ci: CanvasItem, a: String, c: Vector2, r: float, ink := UiKit.INK) -> void:
	var q: Dictionary = touch_keys().keys[a]; var col := Color(String(q.colour)); disc(ci, c, r, ink); disc(ci, c, r * 0.93, col); disc(ci, c, r * 0.80, UiKit.INK)
	UiKit.fill(ci, p2(q.sign, Transform2D(0.0, Vector2(r, r) * 0.46, 0.0, c)), col)
## A stick seen from above, pushed to one side. far 1 = to the edge, 0.4 = a little.
static func stick(ci: CanvasItem, c: Vector2, r: float, d: Vector2, far := 1.0, ink := UiKit.INK, col := UiKit.PAPER) -> void:
	disc(ci, c, r, ink); disc(ci, c, r * 0.86, UiKit.PAPER2)
	if d != Vector2.ZERO and far > 0.7: arrow(ci, c - d * r * 0.42, r * 0.30, (-d).angle() + PI, ink)
	elif d != Vector2.ZERO: arrow(ci, c - d * r * 0.52, r * 0.20, d.angle(), ink)
	var q := c + d * r * 0.44 * far; disc(ci, q, r * 0.50, ink); disc(ci, q, r * 0.38, UiKit.TOMATO if far > 0.7 or d == Vector2.ZERO else UiKit.PICK2)

# ---------- lines to choose from
## A plate that can be pressed. on = chosen, in the colour col. hot = the cursor stands on it, too. Returns the colour for the words on it.
static func plate(ci: CanvasItem, r: Rect2, on: bool, col := UiKit.PICK, hot := false, cut := false) -> Color:
	var c := col if on else UiKit.GLASS; UiKit.enamel(ci, UiKit.plate(r, [0, 0, 0, 0], true, true) if not cut else UiKit.plate(r, [16, 0, 16, 0]), c, {"edge": 8.0 if hot else (5.0 if on else 3.0), "edge_col": UiKit.PAPER if hot else (UiKit.INK if on else UiKit.RIM), "lit": false}); return on_col(c)
static func on_col(c: Color) -> Color: return UiKit.PAPER if c.get_luminance() < 0.30 else UiKit.INK
## Words in the middle of a plate, one line or two.
static func label(ci: CanvasItem, r: Rect2, s: String, cap: float, col: Color, pad := 34.0) -> void:
	var w := r.size.x - pad * 2.0; var l := [s]
	if s.contains(" ") and UiKit.width(s, cap) > w: # cut at the space that leaves the two lines most alike
		var best := 1e9; var at := -1
		for i in s.length(): if s[i] == " ": var m := maxf(UiKit.width(s.substr(0, i), cap), UiKit.width(s.substr(i + 1), cap)); if m < best: best = m; at = i
		if cap * 2.35 < r.size.y: l = [s.substr(0, at), s.substr(at + 1)]
	for i in l.size(): UiKit.text(ci, l[i], Vector2(r.get_center().x, r.get_center().y + cap * 0.5 + (i - (l.size() - 1) * 0.5) * cap * 1.32), cap, col, {"align": 0.5, "max_w": w, "small": cap < 40.0})
## The two ends of a value line as places to press: left lowers, right raises.
static func ends(r: Rect2, w := 123.0) -> Array: return [Rect2(r.position, Vector2(w, r.size.y)), Rect2(r.end.x - w, r.position.y, w, r.size.y)]
## A line with a value and an arrow at each end.
static func stepper(ci: CanvasItem, r: Rect2, s: String, cap: float, ink: Color, can_l := true, can_r := true) -> void:
	var e := ends(r); var sh := r.size.y * SLANT * 0.5; pager(ci, (e[0] as Rect2).get_center() + Vector2(sh * 0.6, 0), (e[1] as Rect2).get_center() - Vector2(sh * 0.6, 0), 24.0, ink, can_l, can_r)
	if s != "": label(ci, Rect2(r.position.x + 116, r.position.y, r.size.x - 232, r.size.y), s, cap, ink, 4.0)

## A slide rule: ink rail, painted part, marks. v 0..1.
static func gauge(ci: CanvasItem, r: Rect2, v: float, col: Color, marks := 10) -> void:
	var p := UiKit.plate(r, [0, 0, 0, 0], true, true); UiKit.shape(ci, UiShape.poly(p).backing(6.0), UiKit.INK); UiKit.fill(ci, p, UiKit.GLASS); var s := r.size.y * SLANT; var w := r.size.x - s
	if v > 0.0: UiKit.fill(ci, PackedVector2Array([Vector2(r.position.x, r.end.y), Vector2(r.position.x + s, r.position.y), Vector2(r.position.x + s + w * v, r.position.y), Vector2(r.position.x + w * v, r.end.y)]), col)
	for i in range(1, marks): var x := r.position.x + w * i / marks; stroke(ci, Vector2(x + s * 0.5, r.position.y + r.size.y * 0.5), Vector2(x, r.end.y), 4.0, UiKit.INK)

## The mark of the chosen line: a plate in the accent colour that leans like the letters.
static func pick(ci: CanvasItem, r: Rect2, col: Color, edge := 7.0) -> void: UiKit.enamel(ci, UiKit.plate(r, [0, 0, 0, 0], true, true), col, {"edge": edge, "lit": false})

## Small arrows left and right of a value.
static func pager(ci: CanvasItem, l: Vector2, r: Vector2, size: float, col: Color, can_l := true, can_r := true) -> void:
	if can_l: arrow(ci, l, size, PI, col)
	if can_r: arrow(ci, r, size, 0.0, col)

## What a player holds: half a keyboard or a pad, as a small picture. c = centre, h = height.
static func device(ci: CanvasItem, dev: String, c: Vector2, h: float, col: Color, ink := UiKit.INK) -> void:
	if dev.begins_with("pad"):
		var k := h / 40.0; var o := p2([-26, -16, 26, -16, 34, -6, 38, 14, 30, 20, 16, 8, -16, 8, -30, 20, -38, 14, -34, -6], Transform2D(0.0, Vector2(k, k), 0.0, c)); UiKit.fill(ci, o, ink)
		disc(ci, c + Vector2(-19, -4) * k, 6.0 * k, col); disc(ci, c + Vector2(19, -4) * k, 6.0 * k, col); return
	if dev == "touch":
		var q := h / 36.0; UiKit.fill(ci, UiKit.plate(Rect2(c.x - 34 * q, c.y - 18 * q, 68 * q, 36 * q), [6 * q, 6 * q, 6 * q, 6 * q]), ink); UiKit.fill(ci, UiKit.plate(Rect2(c.x - 25 * q, c.y - 13 * q, 50 * q, 26 * q), [2 * q, 2 * q, 2 * q, 2 * q]), col)
		disc(ci, c + Vector2(-15, 5) * q, 5.5 * q, ink); for o: Vector2 in [Vector2(16, 5), Vector2(8, 7), Vector2(17, -4)]: disc(ci, c + o * q, 3.4 * q, ink)
		return
	var kb := h / 36.0; var left := dev != "kb2"
	UiKit.fill(ci, UiKit.plate(Rect2(c.x - 34 * kb, c.y - 18 * kb, 68 * kb, 36 * kb), [5 * kb, 5 * kb, 5 * kb, 5 * kb]), ink)
	for y in 3:
		for x in 6: UiKit.fill(ci, UiKit.plate(Rect2(c.x + (-29 + x * 10) * kb, c.y + (-13 + y * 9.6) * kb, 7.4 * kb, 7.0 * kb)), col if (x < 3) == left or dev in ["kb", "solo"] else Color(col, 0.28))

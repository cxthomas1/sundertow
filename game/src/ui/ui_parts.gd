class_name UiParts
extends RefCounted
## Bigger parts for the menus, drawn with UiKit: paper with a machine drawing, key caps, the gamepad, arrows, gauges, button prompts.
## Lengths are 1920x1080 units. Letters are never under 28 units high (capitals), except licence texts.

const SMALL := 28.0
const PENCIL := Color("#E9DBBF")          # the faint lines on the paper
const SLANT := 0.3                       # the angle of the letters: sideways per unit of height

static func p2(a: Array, xf := Transform2D()) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in range(0, a.size(), 2): p.append(xf * Vector2(a[i], a[i + 1]))
	return p
static func stroke(ci: CanvasItem, a: Vector2, b: Vector2, w: float, col: Color) -> void:
	var n := (b - a).normalized().orthogonal() * w * 0.5; UiKit.fill(ci, PackedVector2Array([a + n, b + n, b - n, a - n]), col)
static func outline(ci: CanvasItem, p: PackedVector2Array, w: float, col: Color) -> void:
	for i in p.size(): var a := p[i]; var b := p[(i + 1) % p.size()]; var d := (b - a).normalized() * w * 0.5; stroke(ci, a - d, b + d, w, col)
static func ring(ci: CanvasItem, c: Vector2, r: float, w: float, col: Color, n := 40) -> void:
	for i in n: var a := TAU * i / n; var b := TAU * (i + 1.06) / n; stroke(ci, c + Vector2.from_angle(a) * r, c + Vector2.from_angle(b) * r, w, col)
static func disc(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void: UiKit.shape(ci, UiKit._bolt_parts().face, col, Transform2D(0.0, Vector2(r, r), 0.0, c))

## A sheet of drawing paper. poly: its outline. edge: ink along the cut side(s).
static func paper(ci: CanvasItem, poly: PackedVector2Array, edge := 10.0) -> void:
	var s := UiShape.poly(poly); UiKit.shape(ci, s.backing(edge), UiKit.INK); UiKit.shape(ci, s, UiKit.PAPER)

## The left boot of the giant as an exploded drawing in pencil: four parts pulled apart along one axis, with numbers.
static func boot_drawing(ci: CanvasItem, at: Vector2, k: float, w := 4.0, col := PENCIL) -> void:
	var parts := [[HudKit.CUFF, Vector2(4, -30)], [HudKit.LEG, Vector2(0, 0)], [HudKit.TOE, Vector2(20, 2)], [HudKit.SOLE, Vector2(2, 24)]]
	UiKit.axis(ci, at + Vector2(24, -52) * k, at + Vector2(24, 104) * k, col, w); UiKit.axis(ci, at + Vector2(-24, 40) * k, at + Vector2(96, 40) * k, col, w)
	for q: Array in parts: outline(ci, p2(q[0], Transform2D(0.0, Vector2(k, k), 0.0, at + q[1] * k)), w, col)
	ring(ci, at + Vector2(21, 31) * k, 6.5 * k, w, col, 28); stroke(ci, at + Vector2(16, 33) * k, at + Vector2(26, 29) * k, w * 2.0, col)      # its bolt
	for i in 3: var y := 16.0 + i * 8.0; outline(ci, p2([30, y, 41, y + 2, 40, y + 6, 31, y + 4], Transform2D(0.0, Vector2(k, k), 0.0, at)), w, col)      # lacing
	for i in 5: stroke(ci, at + Vector2(14 + i * 10, 72) * k, at + Vector2(14 + i * 10, 78) * k, w, col)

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
static func prompts(ci: CanvasItem, at: Vector2, list: Array, col := UiKit.INK, align := 0.0) -> float:
	var h := 52.0; var total := 0.0
	for q: Array in list: total += _prompt_w(q, h) + 40.0
	var x := at.x - (total - 40.0) * align
	for q: Array in list:
		for ic: Dictionary in q[0]:
			if ic.pad: pad_button(ci, ic.code, Vector2(x + h * 0.5, at.y), h * 0.5, UiKit.TOMATO, UiKit.INK); x += h + 8.0
			else: x += key(ci, ic.code, Vector2(x, at.y - h * 0.52), h) + 8.0
		x += 6.0; UiKit.text(ci, q[1], Vector2(x, at.y + SMALL * 0.5), SMALL, col, {"small": true}); x += UiKit.width(q[1], SMALL) + 40.0
	return x - 40.0
static func _prompt_w(q: Array, h: float) -> float:
	var w := 6.0 + UiKit.width(q[1], SMALL)
	for ic: Dictionary in q[0]: w += (h if ic.pad else key_width(ic.code, h)) + 8.0
	return w

## A slide rule: ink rail, painted part, marks. v 0..1.
static func gauge(ci: CanvasItem, r: Rect2, v: float, col: Color, marks := 10) -> void:
	var p := UiKit.plate(r, [0, 0, 0, 0], true, true); UiKit.shape(ci, UiShape.poly(p).backing(6.0), UiKit.INK); UiKit.fill(ci, p, UiKit.PAPER2); var s := r.size.y * SLANT; var w := r.size.x - s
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
	var kb := h / 36.0; var left := dev != "kb2"
	UiKit.fill(ci, UiKit.plate(Rect2(c.x - 34 * kb, c.y - 18 * kb, 68 * kb, 36 * kb), [5 * kb, 5 * kb, 5 * kb, 5 * kb]), ink)
	for y in 3:
		for x in 6: UiKit.fill(ci, UiKit.plate(Rect2(c.x + (-29 + x * 10) * kb, c.y + (-13 + y * 9.6) * kb, 7.4 * kb, 7.0 * kb)), col if (x < 3) == left or dev == "kb" else Color(col, 0.28))

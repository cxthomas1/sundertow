class_name UiLogo
extends Node2D
## The title, in our lettering. The word is one part of a machine: tall at both ends, sawn through from end to end, the halves pulled apart along the cut.
## One letter is the brass bolt that holds everything: the first O from the front, its slot on the cut. A word without an O takes its I: the same bolt from the side, taller than the rest.
## The word comes from project.godot (config/name), the only place in the game where the title stands. Origin = middle of the word, about WIDE x 330 at scale 1.
const WIDE := 2060.0
const ROOM := 34.0
const CAP := 214.0
const SLOPE := 0.105                     # the saw cut, as in all our words
const SHIFT := 13.0                      # how far each half has slipped
const DEPTH := Vector2(9, 26)            # solid thickness behind the letters
const FACE_HI := Color("#FFF8E6"); const FACE_LO := Color("#FFC928"); const SIDE := Color("#E8392C"); const SIDE2 := Color("#A8142C")

static var _made := {}
var px := 1.0
var ink := HudPart.new(); var low := HudPart.new(); var high := HudPart.new(); var bolt := HudPart.new(); var axis := HudPart.new()
static func word() -> String: return String(ProjectSettings.get_setting("application/config/name", "TITLE")).to_upper()
var f := 999                             # frames since the start of the entrance

func _init() -> void:
	axis.fn = _axis; bolt.fn = _bolt
	ink.fn = func(ci: CanvasItem) -> void: _body(ci)
	low.fn = func(ci: CanvasItem) -> void: _half(ci, 1)
	high.fn = func(ci: CanvasItem) -> void: _half(ci, 0)
	for n: HudPart in [axis, ink, low, high, bolt]: add_child(n)
func redraw() -> void: px = UiKit.pixel / maxf(scale.x, 0.01); for n: HudPart in [axis, ink, low, high, bolt]: n.queue_redraw()

## Shapes, made once: {hi, lo: the two halves, all: whole word, key: the letter that is a bolt, o: middle of the bolt, r: its radius or half the width of the shank, screw: outline from the side, w: width}
static func build() -> Dictionary:
	if not _made.is_empty(): return _made
	var name := word(); var l := UiKit.line(name, 14.0); var at := name.find("I") if not name.contains("O") else -1
	if at >= 0:                                                 # room for the bolt from the side
		for i in l[0].size(): l[0][i][1] += 0.0 if i < at else (ROOM if i == at else ROOM * 2.0)
		l[1] += ROOM * 2.0
	var cap := minf(CAP, WIDE * UiKit.CAP * 1000.0 / maxf(l[1], 1.0)); var k := cap / UiKit.CAP / 1000.0; var w: float = l[1] * k
	var key := "O" if name.contains("O") else ("I" if name.contains("I") else ""); var all := []; var o := Vector2.ZERO; var r := 0.0; var found := false; var screw := PackedVector2Array()
	for g: Array in l[0]:
		var s := UiKit.glyph(g[0], true); if s == null: continue
		if g[0] == key and not found:
			var b := s.bounds; found = true; o = _bend(Vector2((g[1] + b.get_center().x) * k, cap * 0.5), w, cap)
			if key == "O": r = cap * 0.5
			else: r = b.size.x * k * 0.58; screw = _screw(o.x, _bend(Vector2((g[1] + b.get_center().x) * k, 0.0), w, cap).y, _bend(Vector2((g[1] + b.get_center().x) * k, cap), w, cap).y, r); all.append(screw)
			continue
		for q in s.loops:
			var p := PackedVector2Array(); for v in q: p.append(_bend(Vector2((g[1] + v.x) * k, v.y * k), w, cap))
			p.reverse(); all.append(p)
	var letters := UiShape.from(all.filter(func(p: PackedVector2Array) -> bool: return p != screw)); var a := Vector2(-w * 0.5, w * 0.5 * SLOPE + 6.0); var b := Vector2(w * 0.5, -w * 0.5 * SLOPE + 6.0); var h := letters.split(a, b, 9.0)
	if key == "O": o.y = lerpf(o.y, a.y + (b.y - a.y) * (o.x + w * 0.5) / w, 0.5)
	_made = {"all": UiShape.from(all), "hi": h[0], "lo": h[1], "key": key, "o": o, "r": r, "w": w}
	if not screw.is_empty(): _made.screw = UiShape.poly(screw)
	for s: UiShape in h: for e: float in [6.0, 20.0]: s.backing(e)
	return _made
## A bolt from the side as tall as a letter: threaded shank between y = low and y = top, the head stands above the row. rr = half the width of the shank.
static func _screw(x: float, low: float, top: float, rr: float) -> PackedVector2Array:
	var l := PackedVector2Array([Vector2(x - rr * 0.62, low)]); var r := PackedVector2Array([Vector2(x + rr * 0.62, low)]); var neck := top + 4.0; var n := 7; var p := (low - 14.0 - neck) / n
	for i in n:
		var y := low - 14.0 - p * i
		l.append(Vector2(x - rr, y)); l.append(Vector2(x - rr * 0.80, y - p * 0.5)); r.append(Vector2(x + rr * 0.80, y)); r.append(Vector2(x + rr, y - p * 0.5))
	var hw := rr * 2.05; var hh := rr * 1.75
	l.append_array([Vector2(x - rr * 0.9, neck), Vector2(x - hw, neck), Vector2(x - hw, neck - hh * 0.55), Vector2(x - hw * 0.62, neck - hh)])
	r.append_array([Vector2(x + rr * 0.9, neck), Vector2(x + hw, neck), Vector2(x + hw, neck - hh * 0.55), Vector2(x + hw * 0.62, neck - hh)])
	r.reverse(); l.append_array(r); return l
## Tall ends, low middle: x 0..w, y up from the base line. Returns a point with the middle of the word at 0, 0 and y down.
static func _bend(p: Vector2, w: float, cap := CAP) -> Vector2:
	var u := p.x / w * 2.0 - 1.0; var v := p.y / cap; var e := u * u; var top := CAP * (0.42 + 0.36 * e); var bot := CAP * (0.42 + 0.16 * e)
	return Vector2(p.x - w * 0.5, lerpf(bot, -top, v))

func tick() -> void:
	if f > 60: return
	f += 1; _place()
	if f == 9: low.queue_redraw(); high.queue_redraw()
	if f <= 33: bolt.queue_redraw()
func enter() -> void: f = 0; _place(); redraw()
func _place() -> void:
	var run := Vector2(1, -SLOPE).normalized(); var k := UiKit.away(f, 9) * 1900.0 + UiKit.knock(f - 9) * 16.0
	high.position = -run * k; low.position = run * k; ink.visible = f >= 9; axis.visible = f >= 9; bolt.visible = f >= 12

func _off(i: int) -> Vector2: return Vector2(1, -SLOPE).normalized() * (SHIFT if i == 1 else -SHIFT)
func _body(ci: CanvasItem) -> void:                             # one solid ink body behind both halves
	var m := build(); var n := 9
	for i in n + 1:
		for h in 2: UiKit.shape(ci, (m.lo if h == 1 else m.hi).backing(20.0), UiKit.INK, Transform2D(0.0, _off(h) + DEPTH * (1.0 - i / float(n))), px)
	UiKit.shape(ci, (m.all as UiShape).backing(20.0), UiKit.INK, Transform2D(), px)      # closes the holes in D and R
	for h in 2: _side(ci, m, h)
func _side(ci: CanvasItem, m: Dictionary, h: int) -> void:
	for i in 9: UiKit.shape(ci, (m.lo if h == 1 else m.hi).backing(6.0), SIDE2 if i < 3 else SIDE, Transform2D(0.0, _off(h) + DEPTH * (1.0 - i / 9.0)), px)
func _half(ci: CanvasItem, h: int) -> void:
	var m := build(); var s: UiShape = m.lo if h == 1 else m.hi; var o := _off(h)
	if f < 9: UiKit.shape(ci, s.backing(20.0), UiKit.INK, Transform2D(0.0, o), px); _side(ci, m, h)      # on its way in, every half carries its own thickness
	UiKit.shape(ci, s.backing(6.0), UiKit.INK, Transform2D(0.0, o), px); UiKit.shape(ci, s, FACE_HI if h == 0 else FACE_LO, Transform2D(0.0, o), px)
func _bolt(ci: CanvasItem) -> void:
	var m := build(); if m.key == "": return
	if m.key == "I": _side_bolt(ci, m); return
	var k := UiKit.away(f - 12, 10); var r: float = m.r * (1.0 + k * 0.8); var turn := -atan(SLOPE) - k * 5.0; var o: Vector2 = m.o
	var n := 9
	for i in n + 1: UiKit.shape(ci, UiKit._bolt_parts().face, UiKit.INK, Transform2D(0.0, Vector2(r + 20.0, r + 20.0), 0.0, o + DEPTH * (1.0 - i / float(n))), px)
	for i in n: UiKit.shape(ci, UiKit._bolt_parts().face, SIDE2 if i < 3 else SIDE, Transform2D(0.0, Vector2(r + 6.0, r + 6.0), 0.0, o + DEPTH * (1.0 - i / float(n))), px)
	UiKit.bolt(ci, o, r, turn, 7.0, px)
	if f >= 22 and f < 30: UiKit.fill(ci, UiKit.star(o + Vector2(-r * 0.4, -r * 0.5), 150.0 - (f - 22) * 14.0, 4, 0.1, 0.3), UiKit.PAPER, px)
## The I: it comes down from above, turning, and the threads run round the shank while it turns.
func _side_bolt(ci: CanvasItem, m: Dictionary) -> void:
	var s: UiShape = m.screw; var k := UiKit.away(f - 12, 12); var at := Vector2(0, -k * 700.0); var n := 9; var b := s.bounds; var x: float = m.o.x; var rr: float = m.r; var low := b.end.y; var top := b.position.y; var hh := rr * 1.75; var neck := top + hh
	for i in n + 1: UiKit.shape(ci, s.backing(28.0), UiKit.INK, Transform2D(0.0, at + DEPTH * (1.0 - i / float(n))), px)
	for i in n: UiKit.shape(ci, s.backing(6.0), SIDE2 if i < 3 else SIDE, Transform2D(0.0, at + DEPTH * (1.0 - i / float(n))), px)
	var x0 := Transform2D(0.0, at); UiKit.shape(ci, s.backing(6.0), UiKit.INK, x0, px); UiKit.shape(ci, s, UiKit.BRASS, x0, px)
	var dark := s.split(Vector2(x + rr * 0.42, top - 60.0), Vector2(x + rr * 0.42, low + 60.0)); UiKit.shape(ci, dark[0] if dark[0].bounds.get_center().x > dark[1].bounds.get_center().x else dark[1], UiKit.BRASS_LO, x0, px)
	var p := (low - 14.0 - neck - 0.0) / 7.0
	for i in 7:                                                 # threads: dark groove, light lip
		var y := low - 14.0 - p * i
		UiKit.fill(ci, x0 * PackedVector2Array([Vector2(x - rr, y - 1.0), Vector2(x + rr, y - p * 0.5 - 1.0), Vector2(x + rr, y - p * 0.5 + 6.0), Vector2(x - rr, y + 6.0)]), UiKit.INK, px)
		UiKit.fill(ci, x0 * PackedVector2Array([Vector2(x - rr + 5.0, y - 9.0), Vector2(x - rr * 0.1, y - p * 0.26 - 7.0), Vector2(x - rr * 0.1, y - p * 0.26 - 2.0), Vector2(x - rr + 5.0, y - 3.0)]), UiKit.BRASS_HI, px)
	var hw := rr * 2.05
	UiKit.fill(ci, x0 * PackedVector2Array([Vector2(x - hw * 0.84, neck - hh * 0.60), Vector2(x - hw * 0.55, neck - hh * 0.90), Vector2(x + hw * 0.02, neck - hh * 0.90), Vector2(x - hw * 0.22, neck - hh * 0.60)]), UiKit.BRASS_HI, px)
	UiKit.fill(ci, x0 * PackedVector2Array([Vector2(x - hw, neck - 5.0), Vector2(x + hw, neck - 5.0), Vector2(x + hw, neck + 3.0), Vector2(x - hw, neck + 3.0)]), UiKit.INK, px)
	var sl := cos(k * 9.0 + 1.1) * hw * 0.5; UiKit.fill(ci, x0 * PackedVector2Array([Vector2(x + sl - 9.0, neck - hh - 8.0), Vector2(x + sl + 9.0, neck - hh - 8.0), Vector2(x + sl + 9.0, neck - hh * 0.62), Vector2(x + sl - 9.0, neck - hh * 0.62)]), UiKit.INK, px)
	if f >= 24 and f < 32: UiKit.fill(ci, UiKit.star(Vector2(x, neck - hh * 0.5), 170.0 - (f - 24) * 15.0, 4, 0.1, 0.3), UiKit.PAPER, px)

func _axis(ci: CanvasItem) -> void:
	var m := build(); var run := Vector2(1, -SLOPE).normalized(); var c := Vector2(0, 6)
	for s: float in [-1.0, 1.0]: UiKit.axis(ci, c + run * s * (m.w * 0.5 + 62.0), c + run * s * 1300.0, UiKit.INK, 5.0, px)

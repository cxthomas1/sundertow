class_name UiLogo
extends Node2D
## SUNDERTOW, the lettering. The word is one part of a machine: tall at both ends, sawn through from end to end, the halves pulled apart along the cut.
## The O is the brass bolt that holds everything, and its slot lies on the cut. Origin = middle of the word, about 1500 x 330 at scale 1.
const WORD := "SUNDERTOW"
const CAP := 214.0
const SLOPE := 0.105                     # the saw cut, as in all our words
const SHIFT := 13.0                      # how far each half has slipped
const DEPTH := Vector2(9, 26)            # solid thickness behind the letters
const FACE_HI := Color("#FFF8E6"); const FACE_LO := Color("#FFC928"); const SIDE := Color("#E8392C"); const SIDE2 := Color("#A8142C")

static var _made := {}
var px := 1.0
var ink := HudPart.new(); var low := HudPart.new(); var high := HudPart.new(); var bolt := HudPart.new(); var axis := HudPart.new()
var f := 999                             # frames since the start of the entrance

func _init() -> void:
	axis.fn = _axis; bolt.fn = _bolt
	ink.fn = func(ci: CanvasItem) -> void: _body(ci)
	low.fn = func(ci: CanvasItem) -> void: _half(ci, 1)
	high.fn = func(ci: CanvasItem) -> void: _half(ci, 0)
	for n: HudPart in [axis, ink, low, high, bolt]: add_child(n)
func redraw() -> void: px = UiKit.pixel / maxf(scale.x, 0.01); for n: HudPart in [axis, ink, low, high, bolt]: n.queue_redraw()

## Shapes, made once: {hi, lo: the two halves, all: whole word, o: middle of the bolt, r: its radius, w: width}
static func build() -> Dictionary:
	if not _made.is_empty(): return _made
	var l := UiKit.line(WORD, 14.0); var k := CAP / UiKit.CAP / 1000.0; var w: float = l[1] * k; var all := []; var o := Vector2.ZERO; var r := 0.0
	for g: Array in l[0]:
		var s := UiKit.glyph(g[0], true); if s == null: continue
		if g[0] == "O": var b := s.bounds; var c := _bend(Vector2((g[1] + b.get_center().x) * k, CAP * 0.5), w); o = c; r = CAP * 0.5; continue
		for q in s.loops:
			var p := PackedVector2Array(); for v in q: p.append(_bend(Vector2((g[1] + v.x) * k, v.y * k), w))
			p.reverse(); all.append(p)
	var whole := UiShape.from(all); var a := Vector2(-w * 0.5, w * 0.5 * SLOPE + 6.0); var b := Vector2(w * 0.5, -w * 0.5 * SLOPE + 6.0); var h := whole.split(a, b, 9.0)
	o.y = lerpf(o.y, a.y + (b.y - a.y) * (o.x + w * 0.5) / w, 0.5)
	_made = {"all": whole, "hi": h[0], "lo": h[1], "o": o, "r": r, "w": w}
	for s: UiShape in h: for e: float in [6.0, 20.0]: s.backing(e)
	return _made
## Tall ends, low middle: x 0..w, y up from the base line. Returns a point with the middle of the word at 0, 0 and y down.
static func _bend(p: Vector2, w: float) -> Vector2:
	var u := p.x / w * 2.0 - 1.0; var v := p.y / CAP; var e := u * u; var top := CAP * (0.42 + 0.36 * e); var bot := CAP * (0.42 + 0.16 * e)
	return Vector2(p.x - w * 0.5, lerpf(bot, -top, v))

func tick() -> void:
	if f > 60: return
	f += 1; _place()
	if f == 9: low.queue_redraw(); high.queue_redraw()
	if f <= 31: bolt.queue_redraw()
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
	var m := build(); var k := UiKit.away(f - 12, 10); var r: float = m.r * (1.0 + k * 0.8); var turn := -atan(SLOPE) - k * 5.0; var o: Vector2 = m.o
	var n := 9
	for i in n + 1: UiKit.shape(ci, UiKit._bolt_parts().face, UiKit.INK, Transform2D(0.0, Vector2(r + 20.0, r + 20.0), 0.0, o + DEPTH * (1.0 - i / float(n))), px)
	for i in n: UiKit.shape(ci, UiKit._bolt_parts().face, SIDE2 if i < 3 else SIDE, Transform2D(0.0, Vector2(r + 6.0, r + 6.0), 0.0, o + DEPTH * (1.0 - i / float(n))), px)
	UiKit.bolt(ci, o, r, turn, 7.0, px)
	if f >= 22 and f < 30: UiKit.fill(ci, UiKit.star(o + Vector2(-r * 0.4, -r * 0.5), 150.0 - (f - 22) * 14.0, 4, 0.1, 0.3), UiKit.PAPER, px)
func _axis(ci: CanvasItem) -> void:
	var m := build(); var run := Vector2(1, -SLOPE).normalized(); var c := Vector2(0, 6)
	for s: float in [-1.0, 1.0]: UiKit.axis(ci, c + run * s * (m.w * 0.5 + 62.0), c + run * s * 1300.0, UiKit.INK, 5.0, px)

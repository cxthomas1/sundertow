class_name HudKit
extends RefCounted
## The small window that shows what is special about a fighter. One drawing per fighter id, read from SimFighter.vars. Box: 64 x 64, origin top left.

static func has(id: String) -> bool: return id == "skip"
static func state(id: String, vars: Dictionary) -> int:
	match id:
		"skip": return 1 if vars.get("boot", true) else 0
	return 0
static func tile_color(id: String, vars: Dictionary) -> Color:
	return UiKit.PAPER if id != "skip" or vars.get("boot", true) else UiKit.INK2

static func draw(ci: CanvasItem, id: String, pal: int, vars: Dictionary, o: Vector2, px: float) -> void:
	match id:
		"skip": _boot(ci, vars.get("boot", true), pal, o, px)

const CUFF := [9, 3, 35, 0, 37, 12, 11, 15]
const LEG := [12, 14.5, 35, 12, 38, 27, 47, 30, 42, 47, 12, 47]
const TOE := [46, 29.5, 58, 35, 62, 47, 41, 47]
const SOLE := [9, 46, 64, 46, 64, 55, 32, 55, 30, 60, 9, 60]
static func _p(a: Array, o: Vector2) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in range(0, a.size(), 2): p.append(o + Vector2(a[i], a[i + 1]))
	return p
## A paint colour of the fighter's costume, by its name in the model file.
static func paint(id: String, pal: int, material: String, fallback: Color) -> Color:
	var m: Dictionary = FighterModel.load_model(id).meta; var i: int = m.get("mat_names", []).find(material); var ps: Array = m.get("palettes", [])
	if i < 0 or ps.is_empty(): return fallback
	var b: Array = ps[pal % ps.size()].materials[i].base; return Color(b[0], b[1], b[2]).linear_to_srgb()
static func _boot(ci: CanvasItem, on: bool, pal: int, o: Vector2, px: float) -> void:
	if on:
		var c := paint("skip", pal, "yellow", Color("#FFC928")); var lace := paint("skip", pal, "red", UiKit.TOMATO)
		for a: Array in [CUFF, LEG, TOE, SOLE]: UiKit.shape(ci, UiShape.poly(_p(a, o)).backing(3.0), UiKit.INK, Transform2D(), px)
		UiKit.fill(ci, _p(LEG, o), c, px); UiKit.fill(ci, _p([28, 13, 35, 12, 38, 27, 47, 30, 42, 47, 30, 47, 34, 32], o), UiKit.shade(c, 0.24), px)
		UiKit.fill(ci, _p(TOE, o), Color("#CDEBF2"), px); UiKit.fill(ci, _p(CUFF, o), UiKit.PAPER, px); UiKit.fill(ci, _p(SOLE, o), Color("#38405A"), px)
		UiKit.fill(ci, _p([34, 14, 42, 17, 41, 23, 36, 22], o), lace, px); UiKit.fill(ci, _p([38, 25, 46, 27, 45, 31, 39, 30], o), lace, px)
		UiKit.bolt(ci, o + Vector2(21, 31), 6.0, -0.4, 2.0, px)
	else:                                                        # a missing part: the drawing shows only where it belongs, in broken lines
		var whole := _p([9, 3, 35, 0, 37, 12, 36, 16, 38, 27, 47, 30, 58, 35, 62, 46, 64, 46, 64, 55, 32, 55, 30, 60, 9, 60, 9, 46, 12, 46, 12, 15, 10, 15], o)
		for i in whole.size():
			var a := whole[i]; var b := whole[(i + 1) % whole.size()]; var d := (b - a).normalized(); var n := d.orthogonal() * 1.6; var l := a.distance_to(b); var k := maxi(1, roundi(l / 10.0)); var st := l / k
			for j in k: var u := a + d * (j * st + st * 0.14); var v := a + d * (j * st + st * 0.78); UiKit.fill(ci, PackedVector2Array([u + n, v + n, v - n, u - n]), UiKit.PAPER, px)

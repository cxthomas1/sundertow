class_name HudBanner
extends Node2D
## Announcements. A word is a part of the machine: sawn in two along one line, the halves slide in for 8 frames, stop dead and lock. They leave the same way.
## show_word(id): READY, GO, FINAL STOCK, SUDDEN DEATH, TIME, GAME.
const SAW := 0.105                       # slope of the cut through the word
const DEF := {
	"ready": {"text": "READY", "cap": 176.0, "at": Vector2(960, 392), "life": 112, "style": "cut"},
	"go": {"text": "GO!", "cap": 232.0, "at": Vector2(960, 392), "life": 44, "style": "slam"},
	"final": {"text": "LAST BOLT", "cap": 60.0, "at": Vector2(960, 170), "life": 100, "style": "strip"},
	"sudden": {"text": "LAST LEGS", "cap": 130.0, "at": Vector2(960, 392), "life": 80, "style": "cut"},
	"time": {"text": "TIME!", "cap": 216.0, "at": Vector2(960, 400), "life": 9999, "style": "band"},
	"game": {"text": "TOPPLED!", "cap": 216.0, "at": Vector2(960, 400), "life": 9999, "style": "band"}}
var px := 1.0
var middle := Vector2(960, 540)         # of the window: wider or taller than 16:9 on a phone or tablet (Hud)
var id := ""; var f := -1; var who := ""; var who_col := Color.WHITE
var _words := {}
var back := HudPart.new(); var low_ink := HudPart.new(); var high_ink := HudPart.new(); var low := HudPart.new(); var high := HudPart.new(); var front := HudPart.new()

func _init() -> void:
	back.fn = _back; front.fn = _front
	low.fn = func(ci: CanvasItem) -> void: _half(ci, false)
	high.fn = func(ci: CanvasItem) -> void: _half(ci, true)
	low_ink.fn = func(ci: CanvasItem) -> void: _half_ink(ci, false)
	high_ink.fn = func(ci: CanvasItem) -> void: _half_ink(ci, true)
	for n: HudPart in [back, low_ink, high_ink, low, high, front]: add_child(n)
	visible = false
## Cut all words once, on the loading screen.
func warm() -> void: for k: String in DEF: _word(k)
func redraw() -> void: for n: HudPart in [back, low_ink, high_ink, low, high, front]: n.queue_redraw()
func show_word(which: String, sub := "", sub_col := Color.WHITE) -> void: id = which; f = 0; who = sub; who_col = sub_col; visible = true; redraw(); _place()
func stop() -> void: id = ""; f = -1; visible = false
func leaving() -> bool: return id != "" and f > DEF[id].life

func tick() -> void:
	if id == "": return
	f += 1; var d: Dictionary = DEF[id]
	if f > int(d.life) + UiKit.SLIDE + 1: stop(); return
	_place(); var out: bool = f >= int(d.life)          # drawn again only while something in the layer moves
	if out or f <= {"cut": 6, "slam": 17, "strip": 9, "band": 9}[d.style]: back.queue_redraw()
	if out or (f >= 6 and f <= {"cut": 17, "slam": 0, "strip": 8, "band": 38}[d.style]): front.queue_redraw()

func _word(k: String) -> Dictionary:
	if not _words.has(k):
		var d: Dictionary = DEF[k]; var s := UiKit.word(d.text, d.cap); var w := s.bounds.size.x; var a := Vector2(0, -float(d.cap) * 0.5 + w * SAW * 0.5); var b := Vector2(w, -float(d.cap) * 0.5 - w * SAW * 0.5)
		if d.style == "strip": a.y = -float(d.cap) * 0.5; b.y = a.y
		var h := s.split(a, b, 5.0); _words[k] = {"all": s, "w": w, "hi": h[0], "lo": h[1], "a": a, "b": b}
		for q: UiShape in h: q.backing(_edge(d))
		if d.style == "slam": var e := _edge(d); _words[k].rim = s.backing(e + 17.0).split(a, b); _words[k].key = s.backing(e + 8.0).split(a, b)      # key line, cut like the word
	return _words[k]
func _edge(d: Dictionary) -> float: return clampf(float(d.cap) * 0.058, 7.0, 14.0)

# Where the halves are this frame. They run along the saw cut.
func _place() -> void:
	var d: Dictionary = DEF[id]; var w := _word(id); var at: Vector2 = d.at - Vector2(w.w * 0.5, -float(d.cap) * 0.5); var out := f - int(d.life); var run := Vector2(1, -SAW).normalized()
	position = middle - Vector2(960, 540); low.scale = Vector2.ONE; high.scale = Vector2.ONE; high.modulate = Color.WHITE; low.modulate = Color.WHITE
	match String(d.style):
		"cut":
			var k := UiKit.away(f) * 1750.0; var n := UiKit.knock(f - UiKit.SLIDE) * 14.0
			if out > 0: k = -pow(out / float(UiKit.SLIDE), 1.6) * 1900.0
			high.position = at - run * (k + n); low.position = at + run * (k + n)
		"slam":                                                  # comes from in front: big, then dead stop
			var s := 1.0 + UiKit.away(f, 5) * 1.5 + UiKit.knock(f - 5) * 0.045; var c: Vector2 = d.at; var o := Vector2.ZERO
			if out > 0: o = run * pow(out / float(UiKit.SLIDE), 1.6) * 1900.0
			for h: HudPart in [high, low]: h.scale = Vector2(s, s); h.position = c + (at - c) * s
			high.position += o; low.position -= o
		"strip", "band":
			var k := UiKit.away(f - 3) * 1500.0; var n := UiKit.knock(f - 3 - UiKit.SLIDE) * 10.0
			if out > 0: k = -pow(out / float(UiKit.SLIDE), 1.6) * 1900.0
			if who != "" and d.style == "strip": at.x += _chip() * 0.5
			high.position = at - Vector2(k + n, 0); low.position = at + Vector2(k + n, 0)
	low_ink.transform = low.transform; high_ink.transform = high.transform

func _faces() -> Array:
	match id:
		"go": return [UiKit.TOMATO, UiKit.TOMATO2.lerp(UiKit.TOMATO, 0.45)]
		"sudden": return [UiKit.TOMATO, UiKit.TOMATO2]
	return [UiKit.PAPER, UiKit.PAPER2]
func _chip() -> float: return UiKit.width(who, 32.0) + 40.0 if who != "" else 0.0
func _half_ink(ci: CanvasItem, up: bool) -> void:
	if id == "": return
	var d: Dictionary = DEF[id]; var w := _word(id); var s: UiShape = w.hi if up else w.lo; var e := _edge(d)
	if d.style == "slam":                                          # ink, a cream key line, ink
		var i := 0 if up else 1
		UiKit.shape(ci, w.rim[i], UiKit.INK, Transform2D(), px); UiKit.shape(ci, w.key[i], UiKit.PAPER, Transform2D(), px); UiKit.shape(ci, s.backing(e), UiKit.INK, Transform2D(), px); return
	UiKit.shape(ci, s.backing(e), UiKit.INK, Transform2D(0.0, Vector2(e * 0.5, e * 0.8)), px); UiKit.shape(ci, s.backing(e), UiKit.INK, Transform2D(), px)
func _half(ci: CanvasItem, up: bool) -> void:
	if id == "": return
	var d: Dictionary = DEF[id]; var w := _word(id); var s: UiShape = w.hi if up else w.lo; var c: Array = _faces()
	UiKit.shape(ci, s, c[0] if up else c[1], Transform2D(), px)

func _back(ci: CanvasItem) -> void:
	if id == "": return
	var d: Dictionary = DEF[id]; var w := _word(id); var c: Vector2 = d.at; var out := f - int(d.life)
	match String(d.style):
		"cut":                                                   # the axis the halves run on, drawn out from the middle
			var L := 1100.0 * clampf(f / 5.0, 0.0, 1.0); var u := Vector2(1, -SAW).normalized()
			if out > 4: return
			for s: float in [-1.0, 1.0]: UiKit.axis(ci, c + u * s * (w.w * 0.5 + 60.0), c + u * s * maxf(L, w.w * 0.5 + 60.0), UiKit.INK, 4.0, px)
		"slam":
			if f >= 4 and f < 16: _knock_lines(ci, c, w.w * 0.5 + 70.0, float(d.cap) * 0.5 + 50.0, f - 4)
		"strip":
			var k := UiKit.away(f) if out <= 0 else pow(out / float(UiKit.SLIDE), 1.6); var hw: float = w.w * 0.5 + 54.0; c.x += _chip() * 0.5; var p := UiKit.plate(Rect2(c.x - hw, c.y - 51, hw * 2, 102), [0, 0, 0, 0], true, true)
			UiKit.enamel(ci, Transform2D(0.0, Vector2(k * (2000.0 if out <= 0 else -2000.0), 0)) * p, UiKit.TOMATO, {"lit": false, "split": 0.5}, px)
		"band":
			var k := UiKit.away(f) * 2300.0; var u := Vector2(1, -SAW).normalized(); var n := u.orthogonal(); var hh := 178.0
			for s: float in [-1.0, 1.0]:                          # upper and lower blade meet on the saw line
				var o := c + u * k * s; var pts := PackedVector2Array([o - u * 1400.0, o + u * 1400.0, o + u * 1400.0 - n * hh * s, o - u * 1400.0 - n * hh * s])
				UiKit.enamel(ci, pts, UiKit.TOMATO if s > 0.0 else UiKit.TOMATO2.lerp(UiKit.TOMATO, 0.35), {"edge": 9.0, "lit": false}, px)

func _knock_lines(ci: CanvasItem, c: Vector2, rx: float, ry: float, k: int) -> void:
	for i in 14:
		var a := TAU * (i + 0.35 * ((i * 7) % 3)) / 14.0; var u := Vector2(cos(a), sin(a) * 0.8).normalized(); var r := Vector2(cos(a) * rx, sin(a) * ry).length() + 24.0 + k * 13.0; var l := (130.0 + 60.0 * (i % 3)) * (1.0 - k / 12.0) * (0.45 if sin(a) > 0.15 else 1.0);     # short towards the fighters
		var n := u.orthogonal() * (11.0 - k * 0.7)
		UiKit.fill(ci, PackedVector2Array([c + u * r + n, c + u * (r + l), c + u * r - n]), UiKit.INK, px)

func _front(ci: CanvasItem) -> void:
	if id == "": return
	var d: Dictionary = DEF[id]; var w := _word(id); var c: Vector2 = d.at; var out := f - int(d.life); var lock := f - UiKit.SLIDE
	if String(d.style) == "cut" and lock >= 0 and out <= 0:       # two bolts hold the halves together
		var u := Vector2(1, -SAW).normalized(); var k := maxf(0.0, 1.0 - lock / 6.0)
		for s: float in [-1.0, 1.0]:
			var b: Vector2 = c + u * s * (w.w * 0.5 + 46.0); UiKit.bolt(ci, b, 21.0 + 30.0 * k, -0.35 - k * 5.0 * s, 6.0, px)
			if lock < 7: UiKit.fill(ci, UiKit.star(b, 96.0 - lock * 9.0, 4, 0.12, 0.3), Color(UiKit.PAPER, 1.0), px)
	if who != "" and String(d.style) == "strip" and f > 6 and out <= 0:
		var cw := _chip(); var x: float = c.x + cw * 0.5 - w.w * 0.5 - 20.0; UiKit.enamel(ci, UiKit.plate(Rect2(x - cw - 12, c.y - 32, cw, 64), [0, 0, 0, 0], true, true), who_col, {"lit": false}, px); UiKit.text(ci, who, Vector2(x - cw * 0.5 - 12, c.y + 16), 32.0, UiKit.INK, {"align": 0.5}, px)
	if who != "" and String(d.style) == "band" and f > 26:        # the winner, on a plate that drops from the word
		var k := UiKit.away(f - 26) * 900.0; var cw := UiKit.width(who, 58.0) + 120.0; var y := 902.0; UiKit.enamel(ci, UiKit.plate(Rect2(c.x - cw * 0.5 + k, y, cw, 104), [0, 0, 0, 0], true, true), who_col, {"lit": false, "edge": 9.0}, px); UiKit.text(ci, who, Vector2(c.x + k, y + 81), 58.0, UiKit.INK, {"align": 0.5}, px)

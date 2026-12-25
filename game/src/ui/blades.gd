class_name Blades
extends Node2D
## The change between screens: two enamel plates slide in along the saw line, meet, lock, and slide apart again. The new screen is built while they are closed.
signal shut                              # closed: change what is behind

const N := 8                             # frames each way
const SAW := HudBanner.SAW
var low := HudPart.new(); var high := HudPart.new(); var bolts := HudPart.new()
var f := -1; var phase := ""             # "", close, hold, open
var col := UiKit.TOMATO; var word := ""

func _init() -> void:
	low.fn = func(ci: CanvasItem) -> void: _plate(ci, 1.0)
	high.fn = func(ci: CanvasItem) -> void: _plate(ci, -1.0)
	bolts.fn = _bolts
	for n: HudPart in [low, high, bolts]: add_child(n)
	visible = false
func busy() -> bool: return phase == "close" or phase == "hold"

func close(c: Color, w := "") -> void:
	col = c; word = w; phase = "close"; f = 0; visible = true; bolts.visible = false
	for n: HudPart in [low, high, bolts]: n.queue_redraw()
	_place(1.0)
func open() -> void: phase = "open"; f = 0; visible = true; bolts.visible = false; _place(0.0)

func tick() -> void:
	if phase == "": return
	f += 1
	match phase:
		"close":
			_place(UiKit.away(f, N))
			if f >= N: phase = "hold"; f = 0; bolts.visible = true
		"hold": if f == 2: shut.emit()
		"open":
			bolts.visible = false; _place(pow(f / float(N), 1.6))
			if f >= N: phase = ""; visible = false

func _place(k: float) -> void:
	var u := Vector2(1, -SAW).normalized(); low.position = Vector2(960, 540) + u * k * 2300.0; high.position = Vector2(960, 540) - u * k * 2300.0
func _plate(ci: CanvasItem, s: float) -> void:                # s = 1: lower blade
	var u := Vector2(1, -SAW).normalized(); var n := u.orthogonal() * -s
	var c := col if s > 0.0 else UiKit.shade(col, 0.2); UiKit.enamel(ci, PackedVector2Array([-u * 1300.0, u * 1300.0, u * 1300.0 + n * 900.0, -u * 1300.0 + n * 900.0]), c, {"edge": 9.0, "lit": false})
	for i in 3: var x := -760.0 + i * 700.0 + s * 160.0; UiKit.bolt(ci, u * x + n * 74.0, 20.0, x, 5.0)
func _bolts(ci: CanvasItem) -> void:
	var u := Vector2(1, -SAW).normalized(); var c := Vector2(960, 540)
	for s: float in [-1.0, 1.0]: UiKit.bolt(ci, c + u * s * 560.0, 58.0, -0.1, 10.0)
	if word != "": UiKit.text(ci, word, c + Vector2(0, 42), 84.0, UiKit.PAPER, {"align": 0.5, "back": UiKit.INK, "back_w": 12.0})

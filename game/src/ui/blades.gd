class_name Blades
extends Node2D
## The change between screens: two plates slide in along one slanted line, meet with a pulse of light, and slide apart again. The new screen is built while they are closed.
signal shut                              # closed: change what is behind

const N := 8                             # frames each way
const SAW := HudBanner.SAW
var low := HudPart.new(); var high := HudPart.new(); var pulse := HudPart.new()
var f := -1; var phase := ""             # "", close, hold, open
var col := UiKit.GLASS; var word := ""

func _init() -> void:
	low.fn = func(ci: CanvasItem) -> void: _plate(ci, 1.0)
	high.fn = func(ci: CanvasItem) -> void: _plate(ci, -1.0)
	pulse.fn = _pulse
	for n: HudPart in [low, high, pulse]: add_child(n)
	visible = false
func busy() -> bool: return phase == "close" or phase == "hold"

func close(c: Color, w := "") -> void:
	col = c; word = w; phase = "close"; f = 0; visible = true; pulse.visible = false
	for n: HudPart in [low, high, pulse]: n.queue_redraw()
	_place(1.0)
func open() -> void: phase = "open"; f = 0; visible = true; pulse.visible = false; _place(0.0)

func tick() -> void:
	if phase == "": return
	f += 1
	match phase:
		"close":
			_place(UiKit.away(f, N))
			if f >= N: phase = "hold"; f = 0; pulse.visible = true
		"hold": if f == 2: shut.emit()
		"open":
			pulse.visible = false; _place(pow(f / float(N), 1.6))
			if f >= N: phase = ""; visible = false

func _place(k: float) -> void:
	var u := Vector2(1, -SAW).normalized(); low.position = Vector2(960, 540) + u * k * 2300.0; high.position = Vector2(960, 540) - u * k * 2300.0
func _plate(ci: CanvasItem, s: float) -> void:                # s = 1: lower blade
	var u := Vector2(1, -SAW).normalized(); var n := u.orthogonal() * -s
	var c := col if s > 0.0 else UiKit.shade(col, 0.2); UiKit.enamel(ci, PackedVector2Array([-u * 1300.0, u * 1300.0, u * 1300.0 + n * 900.0, -u * 1300.0 + n * 900.0]), c, {"edge": 9.0, "lit": false})
	UiParts.stroke(ci, -u * 1300.0 + n * 16.0, u * 1300.0 + n * 16.0, 5.0, UiKit.RIM)
func _pulse(ci: CanvasItem) -> void:
	var u := Vector2(1, -SAW).normalized(); var c := Vector2(960, 540)
	UiParts.stroke(ci, c - u * 1300.0, c + u * 1300.0, 22.0, UiKit.PAPER)
	if word != "": UiKit.text(ci, word, c + Vector2(0, 42), 84.0, UiKit.PAPER, {"align": 0.5, "back": UiKit.INK, "back_w": 12.0})

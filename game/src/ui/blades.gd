class_name Blades
extends Node2D
## The change between screens: two plates slide in along one slanted line, meet with a pulse of light, and slide apart again. The new screen is built while they are closed.
signal shut                              # closed: change what is behind

const N := 8                             # frames each way
const SAW := HudBanner.SAW
const L := 1800.0                        # half the length of the plates: wide enough for a phone in a browser window with its bars (2.8:1)
var low := HudPart.new(); var high := HudPart.new(); var pulse := HudPart.new()
var f := -1; var phase := ""             # "", close, hold, open
var col := UiKit.GLASS; var word := ""
var part := -1.0                         # 0..1: the plates stay shut because something is still being made, and this much of it is done (App). -1 = nothing to wait for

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
func open() -> void: part = -1.0; phase = "open"; f = 0; visible = true; pulse.visible = false; _place(0.0)

func tick() -> void:
	if phase == "": return
	f += 1
	match phase:
		"close":
			_place(UiKit.away(f, N))
			if f >= N: phase = "hold"; f = 0; pulse.visible = true
		"hold":
			if f == 2: shut.emit()
			if part >= 0.0 and f % 4 == 0: pulse.queue_redraw()
		"open":
			pulse.visible = false; _place(pow(f / float(N), 1.6))
			if f >= N: phase = ""; visible = false

func _place(k: float) -> void:
	var u := Vector2(1, -SAW).normalized(); low.position = Vector2(960, 540) + u * k * 3200.0; high.position = Vector2(960, 540) - u * k * 3200.0
func _plate(ci: CanvasItem, s: float) -> void:                # s = 1: lower blade
	var u := Vector2(1, -SAW).normalized(); var n := u.orthogonal() * -s
	var c := col if s > 0.0 else UiKit.shade(col, 0.2); UiKit.enamel(ci, PackedVector2Array([-u * L, u * L, u * L + n * 900.0, -u * L + n * 900.0]), c, {"edge": 9.0, "lit": false})
	UiParts.stroke(ci, -u * L + n * 16.0, u * L + n * 16.0, 5.0, UiKit.RIM)
func _pulse(ci: CanvasItem) -> void:
	var u := Vector2(1, -SAW).normalized(); var c := Vector2(960, 540)
	UiParts.stroke(ci, c - u * L, c + u * L, 22.0, UiKit.PAPER)
	if part >= 0.0: # GETTING READY and a row of cores that light up, the same signs as on the loading screen
		UiKit.text(ci, "GETTING READY", c + Vector2(0, -92), 52.0, UiKit.PAPER, {"align": 0.5, "back": UiKit.INK, "back_w": 12.0})
		for i in 7: UiParts.core(ci, c + Vector2((i - 3) * 84.0, 112.0), 27.0, part * 7.0 > i + 0.5)
	if word != "": UiKit.text(ci, word, c + Vector2(0, 42), 84.0, UiKit.PAPER, {"align": 0.5, "back": UiKit.INK, "back_w": 12.0})

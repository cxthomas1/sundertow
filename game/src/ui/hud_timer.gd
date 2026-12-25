class_name HudTimer
extends Node2D
## The match clock: a small plate that hangs from the top edge on two bolts. The last ten seconds are red and knock every second.
var px := 1.0
var body := HudPart.new(); var sec := -1; var knock_f := 99
func _init() -> void: body.fn = _body; add_child(body)
func redraw() -> void: body.queue_redraw()
func tick(frames_left: int, timed: bool) -> void:
	visible = timed
	if not timed: return
	var s := int(ceil(frames_left / 60.0))
	if s != sec:
		sec = s; body.queue_redraw()
		if s <= 10: knock_f = 0
	knock_f += 1; body.scale = Vector2.ONE * (1.0 + 0.16 * maxf(0.0, 1.0 - knock_f / 7.0))
func _body(ci: CanvasItem) -> void:
	var hot := sec <= 10; var s := "%d:%02d" % [sec / 60, sec % 60]; var cap := 40.0
	var p := UiKit.plate(Rect2(-118, -20, 236, 98), [0, 0, 16, 34]); UiKit.enamel(ci, p, UiKit.TOMATO if hot else UiKit.INK2, {"lit": false}, px)
	UiKit.bolt(ci, Vector2(-92, 18), 9.0, 0.5, 2.0, px); UiKit.bolt(ci, Vector2(92, 18), 9.0, -0.9, 2.0, px)
	# every figure has its own fixed place, so the clock never shivers
	var fw := UiKit.width("0", cap); var cw := UiKit.width(":", cap); var parts := s.split(":"); var x := -(fw * (s.length() - 1) + cw) * 0.5
	for ch in s: var w := cw if ch == ":" else fw; UiKit.text(ci, ch, Vector2(x + w * 0.5, 58), cap, UiKit.PAPER, {"align": 0.5}, px); x += w

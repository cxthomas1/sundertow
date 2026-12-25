class_name HudMarks
extends Node2D
## Marks at the fighters: the player tag over the head, and the bubble at the screen edge for a fighter outside the picture.
const MARGIN := 106.0                     # bubble centre to screen edge
const R := 58.0
var col := Color.WHITE; var tag := "P1"
var f: SimFighter; var px := 1.0
var pin := HudPart.new(); var pointer := HudPart.new(); var bubble := HudPart.new(); var arrow := HudPart.new(); var dist := HudPart.new()
var off_f := -1; var long_tag := true; var dist_seen := -1; var tag_hold := 0; var face := "_s"

func setup(fi: SimFighter, c: Color, tg: String) -> void:
	f = fi; col = c; tag = tg; pin.fn = _pin; pointer.fn = _pointer; bubble.fn = _bubble; arrow.fn = _arrow; dist.fn = _dist
	for n: HudPart in [pin, pointer, arrow, bubble, dist]: add_child(n); n.visible = false
	bubble.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func redraw() -> void: for n: HudPart in [pin, pointer, bubble, arrow, dist]: n.queue_redraw()
func hold_tag(frames: int) -> void: tag_hold = frames

## head = point over the head, mid = body centre, in HUD units. u_px = pixels per unit of the simulation.
func tick(head: Vector2, mid: Vector2, screen: Vector2, u_px: float) -> void:
	var out := mid.x < -14.0 or mid.x > screen.x + 14.0 or mid.y < -14.0 or mid.y > screen.y + 14.0
	if f.dead: pin.visible = false; pointer.visible = false; bubble.visible = false; arrow.visible = false; dist.visible = false; off_f = -1; return
	tag_hold = maxi(0, tag_hold - 1)
	# tag: the full plate while the fighter is small or has just appeared, else only the pointer
	var l := tag_hold > 0 or u_px * f.data.height < 150.0
	pin.visible = not out and l; pointer.visible = not out and not l
	var at := Vector2(roundf(clampf(head.x, 40.0, screen.x - 40.0)), roundf(maxf(head.y - 14.0, 62.0))); pin.position = at; pointer.position = at
	# bubble
	if not out: off_f = -1; bubble.visible = false; arrow.visible = false; dist.visible = false; return
	off_f += 1
	var c := Vector2(clampf(mid.x, MARGIN, screen.x - MARGIN), clampf(mid.y, MARGIN, screen.y - MARGIN)); var a := (mid - c).angle() if mid.distance_to(c) > 1.0 else 0.0
	var k: float = [0.55, 1.14, 1.06, 1.0][mini(off_f, 3)]
	bubble.visible = true; arrow.visible = true; dist.visible = true; bubble.position = c; arrow.position = c; arrow.rotation = a; bubble.scale = Vector2(k, k); arrow.scale = Vector2(k, k)
	var nf := "_s_hurt" if f.hitstun > 0 or f.tumble else "_s"
	if nf != face: face = nf; bubble.queue_redraw()
	var gap := Vector2(maxf(maxf(-mid.x, mid.x - screen.x), 0.0), maxf(maxf(-mid.y, mid.y - screen.y), 0.0)).length(); var m := maxi(1, roundi(gap / maxf(u_px, 0.1)))
	if m != dist_seen: dist_seen = m; dist.queue_redraw()
	# the number stands on the inner side of the bubble
	dist.position = c + Vector2(0, R + 40.0 if c.y < screen.y * 0.5 else -R - 14.0)

func _pin(ci: CanvasItem) -> void:
	var w := UiKit.width(tag, 23.0) + 26.0; var p := PackedVector2Array([Vector2(-w * 0.5, -48), Vector2(w * 0.5, -48), Vector2(w * 0.5, -20), Vector2(w * 0.5 - 7, -12), Vector2(12, -12), Vector2(0, 2), Vector2(-12, -12), Vector2(-w * 0.5, -12)])
	UiKit.enamel(ci, p, col, {"edge": 5.0, "lit": false}, px); UiKit.text(ci, tag, Vector2(0, -18.5), 23.0, UiKit.INK, {"align": 0.5}, px)
func _pointer(ci: CanvasItem) -> void: UiKit.enamel(ci, PackedVector2Array([Vector2(-15, -21), Vector2(15, -21), Vector2(0, 0)]), col, {"edge": 5.0, "lit": false}, px)

func _oct(r: float) -> PackedVector2Array: return UiKit.plate(Rect2(-r, -r, r * 2, r * 2), [r * 0.72, r * 0.34, r * 0.72, r * 0.34])
func _bubble(ci: CanvasItem) -> void:
	var p := _oct(R); UiKit.enamel(ci, p, UiKit.PAPER, {"edge": 6.0, "lit": false}, px); var q := _oct(R - 7.0); UiKit.enamel(ci, q, col, {"edge": 0.0, "split": 0.6, "lit": false}, px)
	var tx := UiKit.portrait(f.id, f.palette, face)
	if tx == null: return
	var o := Vector2(-R * 1.34, -R * 1.04); var sz := Vector2(R, R) * 2.12
	for g: PackedVector2Array in Geometry2D.intersect_polygons(UiKit._ccw(q), UiKit._ccw(PackedVector2Array([o, o + Vector2(sz.x, 0), o + sz, o + Vector2(0, sz.y)]))):
		var uv := PackedVector2Array()
		for v in g: uv.append((v - o) / sz)
		ci.draw_colored_polygon(g, Color.WHITE, uv, tx)
func _arrow(ci: CanvasItem) -> void: UiKit.enamel(ci, PackedVector2Array([Vector2(R - 6, -26), Vector2(R + 27, 0), Vector2(R - 6, 26)]), col, {"edge": 6.0, "lit": false}, px)
func _dist(ci: CanvasItem) -> void: UiKit.text(ci, "%d M" % dist_seen, Vector2.ZERO, 25.0, UiKit.PAPER, {"align": 0.5, "back": UiKit.INK, "back_w": 6.0}, px)

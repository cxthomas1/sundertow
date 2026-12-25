class_name UiScreen
extends Node2D
## Base of every screen. A screen gets presses (MenuInput) and mouse points, draws itself on HudPart layers and tells the App what to do next.
## Layers are redrawn only when something in them changes. t counts frames since the screen came in, out counts frames since it was told to go.

var app: App
var t := 0
var out := -1                            # -1 while the screen is in use
var leave := 0                           # frames of its own way out
var zones: Array = []                    # mouse: [[Rect2 or polygon, id], ...], back to front
var layers: Array[HudPart] = []; var _under: Array[HudPart] = []
var hovered = null

func setup(a: App, args := {}) -> void: app = a; _open(args); redraw()
func _open(_args: Dictionary) -> void: pass
func tick() -> void:
	t += 1
	if out >= 0: out += 1
	_tick()
func _tick() -> void: pass
## One press. Return true if it was used.
func press(_e: Dictionary) -> bool: return false
## The mouse is over zone id / has clicked it. where = the point.
func hover(_id: Variant, _where: Vector2) -> void: pass
func click(_id: Variant, _where: Vector2) -> void: pass
func wheel(_steps: int) -> void: pass
## Raw events before they become presses. Return true to keep them (button changes).
func raw(_e: InputEvent) -> bool: return false
func close() -> void:
	for p in _under: p.queue_free()
	_under.clear()

## Another screen lies on top (on) or has gone again.
func cover(on: bool) -> void:
	visible = not on
	for p in _under: p.visible = not on

## A drawing layer. under = behind the fighter of the title and menu.
func layer(fn: Callable, under := false) -> HudPart:
	var p := HudPart.new(); p.fn = fn
	if under: app.under.add_child(p); _under.append(p)
	else: add_child(p)
	layers.append(p); return p
func redraw() -> void: for p in layers: p.queue_redraw()

func zone_at(p: Vector2) -> Variant:
	for i in range(zones.size() - 1, -1, -1):
		var z: Array = zones[i]; if (z[0] is Rect2 and (z[0] as Rect2).has_point(p)) or (z[0] is PackedVector2Array and Geometry2D.is_point_in_polygon(p, z[0])): return z[1]
	return null
func sound(s: String) -> void: app.audio.play_ui(s)
static func step(v: int, d: int, n: int) -> int: return posmod(v + d, n)

class_name HudPart
extends Node2D
## A drawing layer: calls fn(self) when it has to be redrawn. Moving it costs nothing, redrawing does.
static var spent_usec := 0               # drawing time of all layers, for tools
static var costs := {}                    # layer -> [calls, usec, most]. Filled only when a tool sets costs["on"]
var fn := Callable()
func _draw() -> void:
	var t := Time.get_ticks_usec()
	if fn.is_valid(): fn.call(self)
	t = Time.get_ticks_usec() - t; spent_usec += t
	if costs.has("on"): var k := String(fn.get_method()); var e: Array = costs.get(k, [0, 0, 0]); costs[k] = [e[0] + 1, e[1] + t, maxi(e[2], t)]

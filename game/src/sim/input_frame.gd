class_name InputFrame
extends RefCounted
## One fighter's controls for one tick. Only what is held: the simulation finds the presses itself.

var stick := Vector2.ZERO    # -1..1, y up
var cstick := Vector2.ZERO
var attack := false
var special := false
var jump := false
var shield := false
var grab := false
var taunt := false

func copy() -> InputFrame:
	var o := InputFrame.new()
	o.stick = stick; o.cstick = cstick
	o.attack = attack; o.special = special; o.jump = jump
	o.shield = shield; o.grab = grab; o.taunt = taunt
	return o

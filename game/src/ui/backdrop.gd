class_name MenuBackdrop
extends Node3D
## The place behind title and menus: the real stage, alive, seen by a slowly drifting camera. Taken out of the tree during a match.
var stage: StageView; var rig := CameraRig.new()
var at := Vector2(0, 62); var h := 150.0
var _goal := [Vector2(0, 62), 150.0]; var _t := 0

func setup(id: String) -> void:
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#bfe6f2"); var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	stage = load("res://src/view/stages/%s.gd" % id).new(); add_child(stage); stage.setup(SimStage.load_id(id)); add_child(rig); rig.setup(stage.stage.camera); rig.snap(at, h)
	for i in 400: stage.t += 1                                    # not the first second of its life
## A window wider than 16:9 looks a little closer and nearer to the middle, so that the painted plates still fill it.
func look(p: Vector2, height: float, now := false) -> void:
	var k := minf(1.0, 16.0 / 9.0 / maxf(0.1, get_viewport().get_visible_rect().size.aspect())) if is_inside_tree() else 1.0
	height *= k * (1.0 if k > 0.99 else 0.86); p.x *= 1.0 if k > 0.99 else 0.2; _goal = [p, height]
	if now: at = p; h = height
func tick() -> void:
	_t += 1; at = at.lerp(_goal[0], 0.16); h = lerpf(h, _goal[1], 0.16); var s := _t / 60.0
	rig.snap(at + Vector2(sin(s * 0.13) * 5.0, sin(s * 0.17) * 2.0), h); stage.tick(null)
func show_here(on: bool, parent: Node) -> void:
	if on and get_parent() == null: parent.add_child(self); parent.move_child(self, 0)
	elif not on and get_parent() != null: get_parent().remove_child(self)
	if on: rig.current = true

extends "res://tests/cb.gd"
func _initialize() -> void:
	begin_at("d_throw", "skip", 40); g.run_until(ready, 80); var v := g.f(1); print("ready ", g.sim.frame, " stun ", v.hitstun, " v ", v.pos, " vel ", v.vel + v.kb_vel, " me ", g.f(0).pos, g.f(0).state)
	for t in range(1, 40):
		if t == 1: g.hold(0, {"stick": Vector2(1, 0), "jump": true})
		g.run(); var f := g.f(0); print(t, " me ", f.pos.round(), f.state, " v ", v.pos.round(), v.state, " stun ", v.hitstun)
	quit()

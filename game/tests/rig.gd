class_name TestRig
extends RefCounted
## Small match for a test: set controls, run frames, look at events.

var sim := MatchSim.new()
var inputs: Array = []
var log: Array = []                     # all events so far, each with "frame"
var fails: Array[String] = []

func start(ids: Array, o := {}) -> TestRig:
	var fs := []
	for i in ids.size(): fs.append({"id": ids[i], "palette": i, "team": o.get("teams", [0, 1, 2, 3])[i]})
	var cfg := {"seed": 5, "stage": "test_flat", "stocks": 3, "time_sec": 0, "launch_rate": 1.0, "ready": 0, "fighters": fs}
	cfg.merge(o, true); sim.setup(cfg); inputs.clear(); log.clear()
	for i in ids.size(): inputs.append(InputFrame.new())
	return self
func f(i := 0) -> SimFighter: return sim.fighters[i]

## Put fighter i on the floor at x (or in the air at y), ready to act.
func put(i: int, x: float, y := 0.0, face := 0) -> SimFighter:
	var p := f(i); var s := sim.stage.below(x, y + 0.1); p.pos = Vector2(x, y); p.prev_pos = p.pos; p.vel = Vector2.ZERO; p.kb_vel = Vector2.ZERO; p.invuln = 0
	if s.x > SimFighter.NOWHERE and absf(s.y - y) < 0.2: SimMotion.stand_on(p, int(s.x), s.y)
	else: SimMotion.leave_ground(p)
	p.refresh_air(); p.go_free()
	if face != 0: p.facing = face
	return p

## Send fighter i somewhere in the air, for example out of the stage.
func toss(i: int, at: Vector2) -> SimFighter: var p := f(i); SimMotion.leave_ground(p); p.set_state("fall"); p.pos = at; p.vel = Vector2.ZERO; p.invuln = 0; return p

## Controls held from now on: {"attack": true, "stick": Vector2(1, 0)}. {} lets go of everything.
func hold(i: int, d: Dictionary) -> TestRig:
	var n := InputFrame.new()
	for k: String in d: n.set(k, d[k])
	inputs[i] = n; return self
func run(n := 1) -> TestRig:
	for k in n:
		sim.tick(inputs)
		for e in sim.events: var c := e.duplicate(); c.frame = sim.frame; log.append(c)
	return self
## Hold for n frames, then let go.
func tap(i: int, d: Dictionary, n := 1) -> TestRig: hold(i, d); run(n); hold(i, {}); return self
func run_until(cond: Callable, limit := 300) -> int:
	for k in limit:
		if cond.call(): return k
		run()
	return -1

func events(type: String) -> Array: return log.filter(func(e: Dictionary) -> bool: return e.type == type)
func last(type: String) -> Dictionary: var a := events(type); return a[-1] if not a.is_empty() else {}

func check(ok: bool, msg: String) -> bool:
	if not ok: fails.append(msg)
	return ok
func near(a: float, b: float, tol: float, msg: String) -> bool: return check(absf(a - b) <= tol, "%s: got %.3f, want %.3f +- %.3f" % [msg, a, b, tol])
func same(a: Variant, b: Variant, msg: String) -> bool: return check(a == b, "%s: got %s, want %s" % [msg, a, b])
## The rules in force. Tests that need one of their values read it here.
func rule() -> SimRules: return sim.rules
## Damage as written in the move data: tests check the rules, the numbers may be tuned.
func dmg(id: String, who := 0, k := 0) -> float: var m: Dictionary = f(who).data.moves[id]; return float(m.hitboxes[k].damage if not m.hitboxes.is_empty() else m.spawn.damage)

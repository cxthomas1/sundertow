extends SceneTree
## Plays what web/test/fingers.js has written down (made-up fingers on the real page) in a real match, 60 ticks a second, and counts frames.
##   godot --headless --path game -s $PWD/web/test/fingers.gd -- <file> [fighter]
## Start = frames from the touch to the first frame of any attack. Hit = frames from the touch to the first frame of the wanted move that can hit.

func _initialize() -> void:
	await process_frame
	var arg := OS.get_cmdline_user_args(); var all: Array = JSON.parse_string(FileAccess.get_file_as_string(arg[0])); var who: String = arg[1] if arg.size() > 1 else "skip"; var bad := 0; var rng := RandomNumberGenerator.new(); rng.seed = 3
	for place: Array in [["on the ground, alone", 0.0, 90.0], ["on the ground, touching", 0.0, 9.0], ["in the air", 60.0, 90.0]]:
		var res := {}
		for o: Dictionary in all: _play(o, who, place, res, rng)
		for k: String in res:
			var s: Dictionary = res[k]; var share: float = 100.0 * s.good / s.n; bad += int(share < 98.0 or s.stuck > 0)
			print("%s  %s, %s: %d of %d in the wanted move (%.1f%%), stuck %d; start %s; wanted move %s; its hit %s%s" % ["pass" if share >= 98.0 and s.stuck == 0 else "FAIL", place[0], k, s.good, s.n, share, s.stuck, _s(s.first), _s(s.wanted), _s(s.hit), "  " + str(s.lost.slice(0, 3)) if not s.lost.is_empty() else ""])
	quit(1 if bad > 0 else 0)

func _play(o: Dictionary, who: String, place: Array, res: Dictionary, rng: RandomNumberGenerator) -> void:
	var t := TestRig.new(); t.start([who, "skip"]); t.put(0, 0.0, place[1], 1); t.put(1, place[2], 0.0, -1); t.run(1); t.log.clear(); var from := t.sim.frame; var l: Node = load("res://src/app/web_link.gd").new(); var app := Stage.new(); app.match_scene = {"sim": t.sim}; l.app = app; l._me = 0
	var said: Array = o.said; var k := 0; var at := 0; var zero: float = said[0][0]
	for q: Array in said: if int(q[3]) & 1: zero = q[0]; break
	var now: float = float(said[0][0]) - rng.randf() * 16.667; var touch := -1; var end: float = said[-1][0]
	while now < end + 2400.0:
		now += 16.667; at += 1
		while k < said.size() and float(said[k][0]) <= now: var q: Array = said[k]; l._pad([0.0 if o.kind != "" and not o.get("both") else q[1], 0.0 if not o.get("both") else q[2], q[3], q[4], q[5], q[6]]); k += 1
		if touch < 0 and now >= zero: touch = at
		var f := InputFrame.new(); l.merge(f); t.inputs[0] = f; t.run(1)
	var mv := t.events("move").filter(func(e: Dictionary) -> bool: return e.fighter == 0); var air: bool = place[1] > 0.0; var want: Array = ["f_heavy", "u_heavy", "f_heavy", "d_heavy"] if not air else ["f_air", "u_air", "b_air", "d_air"]
	var wanted: Array = [want[int(o.want)]] if o.kind == "swipe" else (["f_heavy"] if o.kind == "hold" and not air else (["n_air"] if air else ["jab1"]))
	if o.get("both", false): wanted = [want[int(o.want)]] + (["f_air", "b_air"] if air and int(o.want) % 2 == 0 else []) if o.kind == "swipe" else ["jab1", "f_tilt", "u_tilt", "d_tilt", "dash_attack", "f_heavy", "u_heavy", "d_heavy", "n_air", "f_air", "b_air", "u_air", "d_air"]          # with a stick that runs to and fro a tap is what the stick says
	var s: Dictionary = res.get_or_add(("the other thumb runs, " if o.get("both", false) else "") + o.kind, {"n": 0, "good": 0, "first": [], "wanted": [], "hit": [], "stuck": 0, "lost": []}); s.n += 1
	if not mv.is_empty(): s.first.append(mv[0].frame - from - touch)
	var g := mv.filter(func(e: Dictionary) -> bool: return e.id in wanted); var good: bool = not g.is_empty() and mv[-1].id in wanted
	s.good += int(good); s.stuck += int(t.f().holding or t.f().state == "attack")
	if good:
		s.wanted.append(g[-1].frame - from - touch); var h := t.events("swing").filter(func(e: Dictionary) -> bool: return e.fighter == 0 and e.id == g[-1].id)
		if not h.is_empty(): s.hit.append(h[-1].frame - from - touch)
	else: s.lost.append("%s %s -> %s; ends as %s; hit by the other %d" % [o.kind, str(o.want), " ".join(mv.map(func(e: Dictionary) -> String: return "%s@%d" % [e.id, e.frame - from - touch])), t.f().state, t.events("hit").filter(func(e: Dictionary) -> bool: return e.victim == 0).size()])
	l.app = null; app.free(); l.free()
class Stage extends Node:
	var match_scene: Variant = null
	func top_name() -> String: return "match"
func _s(a: Array) -> String:
	if a.is_empty(): return "-"
	a.sort(); var m := 0.0; for x: int in a: m += x
	return "%.1f (95%% within %d)" % [m / a.size(), a[int(a.size() * 0.95)]]

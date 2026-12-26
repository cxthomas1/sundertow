extends SceneTree
## Works out which parts of a leg (or of a long arm) can be hit, and where the head is, from the animation of each move. Prints lines for moves.json.
## godot --headless --path game -s res://src/tools/limb_boxes.gd -- <fighter> [move,move] [arms] [write]
## A limb counts from the first active frame until it is pulled back. The shoe (or the fist) stays free: it is the weapon. "write" puts the lines into moves.json.
## Run it again whenever the animations change. How the data is used: game/src/sim/README.md, "What can be hit".

const SHIN := 0.6           # share of the shin that can be hit, from the knee
const OUT := 1.6            # a limb is out when its end is this far outside the body capsules
const STEP := 2.2           # a new window starts when a joint moves further than this
const HEAD_STEP := 2.0
const SHORT := 3           # windows last at least this long: a fast leg is where it was in the middle of them
const SPIN := 14.0          # degrees a frame: a body that whirls this fast gets one round box, written by hand
var solver := PoseSolver.new()
var data: FighterData
var lib: AnimLibrary

func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var id := a[0]; data = FighterData.get_for(id); lib = AnimLibrary.get_for(id); solver.setup(FighterModel.load_model(id).meta.bones)
	var only: PackedStringArray = a[1].split(",") if a.size() > 1 and a[1] != "all" else PackedStringArray(); var out := {}
	for mid: String in data.moves:
		if not only.is_empty() and not only.has(mid): continue
		var m: Dictionary = data.moves[mid]
		if m.hitboxes.is_empty() or m.get("is_landing", false) or not lib.has(m.anim): continue
		var r := _move(m, a.has("arms")); if r.is_empty(): continue
		out[mid] = r; print(mid, "  ", JSON.stringify(r))
	if a.has("write"): _write(id, out)
	quit()

func _move(m: Dictionary, arms: bool) -> Dictionary:
	var limbs := []; var heads := []; var open := {}; var head := {}
	for n in range(1, m.total + 1):
		var pose := lib.sample(m.anim, SimAnim.clip_frame(m, n))
		if absf(float(pose.spin) - float(lib.sample(m.anim, SimAnim.clip_frame(m, n - 1)).spin)) > SPIN and n >= m.first_hit: print("%s spins on frame %d: write it by hand" % [m.id, n]); return {}
		solver.solve(pose); var body: Array = (m.hurt.get(n, data.hurtboxes) as Array).slice(0, 1)
		var h := _at("head") + _up("head") * _head_mid(); var rest: Dictionary = data.hurtboxes[1]
		var near := CombatMath.seg_near(h, h, rest.a, rest.b, [Vector2.ZERO, Vector2.ZERO])
		if near < 1.6 * 1.6 or n > m.last_hit + 14: head = {}
		elif not head.is_empty() and ((head.sum / head.n as Vector2).distance_to(h) < HEAD_STEP or (head.n < SHORT and n != m.first_hit)): head.frames[1] = n; head.sum += h; head.n += 1
		else: head = {"frames": [n, n], "sum": h, "n": 1}; heads.append(head)
		var parts := {"n": ["thigh_n", "shin_n", "foot_n"], "f": ["thigh_f", "shin_f", "foot_f"]}
		if arms: parts.an = ["uarm_n", "farm_n", "hand_n"]; parts.af = ["uarm_f", "farm_f", "hand_f"]
		if n < m.first_hit: continue
		for k: String in parts:
			var a := _at(parts[k][0]); var b := _at(parts[k][1]); var c := _at(parts[k][2]); var e := b.lerp(c, SHIN)
			var high: bool = c.y > data.height * 0.16 or absf(c.x) > data.height * 0.42
			if not high or _outside(body, c) < OUT or not (open.has(k) or n <= m.last_hit): open.erase(k); continue
			var o: Array = open.get(k, [])
			if not o.is_empty() and (_far(o, [a, b, e]) < STEP or (n > m.last_hit and n - o[0].frames[0] < SHORT)):
				o[0].frames[1] = n
				if n > m.last_hit and n - o[0].frames[0] == 1: o[0].p = [a, b, e]
				continue
			var w := {"frames": [n, n], "p": [a, b, e]}; limbs.append(w); open[k] = [w]
	var r := {}
	if not heads.is_empty(): r.head = heads.map(func(x: Dictionary) -> Dictionary: return {"frames": x.frames, "at": _r2(x.sum / x.n)})
	if not limbs.is_empty():
		r.limbs = []
		for w: Dictionary in limbs:
			var p: Array = w.p; var straight: bool = CombatMath.seg_near(p[1], p[1], p[0], p[2], [Vector2.ZERO, Vector2.ZERO]) < 1.0
			if straight: r.limbs.append({"frames": w.frames, "a": _r2(p[0]), "b": _r2(p[2])})
			else: r.limbs.append({"frames": w.frames, "a": _r2(p[0]), "b": _r2(p[1])}); r.limbs.append({"frames": w.frames, "a": _r2(p[1]), "b": _r2(p[2])})
	return r

func _far(o: Array, p: Array) -> float:
	var d := 0.0
	for i in 3: d = maxf(d, (o[0].p[i] as Vector2).distance_to(p[i]))
	return d
func _outside(caps: Array, p: Vector2) -> float:
	var d := 1e9
	for c: Dictionary in caps: d = minf(d, sqrt(CombatMath.seg_near(p, p, c.a, c.b, [Vector2.ZERO, Vector2.ZERO])) - c.r)
	return d
func _at(bone: String) -> Vector2: var o: Vector3 = solver.out[solver.idx[bone]].origin; return Vector2(o.z, o.y) * 10.0
func _up(bone: String) -> Vector2: var y: Vector3 = solver.out[solver.idx[bone]].basis.y; return Vector2(y.z, y.y)
## From the neck joint to the middle of the head, taken from the standing fighter.
func _head_mid() -> float: return clampf((data.hurtboxes[1].a.y + data.hurtboxes[1].b.y) * 0.5 - solver.rest[solver.idx.head].y * 10.0, 0.0, 6.0)
static func _r2(v: Vector2) -> Array: return [snappedf(v.x, 0.1), snappedf(v.y, 0.1)]

func _write(id: String, out: Dictionary) -> void:
	var p := "res://data/fighters/%s/moves.json" % id; var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(p))
	for k: String in out:
		all[k].erase("limbs"); all[k].erase("head"); all[k].merge(out[k])
	var f := FileAccess.open(p, FileAccess.WRITE); f.store_string(CompactJson.text(all)); f.close(); print("written: ", p)

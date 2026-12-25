class_name AnimLibrary
extends RefCounted
## Poses and animations for one fighter, from JSON. An animation is a list of keys [frame, pose, ease]. The pose is a pure function of (anim, frame).
## Eases: "snap" jump to the pose at its frame, "out" fast then settle, "in" slow then fast, "io" smooth, "lin", "over" overshoot and settle, "hold" same as snap.

static var _cache := {}
var poses := {}
var anims := {}
const NUM := ["p","pr","c","h","hn","hf","en","ef","fn","ff","kn","kf","tn","tf","rn","rf","off","st"]

static func get_for(id: String) -> AnimLibrary:
	if not _cache.has(id): var l := AnimLibrary.new(); l._load(id); _cache[id] = l
	return _cache[id]

func _load(id: String) -> void:
	var com := _read("res://data/fighters/_common/anim.json"); var own := _read("res://data/fighters/%s/anim.json" % id)
	var stance: Dictionary = FighterModel.load_model(id).meta.get("stance", {})
	var raw: Dictionary = com.poses.duplicate(); raw.merge(own.poses, true); anims = com.anims.duplicate(); anims.merge(own.anims, true)
	for k in raw: poses[k] = _resolve(k, raw, stance)
	poses["default"] = _full({}, stance)
	for a in anims: _prep(a)

static func _read(p: String) -> Dictionary:
	if not FileAccess.file_exists(p): return {"poses": {}, "anims": {}}
	var d = JSON.parse_string(FileAccess.get_file_as_string(p)); assert(d is Dictionary, "bad JSON " + p); return d

func _resolve(k: String, raw: Dictionary, stance: Dictionary, depth := 0) -> Dictionary:
	var d: Dictionary = raw[k]; var r := {}
	if d.has("base") and depth < 8 and raw.has(d.base): r = _raw(d.base, raw, depth + 1)
	r.merge(d, true); r.erase("base"); return _full(r, stance)
func _raw(k: String, raw: Dictionary, depth: int) -> Dictionary:
	var d: Dictionary = raw[k]; var r := {}
	if d.has("base") and depth < 8 and raw.has(d.base): r = _raw(d.base, raw, depth + 1)
	r = r.duplicate(); r.merge(d, true); r.erase("base"); return r
static func _full(d: Dictionary, stance: Dictionary) -> Dictionary:
	var r := PoseSolver.DEF.duplicate(true); r.merge(stance, true); r.merge(d, true)
	for k in ["p","pr","c","h","tn","tf","off","st"]:
		var a: Array = r[k].duplicate(); while a.size() < (3 if k in ["p","pr","c","h"] else 2): a.append(0.0)
		r[k] = a
	r.spin = float(r.spin); return r

func _prep(a: String) -> void:
	var an: Dictionary = anims[a]; var ks := []
	for k in an.get("keys", []):
		var pn = k[1]; var ps: Dictionary = poses[pn] if pn is String and poses.has(pn) else (pn if pn is Dictionary else poses["default"])
		if pn is String and not poses.has(pn): push_error("anim %s: no pose %s" % [a, pn])
		ks.append({"f": int(k[0]), "p": ps, "e": k[2] if k.size() > 2 else "io"})
	an["_k"] = ks; an["len"] = int(an.get("len", ks[-1].f if ks.size() > 0 else 1))

func has(a: String) -> bool: return anims.has(a)
func length(a: String) -> int: return int(anims[a].len) if anims.has(a) else 1

static func ease_v(e: String, t: float) -> float:
	match e:
		"snap", "hold": return 0.0 if t < 1.0 else 1.0
		"out": return 1.0 - pow(1.0 - t, 3.0)
		"in": return t * t * t
		"lin": return t
		"over": var s := 1.9; var u := t - 1.0; return u * u * ((s + 1.0) * u + s) + 1.0
	return t * t * (3.0 - 2.0 * t)

func sample(a: String, frame: float) -> Dictionary:
	if not anims.has(a): return poses["default"]
	var an: Dictionary = anims[a]; var ks: Array = an._k; var n := ks.size()
	if n == 0: return poses["default"]
	var step := int(an.get("step", 1)); var f := frame
	if an.get("loop", false): f = fmod(f, float(an.len))
	if step > 1: f = floorf(f / step) * step
	if f <= ks[0].f: return ks[0].p
	for i in range(1, n):
		if f < ks[i].f:
			var t: float = (f - ks[i-1].f) / float(ks[i].f - ks[i-1].f); return blend(ks[i-1].p, ks[i].p, ease_v(ks[i].e, t))
	return ks[n-1].p

static func blend(a: Dictionary, b: Dictionary, t: float) -> Dictionary:
	if t <= 0.0: return a
	if t >= 1.0: return b
	var r := (b if t > 0.5 else a).duplicate()
	for k in NUM:
		var x: Array = a[k]; var y: Array = b[k]; var o := []; o.resize(maxi(x.size(), y.size()))
		for i in o.size(): o[i] = lerpf(x[i] if i < x.size() else 0.0, y[i] if i < y.size() else 0.0, t)
		r[k] = o
	r.spin = lerpf(a.spin, b.spin, t)
	for k in ["b", "sc", "w"]:
		var x = a.get(k); var y = b.get(k)
		if x == null and y == null: continue
		if x is Array and y is Array: r[k] = [lerpf(x[0], y[0], t), lerpf(x[1], y[1], t), lerpf(x[2], y[2], t)]; continue
		if x is Array or y is Array: continue
		var m := {}; var xx: Dictionary = x if x != null else {}; var yy: Dictionary = y if y != null else {}
		for q in xx.keys() + yy.keys():
			var u = xx.get(q, 1.0 if k == "sc" else [0, 0, 0]); var v = yy.get(q, 1.0 if k == "sc" else [0, 0, 0])
			m[q] = lerpf(u, v, t) if k == "sc" else [lerpf(u[0], v[0], t), lerpf(u[1], v[1], t), lerpf(u[2], v[2], t)]
		r[k] = m
	return r

class_name PoseSolver
extends RefCounted
## Turns a pose (hand and foot targets, body angles) into bone transforms. Mirrors solve() in art/sculpt/kernel.js: change both together.
## Pose vectors are [forward, up, near]. Model space: front = +z, up = +y, near side = -x.

const DEF := {"p":[0,1,0],"pr":[0,28,0],"c":[4,24,0],"h":[0,18,0],"hn":[.35,-.55,.25],"hf":[.45,-.45,-.2],"en":[-.5,-.6,.5],"ef":[-.4,-.7,-.5],"fn":[-.18,0,.22],"ff":[.22,0,-.2],"kn":[1,0,.35],"kf":[1,0,-.1],"tn":[0,32],"tf":[0,8],"rn":[0,0,0],"rf":[0,0,0],"spin":0.0,"off":[0,0],"st":[0,0]}
var names: PackedStringArray
var idx := {}
var rest: PackedVector3Array
var parent: PackedInt32Array
var defs: Array
var inv_rest: Array[Transform3D] = []
var out: Array[Transform3D] = []
var hy: float
var leg: float

func setup(bones: Array) -> void:
	defs = bones
	for i in bones.size():
		names.append(bones[i].name); idx[bones[i].name] = i
		var p: Array = bones[i].pos
		rest.append(Vector3(p[0], p[1], p[2])); out.append(Transform3D()); inv_rest.append(Transform3D(Basis(), -rest[i]))
	for b in bones: parent.append(idx[b.parent] if b.parent != null else -1)
	hy = _r("pelvis").y
	leg = _r("thigh_n").distance_to(_r("shin_n")) + _r("shin_n").distance_to(_r("foot_n"))

func _r(n: String) -> Vector3: return rest[idx[n]]
static func fun(v: Array) -> Vector3: return Vector3(-v[2], v[1], v[0])
static func ltt(r: Array) -> Basis:
	return Basis(Vector3.RIGHT, deg_to_rad(r[0])) * Basis(Vector3.BACK, deg_to_rad(r[2])) * Basis(Vector3.UP, -deg_to_rad(r[1]))
static func limb(dir: Vector3, zref: Vector3) -> Basis:
	var y := -dir.normalized(); var z := zref - y * zref.dot(y)
	if z.length() < 1e-4: z = Vector3.BACK - y * y.z
	z = z.normalized(); return Basis(y.cross(z), y, z)

var _e: Vector3
var _h: Vector3
func _ik(s: Vector3, t: Vector3, pole: Vector3, a: float, b: float) -> void:
	var d := t - s; var l := d.length()
	if l < 1e-5: d = Vector3.DOWN
	l = clampf(l, absf(a - b) + .001, (a + b) * .9995); var n := d.normalized(); var p := pole - n * pole.dot(n)
	p = Vector3.BACK if p.length() < 1e-4 else p.normalized()
	var x := (a * a - b * b + l * l) / (2.0 * l); var h := sqrt(maxf(0.0, a * a - x * x)); _e = s + n * x + p * h; _h = s + n * l

func _child(i: int, par: int) -> Vector3: return out[par] * (rest[i] - rest[par])

## p must be a complete pose (merged with DEF). Returns nothing; read `out` (global bone transforms in model space).
func solve(p: Dictionary) -> void:
	var pv: int = idx.pelvis; var ch: int = idx.chest; var hd: int = idx.head; var sc: Dictionary = p.get("sc", {})
	out[pv] = Transform3D(ltt(p.pr), fun([p.p[0] * leg, hy + (p.p[1] - 1.0) * leg, p.p[2] * leg]))
	out[ch] = Transform3D(ltt(p.c), _child(ch, pv)); out[hd] = Transform3D(ltt(p.h), _child(hd, ch))
	for s in ["n", "f"]:
		var ua: int = idx["uarm_" + s]; var fa: int = idx["farm_" + s]; var ha: int = idx["hand_" + s]
		var a := rest[ua].distance_to(rest[fa]); var b := rest[fa].distance_to(rest[ha]); var pole := fun(p["e" + s]); var sp := _child(ua, ch)
		_ik(sp, sp + fun(p["h" + s]) * (a + b), pole, a, b)
		out[ua] = Transform3D(limb(_e - sp, -pole), sp); out[fa] = Transform3D(limb(_h - _e, -pole), _e); out[ha] = Transform3D(out[fa].basis * ltt(p["r" + s]), _h)
		var th: int = idx["thigh_" + s]; var sh: int = idx["shin_" + s]; var ft: int = idx["foot_" + s]
		a = rest[th].distance_to(rest[sh]); b = rest[sh].distance_to(rest[ft]); var kp := fun(p["k" + s]); var f: Array = p["f" + s]; var hp := _child(th, pv)
		_ik(hp, fun([f[0] * leg, rest[ft].y + f[1] * leg, f[2] * leg]), kp, a, b)
		out[th] = Transform3D(limb(_e - hp, kp), hp); out[sh] = Transform3D(limb(_h - _e, kp), _e); var t: Array = p["t" + s]
		out[ft] = Transform3D(Basis(Vector3.RIGHT, -deg_to_rad(t[0])) * Basis(Vector3.UP, -deg_to_rad(t[1])), _h)
	var extra: Dictionary = p.get("b", {}); var wp = p.get("w")
	for i in range(names.size()):
		var bd: Dictionary = defs[i]; var nm := names[i]
		if nm in CORE: continue
		var par := parent[i]; var pos := _child(i, par)
		if bd.get("aim", false):
			var w: Array = wp if wp is Array else (wp.get(nm, bd.get("aimDefault", [0,0,0])) if wp is Dictionary else bd.get("aimDefault", [0,0,0]))
			var an := deg_to_rad(w[0]); var dn := deg_to_rad(w[1]); var y := fun([cos(an) * cos(dn), sin(an) * cos(dn), sin(dn)]).normalized(); var z := fun([-sin(an), cos(an), 0]); z = (z - y * z.dot(y)).normalized()
			out[i] = Transform3D(Basis(y.cross(z), y, z) * Basis(Vector3.UP, deg_to_rad(w[2])), pos)
		elif bd.has("chain"):
			out[i] = Transform3D(out[par].basis, pos) # overwritten by the chain simulation
		else: out[i] = Transform3D(out[par].basis * ltt(extra.get(nm, [0,0,0])), pos)
	if p.spin != 0.0 or p.off[0] != 0.0 or p.off[1] != 0.0:
		var c := Vector3(0, hy * 1.12, 0); var rs := Basis(Vector3.RIGHT, -deg_to_rad(p.spin)); var o := fun([p.off[0] * leg, p.off[1] * leg, 0]); var tr := Transform3D(rs, c + o - rs * c)
		for i in out.size(): out[i] = tr * out[i]
	for k in sc:
		if idx.has(k): var i: int = idx[k]; out[i].basis = out[i].basis.scaled_local(Vector3.ONE * float(sc[k]))

const CORE := ["pelvis","chest","head","uarm_n","farm_n","hand_n","uarm_f","farm_f","hand_f","thigh_n","shin_n","foot_n","thigh_f","shin_f","foot_f"]

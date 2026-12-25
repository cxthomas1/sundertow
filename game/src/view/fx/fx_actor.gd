class_name FxActor
extends RefCounted
## What sticks to one fighter: shield, trails, flame, charge, dodge pictures, the respawn disc, loose nuts round a dizzy head.

var fx: FxLayer; var f: SimFighter; var view: FighterView = null; var fam := "skip"; var by := -1
var shield := FxShield.new(); var fly := FxRibbon.new(); var cord := FxRibbon.new(); var streak := FxRibbon.new(); var plume := FxRibbon.new(); var sweeps := {}; var active: FxSweep = null
const LIMBS := {"foot_n": [Vector3(0.0, -0.09, 0.27), Vector3(0.0, 0.05, -0.02)], "foot_f": [Vector3(0.0, -0.05, 0.20), Vector3(0.0, 0.08, 0.0)], "hand_n": [Vector3(0.0, -0.09, 0.05), Vector3(0.0, 0.10, 0.0)], "hand_f": [Vector3(0.0, -0.09, 0.05), Vector3(0.0, 0.10, 0.0)]}
var _swing_id := ""; var _swing_rows := 0; var _fly_kb := 0.0; var _ring := 0; var _charge: FxCel = null; var _flame: FxCel = null; var _glow: FxCel = null; var _disc: FxCel = null; var _nuts: Array[FxCel] = []; var _ghosts := 0; var _cord := 0; var _cord_at := Vector2.ZERO; var _lines := 0; var _step := 0; var _streak := 0; var _rock := 0; var _was := ""

func setup(layer: FxLayer, fighter: SimFighter) -> void:
	fx = layer; f = fighter; fam = fx.cfg.fighter_family.get(f.id, "skip"); fx.add_child(shield); shield.setup(f.index, fx.front); fx.back.add_child(fly); fly.begin(FxMat.family(fam), 1); fly.on = false; fx.front.add_child(cord); cord.begin(FxMat.family(fam), 4); fx.back.add_child(streak); fx.back.add_child(plume); plume.begin(FxMat.family("flame"), 2); plume.clear(); streak.begin(FxMat.family(fam), 2); streak.on = false
	for l in LIMBS: var s := FxSweep.new(); fx.back.add_child(s); s.begin(FxMat.family(fam), 3); s.on = false; sweeps[l] = s

# ---------------------------------------------------------------- places on the body, in u
func bone(n: String, l := Vector3.ZERO, fallback := Vector2(0, 8)) -> Vector2:
	if view == null or not view.model.solver.idx.has(n): return f.world(fallback)
	var p := view.model.bone_global(n) * l; return Vector2(p.x, p.y) * 10.0
func toe() -> Vector2: return bone("foot_n", LIMBS.foot_n[0], Vector2(6, 2))
func heel() -> Vector2: return bone("foot_n", Vector3(0, -0.12, -0.13), Vector2(-1, 0.5))
func hand() -> Vector2: return bone("hand_n", Vector3(0, -0.05, 0), Vector2(4, 9))
func mouth() -> Vector2: return bone("head", Vector3(0, 0.16, 0.30), Vector2(4, 14))
func hip() -> Vector2: return bone("pelvis", Vector3.ZERO, Vector2(0, 7))
func ball() -> Vector3: var c := f.world(f.data.shield_center); return Vector3(c.x, c.y, f.data.shield_radius * lerpf(0.45, 1.0, clampf(f.shield / 50.0, 0.0, 1.0)))
func big_point() -> Vector2: var p: String = f.move.get("big", {}).get("part", "foot_n"); return bone(p, Vector3(0, -0.06, 0.1), Vector2(5, 4))
## The middle of the grown part, so that the burst stands out on every side of it.
func big_middle() -> Vector2:
	var p: String = f.move.get("big", {}).get("part", "foot_n"); return (bone(p, LIMBS[p][0]) + bone(p, LIMBS[p][1])) * 0.5 if view != null and LIMBS.has(p) else big_point()

# ---------------------------------------------------------------- starts, called by the layer
func lines(n: int) -> void: _lines = n
func thrown(family: String, kb: float, _a: float) -> void: fly.clear(); fly.begin(FxMat.family(family), 1); _fly_kb = kb; _ring = 0
func dodge() -> void:
	_ghosts = 9 if f.state != "spot_dodge" else 3
	if f.grounded and f.state != "spot_dodge": fx._side("dust:step", f.pos, -signf(f.dodge_dir.x) if f.dodge_dir.x != 0.0 else float(f.facing))
func rocket() -> void: _rock = 26; plume.clear(); plume.begin(FxMat.family("flame"), 2)
func skim() -> void: _streak = 10; streak.clear(); streak.begin(FxMat.family(fam), 2)
func drop() -> void: _streak = 60; streak.clear(); streak.begin(FxMat.family(fam), 2)
func landed() -> void: _streak = 0; _rock = 0
func yank(at: Vector2) -> void: _cord = 12; _cord_at = at
func dizzy() -> void:
	for i in 3: var n := fx.cel("bolt:tumble", "brass", Vector2.ZERO, true, 8); n.loop = true; n.last = 1 << 20; n.s0 = 0.95; n.s1 = 0.95; n.tag = "nut"; _nuts.append(n)
func respawn() -> void:
	_disc = fx.cel("disc", "brass", Vector2(0, 0.7), true, 0); _disc.follow = f; _disc.loop = true; _disc.tag = "disc"; _disc.hold = 3
func gone() -> void: fly.on = false; _end_all(); shield.close(true)
func _end_all() -> void:
	_rock = 0; _streak = 0; _cord = 0; _ghosts = 0
	for n in _nuts: if n.tag == "nut": n.stop()
	_nuts.clear()

## The first active frame: find the limb that is nearest to the hit, and show the way it came.
func swing(id: String, at: Vector2) -> void:
	if f.boxes.size() > 0: var b: Dictionary = f.boxes[0]; at = ((b.a as Vector2) + (b.b as Vector2)) * 0.5
	if id in fx.cfg.no_sweep: return
	if view == null: var c := fx.cel("swing", fam, at, false, 3); c.stretch.x = f.facing; return
	var best := ""; var d := 1e9
	for l: String in LIMBS: var q := bone(l, LIMBS[l][0]).distance_to(at) * (0.8 if l == "foot_n" and f.vars.get("boot", true) else 1.0); if q < d: d = q; best = l
	if active != null and active != sweeps[best]: active.on = false
	var s: FxSweep = sweeps[best]; var heavy: bool = f.move.get("heavy", false) or f.move.has("big"); var now := bone(best, LIMBS[best][0]); var root := hip() if best.begins_with("foot") else bone("chest")
	if s.rows.size() > 1:                                                   # a straight blow has no arc to show
		var r: Array = s.rows[mini(2, s.rows.size() - 1)]; var turn := absf(wrapf((now - root).angle() - ((r[0] as Vector2) - (r[2] as Vector2)).angle(), -PI, PI))
		if turn < 0.75 or best.begins_with("hand"):
			var c := fx.aim(fx.cel("thrust", fam, now + (now - root).normalized() * 1.5, false, 3), (now - root).angle()); c.s0 = 1.0 if best.begins_with("foot") else 0.72; c.s1 = c.s0; c.follow = f; c.at -= f.pos
			if best.begins_with("hand"): return
	active = s; active.on = true; active.drain = 0.0; _swing_id = id; _swing_rows = 3; active.width = 1.3 if heavy else (1.0 if best == "foot_n" else 0.85); active.speed = 0.13 if heavy else 0.19

# ---------------------------------------------------------------- every frame
func tick(sim: MatchSim) -> void:
	var t := fx.frame; var frozen := f.hitlag > 0; var here := not f.dead
	if here and f.is_shielding() and not shield.on: shield.open()
	if shield.on and not f.is_shielding(): shield.close()
	var b := ball(); shield.tick(Vector2(b.x, b.y), b.z, clampf(f.shield / 50.0, 0.0, 1.0), f.facing, t)
	_limbs(frozen, here); _flight(frozen, here, t); _loops(sim, here, t); _was = f.state

func _limbs(frozen: bool, here: bool) -> void:
	if view != null and here and not frozen:
		for l: String in LIMBS: (sweeps[l] as FxSweep).push(bone(l, LIMBS[l][0]), bone(l, LIMBS[l][1]), hip() if l.begins_with("foot") else bone("chest"))
	for l: String in sweeps:
		var s: FxSweep = sweeps[l]
		if s.on:
			if not frozen: _swing_rows = mini(_swing_rows + 1, FxSweep.KEEP)
			var last := int(f.move.get("last_hit", 0)) if f.state == "attack" else -1
			if s != active or f.move.get("id", "") != _swing_id or f.move_frame > last + 1 or not here: s.on = false
		elif s.visible or s.drain < 1.0: s.drain = minf(1.0, s.drain + s.speed); _swing_rows = mini(_swing_rows + 1, FxSweep.KEEP) if s == active and not frozen else _swing_rows
		if s == active and s.drain < 1.0: s.draw_sweep(_swing_rows)
		elif s.visible: s.visible = false

func _flight(frozen: bool, here: bool, t: int) -> void:
	var sp := (f.kb_vel + f.vel).length()
	if fly.on and (not here or not f.tumble or (sp < 1.5 and not frozen)): fly.on = false
	if fly.on and not frozen:
		fly.add(f.center(), 16); _ring += 1; var every := clampi(int(15.0 - sp * 1.1), 6, 14)
		if sp > 2.4 and _ring % every == 2: var r := fx.cel("smokering", "smoke", f.center() - f.kb_vel.normalized() * 3.0, false, 2); fx.aim(r, f.kb_vel.angle()); r.s0 = clampf(sp * 0.24, 0.7, 1.5); r.s1 = r.s0 * 1.25; r.vel = f.kb_vel * 0.10; r.drag = 0.9; r.hold = 3
	if not fly.on and fly.drain < 1.0: fly.drain += 0.09
	if fly.on or fly.visible: fly.draw_speed(clampf(2.6 + sp * 0.75, 3.0, 8.5), t / 2)
	# streaks of moves that carry the whole body
	if _streak > 0 and here and not frozen: _streak -= 1; streak.add(bone("foot_n", Vector3(0, -0.02, 0.0), Vector2(0, 3)), 12); if f.state != "attack": _streak = 0
	if _streak <= 0 and streak.drain < 1.0: streak.on = false; streak.drain += 0.2
	if streak.path.size() > 0 and (streak.on or streak.visible): streak.draw_speed(5.4, t / 2)

func _loops(sim: MatchSim, here: bool, t: int) -> void:
	# dodge pictures
	if _ghosts > 0 and here and f.hitlag == 0: _ghosts -= 1; if _ghosts % 4 == 0: fx.ghost_of(f.index, 14, Vector2.ZERO)
	# running feet
	if here and f.state == "run" and f.grounded and not fx.step_events:
		_step += 1
		if _step % 11 == 5: fx._side("dust:step", f.pos - Vector2(f.facing * 2.5, 0), -f.facing)
	else: _step = 0
	# air lines behind a fast start
	if _lines > 0 and here:
		_lines -= 1
		if _lines % 2 == 0: var c := fx.cel("lines", "hero", f.center() + Vector2(-f.facing * 5.0, fx.rng.randf_range(-6.0, 6.0)), false, 1); c.stretch.x = f.facing; c.vel = Vector2(f.vel.x * 0.35, 0)
	# a held heavy
	var ch := f.charge if here and f.state == "attack" and f.holding else 0.0
	if ch > 0.0:
		if _charge == null or _charge.tag != "charge%d" % f.index: _charge = fx.cel("charge", fam, Vector2.ZERO, false, 7); _charge.loop = true; _charge.tag = "charge%d" % f.index; _charge.pin = big_middle
		_charge.s0 = 0.9 + 0.35 * ch; _charge.s1 = _charge.s0; _charge.hold = 2 if ch < 0.75 else 1
		if f.charge_frames % maxi(4, 11 - int(ch * 8.0)) == 0: var p := fx.cel("slab", "ground", Vector2(big_point().x + fx.rng.randf_range(-7, 7), f.pos.y), true, 4); p.loop = true; p.last = 20; p.s0 = 0.38; p.s1 = 0.12; p.vel = Vector2(0, 0.55 + 0.5 * ch); p.drag = 0.97
	elif _charge != null: 
		if _charge.tag == "charge%d" % f.index: _charge.stop()
		_charge = null
	# heel rocket
	var burn := _rock > 0 and here and f.state == "attack"
	if burn:
		_rock -= 1; var d := (f.pos - f.prev_pos); var a := (-d).angle() if d.length() > 0.3 else -PI * 0.5
		if _flame == null or _flame.tag != "flame%d" % f.index: _flame = fx.cel("flame", "flame", Vector2.ZERO, false, 5); _flame.loop = true; _flame.tag = "flame%d" % f.index; _flame.pin = heel
		_flame.rot = a; _flame.s0 = 1.6 if _rock > 8 else 0.55 + 0.13 * _rock; _flame.s1 = _flame.s0; _flame.stretch = Vector2(0.92, 1.22)
		if f.hitlag == 0: plume.add(heel() + FxPen.dir(a) * 5.0, 10)
		if t % 4 == 0: var q := fx.cel("flamebit", "flame", heel() + FxPen.dir(a) * 17.0 + Vector2(fx.rng.randf_range(-2.5, 2.5), 0), false, 4); q.vel = FxPen.dir(a) * 0.5; q.rot = a; q.s0 = 1.1; q.hold = 3
		if _glow == null or _glow.tag != "glow%d" % f.index: _glow = fx.halo("flame", Vector2.ZERO, 9.0, 0); _glow.s1 = _glow.s0; _glow.loop = true; _glow.tag = "glow%d" % f.index; _glow.pin = heel
	elif _flame != null:
		if _flame.tag == "flame%d" % f.index: _flame.stop()
		if _glow != null and _glow.tag == "glow%d" % f.index: _glow.stop()
		_flame = null; _glow = null; plume.on = false
	if not plume.on and plume.drain < 1.0: plume.drain += 0.14
	if plume.on or plume.visible: plume.draw_speed(5.0, t / 2, false)
	# the lace, thrown out or pulled in
	if _cord > 0 and here: _cord -= 1; var k := 1.0 - _cord / 12.0; cord.draw_cord(hand(), hand().lerp(_cord_at + Vector2(0, 3.4), minf(1.0, k * 3.0)), 0.62, 2.4 * (1.0 - k), t * 1.1)
	else: cord.visible = false
	# the disc that carries a fighter back
	if _disc != null and f.state != "respawn":
		if _disc.tag == "disc": _disc.follow = null; _disc.at = f.pos + Vector2(0, 0.7); _disc.last = _disc.age + 12; _disc.vel = Vector2(0, -0.3); _disc.grav = 0.09; _disc.tag = ""
		_disc = null
	# loose nuts circle a dizzy head
	if _nuts.size() > 0:
		if f.state != "shield_break": _end_all()
		else:
			var hd := bone("head", Vector3(0, 0.62, 0), Vector2(0, 21))
			for i in _nuts.size(): var a := t * 0.11 + TAU * i / _nuts.size(); _nuts[i].at = hd + Vector2(cos(a) * 5.0, sin(a) * 1.4 + 1.0)

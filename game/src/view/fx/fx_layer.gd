class_name FxLayer
extends Node3D
## Every effect of a match. setup(sim) once, then after each MatchSim.tick(): on_events(sim, sim.events) and tick(sim).
## Reads the simulation, never writes to it. Drawings: FxArt. Tones: fx.json. What sticks to a fighter: FxActor.
## Back drawings sit behind the fighters, front drawings before them; both are moved so that they line up with the fight plane on screen.
signal shake(direction: Vector2, amount: float, frames: int)       # direction = where the picture is pushed, amount in u
signal screen_flash(color: Color, amount: float, frames: int)
signal impact_frame(kind: String, frames: int)                     # "final", "ult", "ult_hit". The two-tone picture itself is drawn here

const POOL_F := 80; const POOL_B := 60; const POOL_M := 12; const Z_F := 1.0; const Z_B := -0.85
var front: Node3D; var back: Node3D; var middle: Node3D; var screen: FxScreen          # made in setup()
var cels_f: Array[FxCel] = []; var cels_b: Array[FxCel] = []; var cels_m: Array[FxCel] = []; var actors: Array[FxActor] = []; var ghosts: Array[FxGhost] = []
var rng := RandomNumberGenerator.new(); var cfg := {}; var frame := 0
var view_c := Vector2(0, 28); var view_h := 108.0; var view_w := 192.0; var _cam_z := 30.0; var _ortho := false; var _roll := 0.0
var reduce_flashes := false          # option: no impact frames, no screen flash
var step_events := false             # the simulation sends footsteps itself
var _flash_at := -999; var _flashes: Array[int] = []; var _halo_book: Array = []; var _ghost_n := 0; var _marks: Array = []; var _shadow: FxRibbon; var _boots := {}; var _shoe: FxShoe = null; var _fall: FxRibbon; var _shoe_down := -1; var _hush := 0

func setup(sim: MatchSim) -> void:
	for c in get_children(): remove_child(c); c.queue_free()
	front = Node3D.new(); back = Node3D.new(); middle = Node3D.new(); screen = FxScreen.new(); cels_f.clear(); cels_b.clear(); cels_m.clear(); actors.clear(); ghosts.clear(); _boots.clear(); _marks.clear(); frame = 0
	cfg = FxMat.config(); rng.seed = 90210; add_child(back); add_child(middle); add_child(front); add_child(screen)
	for i in POOL_B: var c := FxCel.new(); back.add_child(c); c.stop(); cels_b.append(c)
	for i in POOL_F: var c := FxCel.new(); front.add_child(c); c.stop(); cels_f.append(c)
	for i in POOL_M: var c := FxCel.new(); middle.add_child(c); c.stop(); cels_m.append(c)
	for i in 6: var g := FxGhost.new(); add_child(g); ghosts.append(g)
	_shoe = null; _fall = FxRibbon.new(); back.add_child(_fall); _fall.begin(FxMat.family("skip"), 0); _fall.clear(); _shadow = FxRibbon.new(); front.add_child(_shadow); _shadow.begin(FxMat.family("shadow"), 0)
	var q := QuadMesh.new(); q.size = Vector2.ONE * 20.0; _halo_book = [[q, q, q, q, q]]
	for f in sim.fighters: var a := FxActor.new(); a.setup(self, f); actors.append(a)
	var p := get_parent()
	if p != null and "fighters" in p: attach(p.fighters)
	_measure(); _warmed = false
	if p != null and "fighters" in p: warm()                     # inside a match view nothing else has to be called

## Optional: the FighterViews, so that trails and flames follow the real bones. setup() finds them itself when the parent has `fighters`.
func attach(views: Array) -> void:
	for i in mini(views.size(), actors.size()): actors[i].view = views[i]

func _fam(i: int) -> String: return cfg.fighter_family.get(actors[i].f.id, "skip") if i >= 0 and i < actors.size() else "skip"
func _pfam(i: int) -> String: return "p%d" % clampi(i, 0, 4)

# ---------------------------------------------------------------- spawning
## Put a drawn cel into the world. Change the returned cel before the tick ends.
func cel(book: String, fam: String, at: Vector2, in_front := true, order := 5) -> FxCel:
	var b := FxArt.book(book); var c := _free(cels_f if in_front else cels_b); c.start(b[rng.randi() % b.size()], FxMat.family(fam), order); c.at = at; return c
## Between the one who strikes and the one who is struck: they stand apart in depth while the picture stands still.
func cel_between(book: String, fam: String, at: Vector2, order := 5) -> FxCel:
	var b := FxArt.book(book); var c := _free(cels_m); c.start(b[rng.randi() % b.size()], FxMat.family(fam), order); c.at = at; return c
func aim(c: FxCel, a: float) -> FxCel: c.rot = a; c.flip = -1.0 if cos(a) < -0.001 else 1.0; return c
func halo(fam: String, at: Vector2, size: float, order := 0) -> FxCel:
	var c := _free(cels_b); c.start(_halo_book[0], FxMat.halo(fam), order); c.at = at; c.s0 = size * 0.1; c.s1 = size * 0.06; return c
func _free(pool: Array[FxCel]) -> FxCel:
	var old: FxCel = pool[0]
	for c in pool:
		if not c.busy: return c
		if not c.loop and c.age > old.age: old = c
	return old
func ghost_of(i: int, frames: int, drift := Vector2.ZERO) -> void:
	var v: FighterView = actors[i].view
	if v == null or not v.visible: return
	var t := FxMat.tones(_fam(i)); var g := ghosts[_ghost_n % ghosts.size()]; _ghost_n += 1; g.snap(v.model, t[FxPen.LIGHT], t[FxPen.MID].lerp(t[FxPen.ACCENT_DARK], 0.35), frames, -0.55 - 0.05 * (_ghost_n % 3), float(_ghost_n % 7) * 0.37, drift)

func _measure() -> void:
	var c := get_viewport().get_camera_3d() if is_inside_tree() else null
	if c == null: return
	var g := c.global_transform; var sz := get_viewport().get_visible_rect().size; var asp := sz.x / maxf(1.0, sz.y); _cam_z = g.origin.z; _ortho = c.projection == Camera3D.PROJECTION_ORTHOGONAL; view_c = Vector2(g.origin.x, g.origin.y) * 10.0; _roll = c.rotation.z
	view_h = (c.size if _ortho else 2.0 * _cam_z * tan(deg_to_rad(c.fov * 0.5))) * 10.0; view_w = view_h * asp
	for q: Array in [[front, Z_F], [back, Z_B], [middle, 0.0]]:
		var k: float = 1.0 if _ortho else (_cam_z - float(q[1])) / _cam_z; (q[0] as Node3D).transform = Transform3D(Basis.from_scale(Vector3(k, k, 1.0)), Vector3(g.origin.x * (1.0 - k), g.origin.y * (1.0 - k), q[1]))
## Effects of the whole picture grow with the view, so they look the same from near and far.
func zoom() -> float: return clampf(view_h / 108.0, 0.8, 1.8)

func _shake(kind: String, dir: Vector2, lv := -1) -> void:
	var s: Array = cfg.shake[kind] if lv < 0 else cfg.shake[kind][lv]
	if float(s[0]) > 0.0: shake.emit(dir, float(s[0]) * zoom(), int(s[1]))
## One place hands out bright flashes: never two close together, never more than the limit in a second (note 14, 8.1).
func _flash(kind: String) -> bool:
	if reduce_flashes or frame - _flash_at < int(cfg.flash.gap_frames): return false
	_flashes = _flashes.filter(func(x: int) -> bool: return frame - x < 60)
	if _flashes.size() >= int(cfg.flash.per_second): return false
	_flash_at = frame; _flashes.append(frame); var s: Array = cfg.flash[kind]; screen_flash.emit(Color(s[0] as String), float(s[1]), int(s[2])); return true
func _impact(kind: String, at: Vector2, frames: int, dark_first := true) -> void:
	impact_frame.emit(kind, frames)
	if reduce_flashes: return
	_flashes = _flashes.filter(func(x: int) -> bool: return frame - x < 60 and x != frame)      # it counts as a flash: same limit, and none may follow close behind
	if _flashes.size() >= int(cfg.flash.per_second): return
	_flash_at = frame; _flashes.append(frame); screen.impact(at, frames, dark_first)

# ---------------------------------------------------------------- events
func on_events(sim: MatchSim, events: Array) -> void:
	_measure()
	for e: Dictionary in events:
		var who := int(e.get("fighter", -1)); var at: Vector2 = e.get("at", Vector2.ZERO); var act: FxActor = actors[who] if who >= 0 and who < actors.size() else null; var fw := act.f.facing if act != null else 1
		match String(e.type):
			"hit": _hit(sim, e)
			"block": _block(e)
			"parry": _parry(e)
			"clash": _clash(e)
			"launch": _launch(e)
			"final_hit": _final(e)
			"ko": _ko(e)
			"respawn": cel("glint", "hero", at + Vector2(0, 9), true, 8).s0 = 2.2; act.respawn()
			"jump": cel("dust:jump", "dust", at, true, 3)
			"double_jump": cel("djump", _fam(who), at + Vector2(0, -0.6), false, 3)
			"land": _land(e, act)
			"dash": _side("dust:dash", at, -fw); act.lines(8)
			"skid": _side("dust:skid", at + Vector2(fw * 4.5, 0), -signf(act.f.vel.x) if absf(act.f.vel.x) > 0.3 else -fw)
			"turn": if absf(act.f.vel.x) > 1.0: _side("dust:step", at, -signf(act.f.vel.x))
			"footstep": step_events = true; if e.get("run", true): _side("dust:step", at - Vector2(fw * 2.0, 0), -fw)      # walking raises no dust
			"fast_fall": cel("glint", "hero", act.f.center(), true, 7).s0 = 0.8
			"tech": cel("dust:land", "dust", at, false, 3); cel("glint", "hero", at + Vector2(0, 5), true, 7).s0 = 1.6
			"knockdown", "bounce": var hard := float(e.get("speed", 2.0)) > 2.4; cel("dust:heavy" if hard else "dust:land", "dust", at, false, 3); if hard: _shake("land_heavy", Vector2(0, -1))
			"dodge": act.dodge()
			"ledge_grab": var s := 1.0 if at.x < 0.0 else -1.0; var l := cel("ledge", "hero", at, true, 6); l.stretch.x = s; cel("glint", "hero", at + Vector2(-s * 0.4, 0.4), true, 7).s0 = 1.15
			"shield_on": act.shield.open()
			"shield_off": act.shield.close()
			"shield_break": _break(act, at)
			"grab": cel("glint", _fam(who), at, true, 7).s0 = 1.3; act.lines(6)
			"grab_break": cel("clash", _fam(who), at, true, 6).s0 = 0.7
			"throw": cel("djump", _fam(who), at, false, 3).rot = 0.5 * fw
			"swing": act.swing(String(e.id), at)
			"big": _big(act)
			"meter_full": _meter(who, at)
			"ult_start": _ult(sim, who, at)
			"ult_hit": _impact("ult_hit", at + Vector2(0, 12), 4)
			"ult_end": pass
			"fx": _named(sim, String(e.name), who, at)

func _side(book: String, at: Vector2, dir: float) -> FxCel: return cel(book + (":l" if dir > 0.0 else ""), "dust", at, true, 3)      # the books are drawn with the cloud going to -x

## How large a hit looks: by the kind of move and its damage, not by how far it sends. 3 belongs to heavies, Go Big and hits that end in a KO.
func hit_size(sim: MatchSim, e: Dictionary) -> int:
	var h: Dictionary = cfg.hit; var d := float(e.get("damage", 0.0)); var m: Dictionary = (actors[e.attacker].f as SimFighter).data.moves.get(String(e.get("id", "")), {})
	if e.get("big", false) or m.get("heavy", false) or String(e.get("id", "")).begins_with("ultimate") or ko_hit(sim, e): return 3
	return 2 if d >= float(h.strong) else (1 if d >= float(h.middle) else 0)
func ko_hit(sim: MatchSim, e: Dictionary) -> bool: return sim != null and float(e.get("kb", 0.0)) >= float(cfg.hit.ko_kb) and SimPredict.is_final(sim, sim.fighters[e.victim])

func _hit(sim: MatchSim, e: Dictionary) -> void:
	var lv := hit_size(sim, e); var type := String(e.get("effect", "normal")); var a := deg_to_rad(float(e.get("angle", 0.0))); var at: Vector2 = e.at; var fam: String = cfg.effect_family.get(type, _fam(e.attacker)); var vic: SimFighter = actors[e.victim].f
	if not type in ["normal", "blunt", "slash", "steam", "beam", "electric", "bite"]: type = "normal"
	if float(e.get("kb", 0.0)) <= 0.0: a = 0.0 if vic.pos.x >= (actors[e.attacker].f as SimFighter).pos.x else PI
	var k := float(cfg.hit.grow) if lv == 3 and (e.get("big", false) or ko_hit(sim, e)) else 1.0; var h := 3 if lv == 3 else 2; var bn := "hit:%s:%d:b" % [type, lv]; var b := aim(cel_between(bn, fam, at) if lv < 2 else cel(bn, fam, at, false, 5), a); var f := aim(cel("hit:%s:%d:f" % [type, lv], fam, at, true, 6), a)
	b.s0 = k; b.s1 = k; b.hold = h; f.s0 = k; f.s1 = k; f.hold = h; var back_off: Vector2 = Vector2(cos(a), sin(a)) * [0.0, 0.6, 1.2, 1.8][lv]; b.at -= back_off; f.at -= back_off      # between the two bodies, not on the face
	if type in ["beam", "electric"] or lv == 3: halo(fam, at, 8.0 + 3.0 * lv, 1).hold = 2
	if lv >= 2 and vic.grounded: var d := cel("dust:land", "dust", vic.pos, false, 2); d.delay = 2
	if lv > 0: _shake("hit", Vector2(cos(a), sin(a)), lv)
	(actors[e.victim] as FxActor).by = int(e.attacker)

func _block(e: Dictionary) -> void:
	var v: FxActor = actors[e.victim]; var c := v.ball(); var d: Vector2 = (e.at as Vector2) - Vector2(c.x, c.y); if d.length() < 0.5: d = Vector2(v.f.facing, 0.2)
	var n := d.normalized(); var b := aim(cel("block", _pfam(e.victim), Vector2(c.x, c.y) + n * (c.z + 0.6), true, 7), n.angle()); b.s0 = 1.0 + minf(0.6, float(e.get("damage", 4.0)) * 0.035); b.s1 = b.s0; v.shield.hit(n)

func _parry(e: Dictionary) -> void:
	var v: FxActor = actors[e.victim]; v.shield.close(true); var at := (v.f.center() + (e.at as Vector2)) * 0.5
	var c := cel("parry", "star", at, true, 9); c.hold = 3; c.s1 = 1.05; halo("star", at, 15.0, 1); _shake("parry", Vector2(-v.f.facing, 0)); aim(cel("hit:normal:1:f", "star", e.at, true, 8), 0.0 if v.f.facing > 0 else PI)

func _clash(e: Dictionary) -> void:
	var a: SimFighter = actors[e.a].f; var b: SimFighter = actors[e.b].f; var c := cel("clash", _fam(e.a), e.at, true, 8); c.rot = atan2(b.pos.y - a.pos.y, absf(b.pos.x - a.pos.x) + 0.01) * 0.5; c.s0 = 1.25; c.s1 = 1.35; halo(_fam(e.a), e.at, 12.0, 1)
	if e.get("big", false): c.s0 = 1.9; c.s1 = 2.1; c.hold = 3; _shake("hit", Vector2(0, 1), 3); halo(_fam(e.a), e.at, 34.0, 1); cel("big", _fam(e.b), e.at, false, 3).s0 = 1.3
	else: _shake("clash", Vector2(0, 1))

func _launch(e: Dictionary) -> void:
	var v: FxActor = actors[e.victim]; var a := deg_to_rad(float(e.angle)); var kb := float(e.kb); var at: Vector2 = e.get("at", v.f.center()); var fam := _fam(v.by) if v.by >= 0 else "skip"
	var k := clampf(0.55 + (kb - 80.0) * 0.006, 0.55, 1.35); var b := aim(cel("launch", fam, at, false, 4), a); b.s0 = k; b.s1 = k * 1.08; v.thrown(fam, kb, a)
	if v.f.pos.y < 3.0 and sin(a) > -0.2: cel("dust:heavy" if kb > 100.0 else "dust:jump", "dust", Vector2(v.f.pos.x, maxf(0.0, v.f.pos.y - 1.0)), false, 3)

func _final(e: Dictionary) -> void:
	var at: Vector2 = e.at; _impact("final", at, 4, true); screen.backdrop("final", at, 54); aim(cel("glint", "hero", at, true, 9), 0.0).s0 = 2.6

func _land(e: Dictionary, act: FxActor) -> void:
	if e.get("heavy", false): cel("dust:heavy", "dust", e.at, false, 3); _shake("land_heavy", Vector2(0, -1))
	elif float(e.get("speed", 1.0)) > 0.7: var c := cel("dust:land", "dust", e.at, false, 3); c.s0 = clampf(0.6 + absf(float(e.get("speed", 1.5))) * 0.17, 0.6, 1.05); c.s1 = c.s0
	act.landed()

func _break(act: FxActor, at: Vector2) -> void:
	act.shield.close(true); var c := cel("shards", _pfam(act.f.index), at, true, 8); c.hold = 3; cel("shards", _pfam(act.f.index), at, false, 4).hold = 2; halo(_pfam(act.f.index), at, 24.0, 1); _shake("shield_break", Vector2(0, 1)); act.dizzy()
	var b := cel("core:tumble", _pfam(act.f.index), at + Vector2(0, 10), true, 9); b.loop = true; b.last = 46; b.s0 = 1.9; b.s1 = 1.2; b.vel = Vector2(-0.5 * act.f.facing, 1.9); b.grav = 0.10

func _big(act: FxActor) -> void:
	var at := act.big_middle(); var fam := _fam(act.f.index); var b := cel("big", fam, at, false, 4); b.s0 = 1.75; b.s1 = 2.0; b.hold = 3; halo(fam, at, 26.0, 1); var r := cel("launch", fam, act.big_point(), false, 3); aim(r, PI * 0.5); r.s0 = 1.2; cel("glint", "hero", at + Vector2(0, 2), true, 8).s0 = 1.6; _shake("big", Vector2(0, 1))

func _meter(who: int, at: Vector2) -> void:
	cel("big", "hero", at, false, 3).s0 = 0.8
	for i in 3: var g := cel("glint", "hero", at + Vector2([-6.0, 5.5, 1.0][i], [2.0, 5.0, 10.0][i]), true, 8); g.delay = i * 4; g.s0 = [1.0, 1.3, 1.7][i]
	actors[who].lines(10)

## The ultimate starts: ink frame, then the world behind goes dark and light runs past.
func _ult(sim: MatchSim, who: int, at: Vector2) -> void:
	var n := int(sim.cinema.get("length", 40)) if not sim.cinema.is_empty() else 40; _impact("ult", at, 3, false); screen.backdrop("ult", at, maxi(24, n + 10)); cel("big", _fam(who), at, false, 5).s0 = 1.5

## A core is lost: a burst through the nearest edge of the picture, bits of the winner, and the core that flies back in. PING.
func _ko(e: Dictionary) -> void:
	var side := String(e.get("side", "right")); var by := int(e.get("attacker", -1)); var fam := _fam(by if by >= 0 else int(e.victim)); var at: Vector2 = e.at; var z := zoom(); actors[e.victim].gone()
	var edge := func() -> Vector2:
		var hw := view_w * 0.5; var hh := view_h * 0.5; var p := Vector2(clampf(at.x, view_c.x - hw * 0.86, view_c.x + hw * 0.86), clampf(at.y, view_c.y - hh * 0.70, view_c.y + hh * 0.74))
		match side: 
			"right": p.x = view_c.x + hw
			"left": p.x = view_c.x - hw
			"top": p.y = view_c.y + hh
			_: p.y = view_c.y - hh
		return p
	var p0: Vector2 = edge.call(); var inward: Vector2 = {"right": Vector2.LEFT, "left": Vector2.RIGHT, "top": Vector2(0, -1)}.get(side, Vector2(0, 1)); var d := (inward + (view_c + Vector2(0, -4) - p0).normalized() * 0.55).normalized(); var a := d.angle()
	for q: Array in [["kosmoke", "smoke", 6, 1.5, 3, 0], ["kofan", fam, 8, 1.35, 3, 0], ["confetti", fam, 9, 1.35, 4, 4]]:
		var c := aim(cel(q[0], q[1], Vector2.ZERO, true, q[2]), a); c.pin = edge; c.s0 = float(q[3]) * z; c.s1 = c.s0 * 1.06; c.hold = q[4]; c.delay = q[5]
	halo(fam, p0, 84.0 * z, 1).hold = 3; _flash("ko"); _shake("ko", -inward)
	var b := cel("core:tumble", _pfam(int(e.victim)), p0 + d * 6.0, true, 10); b.loop = true; b.delay = 5; b.last = 74; b.s0 = 4.6 * z; b.s1 = 2.4 * z; b.vel = d * 3.1 * z + Vector2(0, 1.1 * z if side != "top" else 0.0); b.drag = 0.965; b.grav = 0.075 * z; b.floor_y = 2.4 * z if absf(p0.x + d.x * 60.0) < 80.0 and p0.y > 0.0 else -1e9; b.tag = "ping"
	var g := cel("glint", "star", Vector2.ZERO, true, 11); g.delay = 7; g.hold = 3; g.s0 = 4.2 * z; g.s1 = 3.4 * z; g.pin = func() -> Vector2: return b.at + Vector2(1.6, 2.0) * z

# ---------------------------------------------------------------- cues from the kits
func _named(_sim: MatchSim, n: String, who: int, at: Vector2) -> void:
	var act: FxActor = actors[who]; var f := act.f; var fam := _fam(who)
	match n:
		"skip_whistle": var c := aim(cel("whistle", "hero", act.mouth(), true, 7), 0.55 if f.facing > 0 else PI - 0.55); c.hold = 3; cel("glint", "hero", act.mouth() + Vector2(1.5 * f.facing, 0.8), true, 8).s0 = 0.9
		"skip_rocket": act.rocket(); var j := cel("launch", "flame", act.heel(), false, 4); aim(j, PI * 0.5 if f.pos.y >= 2.0 else -PI * 0.5); j.s0 = 0.75; cel("dust:heavy" if f.pos.y < 2.0 else "dust:puff", "dust", f.pos, false, 3)
		"skip_skim": var r := cel("ripple", fam, Vector2(at.x + f.facing * 2.0, at.y), true, 4); r.s0 = 1.15; r.s1 = 1.25; _side("dust:dash", at, -f.facing); act.skim()
		"skip_heel_fall": act.drop(); aim(cel("launch", fam, at, false, 4), -PI * 0.5).s0 = 0.6
		"skip_heel_land": cel("dust:heavy", "dust", at, false, 4); var h := cel("ripple", fam, at, true, 5); h.s0 = 1.2; aim(cel("hit:blunt:1:b", fam, at, false, 4), PI * 0.5); _shake("land_heavy", Vector2(0, -1)); act.landed()
		"skip_boot_kick": aim(cel("hit:blunt:1:b", fam, at, false, 4), 0.2 if f.facing > 0 else PI - 0.2); act.lines(6)
		"skip_lace_yank": act.yank(at); cel("glint", fam, at + Vector2(0, 3), true, 7).s0 = 0.9
		"boot_bounce": cel("dust:land", "dust", at, false, 3).s0 = 0.75
		"skip_boot_on": cel("djump", fam, at + Vector2(0, 1.0), true, 5).s0 = 0.8; cel("glint", "hero", act.toe() + Vector2(0, 1.5), true, 7).s0 = 1.2
		"skip_giant_stomp": _stomp(fam, at)

func _stomp(fam: String, at: Vector2) -> void:
	var c := cel("crater", "ground", at + Vector2(0, -0.25), true, 0); c.loop = true; c.last = 150; c.tag = "crater"; var w := cel("stompwave", "dust", at, true, 5); w.s0 = 1.45; w.s1 = 1.75; w.hold = 3; var w2 := cel("stompwave", fam, at, false, 2); w2.s0 = 1.7; w2.s1 = 2.0; w2.hold = 2
	var r := cel("ripple", fam, at, true, 4); r.s0 = 3.6; r.s1 = 4.4; r.hold = 3
	for i in 11: var s := cel("slab", "ground", at + Vector2(rng.randf_range(-20, 20), 2), i % 3 > 0, 6); var o := s.at.x - at.x; s.loop = true; s.last = 58; s.s0 = rng.randf_range(0.8, 1.7); s.s1 = s.s0 * 0.7; s.vel = Vector2(o * 0.055 + signf(o) * 0.35, rng.randf_range(1.9, 3.4)); s.grav = 0.115; s.hold = 3; s.floor_y = -400.0
	halo(fam, at, 80.0, 1); _flash("stomp"); _shake("stomp", Vector2(0, -1))

# ---------------------------------------------------------------- every frame
func tick(sim: MatchSim) -> void:
	frame += 1; _measure()
	for a in actors: a.tick(sim)
	_articles(sim)
	for c in cels_b: c.step()
	for c in cels_m: c.step()
	for c in cels_f:
		var vy := c.vel.y; c.step()
		if c.busy and c.tag == "ping" and vy < -0.4 and c.vel.y > 0.0: cel("glint", "star", c.at + Vector2(0, 1), true, 11).s0 = 2.0
	for g in ghosts: g.step()
	screen.tick(view_c, view_h, view_w / view_h, _cam_z, _ortho, _roll)

## Things in the air: the kicked boot draws a trail with its lace, the giant boot throws its shadow before it.
func _articles(sim: MatchSim) -> void:
	var seen := {}; var shoe: SimArticle = null
	for a: SimArticle in sim.articles:
		if a.kind == "other_shoe": shoe = a; _giant(sim, a)
		if a.kind != "boot": continue
		seen[a.id] = true
		if not _boots.has(a.id): var t := FxRibbon.new(); back.add_child(t); t.begin(FxMat.family(_fam(a.owner)), 2); var l := FxRibbon.new(); back.add_child(l); l.begin(FxMat.family(_fam(a.owner)), 3); _boots[a.id] = [t, l]
		var tr: FxRibbon = _boots[a.id][0]; var la: FxRibbon = _boots[a.id][1]; var mid := a.pos + Vector2(0, 3.4); var fast: bool = a.pos.distance_to(a.prev_pos) > 0.9 and not a.vars.get("resting", false)
		if fast: tr.add(mid, 11); la.add(mid, 16); tr.drain = maxf(0.0, tr.drain - 0.25); la.drain = tr.drain
		else: tr.drain = minf(1.0, tr.drain + 0.14); la.drain = tr.drain; if tr.drain >= 1.0: tr.path.clear(); la.path.clear()
		if a.vars.get("returning", false) and not (actors[a.owner] as FxActor).f.dead: la.drain = 0.0; la.draw_cord((actors[a.owner] as FxActor).hand(), mid, 0.62, 1.1, frame * 0.9)
		else: la.draw_lace(0.66, 1.0, (frame / 2) * 1.7)
		tr.draw_speed(5.0 if a.hit.size() > 0 else 3.2, frame / 2, false)
	for id in _boots.keys():
		if seen.has(id): continue
		var tr: FxRibbon = _boots[id][0]; tr.drain += 0.2; (_boots[id][1] as FxRibbon).visible = false
		if tr.drain >= 1.0: tr.queue_free(); (_boots[id][1] as FxRibbon).queue_free(); _boots.erase(id)
		else: tr.draw_speed(4.0, frame / 2, false)
	if shoe == null and _shoe != null: _shoe.queue_free(); _shoe = null; _fall.on = false
	if _fall.on or _fall.visible: _fall.drain = 0.0 if _fall.on else _fall.drain + 0.2; _fall.draw_speed(34.0, frame / 2)
	var aim_x := 1e9; var own := 0
	for a in actors: if a.f.vars.has("aim"): aim_x = float(a.f.vars.aim); own = a.f.index
	if aim_x < 1e8: _aim(sim, aim_x, shoe, own)
	else: _hush = 0; _shadow.visible = false

## The giant boot itself. It is squashed for a moment when it lands, and trails wide streaks while it falls.
func _giant(sim: MatchSim, a: SimArticle) -> void:
	if ResourceLoader.exists("res://src/view/articles/other_shoe.gd") or actors[a.owner].view == null: return
	if _shoe == null: _shoe = FxShoe.new(); add_child(_shoe); _shoe.setup(actors[a.owner].view); _fall.clear(); _fall.begin(FxMat.family(_fam(a.owner)), 0); _shoe_down = -1
	var falls := a.pos.y < a.prev_pos.y - 0.5; var y: float = sim.stage.ground[0].y
	if _shoe_down < 0 and a.pos.y < y + 0.5: _shoe_down = 0; _fall.on = false
	elif _shoe_down >= 0: _shoe_down += 1
	var sq: float = [0.16, 0.16, 0.12, 0.12, 0.05, 0.05, -0.03, -0.03][_shoe_down] if _shoe_down >= 0 and _shoe_down < 8 else (-0.05 if falls else 0.0)
	_shoe.place(a.pos, a.facing, get_viewport().get_visible_rect().size.y / view_h if is_inside_tree() else 6.0, sq)
	if falls: _fall.add(a.pos + Vector2(0, 40), 9)

## Where the shoe will land: a sole-shaped shadow that grows and darkens, with a hard ring of marks in the owner's colour that closes in.
func _aim(sim: MatchSim, x: float, shoe: SimArticle, own: int) -> void:
	if not sim.cinema.is_empty(): _shadow.visible = false; return      # first the close-up, then the aiming
	_hush += 1
	var y: float = sim.stage.ground[0].y; var fall := 0.0 if shoe == null else clampf(1.0 - (shoe.pos.y - y) / 260.0, 0.0, 1.0); var up := shoe != null and shoe.age > 36
	if up: _shadow.visible = false; return
	var pen := FxRibbon.pen; pen.wipe(); var R := lerpf(9.0, 16.0, minf(1.0, _hush / 60.0)) if shoe == null else lerpf(16.0, 31.0, fall); var sq := 0.15; var c := Vector2(x, y + 0.1); var o := PackedVector2Array(); var q := PackedVector2Array(); var ph := (frame / 2) * 0.05
	for i in 44: var a := TAU * i / 44.0; var nar := 1.0 - 0.16 * cos(a * 2.0 + PI) * float(cos(a) > -0.3); var p := Vector2(cos(a) * R, sin(a) * R * sq * nar); o.append(c + p); q.append(c + p * 0.80)
	pen.band(o, q, FxPen.DEEP); pen.fan(c, q, FxPen.INK)
	var rr := R + lerpf(9.0, 2.2, FxPen.out(minf(1.0, _hush / 50.0))) + (0.0 if shoe == null else 1.4 * float((frame / 3) % 2))
	for i in 12:
		var a0 := TAU * i / 12.0 + ph; var pts := []
		for s in [0.0, 0.5, 1.0]: var a: float = a0 + s * 0.30; pts.append([c + Vector2(cos(a) * rr, sin(a) * rr * sq), c + Vector2(cos(a) * (rr + 2.1), sin(a) * (rr + 2.1) * sq - 0.05), c + Vector2(cos(a) * (rr - 0.5), sin(a) * (rr - 0.5) * sq - 0.32), c + Vector2(cos(a) * (rr + 2.7), sin(a) * (rr + 2.7) * sq - 0.42)])
		for s in 2: pen.poly(PackedVector2Array([pts[s][2], pts[s + 1][2], pts[s + 1][3], pts[s][3]]), FxPen.SHADE)
		for s in 2: pen.poly(PackedVector2Array([pts[s][0], pts[s + 1][0], pts[s + 1][1], pts[s][1]]), FxPen.ACCENT if i % 3 else FxPen.WHITE)
	for s: float in [-1.0, 1.0]: for i in 3:                                       # arrows that point at the place
		var px := x + s * (rr + 5.0 + i * 3.4 - fmod(frame * 0.25, 3.4)); var py := y + 0.2; pen.poly(PackedVector2Array([Vector2(px - s * 1.3, py), Vector2(px + s * 1.1, py + 1.5), Vector2(px + s * 0.5, py), Vector2(px + s * 1.1, py - 1.0)]), FxPen.WHITE if own >= 0 else FxPen.MID)
	_shadow.done()

# ---------------------------------------------------------------- loading
## Bakes every book that these fighters can need and draws every material once (3 frames). setup() calls it when the parent has `fighters`; call it yourself otherwise. A second call does nothing.
func warm() -> void:
	if _warmed: return
	_warmed = true
	for b in books(): FxArt.book(b)
	var i := 0; var fams := ["skip", "star", "dust", "smoke", "steam", "beam", "electric", "bite", "flame", "hero", "ground", "shadow", "p0", "p1", "p2", "p3", "p4"]
	for f: String in fams:
		for s in 2:
			var m := MeshInstance3D.new(); m.mesh = FxArt.book("glint")[0][2] if s == 0 else _halo_book[0][0]; m.material_override = FxMat.family(f) if s == 0 else FxMat.halo(f); _warm(m, i); i += 1
	for a in actors: var m := MeshInstance3D.new(); m.mesh = a.shield.stone.mesh; m.material_override = a.shield.mat; _warm(m, i); i += 1
	var g := MeshInstance3D.new(); g.mesh = a_mesh(); g.material_override = ghosts[0].mat; _warm(g, i); i += 1
	for sm: ShaderMaterial in [screen.bm, screen.im]: var m := MeshInstance3D.new(); m.mesh = screen.back.mesh; m.material_override = sm; m.extra_cull_margin = 9000.0; _warm(m, i, sm == screen.im); i += 1
	screen.im.set_shader_parameter("show", 0.0); _warm_left = 3

var _warm_nodes: Array[Node3D] = []; var _warm_left := 0; var _warmed := false
func a_mesh() -> Mesh: return actors[0].view.model.mi.mesh if actors.size() > 0 and actors[0].view != null else FxArt.book("glint")[0][2]
## Tiny things far below the middle of the picture: drawn, so every shader is compiled, but nobody sees them. They remove themselves.
func _warm(m: MeshInstance3D, i: int, full := false) -> void:
	add_child(m); _warm_nodes.append(m)
	if full: m.scale = Vector3.ONE * 0.0001
	else: m.position = Vector3(view_c.x * 0.1 + (i % 12 - 6) * 0.02, view_c.y * 0.1, -8.0); m.scale = Vector3.ONE * 0.001
func _process(_d: float) -> void:
	if _warm_left > 0:
		_warm_left -= 1
		if _warm_left == 0:
			for n in _warm_nodes: n.queue_free()
			_warm_nodes.clear(); screen.im.set_shader_parameter("show", 1.0)

func books() -> Array: return books_of(actors.map(func(a: FxActor) -> Dictionary: return a.f.data.moves))
## The same without a match: the moves of all fighters who may come (Warmup draws them ahead, behind the title).
static func books_of(all_moves: Array) -> Array:
	var o := ["dust:dash", "dust:dash:l", "dust:skid", "dust:skid:l", "dust:land", "dust:heavy", "dust:jump", "dust:step", "dust:step:l", "dust:puff", "smokering", "djump", "launch", "block", "parry", "clash", "shards", "core:still", "core:tumble", "charge", "big", "glint", "ledge", "disc", "kofan", "kosmoke", "confetti", "flame", "flamebit", "ripple", "stompwave", "crater", "slab", "whistle", "lines", "thrust"]; var types := {"normal": true, "blunt": true}
	for mv: Dictionary in all_moves:
		for m: Dictionary in mv.values():
			for h: Dictionary in m.get("hitboxes", []): types[String(h.get("effect", "normal"))] = true
	for t: String in types: if t in ["normal", "blunt", "slash", "steam", "beam", "electric", "bite"]: for l in 4: o.append("hit:%s:%d:b" % [t, l]); o.append("hit:%s:%d:f" % [t, l])
	return o

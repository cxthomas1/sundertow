class_name SimPractice
extends RefCounted
## Training, on when the match configuration has "practice": dummies that need no player, damage that comes back or stays, and frame data to read.
## A dummy is only an InputFrame: it obeys the same rules as everybody. Names and keys: README.md in this folder.

const KINDS := ["", "stand", "shield", "jump", "attack"]
const MODES := ["free", "back", "held"]

var fill_meter := false
var last := {}                         # the last hit, block or parry, see README.md
var dummies: PackedStringArray = []    # per fighter: one of KINDS, "" = its controller plays
var percents: PackedFloat32Array = []
var modes: PackedStringArray = []

var _sim: WeakRef
var _inp := InputFrame.new()
var _wait := PackedInt32Array()        # frames since a fighter is free again
var _count := {}                       # open question: who is free first after `last`
var _string := {}                      # victim -> [hits, damage] without a free frame in between

func setup(sim: MatchSim, list: Array) -> void:
	_sim = weakref(sim)
	for i in list.size():
		var c: Dictionary = list[i]; dummies.append(""); percents.append(0.0); modes.append("free"); _wait.append(0)
		set_dummy(i, str(c.get("dummy", ""))); set_percent(i, float(c.get("percent", 0.0)), str(c.get("percent_mode", "free")))

func set_dummy(i: int, kind: String) -> void:
	if KINDS.has(kind): dummies[i] = kind
	else: push_error("no dummy '%s'" % kind)
func set_percent(i: int, value: float, mode := "free") -> void:
	if not MODES.has(mode): push_error("no percent mode '%s'" % mode); return
	percents[i] = clampf(value, 0.0, 999.0); modes[i] = mode; (_sim.get_ref() as MatchSim).fighters[i].percent = percents[i]

## Everybody back to the start, with the chosen damage.
func reset() -> void:
	var sim: MatchSim = _sim.get_ref(); sim.cinema = {}; last = {}; _count = {}; _string.clear()
	for a in sim.articles: sim.remove_article(a, "reset")
	sim.articles.clear()
	for f in sim.fighters:
		SimGrab.let_go(sim, f)
		if f.move_open: f.move_open = false; f.kit.move_end(sim, f)
		sim.place(f, sim.stage.spawns[f.index % sim.stage.spawns.size()]); f.set_state("idle"); f.percent = percents[f.index]; f.meter = 0.0; f.stale.clear(); f.inp.clear()

# ---------- called by the match
func input(f: SimFighter, given: InputFrame) -> InputFrame:
	var kind := dummies[f.index]
	if kind == "": return given
	var sim: MatchSim = _sim.get_ref(); _inp = InputFrame.new()
	if f.state == "respawn": _inp.stick = Vector2(0, -1); return _inp
	var beat := sim.rules.practice_beat
	match kind:
		"shield": _inp.shield = f.grounded or f.state == "shield"
		"jump": _inp.jump = f.state == "jumpsquat" or f.state == "jump" or (f.state == "idle" and f.state_frame > beat)
		"attack":
			var o := _nearest(sim, f)
			if o != null and f.state == "idle" and f.state_frame > beat: _inp.attack = true; _inp.stick = Vector2(0.5 * (1.0 if o.pos.x >= f.pos.x else -1.0), 0)
	return _inp

static func _nearest(sim: MatchSim, f: SimFighter) -> SimFighter:
	var best: SimFighter = null
	for o in sim.fighters:
		if o != f and not o.dead and (best == null or absf(o.pos.x - f.pos.x) < absf(best.pos.x - f.pos.x)): best = o
	return best

## Before the power of a hit is worked out.
func before_hit(v: SimFighter) -> void:
	if modes[v.index] == "held": v.percent = percents[v.index]
func returned(f: SimFighter) -> void: f.percent = percents[f.index]

## End of a tick: damage that comes back, and who is free first.
func tick(sim: MatchSim) -> void:
	for e: Dictionary in sim.events:
		if e.type == "hit" or e.type == "block" or e.type == "parry": _seen(sim, e)
	for f in sim.fighters:
		if fill_meter: f.meter = sim.rules.meter_max
		var free := is_free(f); _wait[f.index] = _wait[f.index] + 1 if free else 0
		if free and _wait[f.index] == 1: _string.erase(f.index)
		if modes[f.index] == "held" and f.hitlag == 0: f.percent = percents[f.index]
		if modes[f.index] == "back" and _wait[f.index] == sim.rules.practice_back: f.percent = percents[f.index]
		if dummies[f.index] == "shield" and f.state == "shield": f.shield = minf(sim.rules.shield_max, f.shield + sim.rules.shield_drain + sim.rules.shield_regen)
	if _count.is_empty(): return
	var a: SimFighter = sim.fighters[_count.a]; var v: SimFighter = sim.fighters[_count.v]
	if _count.fa < 0 and is_free(a): _count.fa = sim.frame
	if _count.fv < 0 and is_free(v): _count.fv = sim.frame
	if _count.fa < 0 or _count.fv < 0: return
	last.advantage = _count.fv - _count.fa; _count = {}
	sim.emit("advantage", {"attacker": last.attacker, "victim": last.victim, "id": last.id, "on": last.on, "frames": last.advantage})

func _seen(sim: MatchSim, e: Dictionary) -> void:
	var a: SimFighter = sim.fighters[e.attacker]; var v: SimFighter = sim.fighters[e.victim]; var id := str(e.id); var m: Dictionary = a.data.moves.get(id, {})
	var s: Array = _string.get(v.index, [0, 0.0])
	if e.type == "hit": s = [s[0] + 1, s[1] + e.damage]; _string[v.index] = s
	last = {"attacker": a.index, "victim": v.index, "id": id, "on": e.type, "damage": e.damage, "kb": e.get("kb", 0.0), "first_hit": m.get("first_hit", 0), "total": m.get("total", 0),
		"hitstun": v.hitstun, "string": s[0], "string_damage": s[1]}
	_count = {"a": a.index, "v": v.index, "fa": -1, "fv": -1}

## Free to start the next thing. A shield counts: it can be left with a jump, a grab or a dodge.
static func is_free(f: SimFighter) -> bool:
	if f.hitlag > 0 or f.dead or f.launch_pending or f.hitstun > 0: return false
	if f.state == "attack": return f.move_frame >= f.move.cancel_frame
	return f.state in ["idle", "walk", "dash", "run", "skid", "turn", "crouch", "jump", "double_jump", "fall", "tumble", "shield"]

## The running move of fighter i, {} when there is none.
func frame_data(i: int) -> Dictionary:
	var f: SimFighter = (_sim.get_ref() as MatchSim).fighters[i]
	if f.state != "attack" or f.move.is_empty(): return {}
	return move_data(f.move, f.move_frame)
## The same for any move, also for a move list in the menu: move_data(FighterData.get_for(id).moves[slot]).
static func move_data(m: Dictionary, frame := 0) -> Dictionary:
	var first: int = m.first_hit; var stop: int = m.last_hit; var damage := 0.0; var angle := 0.0
	for h: Dictionary in m.hitboxes:
		if h.damage > damage: damage = h.damage; angle = h.angle
	if m.has("grab"): first = m.grab.frames[0]; stop = m.grab.frames[1]
	elif m.has("spawn"): first = m.spawn.frame; stop = first; damage = m.spawn.damage; angle = m.spawn.angle
	elif m.has("throw"): first = m["throw"].release; stop = first; damage = m["throw"].damage; angle = m["throw"].angle
	elif m.has("pummel"): first = m.pummel.frame; stop = first; damage = float(m.pummel.damage)
	return {"id": m.id, "frame": frame, "total": m.total, "first_hit": first, "last_hit": stop, "free": mini(m.cancel_frame, m.total + 1), "landing_lag": m.landing_lag if m.air else 0,
		"phase": "startup" if frame < first else ("active" if frame <= stop else "recovery"), "damage": damage, "angle": angle}

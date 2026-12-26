class_name FighterData
extends RefCounted
## Everything fixed about one fighter: fighter.json and moves.json, cleaned up once and shared by all copies.
## Moves stay Dictionaries, with whole numbers as ints, offsets as Vector2 and defaults filled in.

static var _cache := {}

var id := ""
var raw := {}               # fighter.json as it is
var moves := {}             # id -> move
var kit_data := {}          # raw.kit
var steps := {}             # {walk, run, and with "_off" without the giant part: {len: frames of the loop, at: [near foot comes down, far foot]}}
var weight: float
var walk: float
var dash: float
var run: float
var dash_frames: int
var traction: float
var air_speed: float
var air_accel: float
var air_friction: float
var gravity: float
var fall: float
var fast_fall: float
var jumps: int
var jumpsquat: int
var height: float
var width: float
var hurtboxes: Array        # [{a: Vector2, b: Vector2, r: float}], x = forward
var crouch_hurtboxes: Array
var down_hurtboxes: Array
var shield_radius: float
var shield_center: Vector2
var ledge_reach: Vector2
var hang_offset: Vector2    # feet below and outside the ledge while hanging: [out, down]
var hold_offset: Vector2    # where a grabbed fighter hangs
var jump_v := {}            # "full", "short", "double" -> Vector2(first speed, gravity during the first frames)

static func get_for(fid: String) -> FighterData:
	if not _cache.has(fid):
		var base := "res://data/fighters/%s/" % fid
		_cache[fid] = make(fid, _read(base + "fighter.json"), _read(base + "moves.json"))
	return _cache[fid]

## Drop cached data, so that changed files are read again by the next match.
static func clear_cache() -> void: _cache.clear()
## Use data made in code under this id (tests, tuning tools).
static func register(d: FighterData) -> void: _cache[d.id] = d

static func _read(path: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert(d is Dictionary, "bad JSON: " + path)
	return d

static func make(fid: String, fighter: Dictionary, moves_json: Dictionary) -> FighterData:
	var o := FighterData.new()
	o.id = fid
	o.raw = fighter
	o._read_stats(fighter)
	for k in moves_json:
		o.moves[k] = _clean_move(k, moves_json[k])
	for k in o.moves.keys():
		if o.moves[k].has("land_hit"): o._add_land_move(k)
	for k in o.moves: o._add_hurt(o.moves[k])
	return o

func _read_stats(d: Dictionary) -> void:
	var rules := SimRules.get_rules()
	weight = d.weight; walk = d.walk; dash = d.dash; run = d.run; dash_frames = int(d.dash_frames); traction = d.traction
	air_speed = d.air_speed; air_accel = d.air_accel; air_friction = d.get("air_friction", 0.012)
	gravity = d.gravity; fall = d.fall; fast_fall = d.fast_fall
	steps = d.get("steps", rules.steps)
	jumps = int(d.get("jumps", 2)); jumpsquat = int(d.get("jumpsquat", 3))
	height = d.height; width = d.width
	kit_data = d.get("kit", {})
	hurtboxes = _capsules(d.hurtboxes)
	crouch_hurtboxes = _capsules(d.get("crouch_hurtboxes", d.hurtboxes))
	var hw := height * 0.36
	down_hurtboxes = _capsules(d.get("down_hurtboxes", [{"a": [-hw, 2.6], "b": [hw, 2.6], "r": 2.6}]))
	shield_radius = d.get("shield_radius", height * 0.65)
	shield_center = vec(d.get("shield_center", [0, height * 0.5]))
	ledge_reach = vec(d.get("ledge_reach", [8, height]))
	hang_offset = vec(d.get("hang_offset", [width * 0.5 + 0.4, height * 1.05]))
	hold_offset = vec(d.get("hold_offset", rules.hold_offset))
	jump_v = {
		"full": jump_speeds(d.jump, gravity), "short": jump_speeds(d.short_hop, gravity),
		"double": jump_speeds(d.get("double_jump", d.jump), gravity)}

## First speed and rise gravity for a jump of height h: rules.jump_rise_share of it is done after rules.jump_rise_frames, then normal gravity.
static func jump_speeds(h: float, g: float) -> Vector2:
	var rules := SimRules.get_rules()
	var n := float(rules.jump_rise_frames)
	var v4 := -g / 2.0 + sqrt(g * g / 4.0 + 2.0 * (1.0 - rules.jump_rise_share) * g * h)
	var launch_g := (rules.jump_rise_share * h - n * v4) / (n * (n + 1.0) / 2.0)
	return Vector2(v4 + n * launch_g, launch_g)

static func vec(a: Variant) -> Vector2:
	return a if a is Vector2 else Vector2(a[0], a[1])
static func _capsules(a: Array) -> Array:
	var o := []
	for c: Dictionary in a: o.append({"a": vec(c.a), "b": vec(c.get("b", c.a)), "r": float(c.r)})
	return o

static func _ints(a: Array) -> Array:
	var o := []
	for v in a: o.append(_ints(v) if v is Array else int(v))
	return o

static func _clean_move(mid: String, src: Dictionary) -> Dictionary:
	var m: Dictionary = src.duplicate(true)
	m.id = mid
	m.anim = m.get("anim", mid)
	m.total = int(m.total)
	m.cancel_frame = int(m.get("cancel_frame", m.total + 1))   # first frame another action may start
	m.anim_end = int(m.get("anim_end", m.total))
	m.air = bool(m.get("air", false))
	m.landing_lag = int(m.get("landing_lag", 0))
	m.special_fall = bool(m.get("special_fall", false))
	m.until_land = bool(m.get("until_land", false))
	m.air_uses = int(m.get("air_uses", 0))
	m.heavy = m.has("charge")
	m.hitboxes = m.get("hitboxes", [])
	m.first_hit = 0; m.last_hit = 0
	var i := 0
	for h: Dictionary in m.hitboxes:
		_clean_hitbox(h, i); i += 1
		m.first_hit = h.frames[0] if m.first_hit == 0 else mini(m.first_hit, h.frames[0])
		m.last_hit = maxi(m.last_hit, h.frames[1])
	if m.has("land_hit"): _clean_hitbox(m.land_hit, 0); m.land_hit.prev = -1
	if m.has("autocancel"): m.autocancel = _ints(m.autocancel)
	if m.get("invuln") != null: m.invuln = _ints(m.invuln)
	else: m.erase("invuln")
	m.motion = m.get("motion", [])
	m.hold_at = 0
	for q: Dictionary in m.motion: q.frames = _ints(q.frames); m.hold_at = maxi(m.hold_at, q.frames[1])     # "until_land" waits on the last motion frame
	_link_boxes(m.hitboxes)
	if not m.hitboxes.is_empty(): m.swing_at = m.hitboxes[0].offset2
	elif m.has("grab"): m.swing_at = vec(m.grab.offset)
	# first frame on which this move may catch a ledge, 0 = never
	m.ledge_from = int(m.get("ledge_from", (m.motion[0].frames[0] + 5 if m.special_fall and not m.motion.is_empty() else 0)))
	if m.has("big"):
		m.big.reach = float(m.big.get("reach", 1.6)); m.big.radius = float(m.big.get("radius", 5.0))
		m.big.windup = vec(m.big.get("windup", [-6, 7]))
	if m.has("hurtboxes"):
		for w: Dictionary in m.hurtboxes: w.frames = _ints(w.frames); w.boxes = _capsules(w.boxes)
	if m.has("charge"):
		m.charge.frame = int(m.charge.frame); m.charge.max = int(m.charge.max); m.charge.hold = int(m.charge.hold)
	if m.has("grab"): m.grab.frames = _ints(m.grab.frames); m.grab.offset = vec(m.grab.offset)
	if m.has("pummel"): m.pummel.frame = int(m.pummel.frame)
	if m.has("throw"): m["throw"].release = int(m["throw"].release); _clean_hit(m["throw"])
	if m.has("spawn"): m.spawn.frame = int(m.spawn.frame); m.spawn.offset = vec(m.spawn.offset); _clean_hit(m.spawn)
	if m.has("cancel"): m.cancel.from = int(m.cancel.get("from", 0))
	if m.has("armor") and m.armor != null: m.armor.frames = _ints(m.armor.frames)
	if m.has("ultimate"):
		for k in ["startup", "freeze", "lock", "impact", "length", "aim_frames"]:
			if m.ultimate.has(k): m.ultimate[k] = int(m.ultimate[k])
	if m.has("stomp"): _clean_hit(m.stomp)
	return m

## A box that starts right after another one of its group is swept from there, so an arc has no holes.
static func _link_boxes(hs: Array) -> void:
	for h: Dictionary in hs:
		h.prev = -1
		for o: Dictionary in hs:
			if o.id != h.id and o.group == h.group and o.frames[1] == h.frames[0] - 1: h.prev = o.id

static func _clean_hitbox(h: Dictionary, i: int) -> void:
	h.id = i
	h.frames = _ints(h.frames)
	h.offset = vec(h.offset)
	h.offset2 = vec(h.get("offset2", h.offset))
	if h.has("big"): h.big.offset = vec(h.big.offset); h.big.offset2 = vec(h.big.get("offset2", h.big.offset)); h.big.radius = float(h.big.radius)
	h.group = int(h.get("group", 0))
	_clean_hit(h)

## A number, or "auto" (361 in the paper kits means the same).
static func angle_of(a: Variant) -> float: return CombatMath.AUTO_ANGLE if a is String or is_equal_approx(float(a), 361.0) else float(a)

## Defaults for everything that can hit: move hitboxes, articles, throws.
static func _clean_hit(h: Dictionary) -> void:
	h.radius = float(h.get("radius", 4.0)); h.damage = float(h.get("damage", 0.0)); h.angle = angle_of(h.get("angle", "auto"))
	h.bkb = float(h.get("bkb", 0)); h.kbg = float(h.get("kbg", 0)); h.set_kb = float(h.get("set_kb", 0))
	h.hitlag = float(h.get("hitlag", 1.0)); h.sdi = float(h.get("sdi", 1.0)); h.shieldstun = float(h.get("shieldstun", 1.0))
	h.effect = h.get("effect", "normal"); h.sfx = h.get("sfx", "hit_medium")

## What can be hit in each frame of a move: m.hurt[frame] = list of capsules, only for the frames that differ from the standing body.
## "hurtboxes" replaces the whole body for some frames, "head" moves its second capsule (the head) and "limbs" adds arms and legs that reach out.
func _add_hurt(m: Dictionary) -> void:
	m.hurt = {}
	for w: Dictionary in m.get("hurtboxes", []):
		for n in range(w.frames[0], w.frames[1] + 1):
			if not m.hurt.has(n): m.hurt[n] = w.boxes
	for w: Dictionary in m.get("head", []):
		var at := vec(w.at)
		for n in range(int(w.frames[0]), int(w.frames[1]) + 1): var l: Array = (m.hurt.get(n, hurtboxes) as Array).duplicate(); l[1] = {"a": at, "b": at, "r": l[1].r}; m.hurt[n] = l
	for w: Dictionary in m.get("limbs", []):
		var c: Dictionary = _capsules([{"a": w.a, "b": w.b, "r": w.get("r", raw.get("limb_radius", SimRules.get_rules().limb_radius))}])[0]
		for n in range(int(w.frames[0]), int(w.frames[1]) + 1): var l: Array = (m.hurt.get(n, hurtboxes) as Array).duplicate(); l.append(c); m.hurt[n] = l

## "land_hit" becomes its own short ground move, started by the landing: <id>_land.
func _add_land_move(mid: String) -> void:
	var m: Dictionary = moves[mid]
	var h: Dictionary = m.land_hit.duplicate(true)
	moves[mid + "_land"] = _clean_move(mid + "_land", {
		"total": maxi(m.landing_lag, int(h.frames[1])), "hitboxes": [h], "anim": m.get("landing", "land_heavy"), "is_landing": true})

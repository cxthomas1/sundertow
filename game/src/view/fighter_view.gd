class_name FighterView
extends Node3D
## One fighter on screen: turns SimFighter state into pose, place, freeze shake, flash, swelling and outline width.

const S := 0.1
var model := FighterModel.new()
var lib: AnimLibrary
var f                               # SimFighter
var _face_t := 1.0
var _pop := 0; var _pop_c := Color.WHITE      # frames in which the body is drawn in one strong colour
var _push := Vector2.ZERO           # a struck fighter is drawn this far out along its launch while the picture stands still, in u
var _z := 0.0; var _deep := 0.0     # in front of (+) or behind (-) the fight plane, in u: who strikes is in front
var safe_c := Color("#2f6fff")      # outline of a fighter nobody can hit
var own_c := Color.WHITE            # colour of the player
var rim := 0.0; var rim_c := Color("#dfe8ff"); var rim_px := 2.0      # 0..1: how much of the pale line outside the ink, for a dark picture behind; its colour and its width at full strength
var _blink := 90
var _seed := 0
var kit_view = null                 # optional extra script res://src/view/kits/<id>.gd
var ghost := false

func setup(sf, seed_offset := 0) -> void:
	f = sf; _seed = seed_offset * 37 + 11; add_child(model); model.setup(f.id, f.palette); lib = AnimLibrary.get_for(f.id)
	if model.has_tag("noboot"): model.set_tag_visible("noboot", false)
	var p := "res://src/view/kits/%s.gd" % f.id
	if ResourceLoader.exists(p): kit_view = load(p).new(); kit_view.setup(self)
	tick(null, 100.0, 10.0)

## The whole body in three tones of one colour for a few frames.
func glow(c: Color, frames: int) -> void: _pop_c = c; _pop = frames
## Hit: pushed out along the launch for the time of the freeze, behind the one who strikes.
func struck(push: Vector2, c: Color, frames: int, depth: float) -> void: _push = Vector2(push.x, maxf(push.y, 0.0) if f.grounded else push.y); _z = -depth; _deep = _z; glow(c, frames)
func strikes(depth: float) -> void: _z = depth; _deep = _z

## px_u: screen pixels per u, for a constant outline.
func tick(sim, screen_h: float, px_u: float) -> void:
	visible = not f.dead
	if not visible: return
	var frozen: bool = f.hitlag > 0
	var pose := lib.sample(_anim(), f.anim_frame).duplicate()
	var off := Vector2.ZERO
	if frozen and f.hitlag_victim: # the victim shakes, sideways on the ground, all ways in the air. It fades as the freeze ends.
		var a := minf(2.4, 0.5 + f.launch_kb * 0.012) * clampf(float(f.hitlag) / maxf(1.0, f.hitlag_total), 0.25, 1.0); var s := 1.0 if (f.hitlag / 2) % 2 == 0 else -1.0
		off = Vector2(a * s, 0.0 if f.grounded else a * 0.7 * (1.0 if (f.hitlag / 3) % 2 == 0 else -1.0))
	if not frozen: _push *= 0.5; _z = 0.0; if _push.length() < 0.05: _push = Vector2.ZERO
	if frozen and f.hitlag_victim: off += _push
	elif f.charge > 0.0: off = Vector2(0.35 * f.charge * (1.0 if int(f.anim_frame + f.charge * 60.0) % 2 == 0 else -1.0), 0)
	if not frozen: off += _push
	if f.tumble and not frozen and f.hitstun > 0 and not f.grounded: # stretch along the launch, spin comes from the animation
		var sp: float = f.kb_vel.length(); pose.st = [rad_to_deg(atan2(f.kb_vel.y, f.kb_vel.x * f.facing)), clampf(sp * 0.03, 0.0, 0.32)]
	if f.big > 1.01: _swell(pose, f.big)
	_blink -= 1
	if _blink <= 0: _blink = 120 + (_seed * 31 + int(f.pos.x * 7.0)) % 130; 
	if _blink < 5 and pose.get("x", 0) in [0, "idle"]: pose.x = "blink"
	model.aura_power = (1.0 + 0.5 * clampf(f.big - 1.0, 0.0, 1.0)) if not f.move.is_empty() and _aura_move(f.move) else 0.7
	model.floor_y = f.pos.y * S if f.grounded else -1000.0; model.turn = f.rot if f.state in ["held", "thrown"] else 0.0
	if kit_view != null: kit_view.pose(self, pose, sim)
	model.facing = f.facing; _deep = lerpf(_deep, _z, 0.35); position = Vector3((f.pos.x + off.x) * S, (f.pos.y + off.y) * S, _deep * S)
	model.chain_time_scale = 0.12 if frozen else 1.0; model.aura_back = maxf(0.0, _deep) * 2.0 * S
	model.set_xray(sim != null and _hidden(sim.stage), own_c); model.apply(pose, true)
	var line_px := clampf(px_u * float(f.data.height if f.data else 18.0) * 0.0105, 1.5, 9.0); model.ink.set_shader_parameter("width_px", line_px); model.set_rim(rim_c, rim * clampf(line_px * 0.62, 1.2, 4.0) * rim_px * 0.5, line_px)
	model.set_pop(_pop_c, 1.0 if _pop > 0 else 0.0); _pop = maxi(0, _pop - 1)
	model.set_line(safe_c, 1.0 if f.invuln > 0 and not f.state in ["respawn", "attack"] and (f.invuln / 4) % 2 == 0 else 0.0)      # nobody can hit her: the outline changes, the body stays as strong as it is

## Can a platform or the rim of the floor stand in front of her now? Then her outline shows through it, in her own colour.
func _hidden(st: SimStage) -> bool:
	if f.grounded and f.state != "attack": return false
	var lo: float = f.pos.y - 5.0; var hi: float = f.pos.y + (float(f.data.height) if f.data else 16.0) + 5.0
	for p: Dictionary in st.platforms: if (not f.grounded or p.y > f.pos.y + 4.0) and f.pos.x > p.x0 - 12.0 and f.pos.x < p.x1 + 12.0 and hi > p.y - 7.0 and lo < p.y: return true
	for g: Dictionary in st.ground: if not f.grounded and f.pos.x > g.x0 - 12.0 and f.pos.x < g.x1 + 12.0 and lo < g.y - 6.0: return true
	return false

func _anim() -> String:
	var a: String = f.anim if lib.has(f.anim) else "idle"
	return a + "_off" if not f.vars.get("boot", true) and lib.has(a + "_off") else a

func _swell(pose: Dictionary, k: float) -> void:
	var parts: Dictionary = f.data.raw.get("big_bones", {}) if f.data and "raw" in f.data else {}
	if parts.is_empty() and f.move.has("big"): parts = {f.move.big.part: 1.0}
	model.swell(pose, k, parts, f.grounded)

func bone_u(n: String) -> Vector2: var o := model.bone_global(n).origin; return Vector2(o.x, o.y) / S

## Moves that strike with the special part light the aura up. The kit can name moves that do not (fighter.json, kit.not_kicks).
func _aura_move(m: Dictionary) -> bool:
	var no: Array = f.data.raw.get("kit", {}).get("not_kicks", []) if f.data and "raw" in f.data else []
	return not (m.id in no) and not str(m.id).contains("throw") and not str(m.id).contains("grab") and m.id != "pummel"

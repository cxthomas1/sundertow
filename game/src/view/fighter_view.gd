class_name FighterView
extends Node3D
## One fighter on screen: turns SimFighter state into pose, place, freeze shake, flash, swelling and outline width.

const S := 0.1
var model := FighterModel.new()
var lib: AnimLibrary
var f                               # SimFighter
var _face_t := 1.0
var _flash := 0.0; var _flash_c := Color.WHITE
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

func flash(c: Color, amount: float) -> void: _flash_c = c.srgb_to_linear(); _flash = maxf(_flash, amount)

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
	elif f.charge > 0.0: off = Vector2(0.35 * f.charge * (1.0 if int(f.anim_frame + f.charge * 60.0) % 2 == 0 else -1.0), 0)
	if f.tumble and not frozen and f.hitstun > 0: # stretch along the launch, spin comes from the animation
		var sp: float = f.kb_vel.length(); pose.st = [rad_to_deg(atan2(f.kb_vel.y, f.kb_vel.x * f.facing)), clampf(sp * 0.03, 0.0, 0.32)]
	if f.big > 1.01: _swell(pose, f.big)
	_blink -= 1
	if _blink <= 0: _blink = 120 + (_seed * 31 + int(f.pos.x * 7.0)) % 130; 
	if _blink < 5 and pose.get("x", 0) in [0, "idle"]: pose.x = "blink"
	model.aura_power = (1.0 + 0.5 * clampf(f.big - 1.0, 0.0, 1.0)) if not f.move.is_empty() and _aura_move(f.move) else 0.7
	model.floor_y = f.pos.y * S if f.grounded else -1000.0; model.turn = f.rot if f.state in ["held", "thrown"] else 0.0
	if kit_view != null: kit_view.pose(self, pose, sim)
	model.facing = f.facing; position = Vector3((f.pos.x + off.x) * S, (f.pos.y + off.y) * S, 0.0)
	model.chain_time_scale = 0.12 if frozen else 1.0
	model.apply(pose, true)
	model.ink.set_shader_parameter("width_px", clampf(px_u * float(f.data.height if f.data else 18.0) * 0.0105, 1.5, 6.0))
	_flash = maxf(0.0, _flash - 0.14)
	var fc := _flash_c; var fa := _flash
	if f.invuln > 0 and f.state != "respawn" and (f.invuln / 3) % 2 == 0: fc = Color(1, 1, 1); fa = maxf(fa, 0.30)
	model.set_flash(fc, fa)

func _anim() -> String:
	var a: String = f.anim if lib.has(f.anim) else "idle"
	return a + "_off" if not f.vars.get("boot", true) and lib.has(a + "_off") else a

func _swell(pose: Dictionary, k: float) -> void:
	var sc: Dictionary = (pose.get("sc", {}) as Dictionary).duplicate(); var parts: Dictionary = f.data.raw.get("big_bones", {}) if f.data and "raw" in f.data else {}
	if parts.is_empty() and f.move.has("big"): parts = {f.move.big.part: 1.0}
	for b in parts: sc[b] = float(sc.get(b, 1.0)) * (1.0 + (k - 1.0) * float(parts[b]))
	pose.sc = sc
	if not f.grounded: return
	for s in ["n", "f"]: # a swollen foot stands on its sole, so its ankle has to be higher
		var g := float(sc.get("foot_" + s, 1.0)); var ft: Array = pose["f" + s]
		if g > 1.01 and ft[1] < 0.35: var up := (g - 1.0) * model.sole / model.solver.leg; pose["f" + s] = [ft[0], maxf(ft[1], up), ft[2]]

func bone_u(n: String) -> Vector2: var o := model.bone_global(n).origin; return Vector2(o.x, o.y) / S

## Moves that strike with the special part light the aura up. The kit can name moves that do not (fighter.json, kit.not_kicks).
func _aura_move(m: Dictionary) -> bool:
	var no: Array = f.data.raw.get("kit", {}).get("not_kicks", []) if f.data and "raw" in f.data else []
	return not (m.id in no) and not str(m.id).contains("throw") and not str(m.id).contains("grab") and m.id != "pummel"

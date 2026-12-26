class_name Kit
extends RefCounted
## Base of every fighter's special rules. A fighter overrides what it needs in kits/<id>.gd. One Kit object per fighter in a match,
## so a kit may keep private state in its own variables. Public values for HUD and view go in f.vars.

static func make(id: String) -> Kit:
	var p := "res://src/sim/kits/%s.gd" % id
	return load(p).new() if ResourceLoader.exists(p) else Kit.new()

func setup(_f: SimFighter) -> void: pass
## New stock: also called once at the start.
func reset(_sim: MatchSim, _f: SimFighter) -> void: pass
func tick(_sim: MatchSim, _f: SimFighter) -> void: pass
## slot = the move the player asked for. Return another move id to swap it, "" to refuse.
func can_start(_sim: MatchSim, _f: SimFighter, slot: String) -> String: return slot
func move_start(_sim: MatchSim, _f: SimFighter) -> void: pass
## Every frame of a move, after its own motion was set.
func move_frame(_sim: MatchSim, _f: SimFighter) -> void: pass
func move_end(_sim: MatchSim, _f: SimFighter) -> void: pass
## Change a hit before it lands: damage, angle, dir, bkb, kbg, big, set_kb, hitlag, effect, sfx, launch (list of launch changes, only the largest counts).
func modify_hit(_sim: MatchSim, _f: SimFighter, _hit: Dictionary, _victim: SimFighter) -> void: pass
func on_hit(_sim: MatchSim, _f: SimFighter, _hit: Dictionary, _victim: SimFighter) -> void: pass
func on_hurt(_sim: MatchSim, _f: SimFighter, _hit: Dictionary, _attacker: SimFighter) -> void: pass
## Change a base value: walk, dash, run, traction, air_speed, air_accel, gravity, fall, fast_fall, extra_jumps, go_big (0 = not allowed), weight.
func stat(_f: SimFighter, _name: String, value: float) -> float: return value
## Name of the loop its feet are in now, an entry of "steps" in fighter.json.
func gait(f: SimFighter) -> String: return f.state
func land(_sim: MatchSim, _f: SimFighter) -> void: pass
## Frames of the ultimate, called instead of nothing: the kit does all of it. See kits/skip.gd.
func ultimate_frame(_sim: MatchSim, _f: SimFighter) -> void: pass
func article_tick(_sim: MatchSim, _a: SimArticle) -> void: pass
## The article has hit a fighter (blocked = on shield or parried).
func article_hit(_sim: MatchSim, _a: SimArticle, _victim: SimFighter, _blocked: bool) -> void: pass
## A fighter's hitbox has touched the article (only if a.hurt).
func article_hurt(_sim: MatchSim, _a: SimArticle, _by: SimFighter, _hit: Dictionary) -> void: pass

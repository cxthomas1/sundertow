class_name StageView
extends Node3D
## Base class for the picture of a stage. Reads the simulation, never writes to it. MatchView calls setup once, then tick once after every MatchSim.tick,
## and react once for every event. A stage must also work when sim is null (menus, stage_shot.gd): it then lives by itself.

var stage: SimStage = null
var rim := 0.0      # set to 1 in setup if the picture behind the fight is dark (L* 42 or less): fighters then get a thin pale line outside the ink

## Builds everything. All loading happens here, nothing is loaded later.
func setup(sim_stage: SimStage) -> void: stage = sim_stage

## Once per simulation frame (60 per second). sim: MatchSim or null.
func tick(_sim) -> void: pass

## One simulation event, see docs/contracts/ARCHITECTURE.md.
func react(_event: Dictionary) -> void: pass

## 0..1: the picture behind has gone dark (ultimate, last hit). What stays in front of it is toned down with it, nothing moves.
func set_dark(_amount: float, _c: Color) -> void: pass

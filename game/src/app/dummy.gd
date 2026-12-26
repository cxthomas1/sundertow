class_name DummyPlayer
extends RefCounted
## The hands of the training dummy: it presses buttons like any other controller. kind: "stand", "shield", "jump", "attack".
## Once the simulation has its own practice mode (MatchSim.practice) it moves the dummy itself and does not listen to this.

const JUMP_EVERY := 70; const ATTACK_EVERY := 45      # frames
var kind := "stand"
var _t := 0; var _tired := false

func _init(k := "stand") -> void: kind = k
func decide(sim: MatchSim, i: int) -> InputFrame:
	var f := InputFrame.new(); var me := sim.fighters[i]; _t += 1
	if sim.phase != "fight": return f
	match kind:
		"shield": # lets go before the shield breaks, and takes it up again when it is whole
			_tired = me.shield < sim.rules.shield_max * (0.95 if _tired else 0.25); f.shield = not _tired
		"jump": f.jump = _t % JUMP_EVERY < 3
		"attack": f.attack = _t % ATTACK_EVERY < 2
	return f

class_name MatchScene
extends Node
## Runs one match: reads controllers, steps the simulation at 60 Hz, updates the view, reports the result.
signal finished(result: Dictionary)
signal paused_changed(on: bool)

var sim := MatchSim.new()
var view := MatchView.new()
var controllers: Array = []         # per fighter: DeviceInput or CpuPlayer
var running := false
var paused := false
var auto_step := true

func start(cfg: Dictionary, ctrls: Array, director: AudioDirector = null) -> void:
	controllers = ctrls; sim.setup(cfg); add_child(view); view.setup(sim, cfg.stage, director); running = true

func _input(e: InputEvent) -> void:
	for c in controllers: if c is DeviceInput: c.feed(e)

func _physics_process(_d: float) -> void:
	if running and auto_step and not paused: step()

func step() -> void:
	var ins := []
	for i in controllers.size():
		var c = controllers[i]
		ins.append(c.poll() if c is DeviceInput else (c.decide(sim, i) if c != null else InputFrame.new()))
	sim.tick(ins); view.tick()
	if sim.phase == "done": running = false; finished.emit({"winner": sim.winner, "sim": sim})

func set_paused(on: bool) -> void: paused = on; paused_changed.emit(on)

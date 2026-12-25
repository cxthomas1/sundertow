extends SceneTree
## Plays a real match between two simple scripted brawlers in real time without a window, records what comes out of the speakers and checks the contract:
## every hit, block, parry, launch, KO starts its sound on the same tick. godot --headless --path game -s res://src/tools/audio_check.gd -- [seconds] [out.wav] [music|nomusic|all]
var sim: MatchSim
var dir: AudioDirector
var log_: Array = []
var want := {}
var got := {}
var bad: Array[String] = []
var frames := 1200
var out := ""
var go_at := -1.0
var mode := "music"
var rec := AudioEffectRecord.new()
var most := 0
var plan := [{}, {}]                 # what each brawler holds, and for how long
var dice := RandomNumberGenerator.new()
var t := 0
var ready_ := false
var tick_us := 0
var tick_max := 0

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: frames = int(float(a[0]) * 60.0)
	if a.size() > 1: out = a[1]
	if a.size() > 2: mode = a[2]
	sim = MatchSim.new(); sim.setup({"seed": 5, "stage": "open_palm", "stocks": 3, "fighters": [{"id": "skip"}, {"id": "skip"}]})
	dice.seed = 11
	dir = AudioDirector.new(); dir.auto_music = mode != "nomusic"; root.add_child(dir); dir.setup(sim)
	dir.sounded.connect(func(s: String, k: int, x: float) -> void: log_.append([t, s, k, snappedf(x, 1.0)]))
	AudioServer.add_bus_effect(0, rec)
	Engine.physics_ticks_per_second = 60; Engine.max_fps = 120

func _physics_process(_d: float) -> bool:
	if not ready_: ready_ = true; rec.set_recording_active(true); return false
	t += 1
	if mode == "all": _provoke()
	var ins := []
	for i in 2: ins.append(_brawl(i))
	sim.tick(ins)
	var n0 := log_.size(); var us := Time.get_ticks_usec(); dir.on_events(sim, sim.events); dir.tick(sim); us = Time.get_ticks_usec() - us; tick_us += us; tick_max = maxi(tick_max, us); most = maxi(most, dir.voices_playing())
	var now := {}
	for i in range(n0, log_.size()): now[log_[i][1]] = true
	for e: Dictionary in sim.events:
		var need := ""
		match e.type:
			"hit": need = "hit_%s_%d" % ["blunt" if e.effect == "normal" else e.effect, e.level]
			"block", "parry", "clash": need = e.type
			"ko": need = "ko_boom"
			"launch": need = "launch_"
			"swing", "move", "charge", "whiff": continue
		want[e.type] = want.get(e.type, 0) + 1
		if need == "": continue
		var ok := false
		for k: String in now: ok = ok or k.begins_with(need)
		if ok: got[e.type] = got.get(e.type, 0) + 1
		else: bad.append("tick %d %s wanted %s" % [t, e.type, need])
	if sim.phase == "fight" and go_at < 0.0: go_at = dir.music_position(); print("music position on GO: %.3f s (downbeat at 2.400)" % go_at)
	for e: Dictionary in sim.events:
		if e.type in ["ko", "big", "ult_start", "ult_hit", "parry", "shield_break", "final_hit", "clash", "meter_full"]: print("  %.2f s  %s" % [t / 60.0, e.type])
	if t >= frames or sim.phase == "done": _report(); return true
	return false

## Mode "all": hands out meter and damage and freezes one brawler now and then, so that the rare events happen in under a minute.
func _provoke() -> void:
	var a: SimFighter = sim.fighters[0]; var b: SimFighter = sim.fighters[1]
	if sim.phase != "fight": return
	b.percent = maxf(b.percent, 115.0)
	if t % 900 == 500: a.meter = 100.0
	if t == 700: b.shield = 1.0
	if t % 300 > 150 and t % 300 < 240 and b.grounded: plan[1] = {"left": 1, "age": 5, "x": 0.0, "y": 0.0, "b": "shield" if t % 600 > 300 else ""}
	if t % 300 == 150 and a.grounded and absf(a.pos.x) < 50.0: plan[0] = {"left": 85, "x": signf(b.pos.x - a.pos.x), "y": 0.0, "b": "attack", "age": 0}

## Walks up to the other one and tries everything. It knows nothing; it only has to make every kind of event happen.
func _brawl(i: int) -> InputFrame:
	var o := InputFrame.new(); var me: SimFighter = sim.fighters[i]; var to: float = sim.fighters[1 - i].pos.x - me.pos.x; var p: Dictionary = plan[i]
	if p.get("left", 0) <= 0:
		var r := dice.randf(); p = {"left": dice.randi_range(3, 9), "x": signf(to) if absf(to) > 12.0 else 0.0, "y": 0.0, "b": ""}
		if absf(to) < 26.0:
			if r < 0.30: p.b = "attack"; p.x = [0.0, signf(to) * 0.6][dice.randi() % 2]; p.y = [0.0, 0.6, -0.6][dice.randi() % 3]
			elif r < 0.44: p.b = "attack"; p.x = signf(to); p.left = [4, 30, 75][dice.randi() % 3]
			elif r < 0.54: p.b = "special"; p.x = signf(to); p.left = 6
			elif r < 0.64: p.b = "shield"; p.left = dice.randi_range(8, 40); p.x = 0.0
			elif r < 0.72: p.b = "grab"
			elif r < 0.84: p.b = "jump"
			elif r < 0.90: p.b = "special"; p.x = 0.0; p.y = [-1.0, 0.0][dice.randi() % 2]
		elif r < 0.12: p.b = "jump"
		elif r < 0.20: p.b = "special"; p.x = 0.0
		else: p.x = signf(to); p.left = 14
		if absf(me.pos.x) > 52.0 and me.pos.y > -3.0: p = {"left": 12, "x": -signf(me.pos.x), "y": 0.0, "b": ""}
		if me.pos.y < -3.0: p = {"left": 5, "x": -signf(me.pos.x), "y": 1.0, "b": "special" if me.jumps_left == 0 else "jump"}
		elif me.meter >= 100.0: p = {"left": 4, "x": 0.0, "y": 0.0, "b": "both"}
		plan[i] = p; p.age = 0
	p.left -= 1; p.age += 1; o.stick = Vector2(p.x, p.y)
	if p.age > 1:
		match p.b:
			"both": o.attack = true; o.special = true
			"": pass
			_: o.set(p.b, true)
	return o

func _report() -> void:
	var c := {}
	for l: Array in log_: c[l[1]] = c.get(l[1], 0) + 1
	print("ticks ", t, " phase ", sim.phase, "  sounds started ", log_.size(), "  most voices at once ", most, "  director cost mean %.0f us, max %d us" % [tick_us / float(t), tick_max])
	print("events ", want); print("matched ", got); print("sounds ", c)
	print("no file: ", dir.missing.keys(), "  not planned: ", dir.unmapped.keys(), "  not matched: ", bad.size()); for b in bad.slice(0, 12): print("  ", b)
	if out != "": rec.set_recording_active(false); var w := rec.get_recording(); w.save_to_wav(out if out.is_absolute_path() else ProjectSettings.globalize_path("res://").path_join("../" + out)); print("recorded %.1f s" % w.get_length())

class_name Warmup
extends Node
## Gets the first match ready while the title is already there. Everything a match shows for the first time is made and drawn once here, in a picture of a few points that nobody sees,
## because a browser builds each shader at its first use and would stop for it in the middle of a fight.
## One small job at a time: work() is called once per picture (App), not while a finger is on the glass. If the match is wanted sooner, the plates between the screens stay shut until the rest is done.

const PLACE := Vector2i(192, 108)        # size of the hidden picture. The costly part is building, not filling
const SHADERS := ["cel", "halo", "shield", "ghost", "backdrop", "inkframe"]      # shaders/fx

class Mute extends AudioDirector:        # the hidden match makes no sound and leaves the music of the title alone
	func setup(_sim: MatchSim) -> void: pass
	func on_events(_sim: MatchSim, _e: Array) -> void: pass
	func tick(_sim: MatchSim) -> void: pass
	func _process(_d: float) -> void: pass

var jobs: Array[Callable] = []; var at := 0      # a job returns true when its picture has to be drawn before the next one, "more" when it is not finished
var vp: SubViewport = null; var trial: MatchScene = null
var times: Array = []                    # [job, ms], for tools
var _pause := 0

func _init() -> void:
	name = "Warmup"; process_mode = Node.PROCESS_MODE_ALWAYS
	for b: String in FxLayer.books_of(Roster.fighters().map(func(f: Dictionary) -> Dictionary: return FighterData.get_for(Roster.folder(f.id)).moves)): jobs.append(_book.bind(b))
	jobs.append(_room)
	for s: String in SHADERS: jobs.append(_shader.bind("res://shaders/fx/%s.gdshader" % s))
	for f: Dictionary in Roster.fighters(): jobs.append(_fighter.bind(f.id))
	jobs.append_array([_words, _start, _step, _step, _step.bind(true)]); for i in 5: jobs.append(_step)
	jobs.append_array([_end, _credits, _music])

func over() -> bool: return at >= jobs.size()
func part() -> float: return at / float(jobs.size())

## Works for about ms milliseconds, then lets go. hurry = the match is waiting.
func work(ms := 5.0, hurry := false) -> void:
	if over(): return
	if _pause > 0 and not hurry: _pause -= 1; return
	var t0 := Time.get_ticks_usec()
	while not over():
		var t := Time.get_ticks_usec(); var px := UiKit.pixel; var r: Variant = jobs[at].call(); UiKit.pixel = px          # the size of a point is that of the real screen
		times.append([String(jobs[at].get_method()), (Time.get_ticks_usec() - t) / 1000.0])
		if r is String: return           # "more": this job goes on at the next picture
		at += 1; if r == true: vp.render_target_update_mode = SubViewport.UPDATE_ONCE; _pause = 2; return
		if Time.get_ticks_usec() - t0 > ms * 1000.0: return

## For the log: the longest single jobs, in ms.
func slowest() -> String:
	var l := times.duplicate(); l.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1]); return ", ".join(l.slice(0, 4).map(func(x: Array) -> String: return "%s %d" % [x[0], x[1]]))

func _book(b: String) -> void: FxArt.book(b)
func _room() -> void:
	var r := get_tree().root; vp = SubViewport.new(); vp.size = PLACE; vp.size_2d_override = Vector2i(1920, 1080); vp.size_2d_override_stretch = true; vp.own_world_3d = true; vp.msaa_3d = r.msaa_3d; vp.scaling_3d_scale = r.scaling_3d_scale
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(vp); var c := Camera3D.new(); c.position = Vector3(0, 0, 5); vp.add_child(c); c.current = true
func _shader(path: String) -> bool:
	if not ResourceLoader.exists(path): return false
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 0.1; m.mesh = q; var mt := ShaderMaterial.new(); mt.shader = load(path); m.material_override = mt; m.extra_cull_margin = 100.0; vp.add_child(m); return true
func _fighter(id: String) -> bool: # each has a shader of their own (the painted parts), and it is the largest of all
	var m := FighterModel.new(); vp.add_child(m); m.setup(Roster.folder(id), 0); m.position = Vector3(0, -0.8, 0); m.apply(AnimLibrary.get_for(Roster.folder(id)).sample("idle", 0.0), true)
	m.set_rim(Color.WHITE, 1.0, 2.0); m.set_xray(true); return true
func _words() -> void: var b := HudBanner.new(); b.warm(); b.free()
func _start() -> void:
	for n in vp.get_children(): n.queue_free()
	var fs := []; var r := Roster.fighters(); for i in 4: fs.append({"id": r[i % r.size()].id, "palette": i, "team": i})
	trial = MatchScene.new(); trial.auto_step = false; vp.add_child(trial); trial.start({"seed": 1, "stage": Roster.stages()[0], "stocks": 3, "time_sec": 60, "ready": 2, "fighters": fs}, [null, null, null, null], Mute.new())
func _step(ultimate := false) -> bool:
	trial.step(); if ultimate: trial.sim.start_cinema(trial.sim.fighters[0], "", 1)
	return true
func _end() -> void: vp.queue_free(); vp = null; trial = null
func _credits() -> Variant: return false if load("res://src/ui/screens/credits_screen.gd").build(4.0) else "more"
## Last of all the music that comes over the net: nothing else has to wait for it.
func _music() -> void: for m: String in ["menu", "victory", "results"]: AudioDirector._get_music(m)

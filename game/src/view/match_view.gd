class_name MatchView
extends Node3D
## Everything seen and heard during a match. Call tick() once after every MatchSim.tick().

var sim: MatchSim
var cam := CameraRig.new()
var fighters: Array[FighterView] = []
var articles := {}
var stage: StageView
var fx: FxLayer
var audio: AudioDirector
var hud: Hud
var _overlay := ColorRect.new(); var _ov_a := 0.0
var with_hud := true
var options := {"shake": 1.0, "fewer_flashes": false, "hud_size": 1.0, "tags": true}      # what the player has set
var _hud_off := 0                    # ticks without HUD while a two-tone impact picture fills the screen

func setup(s: MatchSim, stage_id: String, director: AudioDirector = null) -> void:
	sim = s
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#bfe6f2"); var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	stage = load("res://src/view/stages/%s.gd" % stage_id).new(); add_child(stage); stage.setup(sim.stage)
	add_child(cam); cam.setup(sim.stage.camera); cam.current = true
	for f in sim.fighters: var v := FighterView.new(); add_child(v); v.setup(f, f.index); fighters.append(v)
	fx = FxLayer.new(); add_child(fx); fx.setup(sim); fx.reduce_flashes = options.fewer_flashes; fx.shake.connect(func(d: Vector2, a: float, n: int) -> void: cam.shake(d, a * float(options.shake), n)); fx.impact_frame.connect(func(_k: String, n: int) -> void: _hud_off = 0 if options.fewer_flashes else n); fx.screen_flash.connect(_on_flash)
	audio = director if director != null else AudioDirector.new()
	if audio.get_parent() == null: add_child(audio)
	audio.setup(sim)
	var cl := CanvasLayer.new(); cl.layer = 5; add_child(cl); _overlay.set_anchors_preset(Control.PRESET_FULL_RECT); _overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; _overlay.color = Color(1, 1, 1, 0); cl.add_child(_overlay)
	if with_hud: hud = Hud.new(); hud.user_scale = options.hud_size; hud.show_tags = options.tags; add_child(hud); hud.setup(sim)
	cam.snap(Vector2(0, 26), 118.0)

func _on_flash(c: Color, amount: float, _frames: int) -> void: _overlay.color = c; _ov_a = maxf(_ov_a, amount)

func tick() -> void:
	var evs: Array = sim.events; _react(evs)
	var sh := float(get_viewport().get_visible_rect().size.y); cam.tick(sim); var px := cam.px_per_u(sh)
	for v in fighters: v.tick(sim, sh, px)
	_articles(px); stage.tick(sim); fx.on_events(sim, evs); fx.tick(sim); audio.on_events(sim, evs); audio.tick(sim)
	if hud != null: hud.on_events(sim, evs); hud.tick(sim); hud.visible = _hud_off <= 0
	_hud_off -= 1
	_ov_a = maxf(0.0, _ov_a - 0.09); _overlay.color.a = _ov_a

func _react(evs: Array) -> void:
	for e in evs:
		stage.react(e)
		match e.type:
			"hit":
				var lv: int = e.get("level", 0); fighters[e.victim].flash(Color.WHITE, [0.35, 0.55, 0.8, 1.0][lv])
			"parry": fighters[e.victim].flash(Color("#ffe9a0"), 0.9)
			"final_hit": cam.set_focus(e.at, 62.0, 34)
			"respawn": fighters[e.fighter].model.reset_chains()
			"ult_start": cam.set_focus(sim.fighters[e.fighter].pos + Vector2(0, 9), 58.0, 40)

func _articles(px: float) -> void:
	var seen := {}
	for a in sim.articles:
		seen[a.id] = true
		if not articles.has(a.id):
			var p := "res://src/view/articles/%s.gd" % a.kind; var v: ArticleView = load(p).new() if ResourceLoader.exists(p) else ArticleView.new(); add_child(v); v.setup(a, fighters[a.owner]); articles[a.id] = v
		articles[a.id].tick(sim, px)
	for id in articles.keys():
		if not seen.has(id): articles[id].queue_free(); articles.erase(id)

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
const DARK := Color(0.165, 0.071, 0.31)      # the tone of the dark picture (shaders/fx/backdrop.gdshader)
var _hud_off := 0                    # ticks without HUD while a two-tone impact picture fills the screen

func setup(s: MatchSim, stage_id: String, director: AudioDirector = null) -> void:
	sim = s
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("#bfe6f2"); var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	stage = load("res://src/view/stages/%s.gd" % stage_id).new(); add_child(stage); stage.setup(sim.stage)
	add_child(cam); cam.setup(sim.stage.camera); cam.current = true
	for f in sim.fighters: var v := FighterView.new(); add_child(v); v.setup(f, f.index); v.safe_c = Color(FxMat.config().hit.safe as String); v.own_c = UiKit.player(f.index); v.rim_c = Color(FxMat.config().hit.rim as String); v.rim_px = float(FxMat.config().hit.rim_px); fighters.append(v)
	fx = FxLayer.new(); add_child(fx); fx.setup(sim); fx.reduce_flashes = options.fewer_flashes; fx.shake.connect(func(d: Vector2, a: float, n: int) -> void: cam.shake(d, a * float(options.shake), n)); fx.impact_frame.connect(func(_k: String, n: int) -> void: _hud_off = 0 if options.fewer_flashes else n); fx.screen_flash.connect(_on_flash)
	audio = director if director != null else AudioDirector.new()
	if audio.get_parent() == null: add_child(audio)
	audio.setup(sim)
	var cl := CanvasLayer.new(); cl.layer = 5; add_child(cl); _overlay.set_anchors_preset(Control.PRESET_FULL_RECT); _overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; _overlay.color = Color(1, 1, 1, 0); cl.add_child(_overlay)
	if with_hud: hud = Hud.new(); hud.user_scale = options.hud_size; hud.show_tags = options.tags; add_child(hud); hud.setup(sim)
	cam.hud_share = hud_share(); cam.open_on(sim)

## Part of the picture height the HUD stands on, a little air included. The camera keeps the fight above it.
func hud_share() -> float:
	if hud == null or hud.blocks.is_empty(): return 0.07
	var tall := ScreenRoom.size(self).y; var top := tall
	for b in hud.blocks: top = minf(top, hud.base - HudBlock.HEIGHT * b.scale.y)
	return clampf(maxf(1.0 - (top - 8.0) / tall, ScreenRoom.low - 0.03), 0.07, 0.35)          # on a phone: the floor over the buttons, or as near to it as a wide view allows

func _on_flash(c: Color, amount: float, _frames: int) -> void: _overlay.color = c; _ov_a = maxf(_ov_a, amount)

func tick() -> void:
	var evs: Array = sim.events; _react(evs)
	var sh := float(get_viewport().get_visible_rect().size.y); cam.hud_share = lerpf(cam.hud_share, hud_share(), 0.1); cam.tick(sim); _close_up(); cam.refresh(); var px := cam.px_per_u(sh)
	for v in fighters: v.rim = maxf(stage.rim, fx.screen.dark()); v.tick(sim, sh, px)
	_articles(px); stage.tick(sim); fx.on_events(sim, evs); fx.tick(sim); stage.set_dark(fx.screen.dark(), DARK); audio.on_events(sim, evs); audio.tick(sim)
	if hud != null: hud.on_events(sim, evs); hud.tick(sim); hud.visible = _hud_off <= 0
	_hud_off -= 1
	_ov_a = maxf(0.0, _ov_a - 0.09); _overlay.color.a = _ov_a

func _react(evs: Array) -> void:
	for e in evs:
		stage.react(e)
		match e.type:
			"hit":
				var h: Dictionary = fx.cfg.hit; var a := deg_to_rad(float(e.get("angle", 0.0))); var way := Vector2.from_angle(a)
				if float(e.get("kb", 0.0)) <= 0.0: way = Vector2(1.0 if sim.fighters[e.victim].pos.x >= sim.fighters[e.attacker].pos.x else -1.0, 0.0)
				fighters[e.victim].struck(way * float(h.push[fx.hit_size(sim, e)]), Color(h.struck as String), 0 if options.fewer_flashes else int(h.struck_frames), float(h.depth))
				if int(e.get("article", -1)) < 0: fighters[e.attacker].strikes(float(h.depth))
			"parry": fighters[e.victim].glow(Color(fx.cfg.hit.parry as String), 0 if options.fewer_flashes else int(fx.cfg.hit.struck_frames))
			"final_hit": cam.set_focus(e.at, 62.0, 34)
			"respawn": fighters[e.fighter].model.reset_chains()
			"ult_start": _solo = int(e.fighter); _solo_t = 0

var _solo := -1; var _solo_t := 0      # whose ultimate has just started, and for how long
## The picture of the one who starts an ultimate: head and shoulders before the dark, alone. A cut to it and a cut back, in the time the match stands still anyway.
func _close_up() -> void:
	if _solo < 0: return
	var n: Dictionary = cam.n.closeup; var v := fighters[_solo]; _solo_t += 1; var from: int = n.frames[0]; var to: int = n.frames[1]; var tall: float = v.f.data.height
	if _solo_t == from and not sim.cinema.is_empty():
		cam.set_cut(_face(v, n), tall * float(n.height), tall * float(n.height) * float(n.push), to - from); v.model.set_alone(true); cam.cull_mask = FighterModel.CLOSE_LAYER; fx.screen.at = _face(v, n)
	elif cam.cutting(): cam.cut.at = (cam.cut.at as Vector2).lerp(_face(v, n), 0.2); _hud_off = maxi(_hud_off, 1)
	elif _solo_t > from: v.model.set_alone(false); cam.cull_mask = 0xFFFFF; _solo = -1
func _face(v: FighterView, n: Dictionary) -> Vector2: return v.bone_u("head") + Vector2(float(n.side) * v.f.facing, float(n.up)) * float(v.f.data.height)

func _articles(px: float) -> void:
	var seen := {}
	for a in sim.articles:
		seen[a.id] = true
		if not articles.has(a.id):
			var p := "res://src/view/articles/%s.gd" % a.kind; var v: ArticleView = load(p).new() if ResourceLoader.exists(p) else ArticleView.new(); add_child(v); v.setup(a, fighters[a.owner]); articles[a.id] = v
		articles[a.id].tick(sim, px)
	for id in articles.keys():
		if not seen.has(id): articles[id].queue_free(); articles.erase(id)

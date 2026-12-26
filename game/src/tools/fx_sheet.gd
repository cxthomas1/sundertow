extends SceneTree
## Pictures of the effects. Run with art/shot.sh. Give absolute paths: the tool runs inside game/.
##   fx_sheet.gd -- sheet <effect,effect,...|all> out.png [cell px, 300] [skip]     8 time steps on the peach stage colour, then on dark violet. Grey capsule = one fighter (18 u). "skip" = the real model
##   fx_sheet.gd -- books <name[@family],...> out.png [px per u] [cell px]           the raw drawings of a book, one row each
##   fx_sheet.gd -- play <script.json> out.png <from> <every> <count> [WxH] [stage|-] [columns]     a real match with real fighters and no HUD. Script format: src/tools/capture.gd
##   fx_sheet.gd -- time                                                              baking time and the cost of a busy frame on the CPU
##   fx_sheet.gd -- soak [ticks]                                                      random play: script errors, node leaks, flash limit
const PEACH := Color(0.93, 0.72, 0.62); const VIOLET := Color(0.13, 0.07, 0.22)
const STEPS := [1, 3, 5, 8, 11, 15, 20, 27]
var vp: SubViewport; var env: Environment; var cam: Camera3D; var sim: MatchSim; var fx: FxLayer; var world: Node3D; var views: Array = []; var each := Callable()

func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); await process_frame
	match a[0]:
		"books": await _books(a)
		"sheet": await _sheet(a)
		"play": await _play(a)
		"time": _time()
		"soak": await _soak(a)
	quit()

func _viewport(px: Vector2i) -> void:
	vp = SubViewport.new(); vp.size = px; vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; root.add_child(vp)
	env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = PEACH; var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
func _shot() -> Image:
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE; await process_frame; await RenderingServer.frame_post_draw; var i := vp.get_texture().get_image(); i.convert(Image.FORMAT_RGBA8); return i

# ---------------------------------------------------------------- one effect, eight moments
## name -> [view height in u, middle of the view, steps or [], start]
func _effects() -> Dictionary:
	var hit := func(type: String, lv: int, ang: float) -> void: _ev([{"type": "hit", "attacker": 0, "victim": 1, "at": Vector2(-3.4, 10), "angle": ang, "kb": [30.0, 65.0, 95.0, 140.0][lv], "damage": 8.0, "hitlag": 10, "effect": type, "level": lv, "article": -1, "big": false}])
	var o := {}
	for t: String in ["normal", "blunt", "slash", "steam", "beam", "electric", "bite"]: for l in 4: o["hit_%s_%d" % [t, l]] = [[30.0, 34.0, 44.0, 64.0][l], Vector2([0, 1, 4, 6][l], 10), [], hit.bind(t, l, 20.0 + l * 6.0)]
	o["block"] = [34.0, Vector2(2, 9), [], func() -> void: _shield_on(1, 40.0); _ev([{"type": "block", "attacker": 0, "victim": 1, "at": Vector2(-8, 10), "damage": 8.0}])]
	o["shield"] = [34.0, Vector2(0, 9), [1, 2, 3, 12, 40, 80, 120, 160], func() -> void: _shield_on(1, SimRules.get_rules().shield_max); each = func(t: int) -> void: sim.fighters[1].shield = lerpf(SimRules.get_rules().shield_max, 5.0, t / 160.0)]
	o["shield_close"] = [34.0, Vector2(0, 9), [1, 6, 9, 10, 11, 12, 13, 14], func() -> void: _shield_on(1, 34.0); each = func(t: int) -> void: if t == 9: sim.fighters[1].state = "idle"]
	o["shield_break"] = [64.0, Vector2(0, 12), [1, 4, 8, 13, 20, 28, 40, 60], func() -> void: _shield_on(1, 2.0); each = func(t: int) -> void: if t == 3: sim.fighters[1].state = "shield_break"; _ev([{"type": "shield_break", "fighter": 1, "at": Vector2(0, 9)}])]
	o["parry"] = [40.0, Vector2(-2, 10), [], func() -> void: _ev([{"type": "parry", "attacker": 0, "victim": 1, "at": Vector2(-7, 10), "damage": 8.0}])]
	o["clash"] = [44.0, Vector2(0, 10), [], func() -> void: _two(9.0); _ev([{"type": "clash", "a": 0, "b": 1, "at": Vector2(0, 10)}])]
	o["clash_big"] = [70.0, Vector2(0, 10), [], func() -> void: _two(14.0); _ev([{"type": "clash", "a": 0, "b": 1, "at": Vector2(0, 10), "big": true}])]
	o["launch"] = [96.0, Vector2(22, 30), [1, 3, 6, 9, 13, 18, 24, 32], func() -> void: _fly(1, Vector2(3.9, 2.9), 130.0)]
	for d: String in ["dash", "skid", "land", "land_heavy", "jump", "double_jump", "tech", "knockdown"]: o[d] = [38.0, Vector2(-4 if d == "dash" else 0, 10 if d != "double_jump" else 4), [1, 3, 5, 7, 9, 11, 13, 16], _move.bind(d)]
	o["ledge"] = [34.0, Vector2(0, -4), [], func() -> void: sim.fighters[1].pos = Vector2(0, -16); _ev([{"type": "ledge_grab", "fighter": 1, "at": Vector2(-0.5, 0)}])]
	o["respawn"] = [44.0, Vector2(0, 8), [1, 3, 6, 9, 12, 16, 20, 24], func() -> void: sim.fighters[1].state = "respawn"; _ev([{"type": "respawn", "fighter": 1, "at": Vector2.ZERO}]); each = func(t: int) -> void: if t == 15: sim.fighters[1].state = "fall"]
	o["charge"] = [40.0, Vector2(0, 8), [2, 6, 12, 20, 30, 40, 50, 58], func() -> void: var f: SimFighter = sim.fighters[1]; f.state = "attack"; f.holding = true; f.move = {"id": "f_heavy", "big": {"part": "foot_n"}}; f.anim = "f_heavy_charge"; each = func(t: int) -> void: f.charge = minf(1.0, t / 55.0); f.charge_frames = t; f.anim_frame = t]
	o["go_big"] = [56.0, Vector2(3, 8), [], func() -> void: var f: SimFighter = sim.fighters[1]; f.state = "attack"; f.move = {"id": "f_heavy", "big": {"part": "foot_n"}}; f.anim = "f_heavy"; f.anim_frame = 14; f.big = 2.2; _ev([{"type": "big", "fighter": 1, "at": Vector2.ZERO, "part": "foot_n"}])]
	o["dodge"] = [44.0, Vector2(8, 8), [2, 4, 6, 9, 12, 15, 18, 22], func() -> void: var f: SimFighter = sim.fighters[1]; f.state = "roll_f"; f.dodge_dir = Vector2.RIGHT; f.anim = "roll_f"; _ev([{"type": "dodge", "fighter": 1, "at": f.pos, "kind": "roll_f"}]); each = func(t: int) -> void: f.pos.x = 24.0 * FxPen.out(t / 20.0); f.anim_frame = t]
	for s: String in ["right", "left", "top", "bottom"]: o["ko_" + s] = [130.0, Vector2(0, 30), [2, 5, 9, 14, 20, 28, 40, 60], _ko.bind(s)]
	o["final_hit"] = [72.0, Vector2(6, 14), [1, 3, 5, 8, 14, 24, 46, 51], func() -> void: _two(10.0); _ev([{"type": "final_hit", "attacker": 0, "victim": 1, "at": Vector2(0, 10)}]); hit.call("normal", 3, 38.0)]
	o["ult_start"] = [90.0, Vector2(0, 22), [1, 3, 5, 8, 14, 24, 45, 49], func() -> void: _ev([{"type": "ult_start", "fighter": 1, "at": Vector2(0, 9)}])]
	o["meter_full"] = [40.0, Vector2(0, 9), [], func() -> void: _ev([{"type": "meter_full", "fighter": 1, "at": Vector2(0, 9)}])]
	for n: String in ["skip_whistle", "skip_skim", "skip_heel_land", "skip_boot_kick", "skip_boot_on"]: o[n] = [40.0, Vector2(0, 9), [], func() -> void: _ev([{"type": "fx", "fighter": 1, "name": n, "at": Vector2(0, 0) if n in ["skip_skim", "skip_heel_land"] else Vector2(6, 9)}])]
	o["skip_rocket"] = [90.0, Vector2(8, 30), [1, 3, 5, 8, 12, 16, 21, 27], func() -> void: var f: SimFighter = sim.fighters[1]; f.state = "attack"; f.move = {"id": "u_special"}; f.anim = "u_special"; f.grounded = false; _ev([{"type": "fx", "fighter": 1, "name": "skip_rocket", "at": f.pos}]); each = func(t: int) -> void: f.prev_pos = f.pos; f.pos += Vector2(0.45, maxf(0.0, 4.0 - t * 0.13)); f.anim_frame = t + 4]
	o["skip_heel_fall"] = [80.0, Vector2(0, 28), [1, 3, 5, 8, 11, 14, 17, 20], func() -> void: var f: SimFighter = sim.fighters[1]; f.pos = Vector2(0, 52); f.state = "attack"; f.move = {"id": "d_special"}; f.anim = "d_special"; f.grounded = false; _ev([{"type": "fx", "fighter": 1, "name": "skip_heel_fall", "at": f.pos}]); each = func(t: int) -> void: f.pos.y = maxf(0.0, f.pos.y - 3.4); f.anim_frame = 14; if f.pos.y == 0.0 and f.state == "attack": f.state = "idle"; f.anim = "idle"; _ev([{"type": "fx", "fighter": 1, "name": "skip_heel_land", "at": f.pos}])]
	o["skip_stomp"] = [120.0, Vector2(0, 30), [1, 3, 6, 10, 16, 24, 40, 70], func() -> void: _ev([{"type": "fx", "fighter": 1, "name": "skip_giant_stomp", "at": Vector2(0, 0)}])]
	o["skip_shadow"] = [80.0, Vector2(6, 14), [1, 8, 20, 40, 60, 72, 84, 94], func() -> void: var f: SimFighter = sim.fighters[1]; f.pos.x = -26; f.vars.aim = 8.0; each = func(t: int) -> void: if t == 61: var a := SimArticle.new(); a.kind = "other_shoe"; a.id = 99; a.owner = 1; a.pos = Vector2(8, 260); sim.articles.append(a) elif t > 61: sim.articles[0].pos.y = 260.0 * (1.0 - pow((t - 61) / 35.0, 3.0))]
	o["skip_boot"] = [90.0, Vector2(22, 14), [1, 3, 6, 10, 16, 24, 32, 38], func() -> void: var f: SimFighter = sim.fighters[1]; f.vars.boot = false; f.pos.x = -12; var a := SimArticle.new(); a.kind = "boot"; a.id = 98; a.owner = 1; a.pos = Vector2(0, 6); a.prev_pos = a.pos; a.hit = {"x": 1}; a.vars = {"resting": false, "returning": false}; sim.articles.append(a); each = func(t: int) -> void: a.prev_pos = a.pos; a.pos += Vector2(3.0, 1.0 - t * 0.09) if t < 20 else (f.center() - a.pos).normalized() * 3.4; if t == 20: a.hit = {}; a.vars.returning = true; _ev([{"type": "fx", "fighter": 1, "name": "skip_lace_yank", "at": a.pos}])]
	for m: String in ["jab1", "f_tilt", "u_tilt", "d_tilt", "f_heavy", "u_heavy", "d_heavy", "n_air", "f_air", "b_air", "u_air", "d_air", "jab3", "dash_attack"]: o["swing_" + m] = [38.0, Vector2(1, 11), [3, 4, 5, 6, 7, 8, 10, 12], _swing.bind(m)]
	return o

func _ev(e: Array) -> void: fx.on_events(sim, e)
func _shield_on(i: int, h: float) -> void: sim.fighters[i].state = "shield"; sim.fighters[i].shield = h; _ev([{"type": "shield_on", "fighter": i, "at": Vector2(0, 9)}])
func _two(d: float) -> void: sim.fighters[0].pos = Vector2(-d, 0); sim.fighters[0].facing = 1; sim.fighters[1].pos = Vector2(d, 0); sim.fighters[1].facing = -1; sim.fighters[0].dead = false
func _move(d: String) -> void:
	var f: SimFighter = sim.fighters[1]; var e := {"type": d, "fighter": 1, "at": Vector2.ZERO}
	match d:
		"dash": e.type = "dash"; each = func(t: int) -> void: f.pos.x = t * 1.6; f.anim = "dash"; f.anim_frame = t
		"skid": f.vel.x = 1.5
		"land_heavy": e.type = "land"; e.heavy = true; e.speed = 2.6
		"land": e.speed = 1.6
		"knockdown": e.speed = 3.0
		"jump", "double_jump": f.grounded = false; f.anim = d; each = func(t: int) -> void: f.pos.y = 30.0 * FxPen.out(t / 20.0); f.anim_frame = t
	_ev([e])
func _fly(i: int, v: Vector2, kb: float) -> void:
	var f: SimFighter = sim.fighters[i]; f.kb_vel = v; f.tumble = true; f.grounded = false; f.hitstun = 60; f.pos = Vector2(-14, 2); f.anim = "launch"; fx.actors[i].by = 0; _ev([{"type": "launch", "victim": i, "angle": rad_to_deg(v.angle()), "kb": kb, "at": f.center()}])
	each = func(t: int) -> void: f.pos += f.kb_vel; f.kb_vel *= 0.965; f.kb_vel.y -= 0.03; f.anim_frame = t; if f.kb_vel.length() < 1.7: f.tumble = false
func _ko(s: String) -> void: sim.fighters[1].dead = true; sim.fighters[0].dead = false; sim.fighters[0].pos = Vector2(-10, 0); _ev([{"type": "ko", "victim": 1, "attacker": 0, "at": {"right": Vector2(240, 50), "left": Vector2(-240, 20), "top": Vector2(20, 200), "bottom": Vector2(60, -140)}[s], "side": s}])
## A real move from the data, played frame by frame.
func _swing(m: String) -> void:
	var f: SimFighter = sim.fighters[1]; f.state = "attack"; f.move = f.data.moves[m]; f.anim = f.move.get("anim", m); var h: int = f.move.first_hit; f.move_frame = h - 5; f.grounded = not f.move.get("air", false); if not f.grounded: f.pos.y = 6.0
	each = func(_t: int) -> void:
		f.move_frame += 1; f.anim_frame = f.move_frame
		if f.move_frame == h: _late = [{"type": "swing", "fighter": 1, "id": m, "at": f.world(_mid(f.move.hitboxes[0]))}]
var _late: Array = []
func _mid(h: Dictionary) -> Vector2: return ((h.offset as Vector2) + (h.offset2 as Vector2)) * 0.5 if h.has("offset2") else h.offset

func _reset(capsule: bool) -> void:
	if world != null: vp.remove_child(world); world.free()
	world = Node3D.new(); vp.add_child(world); views.clear(); each = Callable(); _late = []; sim = MatchSim.new()
	sim.setup({"seed": 3, "stage": "test_flat", "stocks": 3, "time_sec": 0, "ready": 0, "fighters": [{"id": "skip", "palette": 1, "team": 0}, {"id": "skip", "palette": 0, "team": 1}]})
	for f in sim.fighters: f.pos = Vector2.ZERO; f.facing = 1; f.state = "idle"; f.anim = "idle"
	sim.fighters[0].dead = true
	for f in sim.fighters:
		if capsule:
			var m := MeshInstance3D.new(); var c := CapsuleMesh.new(); c.radius = 0.36; c.height = 1.8; m.mesh = c; var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded; void fragment(){ vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; ALBEDO = dot(n, vec3(-0.45, 0.75, 0.5)) > 0.1 ? vec3(0.62) : vec3(0.42, 0.40, 0.47); }"; var mt := ShaderMaterial.new(); mt.shader = sh; m.material_override = mt; world.add_child(m); views.append(m)
		else: var v := FighterView.new(); world.add_child(v); v.setup(f, f.index); views.append(v)
	fx = FxLayer.new(); world.add_child(fx); fx.setup(sim)
	if not capsule: fx.attach(views)

func _advance(t: int, capsule: bool, px_u: float) -> void:
	if each.is_valid(): each.call(t)
	for f in sim.fighters:
		if capsule: views[f.index].visible = not f.dead; views[f.index].position = Vector3(f.pos.x * 0.1, f.pos.y * 0.1 + 0.9, 0)
		else: views[f.index].tick(sim, 300.0, px_u)
	if _late.size() > 0: _ev(_late); _late = []
	fx.tick(sim)

func _sheet(a: PackedStringArray) -> void:
	var cell := int(a[3]) if a.size() > 3 else 300; var capsule := not (a.size() > 4 and a[4] == "skip"); _viewport(Vector2i(cell, cell)); cam = Camera3D.new(); cam.fov = 20.0; vp.add_child(cam); cam.current = true; cam.near = 0.5; cam.far = 200.0
	_reset(capsule); var all := _effects(); var names: Array = all.keys() if a[1] == "all" else Array(a[1].split(",")); var out := Image.create(cell * 8, cell * 2 * names.size(), false, Image.FORMAT_RGBA8)
	for r in names.size():
		var span: float = all[names[r]][0]; var mid: Vector2 = all[names[r]][1]; cam.position = Vector3(mid.x * 0.1, mid.y * 0.1, span * 0.1 / (2.0 * tan(deg_to_rad(10.0)))); _reset(capsule); var d: Array = _effects()[names[r]]
		var floor_m := MeshInstance3D.new(); var bx := BoxMesh.new(); bx.size = Vector3(40, 1.0, 1.6); floor_m.mesh = bx; floor_m.position = Vector3(0, -0.5, 0); var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.albedo_color = Color(0.80, 0.58, 0.52); floor_m.material_override = sm
		if not names[r] in ["double_jump", "respawn", "launch", "ledge"] and not String(names[r]).begins_with("hit_"): world.add_child(floor_m)
		_advance(0, capsule, cell / span); (d[3] as Callable).call(); var steps: Array = d[2] if d[2].size() > 0 else STEPS; var t := 0
		for c in 8:
			while t < int(steps[c]): t += 1; _advance(t, capsule, cell / span)
			for bg in 2: env.background_color = [PEACH, VIOLET][bg]; sm.albedo_color = [Color(0.80, 0.58, 0.52), Color(0.24, 0.15, 0.34)][bg]; out.blit_rect(await _shot(), Rect2i(0, 0, cell, cell), Vector2i(c * cell, (r * 2 + bg) * cell))
	out.convert(Image.FORMAT_RGB8); out.save_png(a[2]); print("ok ", a[2], " ", names)

# ---------------------------------------------------------------- a real match, only fighters, stage and effects
func _play(a: PackedStringArray) -> void:
	var scr: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[1])); var from := int(a[3]); var every := int(a[4]); var count := int(a[5]); var wh := (a[6] if a.size() > 6 else "640x360").split("x"); var stage := a[7] if a.size() > 7 else "-"; var cols := int(a[8]) if a.size() > 8 else 4; var px := Vector2i(int(wh[0]), int(wh[1]))
	_viewport(px); world = Node3D.new(); vp.add_child(world); sim = MatchSim.new(); var n := maxi(2, int(scr.get("players", 2))); var fs := []; for i in n: fs.append({"id": "skip", "palette": i, "team": i})
	sim.setup({"seed": 7, "stage": stage if stage != "-" else "test_trio", "stocks": int(scr.get("stocks", 3)), "time_sec": 0, "ready": 0, "fighters": fs}); var st = null
	if stage != "-": st = load("res://src/view/stages/%s.gd" % stage).new(); world.add_child(st); st.setup(sim.stage)
	else:
		for g: Dictionary in sim.stage.ground: _box(g.x0, g.x1, g.y, 6.0)
		for g: Dictionary in sim.stage.platforms: _box(g.x0, g.x1, g.y, 1.4)
	var rig := CameraRig.new(); world.add_child(rig); rig.setup(sim.stage.camera); rig.current = true
	for f in sim.fighters: var v := FighterView.new(); world.add_child(v); v.setup(f, f.index); views.append(v)
	fx = FxLayer.new(); world.add_child(fx); fx.setup(sim); fx.attach(views); fx.shake.connect(rig.shake); fx.warm()
	for s: Dictionary in scr.get("set", []):
		var f: SimFighter = sim.fighters[int(s.i)]
		if s.has("x"): f.pos = Vector2(float(s.x), float(s.get("y", 0.0))); f.platform = -1; SimMotion.stand_on(f, int(sim.stage.below(f.pos.x, f.pos.y + 1.0).x), f.pos.y)
		for k in ["percent", "meter", "shield"]: if s.has(k): f.set(k, float(s[k]))
		for k in ["facing", "stocks"]: if s.has(k): f.set(k, int(s[k]))
	rig.snap(Vector2(float(scr.get("cx", 0)), 26), float(scr.get("view", 108))); var out := Image.create(px.x * cols, px.y * int(ceil(count / float(cols))), false, Image.FORMAT_RGBA8); var shots := 0; var log := []; var articles := {}
	for fr in range(0, from + every * count):
		var ins := []
		for i in n:
			var inp := InputFrame.new()
			for k in scr.get("p%d" % (i + 1), []):
				if fr >= int(k[0]) and fr < int(k[0]) + int(k[1]):
					for key in k[2]: inp.set(key, Vector2(k[2][key][0], k[2][key][1]) if k[2][key] is Array else k[2][key])
			ins.append(inp)
		sim.tick(ins); rig.tick(sim); var ppu := rig.px_per_u(px.y)
		for v: FighterView in views: v.tick(sim, px.y, ppu)
		for e in sim.events:
			if not e.type in ["move", "whiff", "charge"]: log.append("%d:%s%s" % [fr, e.type, (":" + str(e.get("name", e.get("id", e.get("level", ""))))) if e.type in ["fx", "swing", "hit"] else ""])
			match e.type:
				"hit": views[e.victim].glow(Color(FxMat.config().hit.struck as String), 2)
				"final_hit": rig.set_focus(e.at, 62.0, 34)
				"ult_start": rig.set_focus(sim.fighters[e.fighter].pos + Vector2(0, 9), 58.0, 40)
		for ar: SimArticle in sim.articles:
			if not articles.has(ar.id):
				var p := "res://src/view/articles/%s.gd" % ar.kind; articles[ar.id] = [ar, load(p).new() if ResourceLoader.exists(p) else Node3D.new()]; world.add_child(articles[ar.id][1])
				if articles[ar.id][1] is ArticleView: articles[ar.id][1].setup(ar, views[ar.owner])
			if articles[ar.id][1] is ArticleView: articles[ar.id][1].tick(sim, ppu)
			else: articles[ar.id][1].position = Vector3(ar.pos.x * 0.1, ar.pos.y * 0.1, 0)
		for id in articles.keys(): if not articles[id][0].alive: articles[id][1].queue_free(); articles.erase(id)
		if st != null: st.tick(sim)
		fx.on_events(sim, sim.events); fx.tick(sim)
		if fr >= from and (fr - from) % every == 0: out.blit_rect(await _shot(), Rect2i(Vector2i.ZERO, px), Vector2i(shots % cols * px.x, shots / cols * px.y)); shots += 1
	out.convert(Image.FORMAT_RGB8); out.save_png(a[2]); print("ok ", a[2], " ", " ".join(log))
func _box(x0: float, x1: float, y: float, h: float) -> void:
	for q: Array in [[y - h, y, Color(0.62, 0.42, 0.46), 0.0], [y - 0.9, y, Color(0.98, 0.90, 0.80), 0.01]]:
		var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3((x1 - x0) * 0.1, (float(q[1]) - float(q[0])) * 0.1, 1.6 + float(q[3])); m.mesh = b; m.position = Vector3((x0 + x1) * 0.05, (float(q[0]) + float(q[1])) * 0.05, 0); var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color = q[2]; m.material_override = s; world.add_child(m)

func _time() -> void:
	_viewport(Vector2i(64, 64)); cam = Camera3D.new(); vp.add_child(cam); cam.position.z = 30; cam.fov = 20; cam.current = true; _reset(false); var t0 := Time.get_ticks_usec(); fx.warm(); print("warm ms ", (Time.get_ticks_usec() - t0) / 1000.0, " books ", fx.books().size())
	_effects()["launch"][3].call(); _shield_on(0, 20.0); sim.fighters[0].dead = false; _effects()["hit_normal_3"][3].call(); var worst := 0; var sum := 0
	for i in 60:
		if i == 20: _effects()["ko_right"][3].call()
		var a := Time.get_ticks_usec()
		if i == 30: _ev([{"type": "fx", "fighter": 1, "name": "skip_giant_stomp", "at": Vector2.ZERO}])
		fx.tick(sim); var d := Time.get_ticks_usec() - a; sum += d; worst = maxi(worst, d)
	print("tick us: mean ", sum / 60, " worst ", worst)

## Long matches with random buttons through the real simulation and views: every effect that can happen happens, and the node count must stay flat.
func _soak(a: PackedStringArray) -> void:
	var ticks := int(a[1]) if a.size() > 1 else 3000; var r := RandomNumberGenerator.new(); r.seed = 5; var kinds := {}; var worst := 0; var sum := 0; var flashes: Array[int] = []; var most := 0; var tick := [0]; var had := []; var slow := []
	_viewport(Vector2i(320, 180)); var pads := [InputFrame.new(), InputFrame.new()]; var rig: CameraRig = null
	for i in ticks:
		if sim == null or sim.phase == "done" or i % 1500 == 0:
			if world != null: world.queue_free(); await process_frame; await process_frame
			views.clear(); world = Node3D.new(); vp.add_child(world); sim = MatchSim.new(); sim.setup({"seed": 11 + i, "stage": "test_trio", "stocks": 3, "time_sec": 0, "ready": 0, "fighters": [{"id": "skip", "palette": 0, "team": 0}, {"id": "skip", "palette": 1, "team": 1}]})
			rig = CameraRig.new(); world.add_child(rig); rig.setup(sim.stage.camera); rig.current = true
			for f in sim.fighters: var v := FighterView.new(); world.add_child(v); v.setup(f, f.index); views.append(v)
			fx = FxLayer.new(); world.add_child(fx); fx.setup(sim); fx.attach(views); fx.screen_flash.connect(func(_c: Color, _a: float, _f: int) -> void: flashes.append(tick[0]))
			if i == 0: fx.warm(); had = FxArt._books.keys()
		tick[0] = i
		if i % 7 == 0:
			for q in 2:
				var n := InputFrame.new(); n.stick = Vector2(r.randf_range(-1, 1), r.randf_range(-1, 1)).round() if r.randf() < 0.75 else Vector2.ZERO
				for b in ["attack", "special", "jump", "shield", "grab"]: n.set(b, r.randf() < (0.30 if b != "shield" else 0.15))
				if r.randf() < 0.02: sim.fighters[q].meter = 100.0
				pads[q] = n
		sim.tick([pads[0], pads[1]]); rig.tick(sim)
		for v: FighterView in views: v.tick(sim, 180.0, rig.px_per_u(180.0))
		for e in sim.events: var key: String = str(e.type) + (":" + str(e.get("name", "")) if e.type == "fx" else ""); kinds[key] = int(kinds.get(key, 0)) + 1
		var t0 := Time.get_ticks_usec(); fx.on_events(sim, sim.events); fx.tick(sim); var d := Time.get_ticks_usec() - t0; sum += d; worst = maxi(worst, d) if i > 0 else worst
		if d > 4000: slow.append([i, d, sim.events.map(func(e: Dictionary) -> String: return str(e.type))])
		if fx.screen.ink_left > 0 and fx.screen.ink_age == 0 and not i in flashes: flashes.append(i)
		most = maxi(most, flashes.filter(func(x: int) -> bool: return i - x < 60).size())
		if i % 500 == 499: await process_frame; print("tick ", i + 1, "  nodes ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT), "  orphans ", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), "  objects ", Performance.get_monitor(Performance.OBJECT_COUNT))
	print("us per tick: mean ", sum / ticks, " worst ", worst, "  most flashes in one second ", most); print(kinds); print("slow ticks ", slow); print("drawn without warm(): ", FxArt._books.keys().filter(func(k: String) -> bool: return not k in had))

func _books(a: PackedStringArray) -> void:
	var names := a[1].split(","); var ppu := float(a[3]) if a.size() > 3 else 11.25; var cell := int(a[4]) if a.size() > 4 else 220; var cols := 1
	for n in names: cols = maxi(cols, FxArt.book(n.split("@")[0])[0].size())
	_viewport(Vector2i(cols * cell, names.size() * cell)); var span := cell / ppu * 0.1; cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = names.size() * span; cam.position = Vector3(cols * span * 0.5, -names.size() * span * 0.5, 20); vp.add_child(cam)
	for r in names.size():
		var q := names[r].split("@"); var b := FxArt.book(q[0]); var fam := q[1] if q.size() > 1 else "skip"
		for i in b[0].size(): var m := MeshInstance3D.new(); m.mesh = b[0][i]; m.material_override = FxMat.family(fam); m.scale = Vector3.ONE * 0.1; m.position = Vector3((i + 0.5) * span, -(r + 0.5) * span, 0); vp.add_child(m)
	(await _shot()).save_png(a[2]); print("ok ", a[2], " bake ms ", FxArt.bake_usec / 1000.0)

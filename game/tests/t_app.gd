extends RefCounted
## The whole program without a display: loading, title, menu, fighter select, match, results, rematch, driven by made-up key, pad and mouse events.
## Needs the scene tree: run_tests.gd has to wait one frame before it starts (await process_frame).

const FILE := "user://test_settings.json"
var app: App = null; var t: TestRig

func _begin(rig: TestRig, keep_file := false) -> bool:
	t = rig
	if is_instance_valid(app): _end()      # a test before this one broke off
	var root := (Engine.get_main_loop() as SceneTree).root
	if not root.is_inside_tree(): t.fails.append("the scene tree is not ready: run_tests.gd must 'await process_frame' first"); return false
	if not keep_file and FileAccess.file_exists(FILE): DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))
	App.settings_path = FILE; load("res://src/ui/screens/select_screen.gd").kept = []; app = App.new(); app.auto = false; app.quick = true; root.add_child(app); t.check(until(func() -> bool: return at("title"), 200), "the title comes after loading"); return true
func _end() -> void:
	for k: int in _down.keys(): key(k, false)
	app.get_parent().remove_child(app); app.free(); app = null; App.settings_path = GameSettings.PATH
	if FileAccess.file_exists(FILE): DirAccess.remove_absolute(ProjectSettings.globalize_path(FILE))

func at(s: String) -> bool: return app.top_name() == s and app.blades.phase in ["", "open"]
func until(f: Callable, most: int) -> bool:
	for i in most:
		if f.call(): return true
		app.tick()
	return f.call()
func ticks(n: int) -> void: for i in n: app.tick()

# ---------- made-up devices
var _down := {}
func send(e: InputEvent) -> void: Input.parse_input_event(e); Input.flush_buffered_events()
func key(k: int, on: bool) -> void:
	if on: _down[k] = true
	else: _down.erase(k)
	var e := InputEventKey.new(); e.physical_keycode = k as Key; e.keycode = k as Key; e.pressed = on; send(e)
func tap(k: int, wait := 3) -> void: key(k, true); app.tick(); key(k, false); ticks(wait)
func pad(b: int, wait := 3, dev := 0) -> void:
	for on: bool in [true, false]: var e := InputEventJoypadButton.new(); e.device = dev; e.button_index = b as JoyButton; e.pressed = on; send(e); app.tick()
	ticks(wait)
func click(at_: Vector2) -> void:
	var p := app.get_viewport().get_final_transform() * at_          # window pixels
	for on: bool in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; e.position = p; e.global_position = p; send(e)
	ticks(3)
func sim() -> MatchSim: return app.match_scene.sim if app.match_scene != null else null
func fighting() -> bool: return at("match") and sim() != null and sim().phase == "fight"
## The last bolt of a fighter, thrown out of the picture.
func finish(loser: int) -> bool:
	var f := sim().fighters[loser]; f.stocks = 1
	for i in 120:
		if sim().phase != "fight": return true
		SimMotion.leave_ground(f); f.set_state("fall"); f.pos = Vector2(0, -900); f.prev_pos = f.pos; app.tick()
	t.fails.append("fighter %d does not fall: %s, %d bolts, dead %s, respawn %d, at %s, top %s, phase %s" % [loser, f.state, f.stocks, f.dead, f.respawn, f.pos, app.top().name, sim().phase]); return false

func test_title_to_rematch(rig: TestRig) -> String:
	if not _begin(rig): return ""
	var way := []; app.changed.connect(func(s: String) -> void: way.append(s)); var n := 0
	while not at("match") and n < 900: tap(KEY_F, 5); n += 7          # one key, pressed again and again
	t.check(at("match"), "pressing attack again and again leads from the title into a match, not to %s" % app.top_name()); t.check(way == ["menu", "select", "match"], "the way was %s" % [way])
	t.check(sim() != null and sim().fighters.size() == 2 and app.match_scene.controllers[0] is DeviceInput and app.match_scene.controllers[1] is CpuPlayer, "one person against one CPU")
	t.check(sim().fighters[0].stocks == 3 and sim().timed, "three bolts and a time limit as standard"); t.check(sim().fighters[0].palette != sim().fighters[1].palette, "no two costumes the same")
	t.check(until(fighting, 400), "the match begins"); ticks(120); sim().fighters[0].stats.dealt = 87.0; t.check(finish(1) and sim().phase == "over", "the last KO ends the match")
	var k := 0
	while not at("results") and k < 200: app.tick(); k += 1
	t.check(at("results"), "the results come by themselves"); var r := app.top(); t.check(r.win == 0 and r.rows.size() == 2 and r.rows[0].index == 0 and r.rows[0].stats.dealt >= 87.0 and r.rows[1].stats.falls == 1, "winner and numbers are those of the simulation")
	t.check(r.sel == 0, "REMATCH is chosen already"); ticks(11); k += 11; key(KEY_F, true); app.tick(); key(KEY_F, false); k += 1
	while not fighting() and k < 600: app.tick(); k += 1
	t.check(k < 240, "last KO to the next fight in under four seconds: %d frames" % k); t.check(sim().fighters.size() == 2 and sim().fighters[1].stocks == 3 and sim().fighters[0].percent == 0.0, "the rematch starts from nothing")
	finish(0); until(func() -> bool: return at("results"), 300); t.check(app.top().win == 1, "the CPU can win"); ticks(12); tap(KEY_S); t.check(app.top().sel == 1, "down goes to FIGHTER SELECT"); tap(KEY_F, 30); t.check(at("select") and app.top().crew.size() == 2, "and it leads there with the same crew")
	_end(); return "%d frames from the last KO to the next fight" % k

func test_damaged_settings(rig: TestRig) -> String:
	var bad := ["", "{", "not json at all \u0001\u0002", "[1, 2, 3]", "null", '{"music": "loud", "effects": null, "stocks": 99, "time_sec": -5, "hud_size": 1e40, "shake": -3, "tags": 7, "full_screen": "yes", "maps": 5}',
		'{"maps": {"kb1": {"attack": ["x", -4, 1e30, null], "left": 7, "nonsense": [65]}, "kb9": {}, "pad0": {"attack": [6], "jump": [100]}, "7": []}, "voice": [], "stocks": 4.0}']
	for i in bad.size():
		var f := FileAccess.open(FILE, FileAccess.WRITE); f.store_string(bad[i]); f.close(); var s := GameSettings.open(FILE)
		for k: String in GameSettings.RULES:
			var r: Array = GameSettings.RULES[k]; var v: Variant = s.v[k]
			rig.check(v is bool if r[1] == "flag" else ((v is float or v is int) and is_finite(float(v)) and v >= r[2] and v <= r[3]), "file %d: %s is %s" % [i, k, v])
		for d: String in ["kb1", "kb2", "pad0"]:
			for a: String in DeviceInput.default_map(d): var l: Array = s.get_map(d).get(a, []); rig.check(not l.is_empty() and l.all(func(c: Variant) -> bool: return c is int and c >= 0), "file %d: %s %s is %s" % [i, d, a, l])
		if i == bad.size() - 1: rig.check(s.v.stocks == 4 and s.get_map("pad0").jump == [100] and s.get_map("pad0").attack == [JOY_BUTTON_A] and s.get_map("kb1").attack == [KEY_F], "the good parts of a half good file are kept: %s" % s.maps)
	var g := FileAccess.open(FILE, FileAccess.WRITE); g.store_buffer(PackedByteArray([255, 254, 0, 1, 2, 200, 123, 34])); g.close()
	if not _begin(rig, true): return ""
	app.settings.put("stocks", 5); t.check(GameSettings.open(FILE).v.stocks == 5, "a damaged file is replaced by a good one"); tap(KEY_F, 20); t.check(at("menu"), "the game runs with a damaged file"); _end(); return "%d damaged files" % (bad.size() + 1)

func test_two_keyboards_one_cpu(rig: TestRig) -> String:
	if not _begin(rig): return ""
	tap(KEY_F, 20); tap(KEY_F, 0); t.check(until(func() -> bool: return at("select"), 60), "fighter select"); ticks(12); var s := app.top()
	tap(KEY_COMMA); t.check(s.crew.size() == 2 and s.crew[0].dev == "kb1" and s.crew[1].dev == "kb2", "the right half joins and takes the place of the untouched CPU")
	for i in 2: tap(KEY_DOWN)
	t.check(s.crew[1].row == "add" and s.crew[0].row == "ready", "each has an own cursor: %s, %s" % [s.crew[0].row, s.crew[1].row]); tap(KEY_COMMA); t.check(s.crew.size() == 3 and s.crew[2].dev == "", "a CPU is added"); var looks: Array = s.crew.map(func(c: Dictionary) -> int: return c.palette); t.check(looks[0] != looks[1] and looks[1] != looks[2] and looks[0] != looks[2], "three costumes: %s" % [looks])
	for i in 6: tap(KEY_S); tap(KEY_D)          # change costumes on the way
	looks = s.crew.map(func(c: Dictionary) -> int: return c.palette); t.check(looks[0] != looks[1] and looks[1] != looks[2] and looks[0] != looks[2], "still three costumes: %s" % [looks])
	tap(KEY_F); t.check(not s.can_start(), "one is ready, the other not"); while s.crew[1].row != "ready": tap(KEY_UP)
	tap(KEY_COMMA, 12); t.check(s.can_start(), "both are ready"); tap(KEY_COMMA, 0); t.check(until(fighting, 400), "the match begins"); var f := sim().fighters; var c := app.match_scene.controllers
	t.check(f.size() == 3 and c[0] is DeviceInput and c[1] is DeviceInput and c[2] is CpuPlayer and f[2].cpu_level > 0, "two people and one CPU")
	app.match_scene.controllers[2] = null; f[2].pos = Vector2(0, 400); f[0].percent = 0.0; f[1].percent = 0.0; f[0].pos = Vector2(-40, 0.5); f[1].pos = Vector2(40, 0.5); until(func() -> bool: return f[0].grounded and f[1].grounded, 120); var x0 := f[0].pos.x; var x1 := f[1].pos.x
	key(KEY_D, true); ticks(14); t.check(f[0].pos.x > x0 + 3.0 and absf(f[1].pos.x - x1) < 0.5, "D moves only player 1: %.1f, %.1f" % [f[0].pos.x - x0, f[1].pos.x - x1]); key(KEY_D, false); until(func() -> bool: return f[0].vel == Vector2.ZERO, 60); x0 = f[0].pos.x; x1 = f[1].pos.x
	key(KEY_LEFT, true); ticks(14); t.check(f[1].pos.x < x1 - 3.0 and absf(f[0].pos.x - x0) < 0.5, "the left arrow moves only player 2: %.1f, %.1f" % [f[0].pos.x - x0, f[1].pos.x - x1]); key(KEY_LEFT, false); ticks(20)
	key(KEY_SPACE, true); key(KEY_M, true); ticks(8); t.check(not f[0].grounded and not f[1].grounded, "both jump at the same time"); key(KEY_SPACE, false); key(KEY_M, false); _end(); return ""

func test_change_buttons(rig: TestRig) -> String:
	if not _begin(rig): return ""
	tap(KEY_F, 20); tap(KEY_S); tap(KEY_F, 20); t.check(at("controls") and app.top().device() == "kb1", "the controls page opens with the half that was used"); tap(KEY_S); var s := app.top(); t.check(s.actions()[s.sel] == "attack", "on %s" % s.actions()[s.sel])
	tap(KEY_F); t.check(s.wait, "waits for a key"); tap(KEY_COMMA); t.check(app.settings.get_map("kb1").attack == [KEY_F] and s.msg.contains("KEYBOARD RIGHT"), "a key of the other half is refused, and the page says so: %s" % s.msg)
	tap(KEY_F); tap(KEY_ESCAPE); t.check(at("controls") and not s.wait and app.settings.get_map("kb1").attack == [KEY_F], "Esc gives up and changes nothing"); tap(KEY_F); tap(KEY_X); t.check(app.settings.get_map("kb1").attack == [KEY_X], "attack is on X")
	tap(KEY_D); tap(KEY_X); tap(KEY_H); var m := app.settings.get_map("kb1"); t.check(m.special == [KEY_H] and m.shield == [KEY_G], "taking the key of another action makes them change places: %s" % s.msg)
	var again := GameSettings.open(FILE); t.check(again.get_map("kb1").attack == [KEY_X] and again.get_map("kb1").special == [KEY_H] and again.get_map("kb2").attack == [KEY_KP_1, KEY_COMMA], "it is in the file"); tap(KEY_ESCAPE, 20); t.check(at("menu"), "back in the menu")
	tap(KEY_W); tap(KEY_X, 0); until(func() -> bool: return at("select"), 60); ticks(12); tap(KEY_X, 12); tap(KEY_X, 0); t.check(until(fighting, 400), "the new key also works in the menus"); var f := sim().fighters[0]; app.match_scene.controllers[1] = null; sim().fighters[1].pos = Vector2(60, 300); until(func() -> bool: return f.grounded and f.state == "idle", 200)
	key(KEY_F, true); ticks(4); t.check(f.move.is_empty(), "the old key does nothing"); key(KEY_F, false); ticks(4); key(KEY_X, true); ticks(4); t.check(not f.move.is_empty(), "the new key attacks: %s" % f.state); key(KEY_X, false); ticks(40)
	key(KEY_G, true); ticks(6); t.check(f.state.contains("shield"), "shield is on G now: %s" % f.state); key(KEY_G, false)
	# a pad: the triggers are buttons like all others
	var p := DeviceInput.rebind(DeviceInput.default_map("pad0"), "grab", DeviceInput.TRIGGER_R); t.check(p.grab == [DeviceInput.TRIGGER_R] and not DeviceInput.TRIGGER_R in p.shield and p.shield.size() == 2, "grab on the right trigger: %s" % p); var e := InputEventJoypadMotion.new(); e.axis = JOY_AXIS_TRIGGER_RIGHT; e.axis_value = 0.9; t.check(DeviceInput.code_of(e) == DeviceInput.TRIGGER_R, "a trigger is seen as a button"); _end(); return ""

func test_pause_and_lost_pad(rig: TestRig) -> String:
	if not _begin(rig): return ""
	pad(JOY_BUTTON_START, 20); pad(JOY_BUTTON_A, 0); t.check(until(func() -> bool: return at("select"), 60), "a gamepad alone gets to the fighter select"); ticks(12); t.check(app.top().crew[0].dev == "pad0", "and holds the first place"); pad(JOY_BUTTON_A, 12); pad(JOY_BUTTON_A, 0); t.check(until(fighting, 400), "and into a match"); ticks(30)
	pad(JOY_BUTTON_START, 12); t.check(at("pause"), "Start pauses"); var n := sim().frame; ticks(60); t.check(sim().frame == n, "the simulation stands still"); tap(KEY_G); t.check(at("pause"), "nobody else can end the pause"); pad(JOY_BUTTON_A, 0); t.check(at("match") and sim().frame == n, "back, after a short count"); ticks(60); t.check(sim().frame > n, "and on it goes")
	app._pad_changed(0, false); ticks(3); t.check(at("pause") and app.top().lost, "a gamepad that has gone pauses the match"); n = sim().frame; tap(KEY_G); t.check(at("pause") and not app.top().lost and sim().frame == n, "without a spare device there is still the menu")
	tap(KEY_DOWN); tap(KEY_UP); tap(KEY_F, 60); t.check(at("match") and sim().frame > n, "which everybody can use"); app._pad_changed(0, false); ticks(3); t.check(app.top().get("lost") == true, "gone once more"); n = sim().frame; tap(KEY_COMMA); t.check(app.match_scene.controllers[0].device == "kb2" and not app.top().lost, "the right half of the keyboard takes over"); tap(KEY_COMMA, 60); t.check(at("match") and sim().frame > n, "and plays on")
	tap(KEY_ESCAPE, 12); t.check(at("pause"), "Esc pauses"); tap(KEY_UP); tap(KEY_COMMA); t.check(at("pause"), "leaving asks once"); tap(KEY_COMMA, 0); t.check(until(func() -> bool: return at("select"), 60) and app.match_scene == null, "then it leaves for the fighter select"); _end(); return ""

func test_mouse_only(rig: TestRig) -> String:
	if not _begin(rig): return ""
	click(Vector2(960, 540)); ticks(20); t.check(at("menu"), "a click starts"); click(Vector2(400, 740)); ticks(20); t.check(at("credits"), "a click opens CREDITS, not %s" % app.top_name()); app.top().wheel(3); ticks(20); t.check(app.top().pos > 300.0, "the wheel turns the page")
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_RIGHT; e.pressed = true; send(e); ticks(20); t.check(at("menu"), "the right button goes back"); click(Vector2(500, 330)); t.check(until(func() -> bool: return at("select"), 60), "FIGHT"); ticks(12); var s := app.top()
	click(s._add_rect().get_center()); t.check(s.crew.size() == 3, "+ CPU"); var r: Rect2 = s.row_rect(1, 1); click(Vector2(r.end.x - 30.0, r.get_center().y)); t.check(s.crew[1].level == 4, "a click on the right arrow raises the level"); click(s._cross(2).get_center()); t.check(s.crew.size() == 2, "the cross removes a CPU")
	click(s.row_rect(0, 1).get_center()); ticks(12); t.check(s.can_start(), "READY"); click(Vector2(960, 520)); t.check(until(fighting, 400), "FIGHT!"); _end(); return ""

func test_options_reach_the_match(rig: TestRig) -> String:
	if not _begin(rig): return ""
	tap(KEY_F, 20); tap(KEY_S); tap(KEY_S); tap(KEY_F, 20); t.check(at("options"), "options"); var s := app.top(); for i in 3: tap(KEY_A)
	t.check(is_equal_approx(app.settings.v.music, 0.5) and AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")) < -11.0, "music is half: %.2f" % app.settings.v.music); for k: String in ["effects", "voice", "shake", "fewer_flashes", "hud_size", "tags"]:
		tap(KEY_S); t.check(s.ROWS[s.sel][0] == k, "the cursor is on " + k); tap(KEY_D if k == "hud_size" else (KEY_F if k in ["fewer_flashes", "tags"] else KEY_A))
	var v := GameSettings.open(FILE).v; t.check(is_equal_approx(v.effects, 0.9) and is_equal_approx(v.voice, 0.9) and is_equal_approx(v.shake, 0.9) and v.fewer_flashes and is_equal_approx(v.hud_size, 1.1) and not v.tags, "all of it is in the file: %s" % v)
	tap(KEY_G, 20); t.check(at("menu"), "back"); tap(KEY_W); tap(KEY_W); tap(KEY_F, 0); until(func() -> bool: return at("select"), 60); ticks(12); tap(KEY_F, 12); tap(KEY_F, 0); until(fighting, 400); var mv := app.match_scene.view
	t.check(mv.fx.reduce_flashes and is_equal_approx(mv.hud.user_scale, 1.1) and not mv.hud.show_tags, "the match uses them"); t.check(mv.audio == app.audio and app.audio.get_parent() == app, "one AudioDirector for the whole session"); _end(); return ""

func test_credits_and_roster(rig: TestRig) -> String:
	var c: GDScript = load("res://src/ui/screens/credits_screen.gd"); c.build(); var all := "\n".join(c._lines.map(func(l: Array) -> String: return l[1]))
	rig.check(all.contains("Made for its owner with the help of AI tools"), "our own line"); rig.check(all.contains("SIL OPEN FONT LICENSE") and all.contains("Inter Project Authors"), "the licence of Inter"); rig.check(all.contains("Godot Engine contributors"), "the licence of the engine")
	for p: Dictionary in Engine.get_copyright_info(): rig.check(all.contains(p.name), "part %s is missing" % p.name)
	for k: String in Engine.get_license_info(): rig.check(c._lines.any(func(l: Array) -> bool: return l[0] == "part" and l[1] == k), "licence %s is missing" % k)
	var ids := Roster.fighters().map(func(f: Dictionary) -> String: return f.id); rig.check("skip" in ids and ids.all(func(i: String) -> bool: return FileAccess.file_exists("res://data/fighters/%s/model.bin" % i)), "fighters come from the folders: %s" % [ids]); rig.check("open_palm" in Roster.stages(), "stages: %s" % [Roster.stages()]); return "%d lines of credits" % c._lines.size()

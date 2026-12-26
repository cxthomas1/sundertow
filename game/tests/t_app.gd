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
	App.settings_path = FILE; DeviceInput.touch = null; Rumble.last = []; for q: String in ["options", "moves"]: load("res://src/ui/screens/%s_screen.gd" % q).last_tab = 0
	load("res://src/ui/screens/select_screen.gd").kept = []; load("res://src/ui/screens/menu_screen.gd").last = 0; app = App.new(); app.auto = false; app.quick = true; root.add_child(app); t.check(until(func() -> bool: return at("title"), 200), "the title comes after loading"); return true
func _end() -> void:
	for k: int in _down.keys(): key(k, false)
	app.get_parent().remove_child(app); app.free(); app = null; App.settings_path = GameSettings.PATH; DeviceInput.touch = null; DeviceInput.tap_jump = false; DeviceInput.dead = DeviceInput.DEAD; DeviceInput.dir_attack = 0; Rumble.on = true; Roster.pretend(0)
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
	var p := app.get_viewport().get_final_transform() * (at_ * app.zoom + app.room)          # window pixels. room: what a window that is not 16:9 shows beside the screens
	for on: bool in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; e.position = p; e.global_position = p; send(e)
	ticks(3)
## A finger: Godot sends it as a mouse event of a made-up device.
func finger(at_: Vector2, wait := 3) -> void:
	var p := app.get_viewport().get_final_transform() * (at_ * app.zoom + app.room)
	for on: bool in [true, false]: var e := InputEventMouseButton.new(); e.device = InputEvent.DEVICE_ID_EMULATION; e.button_index = MOUSE_BUTTON_LEFT; e.pressed = on; e.position = p; e.global_position = p; send(e)
	ticks(wait)
## The middle of a place that can be pressed. want: the id, or the first parts of it.
func zone(want: Variant) -> Vector2:
	for z: Array in app.top().zones:
		if str(z[1]) == str(want) or (want is Array and z[1] is Array and (z[1] as Array).slice(0, (want as Array).size()) == want): return (z[0] as Rect2).get_center() if z[0] is Rect2 else UiShape.poly(z[0]).bounds.get_center()
	t.fails.append("%s has no place %s" % [app.top_name(), want]); return Vector2(-5000, -5000)
class Glass extends RefCounted: # the buttons of the web page
	var f := {}
	func merge(q: InputFrame) -> void: for k: String in f: q.set(k, f[k])
func menu_to(n: String) -> bool: # from the main menu, by keyboard
	var m := app.top(); var k := 0
	while m.items[m.sel][0] != n and k < 9: tap(KEY_S); k += 1
	tap(KEY_J, 0); var goal: String = {"FIGHT": "select", "TRAINING": "select"}.get(n, n.to_lower()); var ok := until(func() -> bool: return at(goal), 60); ticks(14); t.check(ok, "%s opens %s, not %s" % [n, goal, app.top_name()]); return ok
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
	while not at("match") and n < 900: tap(KEY_J, 5); n += 7          # one key, pressed again and again
	t.check(at("match"), "pressing attack again and again leads from the title into a match, not to %s" % app.top_name()); t.check(way == ["menu", "select", "match"], "the way was %s" % [way])
	t.check(sim() != null and sim().fighters.size() == 2 and app.match_scene.controllers[0] is DeviceInput and app.match_scene.controllers[1] is CpuPlayer, "one person against one CPU")
	t.check(sim().fighters[0].stocks == 3 and sim().timed, "three bolts and a time limit as standard"); t.check(sim().fighters[0].palette != sim().fighters[1].palette, "no two costumes the same")
	t.check(until(fighting, 400), "the match begins"); ticks(120); sim().fighters[0].stats.dealt = 87.0; t.check(finish(1) and sim().phase == "over", "the last KO ends the match")
	var k := 0
	while not at("results") and k < 200: app.tick(); k += 1
	t.check(at("results"), "the results come by themselves"); var r := app.top(); t.check(r.win == 0 and r.rows.size() == 2 and r.rows[0].index == 0 and r.rows[0].stats.dealt >= 87.0 and r.rows[1].stats.falls == 1, "winner and numbers are those of the simulation")
	t.check(r.sel == 0, "REMATCH is chosen already"); ticks(11); k += 11; key(KEY_J, true); app.tick(); key(KEY_J, false); k += 1
	while not fighting() and k < 600: app.tick(); k += 1
	t.check(k < 240, "last KO to the next fight in under four seconds: %d frames" % k); t.check(sim().fighters.size() == 2 and sim().fighters[1].stocks == 3 and sim().fighters[0].percent == 0.0, "the rematch starts from nothing")
	finish(0); until(func() -> bool: return at("results"), 300); t.check(app.top().win == 1, "the CPU can win"); ticks(12); tap(KEY_S); t.check(app.top().sel == 1, "down goes to FIGHTER SELECT"); tap(KEY_J, 30); t.check(at("select") and app.top().crew.size() == 2, "and it leads there with the same crew")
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
	tap(KEY_J, 20); menu_to("FIGHT"); var s := app.top(); t.check(s.crew[0].dev == "solo" and not app.input.split, "one person has the whole keyboard: %s" % s.crew[0].dev)
	tap(KEY_COMMA); t.check(s.crew.size() == 2 and s.crew[0].dev == "kb1" and s.crew[1].dev == "kb2" and app.input.split, "the right half joins, takes the place of the untouched CPU, and the first person moves to the left half")
	while s.crew[1].row != "add": tap(KEY_DOWN)
	t.check(s.crew[0].row == "ready", "each has an own cursor: %s, %s" % [s.crew[0].row, s.crew[1].row]); tap(KEY_COMMA); t.check(s.crew.size() == 3 and s.crew[2].dev == "", "a CPU is added")
	for i in 6: tap(KEY_S); tap(KEY_D)          # change costumes on the way
	var looks: Array = s.crew.map(func(c: Dictionary) -> int: return c.palette); t.check(looks[0] != looks[1] and looks[1] != looks[2] and looks[0] != looks[2], "three costumes: %s" % [looks])
	tap(KEY_J); t.check(not s.crew[0].ready, "J belongs to nobody now"); for q: Array in [[0, KEY_W], [1, KEY_UP]]: while s.crew[q[0]].row != "ready": tap(q[1])
	tap(KEY_F); t.check(s.crew[0].ready and not s.can_start(), "one is ready, the other not"); tap(KEY_COMMA, 12); t.check(s.can_start(), "both are ready"); tap(KEY_COMMA, 0); t.check(until(fighting, 400), "the match begins"); var f := sim().fighters; var c := app.match_scene.controllers
	t.check(f.size() == 3 and c[0] is DeviceInput and c[1] is DeviceInput and c[2] is CpuPlayer and f[2].cpu_level > 0, "two people and one CPU")
	app.match_scene.controllers[2] = null; f[2].pos = Vector2(0, 400); f[0].percent = 0.0; f[1].percent = 0.0; f[0].pos = Vector2(-40, 0.5); f[1].pos = Vector2(40, 0.5); until(func() -> bool: return f[0].grounded and f[1].grounded, 120); var x0 := f[0].pos.x; var x1 := f[1].pos.x
	key(KEY_D, true); ticks(14); t.check(f[0].pos.x > x0 + 3.0 and absf(f[1].pos.x - x1) < 0.5, "D moves only player 1: %.1f, %.1f" % [f[0].pos.x - x0, f[1].pos.x - x1]); key(KEY_D, false); until(func() -> bool: return f[0].vel == Vector2.ZERO, 60); x0 = f[0].pos.x; x1 = f[1].pos.x
	key(KEY_LEFT, true); ticks(14); t.check(f[1].pos.x < x1 - 3.0 and absf(f[0].pos.x - x0) < 0.5, "the left arrow moves only player 2: %.1f, %.1f" % [f[0].pos.x - x0, f[1].pos.x - x1]); key(KEY_LEFT, false); ticks(20)
	key(KEY_SPACE, true); key(KEY_M, true); ticks(8); t.check(not f[0].grounded and not f[1].grounded, "both jump at the same time"); key(KEY_SPACE, false); key(KEY_M, false)
	tap(KEY_ESCAPE, 12); app.pause(0); while at("pause") and app.top().ITEMS[app.top().sel] != "LEAVE": tap(KEY_UP)
	tap(KEY_ENTER); tap(KEY_ENTER, 0); until(func() -> bool: return at("select"), 60); ticks(12); s = app.top(); while s.crew[1].dev == "kb2" and s.crew[1].row != "ready": tap(KEY_UP)
	tap(KEY_PERIOD); t.check(s.crew[0].dev == "solo" and not app.input.split, "when the second person leaves, the first has the whole keyboard again: %s" % s.crew[0].dev); _end(); return ""

func test_change_buttons(rig: TestRig) -> String:
	if not _begin(rig): return ""
	tap(KEY_J, 20); menu_to("CONTROLS"); var s := app.top(); t.check(s.device() == "solo", "the controls page opens with the keyboard of one person: %s" % s.device()); for i in 4: tap(KEY_D)
	t.check(s.actions()[s.sel] == "attack", "on %s" % s.actions()[s.sel]); tap(KEY_J); t.check(s.wait, "waits for a key"); tap(KEY_ESCAPE); t.check(at("controls") and not s.wait and app.settings.get_map("solo").attack == [KEY_J], "Esc gives up and changes nothing")
	tap(KEY_J); tap(KEY_X); t.check(app.settings.get_map("solo").attack == [KEY_X], "attack is on X"); tap(KEY_S); for i in 4: tap(KEY_A)
	t.check(s.actions()[s.sel] == "special", "on %s" % s.actions()[s.sel]); tap(KEY_X); tap(KEY_L); var m := app.settings.get_map("solo"); t.check(m.special == [KEY_L] and m.shield == [KEY_K], "taking the key of another action makes them change places: %s" % s.msg)
	# the row of devices: up to it, then left and right
	tap(KEY_W); tap(KEY_W); t.check(s.sel == -1, "up leads to the row of devices"); tap(KEY_D); t.check(s.device() == "kb1", "right changes the page: %s" % s.device()); tap(KEY_S); for i in 4: tap(KEY_D)
	tap(KEY_X); tap(KEY_COMMA); t.check(app.settings.get_map("kb1").attack == [KEY_F] and s.msg.contains("KEYBOARD RIGHT"), "a key of the other half is refused, and the page says so: %s" % s.msg)
	click(zone(["tab", s.tabs.find("pad0")])); t.check(s.device() == "pad0", "one click changes the page"); var again := GameSettings.open(FILE); t.check(again.get_map("solo").attack == [KEY_X] and again.get_map("solo").special == [KEY_L] and again.get_map("kb2").attack == [KEY_KP_1, KEY_COMMA], "it is in the file"); tap(KEY_ESCAPE, 20); t.check(at("menu"), "back in the menu")
	while app.top().sel != 0: tap(KEY_W)
	tap(KEY_X, 0); until(func() -> bool: return at("select"), 60); ticks(12); tap(KEY_X, 0); t.check(until(fighting, 400), "the new key also works in the menus"); var f := sim().fighters[0]; app.match_scene.controllers[1] = null; sim().fighters[1].pos = Vector2(60, 300); until(func() -> bool: return f.grounded and f.state == "idle", 200)
	key(KEY_J, true); ticks(4); t.check(f.move.is_empty(), "the old key does nothing"); key(KEY_J, false); ticks(4); key(KEY_X, true); ticks(4); t.check(not f.move.is_empty(), "the new key attacks: %s" % f.state); key(KEY_X, false); ticks(40)
	key(KEY_K, true); ticks(6); t.check(f.state.contains("shield"), "shield is on K now: %s" % f.state); key(KEY_K, false)
	# a pad: the triggers are buttons like all others
	var p := DeviceInput.rebind(DeviceInput.default_map("pad0"), "grab", DeviceInput.TRIGGER_R); t.check(p.grab == [DeviceInput.TRIGGER_R] and not DeviceInput.TRIGGER_R in p.shield and p.shield.size() == 2, "grab on the right trigger: %s" % p); var e := InputEventJoypadMotion.new(); e.axis = JOY_AXIS_TRIGGER_RIGHT; e.axis_value = 0.9; t.check(DeviceInput.code_of(e) == DeviceInput.TRIGGER_R, "a trigger is seen as a button"); _end(); return ""

func test_pause_and_lost_pad(rig: TestRig) -> String:
	if not _begin(rig): return ""
	pad(JOY_BUTTON_START, 20); pad(JOY_BUTTON_A, 0); t.check(until(func() -> bool: return at("select"), 60), "a gamepad alone gets to the fighter select"); ticks(12); t.check(app.top().crew[0].dev == "pad0", "and holds the first place"); pad(JOY_BUTTON_A, 12); pad(JOY_BUTTON_A, 0); t.check(until(fighting, 400), "and into a match"); ticks(30)
	pad(JOY_BUTTON_START, 12); t.check(at("pause"), "Start pauses"); var n := sim().frame; ticks(60); t.check(sim().frame == n, "the simulation stands still"); tap(KEY_G); t.check(at("pause"), "nobody else can end the pause"); pad(JOY_BUTTON_A, 0); t.check(at("match") and sim().frame == n, "back, after a short count"); ticks(60); t.check(sim().frame > n, "and on it goes")
	app._pad_changed(0, false); ticks(3); t.check(at("pause") and app.top().lost, "a gamepad that has gone pauses the match"); n = sim().frame; tap(KEY_G); t.check(at("pause") and not app.top().lost and sim().frame == n, "without a spare device there is still the menu")
	tap(KEY_DOWN); tap(KEY_UP); tap(KEY_F, 60); t.check(at("match") and sim().frame > n, "which everybody can use"); app._pad_changed(0, false); ticks(3); t.check(app.top().get("lost") == true, "gone once more"); n = sim().frame; tap(KEY_COMMA); t.check(app.match_scene.controllers[0].device == "kb2" and not app.top().lost, "the right half of the keyboard takes over"); tap(KEY_COMMA, 60); t.check(at("match") and sim().frame > n, "and plays on")
	tap(KEY_ESCAPE, 12); t.check(at("pause"), "Esc pauses"); tap(KEY_UP); tap(KEY_COMMA); t.check(at("pause"), "leaving asks once"); tap(KEY_COMMA, 0); t.check(until(func() -> bool: return at("select"), 60) and app.match_scene == null, "then it leaves for the fighter select"); _end(); return ""

func test_pause_pages(rig: TestRig) -> String:
	if not _begin(rig): return ""
	tap(KEY_J, 20); menu_to("FIGHT"); tap(KEY_J, 0); t.check(until(fighting, 400), "the match begins"); ticks(20); tap(KEY_ESCAPE, 12); var p := app.top(); t.check(p.ITEMS == ["RESUME", "RESTART", "MOVES", "OPTIONS", "CONTROLS", "LEAVE"], "%s" % [p.ITEMS])
	for n: String in ["MOVES", "OPTIONS", "CONTROLS"]:
		while p.ITEMS[p.sel] != n: tap(KEY_S)
		tap(KEY_J, 14); t.check(at(n.to_lower()), "%s opens from the pause, not %s" % [n, app.top_name()]); tap(KEY_ESCAPE, 14); t.check(at("pause") and app.match_scene != null, "and goes back to it")
	app.settings.put("hud_size", 1.5); while p.ITEMS[p.sel] != "OPTIONS": tap(KEY_W)
	tap(KEY_J, 14); tap(KEY_K, 14); t.check(is_equal_approx(app.match_scene.view.hud.user_scale, 1.5), "an option changed in the pause is in the match at once"); while p.ITEMS[p.sel] != "RESTART": tap(KEY_W)
	var old := app.match_scene; sim().fighters[0].percent = 55.0; tap(KEY_J, 5); t.check(at("pause"), "restart asks once"); tap(KEY_J, 0); t.check(until(func() -> bool: return fighting() and app.match_scene != old, 400) and sim().fighters[0].percent == 0.0, "then the same match begins again"); _end(); return ""

func test_mouse_only(rig: TestRig) -> String:
	if not _begin(rig): return ""
	ticks(10); click(Vector2(960, 540)); ticks(20); t.check(at("menu"), "a click starts"); click(Vector2(1500, 500)); t.check(at("menu") and app.top().gone < 0, "a click on nothing does nothing"); click(zone(4)); ticks(20); t.check(at("credits"), "a click opens CREDITS, not %s" % app.top_name()); app.top().wheel(3); ticks(20); t.check(app.top().pos > 300.0, "the wheel turns the page")
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_RIGHT; e.pressed = true; send(e); ticks(20); t.check(at("menu"), "the right button goes back"); click(zone(0)); t.check(until(func() -> bool: return at("select"), 60), "FIGHT"); ticks(12); var s := app.top()
	click(s._add_rect().get_center()); t.check(s.crew.size() == 3, "+ CPU"); click(zone(["row", 1, "level:1", 1])); t.check(s.crew[1].level == 4, "a click on the right arrow raises the level"); click(s._cross(2).get_center()); t.check(s.crew.size() == 2, "the cross removes a CPU")
	click(Vector2(700, 420)); t.check(at("select") and s.go_f < 0 and s.crew.size() == 2, "a click on the fighter does nothing"); click(s.BACK.get_center()); t.check(until(func() -> bool: return at("menu"), 60), "the plate at the upper left goes back"); ticks(12); click(zone(0)); until(func() -> bool: return at("select"), 60); ticks(12); click(zone(["go"])); t.check(until(fighting, 400), "FIGHT!"); _end(); return ""

func test_options_reach_the_match(rig: TestRig) -> String:
	if not _begin(rig): return ""
	tap(KEY_J, 20); menu_to("OPTIONS"); var s := app.top(); for i in 3: tap(KEY_A)
	t.check(is_equal_approx(app.settings.v.music, 0.5) and AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")) < -11.0, "music is half: %.2f" % app.settings.v.music)
	for q: Array in [["effects", KEY_A], ["voice", KEY_A], ["", KEY_E], ["hud_size", KEY_D], ["shake", KEY_A], ["fewer_flashes", KEY_J], ["tags", KEY_J], ["", KEY_E], ["dir_attack", KEY_D], ["tap_jump", KEY_J], ["dead_zone", KEY_D], ["vibration", KEY_J]]:
		if q[0] == "": tap(q[1]); s.sel = -1; continue          # the next sheet, from its top
		tap(KEY_S); t.check(s.rows[s.sel][0] == q[0], "the cursor is on %s, not %s" % [q[0], s.rows[s.sel][0]]); tap(q[1])
	var v := GameSettings.open(FILE).v; t.check(is_equal_approx(v.effects, 0.9) and is_equal_approx(v.voice, 0.9) and is_equal_approx(v.shake, 0.9) and v.fewer_flashes and is_equal_approx(v.hud_size, 1.25) and not v.tags, "all of it is in the file: %s" % v)
	t.check(v.dir_attack == 1 and v.tap_jump and is_equal_approx(v.dead_zone, 0.36) and not v.vibration, "how it plays, too: %s" % v); t.check(DeviceInput.tap_jump and DeviceInput.dir_attack == 1 and is_equal_approx(DeviceInput.dead, 0.36) and not Rumble.on, "and the devices know it")
	s.sel = -1; tap(KEY_D); t.check(s.tab == 0, "left and right change the sheet on the row of tabs"); click(zone(["tab", 1])); t.check(s.tab == 1, "one click on a tab, too"); click(zone(["place", 0, 2])); t.check(is_equal_approx(app.settings.v.hud_size, 1.5), "a click on L sets L"); click(zone(["place", 0, 1]))
	tap(KEY_K, 20); t.check(at("menu"), "back"); menu_to("FIGHT"); tap(KEY_J, 0); until(fighting, 400); var mv := app.match_scene.view
	t.check(mv.fx.reduce_flashes and is_equal_approx(mv.hud.user_scale, 1.25) and not mv.hud.show_tags, "the match uses them"); t.check(mv.audio == app.audio and app.audio.get_parent() == app, "one AudioDirector for the whole session")
	var f := sim().fighters[0]; app.match_scene.controllers[1] = null; sim().fighters[1].pos = Vector2(60, 300); f.pos = Vector2(-40, 0.5); until(func() -> bool: return f.grounded and f.state == "idle", 200); key(KEY_W, true); ticks(9); t.check(not f.grounded, "a push up jumps, because it was switched on: %s" % f.state); key(KEY_W, false); _end(); return ""

func test_attack_plus_direction(rig: TestRig) -> String: # the option, in a real match, by keyboard: what comes out of the same presses
	if not _begin(rig): return ""
	tap(KEY_J, 20); menu_to("FIGHT"); tap(KEY_J, 0); t.check(until(fighting, 400), "a match"); var f := sim().fighters[0]; app.match_scene.controllers[1] = null; sim().fighters[1].pos = Vector2(60, 300)
	var ready := func() -> void:
		for k: int in _down.keys(): key(k, false)
		ticks(70); SimMotion.leave_ground(f); f.set_state("fall"); f.pos = Vector2(-40, 0.5); f.prev_pos = f.pos; f.vel = Vector2.ZERO; f.meter = 0.0; until(func() -> bool: return f.grounded and f.state == "idle", 200)
	var out := {}
	for how: int in 3:
		app.settings.put("dir_attack", how); app.settings.apply(app.audio); out[how] = []
		for q: Array in [["quick side", [KEY_D, KEY_J], 0], ["quick up", [KEY_W, KEY_J], 0], ["down, held", [KEY_S, KEY_J], 12], ["run", [KEY_D, KEY_J], 24], ["alone", [KEY_J], 0], ["heavy key", [KEY_D, KEY_I], 0], ["tilt key", [KEY_SHIFT, KEY_D, KEY_J], 0]]:
			ready.call(); var l: Array = q[1]
			for k: int in l.slice(0, -1): key(k, true)
			ticks(q[2]); key(l[-1], true); ticks(5); out[how].append(String(f.move.get("id", "")))
	ready.call(); t.check(out[0] == ["f_heavy", "u_heavy", "d_tilt", "dash_attack", "jab1", "f_heavy", "f_tilt"], "by feel: %s" % [out[0]])
	t.check(out[1] == ["f_tilt", "u_tilt", "d_tilt", "dash_attack", "jab1", "f_heavy", "f_tilt"], "always a tilt: %s" % [out[1]]); t.check(out[2] == ["f_heavy", "u_heavy", "d_heavy", "dash_attack", "jab1", "f_heavy", "f_tilt"], "always a heavy: %s" % [out[2]])
	# a stick that is only pushed a little: a tilt with every setting
	var glass := Glass.new(); DeviceInput.touch = glass
	for how: int in 3: app.settings.put("dir_attack", how); app.settings.apply(app.audio); glass.f = {}; ready.call(); glass.f = {"stick": Vector2(0.45, 0)}; ticks(6); glass.f = {"stick": Vector2(0.45, 0), "attack": true}; ticks(5); t.check(f.move.get("id", "") == "f_tilt", "setting %d: a light push is a tilt, not %s" % [how, f.move.get("id", "")])
	glass.f = {}; DeviceInput.touch = null
	# the ultimate is still both buttons, with a direction held
	for how: int in 3: app.settings.put("dir_attack", how); app.settings.apply(app.audio); ready.call(); f.meter = sim().rules.meter_max; key(KEY_W, true); ticks(12); key(KEY_J, true); key(KEY_K, true); ticks(3); t.check(f.move.get("id", "") == "ultimate", "setting %d: both buttons are the ultimate, not %s" % [how, f.move.get("id", "")]); until(func() -> bool: return f.move.is_empty(), 400)
	_end(); return ""

func test_one_keyboard(rig: TestRig) -> String: # the layout for one person: left hand moves, right hand acts
	var m := DeviceInput.default_map("solo"); rig.check(m.left == [KEY_A] and m.up == [KEY_W] and m.attack == [KEY_J] and m.special == [KEY_K] and m.shield == [KEY_L], "W A S D and J K L: %s" % m); var seen := {}
	for a: String in m: for c: int in m[a]: rig.check(not seen.has(c), "%s is on %s and %s" % [c, seen.get(c), a]); seen[c] = a
	if not _begin(rig): return ""
	tap(KEY_J, 20); menu_to("FIGHT"); tap(KEY_J, 0); t.check(until(fighting, 400), "a match"); var f := sim().fighters[0]; app.match_scene.controllers[1] = null; sim().fighters[1].pos = Vector2(60, 300); t.check(app.match_scene.controllers[0].device == "solo", "played with the whole keyboard")
	var ready := func() -> void: f.pos = Vector2(-40, 0.5); f.vel = Vector2.ZERO; until(func() -> bool: return f.grounded and f.state == "idle", 200)
	ready.call(); key(KEY_SHIFT, true); key(KEY_D, true); ticks(10); t.check(f.state == "walk", "the walk key walks: %s" % f.state); key(KEY_J, true); ticks(3); t.check(f.move.get("id", "") == "f_tilt", "and makes an attack a tilt: %s" % f.move.get("id", "")); for k: int in [KEY_J, KEY_D, KEY_SHIFT]: key(k, false)
	ticks(50); ready.call(); key(KEY_D, true); key(KEY_I, true); ticks(4); t.check(String(f.move.get("id", "")) == "f_heavy", "I with a direction is a heavy attack: %s" % f.move.get("id", "")); key(KEY_D, false); key(KEY_I, false); _end(); return ""

func test_three_taps_by_finger(rig: TestRig) -> String:
	if not _begin(rig): return ""
	var glass := Glass.new(); DeviceInput.touch = glass; ticks(10); finger(Vector2(960, 540), 12); t.check(at("menu") and app.dev == "touch", "one: the title, and the prompts are for a finger now"); finger(zone(0), 0); t.check(until(func() -> bool: return at("select"), 60), "two: FIGHT"); ticks(12); var s := app.top()
	t.check(s.crew[0].dev == "touch", "the finger is player 1: %s" % s.crew[0].dev); finger(Vector2(700, 420)); t.check(s.go_f < 0, "a tap on the fighter does nothing"); finger(zone(["go"]), 0); t.check(until(fighting, 400), "three: the fight begins"); t.check(app.icon("ok")[0].touch == "tap" and app.icon("back")[0].touch == "back", "finger signs instead of letters")
	var f := sim().fighters[0]; app.match_scene.controllers[1] = null; sim().fighters[1].pos = Vector2(60, 300); f.pos = Vector2(-40, 0.5); until(func() -> bool: return f.grounded and f.state == "idle", 200); var x := f.pos.x; glass.f = {"stick": Vector2(1, 0)}; ticks(14); t.check(f.pos.x > x + 3.0, "the stick on the glass moves player 1: %.1f" % (f.pos.x - x)); glass.f = {}; ticks(30)
	f.percent = 30.0; Rumble.last = []; Rumble.event(app.top()._hand(app.match_scene.controllers[0]), {"type": "hit", "attacker": 1, "victim": 0, "level": 2}, 0); t.check(Rumble.last == ["touch", 110], "a hit is felt in the phone: %s" % [Rumble.last])
	app.touch_act("start"); ticks(14); t.check(at("pause"), "the page can pause: %s" % app.top_name()); finger(app.top().BACK.get_center(), 5); t.check(at("match"), "back is at the same place and plays on"); app.touch_act("start"); ticks(14); finger(zone(5), 5); t.check(at("pause"), "LEAVE asks once"); finger(zone(5), 0); t.check(until(func() -> bool: return at("select"), 60), "then it leaves")
	ticks(12); finger(app.top().BACK.get_center(), 0); t.check(until(func() -> bool: return at("menu"), 60), "back to the menu"); ticks(2); finger(zone(0), 3); t.check(app.top().gone < 0, "the second tap of a double tap does not count on the new screen"); _end(); return ""

## Every place on every screen is large enough for a thumb, and has air around it: 44 and 8 points on a phone 390 points high.
func _thumbs(name_: String) -> void:
	var s := app.top(); var l := []
	if s.has_back(): l.append([s.BACK, "back"])
	for z: Array in s.zones:
		if z[0] is Rect2 and str(z[1]) != "page": l.append(z)
	for i in l.size():
		var a: Rect2 = l[i][0]; t.check(a.size.x >= 122.0 and (a.size.y >= 122.0 or str(l[i][1]).contains("gauge")), "%s: %s is %.0f x %.0f" % [name_, l[i][1], a.size.x, a.size.y]); t.check(a.position.x >= 0.0 and a.position.y >= 0.0 and a.end.x <= 1920.0 and a.end.y <= 1080.0, "%s: %s is not in the picture: %s" % [name_, l[i][1], a])
		for k in range(i + 1, l.size()): var b: Rect2 = l[k][0]; var gap := maxf(maxf(b.position.x - a.end.x, a.position.x - b.end.x), maxf(b.position.y - a.end.y, a.position.y - b.end.y)); t.check(gap >= 21.5, "%s: %s and %s are only %.0f apart" % [name_, l[i][1], l[k][1], gap])
	_seen += l.size()
var _seen := 0
func test_thumb_sizes(rig: TestRig) -> String:
	if not _begin(rig): return ""
	_seen = 0; DeviceInput.touch = Glass.new(); ticks(10); finger(Vector2(960, 540), 20); _thumbs("menu"); app.top().ask = 0; app.top()._ask_zones(); _thumbs("quit?"); app.top().ask = -1; app.top()._zones()
	for n: String in ["options", "controls", "moves", "credits"]:
		app.push(n, {}); ticks(12); var tabs: Array = app.top().get("TABS") if n == "options" else (app.top().tabs if n in ["controls", "moves"] else [""])
		for i in tabs.size():
			if tabs.size() > 1: app.top()._tab_to(i)
			_thumbs("%s %s" % [n, tabs[i]])
		app.pop(); ticks(12)
	for fighters_: int in [1, 4, 9]:
		Roster.pretend(fighters_); load("res://src/ui/screens/select_screen.gd").kept = []; app.go("select", {"dev": "touch"}, false); ticks(12); _thumbs("select, %d fighters" % fighters_)
		for i in 2: app.top().add_cpu(); _thumbs("select, %d fighters, %d places" % [fighters_, i + 3])
		app.go("select", {"dev": "touch", "training": true}, false); ticks(12); _thumbs("training, %d fighters" % fighters_)
	var s := app.top(); s.training = false; s.crew = []; s.join("pad0"); s.join("pad1"); s.join("pad2"); s.join("pad3"); _thumbs("select, four people"); Roster.pretend(0); load("res://src/ui/screens/select_screen.gd").kept = []
	app.go("select", {"dev": "touch", "training": true}, false); ticks(12); app.stand_in = Bench.new(); finger(zone(["go"]), 0); until(fighting, 400); app.pause(0); ticks(12); _thumbs("pause in training"); app.stand_in = null; app.top()._do(); ticks(3)
	app.go("results", {"winner": 0, "rows": [{"index": 0, "id": "skip", "palette": 0, "cpu": 0, "stats": {"kos": 1, "falls": 0, "dealt": 9.0, "taken": 0.0}, "stocks": 1, "ko_frame": 0, "percent": 0.0}], "time": 60}, false); ticks(12); _thumbs("results"); _end(); return "%d places" % _seen

class Bench extends RefCounted: # stands in for the practice mode of the simulation
	var said := []; var fill_meter := false; var last := {"damage": 9.0, "first_hit": 6, "total": 25, "advantage": 4}
	func set_dummy(i: int, k: String) -> void: said.append(["dummy", i, k])
	func set_percent(i: int, v: float, m: String) -> void: said.append(["percent", i, v, m])
	func frame_data(_i: int) -> Dictionary: return {}
func test_training(rig: TestRig) -> String:
	if not _begin(rig): return ""
	tap(KEY_J, 20); menu_to("TRAINING"); var s := app.top(); t.check(s.training and s.crew.size() == 2 and not s.column(), "one person and one dummy, nobody else can join"); while s.crew[0].row != "dummy": tap(KEY_S)
	tap(KEY_D); t.check(app.settings.v.dummy == 1, "the dummy shields"); while s.crew[0].row != "ready": tap(KEY_W)
	tap(KEY_J, 0); t.check(until(fighting, 300), "it begins"); t.check(app.in_training() and sim().endless and not sim().timed and app.last_match.cfg.has("practice") and app.last_match.cfg.fighters[1].dummy == "shield", "nobody runs out of lives or time"); var f := sim().fighters; var own: bool = sim().get("practice") != null
	until(func() -> bool: return f[1].grounded, 60); ticks(30); t.check(f[1].state.contains("shield"), "it does shield: %s" % f[1].state)
	for q: Array in [["jump", 2, func() -> bool: return not f[1].grounded], ["attack", 3, func() -> bool: return not f[1].move.is_empty()], ["stand", 0, func() -> bool: return f[1].state == "idle"]]: app.settings.put("dummy", q[1]); app.refresh_match(); t.check(until(q[2], 200), "it does %s: %s" % [q[0], f[1].state])
	ticks(100); t.check(f[1].state == "idle" and f[1].move.is_empty(), "and stands still when it is told to: %s" % f[1].state); f[1].pos = Vector2(0, -900); f[1].prev_pos = f[1].pos; SimMotion.leave_ground(f[1]); ticks(200); t.check(fighting() and sim().phase == "fight", "a fall does not end the training")
	# the bench in the pause
	var b := Bench.new(); app.stand_in = b; tap(KEY_ESCAPE, 12); var p := app.top(); t.check(p.rows_.size() == 5, "five things to set"); tap(KEY_D); t.check(p.col == 1, "right leads to the bench"); tap(KEY_S); tap(KEY_D); t.check(app.settings.v.dummy_damage == 1 and b.said.has(["percent", 1, 0.0, "back"]), "damage goes back: %s" % [b.said]); click(zone([2, 2])); t.check(b.said.has(["percent", 1, 100.0, "back"]), "from 100: %s" % [b.said]); click(zone([3, 1])); click(zone([4, 1])); t.check(app.settings.v.frame_numbers and b.fill_meter, "frame numbers and a full meter")
	tap(KEY_ESCAPE, 40); t.check(at("match") and app.top().facts.visible, "the frame numbers are shown"); t.check(app.top()._numbers()[3][1] == "+4", "with the frames ahead: %s" % [app.top()._numbers()]); app.stand_in = null
	if not own: tap(KEY_ESCAPE, 12); t.check(app.top().rows_.size() == 1, "without practice in the simulation only what works is offered"); tap(KEY_ESCAPE, 30)
	var old := app.match_scene; tap(KEY_ESCAPE, 12); click(zone(1)); t.check(until(func() -> bool: return fighting() and app.match_scene != old, 300), "restart in two presses"); tap(KEY_ESCAPE, 12); click(zone(5)); t.check(until(func() -> bool: return at("menu"), 60) and app.match_scene == null, "leave in two presses"); _end(); return "practice in the simulation: %s" % own

func test_moves_page(rig: TestRig) -> String: # data for every fighter: names, a line, how to press it, an animation that exists
	var page_: UiScreen = load("res://src/ui/screens/moves_screen.gd").new(); var cell: Rect2 = page_._cell(0); page_.free(); var n := 0; var words := ["attack", "special", "jump", "shield", "grab", "+", "THEN"]
	for f: Dictionary in Roster.fighters():
		var rows := MoveGuide.rows(f.id); var moves: Dictionary = FighterData.get_for(f.id).moves; var lib := AnimLibrary.get_for(f.id); n += rows.size(); rig.check(MoveGuide.select_pose(f.id).is_empty() or lib.poses.has(MoveGuide.select_pose(f.id).base), "%s: the pose of the fighter select" % f.id)
		for r: Dictionary in rows:
			var tw: float = UiKit.body_font().get_string_size(r.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x; rig.check(tw <= cell.size.x - 44.0, "%s %s: the line is %.0f wide, %.0f fit: %s" % [f.id, r.slot, tw, cell.size.x - 44.0, r.text])
			rig.check(String(r.name) != "" and String(r.text) != "" and String(r.text).length() <= 40 and not r.how.is_empty(), "%s %s: a name, a short line and how to press it: %s" % [f.id, r.slot, r]); rig.check(lib.has(r.anim), "%s %s: no animation %s" % [f.id, r.slot, r.anim]); rig.check(r.tab in MoveGuide.tabs(), "%s: tab %s" % [r.slot, r.tab])
			for w: String in r.how: rig.check(w in words or MoveGuide.DIRS.has(w) or w == w.to_upper() or (w.split(":")[0] in ["tilt", "heavy"] and MoveGuide.DIRS.has(w.split(":")[1])), "%s: what is %s?" % [r.slot, w])
		for tab: String in MoveGuide.tabs(): var k := MoveGuide.of_tab(f.id, tab).size(); rig.check(k >= 1 and k <= 10, "%s: %d moves on the page %s, ten fit" % [f.id, k, tab])
		for m: String in moves: rig.check(m in ["jab2", "jab3", "getup_attack", "ledge_attack"] or m.ends_with("_land") or rows.any(func(r: Dictionary) -> bool: return r.slot == m or r.move == m), "%s: %s is not explained" % [f.id, m])
	# the same move on every device, and with every setting
	rig.check(MoveGuide.resolve(["heavy:side"], "touch") == [["swipe", Vector2(1, 0)]], "touch: %s" % [MoveGuide.resolve(["heavy:side"], "touch")]); rig.check(MoveGuide.resolve(["tilt:up"], "solo") == [["btn", "soft"], ["dir", Vector2(0, -1), 1.0], ["btn", "attack"]], "keyboard: %s" % [MoveGuide.resolve(["tilt:up"], "solo")]); rig.check(MoveGuide.resolve(["heavy:down"], "pad0")[1] == ["right", Vector2(0, 1)], "gamepad: the right stick"); rig.check(MoveGuide.resolve(["tilt:side"], "solo", 1) == [["dir", Vector2(1, 0), 1.0], ["btn", "attack"]], "attack plus direction = tilt")
	var no: Array = MoveGuide.numbers("skip", "f_tilt"); var tilt: Dictionary = FighterData.get_for("skip").moves.f_tilt; rig.check(no[0] == int(tilt.hitboxes[0].frames[0]) and no[1] == int(tilt.total) and is_equal_approx(no[2], tilt.hitboxes[0].damage), "the numbers are those of moves.json: %s" % [no])
	if not _begin(rig): return ""
	tap(KEY_J, 20); menu_to("FIGHT"); while app.top().crew[0].row != "moves": tap(KEY_S)
	tap(KEY_J, 14); t.check(at("moves"), "from the fighter select"); var s := app.top(); tap(KEY_E); t.check(s.tab == 1 and s._row().slot == "jab1", "the next page"); tap(KEY_S); t.check(s._row().slot == "dash_attack" and s.demo.actors[0].anim == "dash_attack", "the fighter shows the move: %s" % s.demo.actors[0].anim); click(zone(["tab", 3])); t.check(s.tab == 3, "one click on a tab"); click(zone(["row", 2])); t.check(s.sel == 2, "and on a move"); tap(KEY_ESCAPE, 14); t.check(at("select"), "and back"); _end(); return "%d moves" % n

func test_credits_and_roster(rig: TestRig) -> String:
	var c: GDScript = load("res://src/ui/screens/credits_screen.gd"); c.build(); var all := "\n".join(c._lines.map(func(l: Array) -> String: return l[1]))
	rig.check(all.contains("Made for its owner with the help of AI tools"), "our own line"); rig.check(all.contains("SIL OPEN FONT LICENSE") and all.contains("Inter Project Authors"), "the licence of Inter"); rig.check(all.contains("Godot Engine contributors"), "the licence of the engine")
	for p: Dictionary in Engine.get_copyright_info(): rig.check(all.contains(p.name), "part %s is missing" % p.name)
	for k: String in Engine.get_license_info(): rig.check(c._lines.any(func(l: Array) -> bool: return l[0] == "part" and l[1] == k), "licence %s is missing" % k)
	var ids := Roster.fighters().map(func(f: Dictionary) -> String: return f.id); rig.check("skip" in ids and ids.all(func(i: String) -> bool: return FileAccess.file_exists("res://data/fighters/%s/model.bin" % i)), "fighters come from the folders: %s" % [ids]); rig.check("open_palm" in Roster.stages(), "stages: %s" % [Roster.stages()]); return "%d lines of credits" % c._lines.size()

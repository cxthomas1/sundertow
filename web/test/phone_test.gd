extends SceneTree
## What the game does for a phone, without a browser:
##   godot --headless --path game -s $PWD/web/test/phone_test.gd [-- part of a name]
## The sums of the touch controls on the page: node web/test/pad.test.js

class Page extends RefCounted: # stands for web/shell.js
	var onpad: Variant; var onpress: Variant; var touch := true; var first_size := 0; var ready := 0; var ways := {"sound": "sample", "figures": "live"}; var room := "{}"; var said := []; var step := -1; var open := ""; var edited := 0; var standard := 0
	func pad(j: String) -> void: said.append(JSON.parse_string(j))
	func screen(n: String) -> void: open = n
	func keep_size(s: int) -> void: step = s
	func stats(_s: String) -> void: pass
	func edit() -> void: edited += 1
	func reset_pad() -> void: standard += 1

var fails: Array[String] = []
func check(ok: bool, m: String) -> void: if not ok: fails.append(m)
func same(a: Variant, b: Variant, m: String) -> void: check(a == b, "%s: got %s, want %s" % [m, a, b])

func _initialize() -> void:
	await process_frame
	var bad := 0; var n := 0; var only := OS.get_cmdline_user_args()
	for m in get_script().get_script_method_list():
		var s: String = m.name
		if not s.begins_with("test_") or (not only.is_empty() and not s.contains(only[0])): continue
		fails = []; n += 1; await call(s); ScreenRoom.reset(); ScreenRoom.places = {}; CameraRig.fighter_size = 0.0; DeviceInput.touch = null; DeviceInput.dead = DeviceInput.DEAD; DeviceInput.touch_swipe = true
		print("pass  " if fails.is_empty() else "FAIL  ", s.substr(5)); bad += int(not fails.is_empty())
		for f in fails: print("      ", f)
	print("%d passed, %d failed" % [n - bad, bad]); quit(1 if bad > 0 else 0)

func link(app: Object = null) -> Node: var l: Node = load("res://src/app/web_link.gd").new(); l.page = Page.new(); l.app = app; return l
## A match with one Skip whose controls are the thumbs. each: function(tick) -> void calls l._pad
func thumbs(l: Node, ticks: int, each: Callable, o := {}) -> TestRig:
	var t := TestRig.new(); t.start(["skip"], o); t.put(0, 0.0, 0.0, 1); if o.has("meter"): t.f().meter = o.meter
	for i in ticks: each.call(i); var f := InputFrame.new(); l.merge(f); t.inputs[0] = f; t.run(1)
	return t

func test_flick_is_a_dash() -> void:
	for d: float in [1.0, -1.0]: # the thumb is away again after one report: shorter than a tick of the match
		var l := link(); var t := thumbs(l, 12, func(i: int) -> void: if i == 3: l._pad([d, 0.0, 0, true]); l._pad([0.0, 0.0, 0, false]))
		same(t.events("dash").size(), 1, "one dash, side %d" % d); check(t.f().pos.x * d > 2.0, "he moves: %.1f" % t.f().pos.x); l.free()
func test_flick_out_of_a_walk_is_a_dash() -> void:
	var l := link(); var t := thumbs(l, 40, func(i: int) -> void: if i == 1: l._pad([0.5, 0.0, 0, false]) elif i == 20: l._pad([1.0, 0.0, 0, true]))
	same(t.events("dash").filter(func(e: Dictionary) -> bool: return e.frame > 15 and e.frame < 26).size(), 1, "dash at the flick, all: %s" % str(t.events("dash").map(func(e: Dictionary) -> int: return e.frame))); l.free()
func test_calm_push_walks() -> void:
	var l := link(); var t := thumbs(l, 30, func(i: int) -> void: l._pad([minf(0.6, i * 0.05), 0.0, 0, false]))
	same(t.events("dash").size(), 0, "no dash"); same(t.f().state, "walk", "walks"); l.free()
func test_flick_with_attack_is_a_heavy() -> void:
	for late in [0, 1, 2]: # the attack comes with the flick or up to two ticks later
		var l := link(); var t := thumbs(l, 14, func(i: int) -> void: if i == 3: l._pad([1.0, 0.0, 0, true]) if late > 0 else l._pad([1.0, 0.0, 1, true]) elif i == 3 + late: l._pad([1.0, 0.0, 1, false]))
		same(t.f().move.get("id"), "f_heavy", "attack %d ticks after the flick" % late); l.free()
func test_heavy_button() -> void:
	for q: Array in [[0.0, 0.0, "f_heavy"], [0.0, 1.0, "u_heavy"], [0.0, -1.0, "d_heavy"]]:
		var l := link(); var t := thumbs(l, 8, func(i: int) -> void: if i == 2: l._pad([q[0], q[1], 2, false])); same(t.f().move.get("id"), q[2], "HEAVY with the stick %s" % str(q.slice(0, 2))); l.free()
## One finger on ATTACK: tap, swipe, long press. bits: 1 attack, 128 not decided yet, 2 + 256 a heavy of this finger
func test_finger_on_attack() -> void:
	for q: Array in [[1.0, 0.0, "f_heavy", 1], [-1.0, 0.0, "f_heavy", -1], [0.0, 1.0, "u_heavy", 1], [0.0, -1.0, "d_heavy", 1]]: # the stick goes the other way: the swipe counts
		var l := link(); var t := thumbs(l, 12, func(i: int) -> void:
			if i == 2: l._pad([-q[0], 0.0, 1 | 128, false, 0, 0])
			elif i == 5: l._pad([-q[0], 0.0, 2 | 256, false, q[0], q[1]])
			elif i == 7: l._pad([0.0, 0.0, 0, false, 0, 0]))
		same([t.f().move.get("id"), t.f().facing], [q[2], q[3]], "swipe %s" % str(q.slice(0, 2))); l.free()
	for q: Array in [[0.0, 0.0, "f_heavy", 1], [-0.9, 0.2, "f_heavy", -1], [0.1, 0.8, "u_heavy", 1]]:
		var l := link(); var t := thumbs(l, 40, func(i: int) -> void:
			if i == 2: l._pad([q[0], q[1], 1 | 128, false, 0, 0])
			elif i == 15: l._pad([q[0], q[1], 2 | 256, false, 0, 0]))
		same([t.f().move.get("id"), t.f().facing, t.f().holding], [q[2], q[3], true], "long press with the stick at %s" % str(q.slice(0, 2))); t.inputs[0] = InputFrame.new(); t.run(2); check(not t.f().holding, "lifted: goes off"); l.free()
	var l := link(); var t := thumbs(l, 9, func(i: int) -> void: if i == 2: l._pad([0.0, 0.0, 129, false, 0, 0]); l._pad([0.0, 0.0, 258, false, 0, 1]); l._pad([0.0, 0.0, 0, false, 0, 0])); same(t.f().move.get("id"), "u_heavy", "a whole swipe between two ticks"); l.free()
	l = link(); t = thumbs(l, 9, func(i: int) -> void: if i == 2: l._pad([0.0, 0.0, 129, false, 0, 0]); l._pad([0.0, 0.0, 0, false, 0, 0])); same([t.f().move.get("id"), t.f().move_frame], ["jab1", 7], "a whole tap between two ticks: at once, waits for nothing"); l.free()
func test_a_swipe_after_a_hit_is_not_lost() -> void:
	var l := link(); var t := TestRig.new(); t.start(["skip", "skip"]); t.put(0, 0.0, 0.0, 1); t.put(1, 9.0, 0.0, -1); var a := Stage.new(); a.match_scene = {"sim": t.sim}; l.app = a; l._me = 0
	for i in 40:
		if i == 1: l._pad([0.0, 0.0, 129, false, 0, 0])
		elif i == 5: l._pad([0.0, 0.0, 1, false, 0, 0])
		elif i == 7: l._pad([0.0, 0.0, 258, false, 1, 0])
		elif i == 9: l._pad([0.0, 0.0, 0, false, 0, 0])
		var f := InputFrame.new(); l.merge(f); t.inputs[0] = f; t.run(1)
	same(t.events("move").map(func(e: Dictionary) -> String: return e.id), ["jab1", "f_heavy"], "the jab hits, the heavy follows it"); check(not t.f().holding, "and is not held"); l.app = null; a.free(); l.free()
class Stage extends Node: # stands for App
	var match_scene: Variant = null
	func top_name() -> String: return "match"
func test_option_heavy() -> void:
	var a := _app(); var l := link(a); DeviceInput.touch = l; l._tell(); same(l.page.said[-1].swipe, true, "standard: a swipe"); same(MoveGuide.resolve(["heavy:up"], "touch"), [["swipe", Vector2(0, -1)]], "the moves page shows it"); same(MoveGuide.resolve(["AIR", "back", "attack"], "touch"), [["word", "IN AIR"], ["swipe", Vector2(-1, 0)]], "also in the air"); check(not UiParts.touch_places().has("heavy"), "no button")
	a.settings.put("touch_heavy", 1); a.settings.apply(a.audio); l._tell(); same(l.page.said[-1].swipe, false, "the page hears it"); same(MoveGuide.resolve(["heavy:up"], "touch"), [["dir", Vector2(0, -1), 1.0], ["btn", "heavy"]], "stick and button"); check(UiParts.touch_places().has("heavy") and UiParts.touch_places().attack[0] == 148, "its button is back, the others at their old places"); DeviceInput.touch_swipe = true; l.free(); _close(a)
func test_sound_mixed_by_the_engine() -> void: # the page says so after the app has made its director
	for on: bool in [true, false]:
		AudioDirector.mixed = false; var d := AudioDirector.new(); AudioDirector.mixed = on; root.add_child(d); var n := 0
		for v in d._voices: n += int(v.player.playback_type == AudioServer.PLAYBACK_TYPE_STREAM)
		for q in d._ui: n += int(q.playback_type == AudioServer.PLAYBACK_TYPE_STREAM)
		same(n, d._voices.size() + d._ui.size() if on else 0, "players that are mixed by the engine"); AudioDirector.mixed = false; d.free()
func test_figures_stand_still() -> void:
	Showcase.stills = true; var s := Showcase.new(); root.add_child(s); s.setup(Rect2(0, 0, 400, 400)); var a := s.add("skip", 0); s.tick(); same(s.vp.render_target_update_mode, SubViewport.UPDATE_ALWAYS, "new: drawn")
	for i in 20: s.tick()
	same(s.vp.render_target_update_mode, SubViewport.UPDATE_ALWAYS, "many ticks without a drawn picture: still waiting for it"); s._until = Engine.get_frames_drawn(); s.tick(); var f := a.f; s.tick(); same([s.vp.render_target_update_mode, a.f], [SubViewport.UPDATE_DISABLED, f], "then it rests")
	a.facing = -1; s.tick(); same(s.vp.render_target_update_mode, SubViewport.UPDATE_ALWAYS, "a change: drawn again"); Showcase.stills = false; s.tick(); s.free()
func test_short_taps_are_not_lost() -> void:
	var l := link(); var t := thumbs(l, 8, func(i: int) -> void: if i == 2: l._pad([0.0, 0.0, 8, false]); l._pad([0.0, 0.0, 0, false])); check(not t.f().grounded, "a tap on JUMP between two ticks jumps"); l.free()
func test_two_thumbs() -> void:
	var l := link(); var t := thumbs(l, 30, func(i: int) -> void: l._pad([1.0, 0.0, 8 if i > 14 and i < 20 else 0, i == 2])); check(not t.f().grounded and t.f().pos.x > 15.0, "runs and jumps: %s" % str(t.f().pos)); l.free()
func test_ultimate_button() -> void:
	var l := link(); var t := thumbs(l, 10, func(i: int) -> void: if i == 3: l._pad([0.0, 0.0, 64, false]); l._pad([0.0, 0.0, 0, false]), {"meter": 100.0})
	check(not t.sim.cinema.is_empty() or String(t.f().move.get("id", "")).contains("ultimate"), "one button starts it: %s" % str(t.f().move.get("id"))); l.free()

func test_picture_size() -> void:
	var p := PictureSize.new(); for i in 5: check(not p.feed(60.0), "fast: nothing changes")
	check(not p.feed(30.0) and not p.feed(30.0) and p.feed(30.0) and p.step == 1, "three slow seconds: one step"); for i in 5: p.feed(58.0)
	check(p.step == 1 and not p.settled, "it helped: stays"); for i in 9: p.feed(40.0 + i * 2.0)
	p = PictureSize.new(); for i in 3: p.feed(30.0)
	var back := false; for i in 4: back = p.feed(30.0) or back
	check(back and p.step == 0 and p.settled, "a phone that shows only 30: back to the full size and no more tries"); for i in 9: check(not p.feed(20.0), "settled")
	p = PictureSize.new(3); for i in 9: p.feed(10.0)
	same(p.step, 3, "never below the last step"); p = PictureSize.new(); for i in 30: p.feed(30.0 if i % 3 == 0 else 60.0)
	same(p.step, 0, "single slow seconds do not count")

func test_room() -> void:
	ScreenRoom.take({"safe": [0.1, 0.0, 0.02, 0.05], "thumbs": [0.2, 0.75]}); var n := Node.new(); var h := ScreenRoom.hud(n); check(h.position.x >= 1920 * 0.2 - 0.1 and h.end.x <= 1920 * 0.75 + 0.1 and h.end.y < 1080.0 and h.end.y > 1030.0, "HUD between the thumbs, above the home line: %s" % str(h)); same(ScreenRoom.touched(), true, "thumbs")
	var was := ScreenRoom.stamp; ScreenRoom.take({"safe": [9.0, -1.0, 0.0, 0.0], "thumbs": [0.9, 0.1]}); check(ScreenRoom.stamp > was and ScreenRoom.safe(n).position.x <= 1920 * 0.2 + 0.1, "nonsense from outside does no harm"); same(ScreenRoom.hud(n).size.x > 500.0, true, "there is always room"); n.free()

## HUD blocks stay between the thumbs and in the window, for 1 to 4 players and every phone
func test_hud_between_the_thumbs() -> void:
	for wh: Vector2i in [Vector2i(844, 390), Vector2i(932, 430), Vector2i(667, 375), Vector2i(844, 342), Vector2i(1180, 820)]:
		for n in [1, 2, 4]:
			var vp := SubViewport.new(); vp.size = wh; var k := minf(wh.x / 1920.0, wh.y / 1080.0); vp.size_2d_override = Vector2i((Vector2(wh) / k).round()); vp.size_2d_override_stretch = true; root.add_child(vp)
			ScreenRoom.take({"safe": [0.05, 0.0, 0.02, 0.05], "thumbs": [0.24, 0.74]}); var fs := []; var no := []; for i in n: fs.append({"id": "skip", "palette": i, "team": i}); no.append(null)
			var ms := MatchScene.new(); ms.auto_step = false; vp.add_child(ms); ms.start({"seed": 1, "stage": "open_palm", "stocks": 3, "time_sec": 60, "ready": 2, "fighters": fs}, no, null); for i in 20: ms.step()
			var s := ScreenRoom.size(ms); var h: Hud = ms.view.hud; for b in h.blocks: check(b.position.x > s.x * 0.24 and b.position.x + (HudBlock.WIDTH - 40.0) * b.scale.x < s.x * 0.74 and b.position.y < s.y, "%s, %d players: block from %.0f to %.0f of %.0f" % [wh, n, b.position.x, b.position.x + 552.0 * b.scale.x, s.x])
			check(absf(h.timer.position.x - s.x * 0.5) < 1.0, "the clock stands in the middle"); vp.queue_free(); await process_frame

# ---------- the program with a pretended page
func _app(quick := true) -> App:
	App.settings_path = "user://phone_test.json"; if FileAccess.file_exists(App.settings_path): DirAccess.remove_absolute(ProjectSettings.globalize_path(App.settings_path))
	var a := App.new(); a.auto = false; a.quick = quick; root.add_child(a); _until(a, "title", 200); return a
func _until(a: App, s: String, most := 400) -> bool:
	for i in most:
		if a.top_name() == s and not a.blades.visible: return true
		a.tick()
	return false
func _close(a: App) -> void: root.remove_child(a); a.free(); App.settings_path = GameSettings.PATH

func test_away_pauses_and_back_goes_back() -> void:
	var a := _app(); var l := link(a); DeviceInput.touch = l; check(a.top_name() == "title", "title: " + a.top_name()); l._press(["away"]); a.tick(); same(a.top_name(), "title", "away at the title changes nothing")
	a.touch_act("ok"); check(_until(a, "menu"), "menu"); l._press(["back"]); check(_until(a, "title"), "the back gesture goes back one screen: " + a.top_name())
	a.go("match", _setup()); check(_until(a, "match"), "match: " + a.top_name()); for i in 30: a.tick()
	l._press(["away"]); a.tick(); same(a.top_name(), "pause", "a call pauses the match"); var fr: int = a.match_scene.sim.frame; for i in 30: a.tick()
	same(a.match_scene.sim.frame, fr, "and it stands still"); l._press(["away"]); a.tick(); same(a.top_name(), "pause", "twice does no harm"); l._press(["back"]); for i in 20: a.tick()
	same(a.top_name(), "match", "the back gesture closes the pause"); l._press(["back"]); a.tick(); same(a.top_name(), "pause", "and in a match it opens it"); l.free(); _close(a)
func _setup() -> Dictionary: return {"training": false, "crew": [{"id": "skip", "dev": "touch", "level": 0, "palette": 0, "team": 0}, {"id": "skip", "dev": "", "level": 3, "palette": 1, "team": 1}], "cfg": {"seed": 1, "stage": Roster.stages()[0], "stocks": 3, "time_sec": 60, "launch_rate": 1.0, "fighters": [{"id": "skip", "palette": 0, "team": 0}, {"id": "skip", "palette": 1, "team": 1, "cpu_level": 3}]}}

func test_what_the_game_tells_the_page() -> void:
	var a := _app(); var l := link(a); DeviceInput.touch = l; DeviceInput.dead = 0.36; l._tell(); l._tell(); same(l.page.said.size(), 1, "only once when nothing changes"); check(absf(float(l.page.said[0].dead) - 0.36) < 0.001, "the dead zone of the option")
	a.go("match", _setup()); _until(a, "match"); for i in 200: a.tick()
	l._tell(); var d: Dictionary = l.page.said[-1]; same(d.ultimate, false, "no full meter"); a.match_scene.sim.fighters[0].meter = 100.0; l._tell(); same(l.page.said[-1].ultimate, true, "full meter: the button comes"); l.free(); _close(a)

func test_controls_page_moves_the_buttons() -> void:
	var a := _app(); var l := link(a); var real := root.get_node_or_null("WebLink"); if real != null: real.name = "Other"
	l.name = "WebLink"; root.add_child(l); l.page = Page.new(); l.app = a; DeviceInput.touch = l; a.dev = "touch"; a.touch_act("ok"); _until(a, "menu"); a.go("controls"); check(_until(a, "controls"), "controls: " + a.top_name()); var s: Object = a.top(); same(s.device(), "touch", "the first page is TOUCH"); same(s.cells(), 2, "two plates")
	s.sel = 0; s._do(); s.sel = 1; s._do(); same([l.page.edited, l.page.standard], [1, 1], "MOVE THE BUTTONS and STANDARD PLACES reach the page"); root.remove_child(l); l.free(); if real != null: real.name = "WebLink"
	_close(a)

## The title is there first; the match waits behind the shut plates until everything is made; nothing is made while a finger is busy
func test_ready_behind_the_title() -> void:
	var a := _app(false); same(a.top_name(), "title", "title"); check(a.warm != null and a.warm.at < 3, "nothing was made before the title: %d" % (a.warm.at if a.warm != null else -1)); a.touch_act("ok"); var at: int = a.warm.at; a._prepare(); same(a.warm.at, at, "not right after a press")
	_until(a, "menu"); a.go("match", _setup()); var held := 0
	for i in 900:
		a.tick()
		if a.blades.part >= 0.0: held += 1
		if a.top_name() == "match" and not a.blades.visible: break
	same(a.top_name(), "match", "the match begins"); check(held > 5, "the plates waited (%d ticks)" % held); check(a.warm == null and a.blades.part < 0.0, "all done"); _close(a)

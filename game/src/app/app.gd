class_name App
extends Node
## The whole program: loading, title, menus, fighter select, match, results. Owns the only AudioDirector, the settings and the way from screen to screen.
## Everything runs in tick(), 60 times a second. Tests set auto = false and call tick() and _input() themselves.

signal changed(screen: String)

static var settings_path := GameSettings.PATH
var auto := true                         # tick by itself
var quick := false                       # tests: nothing is made ready ahead for the first match
var warm: Warmup = null                  # makes the first match ready behind title and menus. null = all done
var _held := false                       # the plates are shut and the match waits for it
var _touched := 0                        # when something was last pressed
var settings: GameSettings; var input: MenuInput
var audio := AudioDirector.new()
var ui := CanvasLayer.new(); var under := Node2D.new(); var hero := Showcase.new(); var over := Node2D.new()
var top_layer := CanvasLayer.new(); var blades := Blades.new()
var backdrop: MenuBackdrop = null
var stack: Array[UiScreen] = []; var _going: Array[UiScreen] = []; var _next: Array = []
var match_scene: MatchScene = null; var last_match := {}      # {cfg, crew}: enough to play the same match again
var dev := "kb"; var half := "solo"      # the device used last, and the last way to use the keyboard: "solo", "kb1" or "kb2"
var frame := 0; var _quit := -1; var _shown := {}
var room := Vector2.ZERO                 # what a wide or tall window shows beyond 1920x1080, on each side. The screens stand in the middle
var zoom := 1.0                          # under 1 where the home line of a phone would lie on the lowest buttons: then the screens are drawn a little smaller, above it
var _grab: Variant = null                # the mouse button or a finger went down on this zone and is still down

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; settings = GameSettings.open(settings_path); input = MenuInput.new(settings); add_child(audio)
	ui.layer = 40; top_layer.layer = 60; add_child(ui); add_child(top_layer); ui.add_child(under); ui.add_child(hero); ui.add_child(over); hero.visible = false; top_layer.add_child(blades); blades.shut.connect(_shut)
	Input.use_accumulated_input = false; Input.ignore_joypad_on_unfocused_application = true; Input.joy_connection_changed.connect(_pad_changed); UiKit.measure(self); _fit(); settings.apply(audio); push("loading")
	if DisplayServer.has_feature(DisplayServer.FEATURE_ICON): DisplayServer.set_icon((load("res://src/ui/icon.png") as Texture2D).get_image())

func _physics_process(_d: float) -> void: if auto: tick()
func _process(_d: float) -> void: if auto: _prepare()

## The first match gets ready, one piece per picture: while title and menus are open, not in the first second of the title, and never close to a press.
func get_ready() -> void:
	if quick or warm != null: return
	warm = Warmup.new(); add_child(warm); _touched = frame
func _prepare() -> void:
	if warm == null: return
	if _held: warm.work(24.0, true); blades.part = warm.part()
	elif top_name() != "loading" and not blades.visible and _grab == null and frame - _touched > 50: warm.work()
	if not warm.over(): return
	if OS.is_debug_build() or OS.has_feature("web"): print("ready for a match, slowest pieces: ", warm.slowest())
	warm.queue_free(); warm = null
	if _held: _held = false; _shut()

func tick() -> void:
	frame += 1
	if frame % 15 == 0 and UiKit.measure(self): _resized()
	if _quit >= 0:
		_quit -= 1; blades.tick()
		if _quit == 0: get_tree().quit()
		return
	if not blades.busy():
		for e: Dictionary in input.tick(): _give(e)
	blades.tick()
	if backdrop != null and backdrop.is_inside_tree() and not _covered(): backdrop.tick()
	if _held and not auto: _prepare()
	if hero.visible: hero.tick()
	for s in stack.duplicate(): s.tick()
	for s in _going.duplicate():
		s.tick()
		if s.out > s.leave: s.close(); s.queue_free(); _going.erase(s)

func _covered() -> bool: return match_scene != null
func _resized() -> void:
	_fit(); hero.fit()
	for s in stack: s.redraw()

func _fit() -> void:
	if not is_inside_tree(): return
	var s := get_viewport().get_visible_rect().size; var free := ScreenRoom.hud(self).end.y; zoom = clampf(free / 1080.0, 0.9, 1.0); var place := Vector2(1920, 1080) * zoom      # free: down to the home line
	top_layer.offset = ((s - Vector2(1920, 1080)) * 0.5).max(Vector2.ZERO).round(); room = Vector2((s.x - place.x) * 0.5, maxf(0.0, (minf(free, s.y) - place.y) * 0.5)).max(Vector2.ZERO).round(); ui.offset = room; ui.scale = Vector2(zoom, zoom)
	if hero.area.size.x >= 1920.0: hero.area = full(); hero.position = hero.area.position
## The whole window in the units of the screens, which have 1920 x 1080 in the middle of it.
func full() -> Rect2: return Rect2(-room / zoom, get_viewport().get_visible_rect().size / zoom)
## The link to the page around the game (autoload WebLink), null in tools and tests.
func web() -> Node: return get_tree().root.get_node_or_null("WebLink")
## The page says something new about the glass: notch, thumbs, places of the buttons.
func room_changed() -> void: if is_inside_tree(): _resized()

# ---------- from screen to screen
func top() -> UiScreen: return stack[-1] if not stack.is_empty() else null
func top_name() -> String: return String(top().name).split("#")[0] if top() != null else ""

## Leave everything and show one screen. blades: with the two plates, for changes of place.
func go(n: String, args := {}, with_blades := true, col := UiKit.GLASS) -> void:
	if not _next.is_empty(): return
	if with_blades: _next = [n, args]; audio.play_ui("slide"); blades.close(col)
	else: _swap(n, args)
func _shut() -> void:
	if warm != null and not _next.is_empty() and _next[0] == "match": _held = true; blades.part = warm.part(); return          # not everything is ready yet: the plates stay shut
	audio.play_ui("lock"); var n := _next; _next = []
	if not n.is_empty(): _swap(n[0], n[1])
	blades.open()
func _swap(n: String, args: Dictionary) -> void:
	for s in stack: _dismiss(s)
	stack.clear(); push(n, args)
## Put a screen on top of the present one.
func push(n: String, args := {}) -> UiScreen:
	if top() != null: top().cover(true)
	var s: UiScreen = load("res://src/ui/screens/%s_screen.gd" % n).new(); s.name = "%s#%d" % [n, frame]; over.add_child(s); stack.append(s); input.clear(); _grab = null; s.setup(self, args); changed.emit(n); return s
func pop() -> void:
	if stack.size() < 2: return
	_dismiss(stack.pop_back()); input.clear(); _grab = null; top().cover(false); top().redraw(); changed.emit(top_name())
func _dismiss(s: UiScreen) -> void:
	if s.leave <= 0 or blades.visible: s.close(); s.queue_free()
	else: s.out = 0; _going.append(s)
func quit() -> void: settings.save(); blades.close(UiKit.INK2); audio.stop_music(0.2); _quit = 14

# ---------- input
func _input(e: InputEvent) -> void:
	if match_scene != null and top_name() == "match": match_scene.feed(e)
	if _quit >= 0: return
	if e is InputEventScreenTouch or e is InputEventScreenDrag: return          # Godot also sends them as mouse events, see _finger
	if e is InputEventMouseMotion:
		var p := _here(e.position)
		if _finger(e): _drag(p)
		else: _mouse_mode(true); _point(p, false); _drag(p)
		return
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_F11 or (e.keycode == KEY_ENTER and e.alt_pressed)): settings.put("full_screen", not settings.v.full_screen); settings.apply(audio); return
	var acts := input.feed(e)
	if top() != null and not blades.busy() and top().raw(e): return
	if e is InputEventMouseButton:
		var by := "touch" if _finger(e) else "mouse"
		if not e.pressed:
			if e.button_index == MOUSE_BUTTON_LEFT and _grab != null and top() != null: top().release(_grab)
			_grab = null; return
		if by == "mouse": _mouse_mode(true)
		match e.button_index:
			MOUSE_BUTTON_LEFT: _set_dev(by); _point(_here(e.position), true)
			MOUSE_BUTTON_RIGHT: _give({"act": "back", "dev": "mouse", "again": false})
			MOUSE_BUTTON_WHEEL_UP: if top() != null: top().wheel(-1)
			MOUSE_BUTTON_WHEEL_DOWN: if top() != null: top().wheel(1)
		return
	for a: Dictionary in acts: _mouse_mode(false); _set_dev(a.dev); _give(a)

func _give(a: Dictionary) -> void:
	_touched = frame
	if top() == null or blades.busy(): return
	if a.dev in ["solo", "kb1"] or (a.dev == "kb2" and a.act in ["ok", "back"]): half = a.dev
	top().press(a)
## For the page around the game: one press by a finger on a button of the page. act: up down left right ok back start prev next.
func touch_act(act: String) -> void: _set_dev("touch"); _give({"act": act, "dev": "touch", "again": false})
static func _finger(e: InputEvent) -> bool: return e.device == InputEvent.DEVICE_ID_EMULATION
func _here(p: Vector2) -> Vector2: return (p - room) / zoom
func _set_dev(d: String) -> void:
	if d == "mouse" and dev != "mouse": dev = "kb"
	elif d != dev:
		dev = d
		if top() != null: top().redraw()
func _point(p: Vector2, clicked: bool) -> void:
	if clicked: _touched = frame
	var s := top(); if s == null or blades.busy() or s.out >= 0: return
	var id: Variant = s.zone_at(p); var was: Variant = s.hovered; s.hovered = id
	if (was is String and was == "@back") != (id is String and id == "@back"): s.redraw_back()
	if clicked and s.t < s.deaf: return          # the second tap of a double tap is not meant for the new screen
	if id is String and id == "@back":
		if clicked: s.press({"act": "back", "dev": dev if dev == "touch" else "mouse", "again": false})
		return
	if id != null: s.hover(id, p)
	if clicked: _grab = id; s.click(id, p)
func _drag(p: Vector2) -> void: if _grab != null and top() != null and not blades.busy(): top().drag(_grab, p)
func _mouse_mode(on: bool) -> void:
	if DisplayServer.get_name() == "headless": return
	var m := Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_HIDDEN
	if Input.mouse_mode != m: Input.mouse_mode = m

## Pictures of the buttons that do something in the menus, for the device in use (or a given one): [{code, pad, touch}]. UiParts.icon() draws them.
func icon(act: String, d := "") -> Array:
	if d == "": d = dev
	if d == "touch": return [{"code": 0, "pad": false, "touch": "back" if act == "back" else ("slide" if act in ["up", "down", "left", "right"] else "tap")}]
	if d.begins_with("pad"): return [{"code": {"ok": JOY_BUTTON_A, "back": JOY_BUTTON_B, "start": JOY_BUTTON_START, "prev": JOY_BUTTON_LEFT_SHOULDER, "next": JOY_BUTTON_RIGHT_SHOULDER, "left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT, "up": JOY_BUTTON_DPAD_UP, "down": JOY_BUTTON_DPAD_DOWN}[act], "pad": true}]
	if d in ["solo", "kb1", "kb2"] and act in ["ok", "back", "left", "right", "up", "down"]: return [{"code": settings.get_map(d)[{"ok": "attack", "back": "special"}.get(act, act)][-1 if d == "kb2" else 0], "pad": false}]
	return [{"code": {"ok": KEY_ENTER, "back": KEY_ESCAPE, "start": KEY_ESCAPE, "prev": KEY_Q, "next": KEY_E, "left": KEY_LEFT, "right": KEY_RIGHT, "up": KEY_UP, "down": KEY_DOWN}[act], "pad": false}]

func _pad_changed(pad: int, connected: bool) -> void:
	if top() != null: top().redraw()
	if connected or match_scene == null: return
	for i in match_scene.controllers.size(): var c: Variant = match_scene.controllers[i]; if c is DeviceInput and c.pad == pad: pause(i, true)
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(backdrop) and backdrop.get_parent() == null: backdrop.free()          # it stands outside the tree during a match
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and match_scene != null and top_name() == "match" and auto: pause(-1)

# ---------- the match
## crew: [{id, palette, dev, level}], dev "" = CPU. ready: frames of the countdown, shorter for a rematch. training: the second one is a dummy, nobody runs out of bolts.
func start_match(crew: Array, ready := 150, training := false) -> void:
	var fs := []
	for i in crew.size(): fs.append({"id": Roster.folder(crew[i].id), "palette": crew[i].palette, "team": i, "cpu_level": crew[i].level if crew[i].dev == "" else 0})
	var cfg := {"seed": randi(), "stage": stage_id(), "stocks": settings.v.stocks, "time_sec": settings.v.time_sec, "launch_rate": 1.0, "ready": ready, "fighters": fs}
	if training: # names: docs/contracts/REQUESTS.md
		cfg.merge({"stocks": 0, "time_sec": 0, "ready": 20, "practice": {}}, true)
		for i in range(1, fs.size()): fs[i].merge({"dummy": dummy_kind(), "percent": float(settings.v.dummy_percent), "percent_mode": dummy_mode(), "cpu_level": 1}, true)          # level 1: grey like every CPU in the HUD
	last_match = {"crew": crew.duplicate(true), "cfg": cfg, "training": training}; go("match", last_match)
func rematch() -> void: start_match(last_match.crew, 90, last_match.get("training", false))
## The stage of the next match. One place more than there are stages = any of them.
func stage_id() -> String: var st := Roster.stages(); var k: int = settings.v.stage % (st.size() + 1) if st.size() > 1 else 0; return st[k] if k < st.size() else st[randi() % st.size()]
const DUMMIES := ["stand", "shield", "jump", "attack"]; const MODES := ["free", "back", "held"]
func dummy_kind() -> String: return DUMMIES[settings.v.dummy]
func dummy_mode() -> String: return MODES[settings.v.dummy_damage]
## The practice mode of the simulation: damage that stays, frame numbers, a full meter. null in a normal match, and as long as the simulation has none.
var stand_in: Object = null              # tests put their own here
func practice() -> Variant: return stand_in if stand_in != null else (match_scene.sim.get("practice") if match_scene != null else null)
func in_training() -> bool: return match_scene != null and last_match.get("training", false)
## What has been set in the pause, at once in the running match: options for the picture, buttons, and the dummy.
func refresh_match() -> void:
	if match_scene == null: return
	for c: Variant in match_scene.controllers: if c is DeviceInput: c.map = settings.get_map(c.device).duplicate(true)
	var v := match_scene.view; v.options.merge(settings.match_options(), true); v.fx.reduce_flashes = v.options.fewer_flashes
	if v.hud != null:
		v.hud.user_scale = v.options.hud_size; v.hud.show_tags = v.options.tags
		for m: String in ["_layout", "_pixels"]: if v.hud.has_method(m): v.hud.call(m)
	if not in_training(): return
	for c: Variant in match_scene.controllers: if c is DummyPlayer: c.kind = dummy_kind()
	var p: Variant = practice()
	if p == null: return
	for i in range(1, match_scene.sim.fighters.size()): p.set_dummy(i, dummy_kind()); p.set_percent(i, float(settings.v.dummy_percent), dummy_mode())
	p.fill_meter = settings.v.full_meter
func pause(who: int, lost := false) -> void:
	if match_scene == null or top_name() != "match" or blades.busy(): return
	if match_scene.sim.phase in ["over", "done"]: return
	audio.set_paused(true); audio.play_ui("pause"); push("pause", {"who": who, "lost": lost})
func resume() -> void: pop(); top().call("count_in")
func end_match() -> void:
	if match_scene != null: audio.set_paused(false); match_scene.queue_free(); remove_child(match_scene); match_scene = null
## Title and menus stand in front of the living stage, with the fighter. Everything else hides them.
func set_place(on: bool) -> void:
	end_match()
	if backdrop != null: backdrop.show_here(on, self)
	if not on: hero.visible = false

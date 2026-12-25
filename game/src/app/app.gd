class_name App
extends Node
## The whole program: loading, title, menus, fighter select, match, results. Owns the only AudioDirector, the settings and the way from screen to screen.
## Everything runs in tick(), 60 times a second. Tests set auto = false and call tick() and _input() themselves.

signal changed(screen: String)

static var settings_path := GameSettings.PATH
var auto := true                         # tick by itself
var quick := false                       # tests: no rehearsal match on the loading screen
var settings: GameSettings; var input: MenuInput
var audio := AudioDirector.new()
var ui := CanvasLayer.new(); var under := Node2D.new(); var hero := Showcase.new(); var over := Node2D.new()
var top_layer := CanvasLayer.new(); var blades := Blades.new()
var backdrop: MenuBackdrop = null
var stack: Array[UiScreen] = []; var _going: Array[UiScreen] = []; var _next: Array = []
var match_scene: MatchScene = null; var last_match := {}      # {cfg, crew}: enough to play the same match again
var dev := "kb"; var half := "kb1"       # the device used last, and the keyboard half used last
var frame := 0; var _quit := -1; var _shown := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; settings = GameSettings.open(settings_path); input = MenuInput.new(settings); add_child(audio)
	ui.layer = 40; top_layer.layer = 60; add_child(ui); add_child(top_layer); ui.add_child(under); ui.add_child(hero); ui.add_child(over); hero.visible = false; top_layer.add_child(blades); blades.shut.connect(_shut)
	Input.use_accumulated_input = false; Input.ignore_joypad_on_unfocused_application = true; Input.joy_connection_changed.connect(_pad_changed); UiKit.measure(self); settings.apply(audio); push("loading")
	if DisplayServer.has_feature(DisplayServer.FEATURE_ICON): DisplayServer.set_icon((load("res://src/ui/icon.png") as Texture2D).get_image())

func _physics_process(_d: float) -> void: if auto: tick()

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
	if hero.visible: hero.tick()
	for s in stack.duplicate(): s.tick()
	for s in _going.duplicate():
		s.tick()
		if s.out > s.leave: s.close(); s.queue_free(); _going.erase(s)

func _covered() -> bool: return match_scene != null
func _resized() -> void:
	hero.fit()
	for s in stack: s.redraw()

# ---------- from screen to screen
func top() -> UiScreen: return stack[-1] if not stack.is_empty() else null
func top_name() -> String: return String(top().name).split("#")[0] if top() != null else ""

## Leave everything and show one screen. blades: with the two plates, for changes of place.
func go(n: String, args := {}, with_blades := true, col := UiKit.TOMATO) -> void:
	if not _next.is_empty(): return
	if with_blades: _next = [n, args]; audio.play_ui("slide"); blades.close(col)
	else: _swap(n, args)
func _shut() -> void:
	audio.play_ui("lock"); var n := _next; _next = []
	if not n.is_empty(): _swap(n[0], n[1])
	blades.open()
func _swap(n: String, args: Dictionary) -> void:
	for s in stack: _dismiss(s)
	stack.clear(); push(n, args)
## Put a screen on top of the present one.
func push(n: String, args := {}) -> UiScreen:
	if top() != null: top().cover(true)
	var s: UiScreen = load("res://src/ui/screens/%s_screen.gd" % n).new(); s.name = "%s#%d" % [n, frame]; over.add_child(s); stack.append(s); input.clear(); s.setup(self, args); changed.emit(n); return s
func pop() -> void:
	if stack.size() < 2: return
	_dismiss(stack.pop_back()); input.clear(); top().cover(false); top().redraw(); changed.emit(top_name())
func _dismiss(s: UiScreen) -> void:
	if s.leave <= 0 or blades.visible: s.close(); s.queue_free()
	else: s.out = 0; _going.append(s)
func quit() -> void: settings.save(); blades.close(UiKit.INK2); audio.stop_music(0.2); _quit = 14

# ---------- input
func _input(e: InputEvent) -> void:
	if match_scene != null and top_name() == "match": match_scene.feed(e)
	if _quit >= 0: return
	if e is InputEventMouseMotion: _mouse_mode(true); _point(e.position, false); return
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_F11 or (e.keycode == KEY_ENTER and e.alt_pressed)): settings.put("full_screen", not settings.v.full_screen); settings.apply(audio); return
	var acts := input.feed(e)
	if top() != null and not blades.busy() and top().raw(e): return
	if e is InputEventMouseButton and e.pressed:
		_mouse_mode(true)
		match e.button_index:
			MOUSE_BUTTON_LEFT: _set_dev("mouse"); _point(e.position, true)
			MOUSE_BUTTON_RIGHT: _give({"act": "back", "dev": "mouse", "again": false})
			MOUSE_BUTTON_WHEEL_UP: if top() != null: top().wheel(-1)
			MOUSE_BUTTON_WHEEL_DOWN: if top() != null: top().wheel(1)
		return
	for a: Dictionary in acts: _mouse_mode(false); _set_dev(a.dev); _give(a)

func _give(a: Dictionary) -> void:
	if top() == null or blades.busy(): return
	if a.dev in ["kb1", "kb2"]: half = a.dev
	top().press(a)
func _set_dev(d: String) -> void:
	if d == "mouse" and dev != "mouse": dev = "kb"
	elif d != dev:
		dev = d
		if top() != null: top().redraw()
func _point(p: Vector2, clicked: bool) -> void:
	var s := top(); if s == null or blades.busy(): return
	var id: Variant = s.zone_at(p); s.hovered = id
	if id != null: s.hover(id, p)
	if clicked: s.click(id, p)
func _mouse_mode(on: bool) -> void:
	if DisplayServer.get_name() == "headless": return
	var m := Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_HIDDEN
	if Input.mouse_mode != m: Input.mouse_mode = m

## Pictures of the buttons that do something in the menus, for the device in use (or a given one): [{code, pad}].
func icon(act: String, d := "") -> Array:
	if d == "": d = dev
	if d.begins_with("pad"): return [{"code": {"ok": JOY_BUTTON_A, "back": JOY_BUTTON_B, "start": JOY_BUTTON_START, "prev": JOY_BUTTON_LEFT_SHOULDER, "next": JOY_BUTTON_RIGHT_SHOULDER, "left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT, "up": JOY_BUTTON_DPAD_UP, "down": JOY_BUTTON_DPAD_DOWN}[act], "pad": true}]
	if d in ["kb1", "kb2"] and act in ["ok", "back", "left", "right", "up", "down"]: return [{"code": settings.get_map(d)[{"ok": "attack", "back": "special"}.get(act, act)][-1], "pad": false}]
	return [{"code": {"ok": KEY_ENTER, "back": KEY_ESCAPE, "start": KEY_ESCAPE, "prev": KEY_PAGEUP, "next": KEY_PAGEDOWN, "left": KEY_LEFT, "right": KEY_RIGHT, "up": KEY_UP, "down": KEY_DOWN}[act], "pad": false}]

func _pad_changed(pad: int, connected: bool) -> void:
	if top() != null: top().redraw()
	if connected or match_scene == null: return
	for i in match_scene.controllers.size(): var c: Variant = match_scene.controllers[i]; if c is DeviceInput and c.pad == pad: pause(i, true)
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(backdrop) and backdrop.get_parent() == null: backdrop.free()          # it stands outside the tree during a match
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and match_scene != null and top_name() == "match" and auto: pause(-1)

# ---------- the match
## crew: [{id, palette, dev, level}], dev "" = CPU. ready: frames of the countdown, shorter for a rematch.
func start_match(crew: Array, ready := 150) -> void:
	var fs := []
	for i in crew.size(): fs.append({"id": crew[i].id, "palette": crew[i].palette, "team": i, "cpu_level": crew[i].level if crew[i].dev == "" else 0})
	var st := Roster.stages(); last_match = {"crew": crew.duplicate(true), "cfg": {"seed": randi(), "stage": st[randi() % st.size()], "stocks": settings.v.stocks, "time_sec": settings.v.time_sec, "launch_rate": 1.0, "ready": ready, "fighters": fs}}
	go("match", last_match)
func rematch() -> void: start_match(last_match.crew, 90)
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

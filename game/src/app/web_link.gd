extends Node
## Joins the game with the page around it (web/shell.js, web/pad.js). Loaded as the autoload "WebLink". Does nothing outside a browser.
## Page -> game: onpad(x, y, buttons, flick, way x, way y) = the thumbs, straight to player 1 (merge), way = where the finger on ATTACK has swiped; onpress(name, value) = everything else, see _press.
## Game -> page: screen(name) = what is open; pad(json) = what the touch controls have to know; stats(text).

const BITS := {"attack": 1, "heavy": 2, "special": 4, "jump": 8, "shield": 16, "grab": 32, "ultimate": 64}
const KEEP := 45                         # ticks a swipe waits for the end of a light attack that has hit
const OPEN := 128                       # the finger on ATTACK may still become a swipe
const FINGER := 256                     # the heavy comes from the finger on ATTACK: with a way it has swiped, without one it stays down
const HOLD := 4                          # ticks a flick of the thumb is held at least: a real one is often over sooner than the match can see it

var page: Object = null; var app: Node = null
var size := PictureSize.new()
var stick := Vector2.ZERO; var bits := 0; var _latch := 0; var _face := 1.0
var way := Vector2.ZERO; var _aim := Vector2.ZERO; var _me := -1; var _holds := false; var _keep := 0
var _flick := Vector2.ZERO; var _flick_t := 0; var _gap := false; var _last := Vector2.ZERO
var _cbs := []; var _t := 0.0; var show_stats := false; var _said := ""; var _n := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("web"): page = JavaScriptBridge.get_interface("Shell")
	if page == null: set_process(false); return
	_cbs = [JavaScriptBridge.create_callback(_pad), JavaScriptBridge.create_callback(_press)]; page.onpad = _cbs[0]; page.onpress = _cbs[1]
	DeviceInput.touch = self if page.touch else null
	var loc: Variant = JavaScriptBridge.get_interface("location"); show_stats = loc != null and String(loc.hash).contains("fps")
	if page.touch: size = PictureSize.new(int(page.first_size)); Showcase.samples = Viewport.MSAA_2X
	_size(); _take_room(String(page.room)); AudioDirector.mixed = String(page.ways.sound) == "stream"; Showcase.stills = String(page.ways.figures) == "still"

func _process(d: float) -> void:
	if app == null:
		app = get_tree().root.get_node_or_null("Main")
		if app == null: return
		app.changed.connect(_screen); _screen(app.top_name())
	_n += 1; _t += d
	if _n % 6 == 0 or _charging() != _holds: _tell()
	if _t < 1.0: return
	_t = 0.0; var fps := Engine.get_frames_per_second()
	if show_stats: page.stats("%d pictures a second\n3D at %d%%, %d x %d\ntitle after %.1f s" % [fps, roundi(size.share() * 100.0), DisplayServer.window_get_size().x, DisplayServer.window_get_size().y, float(page.ready) / 1000.0])
	if app.top_name() != "match": size.rest(); return
	if size.feed(fps): _size(); page.keep_size(size.step)

## A phone gets two samples against stairs instead of four: a third less memory for the picture, and hardly visible on such small points.
func _size() -> void:
	var r := get_tree().root; r.scaling_3d_scale = size.share(); r.msaa_3d = Viewport.MSAA_DISABLED if size.step >= 3 else (Viewport.MSAA_2X if size.step >= 2 or DeviceInput.touch != null else Viewport.MSAA_4X)

func _screen(n: String) -> void:
	bits = 0; _latch = 0; stick = Vector2.ZERO; _flick_t = 0; _last = Vector2.ZERO; way = Vector2.ZERO; _aim = Vector2.ZERO
	if n != "loading" and page != null: page.screen(n)

func _take_room(json: String) -> void:
	var d: Variant = JSON.parse_string(json)
	if not d is Dictionary: return
	ScreenRoom.take(d); CameraRig.fighter_size = float(d.get("fighter", 0.0))
	if d.get("places") is Dictionary: ScreenRoom.places = d.places
	if app != null: app.room_changed()

# ---------- page -> game
func _pad(a: Array) -> void:
	stick = Vector2(float(a[0]), float(a[1])); var b := int(a[2]); var now := b & ~bits; bits = b
	if b & FINGER: way = Vector2(float(a[4]), float(a[5])) if a.size() > 5 else Vector2.ZERO
	if a.size() > 3 and bool(a[3]) and stick != Vector2.ZERO:
		_flick = stick.normalized(); _flick_t = HOLD; var side := _last.x * signf(_flick.x) if absf(_flick.x) >= absf(_flick.y) else _last.y * signf(_flick.y)
		_gap = side >= 0.3 and side < 0.8          # out of a walk: the match only knows a flick that begins in the middle
	if not _fighting():
		if now != 0 and app != null and app.top_name() == "match": app.touch_act("ok")          # the match is over: on
		return
	_latch |= now
func _fighting() -> bool: return app == null or (app.top_name() == "match" and app.match_scene != null and not app.match_scene.sim.phase in ["over", "done"])

func _press(a: Array) -> void:
	var v: Variant = a[1] if a.size() > 1 else null
	match String(a[0]):
		"pause": if app != null: app.touch_act("start")
		"back": if app != null: app.touch_act("start" if app.top_name() == "match" else "back")          # the back button or gesture of the phone
		"away": if app != null: app.pause(-1)          # the page is hidden, the phone rings, or it is held upright
		"stats": show_stats = not show_stats; page.stats("" if not show_stats else "...")
		"touch", "no_touch":
			DeviceInput.touch = self if String(a[0]) == "touch" else null; _size()
			if app != null and app.top() != null: app.top().redraw()
		"room": _take_room(String(v))
		"fast_screen": Engine.max_fps = 62          # a screen with 120 pictures a second: the match has 60, the rest would only cost power
		"fighter_size": CameraRig.fighter_size = float(v) if v != null else 0.0        # how large the camera draws fighters: 1 = computer, 1.2 = phone, up to 1.6. 0 = by device
## The page shows the touch controls with a hand to move them (controls screen).
func edit_pad() -> void: if page != null: page.edit()
func reset_pad() -> void: if page != null: page.reset_pad()

# ---------- game -> page: only when it has changed
func _tell() -> void:
	if DeviceInput.touch == null: return
	_me = -1; _holds = false; var d := {"dead": DeviceInput.dead, "ultimate": false, "behind": [], "swipe": DeviceInput.touch_swipe, "buzz": Rumble.on, "fight": false, "charge": 0}
	var ms: MatchScene = app.match_scene
	if ms != null and app.top_name() == "match" and ms.sim.phase == "fight":
		d.fight = true
		for i in ms.controllers.size():
			var c: Variant = ms.controllers[i]; if c is DeviceInput and c.device in ["touch", "solo", "kb1"]: _me = i; d.ultimate = ms.sim.fighters[i].meter >= float(ms.sim.rules.meter_max) and ms.sim.cinema.is_empty(); break
		_holds = _charging()
		if _holds: d.charge = int(ms.sim.fighters[_me].move.charge.max)          # frames until the heavy is full: the ring on the button fills in that time
		var cam: Camera3D = app.get_viewport().get_camera_3d(); var s := ScreenRoom.size(app)
		if cam != null: # where the fighters are, as shares of the picture: controls they stand behind get thinner
			for f: SimFighter in ms.sim.fighters:
				if f.dead: continue
				var p := cam.unproject_position(Vector3(f.pos.x * 0.1, (f.pos.y + f.data.height * 0.5) * 0.1, 0.0)) / s; d.behind.append([snappedf(p.x, 0.02), snappedf(p.y, 0.02)])
	if show_stats: d["moves"] = _moves
	var t := JSON.stringify(d)
	if t != _said: _said = t; page.pad(t)

func _mine() -> SimFighter: return app.match_scene.sim.fighters[_me] if _me >= 0 and app != null and app.match_scene != null and _me < app.match_scene.sim.fighters.size() else null
func _charging() -> bool: var f := _mine(); return f != null and f.holding

# ---------- the thumbs of player 1. Called by his DeviceInput once per tick. A tap or a flick shorter than a tick still counts
func merge(f: InputFrame) -> void:
	if show_stats: _note()
	var b := bits | _latch; _latch = 0; var s := stick
	if _gap: _gap = false; s = Vector2.ZERO
	elif _flick_t > 0: _flick_t -= 1; s = _flick
	_last = s
	for a: String in ["attack", "special", "jump", "shield", "grab"]: if b & BITS[a]: f.set(a, true)
	if b & BITS.ultimate: f.attack = true; f.special = true
	if s != Vector2.ZERO: f.stick = s
	if absf(s.x) > 0.25: _face = signf(s.x)
	if b & FINGER:
		if _aim == Vector2.ZERO: # where it goes is decided once: a swipe says it, a long press goes with the stick, else forward
			var me := _mine(); _aim = way if way != Vector2.ZERO else (_toward(s) if s.length() > 0.3 else Vector2(float(me.facing) if me != null else _face, 0.0))
		f.attack = false; f.cstick = _aim; f.finger = 2 if way != Vector2.ZERO else 3
		if _aim.x != 0.0: _face = signf(_aim.x)
		_keep = KEEP
	elif _keep > 0 and b & BITS.attack == 0 and _mine() != null and _mine().landed_hit and _mine().move.get("id") in SimActions.LIGHT: _keep -= 1; f.cstick = _aim; f.finger = 2          # the quick hit was faster than the swipe: the heavy comes right after it instead of getting lost
	else:
		_aim = Vector2.ZERO; _keep = 0
		if b & BITS.heavy: f.cstick = s.normalized() if s.length() > 0.3 else Vector2(_face, 0.0)
		elif b & OPEN and f.attack: f.finger = 1
## With the numbers on the glass (hold the pause button for a second, or #fps): the last moves of player 1, for tests in a browser. [id, tick of the match, charge]
var _moves := []; var _seen := [&"", 0]
func _note() -> void:
	var f := _mine(); if f == null: return
	var id: String = f.move.get("id", ""); var fr: int = app.match_scene.sim.frame - f.move_frame - f.finger_frames - f.charge_frames - f.hold_frames
	if id != "" and (id != _seen[0] or f.move_frame < _seen[1]): _moves.append([id, fr, 0.0]); _moves = _moves.slice(-40)
	if id != "" and f.charge > 0.0: _moves[-1][2] = snappedf(f.charge, 0.01)
	_seen = [id, f.move_frame]
static func _toward(s: Vector2) -> Vector2: return Vector2(signf(s.x), 0.0) if absf(s.x) >= absf(s.y) else Vector2(0.0, signf(s.y))

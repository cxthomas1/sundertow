extends Node
## Joins the game with the page around it (web/shell.js). Loaded as the autoload "WebLink". Does nothing outside a browser.
## Page -> game: the touch controls. In a match they go straight to player 1 (merge), with the stick as fine as the thumb. In the menus they press the keys of the left keyboard half.
## Game -> page: which screen is open, so the page knows what to show. It also lowers the size of the 3D picture step by step when the device is too slow.

const BITS := {"attack": 1, "heavy": 2, "special": 4, "jump": 8, "shield": 16, "grab": 32}
const STEPS := [1.0, 0.8, 0.65, 0.5]     # size of the 3D picture. Words and menus stay sharp

var page: JavaScriptObject = null; var app: Node = null
var stick := Vector2.ZERO; var bits := 0; var _latch := 0; var _face := 1.0
var _keys := {}; var _cbs := []; var _step := 0; var _slow := 0; var _t := 0.0; var show_stats := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("web"): page = JavaScriptBridge.get_interface("Shell")
	if page == null: set_process(false); return
	_cbs = [JavaScriptBridge.create_callback(_pad), JavaScriptBridge.create_callback(_press)]; page.onpad = _cbs[0]; page.onpress = _cbs[1]
	DeviceInput.touch = self if page.touch else null
	var loc: Variant = JavaScriptBridge.get_interface("location"); show_stats = loc != null and String(loc.hash).contains("fps")
	if page.touch: _step = 1; _size()

func _process(d: float) -> void:
	if app == null:
		app = get_tree().root.get_node_or_null("Main")
		if app == null: return
		app.changed.connect(_screen); _screen(app.top_name())
	_t += d
	if _t < 1.0: return
	_t = 0.0; var fps := Engine.get_frames_per_second()
	if show_stats: page.stats("%d pictures a second\n3D at %d%%\nloaded in %.1f s" % [fps, roundi(STEPS[_step] * 100.0), float(page.ready) / 1000.0])
	if app.top_name() != "match": _slow = 0; return
	_slow = _slow + 1 if fps < 52.0 else maxi(0, _slow - 1)
	if _slow >= 3 and _step < STEPS.size() - 1: _step += 1; _slow = 0; _size()

func _size() -> void:
	get_tree().root.scaling_3d_scale = STEPS[_step]
	if _step >= 2: get_tree().root.msaa_3d = Viewport.MSAA_DISABLED if _step == 3 else Viewport.MSAA_2X

func _screen(n: String) -> void:
	_release(); bits = 0; _latch = 0; stick = Vector2.ZERO
	if n != "loading": page.screen(n)

func _pad(a: Array) -> void:
	stick = Vector2(float(a[0]), float(a[1])); var b := int(a[2]); var now := b & ~bits; bits = b
	if app == null: return
	if app.top_name() == "match" and app.match_scene != null and app.match_scene.sim.phase != "over": _latch |= now; return
	var m: Dictionary = app.settings.get_map("kb1"); var far := maxf(absf(stick.x), absf(stick.y)); var dir := ""
	if far > 0.55: dir = ("right" if stick.x > 0.0 else "left") if absf(stick.x) > absf(stick.y) else ("up" if stick.y > 0.0 else "down")
	for k: String in ["left", "right", "up", "down"]: _key(m[k][0], k == dir)
	_key(m.attack[0], bits & (BITS.attack | BITS.heavy) != 0); _key(m.special[0], bits & BITS.special != 0)

func _press(a: Array) -> void:
	match String(a[0]):
		"pause": _key(KEY_ESCAPE, true); _key(KEY_ESCAPE, false)
		"stats": show_stats = not show_stats; page.stats("" if not show_stats else "...")
		"touch": DeviceInput.touch = self
		"no_touch": DeviceInput.touch = null
		"fighter_size": CameraRig.fighter_size = float(a[1]) if a.size() > 1 else 0.0        # how large the camera draws fighters: 1 = computer, 1.2 = phone (the standard with touch), up to 1.6. 0 = by device

func _key(code: int, on: bool) -> void:
	if _keys.get(code, false) == on: return
	_keys[code] = on; var e := InputEventKey.new(); e.physical_keycode = code as Key; e.keycode = code as Key; e.pressed = on; Input.parse_input_event(e)
func _release() -> void: for c: int in _keys: _key(c, false)

## Called by player 1's DeviceInput once per tick. A tap shorter than a tick still counts.
func merge(f: InputFrame) -> void:
	var b := bits | _latch; _latch = 0
	for a: String in ["attack", "special", "jump", "shield", "grab"]: if b & BITS[a]: f.set(a, true)
	if stick != Vector2.ZERO: f.stick = stick
	if absf(stick.x) > 0.25: _face = signf(stick.x)
	if b & BITS.heavy: f.cstick = f.stick.normalized() if f.stick.length() > 0.3 else Vector2(_face, 0.0)

class_name CameraRig
extends Camera3D
## Frames every living fighter and looks ahead of motion. The lowest part of the picture belongs to the HUD: the main floor and whoever stands on or near it stay above that line.
## Carries shake, the zoom of the final hit, and the close-up of an ultimate. Never shows past the stage bounds. Numbers: game/data/camera.json.

const S := 0.1                     # u -> Godot units
static var _cfg := {}
## How large fighters are drawn, 1 = as on a computer. 0 = chosen by device: larger on phones and tablets. The page around the game may set it (WebLink).
static var fighter_size := 0.0

var bounds := {"l": -175.0, "r": 175.0, "t": 130.0, "b": -70.0}
var n: Dictionary                  # the numbers
var hud_share := 0.2               # lowest part of the picture that belongs to the HUD
var aspect := 16.0 / 9.0           # width of the picture : height
var center := Vector2(0, 28); var height := 108.0      # where it wants to be
var _c := center; var _h := height                     # where it is
var _x := 0.0; var _lo := 0.0; var _hi := 60.0         # what it follows: middle, lowest and highest thing that has to be seen, softened
var _track := 108.0; var _vh := 0.0; var _goal := 108.0; var _quiet := 0      # the zoom of the match, under any focus
var _sh := Vector2.ZERO; var _sv := Vector2.ZERO
var _look := {}                    # fighter index -> smoothed look-ahead
var focus := {}                    # {at: Vector2, height: float, frames: int} for final hits
var _fk := 0.0; var _fat := Vector2.ZERO; var _fh := 60.0      # how far the focus has taken over, its place and height
var cut := {}                      # {at, height, end, left, len}: a hard cut to a close-up. Everything else goes on behind it
var roll := 0.0
var _chase := 0.0                  # 0..1: somebody has just been launched, follow faster

const WIDE := 16.0 / 9.0
static func numbers() -> Dictionary:
	if _cfg.is_empty(): _cfg = JSON.parse_string(FileAccess.get_file_as_string("res://data/camera.json"))
	return _cfg
static func size_now() -> float:
	if fighter_size > 0.0: return clampf(fighter_size, 0.8, 1.6)
	return float(numbers().touch_size) if DeviceInput.touch != null or OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios") else 1.0

func _init() -> void: n = numbers(); hud_share = n.hud
func _ready() -> void: fov = n.fov; keep_aspect = Camera3D.KEEP_HEIGHT; near = 4.0; far = 400.0; _place()
func setup(b: Dictionary) -> void: bounds = b

## A directional knock: the picture moves away from the hit and rings out. amount in u.
func shake(dir: Vector2, amount: float, _frames := 12) -> void:
	var d := dir.normalized() if dir.length() > 0.01 else Vector2(0, -1)
	_sv += d * amount * 0.9

func set_focus(at: Vector2, view_h: float, frames: int) -> void: focus = {"at": at, "height": view_h, "frames": frames}; _fat = at; _fh = view_h
## A close-up without a way to it: from this tick on the picture shows `view_h` u around `at`, slowly closing in to `view_end`, and after `frames` ticks it is back where the match is.
func set_cut(at: Vector2, view_h: float, view_end: float, frames: int) -> void: cut = {"at": at, "height": view_h, "end": view_end, "left": frames, "len": frames}
func cutting() -> bool: return not cut.is_empty()

func _measure() -> void:
	if is_inside_tree(): var r := get_viewport().get_visible_rect().size; if r.y > 1.0: aspect = r.x / r.y

func tick(sim) -> void:
	_measure(); var w := _wants(sim)
	if not w.is_empty():
		center = Vector2(w.x, 0.0); height = w.h; _chase = lerpf(_chase, 1.0 if w.flying else 0.0, 0.4 if w.flying else 0.08); var k: float = lerpf(n.follow, n.chase.follow, _chase)
		_x = lerpf(_x, w.x, k); _lo = lerpf(_lo, w.lo, k); _hi = lerpf(_hi, w.hi, k)
	if not focus.is_empty():
		focus.frames -= 1; _fk = lerpf(_fk, 1.0, 0.34)
		if focus.frames <= 0: focus = {}
	else: _fk = 0.0 if _fk < 0.004 else _fk * (1.0 - float(n.follow))
	_zoom(); _compose()
	_sv += -_sh * 0.55 - _sv * 0.30; _sh += _sv; _sh = _sh.limit_length(9.0)
	roll = lerpf(roll, -_sh.x * 0.0016, 0.5)
	if not cut.is_empty():
		cut.left -= 1
		if cut.left < 0: cut = {}
	_place()

## What this moment asks for: {x, lo, hi, h, flying}. Empty when nobody is there.
func _wants(sim) -> Dictionary:
	var k := size_now(); var lo := Vector2(1e9, 1e9); var hi := Vector2(-1e9, -1e9); var count := 0; var least: float = n.close / k; var L: Dictionary = n.look; var feet := 1e9; var flying := false
	for f in sim.fighters:
		if f.dead:
			_look.erase(f.index)
			if f.stocks > 0: least = n.near / k   # somebody is about to drop in again: keep the room, do not close in on the one who is left
			continue
		var v: Vector2 = f.vel + f.kb_vel; var away: bool = f.hitstun > 0 and f.hitlag <= 0 and v.length() > float(n.chase.speed); flying = flying or away
		if away: var gone: Vector2 = f.pos - f.prev_pos; v = gone if gone.length() > v.length() and gone.length() < 40.0 else v      # the start of a launch is faster than its velocity says
		var m: Array = n.chase.most if away else L.most
		var want := Vector2(clampf(v.x * L.time[0] + f.facing * L.face, -m[0], m[0]), clampf(v.y * L.time[0 if away else 1], -m[2], m[1]))
		_look[f.index] = (_look.get(f.index, want) as Vector2).lerp(want, n.chase.look if away else L.ease)
		var ahead: Vector2 = _look[f.index]; var tall := (float(f.data.height) if f.data != null else 16.0) + (float(n.return_room) if f.state == "respawn" else 0.0)
		var x0 := clampf(f.pos.x, bounds.l + 8.0, bounds.r - 8.0); var x1 := clampf(f.pos.x + ahead.x, bounds.l + 8.0, bounds.r - 8.0); var y0 := clampf(f.pos.y, bounds.b + 10.0, bounds.t - tall)
		lo = lo.min(Vector2(minf(x0, x1), y0 + minf(ahead.y, 0.0))); hi = hi.max(Vector2(maxf(x0, x1), minf(y0 + tall + maxf(ahead.y, 0.0), bounds.t))); feet = minf(feet, y0); count += 1
	if count == 0: return {}
	# the floor is part of the picture as long as somebody is on it or near it
	var ground := floor_y(sim); var hold: Array = n.hold_floor; var low := minf(lo.y, ground) if feet < hold[0] else lerpf(ground, lo.y, clampf((feet - hold[0]) / (hold[1] - hold[0]), 0.0, 1.0))
	low = maxf(low, bounds.b + 10.0)
	var h_y: float = (hi.y + n.head_room - low + n.foot_room) / (1.0 - hud_share); var h_x: float = (hi.x - lo.x + n.margin_x / k) / (minf(aspect, WIDE) if ScreenRoom.touched() else aspect)          # what a long phone shows beyond 16:9 belongs to the thumbs, not to the fighters
	var most: float = maxf(least, n.near / k) if _close(sim) else float(n.far)
	return {"flying": flying, "x": (lo.x + hi.x) * 0.5, "lo": low, "hi": hi.y, "h": minf(clampf(maxf(h_y, h_x), least, most), minf(bounds.t - bounds.b + n.under, (bounds.r - bounds.l) / minf(aspect, WIDE)))}
static func floor_y(sim) -> float: return float(sim.stage.ground[0].y) if sim.stage != null and not sim.stage.ground.is_empty() else 0.0

## Opens at once when somebody needs the room, closes in only after a quiet moment, and starts and stops softly.
func _zoom() -> void:
	if height >= _goal: _goal = height; _quiet = 0
	elif height < _goal * float(n.slack): _quiet += 1
	else: _quiet = 0
	var close_h: float = n.near / size_now(); var apart := _goal > close_h * 1.02 and height <= close_h * 1.001   # they have come back together: do not leave them small
	if _quiet > int(n.patience_far if apart else n.patience): _goal = height
	_vh = lerpf(_vh, (_goal - _track) * (0.115 * lerpf(1.0, n.chase.zoom, _chase) if _goal > _track else (0.075 if _track > close_h else 0.045)), 0.36); _vh = minf(_vh, _track * float(n.open_most)); _track += _vh

## From the followed points and the zoom to the middle of the picture: the lowest of them stands just above the line of the HUD, spare room goes mostly over the heads.
func _compose() -> void:
	var spare: float = _track * (1.0 - hud_share) - (_hi + n.head_room - _lo + n.foot_room); var line: float = _lo - n.foot_room - maxf(0.0, spare) * n.low_share
	var c := Vector2(_x, line + _track * (0.5 - hud_share)); _h = _track
	if _fk > 0.0: _h = lerpf(_track, _fh, _fk); c = c.lerp(_fat - Vector2(0, _fh * hud_share * 0.5), _fk)
	var hh := _h * 0.5; var hw := hh * aspect
	c.x = clampf(c.x, minf(bounds.l + hw, 0.0), maxf(bounds.r - hw, 0.0)); c.y = clampf(c.y, minf(bounds.b - n.under + hh, 30.0), maxf(bounds.t - hh, 30.0)); _c = c

## Everybody alive within a few steps of each other.
func _close(sim) -> bool:
	var a := Vector2(1e9, 1e9); var b := Vector2(-1e9, -1e9); var c := 0
	for f in sim.fighters:
		if not f.dead: a = a.min(f.pos); b = b.max(f.pos); c += 1
	return c > 1 and b.x - a.x < n.together[0] and b.y - a.y < n.together[1]

func _place() -> void:
	var c := view_center(); var d := view_height() * S / (2.0 * tan(deg_to_rad(float(n.fov) * 0.5))); near = 4.0 if d > 8.0 else 0.5
	if cut.is_empty(): c += _sh
	position = Vector3(c.x * S, c.y * S, d); rotation = Vector3(0, 0, roll if cut.is_empty() else 0.0)

func refresh() -> void: _place()
func snap(at: Vector2, h: float) -> void: _c = at; center = at; _h = h; height = h; _goal = h; _track = h; _vh = 0.0; _quiet = 0; _x = at.x; _place()
## The first picture of a match: everything in its place, a little wider than needed, so that it starts with a slow move in.
func open_on(sim) -> void:
	_measure(); var w := _wants(sim)
	if w.is_empty(): return
	_x = w.x; _lo = w.lo; _hi = w.hi; height = w.h; _goal = w.h; _track = w.h * n.opening; _vh = 0.0; _quiet = 0; _compose(); _place()
func view_center() -> Vector2: return _c if cut.is_empty() else cut.at
func view_height() -> float: return _h if cut.is_empty() else lerpf(cut.end, cut.height, float(cut.left) / maxf(1.0, cut.len))
## World height of the line under which the HUD stands.
func hud_line() -> float: return view_center().y - view_height() * (0.5 - hud_share)
## Pixels per u at the fight plane.
func px_per_u(screen_h: float) -> float: return screen_h / view_height()

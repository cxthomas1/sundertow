class_name CameraRig
extends Camera3D
## Frames every living fighter, looks ahead of motion, never shows past the stage bounds, and carries shake and the final-hit zoom.

const S := 0.1                     # u -> Godot units
const FOV_V := 20.0
const MIN_H := 80.0                # view height in u, closest and widest. A fighter is 16 u tall: 20% and 9.1% of the screen
const MAX_H := 176.0
const NEAR_H := 110.0              # never wider than this while everybody stands close together: 14.5% of the screen
const SLACK := 0.86                # the picture may be this much too wide before it bothers to close in
const PATIENCE := 48               # and it waits this many quiet frames first, so an exchange of blows does not pump the zoom
var bounds := {"l": -175.0, "r": 175.0, "t": 130.0, "b": -70.0}
var center := Vector2(0, 28); var height := 108.0
var _c := center; var _h := height; var _vc := Vector2.ZERO; var _vh := 0.0
var _goal := 108.0; var _quiet := 0
var _sh := Vector2.ZERO; var _sv := Vector2.ZERO
var _look := {}                    # fighter index -> smoothed look-ahead
var focus := {}                    # {at: Vector2, height: float, frames: int, hold: float} for final hits and ultimates
var roll := 0.0

func _ready() -> void:
	fov = FOV_V; keep_aspect = Camera3D.KEEP_HEIGHT; near = 4.0; far = 400.0; _place()

func setup(b: Dictionary) -> void: bounds = b

## A directional knock: the picture moves away from the hit and rings out. amount in u.
func shake(dir: Vector2, amount: float, _frames := 12) -> void:
	var d := dir.normalized() if dir.length() > 0.01 else Vector2(0, -1)
	_sv += d * amount * 0.9

func set_focus(at: Vector2, view_h: float, frames: int) -> void: focus = {"at": at, "height": view_h, "frames": frames}

func tick(sim) -> void:
	var lo := Vector2(1e9, 1e9); var hi := Vector2(-1e9, -1e9); var n := 0; var least := MIN_H
	for f in sim.fighters:
		if f.dead:
			_look.erase(f.index)
			if f.stocks > 0: least = NEAR_H   # somebody is about to drop in again: keep the room, do not close in on the one who is left
			continue
		var v: Vector2 = f.vel + f.kb_vel; var want := Vector2(clampf(v.x * 7.0 + f.facing * 6.0, -26.0, 26.0), clampf(v.y * 4.0, -16.0, 12.0))
		_look[f.index] = (_look.get(f.index, want) as Vector2).lerp(want, 0.06)
		var p: Vector2 = f.pos + Vector2(0, 9); var q := p + (_look[f.index] as Vector2)
		p.x = clampf(p.x, bounds.l + 8.0, bounds.r - 8.0); q.x = clampf(q.x, bounds.l + 8.0, bounds.r - 8.0); p.y = clampf(p.y, bounds.b + 8.0, bounds.t - 8.0); q.y = clampf(q.y, bounds.b + 8.0, bounds.t - 8.0)
		lo = lo.min(p).min(q); hi = hi.max(p).max(q); n += 1
	if n > 0:
		var asp := 16.0 / 9.0; var w := hi.x - lo.x + 74.0; var h := hi.y - lo.y + 52.0
		height = clampf(maxf(h, w / asp), least, NEAR_H if _close(sim) else MAX_H); center = (lo + hi) * 0.5 + Vector2(0, height * 0.045)
	var kc := 0.085
	if not focus.is_empty():
		center = focus.at; height = focus.height; kc = 0.34; focus.frames -= 1
		if focus.frames <= 0: focus = {}; _goal = height; _quiet = 0
	height = minf(height, minf(bounds.t - bounds.b, (bounds.r - bounds.l) * 9.0 / 16.0))
	if kc > 0.3: _h = lerpf(_h, height, 0.34); _vh = 0.0
	else: _zoom()
	_c = _c.lerp(center, kc)
	var hh := _h * 0.5; var hw := hh * 16.0 / 9.0
	_c.x = clampf(_c.x, minf(bounds.l + hw, 0.0), maxf(bounds.r - hw, 0.0)); _c.y = clampf(_c.y, minf(bounds.b + hh, 30.0), maxf(bounds.t - hh, 30.0))
	_sv += -_sh * 0.55 - _sv * 0.30; _sh += _sv; _sh = _sh.limit_length(9.0)
	roll = lerpf(roll, -_sh.x * 0.0016, 0.5); _place()

## Opens at once when somebody needs the room, closes in only after a quiet moment, and starts and stops softly.
func _zoom() -> void:
	if height >= _goal: _goal = height; _quiet = 0
	elif height < _goal * SLACK: _quiet += 1
	else: _quiet = 0
	var far := _goal > NEAR_H and height <= NEAR_H   # they have come back together: do not leave them small
	if _quiet > (6 if far else PATIENCE): _goal = height
	_vh = lerpf(_vh, (_goal - _h) * (0.115 if _goal > _h else (0.075 if _h > NEAR_H else 0.045)), 0.36); _h += _vh

## Everybody alive within a few steps of each other.
func _close(sim) -> bool:
	var a := Vector2(1e9, 1e9); var b := Vector2(-1e9, -1e9); var n := 0
	for f in sim.fighters:
		if not f.dead: a = a.min(f.pos); b = b.max(f.pos); n += 1
	return n > 1 and b.x - a.x < 45.0 and b.y - a.y < 30.0

func _place() -> void:
	var d := _h * S / (2.0 * tan(deg_to_rad(FOV_V * 0.5))); position = Vector3((_c.x + _sh.x) * S, (_c.y + _sh.y) * S, d); rotation = Vector3(0, 0, roll)

func snap(at: Vector2, h: float) -> void: _c = at; center = at; _h = h; height = h; _goal = h; _vh = 0.0; _quiet = 0; _place()
func view_center() -> Vector2: return _c
func view_height() -> float: return _h
## Pixels per u at the fight plane.
func px_per_u(screen_h: float) -> float: return screen_h / _h

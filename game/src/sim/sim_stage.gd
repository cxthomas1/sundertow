class_name SimStage
extends RefCounted
## Collision of one stage: solid ground blocks, one-way platforms, two ledges, blast zones.
## A surface is found by number: 0..999 = platform, -1 - i = ground block i, 1000 + article id = platform made by an article.

const ARTICLE_BASE := 1000

var id := ""
var raw := {}
var ground: Array = []           # [{x0, x1, y, y_bottom}]
var platforms: Array = []        # [{x0, x1, y, move?}]
var ledges: Array[Vector2] = [Vector2(-80, 0), Vector2(80, 0)]   # left, right, without the offset
var ledge_offset: Array[float] = [0.0, 0.0]                      # how far each ledge has moved inwards
var blast := {"l": -240.0, "r": 240.0, "t": 200.0, "b": -140.0}
var camera := {"l": -175.0, "r": 175.0, "t": 140.0, "b": -70.0}
var spawns: Array[Vector2] = []
var extra := {}                  # article id -> {x0, x1, y, owner}
var _moving := false

static func load_id(sid: String) -> SimStage:
	return from_dict(sid, JSON.parse_string(FileAccess.get_file_as_string("res://data/stages/%s.json" % sid)))

static func from_dict(sid: String, d: Dictionary) -> SimStage:
	var s := SimStage.new()
	s.id = sid
	s.raw = d
	for g: Dictionary in d.ground:
		s.ground.append({"x0": float(g.x0), "x1": float(g.x1), "y": float(g.y), "y_bottom": float(g.get("y_bottom", g.y - 60.0))})
	for p: Dictionary in d.get("platforms", []):
		var q := {"x0": float(p.x0), "x1": float(p.x1), "y": float(p.y), "vx": 0.0, "vy": 0.0}
		if p.get("move") != null: q.move = p.move; q.base = Vector3(q.x0, q.x1, q.y); s._moving = true
		s.platforms.append(q)
	s.ledges = [Vector2(s.ground[0].x0, s.ground[0].y), Vector2(s.ground[-1].x1, s.ground[-1].y)]
	for k in ["l", "r", "t", "b"]:
		s.blast[k] = float(d.blast[k])
		s.camera[k] = float(d.get("camera", s.camera)[k])
	for p in d.get("spawns", [[-40, 0], [40, 0], [-15, 0], [15, 0]]):
		s.spawns.append(Vector2(p.x, p.y) if p is Dictionary else FighterData.vec(p))
	return s

## Moving platforms: "move": {"dx", "dy", "period" (frames), "phase" (0..1)} swings around the given place.
func tick(frame: int) -> void:
	if not _moving: return
	for p: Dictionary in platforms:
		if not p.has("move"): continue
		var a := TAU * (float(frame) / float(p.move.get("period", 600)) + float(p.move.get("phase", 0.0)))
		var nx: float = p.base.x + sin(a) * float(p.move.get("dx", 0.0)); var ny: float = p.base.z + sin(a) * float(p.move.get("dy", 0.0))
		p.vx = nx - p.x0; p.vy = ny - p.y
		p.x0 = nx; p.x1 = nx + p.base.y - p.base.x; p.y = ny

func ledge(side: int) -> Vector2:
	return ledges[side] + Vector2(ledge_offset[0] if side == 0 else -ledge_offset[1], 0)

## Left end, right end and height of a ground block, with bitten ledges taken into account.
func block(i: int) -> Vector3:
	var g: Dictionary = ground[i]
	return Vector3(g.x0 + (ledge_offset[0] if i == 0 else 0.0), g.x1 - (ledge_offset[1] if i == ground.size() - 1 else 0.0), g.y)

## Span of a surface as (x0, x1, y). x0 > x1 means that it no longer exists.
func span(surface: int) -> Vector3:
	if surface < 0: return block(-1 - surface) if -1 - surface < ground.size() else Vector3(1, -1, 0)
	if surface >= ARTICLE_BASE:
		var e: Dictionary = extra.get(surface - ARTICLE_BASE, {})
		return Vector3(e.x0, e.x1, e.y) if not e.is_empty() else Vector3(1, -1, 0)
	var p: Dictionary = platforms[surface]
	return Vector3(p.x0, p.x1, p.y)

func carry(surface: int) -> Vector2:
	if surface < 0 or surface >= ARTICLE_BASE or not _moving: return Vector2.ZERO
	return Vector2(platforms[surface].vx, platforms[surface].vy)

## Highest surface at x at or below y (inclusive), as (surface, y). Surface -9999 = nothing there.
func below(x: float, y: float) -> Vector2:
	var best := Vector2(-9999, -1e9)
	for i in ground.size():
		var b := block(i)
		if x >= b.x and x <= b.y and b.z <= y + 0.01 and b.z > best.y: best = Vector2(-1 - i, b.z)
	for i in platforms.size():
		var p: Dictionary = platforms[i]
		if x >= p.x0 and x <= p.x1 and p.y <= y + 0.01 and p.y > best.y: best = Vector2(i, p.y)
	return best

## Which blast zone a point has left: "" when it is still inside.
func out_side(p: Vector2) -> String:
	if p.x < blast.l: return "left"
	if p.x > blast.r: return "right"
	if p.y > blast.t: return "top"
	if p.y < blast.b: return "bottom"
	return ""

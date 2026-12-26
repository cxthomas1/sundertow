class_name ScreenRoom
extends RefCounted
## What is free on the glass. A phone has a notch, round corners and two thumbs; the page around the game knows where (web/shell.js) and says so through WebLink.
## Everything is kept as a share of the picture, so it stays right at any size. Outside a browser everything is free.
## For HUD and menus: size(), safe() and hud() in the units of the 1080 high design (App and Hud draw in them).

static var _safe := [0.0, 0.0, 0.0, 0.0]          # left, top, right, bottom: here the phone itself is in the way
static var _thumbs := [0.0, 1.0]                  # between these two shares of the width no stick and no button stands in the lowest fifth of the picture
## Where the buttons stand now: name -> [x from the right, y from below, size] in points of a phone 390 points high, "stick" -> [x from the left, y from below, size]. Empty: the standard places. For the picture on the controls page.
static var places := {}
static var low := 0.0                             # so much of the height, from below, belongs to the buttons that reach into the picture: the main floor stays above it (MatchView.hud_share)
static var stamp := 0                             # counts the changes, so that others can see when to lay out again

## d: {"safe": [l, t, r, b], "thumbs": [from, to]} in shares of the width and height of the picture
static func take(d: Dictionary) -> void:
	var s: Array = d.get("safe", []); var t: Array = d.get("thumbs", [])
	if s.size() == 4: _safe = s.map(func(x: Variant) -> float: return clampf(float(x), 0.0, 0.2))
	if t.size() == 2 and float(t[1]) - float(t[0]) > 0.2: _thumbs = [clampf(float(t[0]), 0.0, 0.45), clampf(float(t[1]), 0.55, 1.0)]
	low = clampf(float(d.get("low", 0.0)), 0.0, 1.0); stamp += 1
static func reset() -> void: low = 0.0; _safe = [0.0, 0.0, 0.0, 0.0]; _thumbs = [0.0, 1.0]; stamp += 1

## What the window shows, in units: 1920 x 1080 or more on one of the two sides.
static func size(n: Node) -> Vector2: return n.get_viewport().get_visible_rect().size if n.is_inside_tree() else Vector2(1920, 1080)
## The part no notch, corner or home line covers.
static func safe(n: Node) -> Rect2:
	var s := size(n); return Rect2(s.x * float(_safe[0]), s.y * float(_safe[1]), s.x * (1.0 - float(_safe[0]) - float(_safe[2])), s.y * (1.0 - float(_safe[1]) - float(_safe[3])))
## The place of the HUD at the lower edge: between the thumbs, above the home line. Its lower end is the line the HUD stands on, the height is the lowest fifth.
static func hud(n: Node) -> Rect2:
	var s := size(n); var f := safe(n); var x0 := maxf(f.position.x, s.x * float(_thumbs[0])); var x1 := minf(f.end.x, s.x * float(_thumbs[1])); var y1 := s.y - s.y * float(_safe[3]) * HOME
	return Rect2(x0, y1 - s.y * 0.2, x1 - x0, s.y * 0.2)
## The thumbs on the glass? (then the HUD has to stay between them)
static func touched() -> bool: return float(_thumbs[0]) > 0.0 or float(_thumbs[1]) < 1.0
const HOME := 0.6                                 # the home line of an iPhone is thin: this part of its strip is enough room

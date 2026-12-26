class_name MoveGuide
extends RefCounted
## What the MOVES page shows, from JSON: data/ui/guide.json for everybody, data/fighters/<id>/guide.json for one fighter. A new fighter only adds its file.
## A row: {tab, slot, name, how, text, anim, move}. how is a list of words, drawn for the device in use by draw_how():
##   attack special jump shield grab        a button
##   side forward back up down              a direction
##   tilt:<direction> heavy:<direction>     a light or a heavy attack, in the way this device and the options do it
##   +                                      together, THEN = one after the other, any other word in capitals = said as it is

const SHARED := "res://data/ui/guide.json"
const WORDS := {"HOLD": "HOLD", "TAP": "BRIEFLY", "RUN": "RUN", "AIR": "IN AIR", "HELD": "IN GRAB"}
static var _cache := {}

static func _read(p: String) -> Dictionary:
	if not FileAccess.file_exists(p): return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if d is Dictionary: return d
	push_warning("cannot read " + p); return {}
static func own(id: String) -> Dictionary: return _read("res://data/fighters/%s/guide.json" % id)
static func select_pose(id: String) -> Dictionary: return own(id).get("select_pose", {})

static func tabs() -> Array: return _read(SHARED).get("tabs", [])
## All rows of a fighter in the order they are shown. Moves the fighter does not have are left out.
static func rows(id: String) -> Array:
	if _cache.has(id): return _cache[id]
	var out: Array = _read(SHARED).get("rows", []).duplicate(true); var extra: Array = own(id).get("rows", [])
	for e: Dictionary in extra:
		var old := out.filter(func(r: Dictionary) -> bool: return r.slot == e.slot)
		if old.is_empty(): out.append(e.duplicate(true))
		else: (old[0] as Dictionary).merge(e, true)
	var moves: Dictionary = FighterData.get_for(id).moves
	out = out.filter(func(r: Dictionary) -> bool: return moves.has(r.get("move", r.slot)) or (r.has("anim") and not r.has("move")))
	for r: Dictionary in out: r["move"] = r.get("move", r.slot if moves.has(r.slot) else ""); r["anim"] = r.get("anim", moves[r.move].get("anim", r.move) if r.move != "" else "idle")
	_cache[id] = out; return out
static func of_tab(id: String, tab: String) -> Array: return rows(id).filter(func(r: Dictionary) -> bool: return r.get("tab", "") == tab)

## First hit, length and damage of a move, [] if it does not hit by itself.
static func numbers(id: String, move: String) -> Array:
	if move == "": return []
	var m: Dictionary = FighterData.get_for(id).moves[move]; var first := 9999; var dmg := 0.0
	for h: Dictionary in m.get("hitboxes", []): first = mini(first, int(h.frames[0])); dmg = maxf(dmg, float(h.get("damage", 0.0)))
	if m.has("throw"): first = int(m.throw.get("release", 0)); dmg = float(m.throw.get("damage", 0.0))
	if m.has("ultimate"): first = int(m.ultimate.get("impact", 0)); dmg = float(m.get("stomp", {}).get("damage", 0.0))
	if m.has("grab"): first = int(m.grab.frames[0])
	return [first if first < 9999 else 0, int(m.total), dmg]

# ---------- how it is pressed
const DIRS := {"side": Vector2(1, 0), "forward": Vector2(1, 0), "back": Vector2(-1, 0), "up": Vector2(0, -1), "down": Vector2(0, 1)}
## The words of `how` for one device: tilts and heavies become what has to be pressed there. Entries: ["btn", action], ["dir", vector, far], ["swipe", vector] = over ATTACK, ["both"], ["then"], ["word", text].
static func resolve(how: Array, dev: String, dir_attack := 0) -> Array:
	var out := []; var keys := not dev.begins_with("pad") and dev != "touch"
	for w: String in how:
		var q := w.split(":")
		if q.size() == 2:
			var d: Vector2 = DIRS[q[1]]
			if q[0] == "heavy" and dev == "touch" and DeviceInput.touch_swipe: out.append(["swipe", d])
			elif q[0] == "tilt":
				if dir_attack == 1: out.append_array([["dir", d, 1.0], ["btn", "attack"]])
				elif keys: out.append_array([["btn", "soft"], ["dir", d, 1.0], ["btn", "attack"]])
				else: out.append_array([["dir", d, 0.4], ["btn", "attack"]])
			elif dir_attack == 2: out.append_array([["dir", d, 1.0], ["btn", "attack"]])
			elif dev.begins_with("pad"): out.append_array([["word", "R"], ["right", d]])          # the right stick
			else: out.append_array([["dir", d, 1.0], ["btn", "heavy"]])
		elif DIRS.has(w): out.append(["dir", DIRS[w], 1.0])
		elif w == "+": out.append(["both"])
		elif w == "THEN": out.append(["then"])
		elif w == w.to_upper(): out.append(["word", WORDS.get(w, w)])
		else: out.append(["btn", w])
	if dev == "touch" and DeviceInput.touch_swipe and how.size() == 3 and how[0] == "AIR" and DIRS.has(how[1]) and how[2] == "attack": return [out[0], ["swipe", DIRS[how[1]]]]          # the stick stays free to steer
	return [["btn", "ultimate"]] if dev == "touch" and out == [["btn", "attack"], ["both"], ["btn", "special"]] else out          # one thumb cannot press two buttons: the page has one for it

static func how_width(list: Array, dev: String, set_: GameSettings, h: float) -> float:
	var w := 0.0
	for e: Array in list: w += _w(e, dev, set_, h) + 8.0
	return maxf(0.0, w - 8.0)
static func _w(e: Array, dev: String, set_: GameSettings, h: float) -> float:
	match String(e[0]):
		"btn": return h if dev == "touch" or dev.begins_with("pad") else minf(118.0, UiParts.key_width(_code(e[1], dev, set_), h))
		"dir": return h if dev == "touch" or dev.begins_with("pad") else UiParts.key_width(_code(_dir(e[1]), dev, set_), h)
		"right": return h
		"swipe": return h * (1.45 if e[1].x != 0.0 else 1.05)
		"both": return 26.0
		"then": return 24.0
	return UiKit.width(e[1], UiParts.SMALL) + 8.0
static func _dir(d: Vector2) -> String: return ("right" if d.x > 0.0 else "left") if d.x != 0.0 else ("up" if d.y < 0.0 else "down")
static func _code(a: String, dev: String, set_: GameSettings) -> int: var l: Array = set_.get_map(dev).get(a, [0]); return l[0]
## Draws the list from x, on the middle line y. Returns the end.
static func draw_how(ci: CanvasItem, list: Array, dev: String, set_: GameSettings, at: Vector2, h: float, ink: Color) -> float:
	var x := at.x; var pad := dev.begins_with("pad"); var c := UiKit.INK
	for e: Array in list:
		var w := _w(e, dev, set_, h); var m := Vector2(x + w * 0.5, at.y)
		match String(e[0]):
			"btn":
				if dev == "touch": UiParts.touch_button(ci, e[1], m, h * 0.5, c)
				elif pad: UiParts.pad_button(ci, _code(e[1], dev, set_), m, h * 0.5, UiKit.TOMATO, c)
				else: UiParts.key(ci, _code(e[1], dev, set_), Vector2(x, at.y - h * 0.52), h, UiKit.PAPER if e[1] != "soft" else UiKit.PAPER2, w)
			"dir":
				if dev == "touch" or pad: UiParts.stick(ci, m, h * 0.5, e[1], e[2], c)
				else: UiParts.key(ci, _code(_dir(e[1]), dev, set_), Vector2(x, at.y - h * 0.52), h, UiKit.PAPER, w)
			"swipe": UiParts.swipe(ci, m, h, e[1], c)
			"right": UiParts.stick(ci, m, h * 0.5, e[1], 1.0, c)
			"both": UiParts.stroke(ci, m - Vector2(11, 0), m + Vector2(11, 0), 6.0, ink); UiParts.stroke(ci, m - Vector2(0, 11), m + Vector2(0, 11), 6.0, ink)
			"then": UiParts.arrow(ci, m, 11.0, 0.0, ink)
			_: UiKit.text(ci, e[1], Vector2(x, at.y + UiParts.SMALL * 0.5), UiParts.SMALL, ink, {"small": true})
		x += w + 8.0
	return x - 8.0

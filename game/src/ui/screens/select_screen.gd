extends UiScreen
## Who fights. Everybody taking part gets one slanted bay with the fighter standing in it at full size; places nobody has taken fold up into one narrow column of paper.
## Every person has an own cursor (a plate in the player's colour) and walks through the lines: own bay, CPUs, match rules. Left and right change, attack = ready, special = back.
const FLOOR := 786.0                     # the feet
const BAYS := 970.0                      # lower end of the bays
const JOIN_W := 330.0
const CROWD := 4
const FACE := {"yaw": 0.0, "pitch": 3.0, "roll": 0.0, "fov": 14.0}
static var kept: Array = []              # the crew of last time

var crew: Array = []                     # [{id, palette, dev, level, ready, row, touched, actor, f}], in the order of the match
var bays: HudPart; var names: HudPart; var lines: HudPart; var strip: HudPart; var band: HudPart
var all_f := -1                          # frames since everybody is ready
var msg := ""; var msg_f := 0

func _open(a: Dictionary) -> void:
	app.set_place(false); app.audio.play_music("menu"); app.hero.clear(); app.hero.visible = true; app.hero.position = app.hero.area.position
	bays = layer(_bays, true); names = layer(_names, true); lines = layer(_lines); strip = layer(_strip); band = layer(_band); band.visible = false
	if a.get("again", false): crew = _of_kept().filter(func(c: Dictionary) -> bool: return c.dev == "" or not c.dev.begins_with("pad") or int(c.dev.substr(3)) in Input.get_connected_joypads() or not app.auto)
	else: # from the menu: whoever pressed the button is in, against the CPUs of last time or one new one
		var d: String = a.get("dev", "kb"); d = app.half if d in ["kb", "mouse"] else d; var old := _of_kept(); var me := old.filter(func(c: Dictionary) -> bool: return c.dev == d)
		crew = old.filter(func(c: Dictionary) -> bool: return c.dev == "").slice(0, CROWD - 1); crew.push_front(me[0] if not me.is_empty() else _new(d))
		if crew.size() < 2: crew.append(_new("")); crew[1].touched = false
	if crew.is_empty(): crew = [_new(app.half), _new("")]
	for i in crew.size(): crew[i].palette = free_palette(crew[i].id, crew[i].palette, 1, crew[i], crew.slice(0, i))      # the first keeps his costume
	_place()
func _of_kept() -> Array: return kept.map(func(c: Dictionary) -> Dictionary: var n := _new(c.dev); n.id = c.id; n.palette = c.palette; n.level = c.level; return n)
func _new(d: String) -> Dictionary: return {"id": Roster.fighters()[0].id, "palette": 0, "dev": d, "level": 3, "ready": d == "", "row": "ready", "touched": true, "actor": null, "f": 0}
func close() -> void: super(); _remember(); app.hero.clear(); app.hero.add(Roster.fighters()[0].id, 0); app.hero.visible = false
func _remember() -> void: kept = crew.map(func(c: Dictionary) -> Dictionary: return {"id": c.id, "palette": c.palette, "dev": c.dev, "level": c.level})

# ---------- who is in
func people() -> Array: return crew.filter(func(c: Dictionary) -> bool: return c.dev != "")
func who(d: String) -> Dictionary:
	for c: Dictionary in crew: if c.dev == d: return c
	return {}
## Which person a press belongs to. Enter, Esc and the mouse belong to the person at the keyboard; so does the other half as long as nobody uses it.
func owner_of(e: Dictionary) -> Dictionary:
	var c := who(e.dev)
	if not c.is_empty() or e.dev.begins_with("pad"): return c
	var a := who("kb1"); var b := who("kb2")
	if e.dev in ["kb", "mouse"] and not a.is_empty() and not b.is_empty(): return who(app.half)
	if e.dev in ["kb", "mouse"] or e.act != "ok": 
		if not a.is_empty(): return a
		if not b.is_empty(): return b
	return people()[0] if e.dev == "mouse" and not people().is_empty() else {}
func free_palette(id: String, from: int, dir: int, me: Dictionary, others: Array = crew) -> int:
	var n: int = Roster.find(id).costumes; var used := others.filter(func(c: Dictionary) -> bool: return c != me and c.id == id).map(func(c: Dictionary) -> int: return c.palette)
	for i in n: var k := posmod(from + i * dir, n); if not k in used: return k
	return posmod(from, n)
func _unique(c: Dictionary) -> void: c.palette = free_palette(c.id, c.palette, 1, c)
func join(d: String) -> bool:
	if d in ["kb", "mouse"]: d = app.half
	if not who(d).is_empty(): return false
	var c := _new(d); var i := crew.size()
	for k in crew.size(): if crew[k].dev == "" and not crew[k].touched: i = k
	if i == crew.size() and i >= CROWD: # the house is full: a person takes the place of the last CPU
		for k in crew.size(): if crew[k].dev == "": i = k
		if i >= CROWD: _say("FOUR IS A FULL HOUSE"); return false
	if i < crew.size(): _drop(i); crew.insert(i, c)
	else: crew.append(c)
	# people first, so that player 1 and 2 are the two on the sofa
	var ppl := people(); crew = ppl + crew.filter(func(x: Dictionary) -> bool: return x.dev == ""); _unique(c); sound("lock"); _place(); return true
func add_cpu() -> void:
	if crew.size() >= CROWD: return
	var c := _new(""); crew.append(c); _unique(c); sound("lock"); _place()
func remove(i: int) -> void: _drop(i); sound("back"); _place()
func _drop(i: int) -> void:
	if crew[i].actor != null: app.hero.drop(crew[i].actor)
	crew.remove_at(i)
func can_start() -> bool: return crew.size() >= 2 and not people().is_empty() and people().all(func(c: Dictionary) -> bool: return c.ready)

# ---------- the lines a cursor walks through
func rows_of(c: Dictionary) -> Array:
	var many := Roster.fighters().size() > 1; var r := ["ready", "costume"]
	if many: r.append("fighter")
	for i in crew.size():
		if crew[i].dev != "": continue
		r.append("level:%d" % i); r.append("look:%d" % i); if many: r.append("who:%d" % i)
	if crew.size() < CROWD: r.append("add")
	return r + ["stocks", "time"] if not c.is_empty() else []

func press(e: Dictionary) -> bool:
	var c := owner_of(e)
	if c.is_empty(): return join(e.dev) if e.act in ["ok", "start"] else false
	if c.ready:
		if e.act == "back": c.ready = false; sound("back"); c.actor.play("idle"); _place(); return true
		if e.act in ["ok", "start"] and can_start() and all_f > 6: _start(); return true
		return false
	var rows := rows_of(c); var k := maxi(0, rows.find(c.row))
	match e.act:
		"up": c.row = rows[step(k, -1, rows.size())]; sound("move")
		"down": c.row = rows[step(k, 1, rows.size())]; sound("move")
		"left": _change(c, c.row, -1)
		"right": _change(c, c.row, 1)
		"start": _ready_up(c)
		"ok":
			if c.row == "add": add_cpu()
			else: _ready_up(c)
		"back":
			if c.row.contains(":"): remove(int(c.row.split(":")[1])); c.row = "add"
			elif people().size() > 1: remove(crew.find(c))
			else: sound("back"); app.go("menu", {"fresh": false})
		_: return false
	redraw(); return true

func _ready_up(c: Dictionary) -> void:
	c.ready = true; c.row = "ready"; c.f = 0; c.actor.play("win", 4.0); c.actor.flash = 0.8; sound("confirm")
	if crew.size() < 2: _say("ADD A SECOND FIGHTER"); c.ready = false; c.row = "add"; c.actor.play("idle"); sound("error")
	_place()
func _change(c: Dictionary, row: String, d: int) -> void:
	var q := row.split(":"); var o: Dictionary = crew[int(q[1])] if q.size() > 1 else c; o.touched = true; var was := str(o.palette, o.id, o.level, app.settings.v.stocks, app.settings.v.time_sec)
	match q[0]:
		"costume", "look": o.palette = free_palette(o.id, o.palette + d, d, o); o.actor.model.set_palette(o.palette); o.actor.flash = 0.7
		"fighter", "who":
			var ids := Roster.fighters().map(func(f: Dictionary) -> String: return f.id); o.id = ids[step(ids.find(o.id), d, ids.size())]; o.palette = free_palette(o.id, o.palette, 1, o); app.hero.drop(o.actor); o.actor = null; _place()
		"level": o.level = clampi(o.level + d, 1, 9)
		"stocks": app.settings.put("stocks", app.settings.v.stocks + d)
		"time": app.settings.put("time_sec", 0 if app.settings.v.time_sec > 0 else 420)
	sound("move" if was != str(o.palette, o.id, o.level, app.settings.v.stocks, app.settings.v.time_sec) else "error"); redraw()
func _say(s: String) -> void: msg = s; msg_f = 150; strip.queue_redraw()
func _start() -> void: _remember(); sound("start"); app.start_match(kept)

# ---------- picture
## The left border of bay k at height y. The last one is where the join column begins.
func edge(k: int, y: float) -> float:
	var n := crew.size(); var w := 1920.0 - (JOIN_W if n < CROWD else 0.0) + (70.0 if n < CROWD else 0.0)
	if k <= 0: return -10.0
	if k >= n and n == CROWD: return 1930.0
	return w * k / n + 46.0 * (1.0 - k / float(n)) + (442.0 - y) * 0.2
func mid(i: int, y: float) -> float: return (maxf(0.0, edge(i, y)) + minf(1920.0, edge(i + 1, y))) * 0.5
func color(i: int) -> Color: return UiKit.player(i, crew[i].dev == "")

func _place() -> void:
	var n := crew.size(); var ppm := 432.0 if n < 3 else 374.0; var h := 1080.0 / ppm; var v := FACE.duplicate(); v["dist"] = h * 0.5 / tan(deg_to_rad(7.0)); v["at"] = [0, (FLOOR - 540.0) / ppm, 0]; app.hero.look(v)
	for i in n:
		var c: Dictionary = crew[i]
		if c.actor == null: c.actor = app.hero.add(c.id, c.palette); c.actor.flash = 1.0; c.actor.f = i * 17.0
		c.actor.model.set_palette(c.palette); c.actor.facing = 1 if i == 0 or (n == 4 and i == 1) or (n == 3 and i == 1) else -1; c.actor.turn = -14.0 * c.actor.facing; c.actor.at = Vector3((lerpf(maxf(0.0, edge(i, 430.0)), minf(1920.0, edge(i + 1, 430.0)), 0.66 if n < 3 else (0.64 if n == 3 else 0.60)) - 960.0) / ppm, 0, 0); c.actor.aura = 1.0 if c.ready and c.dev != "" else 0.55
	if can_start() and all_f < 0: all_f = 0; band.visible = true; app.audio.play("call_ready"); app.input.clear()
	elif not can_start(): all_f = -1; band.visible = false
	for c: Dictionary in people(): if not c.row in rows_of(c): c.row = "ready"
	redraw(); _zones()

func _tick() -> void:
	for c: Dictionary in crew: c.f += 1
	if msg_f > 0:
		msg_f -= 1
		if msg_f == 0: strip.queue_redraw()
	if all_f >= 0:
		all_f += 1; band.position.x = UiKit.away(all_f, 6) * -2100.0
		if all_f == 6: sound("lock")

const ROWH := 76.0
func row_rect(i: int, r: int) -> Rect2:
	var y := FLOOR + 14.0 + r * (ROWH + 6.0); var l := maxf(30.0, edge(i, y + ROWH) + 30.0); var e := minf(1890.0, edge(i + 1, y + ROWH) - 14.0); return Rect2(l, y, e - l, ROWH)
func _zones() -> void:
	zones = []
	for i in crew.size():
		var cpu: bool = crew[i].dev == ""; zones.append([row_rect(i, 0), ["row", i, "look:%d" % i if cpu else "costume"]]); zones.append([row_rect(i, 1), ["row", i, "level:%d" % i if cpu else "ready"]])
		if cpu: zones.append([_cross(i), ["remove", i]])
		if Roster.fighters().size() > 1: zones.append([Rect2(edge(i, 200.0), 110.0, edge(i + 1, 200.0) - edge(i, 200.0), 200.0), ["row", i, "who:%d" % i if cpu else "fighter"]])
	if crew.size() < CROWD: zones.append([_add_rect(), ["add"]])
	zones.append([STOCKS, ["rule", "stocks"]]); zones.append([TIME, ["rule", "time"]])
	if can_start(): zones.append([Rect2(0, 370, 1920, 300), ["start"]])
func _cross(i: int) -> Rect2: return Rect2(minf(1920.0, edge(i + 1, 60.0)) - 96.0, 26.0, 66.0, 60.0)
func _add_rect() -> Rect2: return Rect2(1630, 838, 262, 104)
func hover(id: Variant, _p: Vector2) -> void:
	var c := owner_of({"dev": "mouse", "act": "any"}); if c.is_empty() or c.ready: return
	var row: String = "add" if id[0] == "add" else (id[1] if id[0] == "rule" else (id[2] if id[0] == "row" and (crew[id[1]] == c or crew[id[1]].dev == "") else ""))
	if row != "" and row != c.row and row in rows_of(c): c.row = row; sound("move"); redraw()
func click(id: Variant, p: Vector2) -> void:
	var c := owner_of({"dev": "mouse", "act": "any"})
	if id == null or c.is_empty(): return
	match id[0]:
		"start": _start()
		"add": add_cpu()
		"remove": if not c.ready: remove(id[1])
		"rule":
			if c.ready: return
			var q: Rect2 = STOCKS if id[1] == "stocks" else TIME; _change(c, id[1], -1 if p.x < q.get_center().x else 1)
		"row":
			if crew[id[1]].dev != "" and crew[id[1]] != c: return
			if id[2] == "ready":
				if c.ready: press({"act": "back", "dev": "mouse"})
				else: _ready_up(c)
			elif not c.ready:
				var r := row_rect(id[1], 1 if id[2].begins_with("level") else 0); _change(c, id[2], -1 if p.x < r.get_center().x else 1)

func _bays(ci: CanvasItem) -> void:
	UiKit.fill(ci, UiParts.p2([-10, -10, 1930, -10, 1930, 1090, -10, 1090]), UiKit.PAPER); var n := crew.size()
	if n < CROWD: UiParts.boot_drawing(ci, Vector2(1800, 110), 2.0, 4.0)
	for i in n:
		var c := color(i); var p := PackedVector2Array([Vector2(edge(i, -10), -10), Vector2(edge(i + 1, -10), -10), Vector2(edge(i + 1, BAYS), BAYS), Vector2(edge(i, BAYS), BAYS)]); UiKit.fill(ci, p, c)
		var m := mid(i, 442.0); var w := edge(i + 1, 442.0) - edge(i, 442.0); var ray := PackedVector2Array([Vector2(m + w * 0.02 + 190.0, -10), Vector2(edge(i + 1, -10), -10), Vector2(edge(i + 1, BAYS), BAYS), Vector2(m - w * 0.10 - 90.0, BAYS)])      # one saw cut of shade
		UiKit.fill(ci, ray, UiKit.shade(c, 0.13)); UiKit.fill(ci, PackedVector2Array([Vector2(edge(i, FLOOR - 26), FLOOR - 26), Vector2(edge(i + 1, FLOOR - 26), FLOOR - 26), Vector2(edge(i + 1, BAYS), BAYS), Vector2(edge(i, BAYS), BAYS)]), UiKit.shade(c, 0.36))      # the floor
	for i in range(1, n + (1 if n < CROWD else 0)): UiParts.stroke(ci, Vector2(edge(i, -10), -10), Vector2(edge(i, BAYS), BAYS), 12.0, UiKit.INK)

func _names(ci: CanvasItem) -> void:
	for i in crew.size():
		var f := Roster.find(crew[i].id); var c := color(i); var l := maxf(34.0, edge(i, 300.0) + 40.0); var r := minf(1890.0, edge(i + 1, 300.0) - 26.0); var cap := minf(146.0 if crew.size() < 3 else 84.0, (r - l) / UiKit.width(f.name, 1.0))
		UiKit.text(ci, f.name, Vector2(l, (118.0 if crew.size() < 3 else 104.0) + cap), cap, UiKit.PAPER, {"back": UiKit.INK, "back_w": 11.0, "drop": Vector2(5, 9)})
		var o := edge(i, 40.0) + 34.0 if i > 0 else 34.0; var cpu: bool = crew[i].dev == ""; var tag := "CPU" if cpu else "P%d" % (i + 1); var w := UiKit.width(tag, 38.0) + (54.0 if cpu else 150.0)
		UiKit.enamel(ci, UiKit.plate(Rect2(o, 24, w, 66), [0, 0, 0, 0], true, true), UiKit.INK, {"edge": 0.0, "lit": false}); UiKit.text(ci, tag, Vector2(o + 28, 76), 38.0, UiKit.PAPER if cpu else UiKit.light(c, 0.2))
		if not cpu: var pad: bool = crew[i].dev.begins_with("pad"); UiParts.device(ci, crew[i].dev, Vector2(o + w - 62, 57), 34.0, UiKit.INK if pad else UiKit.PAPER, UiKit.PAPER if pad else UiKit.INK)
		else: var x := _cross(i); UiKit.enamel(ci, UiKit.plate(x, [0, 0, 0, 0], true, true), UiKit.INK, {"edge": 0.0, "lit": false}); UiKit.text(ci, "×", Vector2(x.get_center().x, x.get_center().y + 19), 38.0, UiKit.PAPER, {"align": 0.5})

## Marks of every cursor on this line: list of player numbers.
func _on(row: String, i := -1) -> Array:
	var out := []
	for k in crew.size(): var c: Dictionary = crew[k]; if c.dev != "" and not c.ready and c.row == row and (i < 0 or i == k): out.append(k)
	return out
func _line(ci: CanvasItem, r: Rect2, on: Array, base: Color) -> Color:
	var col := color(on[0]) if not on.is_empty() else base
	if on.is_empty(): UiKit.fill(ci, UiKit.plate(r, [0, 0, 0, 0], true, true), base); return UiKit.PAPER if base.get_luminance() < 0.3 else UiKit.INK
	UiKit.enamel(ci, UiKit.plate(r, [0, 0, 0, 0], true, true), UiKit.PAPER, {"edge": 8.0, "lit": false})
	for k in on.size(): var w := 26.0; UiKit.fill(ci, UiKit.plate(Rect2(r.position.x + k * w, r.position.y, w + 23.0 * r.size.y / 76.0, r.size.y), [0, 0, 0, 0], true, true), color(on[k]))
	return UiKit.INK if col != Color.BLACK else UiKit.INK
func _lines(ci: CanvasItem) -> void:
	for i in crew.size():
		var c: Dictionary = crew[i]; var cpu: bool = c.dev == ""; var f := Roster.find(c.id); var r := row_rect(i, 0); var on := _on("look:%d" % i) if cpu else _on("costume", i); var dark := UiKit.INK2 if cpu else UiKit.shade(color(i), 0.62); var ink := _line(ci, r, on, dark)
		var cx := r.get_center().x + 6.0; var names_: Array = f.costume_names; var word: String = names_[c.palette] if c.palette < names_.size() and names_[c.palette] != "" else "COSTUME %d" % (c.palette + 1); var cap := minf(34.0, 34.0 * (r.size.x - 190.0) / UiKit.width(word, 34.0))
		UiKit.text(ci, word, Vector2(cx, r.position.y + 38.0 + cap * 0.5), maxf(28.0, cap), ink, {"align": 0.5, "max_w": r.size.x - 172.0})
		if not c.ready or cpu: UiParts.pager(ci, Vector2(r.position.x + 66, r.get_center().y), Vector2(r.end.x - 42, r.get_center().y), 15.0, ink)
		r = row_rect(i, 1)
		if cpu:
			ink = _line(ci, r, _on("level:%d" % i), dark); var wide := r.size.x > 520.0; var s := "LEVEL %d" % c.level; UiKit.text(ci, s, Vector2(r.position.x + 104 if wide else cx, r.position.y + 55), 34.0, ink, {"align": 0.0 if wide else 0.5}); UiParts.pager(ci, Vector2(r.position.x + 66, r.get_center().y), Vector2(r.end.x - 42, r.get_center().y), 15.0, ink, c.level > 1, c.level < 9)
			if wide:
				var x0 := r.position.x + 104 + UiKit.width("LEVEL 9", 34.0) + 40.0; var gap := (r.end.x - 90.0 - x0) / 8.0
				for k in 9:
					if k < c.level: UiKit.bolt(ci, Vector2(x0 + k * gap, r.get_center().y), 14.0, -0.4 + k * 0.5, 3.0)
					else: UiKit.hole(ci, Vector2(x0 + k * gap, r.get_center().y), 12.0)
		elif c.ready:
			UiKit.enamel(ci, UiKit.plate(r, [0, 0, 0, 0], true, true), UiKit.TOMATO if color(i) != UiKit.PLAYER[0] else UiKit.INK2, {"edge": 8.0, "lit": false}); UiKit.bolt(ci, Vector2(cx - UiKit.width("READY", 42.0) * 0.5 - 34.0, r.get_center().y), 21.0, 0.3, 4.0); UiKit.text(ci, "READY", Vector2(cx + 14.0, r.position.y + 59), 42.0, UiKit.PAPER, {"align": 0.5})
		else:
			on = _on("ready", i); ink = _line(ci, r, on, dark); var ic := app.icon("ok", c.dev); var s := "READY"; var w := UiKit.width(s, 36.0) + 14.0; var kw := 52.0 if ic[0].pad else UiParts.key_width(ic[0].code, 52.0); var x := cx - (w + kw) * 0.5
			if ic[0].pad: UiParts.pad_button(ci, ic[0].code, Vector2(x + 25, r.get_center().y), 26.0, UiKit.TOMATO, UiKit.INK if not on.is_empty() else UiKit.INK2)
			else: UiParts.key(ci, ic[0].code, Vector2(x, r.get_center().y - 29.0), 52.0)
			UiKit.text(ci, s, Vector2(x + kw + 14.0, r.position.y + 56), 36.0, ink)

const STOCKS := Rect2(24, 987, 536, 76)
const TIME := Rect2(574, 987, 384, 76)
func _strip(ci: CanvasItem) -> void:
	UiKit.fill(ci, UiParts.p2([-10, BAYS, 1930, BAYS, 1930, 1090, -10, 1090]), UiKit.INK); var v := app.settings.v
	var ink := _line(ci, STOCKS, _on("stocks"), UiKit.INK2); UiKit.text(ci, "BOLTS", Vector2(STOCKS.position.x + 98, 1042), 34.0, ink); var x := STOCKS.position.x + 98 + UiKit.width("BOLTS", 34.0) + 40.0; UiParts.pager(ci, Vector2(STOCKS.position.x + 66, 1025), Vector2(STOCKS.end.x - 42, 1025), 15.0, ink, v.stocks > 1, v.stocks < 5)
	for k in 5:
		if k < v.stocks: UiKit.bolt(ci, Vector2(x + k * 40.0, 1025), 17.0, -0.4 + k * 0.5, 3.0)
		else: UiKit.hole(ci, Vector2(x + k * 40.0, 1025), 13.0)
	ink = _line(ci, TIME, _on("time"), UiKit.INK2); UiKit.text(ci, "TIME 7:00" if v.time_sec > 0 else "NO TIME LIMIT", Vector2(TIME.get_center().x + 8, 1042), 34.0, ink, {"align": 0.5, "max_w": 226.0}); UiParts.pager(ci, Vector2(TIME.position.x + 66, 1025), Vector2(TIME.end.x - 42, 1025), 15.0, ink)
	if msg_f > 0: UiKit.text(ci, msg, Vector2(1880, 1042), 34.0, UiKit.BRASS_HI, {"align": 1.0})
	var me := owner_of({"dev": app.dev, "act": "any"}); if me.is_empty() and not people().is_empty(): me = people()[0]
	if not me.is_empty():
		var back := "BACK"; if me.ready: back = "NOT READY"
		elif String(me.row).contains(":"): back = "REMOVE"
		elif people().size() > 1: back = "LEAVE"
		if msg_f > 0: pass
		elif me.ready:
			var late := people().filter(func(c: Dictionary) -> bool: return not c.ready); UiParts.prompts(ci, Vector2(1890, 1025), [[[], "WAITING FOR P%d" % (crew.find(late[0]) + 1)], [app.icon("back", me.dev), back]] if not late.is_empty() else [[app.icon("ok", me.dev), "FIGHT"], [app.icon("back", me.dev), back]], UiKit.PAPER, 1.0)
		else: UiParts.prompts(ci, Vector2(1890, 1025), [[_dirs(me.dev), "CHOOSE"]] + ([[app.icon("ok", me.dev), "ADD"]] if me.row == "add" else []) + [[app.icon("back", me.dev), back]], UiKit.PAPER, 1.0)
	# the column of the empty places
	if crew.size() >= CROWD: return
	var y := 462.0; UiKit.text(ci, "JOIN", Vector2(1800, 430), 62.0, UiKit.TOMATO, {"align": 0.5})
	for d: String in ["kb1", "kb2", "pad"]:
		if not who(d).is_empty(): continue
		var dev_ := d if d != "pad" else "pad0"; var cx := 1790.0 - (y - 462.0) * 0.2; UiParts.device(ci, dev_, Vector2(cx - 50, y + 34), 48.0, UiKit.PAPER); var ic: Dictionary = app.icon("ok", dev_)[0]
		if ic.pad: UiParts.pad_button(ci, ic.code, Vector2(cx + 52, y + 34), 30.0, UiKit.TOMATO)
		else: UiParts.key(ci, ic.code, Vector2(cx + 22, y + 4), 58.0, UiKit.PAPER, 0.0)
		y += 104.0
	var r := _add_rect(); var on := _on("add"); if on.is_empty(): UiKit.enamel(ci, UiKit.plate(r, [0, 0, 0, 0], true, true), UiKit.PAPER, {"edge": 6.0, "lit": false})
	else: _line(ci, r, on, UiKit.PAPER)
	UiKit.text(ci, "+ CPU", Vector2(r.get_center().x + 6, r.position.y + 70), 42.0, UiKit.INK, {"align": 0.5})
func _dirs(d: String) -> Array:
	if d.begins_with("pad"): return [{"code": JOY_BUTTON_LEFT_STICK, "pad": true}]
	var m := app.settings.get_map(d); return [{"code": m.up[0], "pad": false}, {"code": m.left[0], "pad": false}, {"code": m.down[0], "pad": false}, {"code": m.right[0], "pad": false}]

func _band(ci: CanvasItem) -> void:
	var s := HudBanner.SAW; var c := Vector2(960, 520); var u := Vector2(1, -s).normalized(); var q := u.orthogonal(); UiKit.enamel(ci, PackedVector2Array([c - u * 1100 + q * -118, c + u * 1100 + q * -118, c + u * 1100 + q * 118, c - u * 1100 + q * 118]), UiKit.TOMATO, {"edge": 11.0, "lit": false})
	UiKit.text(ci, "FIGHT!", c + Vector2(-190, 74), 156.0, UiKit.PAPER, {"align": 0.5, "back": UiKit.INK, "back_w": 12.0, "drop": Vector2(6, 10)}); var p: Dictionary = people()[0] if not people().is_empty() else {"dev": "kb1"}; var ic := app.icon("ok", p.dev)[0] as Dictionary; var x := c.x + 330.0; var y := c.y - 34.0
	UiKit.text(ci, "PRESS", Vector2(x, y + 48), 44.0, UiKit.PAPER); x += UiKit.width("PRESS", 44.0) + 26.0
	if ic.pad: UiParts.pad_button(ci, ic.code, Vector2(x + 44, y + 24), 44.0, UiKit.PAPER)
	else: UiParts.key(ci, ic.code, Vector2(x, y - 18), 82.0)

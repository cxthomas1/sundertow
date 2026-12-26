extends UiScreen
## Who fights. Everybody taking part gets one slanted bay, a drawing with the fighter standing in it. The player's colour is only on the band and the plates.
## A person walks through lines: own bay, CPUs, rules. Left and right change, attack = go, special = back. A finger or the mouse presses the plates themselves.
## Alone: the large plate with FIGHT stands there from the start, one press locks all bays and the match begins. Several people: READY locks the own bay, and when all are shut the large plate rises from below.
## With more than one fighter a rail of plates under the bays shows them all. In training the second bay is the dummy.
const JOIN_W := 330.0
const CROWD := 4
const FACE := {"yaw": 0.0, "pitch": 3.0, "roll": 0.0, "fov": 14.0}
const SHUT := 20                         # frames from the last press to the match, when one person plays alone
const LOW := 929.0                       # the line of the rules
const STOCKS := Rect2(28, LOW, 380, TAP); const TIME := Rect2(431, LOW, 250, TAP); const STAGE := Rect2(704, LOW, 300, TAP); const MOVES := Rect2(1027, LOW, 220, TAP); const DUMMY := Rect2(28, LOW, 653, TAP)
const GO := Rect2(1290, 911, 602, 141)
const DUMMY_WORDS := ["STANDS", "SHIELDS", "JUMPS", "ATTACKS"]
static var kept: Array = []              # the crew of last time
static var _poses := {}

var crew: Array = []                     # [{id, palette, dev, level, ready, row, touched, actor, f, shut}], in the order of the match
var training := false
var bays: HudPart; var names: HudPart; var lines: HudPart; var strip: HudPart; var call_: HudPart
var all_f := -1                          # frames since everybody is ready
var go_f := -1                           # frames since the last press, one person alone
var msg := ""; var msg_f := 0

func _open(a: Dictionary) -> void:
	training = a.get("training", false); app.set_place(false); app.audio.play_music("menu"); app.hero.clear(); app.hero.visible = true; app.hero.position = app.hero.area.position
	bays = layer(_bays, true); names = layer(_names, true); lines = layer(_lines); strip = layer(_strip); call_ = layer(_call)
	if a.get("again", false): crew = _of_kept().filter(func(c: Dictionary) -> bool: return c.dev == "" or not c.dev.begins_with("pad") or int(c.dev.substr(3)) in Input.get_connected_joypads() or not app.auto)
	else: # from the menu: whoever pressed the button is in, against the CPUs of last time or one new one
		var d := _seat(a.get("dev", "kb")); var old := _of_kept(); var me := old.filter(func(c: Dictionary) -> bool: return c.dev == d)
		crew = old.filter(func(c: Dictionary) -> bool: return c.dev == "").slice(0, CROWD - 1); crew.push_front(me[0] if not me.is_empty() else _new(d))
		if crew.size() < 2: crew.append(_new("")); crew[1].touched = false
	if crew.is_empty(): crew = [_new(app.half), _new("")]
	if training:
		crew = people().slice(0, 1) + crew.filter(func(c: Dictionary) -> bool: return c.dev == "").slice(0, 1)
		if crew.is_empty() or crew[0].dev == "": crew.push_front(_new(app.half))
		if crew.size() < 2: crew.append(_new(""))
	for i in crew.size(): crew[i].palette = free_palette(crew[i].id, crew[i].palette, 1, crew[i], crew.slice(0, i))      # the first keeps his costume
	_place()
## The seat a device sits on: the keyboard is one seat until a second person comes to it.
func _seat(d: String) -> String: return app.half if d in ["kb", "mouse"] else d
func _of_kept() -> Array: return kept.map(func(c: Dictionary) -> Dictionary: var n := _new(c.dev); n.id = c.id; n.palette = c.palette; n.level = c.level; return n)
func _new(d: String) -> Dictionary: return {"id": Roster.fighters()[0].id, "palette": 0, "dev": d, "level": 3, "ready": d == "", "row": "ready", "touched": true, "actor": null, "f": 0, "shut": -1}
func close() -> void: super(); _remember(); app.hero.clear(); app.hero.add(Roster.fighters()[0].id, 0); app.hero.visible = false
func _remember() -> void: kept = crew.map(func(c: Dictionary) -> Dictionary: return {"id": c.id, "palette": c.palette, "dev": c.dev, "level": c.level})
func cover(on: bool) -> void: super(on); app.hero.visible = not on

# ---------- who is in
func people() -> Array: return crew.filter(func(c: Dictionary) -> bool: return c.dev != "")
func alone() -> bool: return people().size() == 1
func who(d: String) -> Dictionary:
	for c: Dictionary in crew: if c.dev == d: return c
	return {}
## Which person a press belongs to. Enter, Esc, the mouse and a finger belong to the person at the keyboard; so does the right half as long as nobody uses it.
func owner_of(e: Dictionary) -> Dictionary:
	var c := who(e.dev)
	if not c.is_empty() or e.dev.begins_with("pad"): return c
	if e.dev in ["kb", "mouse", "touch"] and app.input.split and not who(app.half).is_empty(): return who(app.half)
	if e.dev != "kb2" or e.act != "ok":
		for d: String in ["solo", "kb1", "kb2", "touch"]: if not who(d).is_empty(): return who(d)
	return people()[0] if e.dev in ["mouse", "touch"] and not people().is_empty() else {}
func free_palette(id: String, from: int, dir: int, me: Dictionary, others: Array = crew) -> int:
	var n: int = Roster.find(id).costumes; var used := others.filter(func(c: Dictionary) -> bool: return c != me and c.id == id).map(func(c: Dictionary) -> int: return c.palette)
	for i in n: var k := posmod(from + i * dir, n); if not k in used: return k
	return posmod(from, n)
func _unique(c: Dictionary) -> void: c.palette = free_palette(c.id, c.palette, 1, c)
func join(d: String) -> bool:
	d = _seat(d)
	if training or not who(d).is_empty(): return false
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
## Two people at one keyboard: each gets a half. One person: the whole of it. The person alone who takes another device in hand keeps the place.
func _keyboard() -> void:
	var l := who("kb1"); var r := who("kb2"); var one := who("solo")
	if not one.is_empty() and not r.is_empty(): one.dev = "kb1"; l = one
	elif not l.is_empty() and r.is_empty(): l.dev = "solo"; app.half = "solo"
	var two := not l.is_empty() and not r.is_empty()
	if app.input.split != two: app.input.split = two; app.input.clear()

# ---------- the lines a cursor walks through
func many() -> bool: return Roster.fighters().size() > 1
func rows_of(c: Dictionary) -> Array:
	var r := ["fighter"] if many() else []; r.append_array(["costume", "ready"])
	for i in crew.size():
		if crew[i].dev != "": continue
		if many(): r.append("who:%d" % i)
		if not training: r.append("level:%d" % i)
		r.append("look:%d" % i)
	if training: r.append("dummy")
	elif crew.size() < CROWD: r.append("add")
	if not training: r.append_array(["stocks", "time"])
	if Roster.stages().size() > 1: r.append("stage")
	return r + ["moves"] if not c.is_empty() else []

func press(e: Dictionary) -> bool:
	if go_f >= 0: return false
	var c := owner_of(e)
	if c.is_empty(): return join(e.dev) if e.act in ["ok", "start"] else false
	if alone() and e.dev in ["solo", "touch"] and c.dev in ["solo", "touch"] and c.dev != e.dev: c.dev = e.dev          # from the screen to the keys, or back
	if c.ready:
		if e.act == "back": c.ready = false; c.shut = -1; sound("back"); _stand(c); _place(); return true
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
			elif c.row == "moves": _moves(c)
			else: _ready_up(c)
		"back":
			if c.row.contains(":") and not training and e.dev != "touch" and e.dev != "mouse": remove(int(c.row.split(":")[1])); c.row = "add" if "add" in rows_of(c) else "ready"
			elif people().size() > 1: remove(crew.find(c))
			else: sound("back"); app.go("menu", {"fresh": false})
		_: return false
	redraw(); return true

func _ready_up(c: Dictionary) -> void:
	if crew.size() < 2: _say("ADD A SECOND FIGHTER"); c.row = "add"; sound("error"); redraw(); return
	c.ready = true; c.row = "ready"; c.f = 0; c.shut = 0; c.actor.play("win", 32.0); c.actor.flash = 0.8; sound("confirm")
	if alone(): go_f = 0; app.audio.play("call_ready")
	_place()
func _moves(c: Dictionary) -> void: var i := _focus(c); sound("panel"); app.push("moves", {"id": crew[i].id, "palette": crew[i].palette})
## The bay the rail of fighters belongs to: the one the cursor is in.
func _focus(c: Dictionary) -> int: return clampi(int(String(c.row).split(":")[1]), 0, crew.size() - 1) if String(c.row).contains(":") else crew.find(c)
func _set_fighter(o: Dictionary, id: String) -> void:
	if o.id == id: return
	o.id = id; o.palette = free_palette(id, 0, 1, o); app.hero.drop(o.actor); o.actor = null; _place()
func _change(c: Dictionary, row: String, d: int) -> void:
	var q := row.split(":"); var o: Dictionary = crew[int(q[1])] if q.size() > 1 else c; o.touched = true; var v := app.settings.v; var was := str(o.palette, o.id, o.level, v.stocks, v.time_sec, v.stage, v.dummy)
	match q[0]:
		"costume", "look": o.palette = free_palette(o.id, o.palette + d, d, o); o.actor.model.set_palette(o.palette); o.actor.flash = 0.7
		"fighter", "who": var ids := Roster.fighters().map(func(f: Dictionary) -> String: return f.id); _set_fighter(o, ids[step(ids.find(o.id), d, ids.size())])
		"level": o.level = clampi(o.level + d, 1, 9)
		"stocks": app.settings.put("stocks", v.stocks + d)
		"time": app.settings.put("time_sec", 0 if v.time_sec > 0 else 420)
		"stage": app.settings.put("stage", step(v.stage, d, Roster.stages().size() + 1))
		"dummy": app.settings.put("dummy", step(v.dummy, d, 4))
	sound("move" if was != str(o.palette, o.id, o.level, v.stocks, v.time_sec, v.stage, v.dummy) else "error"); redraw()
func _say(s: String) -> void: msg = s; msg_f = 150; strip.queue_redraw()
func _start() -> void: _remember(); sound("start"); app.start_match(kept, 150, training)

# ---------- where things are
func low() -> float: return 738.0 if many() else 902.0          # lower end of the bays
func column() -> bool: return crew.size() < CROWD and not training
## The left border of bay k at height y. The last one is where the join column begins.
func edge(k: int, y: float) -> float:
	var n := crew.size(); var w := 1920.0 - (JOIN_W - 70.0 if column() else 0.0)
	if k <= 0: return -600.0
	if k >= n and not column(): return 2520.0
	return w * k / n + 46.0 * (1.0 - k / float(n)) + (442.0 - y) * 0.2
func left(i: int, y: float) -> float: return maxf(0.0, edge(i, y))
func right(i: int, y: float) -> float: return minf(1920.0, edge(i + 1, y))
func color(i: int) -> Color: return UiKit.player(i, crew[i].dev == "")
## Two bays: the lines stand left of the fighter. More: they stand in front of the legs.
func wide() -> bool: return crew.size() < 3
## Line r of bay i, counted from below: 0 = the lowest.
func line_rect(i: int, r: int) -> Rect2:
	var y := low() - 20.0 - TAP - r * (TAP + GAP); var l := maxf(28.0, edge(i, y) + 34.0); var e := minf(1892.0, edge(i + 1, y + TAP) - 20.0); return Rect2(l, y, minf(e - l, 460.0) if wide() else e - l, TAP)
## The lines a bay has, from below: [[row, rect], ...]
func lines_of(i: int) -> Array:
	if crew[i].dev == "": return [["look:%d" % i, line_rect(i, 0)]] + ([["level:%d" % i, line_rect(i, 1)]] if not training else [])
	return [["costume", line_rect(i, 0)]] if alone() else [["ready", line_rect(i, 0)], ["costume", line_rect(i, 1)]]
func _cross(i: int) -> Rect2: return Rect2(right(i, 151.0) - TAP - 24.0, 28.0, TAP, TAP)
func _add_rect() -> Rect2: return Rect2(1612, low() - 20.0 - TAP, 280, TAP)
func tile(k: int) -> Rect2: var n := Roster.fighters().size(); var w := clampf((1864.0 - GAP * (n - 1)) / n, TAP, 186.0); return Rect2(28.0 + k * (w + GAP), 762.0, w, TAP)

func _stand(c: Dictionary) -> void:
	if not _poses.has(c.id): _poses[c.id] = MoveGuide.select_pose(c.id)
	var p: Dictionary = _poses[c.id]; var lib: AnimLibrary = c.actor.lib
	if p.is_empty() or not lib.poses.has(p.get("base", "stand")): c.actor.play("idle", c.actor.f); return
	var q: Dictionary = lib.poses[p.get("base", "stand")].duplicate(true); q.merge(p, true); c.actor.hold(q)

func _place() -> void:
	_keyboard(); var n := crew.size(); var tall := low() - (74.0 if many() else 92.0) if wide() else low() + (-104.0 if many() else 30.0); var feet := low() - 22.0 if wide() else 152.0 + tall      # more than two: from the hair down to the knees, below the tag, and the chin above the name
	var ppm := tall / 1.76; var v := FACE.duplicate(); v["dist"] = app.hero.area.size.y / ppm * 0.5 / tan(deg_to_rad(7.0)); v["at"] = [0, (feet - 540.0) / ppm, 0]; app.hero.look(v)
	for i in n:
		var c: Dictionary = crew[i]
		if c.actor == null: c.actor = app.hero.add(c.id, c.palette); c.actor.flash = 1.0; c.actor.f = i * 17.0; _stand(c)
		c.actor.model.set_palette(c.palette); c.actor.facing = 1 if i < maxi(1, n / 2) else -1; c.actor.turn = -14.0 * c.actor.facing; c.actor.aura = 1.0 if c.shut >= 0 else 0.0
		var x := (line_rect(i, 0).end.x + right(i, low() - 260.0)) * 0.5 if wide() else (left(i, 430.0) + right(i, 430.0)) * 0.5; c.actor.at = Vector3((x - 960.0) / ppm, 0, 0)
	if can_start() and not alone() and all_f < 0:
		all_f = 0; app.audio.play("call_ready"); app.input.clear()
		for c: Dictionary in crew: if c.dev == "": c.shut = 0
	elif not can_start():
		all_f = -1
		for c: Dictionary in crew: if c.dev == "": c.shut = -1
	if go_f == 0: for c: Dictionary in crew: c.shut = 0
	for c: Dictionary in people(): if not c.row in rows_of(c): c.row = "ready"
	redraw(); _zones(); _move_call()

func _tick() -> void:
	var moves := false
	for c: Dictionary in crew:
		c.f += 1
		if c.shut >= 0 and c.shut < 24: c.shut += 1; moves = true
		if c.shut == 7: sound("lock")
	if moves: lines.queue_redraw()
	if msg_f > 0:
		msg_f -= 1
		if msg_f == 0: strip.queue_redraw()
	if all_f >= 0: all_f += 1
	if go_f >= 0:
		go_f += 1
		if go_f == SHUT: _start()
	_move_call()
	if app.dev == "touch" and t % 6 == 0 and t % 90 < 24: call_.queue_redraw()
## The large plate comes straight up from below.
func _move_call() -> void:
	var f := 99 if alone() else all_f - 12; call_.visible = f >= 0; call_.position.y = UiKit.away(f, 7) * 260.0 - UiKit.knock(f - 7) * 9.0
	if f == 7 and not alone(): sound("lock")

func _zones() -> void:
	zones = []; var me := owner_of({"dev": "mouse", "act": "any"})
	if many(): for i in crew.size(): zones.append([PackedVector2Array([Vector2(edge(i, 0), 0), Vector2(edge(i + 1, 0), 0), Vector2(edge(i + 1, low()), low()), Vector2(edge(i, low()), low())]), ["bay", i]])
	for i in crew.size():
		for l: Array in lines_of(i):
			if l[0] == "ready": zones.append([l[1], ["ready", i]]); continue
			for s in 2: zones.append([UiParts.ends(l[1])[s], ["row", i, l[0], s * 2 - 1]])
		if crew[i].dev == "" and not training: zones.append([_cross(i), ["remove", i]])
	if column(): zones.append([_add_rect(), ["add"]])
	if many(): for k in Roster.fighters().size(): zones.append([tile(k), ["tile", k]])
	if training: for s in 2: zones.append([UiParts.ends(DUMMY)[s], ["rule", "dummy", s * 2 - 1]])
	else:
		for s in 2: zones.append([UiParts.ends(STOCKS)[s], ["rule", "stocks", s * 2 - 1]])
		zones.append([TIME, ["rule", "time", 1]])
	if Roster.stages().size() > 1: zones.append([STAGE, ["rule", "stage", 1]])
	zones.append([MOVES, ["moves"]])
	if alone() or can_start(): zones.append([GO, ["go"]])
	if me.is_empty(): zones = []
func hover(id: Variant, _p: Vector2) -> void:
	var c := owner_of({"dev": "mouse", "act": "any"}); if c.is_empty() or c.ready: return
	var row := ""
	match id[0]:
		"add", "moves": row = id[0]
		"go": row = "ready"
		"rule": row = id[1]
		"row": row = id[2] if crew[id[1]] == c or crew[id[1]].dev == "" else ""
		"ready": row = "ready" if crew[id[1]] == c else ""
	if row != "" and row != c.row and row in rows_of(c): c.row = row; sound("move"); redraw()
func click(id: Variant, _p: Vector2) -> void:
	var c := owner_of({"dev": app.dev if app.dev == "touch" else "mouse", "act": "any"})
	if id == null or c.is_empty() or go_f >= 0: return
	if app.dev == "touch" and alone() and c.dev == "solo": c.dev = "touch"
	match id[0]:
		"go":
			if not alone(): _start()
			elif not c.ready: _ready_up(c)
		"ready":
			if crew[id[1]] != c: return
			if c.ready: press({"act": "back", "dev": c.dev})
			else: _ready_up(c)
	if c.ready: return
	match id[0]:
		"add": add_cpu()
		"moves": _moves(c)
		"remove": remove(id[1])
		"rule": _change(c, id[1], id[2])
		"row": if crew[id[1]].dev == "" or crew[id[1]] == c: _change(c, id[2], id[3])
		"tile": _set_fighter(crew[_focus(c)], Roster.fighters()[id[1]].id); sound("confirm")
		"bay":
			if crew[id[1]].dev == "": c.row = "who:%d" % id[1]
			elif crew[id[1]] == c: c.row = "fighter"
			else: return
			sound("move"); redraw()

# ---------- picture
func _bays(ci: CanvasItem) -> void:
	UiKit.fill(ci, UiParts.all(), UiKit.SHEET); var n := crew.size(); var b := low()
	for i in n:
		var cpu: bool = crew[i].dev == ""; var look: Dictionary = UiKit.BAY_CPU if cpu else UiKit.BAY; var face: Color = look.face; var line: Color = look.line; var dark: Color = look.low
		var quad := func(y0: float, y1: float, a := 0.0, z := 0.0) -> PackedVector2Array: return PackedVector2Array([Vector2(edge(i, y0) + a, y0), Vector2(edge(i + 1, y0) - z, y0), Vector2(edge(i + 1, y1) - z, y1), Vector2(edge(i, y1) + a, y1)])
		UiKit.fill(ci, quad.call(-400.0, b), face)
		var x := lerpf(left(i, 330.0), right(i, 330.0), 0.52); UiParts.orbits(ci, Vector2(x, b * 0.46), 440.0 if wide() else 270.0, 4.0, line)
		UiKit.fill(ci, quad.call(b - 62.0, b), dark); UiParts.stroke(ci, Vector2(edge(i, b - 62.0), b - 62.0), Vector2(edge(i + 1, b - 62.0), b - 62.0), 4.0, line)          # the floor
		if i > 0: UiKit.fill(ci, PackedVector2Array([Vector2(edge(i, -400), -400), Vector2(edge(i, -400) + 24.0, -400), Vector2(edge(i, b) + 24.0, b), Vector2(edge(i, b), b)]), color(i))      # the band in the player's colour
		else: var o := -app.room.x / app.zoom; UiKit.fill(ci, PackedVector2Array([Vector2(o - 40, -400), Vector2(o + 14, -400), Vector2(o + 14, b), Vector2(o - 40, b)]), color(i))
	for i in range(1, n + (1 if column() else 0)): UiParts.stroke(ci, Vector2(edge(i, -400), -400), Vector2(edge(i, b), b), 12.0, UiKit.INK)

func tag_of(i: int) -> String: return ("DUMMY" if training else ("CPU" if crew.size() < 3 else "CPU %d" % (i + 1))) if crew[i].dev == "" else "P%d" % (i + 1)
func _names(ci: CanvasItem) -> void:
	for i in crew.size():
		var f := Roster.find(crew[i].id); var c := color(i); var cpu: bool = crew[i].dev == ""; var tag := tag_of(i); var o := maxf(HEAD, edge(i, 90.0) + 44.0) if i > 0 else HEAD; var w := UiKit.width(tag, 40.0) + (60.0 if cpu else 160.0)
		UiKit.enamel(ci, UiKit.plate(Rect2(o, 54, w, 72), [0, 0, 0, 0], true, true), c, {"edge": 7.0, "lit": false}); UiKit.text(ci, tag, Vector2(o + 32, 110), 40.0, UiKit.INK)
		if not cpu: UiParts.device(ci, crew[i].dev, Vector2(o + w - 66, 90), 38.0, c if not crew[i].dev.begins_with("pad") else c, UiKit.INK)
		if wide():
			var l := maxf(40.0, edge(i, 320.0) + 62.0); var words: PackedStringArray = String(f.name).split(" "); var y := 178.0; var room_ := 374.0
			for s in words: var cap := minf(132.0, room_ / UiKit.width(s, 1.0)); y += cap; UiKit.text(ci, s, Vector2(l, y), cap, UiKit.PAPER, {"back": UiKit.INK, "back_w": 10.0, "drop": Vector2(5, 9)}); y += 26.0; l = maxf(40.0, l - (cap + 26.0) * 0.2) if i > 0 else l
			if f.title != "" and UiKit.width(String(f.title), SMALLEST) < 420.0: UiKit.text(ci, String(f.title), Vector2(l + 4.0, y + 36.0), SMALLEST, UiKit.PAPER)
const SMALLEST := UiParts.SMALL

## Marks of every cursor on this line: list of player numbers.
func _on(row: String, i := -1) -> Array:
	var out := []
	for k in crew.size(): var c: Dictionary = crew[k]; if c.dev != "" and not c.ready and c.row == row and (i < 0 or i == k): out.append(k)
	return out
func _line(ci: CanvasItem, r: Rect2, on: Array) -> Color:
	var ink := UiParts.plate(ci, r, not on.is_empty(), UiKit.PAPER, not on.is_empty())
	for k in on.size(): UiKit.fill(ci, UiKit.plate(Rect2(r.position.x + k * 24.0, r.position.y, 24.0 + r.size.y * 0.3, r.size.y), [0, 0, 0, 0], true, true), color(on[k]))
	return ink
func _lines(ci: CanvasItem) -> void:
	for i in crew.size():
		var c: Dictionary = crew[i]; var cpu: bool = c.dev == ""; var f := Roster.find(c.id); var box := Rect2()
		if not wide(): # the name stands in front of the knees, far from the head
			var top := line_rect(i, 1); var cap := minf(66.0, (top.size.x - 30.0) / UiKit.width(f.name, 1.0)); UiKit.text(ci, f.name, Vector2(top.get_center().x + 18.0, top.position.y - 18.0), cap, UiKit.PAPER, {"align": 0.5, "back": UiKit.INK, "back_w": 9.0, "drop": Vector2(4, 7)})
		for l: Array in lines_of(i):
			var r: Rect2 = l[1]; box = r if box.size == Vector2.ZERO else box.merge(r); var on := _on(l[0]) if cpu else _on(l[0], i)
			if l[0] == "ready":
				var ink := _line(ci, r, on); var ic: Dictionary = app.icon("ok", c.dev)[0]; var iw := UiParts.icon_width(ic, 60.0); var w := UiKit.width("READY", 44.0) + 18.0; var x := r.get_center().x - (w + iw) * 0.5; UiParts.icon(ci, ic, Vector2(x, r.get_center().y), 60.0, UiKit.TOMATO if ic.pad else UiKit.PAPER); UiKit.text(ci, "READY", Vector2(x + iw + 18.0, r.get_center().y + 22.0), 44.0, ink)
			elif String(l[0]).begins_with("level"):
				var ink := _line(ci, r, on); UiParts.stepper(ci, r, "LEVEL %d" % c.level, 38.0, ink, c.level > 1, c.level < 9)
			else:
				var ink := _line(ci, r, on); var names_: Array = f.costume_names; var word: String = names_[c.palette] if c.palette < names_.size() and names_[c.palette] != "" else "COSTUME %d" % (c.palette + 1); UiParts.stepper(ci, r, word, 36.0, ink)
		if c.shut >= 0: _lid(ci, i, box.grow(12.0), c.shut)
## A bay is shut: a lid in the player's colour rises over the lines and locks. Nothing under it can be changed any more.
func _lid(ci: CanvasItem, i: int, r: Rect2, f: int) -> void: r.position.y += UiKit.away(f, 7) * (low() - r.position.y + 60.0) + UiKit.knock(f - 7) * 7.0; UiParts.lid(ci, r, color(i), clampf((f - 7) / 6.0, 0.0, 1.0), "READY")

func _stage_picture(ci: CanvasItem, id: String, r: Rect2, col: Color) -> void: # the ground and the platforms, from the stage file
	var s := SimStage.load_id(id); var k := r.size.x / 200.0; var o := Vector2(r.get_center().x, r.end.y - 14.0)
	for g: Dictionary in s.ground: UiKit.fill(ci, UiKit.plate(Rect2(o.x + g.x0 * k, o.y - g.y * k, (g.x1 - g.x0) * k, 16.0), [0, 0, 7, 7]), col)
	for g: Dictionary in s.platforms: UiKit.fill(ci, UiKit.plate(Rect2(o.x + g.x0 * k, o.y - g.y * k, (g.x1 - g.x0) * k, 6.0)), col)
func _strip(ci: CanvasItem) -> void:
	var b := low(); UiKit.fill(ci, PackedVector2Array([Vector2(-600, b), Vector2(2520, b), Vector2(2520, 1480), Vector2(-600, 1480)]), UiKit.SHEET2); UiParts.stroke(ci, Vector2(-600, b + 2.0), Vector2(2520, b + 2.0), 4.0, UiKit.RIM); var v := app.settings.v; var me := owner_of({"dev": app.dev, "act": "any"})
	if me.is_empty() and not people().is_empty(): me = people()[0]
	if many() and not me.is_empty(): _rail(ci)
	if training: UiParts.stepper(ci, DUMMY, "THE DUMMY " + DUMMY_WORDS[v.dummy], 38.0, _line(ci, DUMMY, _on("dummy")))
	else:
		var ink := _line(ci, STOCKS, _on("stocks")); UiParts.stepper(ci, STOCKS, "", 38.0, ink, v.stocks > 1, v.stocks < 5); var c := STOCKS.get_center(); UiParts.core(ci, c + Vector2(-30, 0), 27.0, true, UiKit.PICK); UiKit.text(ci, "×%d" % v.stocks, c + Vector2(8, 22), 44.0, ink)
		ink = _line(ci, TIME, _on("time")); UiParts.label(ci, TIME, "7:00" if v.time_sec > 0 else "NO TIME LIMIT", 44.0 if v.time_sec > 0 else 31.0, ink)
	var st := Roster.stages(); var any: bool = st.size() > 1 and v.stage % (st.size() + 1) == st.size(); var ink := _line(ci, STAGE, _on("stage"))
	if any: UiParts.label(ci, STAGE, "ANY STAGE", 34.0, ink)
	else: var id := app.stage_id(); _stage_picture(ci, id, Rect2(STAGE.position + Vector2(70, 8), Vector2(160, 62)), UiKit.RIM if ink != UiKit.INK else UiKit.GLASS); UiKit.text(ci, Roster.stage_name(id), Vector2(STAGE.get_center().x - 4.0, STAGE.end.y - 14.0), SMALLEST, ink, {"align": 0.5, "max_w": 236.0, "small": true})
	UiParts.label(ci, MOVES, "MOVES", 38.0, _line(ci, MOVES, _on("moves")))
	if msg_f > 0: UiKit.text(ci, msg, Vector2(1591, 1000), 34.0, UiKit.PICK, {"align": 0.5, "max_w": 600.0})
	elif not alone() and not me.is_empty() and all_f < 12:
		var late := people().filter(func(c: Dictionary) -> bool: return not c.ready); var back := "NOT READY" if me.ready else ("REMOVE" if String(me.row).contains(":") else "LEAVE")
		UiParts.prompts(ci, Vector2(1892, 990), [[[], "WAITING FOR P%d" % (crew.find(late[0]) + 1)]] if me.ready and not late.is_empty() else [[_dirs(me.dev), "CHOOSE"], [app.icon("back", me.dev), back]], UiKit.PAPER, 1.0)
	# the column of the empty places
	if not column(): return
	var touch := app.dev == "touch"; var y := 330.0
	if not touch or not Input.get_connected_joypads().is_empty():
		UiKit.text(ci, "JOIN", Vector2(1806, y - 30.0), 54.0, UiKit.PICK, {"align": 0.5})
		for d: String in (["pad"] if touch else ["kb1", "kb2", "pad"]):
			if not who(d).is_empty() or (d == "kb1" and (not who("solo").is_empty() or not who("touch").is_empty())) or (many() and y > 440.0): continue
			var dev_ := d if d != "pad" else "pad0"; var cx := 1776.0 - (y - 330.0) * 0.2; UiParts.device(ci, dev_, Vector2(cx - 46, y + 44), 48.0, UiKit.PAPER if d != "pad" else UiKit.SHEET, UiKit.GLASS if d != "pad" else UiKit.PAPER); UiParts.icon(ci, app.icon("ok", dev_)[0], Vector2(cx + 20, y + 44), 58.0, UiKit.TOMATO if d == "pad" else UiKit.PAPER); y += 104.0
	var r := _add_rect(); var on := _on("add"); ink = _line(ci, r, on)
	UiKit.text(ci, "+ CPU", Vector2(r.get_center().x + 6, r.get_center().y + 23), 46.0, ink, {"align": 0.5})
func _dirs(d: String) -> Array:
	if d.begins_with("pad"): return [{"code": JOY_BUTTON_LEFT_STICK, "pad": true}]
	return app.icon("left", d) + app.icon("right", d)

## The rail: one plate per fighter with the bust. The plates of the bays that have this fighter hang under it as small tags.
func _rail(ci: CanvasItem) -> void:
	var fs := Roster.fighters(); var me := owner_of({"dev": app.dev, "act": "any"}); if me.is_empty(): me = people()[0]
	var now := _focus(me); UiParts.rail(ci, Vector2(-600, 824), Vector2(2520, 824))
	for k in fs.size():
		var r := tile(k); var on: bool = crew[now].id == fs[k].id; var p := UiKit.plate(r, [16, 0, 16, 0]); UiKit.enamel(ci, p, color(now) if on else UiKit.GLASS, {"edge": 8.0 if on else 3.0, "edge_col": UiKit.PAPER if on else UiKit.RIM, "lit": false}); UiParts.bust(ci, Roster.folder(fs[k].id), crew[now].palette if on else 0, p, r)
		var x := r.position.x + 6.0
		for i in crew.size(): if crew[i].id == fs[k].id: UiKit.fill(ci, PackedVector2Array([Vector2(x, r.end.y - 20), Vector2(x + 26, r.end.y - 20), Vector2(x + 26, r.end.y - 5), Vector2(x, r.end.y - 5)]), UiKit.INK); UiKit.fill(ci, PackedVector2Array([Vector2(x + 3, r.end.y - 17), Vector2(x + 23, r.end.y - 17), Vector2(x + 23, r.end.y - 8), Vector2(x + 3, r.end.y - 8)]), color(i)); x += 30.0

func _call(ci: CanvasItem) -> void:
	var p: Dictionary = people()[0] if not people().is_empty() else {"dev": "solo", "ready": false, "row": ""}; var on: bool = not alone() or p.row == "ready"; var down: bool = go_f >= 0 and go_f < 5
	UiParts.call_plate(ci, GO, on, down)
	var word := "START" if training else "FIGHT"; var ic: Dictionary = app.icon("ok", p.dev)[0]; var h := 84.0; var iw := UiParts.icon_width(ic, h); var w := UiKit.width(word, 90.0); var x := GO.get_center().x - (iw + 22.0 + w) * 0.5
	if ic.get("touch", "") != "": UiParts.finger(ci, Vector2(x + h * 0.5, GO.get_center().y + (6.0 if t % 90 < 12 else 0.0)), h)
	else: UiParts.icon(ci, ic, Vector2(x, GO.get_center().y), h, UiKit.TOMATO if ic.pad else UiKit.PAPER)
	UiKit.text(ci, word, Vector2(x + iw + 22.0, GO.get_center().y + 45.0), 90.0, UiKit.INK)

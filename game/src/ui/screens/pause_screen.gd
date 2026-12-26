extends UiScreen
## The match stands still behind a sheet of dark enamel. Also comes by itself when a player's gamepad has gone: any other device can then take over.
## In training the right side is the bench: what the dummy does, its damage, frame numbers. Everything there works at once.
const ITEMS := ["RESUME", "RESTART", "MOVES", "OPTIONS", "CONTROLS", "LEAVE"]
const TOP := 175.0
const BX := 1014.0; const BW := 878.0      # the bench
const PERCENTS := [0, 50, 100, 150]
const ALL_BENCH := [["dummy", "DUMMY", ["STANDS", "SHIELDS", "JUMPS", "ATTACKS"]], ["dummy_damage", "DAMAGE", ["ADDS UP", "GOES BACK", "STAYS"]], ["dummy_percent", "FROM", ["0%", "50%", "100%", "150%"]], ["frame_numbers", "FRAMES", ["HIDDEN", "SHOWN"]], ["full_meter", "ULTIMATE", ["EARN IT", "ALWAYS"]]]
var who := -1; var lost := false; var sel := 0; var sure := -1; var sheet: HudPart; var rows: HudPart; var bench: HudPart
var col := 0                             # training: 0 = the list, 1 = the bench
var line := 0; var training := false; var rows_: Array = []      # rows_: the lines of the bench that do something

func _open(a: Dictionary) -> void:
	who = a.get("who", -1); lost = a.get("lost", false); training = app.in_training(); rows_ = ALL_BENCH if app.practice() != null else ALL_BENCH.slice(0, 1); sheet = layer(_sheet); rows = layer(_rows); bench = layer(_bench); bench.visible = training; _slide(); _zones()
func _zones() -> void:
	zones = []
	if lost: return
	for i in ITEMS.size(): zones.append([_rect(i), i])
	if training: for i in rows_.size(): for k in (rows_[i][2] as Array).size(): zones.append([_pick(i, k), [i, k]])
func _slide() -> void: sheet.position.x = UiKit.away(t, 7) * -1700.0; rows.position.x = sheet.position.x; bench.position.x = UiKit.away(t, 7) * 1500.0
func _tick() -> void: if t <= 8: _slide()
func _col() -> Color: return UiKit.player(who) if who >= 0 else UiKit.PICK
func _rect(i: int) -> Rect2: return Rect2(112 - i * 14, TOP + i * (TAP + GAP - 0.6), 740, TAP)
func _pick(i: int, k: int) -> Rect2:
	var n: int = (rows_[i][2] as Array).size(); var x := BX + 24.0; var w := (BW - 24.0 - GAP * (n - 1)) / n; return Rect2(x + k * (w + GAP), 60.0 + i * 202.0 + 50.0, w, TAP)

## Only the player who stopped the match moves the cursor. The keyboard's own Enter, Esc and arrows, the mouse and a finger always work.
func _mine(e: Dictionary) -> bool:
	if who < 0 or e.dev in ["kb", "mouse", "touch"]: return true
	var c: Variant = app.match_scene.controllers[who]; return not c is DeviceInput or c.device == e.dev or (c.pad < 0 and not e.dev.begins_with("pad"))
func press(e: Dictionary) -> bool:
	if lost: return _take_over(e)
	if not _mine(e): return false
	match e.act:
		"up", "down":
			var d := -1 if e.act == "up" else 1
			if col == 1: line = step(line, d, rows_.size()); sound("move"); bench.queue_redraw()
			else: _to(step(sel, d, ITEMS.size()))
		"left", "right":
			if not training: return false
			var d := -1 if e.act == "left" else 1; var k := _now(line)
			if col == 0:
				if d > 0: _side(1)
			elif k + d < 0: _side(0)
			else: _set_bench(line, mini(k + d, (rows_[line][2] as Array).size() - 1))
		"back", "start": sound("back"); app.resume()
		"ok":
			if col == 1: _set_bench(line, step(_now(line), 1, (rows_[line][2] as Array).size()))
			else: _do()
		_: return false
	return true
func _side(c: int) -> void: col = c; sound("move"); rows.queue_redraw(); bench.queue_redraw()
func _to(i: int) -> void: sel = i; sure = -1; sound("move"); rows.queue_redraw()
func hover(id: Variant, _p: Vector2) -> void:
	if lost: return
	if id is int:
		if col == 1: _side(0)
		if id != sel: _to(id)
	elif app.dev != "touch" and (col != 1 or id[0] != line): line = id[0]; _side(1)
func click(id: Variant, _p: Vector2) -> void:
	if id == null or lost: return
	if id is int: _do()
	else: line = id[0]; col = 1; rows.queue_redraw(); _set_bench(id[0], id[1])
## Nobody has a device to spare: the usual lines, and everybody may use them. The gamepad works again as soon as it is back.
func _menu() -> void: lost = false; who = -1; sel = 0; sound("move"); _zones(); redraw()
func _do() -> void:
	match ITEMS[sel]:
		"RESUME": sound("confirm"); app.resume()
		"MOVES": sound("panel"); var f: SimFighter = app.match_scene.sim.fighters[maxi(0, who)]; app.push("moves", {"id": app.last_match.crew[f.index].id, "palette": f.palette, "dev": _dev()})
		"CONTROLS": sound("panel"); app.push("controls", {"dev": _dev()})
		"OPTIONS": sound("panel"); app.push("options")
		_: # these two end the match: they ask once, except in training
			if sure != sel and not training: sure = sel; sound("move"); rows.queue_redraw(); return
			sound("confirm"); app.audio.set_paused(false)
			if ITEMS[sel] == "RESTART": app.rematch()
			elif training: app.go("menu", {"fresh": false})
			else: app.go("select", {"again": true})
func _dev() -> String: var c: Variant = app.match_scene.controllers[who] if who >= 0 else null; return c.device if c is DeviceInput else app.dev
## Coming back from another page: the match uses the new buttons and options at once.
func cover(on: bool) -> void:
	super(on)
	if not on: app.refresh_match()

# ---------- the bench
func _now(i: int) -> int:
	var v: Variant = app.settings.v[rows_[i][0]]
	if v is bool: return int(v)
	return maxi(0, PERCENTS.find(int(v))) if rows_[i][0] == "dummy_percent" else int(v)
func _set_bench(i: int, k: int) -> void:
	var n: String = rows_[i][0]; if k == _now(i): sound("error"); return
	app.settings.put(n, (k == 1) if app.settings.v[n] is bool else (PERCENTS[k] if n == "dummy_percent" else k)); sound("confirm"); app.refresh_match(); bench.queue_redraw()
func _bench(ci: CanvasItem) -> void:
	var b := 1480.0 if rows_.size() > 4 else 44.0 + rows_.size() * 202.0          # no higher than its lines: the match stays in sight
	UiKit.fill(ci, UiParts.p2([BX - 20, -400, 2600, -400, 2600, b, BX - 20, b]), UiKit.SHEET); UiParts.stroke(ci, Vector2(BX - 20, b), Vector2(2600, b), 4.0, UiKit.RIM)
	for i in rows_.size():
		var y := 60.0 + i * 202.0; var on := col == 1 and line == i; UiKit.text(ci, rows_[i][1], Vector2(BX + 28, y + 34.0), 34.0, UiKit.PICK if on else UiKit.PAPER)
		if on: UiParts.arrow(ci, Vector2(BX + 8, y + 18.0), 13.0, 0.0, UiKit.PICK)
		for k in (rows_[i][2] as Array).size(): var r := _pick(i, k); UiParts.label(ci, r, rows_[i][2][k], 36.0, UiParts.plate(ci, r, k == _now(i), UiKit.PAPER), 26.0)

func _take_over(e: Dictionary) -> bool:
	if e.act == "back": _menu(); return true
	if not e.act in ["ok", "start"]: return false
	var d: String = app.half if e.dev == "kb" else e.dev
	if d == "solo" and (_taken("kb1") or _taken("kb2")): d = "kb1"
	if _taken(d) or d in ["mouse", "touch"]: sound("error"); return true
	app.match_scene.controllers[who] = DeviceInput.new(d, app.settings.get_map(d)); app.last_match.crew[who].dev = d; lost = false; sound("lock"); _zones(); redraw(); return true
## Does somebody else in this match play with it? The whole keyboard and its left half are the same keys.
func _taken(d: String) -> bool:
	for i in app.match_scene.controllers.size():
		var c: Variant = app.match_scene.controllers[i]
		if i != who and c is DeviceInput and (c.device == d or (c.device in ["solo", "kb1"] and d in ["solo", "kb1"])): return true
	return false

func _sheet(ci: CanvasItem) -> void:
	UiKit.fill(ci, UiParts.p2([-600, -400, 1036, -400, 846, 1480, -600, 1480]), UiKit.SHEET); UiKit.fill(ci, UiParts.p2([1036, -400, 1072, -400, 882, 1480, 846, 1480]), _col())
	UiKit.text(ci, "TRAINING" if training else "PAUSE", Vector2(HEAD, 130), 84.0, UiKit.PAPER)
	if who >= 0 and not training: UiKit.text(ci, "BY P%d" % (who + 1), Vector2(HEAD + UiKit.width("PAUSE", 84.0) + 40.0, 130), 40.0, _col())
	if lost:
		var y := 300.0; for s: String in ["THE GAMEPAD OF P%d HAS GONE." % (who + 1), "PLUG IT IN AGAIN, OR TAKE", "ANOTHER ONE OR THE KEYBOARD", "AND PRESS ATTACK."]: UiKit.text(ci, s, Vector2(84, y), 34.0, UiKit.PAPER); y += 62.0
		var x := 130.0
		for d: String in ["solo" if not _taken("kb2") else "kb1", "kb2", "pad0"]:              # what is still free, and its attack button. A gamepad can always be another one.
			if d != "pad0" and _taken(d): continue
			UiParts.device(ci, d, Vector2(x, 652), 56.0, UiKit.SHEET if d == "pad0" else UiKit.PAPER, UiKit.PAPER if d == "pad0" else UiKit.GLASS); UiParts.icon(ci, app.icon("ok", d)[0], Vector2(x + 72, 652), 62.0, UiKit.TOMATO if d == "pad0" else UiKit.PAPER, UiKit.INK if d != "pad0" else UiKit.PAPER); x += 260.0
		UiKit.text(ci, "BACK: THE MATCH MENU", Vector2(84, 800), 34.0, UiKit.PAPER2)
func _rows(ci: CanvasItem) -> void:
	if lost: return
	for i in ITEMS.size():
		var r := _rect(i); var on := i == sel and col == 0; var ink := UiParts.plate(ci, r, on, _col()); var s: String = "REALLY %s?" % ITEMS[i] if sure == i else ITEMS[i]
		UiKit.text(ci, s, Vector2(r.position.x + 70, r.get_center().y + 24.0), 48.0, UiKit.INK if on else ink)

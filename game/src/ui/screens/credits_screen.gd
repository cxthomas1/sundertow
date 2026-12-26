extends UiScreen
## Who made it, and the licences of what we use: Inter, the engine and its parts. One long sheet of paper. Only the lines on the screen are drawn.
static var OURS := [["head", UiLogo.word()], ["line", "Made for its owner with the help of AI tools."], ["gap", ""],
	["sub", "MADE FOR THIS GAME"], ["line", "Fighters, animation, stages and effects"], ["line", "Music, sounds and announcer"], ["line", "Rules, moves and computer players"], ["line", "Lettering, menus and pictures"], ["gap", ""],
	["sub", "BUILT WITH"], ["line", "Godot Engine"], ["line", "Inter, a typeface by The Inter Project Authors"], ["gap", ""], ["gap", ""]]
const TOP := 176.0; const W := 1500.0; const X := 210.0
const SIZE := {"head": 150.0, "sub": 84.0, "line": 66.0, "gap": 40.0, "law": 33.0, "part": 64.0}
static var _lines: Array = []            # [[kind, text, y], ...]
static var _tall := 0.0
var pos := 0.0; var goal := 0.0; var page: HudPart; var sheet: HudPart; var _drawn := -1.0; var _from := 0.0

static func build() -> void:
	if not _lines.is_empty(): return
	var y := 0.0; var list := OURS.duplicate(); list.append(["sub", "LICENCE OF INTER"]); list.append_array(_wrap(FileAccess.get_file_as_string("res://assets/fonts/Inter-OFL.txt")))
	list.append_array([["gap", ""], ["sub", "LICENCE OF GODOT ENGINE"]]); list.append_array(_wrap(Engine.get_license_text())); list.append_array([["gap", ""], ["sub", "PARTS OF GODOT ENGINE"]])
	for c: Dictionary in Engine.get_copyright_info():
		list.append(["part", c.name])
		for p: Dictionary in c.parts: list.append_array(_wrap("\n".join(p.copyright.map(func(s: String) -> String: return "(c) " + s)) + "\nLicence: " + p.license))
	list.append_array([["gap", ""], ["sub", "THE LICENCES OF THESE PARTS"]]); var laws := Engine.get_license_info()
	for k: String in laws: list.append(["part", k]); list.append_array(_wrap(laws[k]))
	for l: Array in list: y += SIZE[l[0]]; _lines.append([l[0], l[1], y])
	_tall = y + 60.0
static func _wrap(s: String) -> Array:
	var f := UiKit.body_font("Medium"); var out := []
	for par in s.replace("\r", "").replace("\t", "    ").split("\n"):
		var cur := ""
		for w in par.split(" "):
			var try := w if cur == "" else cur + " " + w
			if cur != "" and f.get_string_size(try, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x > W: out.append(["law", cur]); cur = w
			else: cur = try
		out.append(["law", cur])
	return out

func _open(_a: Dictionary) -> void: leave = 8; build(); sheet = layer(_sheet); page = layer(_page); _tick(); zones = [[Rect2(0, TOP, 1740, 796), "page"], [Rect2(1766, TOP, 140, 796), "bar"]]
func _limit() -> float: return maxf(0.0, _tall - 780.0)
func _tick() -> void:
	var k := UiKit.away(t, 9) * -2300.0
	if out >= 0: k = -pow(out / 8.0, 1.6) * 2300.0
	sheet.position.x = k; page.position.x = k
	if t == 9: sound("lock")
	pos = lerpf(pos, goal, 0.3) if absf(goal - pos) > 0.5 else goal
	if pos != _drawn: _drawn = pos; page.queue_redraw()
func move(d: float) -> void: goal = clampf(goal + d, 0.0, _limit())
func press(e: Dictionary) -> bool:
	match e.act:
		"up": move(-150.0 if e.again else -100.0)
		"down": move(150.0 if e.again else 100.0)
		"left", "prev": move(-760.0)
		"right", "next", "ok": move(760.0)
		"back", "start": sound("back"); app.pop()
		_: return false
	return true
func wheel(n: int) -> void: move(n * 160.0)
func click(id: Variant, p: Vector2) -> void:
	if id == "bar": drag(id, p)
	_from = p.y
## A finger moves the sheet itself, or the mark at the side.
func drag(id: Variant, p: Vector2) -> void:
	if id == "bar": goal = clampf((p.y - TOP - 40.0) / 716.0, 0.0, 1.0) * _limit()
	else: goal = clampf(goal - (p.y - _from) * 1.6, 0.0, _limit()); _from = p.y

func _sheet(ci: CanvasItem) -> void:
	UiParts.page(ci); UiParts.orbits(ci, Vector2(1420, 570), 360.0)
func _page(ci: CanvasItem) -> void:
	for l: Array in _lines:
		var y: float = l[2] + TOP - pos
		if y < TOP - 60.0: continue
		if y > 1010.0: break
		match l[0]:
			"head": UiKit.text(ci, l[1], Vector2(X, y - 20), 104.0, UiKit.PAPER)
			"sub": UiKit.text(ci, l[1], Vector2(X, y - 14), 44.0, UiKit.PICK)
			"part": UiKit.body(ci, l[1], Vector2(X, y - 12), 32, UiKit.PAPER, "ExtraBold")
			"line": UiKit.body(ci, l[1], Vector2(X, y - 16), 42, UiKit.PAPER, "SemiBold")
			"law": UiKit.body(ci, l[1], Vector2(X, y - 8), 24, UiKit.PAPER, "Medium")
	# the sheet runs under these two
	UiKit.fill(ci, UiParts.p2([-600, -400, 2400, -400, 2400, TOP - 20, -600, TOP - 20]), UiKit.SHEET2); UiParts.stroke(ci, Vector2(-600, TOP - 20), Vector2(2400, TOP - 20), 4.0, UiKit.RIM); UiKit.text(ci, "CREDITS", Vector2(HEAD, 128), 78.0, UiKit.PAPER)
	UiKit.fill(ci, UiParts.p2([-600, 974, 2400, 974, 2400, 1480, -600, 1480]), UiKit.SHEET2); UiParts.stroke(ci, Vector2(-600, 974), Vector2(2400, 974), 4.0, UiKit.RIM); 
	if app.dev == "touch": UiParts.icon(ci, app.icon("up")[0], Vector2(HEAD, 1026), 56.0); UiKit.text(ci, "PUSH THE SHEET UP", Vector2(HEAD + 76.0, 1042), 34.0, UiKit.PAPER)
	else: UiParts.prompts(ci, Vector2(HEAD, 1028), [[app.icon("up") + app.icon("down"), "READ"]])
	UiParts.rail(ci, Vector2(1836, TOP + 40), Vector2(1836, TOP + 740), pos / maxf(1.0, _limit()))      # where we are

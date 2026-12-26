extends CanvasLayer
## The display over the look test: a first simple version of the new one. Per fighter: picture, name, damage, a star core that gets more unstable with damage, and lives as small cores. Above each head a marker.
## It is drawn after the picture of the arena, so the glow of the arena never touches it. Sizes are for a picture 1080 high; `big` makes everything larger on a phone.
const FACE_FONT := preload("res://assets/fonts/SundertowDisplay.ttf"); const TEXT := preload("res://assets/fonts/Inter-ExtraBold.otf")
const NIGHT := Color("#0b1030"); const INK := Color("#050818"); const PEARL := Color("#f4f6ff")
## name, colour of his star (core, lives), place at the table, colour of the player as in the style guide (frame, marker, ring on the deck)
const WHO := {"skip": ["SKIP", Color("#35b4ff"), "P1", Color("#ff5a4e")], "high_five": ["HIGH FIVE", Color("#ff4d6d"), "P2", Color("#2f8fff")], "humph": ["HUMPH", Color("#2fe6a0"), "P3", Color("#ffb01f")]}
var touch := false      # a phone held sideways: small panels between stick and buttons, and the real touch buttons (places and signs from data/ui/touch.json)
var list := []      # [who, damage in percent, lives, place above the head in the world]
var big := 1.0; var clock := "6:52"; var cam: Camera3D; var time := 0.0
var board: Control
func _init() -> void: layer = 10
func _ready() -> void:
	board = Control.new(); board.set_anchors_preset(Control.PRESET_FULL_RECT); board.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(board); board.draw.connect(_draw_all); board.queue_redraw()
func _process(d: float) -> void: time += d; board.queue_redraw()
func heat(p: float) -> Color:      # white, yellow, orange, red: the same steps for everyone
	var g := [Color("#ffffff"), Color("#ffe27a"), Color("#ff9d3c"), Color("#ff4b3e"), Color("#d81f4a")]; var x := clampf(p / 40.0, 0.0, 3.99); return (g[int(x)] as Color).lerp(g[int(x) + 1], fmod(x, 1.0))
func _poly(a: PackedVector2Array, c: Color, edge := Color.TRANSPARENT, w := 0.0) -> void:
	board.draw_colored_polygon(a, c); if w > 0.0: var b := a.duplicate(); b.append(a[0]); board.draw_polyline(b, edge, w, true)
func _slab(r: Rect2, cut: float) -> PackedVector2Array: var a := r.position; var b := r.end; return PackedVector2Array([Vector2(a.x + cut, a.y), Vector2(b.x, a.y), Vector2(b.x, b.y - cut), Vector2(b.x - cut, b.y), Vector2(a.x, b.y), Vector2(a.x, a.y + cut)])
func _say(f: Font, at: Vector2, s: String, px: float, c: Color, ink := 0.0, mid := false) -> float:
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(px)).x; var p := at - Vector2(w * 0.5 if mid else 0.0, 0.0)
	if ink > 0.0: board.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(px), int(ink), INK)
	board.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(px), c); return w
func _gem(c: Vector2, r: float, col: Color, on: bool) -> void:
	var a := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.72, 0), c + Vector2(0, r), c + Vector2(-r * 0.72, 0)])
	if on: _poly(a, col, INK, r * 0.22); board.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r * 0.62), c + Vector2(r * 0.30, -r * 0.05), c + Vector2(0, r * 0.25), c + Vector2(-r * 0.30, -r * 0.05)]), Color(1, 1, 1, 0.9))
	else: _poly(a, Color(INK, 0.75), Color(1, 1, 1, 0.25), r * 0.12)
## the core: a calm ball of light in a round orbit at 0 %, a torn star that has left its orbit at 150 %
func _core(c: Vector2, r: float, col: Color, dmg: float) -> void:
	var k := clampf(dmg / 150.0, 0.0, 1.0); var hot := heat(dmg); var n := 40; var a := PackedVector2Array(); var b := PackedVector2Array()
	for i in 7: board.draw_circle(c, r * (1.42 - i * 0.07), Color(col.lerp(hot, k), 0.035 + 0.03 * k))
	for i in n:
		var an := TAU * i / n; var jag := 0.5 + 0.5 * sin(i * 2.4 + time * 5.0) * cos(i * 1.7 - time * 3.0); var spike := (1.0 if i % 5 == 0 else 0.0) * k * 0.42
		a.append(c + Vector2.from_angle(an) * r * (0.60 + 0.05 * jag + k * 0.16 * jag + spike)); b.append(c + Vector2.from_angle(an + 0.1) * r * (0.36 + 0.03 * jag + k * 0.10 * jag))
	board.draw_colored_polygon(a, col.lerp(hot, k * 0.85)); board.draw_colored_polygon(b, Color(1, 1, 1).lerp(Color("#fff3c4"), k))
	for q in 2:      # orbits: they tilt, break and open with damage
		var tilt := -0.42 + q * 1.15 + k * 0.5; var pts := PackedVector2Array(); var gap := k * 1.7
		for i in 37: var an := gap * 0.5 + (TAU - gap) * i / 36.0 + q * 2.0 + time * (0.6 + k); pts.append(c + (Vector2(cos(an), sin(an) * (0.34 + 0.10 * q)) * r * (1.12 + 0.10 * q)).rotated(tilt))
		board.draw_polyline(pts, INK, r * 0.16, true); board.draw_polyline(pts, PEARL if q == 0 else col.lightened(0.45), r * 0.065, true)
func _draw_all() -> void:
	var size := board.get_viewport_rect().size; var u := size.y / 1080.0 * big; board.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# clock: in the corner, there no platform and no fighter stands behind it
	var cw := 206.0 * u; var ch := 62.0 * u; var cx := size.x - (28.0 if not touch else 36.0) * u - cw; var cy := 22.0 * u
	_poly(_slab(Rect2(cx, cy, cw, ch), 18 * u), Color(NIGHT, 0.80), Color("#8fb8ff"), 1.6 * u); _say(FACE_FONT, Vector2(cx + cw * 0.5, cy + 47 * u), clock, 46 * u, PEARL, 0.0, true)
	# markers over the heads: a word and a thin arrow in the colour of the player, no box
	for e: Array in list:
		if cam == null or e.size() < 4: continue
		var p := cam.unproject_position(e[3]); var col: Color = WHO[e[0]][3]; var s := (1.0 if not touch else 1.35) * u; p.y = maxf(p.y, 60.0 * u)
		var a := PackedVector2Array([p + Vector2(-13, -15) * s, p + Vector2(13, -15) * s, p]); _poly(a, INK, INK, 6 * s); board.draw_colored_polygon(a, col); _say(TEXT, p + Vector2(0, -21) * s, WHO[e[0]][2], 26 * s, col.lightened(0.12), 8 * s, true)
	if touch: _small(size, u); _buttons(size)
	else: _large(size, u)

func _portrait(who: String, r: Rect2, cut: float, col: Color, u: float) -> void:
	var pic := _slab(r, cut); board.draw_colored_polygon(pic, col.darkened(0.62)); board.draw_colored_polygon(PackedVector2Array([pic[4], pic[5], pic[1], pic[2], pic[3]]), col.darkened(0.42)); var path := "res://look_test/tex/face_%s.png" % who
	if ResourceLoader.exists(path) or FileAccess.file_exists(path):
		var uv := PackedVector2Array(); for q in pic: uv.append((q - r.position) / r.size)
		board.draw_polygon(pic, PackedColorArray([Color.WHITE]), uv, _pic(path))
	pic.append(pic[0]); board.draw_polyline(pic, INK, 3 * u, true)

func _large(size: Vector2, u: float) -> void:
	var pw := 400.0 * u; var ph := 112.0 * u; var sp := 40.0 * u; var x := (size.x - pw * list.size() - sp * (list.size() - 1)) * 0.5; var y := size.y - ph - 20.0 * u
	for e: Array in list:
		var w: Array = WHO[e[0]]; var col: Color = w[1]; var own: Color = w[3]; var r := Rect2(x, y, pw, ph); var dmg: float = e[1]
		_poly(_slab(r, 22 * u), Color(NIGHT, 0.82), Color(INK, 0.9), 5 * u); var line := _slab(r.grow(-1.0 * u), 22 * u); line.append(line[0]); board.draw_polyline(line, own, 2.4 * u, true)
		_portrait(e[0], Rect2(r.position + Vector2(8, 8) * u, Vector2(96, 96) * u), 17 * u, own, u)
		var t := Vector2(r.position.x + 120 * u, r.position.y + 64 * u); var nw := _say(FACE_FONT, t, str(int(dmg)), 70 * u, heat(dmg), 12 * u); _say(FACE_FONT, t + Vector2(nw + 4 * u, 0), "%", 34 * u, heat(dmg), 9 * u)
		_say(TEXT, Vector2(r.position.x + 121 * u, r.end.y - 14 * u), w[0], 24 * u, PEARL)
		for i in 3: _gem(Vector2(r.position.x + 300 * u + i * 19 * u, r.end.y - 22 * u), 11 * u, col, i < int(e[2]))
		_core(Vector2(r.end.x - 48 * u, r.position.y + 42 * u), 35 * u, col, dmg); x += pw + sp

## On a phone held sideways: three small panels in the free strip between stick and buttons. The number is as large as before, everything else steps back
func _small(size: Vector2, u: float) -> void:
	var pt := size.y / 390.0; var left := 190.0 * pt; var right := size.x - 266.0 * pt; var sp := 7.0 * pt; var pw := (right - left - sp * (list.size() - 1)) / list.size(); var ph := 50.0 * pt; var x := left; var y := size.y - ph - 8.0 * pt
	for e: Array in list:
		var w: Array = WHO[e[0]]; var col: Color = w[1]; var own: Color = w[3]; var r := Rect2(x, y, pw, ph); var dmg: float = e[1]
		_poly(_slab(r, 8 * pt), Color(NIGHT, 0.82), Color(INK, 0.9), 2 * pt); var line := _slab(r.grow(-0.4 * pt), 8 * pt); line.append(line[0]); board.draw_polyline(line, own, 1.2 * pt, true)
		_portrait(e[0], Rect2(r.position + Vector2(4, 4) * pt, Vector2(42, 42) * pt), 7 * pt, own, u)
		var t := Vector2(r.position.x + 51 * pt, r.position.y + 28 * pt); var nw := _say(FACE_FONT, t, str(int(dmg)), 27 * pt, heat(dmg), 5 * pt); _say(FACE_FONT, t + Vector2(nw + 1.5 * pt, 0), "%", 12 * pt, heat(dmg), 4 * pt)
		for i in 3: _gem(Vector2(r.position.x + 56 * pt + i * 9.5 * pt, r.end.y - 11 * pt), 5.6 * pt, col, i < int(e[2]))
		_core(Vector2(r.end.x - 13 * pt, r.end.y - 13 * pt), 9.5 * pt, col, dmg); x += pw + sp

func _buttons(size: Vector2) -> void:
	var pt := size.y / 390.0; var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/ui/touch.json")); var ring := float(d.ring) / 1080.0 * size.y; var ink := Color(d.ink)
	var st: Dictionary = d.stick; var c := Vector2(st.at[0] * pt, size.y - st.at[1] * pt); board.draw_circle(c, st.size * 0.5 * pt, Color(ink, d.stick_fill)); board.draw_arc(c, st.size * 0.5 * pt, 0, TAU, 72, Color(PEARL, 0.55), ring * 0.7, true); board.draw_circle(c + Vector2(20, -4) * pt, st.knob * 0.5 * pt, Color(PEARL, 0.30)); board.draw_arc(c + Vector2(20, -4) * pt, st.knob * 0.5 * pt, 0, TAU, 48, Color(PEARL, 0.9), ring * 0.7, true)
	for k: String in ["attack", "special", "jump", "shield", "grab"]:
		var b: Dictionary = d.keys[k]; var m := Vector2(size.x - b.at[0] * pt, size.y - b.at[1] * pt); var rr := b.size * 0.5 * pt as float; var col := Color(b.colour); board.draw_circle(m, rr, Color(ink, d.fill)); board.draw_arc(m, rr - ring * 0.5, 0, TAU, 72, Color(ink, 0.55), ring * 1.6, true); board.draw_arc(m, rr - ring * 0.5, 0, TAU, 72, col, ring, true)
		var g := PackedVector2Array(); var si: Array = b.sign; for i in si.size() / 2: g.append(m + Vector2(si[i * 2], si[i * 2 + 1]) * rr * 0.42 + Vector2(0, -rr * 0.20)); 
		_poly(g, col, ink, 1.6 * pt); _say(FACE_FONT, m + Vector2(0, rr * 0.62), b.name, rr * 0.36, Color(d.word), 3.2 * pt, true)
static var _pics := {}
func _pic(p: String) -> Texture2D:
	if not _pics.has(p):
		if ResourceLoader.exists(p): _pics[p] = load(p)
		else: var im := Image.load_from_file(p); im.generate_mipmaps(); _pics[p] = ImageTexture.create_from_image(im)
	return _pics[p]

class_name HudBlock
extends Node2D
## One player's instrument at the bottom of the screen: bust on an enamel plate, damage, the bolt, spare bolts, ultimate meter, kit window.
## Origin = left end of the base line. About 560 wide and 190 high at scale 1.
const RAIL_Y := -48.0                    # top edge of the name rail
const METER_Y := -72.0
const NUM_X := 194.0; const NUM_Y := -86.0; const CAP := 92.0
const BOLT := Vector2(556, RAIL_Y)
const OUT_MAX := 84.0                    # thread showing at 150 percent
const WIDTH := 592.0; const HEIGHT := 200.0
const MW := 326.0                       # length of the meter
const PLATE := Rect2(0, -172, 174, 172)

var col := Color.WHITE; var tag := "P1"
var f: SimFighter
var max_stocks := 3; var name_text := ""; var name_cap := 28.0; var compact := false   # compact: four players, small blocks
var px := 1.0
var fade := 1.0
# layers, back to front
var rail := HudPart.new(); var plate := HudPart.new(); var bust := HudPart.new(); var frame := HudPart.new(); var num := HudPart.new(); var bolt := HudPart.new(); var kit := HudPart.new(); var burst := HudPart.new()

var shown := -1; var heat := Color.WHITE; var flash := 0
var punch := 0.0; var punch_f := 99; var shake_dir := Vector2.RIGHT; var shake_amp := 0.0
var out := 0.0; var turn := 0.0          # bolt: thread showing now, angle
var pop := -1; var pop_v := Vector2.ZERO # frames since the bolt flew out
var stocks_seen := 0; var lost_f := 99
var full_f := -1; var meter_seen := -1.0
var face := "_s"; var face_left := 0; var face_kind := ""
var bust_y := 0.0; var bust_out := false # out of the plate while the fighter is out
var kit_state := -1; var kit_f := 99
var t := 0
var dead := false; var gone := false

func setup(fi: SimFighter) -> void:
	f = fi; var cpu := f.cpu_level > 0; col = UiKit.player(f.index); tag = ("CPU %d" if cpu else "P%d") % (f.index + 1)      # a CPU has its place and its colour like everybody else: two of them can be told apart
	max_stocks = maxi(1, f.stocks); stocks_seen = f.stocks; name_text = String(f.data.raw.get("name", f.id)).to_upper() if f.data != null else f.id.to_upper()
	rail.fn = _rail; plate.fn = _plate; bust.fn = _bust; frame.fn = _frame; num.fn = _num; bolt.fn = _bolt; kit.fn = _kit; burst.fn = _burst
	for n: HudPart in [rail, plate, bust, frame, kit, bolt, num, burst]: add_child(n)
	bust.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for fc: String in ["_s", "_s_happy", "_s_hurt"]: UiKit.portrait(f.id, f.palette, fc)
	num.position = Vector2(NUM_X, NUM_Y); out = 0.0; tick()

func redraw() -> void: for n: HudPart in [rail, plate, bust, frame, kit, num, bolt, burst]: n.queue_redraw()

# ---------- what happened
func hit(level: int, angle: float) -> void:
	punch = [0.14, 0.20, 0.28, 0.38][clampi(level, 0, 3)]; punch_f = 0; shake_amp = [4.0, 6.0, 9.0, 13.0][clampi(level, 0, 3)]; flash = 3; num.queue_redraw()
	shake_dir = Vector2(cos(deg_to_rad(angle)), -sin(deg_to_rad(angle))); _face("_s_hurt", 26 + level * 10)
func scored() -> void: _face("_s_happy", 100)
func ko() -> void:
	pop = 0; pop_v = Vector2(1.6, -15.0); lost_f = 0; bust_out = true; rail.queue_redraw(); burst.queue_redraw()
func back() -> void: pop = -1; bust_out = false; out = OUT_MAX * 1.4; face_left = 0; _face("_s", 1)
func _face(n: String, frames: int) -> void:
	face_left = frames
	if face != n: face = n; bust.queue_redraw()

## See-through as one picture, not layer by layer: the block becomes a canvas group while it is faded.
func set_fade(to: float) -> void:
	if is_equal_approx(fade, to): return
	fade = move_toward(fade, to, 0.11); var grouped := fade < 0.995
	RenderingServer.canvas_item_set_canvas_group_mode(get_canvas_item(), RenderingServer.CANVAS_GROUP_MODE_TRANSPARENT if grouped else RenderingServer.CANVAS_GROUP_MODE_DISABLED, 10.0, true, 10.0, false)
	if not grouped: RenderingServer.canvas_item_clear(get_canvas_item())          # the group leaves its own rectangle behind
	self_modulate.a = fade

# ---------- every frame
func tick() -> void:
	t += 1; dead = f.dead; var over := dead and f.stocks <= 0 and max_stocks > 0
	if over != gone: gone = over; redraw()
	# number
	var p := clampi(int(floor(f.percent)), 0, 999)
	if p != shown:
		if punch_f > 6 and p > shown and shown >= 0: punch = 0.10; punch_f = 0
		shown = p; heat = UiKit.heat(f.percent); num.queue_redraw()
	if flash > 0:
		flash -= 1
		if flash == 0: num.queue_redraw()
	punch_f += 1; var k := 1.0 + punch * maxf(0.0, 1.0 - punch_f / 9.0)
	var frozen := f.hitlag > 0 and f.hitlag_victim; var amp := shake_amp if frozen else 0.0
	if not frozen and punch_f > 2: shake_amp = 0.0
	var sh := shake_dir * amp * (1.0 if (t >> 1) % 2 == 0 else -1.0)
	var wn := UiKit.width(str(shown), CAP) * 0.5
	num.scale = Vector2(k, k); num.position = Vector2(NUM_X + wn * (1.0 - k), NUM_Y - CAP * 0.5 * (1.0 - k)) + sh; num.visible = not dead
	# bolt: turns out with the damage, and hangs loose when it is nearly out
	var want := OUT_MAX * minf(pow(f.percent / 150.0, 0.85), 1.30) if not dead else OUT_MAX
	var d := want - out; var step := clampf(d, -9.0, 5.0)
	if absf(step) > 0.05: out += step; turn += step * TAU / UiKit.PITCH * 0.5; bolt.queue_redraw()
	bolt.position = BOLT + sh * 0.6; bolt.rotation = 0.0
	if f.percent >= 150.0 and not dead: bolt.rotation = deg_to_rad([2.5, 0.5, -2.5, -0.5][(t / 5) % 4]) * (2.4 if frozen else 1.0)
	if pop >= 0:
		pop += 1; bolt.position = BOLT + Vector2(pop_v.x * pop, pop_v.y * pop + 0.42 * pop * pop); bolt.rotation = pop * 0.42
		if pop < 14: burst.queue_redraw()
		elif pop == 14: burst.queue_redraw()
	bolt.visible = not gone and (pop < 70)
	# bust and plate
	if face_left > 0:
		face_left -= 1
		if face_left == 0 and face != "_s": face = "_s"; bust.queue_redraw()
	var by := 1.0 if bust_out or gone else 0.0
	if not is_equal_approx(bust_y, by): bust_y = move_toward(bust_y, by, 1.0 / UiKit.SLIDE); bust.queue_redraw()
	var sway := sh * 0.6; rail.position = sway; bust.position = sway; plate.position = sway; frame.position = sway; kit.position = sway
	# spare bolts, meter, kit window
	if f.stocks != stocks_seen: stocks_seen = f.stocks; rail.queue_redraw()
	if lost_f < 30: lost_f += 1; rail.queue_redraw()
	var full := f.meter >= 100.0 and not dead
	if full:
		full_f += 1
		if full_f <= 10 or full_f % 4 == 0: rail.queue_redraw(); plate.queue_redraw()
	elif full_f >= 0: full_f = -1; rail.queue_redraw(); plate.queue_redraw()
	if absf(f.meter - meter_seen) > 0.4: meter_seen = f.meter; rail.queue_redraw()
	var ks := HudKit.state(f.id, f.vars)
	if ks != kit_state: kit_state = ks; kit_f = 0; kit.queue_redraw()
	if kit_f < 8: kit_f += 1; kit.position += Vector2(0, -7.0 * maxf(0.0, 1.0 - kit_f / 5.0))

# ---------- drawing. Every function draws on its own layer
func _rail(ci: CanvasItem) -> void:
	var dark := gone; var y := RAIL_Y; var full := full_f >= 0
	var r := UiKit.plate(Rect2(140, y, 450, -y), [0, 0, 0, 0], false, true); UiKit.enamel(ci, r, UiKit.INK2, {"lit": false}, px)
	# player chip
	var cw := maxf(UiKit.width(tag, name_cap, 0.0) + 24.0, 58.0); var x := 178.0
	var nx := x + cw + 6.0; var nw := UiKit.width(name_text, name_cap)
	UiKit.fill(ci, UiKit.plate(Rect2(x, y + 1, cw, -y - 2), [0, 0, 0, 0], true, true), UiKit.CPU if dark else col, px)
	UiKit.text(ci, tag, Vector2(x + cw * 0.5, y + 24 + name_cap * 0.5), name_cap, UiKit.INK, {"align": 0.5}, px)
	# meter: a rack over the rail. Full: rack and name become one bright plate that says so
	if full:
		var sw := 116.0 if not compact else 4.0                                           # the spare bolts keep their place on the bright plate
		var w := (nx - x - 6.0 + 512.0 + 22.0 - nx) * clampf(1.0 - UiKit.away(full_f), 0.05, 1.0) if full_f < UiKit.SLIDE else 512.0 + 34.0 - nx
		var p := UiKit.plate(Rect2(nx - 1, METER_Y - 2, w, 2.0 - METER_Y - 1), [0, 0, 0, 0], true, true); UiKit.enamel(ci, p, UiKit.CHARGE, {"lit": false}, px)
		for i in 7:                                              # slanted bars run through it, on 4s
			var bx := nx - 60.0 + fmod(i * 60.0 + (full_f / 4) * 10.0, 420.0)
			for c in UiKit.clip(UiKit._ccw(p), UiKit._ccw(PackedVector2Array([Vector2(bx + 48, METER_Y - 2), Vector2(bx + 74, METER_Y - 2), Vector2(bx + 48, 0), Vector2(bx + 22, 0)]))): UiKit.fill(ci, c, Color("#C9F7FA"), px)
		var turns := compact and (full_f / 60) % 3 == 2        # small blocks have no room for both: the word gives way to the bolts for one second in three
		if full_f >= UiKit.SLIDE - 2 and not turns: UiKit.text(ci, "ULTIMATE", Vector2(nx + 14.0, -36.0 + maxf(30.0, name_cap) * 0.5), maxf(30.0, name_cap), UiKit.INK, {"max_w": 512.0 - sw + 18.0 - nx - 14.0, "small": true}, px)
	else:
		var room := 512.0 - (minf(max_stocks, 3.0) * 33.0 - 6.0 if max_stocks <= 3 else 64.0 + (name_cap - 24.0) * 3.0) - 24.0 - nx
		if room > nw * 0.72: UiKit.text(ci, name_text, Vector2(nx, y + 24 + name_cap * 0.5), name_cap, UiKit.PAPER if not dark else UiKit.CPU, {"max_w": room}, px)      # a name nobody can read is left out: bust and tag say who it is
		var m := UiKit.plate(Rect2(x + 8, METER_Y, MW, 18), [0, 0, 0, 0], true, true); var ms := UiShape.poly(m); UiKit.shape(ci, ms.backing(5.0), UiKit.INK, Transform2D(), px); UiKit.fill(ci, m, UiKit.INK2, px)
		var fx := x + 8 + MW * clampf(f.meter / 100.0, 0.0, 1.0)
		if f.meter > 1.0 and not dark:
			for c in UiKit.clip(UiKit._ccw(m), UiKit._ccw(PackedVector2Array([Vector2(0, METER_Y - 1), Vector2(fx + 3, METER_Y - 1), Vector2(fx - 3, METER_Y + 19), Vector2(0, METER_Y + 19)]))):
				UiKit.fill(ci, c, UiKit.CHARGE2, px)
				for h in UiKit.clip(UiKit._ccw(c), UiKit._ccw(PackedVector2Array([Vector2(0, METER_Y - 1), Vector2(900, METER_Y - 1), Vector2(900, METER_Y + 10), Vector2(0, METER_Y + 10)]))): UiKit.fill(ci, h, UiKit.CHARGE, px)
		for i in range(1, 4): var tx := x + 8 + MW * i / 4.0; UiKit.fill(ci, PackedVector2Array([Vector2(tx + 1, METER_Y), Vector2(tx + 5, METER_Y), Vector2(tx, METER_Y + 18), Vector2(tx - 4, METER_Y + 18)]), UiKit.INK, px)
	# spare bolts, right end
	var r0 := 13.0; var n := max_stocks; var sx := 512.0; var ink_hole := full; var cy := y * 0.5 if not full else -36.0
	if compact and full and (full_f / 60) % 3 != 2: return
	if n > 3 or (compact and full):
		var gx := sx - 46.0 - (maxf(28.0, name_cap) - 24.0) * 3.0; UiKit.bolt(ci, Vector2(gx, cy), r0, -0.4, 2.0, px); UiKit.text(ci, "×%d" % stocks_seen, Vector2(gx + 18.0, cy + maxf(28.0, name_cap) * 0.5), maxf(28.0, name_cap), UiKit.INK if ink_hole else UiKit.PAPER, {}, px); return
	for i in n:
		var c := Vector2(sx - (n - 1 - i) * 33.0, cy)
		if i < stocks_seen: UiKit.bolt(ci, c, r0, -0.4, 2.0, px)
		elif i == stocks_seen and lost_f < 16:                    # the lost one turns out and drops
			UiKit.hole(ci, c, r0, px); UiKit.bolt(ci, c + Vector2(0, lost_f * lost_f * 0.35 - lost_f * 2.4), r0, lost_f * 0.7, 2.0, px)
		else: UiKit.hole(ci, c, r0, px)

func _plate(ci: CanvasItem) -> void:
	var p := UiKit.plate(PLATE, [44, 14, 0, 18]); var c := col if not gone else Color("#5C5170")
	UiKit.enamel(ci, p, c.lerp(UiKit.PAPER, 0.5) if not gone else UiKit.light(c, 0.15), {"split": 0.42, "dark": c}, px)
	if full_f >= 0: UiKit.fill(ci, p, UiKit.CHARGE, px); UiKit.rays(ci, p, Vector2(92, -80), col, 9, (full_f / 4) * 0.11, px)

const BUST := Rect2(-2, -188, 188, 188)
func _bust(ci: CanvasItem) -> void:
	var tx := UiKit.portrait(f.id, f.palette, face)
	if tx == null: return
	var y := bust_y * bust_y * 215.0; var o := Vector2(BUST.position.x, BUST.position.y + y)
	# window: the plate's left side, cut corner and base hold the picture. Hair and brow may leave through the top and the right
	var win := PackedVector2Array([Vector2(16, 0), Vector2(0, -18), Vector2(0, -128), Vector2(74, -217), Vector2(200, -217), Vector2(200, 0)])
	var body := PackedVector2Array([o, o + Vector2(BUST.size.x, 0), o + BUST.size, o + Vector2(0, BUST.size.y)])
	for q: PackedVector2Array in Geometry2D.intersect_polygons(UiKit._ccw(win), UiKit._ccw(body)):
		var uv := PackedVector2Array()
		for v in q: uv.append((v - o) / BUST.size)
		ci.draw_colored_polygon(q, Color.WHITE if not gone else Color("#6F6485"), uv, tx)
func _frame(ci: CanvasItem) -> void:                             # the ink edge again, over the picture
	for s: Array in [[Vector2(-3, -14), Vector2(-3, -130)], [Vector2(-4, -126), Vector2(38, -176)], [Vector2(-4, -21), Vector2(17, 3)], [Vector2(12, 3), Vector2(177, 3)]]:
		var d: Vector2 = (s[1] - s[0]).normalized(); var n := d.orthogonal() * 3.0; UiKit.fill(ci, PackedVector2Array([s[0] + n, s[1] + n, s[1] - n, s[0] - n]), UiKit.INK, px)

func _num(ci: CanvasItem) -> void:
	var c := heat if flash <= 0 else Color.WHITE; var s := str(shown); var o := {"back": UiKit.INK, "back_w": 7.0, "drop": Vector2(4, 6)}
	var w := UiKit.width(s, CAP); var po := {"back": UiKit.INK, "back_w": 6.0, "drop": Vector2(3, 5), "small": true}
	if shown >= 150 and flash <= 0:                                           # the danger state has its own drawing, not only its own colour: a cream line round the figures
		o.back_w = KEY_INK; po.back_w = KEY_INK - 1.0; UiKit.text(ci, "%", Vector2(w + 4, 0), CAP * 0.44, c, po, px); UiKit.text(ci, s, Vector2.ZERO, CAP, c, o, px); o = {"back": UiKit.PAPER, "back_w": KEY}; po = {"back": UiKit.PAPER, "back_w": KEY - 1.0, "small": true}; w += 2.0
	UiKit.text(ci, "%", Vector2(w + 2, 0), CAP * 0.44, c, po, px); UiKit.text(ci, s, Vector2.ZERO, CAP, c, o, px)
const KEY := 4.0; const KEY_INK := 10.0

func _bolt(ci: CanvasItem) -> void:
	if pop >= 0:                                                 # flying: the whole bolt
		UiKit.bolt_side(ci, Vector2(0, 40), 60.0, pop * 0.8, 26.0, px); return
	UiKit.bolt_side(ci, Vector2.ZERO, out, turn, 26.0, px)
	UiKit.fill(ci, PackedVector2Array([Vector2(-23, -4), Vector2(23, -4), Vector2(20, 5), Vector2(-26, 5)]), UiKit.INK, px)      # the collar it turns in
	if out > 14.0: UiKit.axis(ci, Vector2(0, -out - 34.0), Vector2(0, -OUT_MAX - 62.0), UiKit.INK, 3.0, px)

func _burst(ci: CanvasItem) -> void:
	if pop < 0 or pop >= 14: return
	var c := BOLT + Vector2(0, -20); var k := pop / 14.0
	if pop < 8: UiKit.fill(ci, UiKit.star(c, 92.0 - pop * 4.0, 4, 0.16, 0.2), UiKit.INK, px); UiKit.fill(ci, UiKit.star(c, 80.0 - pop * 6.0, 4, 0.13, 0.2), UiKit.BRASS_HI, px)
	for i in 6:
		var a := -PI * 0.5 + (i - 2.5) * 0.52; var u := Vector2.from_angle(a); var r0 := 40.0 + 90.0 * k; var r1 := r0 + 44.0 * (1.0 - k)
		UiKit.fill(ci, PackedVector2Array([c + u * r0 + u.orthogonal() * 4.0, c + u * r1, c + u * r0 - u.orthogonal() * 4.0]), UiKit.INK, px)

func _kit(ci: CanvasItem) -> void:
	if not HudKit.has(f.id) or gone: return
	var p := UiKit.plate(Rect2(-40, -66, 72, 72), [18, 0, 18, 0]); UiKit.enamel(ci, p, HudKit.tile_color(f.id, f.vars), {"lit": false}, px); HudKit.draw(ci, f.id, f.palette, f.vars, Vector2(-41, -61), px)

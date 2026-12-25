extends SceneTree
## Draws the fighter at the active frames of its moves, with what the simulation really uses on top.
## art/shot.sh res://src/tools/hitbox_sheet.gd -- <fighter> <moves|states|all> out.png [cols] [cell_px] [flags]
## moves: "f_heavy,u_tilt" (each active frame, at most 6 a move), "f_heavy@5,14,16" (these frames), "all". States: "=idle,crouch,down,shield".
## flags, split by ",": big (fully charged heavy), off (kit value boot = false), span=3.6 (world units a cell), max=6 (frames a move), clean (no boxes)
## Red = hits, blue = can be hit, yellow = swollen part as a target, green = grab, violet = shield. White cross = f.pos.

const RED := Color("ff2a2a"); const BLUE := Color("1f6bff"); const YELLOW := Color("ffb400"); const GREEN := Color("14b85a"); const VIOLET := Color("a04be0")
var flags := {}
var vp: SubViewport
var span := 3.6

func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var id := a[0]; var cols := int(a[3]) if a.size() > 3 else 6; var cell := int(a[4]) if a.size() > 4 else 300
	if a.size() > 5:
		for x in a[5].split(","): flags[x.get_slice("=", 0)] = float(x.get_slice("=", 1)) if x.contains("=") else 1.0
	span = flags.get("span", 6.0 if flags.has("big") else 3.6)
	var shots := []; var data := FighterData.get_for(id); var ids: Array = a[1].split(",")
	if a[1] == "all": ids = data.moves.keys().filter(func(k: String) -> bool: return not data.moves[k].hitboxes.is_empty() or data.moves[k].has("grab"))
	if a[1].begins_with("="):
		for s in a[1].substr(1).split(","): shots.append(_state(id, s))
	else:
		# "@" lists contain commas too: glue numbers back to the move before them
		var list: Array[String] = []
		for s: String in ids:
			if s.is_valid_int() and not list.is_empty(): list[-1] += "," + s
			else: list.append(s)
		for s in list: shots.append_array(_move(id, s))
	var rows := int(ceil(shots.size() / float(cols))); _view(cols, rows, cell)
	var lib := AnimLibrary.get_for(id)
	for i in shots.size(): _draw(shots[i], lib, Vector3((i % cols + 0.5) * span, -(int(i / float(cols)) + 1) * span + span * 0.27, 0), cell)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(a[2]); print("ok ", a[2], " ", shots.size(), " pictures"); quit()

# ---------- what the simulation says
func _sim(id: String) -> MatchSim:
	var s := MatchSim.new(); s.setup({"seed": 1, "stage": "test_flat", "stocks": 0, "ready": 0, "fighters": [{"id": id}]}); return s

func _state(id: String, s: String) -> Dictionary:
	var sim := _sim(id); var f := sim.fighters[0]; var h := InputFrame.new(); f.facing = 1; f.set_state(s); h.shield = s == "shield"; h.stick = Vector2(0, -0.6) if s == "crouch" else Vector2.ZERO
	for k in 12: sim.tick([h])
	return _snap(sim, f, s)

func _move(id: String, spec: String) -> Array:
	var mid := spec.get_slice("@", 0); var out := []; var sim := _sim(id); var f := sim.fighters[0]; var m: Dictionary = f.data.moves.get(mid, {})
	if m.is_empty(): push_error("no move " + mid); return out
	var want := []
	if spec.contains("@"): want = Array(spec.get_slice("@", 1).split(",")).map(func(x: String) -> int: return int(x))
	else:
		for h: Dictionary in m.hitboxes + ([m.grab] if m.has("grab") else []): for n in range(h.frames[0], h.frames[1] + 1): if not want.has(n): want.append(n)
		var most := int(flags.get("max", 6)); want.sort()
		if want.size() > most:
			var few := []
			for i in most: few.append(want[roundi(i * (want.size() - 1) / float(maxi(1, most - 1)))])
			want = few
		if flags.has("big") and m.has("big"): want.push_front(m.charge.frame)
	f.facing = 1; f.vars.boot = not (flags.has("off") or mid.ends_with("_off"))
	if m.air or mid == "d_special": SimMotion.leave_ground(f); f.pos.y = 150.0
	SimMoves.start(sim, f, mid); f.move = m
	var big: bool = flags.has("big") and m.has("charge"); var h := InputFrame.new()
	for t in 200:
		if f.move != m: break
		h.attack = big and f.charge < 1.0
		if big and f.charge_frames == m.charge.max + 7 and want.has(m.charge.frame): out.append(_snap(sim, f, mid + " full charge")); want.erase(m.charge.frame)
		if big and f.charge_frames < m.charge.max + 8: h.attack = true
		sim.tick([h])
		if f.move == m and not f.holding and want.has(f.move_frame): out.append(_snap(sim, f, "%s %d" % [mid, f.move_frame])); want.erase(f.move_frame)
	return out

func _snap(sim: MatchSim, f: SimFighter, title: String) -> Dictionary:
	var r := sim.rules; var o := f.pos; var s := {"title": title, "anim": f.anim, "frame": f.anim_frame, "facing": f.facing, "big": f.big, "part": f.move.big.part if f.move.has("big") else "", "caps": [], "boot": f.vars.get("boot", true)}
	if f.is_shielding(): var b := f.shield_ball(r); s.caps.append([Vector2(b.x, b.y) - o, Vector2(b.x, b.y) - o, b.z, VIOLET])
	for h: Dictionary in f.hurtboxes(): s.caps.append([f.world(h.a) - o, f.world(h.b) - o, h.r, BLUE])
	var p := SimMoves.big_part(f, r)
	if not p.is_empty(): s.caps.append([p[0] - o, p[1] - o, p[2], YELLOW])
	if f.move.has("grab") and f.move_frame >= f.move.grab.frames[0] and f.move_frame <= f.move.grab.frames[1]: var g: Vector2 = f.world(f.move.grab.offset) - o; s.caps.append([g, g, f.move.grab.radius, GREEN])
	SimMoves.build_boxes(f, r)
	for b: Dictionary in f.boxes: s.caps.append([b.a - o, b.b - o, b.r, RED])
	return s

# ---------- drawing
func _view(cols: int, rows: int, cell: int) -> void:
	vp = SubViewport.new(); vp.size = Vector2i(cols * cell, rows * cell); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.msaa_3d = Viewport.MSAA_4X; vp.own_world_3d = true; root.add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("e9ded0"); var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = rows * span; cam.position = Vector3(cols * span / 2.0, -rows * span / 2.0, 20); vp.add_child(cam); cam.current = true

func _draw(s: Dictionary, lib: AnimLibrary, at: Vector3, cell: int) -> void:
	var m := FighterModel.new(); vp.add_child(m); m.setup(lib_id(lib)); m.position = at; m.facing = s.facing; m.ink.set_shader_parameter("width_px", maxf(1.5, cell / span * 1.8 * 0.0105))
	if m.has_tag("noboot"): m.set_tag_visible("noboot", not s.boot); m.set_tag_visible("boot", s.boot)
	var known := lib.has(s.anim)
	for k in range(14, -1, -1):
		var p := lib.sample(s.anim if known else "idle", maxf(0.0, s.frame - k)).duplicate()
		if s.big > 1.01 and s.part != "": var sc: Dictionary = (p.get("sc", {}) as Dictionary).duplicate(); sc[s.part] = float(sc.get(s.part, 1.0)) * s.big; p.sc = sc
		m.apply(p, true)
	_strip(PackedVector3Array([at + Vector3(-span * 0.47, 0, -3), at + Vector3(span * 0.47, 0, -3)]), 0.015, Color("b9a994"))
	for e in 2: var d := Vector3(0.09, 0.0, 0) if e == 0 else Vector3(0, 0.09, 0); _strip(PackedVector3Array([at - d + Vector3(0, 0, 4), at + d + Vector3(0, 0, 4)]), 0.02, Color.WHITE)
	if not flags.has("clean"):
		for c: Array in s.caps: _capsule(at, c[0] * 0.1, c[1] * 0.1, c[2] * 0.1, c[3])
	var lb := Label3D.new(); lb.text = s.title + ("" if known else "  (no anim '%s')" % s.anim); lb.font_size = 36; lb.pixel_size = 0.0045 * span / 3.6; lb.modulate = Color("30203c"); lb.outline_size = 0; lb.position = at + Vector3(0, -span * 0.215, 5); vp.add_child(lb)
func lib_id(lib: AnimLibrary) -> String:
	for k: String in AnimLibrary._cache: if AnimLibrary._cache[k] == lib: return k
	return ""

func _mesh(pts: PackedVector3Array, c: Color) -> void:
	var im := ImmediateMesh.new(); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = c; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; mt.no_depth_test = true
	if c.a < 1.0: mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, mt)
	for p in pts: im.surface_add_vertex(p)
	im.surface_end(); var mi := MeshInstance3D.new(); mi.mesh = im; vp.add_child(mi)
func _strip(p: PackedVector3Array, w: float, c: Color) -> void:
	var o := PackedVector3Array()
	for i in p.size() - 1:
		var d := (p[i + 1] - p[i]).normalized(); var n := Vector3(-d.y, d.x, 0) * w * 0.5
		o.append_array([p[i] + n, p[i + 1] + n, p[i] - n, p[i] - n, p[i + 1] + n, p[i + 1] - n])
	_mesh(o, c)
func _capsule(o: Vector3, p: Vector2, q: Vector2, r: float, c: Color) -> void:
	var ring := PackedVector3Array(); var d := (q - p).angle() if p != q else 0.0; var z := 4.0 if c == RED or c == GREEN else 3.0
	for i in 21: var t := d + PI / 2 + PI * i / 20.0; ring.append(o + Vector3(p.x + cos(t) * r, p.y + sin(t) * r, z))
	for i in 21: var t := d - PI / 2 + PI * i / 20.0; ring.append(o + Vector3(q.x + cos(t) * r, q.y + sin(t) * r, z))
	ring.append(ring[0]); var fan := PackedVector3Array(); var mid := o + Vector3((p.x + q.x) * 0.5, (p.y + q.y) * 0.5, z)
	for i in ring.size() - 1: fan.append_array([mid, ring[i], ring[i + 1]])
	_mesh(fan, Color(c, 0.22)); _strip(ring, 0.025 * span / 3.6, c)

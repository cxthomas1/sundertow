extends RefCounted
## The picture: camera, sizes of the hits, tags, aura data, outline passes. Reads the simulation, draws nothing (headless).

func _cam(t: TestRig) -> CameraRig:
	var c := CameraRig.new(); c.setup(t.sim.stage.camera); c.hud_share = 1.0 - (Hud.BASE - HudBlock.HEIGHT - 8.0) / 1080.0; c.open_on(t.sim); return c
## Where a height in the world is in the picture: 0 = top, 1 = bottom.
func _share(c: CameraRig, y: float) -> float: return 0.5 - (y - c.view_center().y) / c.view_height()

func test_floor_stays_above_the_hud(t: TestRig) -> void:
	CameraRig.fighter_size = 1.0; t.start(["skip", "skip"], {"stage": "open_palm", "ready": 150}); var c := _cam(t); var floor_y := CameraRig.floor_y(t.sim); var worst := 0.0
	for i in 150: t.run(); c.tick(t.sim); worst = maxf(worst, _share(c, floor_y))
	t.check(worst < 1.0 - c.hud_share, "READY: the main floor is at %.3f of the picture, the HUD starts at %.3f" % [worst, 1.0 - c.hud_share]); worst = 0.0
	for at: Array in [[-60.0, 60.0], [-8.0, 8.0], [50.0, 66.0], [-66.0, 30.0]]:
		t.put(0, at[0]); t.put(1, at[1])
		for i in 90: t.run(); c.tick(t.sim); worst = maxf(worst, _share(c, floor_y))
	t.check(worst < 1.0 - c.hud_share, "fight: the main floor goes down to %.3f, the HUD starts at %.3f" % [worst, 1.0 - c.hud_share]); c.free(); CameraRig.fighter_size = 0.0

func test_fighters_are_larger_on_a_phone(t: TestRig) -> void:
	var got := []
	for k: float in [1.0, float(CameraRig.numbers().touch_size)]:
		CameraRig.fighter_size = k; t.start(["skip", "skip"], {"stage": "open_palm"}); t.put(0, -9.0, 0.0, 1); t.put(1, 9.0, 0.0, -1); var c := _cam(t)
		for i in 240: t.run(); c.tick(t.sim)
		got.append(float(t.f(0).data.height) / c.view_height()); c.free()
	t.check(got[1] >= 0.22, "phone, two close together: %.3f of the picture height, wanted 0.22" % got[1]); t.check(got[0] >= 0.18 and got[1] > got[0], "computer: %.3f" % got[0]); CameraRig.fighter_size = 0.0

func test_close_up_of_the_ultimate(t: TestRig) -> void:
	t.start(["skip", "skip"], {"stage": "open_palm"}); var c := _cam(t); var u: Dictionary = c.n.closeup; var long: int = int(u.frames[1]) - int(u.frames[0]); t.check(long >= 25 and long <= 30, "the close-up lasts %d frames, wanted 25 to 30" % long)
	var plain := _cam(t); c.tick(t.sim); plain.tick(t.sim); c.set_cut(Vector2(0, 14), 10.0, 9.0, long); t.check(c.view_height() < 11.0, "it starts at once"); var shown := 0
	for i in 60: c.tick(t.sim); plain.tick(t.sim); shown += 1 if c.cutting() else 0
	t.near(shown, long, 1.0, "frames in the close-up"); t.near(c.view_height(), plain.view_height(), 0.01, "and back where the match is by now"); c.free(); plain.free()

func test_aura_is_only_data(t: TestRig) -> void:
	var s := FighterModel.aura_data("skip", {}); t.check(not s.is_empty() and s.rest.tongues.size() == 3, "one main tongue and two small ones at rest"); t.same(FighterModel.aura_data("nobody", {}), {}, "no entry, no fire")
	var o := FighterModel.aura_data("nobody", {"aura": {"color": "#ff0000", "bone": "hand_n", "rest": {"tall": 1.5}}}); t.same(o.color, "#ff0000", "own colour"); t.same(o.bone, "hand_n", "own bone"); t.near(o.rest.tall, 1.5, 0.001, "own height"); t.near(o.rest.wide, s.rest.wide, 0.001, "the rest from default")
	t.check(absf(float(FighterModel.aura_data("skip", {}).rest.tall) - 1.5) > 0.1, "one fighter's numbers do not change the default")

func test_tags_move_apart(t: TestRig) -> void:
	t.start(["skip", "skip", "skip", "skip"], {"stage": "open_palm"}); var all: Array[HudMarks] = []
	for i in 4:
		t.f(i).cpu_level = 5 if i > 0 else 0; var b := HudBlock.new(); b.setup(t.f(i)); t.same(b.tag, "CPU %d" % (i + 1) if i > 0 else "P1", "tag"); t.check(b.col == UiKit.player(i), "a CPU has the colour of its place"); var m := HudMarks.new(); m.setup(t.f(i), b.col, b.tag); m.pin.visible = true; m.pin.position = Vector2(900.0 + i * 20.0, 400.0); all.append(m); b.free()
	for i in 30: HudMarks.spread(all, 1920.0)
	for i in 3: var gap := (all[i + 1].pin.position.x + all[i + 1].side - all[i + 1].tag_width() * 0.5) - (all[i].pin.position.x + all[i].side + all[i].tag_width() * 0.5); t.check(gap > 4.0, "tags %d and %d: gap %.1f" % [i, i + 1, gap])
	for i in 4: all[i].pin.position.x = 300.0 * (i + 1)
	for i in 40: HudMarks.spread(all, 1920.0)
	t.check(all.all(func(m: HudMarks) -> bool: return m.side == 0.0), "and back when there is room")
	for m in all: m.free()

func test_outline_passes(t: TestRig) -> void:
	var m := FighterModel.new(); m.setup("skip", 0); t.check(m.ink.next_pass == null, "no extra pass in a normal picture"); m.set_xray(true, Color.RED); m.set_rim(Color.WHITE, 2.0, 3.0); t.check(m.ink.next_pass == m._rim and m._rim.next_pass == m._xray and m._xray.next_pass == null, "pale line, then what is hidden")
	m.set_xray(false); t.check(m.ink.next_pass == m._rim and m._rim.next_pass == null, "only the pale line"); m.set_rim(Color.WHITE, 0.0, 3.0); t.check(m.ink.next_pass == null, "both off again"); m.free()

## A whole match picture: tags wait for READY, sizes of the hits, the victim is drawn further out while the picture stands still.
func test_match_picture(t: TestRig) -> void:
	t.start(["skip", "skip"], {"stage": "open_palm", "ready": 150}); var v := MatchView.new(); (Engine.get_main_loop() as SceneTree).root.add_child(v); v.setup(t.sim, "open_palm"); var early := 0
	for i in 150:
		t.run(); v.tick()
		if v.hud.banner.id == "ready" and v.hud.marks.any(func(m: HudMarks) -> bool: return m.visible): early += 1
	t.same(early, 0, "frames with tags behind the word READY"); t.run(5); v.tick(); t.check(v.hud.marks[0].visible, "tags are there when the fight starts")
	var mv: Dictionary = t.f(0).data.moves; var size := func(id: String, kb := 20.0) -> int: return v.fx.hit_size(t.sim, {"attacker": 0, "victim": 1, "id": id, "damage": float(mv[id].hitboxes[0].damage), "kb": kb})
	t.same(size.call("jab1"), 0, "jab"); t.check(size.call("f_tilt") in [1, 2], "tilt: %d" % size.call("f_tilt")); t.same(size.call("f_heavy"), 3, "heavy"); t.check(size.call("jab1", 400.0) < 3 or v.fx.ko_hit(t.sim, {"victim": 1, "kb": 400.0}), "a jab is only the largest when it takes a life")
	t.put(0, -4.0, 0.0, 1); t.put(1, 4.0, 0.0, -1); t.hold(0, {"attack": true}); var out := 0.0
	for i in 30:
		t.run(); v.tick()
		if t.f(1).hitlag > 0: out = maxf(out, v.fighters[1].position.x * 10.0 - t.f(1).pos.x)
	t.check(out > 1.5, "the struck one is drawn %.2f u further out" % out); v.free()

## Whoever is launched stays in the picture as long as the stage lets the camera look there. At most 10 frames without: catching up faster than that makes the picture jump (more than 7% in one frame).
func test_launched_fighter_stays_in_the_picture(t: TestRig) -> void:
	CameraRig.fighter_size = 1.0
	for c: Array in [["up", Vector2(0, 1), 5.0], ["side", Vector2(1, 0), 8.0]]:
		t.start(["skip", "skip"], {"stage": "open_palm"}); t.put(0, -9.0, 0.0, 1); t.put(1, -9.0 + float(c[2]), 0.0, -1); t.f(1).percent = 60.0; var cam := _cam(t); var lost := 0; var b: Dictionary = t.sim.stage.camera; var top := 0.0
		for i in 60: t.run(); cam.tick(t.sim)
		t.hold(0, {"cstick": c[1]}); t.run(2); cam.tick(t.sim); cam.tick(t.sim); t.hold(0, {})
		for i in 100:
			t.run(); cam.tick(t.sim); var p := t.f(1).pos + Vector2(0, 8.0); var d := (p - cam.view_center()) / cam.view_height(); top = maxf(top, p.length())
			if p.x < b.r and p.y < b.t and (absf(d.x) > 0.5 * cam.aspect or absf(d.y) > 0.5): lost += 1
		t.check(top > 60.0, "launched %s: flew only %.0f u" % [c[0], top]); t.check(lost <= 10, "launched %s: %d frames out of the picture" % [c[0], lost]); cam.free()
	CameraRig.fighter_size = 0.0

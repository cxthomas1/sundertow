extends UiScreen
## The first thing anybody sees: our lettering, the fighter in full flight, the open palm behind her. Any button on any device starts.
const KICK := {"at": [0.02, 0.98, 0], "dist": 1.78, "fov": 60.0, "yaw": 22.0, "pitch": -12.0, "roll": 10.0}
const POSE := {"base": "fa_hit", "hn": [-0.75, 0.5, 0.4], "en": [-0.6, -0.5, 0.6], "h": [-18, 22, -4], "x": "shout"}
var logo := UiLogo.new(); var call_: HudPart; var line: HudPart

func has_back() -> bool: return false
func _open(a: Dictionary) -> void:
	leave = 10; app.set_place(true); app.backdrop.look(Vector2(18, 58), 168.0, true)
	app.under.add_child(logo); logo.position = Vector2(960, 262); logo.scale = Vector2(0.80, 0.80); logo.redraw()
	app.hero.visible = true; app.hero.look(KICK)
	var h := app.hero.actors[0]; var p: Dictionary = h.lib.poses.get(POSE.base, h.lib.poses["default"]).duplicate(true); p.merge(POSE, true); h.hold(p); h.aura = 1.15
	line = layer(_line, true); call_ = layer(_call)
	if not a.get("back", false): logo.enter(); app.audio.play_music("theme", 0.0)
	else: app.audio.play_music("menu")

func _tick() -> void:
	logo.tick(); var k := pow(clampf(out / 8.0, 0.0, 1.0), 1.6) if out >= 0 else 0.0
	logo.position = Vector2(960 - 1900.0 * k, 262); line.position.x = -1900.0 * k; call_.position = Vector2(0, UiKit.away(t - 14) * 260.0 + k * 300.0)
	if t == 9: sound("lock")
	if t % 8 == 0: call_.queue_redraw()
	if t == 60 * 44 and app.audio.music_name() == "theme": app.audio.play_music("menu", 1.0)
	if out < 0: app.hero.position = app.hero.area.position + Vector2(-14, 40 + sin(t * 0.03) * 7.0)      # she hangs in the air

func press(e: Dictionary) -> bool:
	if out >= 0: return false
	sound("start"); app.go("menu", {}, false); return e.act != ""
func click(_id: Variant, _p: Vector2) -> void: press({"act": "ok", "dev": "mouse"})
func close() -> void: super(); logo.queue_free()

func _line(ci: CanvasItem) -> void:
	var y := 446.0; var x := 128.0                             # the tag line stands in project.godot (config/description), " / " starts a new plate
	for part: String in String(ProjectSettings.get_setting("application/config/description", "")).to_upper().split(" / ", false):
		var q := [part, x]; x -= 16.0
		var w := UiKit.width(q[0], 32.0) + 76.0; UiKit.enamel(ci, UiKit.plate(Rect2(q[1], y, w, 58), [0, 0, 0, 0], true, true), UiKit.INK, {"edge": 0.0, "lit": false}); UiKit.text(ci, q[0], Vector2(q[1] + w * 0.5, y + 45), 32.0, UiKit.PAPER, {"align": 0.5}); y += 64.0
func _call(ci: CanvasItem) -> void:
	var s := "TAP THE SCREEN" if app.dev == "touch" or DeviceInput.touch != null else "PRESS ANY BUTTON"; var on := (t / 8) % 8 < 6; var w := UiKit.width(s, 46.0) + 200.0; var r := Rect2(96, 896, w, 116)
	UiKit.enamel(ci, UiKit.plate(r, [0, 0, 0, 0], true, true), UiKit.PICK if on else UiKit.PICK2, {"edge": 7.0, "lit": false})
	UiParts.core(ci, Vector2(r.position.x + 74, r.get_center().y), 28.0, on, UiKit.PAPER); UiKit.text(ci, s, Vector2(r.position.x + 124, r.position.y + 82), 46.0, UiKit.INK)

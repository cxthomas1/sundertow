class_name Showcase
extends Sprite2D
## Fighters drawn large and live on a clear picture, for title, menus, select and results. Own small 3D world, so words can stand behind them.
## The picture covers a rectangle of the 1920x1080 screen. Call tick() once per 60 Hz frame.

class Actor:
	var id := ""; var model: FighterModel; var lib: AnimLibrary
	var anim := "idle"; var f := 0.0; var speed := 1.0; var pose := {}      # pose: a fixed pose instead of the animation
	var at := Vector3.ZERO; var facing := 1; var aura := 0.7; var blink := 90; var flash := 0.0; var turn := 0.0      # turn: degrees round the own axis
	func play(a: String, from := 0.0) -> void: pose = {}; anim = a if lib.has(a) else "idle"; f = from
	func hold(p: Dictionary) -> void: pose = AnimLibrary._full(p, model.meta.get("stance", {}))

static var samples := Viewport.MSAA_4X       # against stairs. WebLink takes two on a phone: half the memory of this picture
## true: a figure is drawn once when it or the view has changed and stands still then. For iPhones that lose the picture with a second 3D view (web/shell.js, ways)
static var stills := false
var _was := []; var _until := 0
var vp := SubViewport.new(); var cam := Camera3D.new(); var actors: Array[Actor] = []
var area := Rect2(0, 0, 1920, 1080)
var line := 0.0062                       # ink width as a share of the fighter's height in the picture
var view := {"at": [0, 0.85, 0], "dist": 6.0, "fov": 22.0, "yaw": 0.0, "pitch": 0.0, "roll": 0.0}
var _goal := {}; var _from := {}; var _move_f := 0; var _move_n := 0

func _init() -> void:
	centered = false; vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; add_child(vp); vp.add_child(cam); cam.near = 0.05; cam.far = 60.0
	var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA; material = m; texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; texture = vp.get_texture()

func setup(r: Rect2, v := {}) -> void: vp.msaa_3d = samples; area = r; view.merge(v, true); fit(); _place()

## Match the picture to the real size of the screen.
func fit() -> void:
	var k := clampf(1.0 / UiKit.pixel, 0.5, 2.0); var s := Vector2i((area.size * k).round()); if vp.size != s: vp.size = s
	position = area.position; scale = area.size / Vector2(s)

func add(id: String, palette: int, at := Vector3.ZERO, facing := 1) -> Actor:
	var a := Actor.new(); a.id = id; a.model = FighterModel.new(); vp.add_child(a.model); a.model.setup(Roster.folder(id), palette); a.lib = AnimLibrary.get_for(Roster.folder(id)); a.at = at; a.facing = facing; a.f = actors.size() * 23.0
	if a.model.has_tag("noboot"): a.model.set_tag_visible("noboot", false)
	actors.append(a); _light(a); _step(a); return a

func drop(a: Actor) -> void: actors.erase(a); a.model.queue_free()
func clear() -> void: for a: Actor in actors.duplicate(): drop(a)

## The camera goes to another view in n frames, fast first. n = 0: at once.
func look(v: Dictionary, n := 0) -> void:
	_from = view.duplicate(true); _goal = view.duplicate(true); _goal.merge(v, true); _move_f = 0; _move_n = n
	if n <= 0: view = _goal.duplicate(true); _place()

func tick() -> void:
	if _move_f < _move_n:
		_move_f += 1; var k := 1.0 - pow(1.0 - _move_f / float(_move_n), 3.0)
		for q: String in ["dist", "fov", "yaw", "pitch", "roll"]: view[q] = lerpf(_from[q], _goal[q], k)
		view.at = [lerpf(_from.at[0], _goal.at[0], k), lerpf(_from.at[1], _goal.at[1], k), lerpf(_from.at[2], _goal.at[2], k)]; _place()
	if stills:
		var now := [vp.size, view.at, view.dist, view.yaw, view.pitch]; for a in actors: now.append_array([a.id, a.anim, a.at, a.facing, a.turn, a.aura, a.flash, a.pose.hash(), a.model.get_instance_id()])
		if now != _was: _was = now; _until = Engine.get_frames_drawn() + 3          # drawn pictures, not ticks: a slow phone has several ticks for one picture. Three: the first may come before the figure is ready
		var on := Engine.get_frames_drawn() < _until; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
		if not on: return
	for a in actors: _step(a)

func _step(a: Actor) -> void:
	var p: Dictionary
	if a.pose.is_empty(): p = a.lib.sample(a.anim, a.f)
	else: # a held pose breathes a little, on 3s like a drawing
		p = a.pose.duplicate(); var s := sin(floorf(a.f / 3.0) * 0.11); p.c = [p.c[0] + s * 1.6, p.c[1], p.c[2]]; p.h = [p.h[0] - s * 1.2, p.h[1], p.h[2]]; p.off = [p.off[0], p.off[1] + s * 0.012]
	a.f += a.speed; a.blink -= 1
	if a.blink <= 0: a.blink = 140 + int(a.f * 7.0) % 90
	if a.blink < 5 and p.get("x", 0) is String and p.x in ["idle", "happy"] or a.blink < 5 and p.get("x", 0) is int: p = p.duplicate(); p.x = "blink"
	a.model.facing = a.facing; a.model.position = a.at; a.model.rotation_degrees.y = a.turn; a.model.aura_power = a.aura; a.model.apply(p, true)
	a.flash = maxf(0.0, a.flash - 0.12); a.model.set_flash(Color.WHITE, a.flash)

func _basis() -> Basis: return Basis(Vector3.UP, deg_to_rad(view.yaw)) * Basis(Vector3.RIGHT, -deg_to_rad(view.pitch)) * Basis(Vector3.BACK, deg_to_rad(view.roll))
func _place() -> void:
	var b := _basis(); cam.fov = view.fov; cam.transform = Transform3D(b, Vector3(view.at[0], view.at[1], view.at[2]) + b * Vector3(0, 0, view.dist))
	for a in actors: _light(a)
## The light belongs to the picture, not to the room: it turns with the camera.
func _light(a: Actor) -> void:
	var y := Basis(Vector3.UP, deg_to_rad(view.yaw)); a.model.mat.set_shader_parameter("key_dir", y * Vector3(-0.45, 0.75, 0.62)); a.model.mat.set_shader_parameter("rim_dir", y * Vector3(0.70, 0.40, -0.72))
	var px_u := vp.size.y / (2.0 * float(view.dist) * tan(deg_to_rad(float(view.fov)) * 0.5)); a.model.ink.set_shader_parameter("width_px", clampf(px_u * 1.7 * line, 1.5, 14.0))
## Where a point of the small world is on the screen.
func on_screen(p: Vector3) -> Vector2: return area.position + cam.unproject_position(p) * scale

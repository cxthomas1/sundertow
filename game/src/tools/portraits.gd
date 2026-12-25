extends SceneTree
## Renders fighter busts with the real game shader on a transparent background.
## art/shot.sh res://src/tools/portraits.gd -- <fighter|all> [palette|all] [contact_sheet.png]
## Writes res://assets/ui/portraits/<id>_<palette>.png (1024 px, menus) and <id>_<palette>_s.png, _s_happy.png, _s_hurt.png (320 px, HUD: a tighter crop).
## Framing and pose per fighter: assets/ui/portraits/bust.json. Colours come out straight (not premultiplied).
## Tuning: --cfg=/abs/other.json reads another file, --dry writes only the contact sheet.
const DIR := "res://assets/ui/portraits/"
const BIG := 1024
const SMALL := 320
var dry := false
const SS := 2                            # everything is drawn larger and scaled down, so ink lines stay clean

func _initialize() -> void:
	var a: Array = []; var path := DIR + "bust.json"
	for w in OS.get_cmdline_user_args():
		if w == "--dry": dry = true
		elif w.begins_with("--cfg="): path = w.substr(6)
		else: a.append(w)
	var cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var ids: Array = cfg.keys().filter(func(k: String) -> bool: return not k.begins_with("_")) if a[0] == "all" else [a[0]]
	var sheet: Array[Image] = []; await process_frame
	for id: String in ids:
		var c: Dictionary = cfg[id]; var n: int = FighterModel.load_model(id).meta.get("palettes", [0]).size()
		var pals: Array = range(n) if a.size() < 2 or a[1] == "all" else [int(a[1])]
		for p: int in pals:
			for f: String in c.faces:
				var im := await _bust(id, p, c, c.faces[f])
				if not f.begins_with("_s"): _save(im, BIG, "%s_%d%s" % [id, p, f]); im.resize(SMALL, SMALL, Image.INTERPOLATE_LANCZOS); sheet.append(im)
				else: sheet.append(_save(im, SMALL, "%s_%d%s" % [id, p, f]))
	if a.size() > 2:
		var w := Image.create(mini(6, sheet.size()) * SMALL, int(ceil(sheet.size() / 6.0)) * SMALL, false, Image.FORMAT_RGBA8); w.fill(Color("e9ded0"))
		for i in sheet.size(): w.blend_rect(sheet[i], Rect2i(0, 0, SMALL, SMALL), Vector2i(i % 6 * SMALL, int(i / 6.0) * SMALL))
		w.save_png(a[2])
	print("ok ", sheet.size(), " portraits"); quit()

func _save(src: Image, size: int, n: String) -> Image:
	var im: Image = src.duplicate(); im.premultiply_alpha(); im.resize(size, size, Image.INTERPOLATE_LANCZOS)
	# back to straight alpha, and give fully clear pixels the ink colour so filtering never shows a light fringe
	for y in size:
		for x in size:
			var c := im.get_pixel(x, y)
			im.set_pixel(x, y, Color(0.10, 0.06, 0.14, 0.0) if c.a < 0.004 else Color(minf(c.r / c.a, 1.0), minf(c.g / c.a, 1.0), minf(c.b / c.a, 1.0), c.a))
	if not dry: im.save_png(ProjectSettings.globalize_path(DIR + n + ".png"))
	return im

func _bust(id: String, pal: int, c: Dictionary, face: Dictionary) -> Image:
	var vp := SubViewport.new(); vp.size = Vector2i(BIG * SS, BIG * SS); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp)
	var m := FighterModel.new(); vp.add_child(m); m.setup(id, pal)
	if m.has_tag("noboot"): m.set_tag_visible("noboot", false)
	var k: Array = c.get("key", [-0.45, 0.75, 0.62]); m.mat.set_shader_parameter("key_dir", Vector3(k[0], k[1], k[2]))
	var pose: Dictionary = c.pose.duplicate(true); pose.merge(face, true); pose.erase("cam")
	var full := AnimLibrary._full(pose, m.meta.get("stance", {}))
	for i in 30: m.apply(full, true)
	var q: Dictionary = c.cam.duplicate(); q.merge(face.get("cam", {}), true); var cam := Camera3D.new(); vp.add_child(cam); cam.fov = float(q.fov); cam.near = 0.05
	var b := Basis(Vector3.UP, deg_to_rad(float(q.yaw))) * Basis(Vector3.RIGHT, -deg_to_rad(float(q.pitch))) * Basis(Vector3.BACK, deg_to_rad(float(q.roll)))
	# the head decides the framing, so a change of pose does not slide the face out of the picture
	var at := Vector3(q.at[0], q.at[1], q.at[2]) + (m.bone_global("head").origin - Vector3(0, 1.225, 0)) * 0.85
	cam.transform = Transform3D(b, at + b * Vector3(0, 0, float(q.dist))); cam.current = true
	var px_per_unit := BIG * SS / (2.0 * float(q.dist) * tan(deg_to_rad(float(q.fov)) * 0.5)); m.ink.set_shader_parameter("width_px", px_per_unit * 0.0125)
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); vp.queue_free(); return im

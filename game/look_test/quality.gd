extends RefCounted
## The switch between the full version and the light one for phones. Set `on` before a scene is built.
## Light = pictures of half the size (a quarter of the pixels), packed in the memory of the graphics chip; bodies with fewer triangles; a smaller shadow map. Made by lite/make_tex.py and lite/make_mesh.gd.
const LITE := "res://look_test/lite/"
static var on := false
static func tex(path: String) -> Texture2D:
	if on:
		var q := LITE + "tex/" + path.trim_prefix("res://look_test/").replace("/tex/", "_").get_basename() + ".png"
		if ResourceLoader.exists(q): return load(q)
	return load(path)
static func swap(root: Node, id: String) -> void:
	if not on: return
	for m: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var q := LITE + "mesh/" + id + "_" + str(m.name).to_lower() + ".res"; if not ResourceLoader.exists(q): continue
		var keep := {}; var over := []
		for i in m.get_surface_override_material_count(): over.append(m.get_surface_override_material(i))
		for i in m.get_blend_shape_count(): keep[m.mesh.get_blend_shape_name(i)] = m.get_blend_shape_value(i)
		m.mesh = load(q)
		for i in mini(over.size(), m.mesh.get_surface_count()): m.set_surface_override_material(i, over[i])
		for k: String in keep: var b := m.find_blend_shape_by_name(k); if b >= 0: m.set_blend_shape_value(b, keep[k])

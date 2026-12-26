extends SceneTree
## build step: raw meshes from the scripts in build/ -> meshes for the engine. godot --headless -s res://look_test/skip/pack.gd -- <work folder> name,name
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); DirAccess.make_dir_recursive_absolute("res://look_test/skip/mesh")
	for n: String in a[1].split(","):
		var f := FileAccess.open(a[0] + "/" + n + ".bin", FileAccess.READ); f.get_32(); var nv := f.get_32(); var ni := f.get_32(); var fl := f.get_32(); var arr := []; arr.resize(Mesh.ARRAY_MAX)
		var v := f.get_buffer(nv * 12).to_vector3_array(); for i in nv: v[i] *= 0.01
		arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = f.get_buffer(nv * 12).to_vector3_array()
		if fl & 1: arr[Mesh.ARRAY_TEX_UV] = f.get_buffer(nv * 8).to_vector2_array()
		if fl & 2: arr[Mesh.ARRAY_COLOR] = f.get_buffer(nv * 16).to_color_array()
		if fl & 4: arr[Mesh.ARRAY_TANGENT] = f.get_buffer(nv * 16).to_float32_array()
		if fl & 8: arr[Mesh.ARRAY_TEX_UV2] = f.get_buffer(nv * 8).to_vector2_array()
		arr[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); ResourceSaver.save(m, "res://look_test/skip/mesh/" + n + ".res", ResourceSaver.FLAG_COMPRESS); print(n, " ", ni / 3)
	quit()

extends SceneTree
func _initialize() -> void:
	var d := "/home/user/sundertow/docs/kits/qualm/"; var sk := "/home/user/sundertow/game/data/fighters/skip/"
	var j := func(p: String) -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string(p))
	var f: Dictionary = j.call(d + "fighter.json"); var m: Dictionary = j.call(d + "moves.json"); var F: Dictionary = j.call(sk + "fighter.json"); var M: Dictionary = j.call(sk + "moves.json")
	print("missing fighter keys ", F.keys().filter(func(k: String) -> bool: return not f.has(k)), " missing slots ", M.keys().filter(func(k: String) -> bool: return not m.has(k) and not k.ends_with("_off")))
	quit()

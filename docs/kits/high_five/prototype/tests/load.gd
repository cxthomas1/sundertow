extends SceneTree
func _initialize() -> void:
	var b := "/home/user/sundertow/docs/kits/high_five/"; var r := func(p: String) -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string(b + p))
	var d := FighterData.make("high_five", r.call("fighter.json"), r.call("moves.json")); var k: Dictionary = d.kit_data; var miss := []
	for l in k.calls.values() + [k.sword_moves, k.open_hand]:
		for id in l: if not d.moves.has(id): miss.append(id)
	for id in k.five_slots: if not d.moves.has(id + "_five"): miss.append(id)
	var all := []; for l in k.calls.values(): all.append_array(l)
	print("moves ", d.moves.size(), " title ", d.raw.title, " missing ", miss, " without a lamp ", d.moves.keys().filter(func(i): return not i in all)); print(d.moves.n_special.spawn, " total ", d.moves.n_special.total, " cut ", d.moves.ultimate.cut.bkb, " throw ", d.moves.d_throw["throw"].angle)
	quit()

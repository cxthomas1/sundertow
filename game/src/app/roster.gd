class_name Roster
extends RefCounted
## Finds every fighter and every stage in the data folders. A new folder appears in the game without a line of code.

const FIGHTERS := "res://data/fighters/"
static var _list: Array = []

## [{id, name, title, costumes}], heroes first, then by name. A folder counts when fighter.json, moves.json, anim.json and the model are there.
static func fighters() -> Array:
	if not _list.is_empty(): return _list
	for id in DirAccess.get_directories_at(FIGHTERS):
		var ok := true
		for f: String in ["fighter.json", "moves.json", "anim.json", "model.json", "model.bin"]: ok = ok and FileAccess.file_exists(FIGHTERS + id + "/" + f)
		if not ok: continue
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(FIGHTERS + id + "/fighter.json"))
		if not d is Dictionary: push_warning("fighter %s: fighter.json is not readable" % id); continue
		var m: Dictionary = FighterModel.load_model(id).meta
		_list.append({"id": id, "name": String(d.get("name", id)).to_upper(), "title": String(d.get("title", "")), "hero": d.get("side", "hero") == "hero", "costumes": maxi(1, m.get("palettes", []).size()), "costume_names": m.get("palettes", []).map(func(p: Dictionary) -> String: return String(p.get("name", "")).to_upper())})
	_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.hero and not b.hero if a.hero != b.hero else a.name < b.name)
	return _list
static func find(id: String) -> Dictionary: return fighters().filter(func(f: Dictionary) -> bool: return f.id == id)[0]
## The data folder of a fighter. Another one than the id only in a pretended roster.
static func folder(id: String) -> String: return id.get_slice("~", 0)
## For tests and pictures of the menus: as if there were n fighters, all made from the ones we have. names: how they are called.
static func pretend(n: int, names := []) -> void:
	_list = []; var real := fighters().duplicate(); if n <= real.size(): return
	for i in range(real.size(), n): var f: Dictionary = real[i % real.size()].duplicate(); f.id = "%s~%d" % [f.id, i]; f.name = names[i % names.size()] if not names.is_empty() else "%s %d" % [f.name, i]; _list.append(f)
static func stage_name(id: String) -> String: return String(SimStage.load_id(id).raw.get("name", id)).to_upper()

static func stages() -> Array:
	var out := []
	for f in DirAccess.get_files_at("res://data/stages"):
		var id := f.get_basename()
		if f.ends_with(".json") and ResourceLoader.exists("res://src/view/stages/%s.gd" % id): out.append(id)
	return out

## The colours that tell a costume from the others: its two strongest paints. Read from the model file.
static func costume_colors(id: String, k: int) -> Array:
	var m: Dictionary = FighterModel.load_model(id).meta; var ps: Array = m.get("palettes", []); if ps.is_empty(): return [UiKit.PAPER, UiKit.INK2]
	var mats: Array = ps[k % ps.size()].materials; var best := []
	for i in mats.size():
		var moved := 0.0; var c := _paint(mats[i])
		for q: Dictionary in ps: moved = maxf(moved, absf(_paint(q.materials[i]).h - c.h) if c.s > 0.1 else 0.0)
		if c.s > 0.35 and c.v > 0.3 and moved > 0.02: best.append([c.s * c.v, c])
	best.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0]); var out := []
	for b: Array in best:
		if out.is_empty() or absf((out[0] as Color).h - (b[1] as Color).h) > 0.06: out.append(b[1])
		if out.size() == 2: break
	while out.size() < 2: out.append(out[0] if not out.is_empty() else UiKit.PAPER)
	return out
static func _paint(m: Dictionary) -> Color: return Color(m.base[0], m.base[1], m.base[2]).linear_to_srgb()

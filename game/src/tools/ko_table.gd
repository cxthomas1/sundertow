extends SceneTree
## From which percent does each move put a fighter out? Quick, on paper (SimPredict), with the launch rules of the match.
## godot --headless --path game -s res://src/tools/ko_table.gd -- [fighter] [stage]
## middle = from the centre, edge = 5 u inside the edge, out = 40 u outside at stage height, side = the better one. "bent" = the victim pushes the best way.

func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var id := a[0] if a.size() > 0 else "skip"; var st := SimStage.load_id(a[1] if a.size() > 1 else "open_palm"); var d := FighterData.get_for(id); var r := SimRules.get_rules()
	print("%-16s %7s %7s %7s %7s %7s" % ["", "middle", "bent", "edge", "bent", "out"])
	for mid: String in d.moves:
		var m: Dictionary = d.moves[mid]; var list := []
		if m.has("throw"): list = [m["throw"]]
		elif m.has("spawn"): list = [m.spawn]
		else: list = m.hitboxes
		var seen := []
		for h: Dictionary in list:
			var key := [h.damage, h.angle, h.bkb, h.kbg]
			if seen.has(key) or h.kbg + h.bkb < 60: continue
			seen.append(key); _row(st, d, r, h, mid, 1.0)
			if m.has("charge"): _row(st, d, r, h, mid + " full", m.charge.mult)
	quit()

func _row(st: SimStage, d: FighterData, r: SimRules, h0: Dictionary, n: String, mult: float) -> void:
	var h := h0.duplicate(); h.damage *= mult; var right := 80.0
	for g: Dictionary in st.ground: right = maxf(right, g.x1)
	var v := []
	for x: float in [0.0, right - 5.0]:
		v.append(SimPredict.ko_percent(st, d, r, h, x, 0.0)); var w := 0.0
		for q: float in [-r.di_max_deg, r.di_max_deg]: w = maxf(w, SimPredict.ko_percent(st, d, r, h, x, q))
		v.append(w)
	v.append(SimPredict.ko_percent(st, d, r, h, right + 40.0, 0.0))
	print("%-16s %7.0f %7.0f %7.0f %7.0f %7.0f   %s" % ([n] + v + ["%.1f / %.0f / %.0f / %.0f" % [h.damage, h.angle, h.bkb, h.kbg]]))

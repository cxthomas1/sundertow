extends "res://tests/cb.gd"
## -- settings follow-ups: how many of 5 ways to push (nothing, in, out, up, down) still get hit, 0 to 100% in steps of 10
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var th: Dictionary = FighterData.get_for("high_five").moves.d_throw["throw"]
	for s in a[0].split(","):
		var p := s.split("/")
		if p.size() == 3: th.angle = float(p[0]); th.bkb = float(p[1]); th.kbg = float(p[2])
		var o := s + " "
		for vic in ["skip", "high_five"]:
			for fo in a[1].split("+"):
				var line := ""
				for pc in range(0, 101, 10):
					var n := 0
					for w: Vector2 in [Vector2.ZERO, Vector2(-1, 0), Vector2(1, 0), Vector2(0, 1), Vector2(0, -1)]: push = w; n += 1 if one(a[2] if a.size() > 2 else "d_throw", fo, vic, pc) in ["x", "K"] else 0
					line += str(n)
				o += " %s@%s %s" % [fo.left(2), vic.left(2), line]
		print(o)
	quit()

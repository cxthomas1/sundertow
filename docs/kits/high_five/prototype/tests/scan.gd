extends "res://tests/cb.gd"
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var th: Dictionary = FighterData.get_for("high_five").moves.d_throw["throw"]
	for ang in a[0].split(","):
		for b in a[1].split(","):
			for k in a[2].split(","):
				th.angle = float(ang); th.bkb = float(b); th.kbg = float(k); var o := "%s/%s/%s " % [ang, b, k]
				for vic in ["skip", "high_five"]:
					for fo in ["dash_attack", "u_air", "n_air"]:
						var line := ""
						for pc in range(0, 101, 10): line += one("d_throw", fo, vic, pc)
						o += " %s %s" % [fo.left(2) + "@" + vic.left(2), line]
				print(o)
	quit()

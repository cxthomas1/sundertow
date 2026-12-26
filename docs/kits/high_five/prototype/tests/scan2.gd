extends "res://tests/cb.gd"
## d_throw into dash_attack: angle bkb kbg, every 10%, both bodies, plus three ways of pushing out
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var th: Dictionary = FighterData.get_for("high_five").moves.d_throw["throw"]
	for s in a[0].split(","):
		var p := s.split("/"); th.angle = float(p[0]); th.bkb = float(p[1]); th.kbg = float(p[2]); var o := s + " "
		for vic in ["skip", "high_five"]:
			for fo in ["dash_attack", "f_tilt", "u_air"]:
				var line := ""
				for pc in range(0, 101, 10): line += one("d_throw", fo, vic, pc)
				o += " %s@%s %s" % [fo.left(2), vic.left(2), line]
		print(o)
	quit()

extends "res://tests/ff.gd"
func _initialize() -> void:
	for ids in [["skip", "humph", "high_five", "qualm"], ["qualm", "qualm", "qualm", "qualm"]]:
		var r := one(ids, 3, 6000); print(r[1].left(700)); var q := one(ids, 3, 6000); print("   same again: ", q[0] == r[0])
	quit()

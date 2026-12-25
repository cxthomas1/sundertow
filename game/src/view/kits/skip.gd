extends RefCounted
## Skip: hides the boot while it is away and shows her sock.
var _on := true
func setup(v: FighterView) -> void: v.model.set_tag_visible("noboot", false)
func pose(v: FighterView, _p: Dictionary, _sim) -> void:
	var on: bool = v.f.vars.get("boot", true)
	if on != _on: _on = on; v.model.set_tag_visible("boot", on); v.model.set_tag_visible("noboot", not on)
	if not on: v.model.aura_power = 0.0            # the power is in the boot, not in her foot

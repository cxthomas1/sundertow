class_name FxMat
extends RefCounted
## Families of tones and the few shared materials. One material per family, so nothing is made during a match.

static var cfg := {}
static var _m := {}
static var _cel: Shader; static var _halo: Shader

static func config() -> Dictionary:
	if cfg.is_empty(): cfg = JSON.parse_string(FileAccess.get_file_as_string("res://src/view/fx/fx.json"))
	return cfg

static func tones(fam: String) -> Array:
	var c := config(); var o := []
	if c.families.has(fam): for h in c.families[fam]: o.append(Color(h as String))
	else:                                                    # p0..p4: made from the player colour
		var b := player(int(fam.substr(1))); o = [Color("1a0f24"), b.lerp(Color("3a1c6e"), 0.62), b, b.lerp(Color.WHITE, 0.62), Color.WHITE, Color("ffc21c"), b.lerp(Color("5a2a8a"), 0.32), Color("a9651d")]
	return o
static func player(i: int) -> Color: return Color(config().players[clampi(i, 0, 4)] as String)

static func family(fam: String) -> ShaderMaterial:
	if _m.has(fam): return _m[fam]
	if _cel == null: _cel = load("res://shaders/fx/cel.gdshader")
	var m := ShaderMaterial.new(); m.shader = _cel; var p := []; 
	for c in tones(fam): p.append(Vector4(c.r, c.g, c.b, c.a))
	m.set_shader_parameter("pal", p); m.render_priority = 40; _m[fam] = m; return m

static func halo(fam: String) -> ShaderMaterial:
	var k := "halo_" + fam
	if _m.has(k): return _m[k]
	if _halo == null: _halo = load("res://shaders/fx/halo.gdshader")
	var m := ShaderMaterial.new(); m.shader = _halo; var c: Color = tones(fam)[2]; m.set_shader_parameter("col", Vector3(c.r, c.g, c.b)); m.render_priority = 40; _m[k] = m; return m

static func plain(shader: String, prio := 40) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/fx/%s.gdshader" % shader); m.render_priority = prio; return m
static func rgb(c: Color) -> Vector3: return Vector3(c.r, c.g, c.b)
static func all() -> Array: return _m.values()

extends StageView
## The Open Palm: the giant's empty right gauntlet lies palm up on a sunlit sea of clouds, with a harbour town on its fingers.
## Layers from far to near: painted sky, far bank, distant parts of the giant, mid bank, near bank, birds and balloon, fingers with the town, bank behind the wrist, palm and platforms, bank in front of the cuff, a wisp on the lower picture edge.
## Everything moves on its own frame counter (tick), so pictures repeat exactly.

const ART := "res://assets/stages/open_palm/"
const HAZE := Color("#fbe8d8")
const CLOUD_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D art : filter_linear_mipmap_anisotropic, repeat_enable; uniform vec2 tiles = vec2(1.0, 1.0); uniform float drift = 0.0; uniform vec3 tint = vec3(1.0); uniform vec4 veil = vec4(1.0, 1.0, 1.0, 0.0); uniform float solid = 0.0; uniform float blur = 0.0; uniform float show = 1.0;
void fragment(){ vec2 u = vec2(UV.x * tiles.x + drift, UV.y * tiles.y); u.y = clamp(u.y, 0.004, 0.996); vec4 c = texture(art, u, blur); ALBEDO = mix(c.rgb * tint, veil.rgb, veil.a); ALPHA = mix(c.a, 1.0, solid) * show; }
"""
static var _cloud: Shader = null
var props: Array[PropModel] = []
var banks: Array[Dictionary] = []      # {mat, speed (picture widths per minute), off}
var t := 0
var gust := 0.0                        # 0..1, big hits and KOs blow through the flags and the washing
var _sails: PropModel; var _balloon: PropModel; var _prop_b: PropModel; var _boats: Array[PropModel] = []; var _gulls: Array[Dictionary] = []; var _windy: Array[PropModel] = []
var _front: Dictionary = {}

func setup(sim_stage: SimStage) -> void:
	super(sim_stage)
	PropModel.brush_tex = load(ART + "brush.png")
	if _cloud == null: _cloud = Shader.new(); _cloud.code = CLOUD_SHADER
	_plane("sky", Vector2(142, 80), Vector3(0, 6.5, -150), 1.0, 0.0, {"solid": 1.0, "tint": Color("#fdfaf7")})
	_bank("far", 27.0, 3.4, -110.0, 0.05, 170.0, 0.0, {"tint": Color("#fdf0e7")})
	for d: Array in [["crown", Vector3(-37.0, -2.6, -74.0), 16.0, 1.05], ["teeth", Vector3(49.0, -1.4, -72.0), -12.0, 1.0]]:
		var g := _prop(d[0]); g.position = d[1]; g.rotation_degrees = Vector3(6, d[2], -5 if d[0] == "crown" else 2); g.scale = Vector3.ONE * float(d[3]); g.set_haze(Color("#ffe6d4"), 0.55)
	_bank("mid", 14.6, 0.9, -56.0, 0.13, 110.0, 0.0, {"tint": Color("#f8f1eb")})
	_bank("near", 9.4, -1.7, -17.0, 0.26, 74.0, 0.0, {"tint": Color("#eef2f1")})
	_bank("near", 7.0, -4.1, -7.6, -0.36, 56.0, 0.37, {"tint": Color("#eef3f3")})
	_bank("near", 6.4, -6.3, 1.9, 0.48, 44.0, 0.71, {"tint": Color("#f7f8f4")})
	var b := _prop("body"); b.set_mist(Color("#e6f3f5"), -5.2, -8.2, 0.9)
	var u := _prop("under", {"wind": 0.07}); u.set_mist(Color("#e6f3f5"), -5.2, -8.2, 0.7); u.set_haze(HAZE, 0.0, 0.12, 0.6, -1.0); _windy.append(u)
	_windy.append(_prop("platforms", {"wind": 0.06}))
	for n in ["fingers", "arms", "town"]: _haze(_prop(n, {"wind": 0.08}))
	_windy.append(props[-1]); _life()
	_front = _bank("near", 1.7, 0.0, 9.0, -1.6, 17.0, 0.13, {"tint": Color("#fbfaf4"), "blur": 1.0})

func _life() -> void:
	var a: Dictionary = props[-1].meta.anchors
	_sails = _prop("sails"); _sails.position = Vector3(a.mill[0], a.mill[1], a.mill[2]); _sails.rotation_degrees.y = 14.0; _haze(_sails)
	_balloon = _prop("balloon"); _haze(_balloon); _prop_b = PropModel.new(); _balloon.add_child(_prop_b); _prop_b.setup("open_palm/prop", {"painted": true}); _prop_b.position = Vector3(-1.24, 0.26, 0); _haze(_prop_b)
	for i in 3: var s := _prop("boat", {"wind": 0.05}); _haze(s); _boats.append(s); _windy.append(s)
	for i in 6: var g := _prop("gull"); g.set_haze(HAZE, 0.0, 0.5, -2.0, -24.0); _gulls.append({"m": g, "k": 1.35 + 0.15 * (i % 3), "z": -7.0 - 3.1 * i, "y": [7.6, 5.0, 9.6, 6.4, 8.4, 4.2][i], "v": [0.034, -0.027, 0.030, 0.024, -0.031, 0.028][i], "p": i * 9.7, "boost": 0.0})
	_move()

func _haze(p: PropModel) -> void: p.set_haze(HAZE, 0.0, 0.50, -1.5, -8.5)

func _prop(n: String, opts := {}) -> PropModel:
	opts.painted = true; var p := PropModel.new(); add_child(p); p.setup("open_palm/" + n, opts); props.append(p); return p

func _plane(tex: String, size: Vector2, at: Vector3, tiles_x: float, speed: float, o := {}) -> Dictionary:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = size; m.mesh = q; m.position = at; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mt := ShaderMaterial.new(); mt.shader = _cloud; mt.set_shader_parameter("art", load(ART + tex + ".png")); mt.set_shader_parameter("tiles", Vector2(tiles_x, float(o.get("tiles_y", 1.0)))); mt.set_shader_parameter("solid", float(o.get("solid", 0.0))); mt.set_shader_parameter("blur", float(o.get("blur", 0.0)))
	var c: Color = o.get("tint", Color.WHITE); mt.set_shader_parameter("tint", Vector3(c.r, c.g, c.b)); mt.set_shader_parameter("drift", float(o.get("off", 0.0)))
	mt.render_priority = clampi(int(at.z), -100, 100); m.material_override = mt; add_child(m)
	var d := {"mat": mt, "speed": speed, "off": float(o.get("off", 0.0)), "node": m, "h": size.y}; banks.append(d); return d

## A strip of cloud. h: height of the painting in units (it is four times as wide), top: world height where the puffs end, w: width covered. The foot goes on downwards in flat colour.
func _bank(tex: String, h: float, top: float, z: float, speed: float, w: float, off := 0.0, o := {}) -> Dictionary:
	var full := h * 2.6; o.tiles_y = 2.6; o.off = off; return _plane(tex, Vector2(w, full), Vector3(0, top + h * 0.22 - full * 0.5, z), w / (h * 4.0), speed, o)

func tick(_sim) -> void:
	t += 1; gust = maxf(0.0, gust - 0.012); _move()

## All motion is a function of the frame counter t, except the gust.
func _move() -> void:
	for b: Dictionary in banks:
		if b.speed != 0.0: b.mat.set_shader_parameter("drift", fposmod(float(b.off) + float(b.speed) * t / 3600.0, 1.0))
	for w in _windy: w.set_gust(1.0 + gust * 2.6)
	var s := t / 60.0; _sails.rotation.z = s * -0.42
	var bx := fposmod(s * 0.42 + 17.0, 58.0) - 29.0; _balloon.position = Vector3(bx, 6.1 + 0.22 * sin(s * 0.6), -13.0); _balloon.rotation = Vector3(0.03 * sin(s * 0.7), -0.22, 0.03 * sin(s * 0.5 + 1.0)); _prop_b.rotation.x = s * 9.0
	for i in 3:
		var k := [[-13.5, -4.15, -5.0, 0.16], [15.0, -4.3, -6.0, 0.12], [2.9, -6.85, 0.9, 0.0]][i] as Array; var x: float = k[0]
		if k[3] != 0.0: x = fposmod(float(k[0]) + s * float(k[3]) * (1.0 if i == 0 else -1.0) + 26.0, 52.0) - 26.0
		_boats[i].position = Vector3(x, float(k[1]) + 0.06 * sin(s * 0.9 + i), k[2]); _boats[i].rotation = Vector3(0, 0.25 if i == 0 else PI - 0.3, 0.05 * sin(s * 0.8 + i * 2.0))
	for g: Dictionary in _gulls:
		var v: float = g.v; var w := 21.0 - float(g.z) * 0.55; var x := fposmod(t * v + float(g.p) + w, 2.0 * w) - w; var m: PropModel = g.m; var ph := s * 1.0 + float(g.p)
		m.position = Vector3(x, float(g.y) + 0.5 * sin(ph * 0.31) + float(g.boost), g.z); m.basis = Basis(Vector3.RIGHT, 0.55) * Basis(Vector3.UP, (-0.6 if v > 0.0 else PI + 0.6) + 0.15 * sin(ph * 0.4)) * Basis(Vector3.RIGHT, 0.22 * sin(ph * 0.4)) * Basis.from_scale(Vector3.ONE * float(g.k)); g.boost = float(g.boost) * 0.992
		var beat := floorf(s * 12.0) / 12.0; var on := smoothstep(-0.2, 0.3, sin(ph * 0.55)) + gust; m.set_flap(0.05 + 0.16 * sin((beat + float(g.p)) * 9.0) * minf(on, 1.0))
	_edge()

## The wisp of cloud on the lower picture edge follows the camera, so it never covers more than a sliver of the picture.
func _edge() -> void:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null; if cam == null or _front.is_empty(): return
	var n: MeshInstance3D = _front.node; var d := cam.global_position.z - n.position.z; n.visible = d > 5.0
	var vh := 2.0 * d * tan(deg_to_rad(cam.fov * 0.5)); n.scale = Vector3.ONE * vh / 3.6; n.position.y = cam.global_position.y - vh * 0.5 + vh * 0.014 + (1.7 * 0.36 - float(_front.h) * 0.5) * n.scale.y; n.position.x = cam.global_position.x * 0.35

func react(e: Dictionary) -> void:
	match e.type:
		"hit": if int(e.get("level", 0)) >= 3: gust = maxf(gust, 0.45)
		"ko", "final_hit":
			gust = 1.0
			for g in _gulls: g.boost = float(g.boost) + 0.35

func report() -> String:
	var n := 0; for p in props: n += p.triangles()
	return "%d props, %d triangles" % [props.size(), n]

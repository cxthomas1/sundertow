class_name PropModel
extends Node3D
## A solid prop without a skeleton: loads game/data/props/<id>/model.bin + model.json (from art/sculpt with --kind props, or from art/props/kit.mjs)
## and draws it with the same toon shader as the fighters. Optional thin ink. Optional haze for things that stand far away.
## Usage: var p := PropModel.new(); add_child(p); p.setup("open_palm/body")

static var _cache := {}          # id -> {mesh, meta}
static var _shaders := {}        # id -> Shader
static var _ink: Shader = null
var id := ""
var meta := {}
var mi: MeshInstance3D
var mat: ShaderMaterial
var ink: ShaderMaterial = null
var _off := PackedInt32Array()

## Extra shader code: haze by distance, mist by height, light wind stepped at 12 pictures a second (weight in CUSTOM1.y, only for kit props).
const HAZE_DECL := """
uniform vec3 haze_col = vec3(1.0); uniform vec2 haze_amt = vec2(0.0); uniform vec2 haze_z = vec2(0.0, -20.0);
uniform vec3 mist_col = vec3(1.0); uniform vec3 mist_y = vec3(0.0, -10.0, 0.0); uniform float wind = 0.0; uniform float wind_gust = 1.0; uniform float flap = 0.0;
"""
const HAZE_VERT := """
	if (flap != 0.0) { VERTEX.y += CUSTOM1.y * CUSTOM1.y * flap; VERTEX.x *= 1.0 - 0.35 * CUSTOM1.y * abs(flap); }
	if (wind > 0.0) { vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; float tm = floor(TIME * 12.0) / 12.0; float a = tm * 2.1 + wp.x * 1.3 + wp.y * 0.9 + wp.z * 0.7; VERTEX += vec3(sin(a) + 0.4 * sin(a * 2.3 + 1.0), 0.18 * sin(a * 1.7), 0.7 * cos(a * 0.9)) * CUSTOM1.y * wind * wind_gust; }
"""
const HAZE_FRAG := """
	vec3 hw = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz; float hz = mix(haze_amt.x, haze_amt.y, clamp((haze_z.x - hw.z) / max(haze_z.x - haze_z.y, 0.001), 0.0, 1.0));
	c = mix(c, haze_col, hz); c = mix(c, mist_col, mist_y.z * smoothstep(mist_y.x, mist_y.y, hw.y));
"""

static func load_model(pid: String) -> Dictionary:
	if _cache.has(pid): return _cache[pid]
	var base := "res://data/props/%s/" % pid
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(base + "model.json"))
	var f := FileAccess.open(base + "model.bin", FileAccess.READ)
	f.get_buffer(8); var nv := f.get_32(); var ni := f.get_32()
	var v := f.get_buffer(nv * 12).to_vector3_array(); var n := f.get_buffer(nv * 12).to_vector3_array()
	var loc := f.get_buffer(nv * 16).to_float32_array(); var col := f.get_buffer(nv * 16).to_float32_array()
	f.seek(f.get_position() + nv * 32); var ix := f.get_buffer(ni * 4).to_int32_array()
	var nl := PackedFloat32Array(); nl.resize(nv * 4)
	for i in nv: var w := n[i]; nl[i*4] = w.x * col[i*4+3]; nl[i*4+1] = w.y; nl[i*4+2] = w.z
	for i in range(0, ni, 3): var t := ix[i+1]; ix[i+1] = ix[i+2]; ix[i+2] = t # Godot front faces wind clockwise
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_CUSTOM0] = loc; a[Mesh.ARRAY_CUSTOM1] = col; a[Mesh.ARRAY_CUSTOM2] = nl; a[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new(); var fl := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, fl)
	_cache[pid] = {"mesh": mesh, "meta": m, "tris": ni / 3}
	return _cache[pid]

## The painted look for scenery: broad cel tones with brushed edges, gouache patches, warm light from the clouds below, no ink and no neon rim.
## Same material table, paint() contract and baked shade value as the toon shader, so a prop can be drawn with either.
const PAINT_SHADER := """
shader_type spatial;
render_mode unshaded, cull_back;
uniform vec3 base_c[24]; uniform vec3 s1_c[24]; uniform vec3 s2_c[24]; uniform vec3 hi_c[24]; uniform vec3 line_c[24]; uniform int type_c[24];
uniform vec3 key_dir = vec3(-0.45, 0.75, 0.62); uniform vec3 rim_dir = vec3(0.78, 0.42, -0.42); uniform vec3 rim_col = vec3(1.0, 0.93, 0.80); uniform float rim_amt = 0.35;
uniform vec3 bounce_col = vec3(1.0, 0.72, 0.52); uniform vec3 fill_col = vec3(0.60, 0.80, 1.0); uniform vec4 flash = vec4(1.0, 1.0, 1.0, 0.0); uniform int u_expr = 0; uniform float gray = 0.0; uniform float calm = 0.0; uniform vec3 calm_col = vec3(1.0);
uniform sampler2D brush : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform bool part_off[96]; varying vec3 v_loc; varying vec3 v_nl; varying flat ivec2 v_id; varying float v_ao; varying vec3 v_wp;
//DECL
void vertex(){
//VERT
	v_loc = CUSTOM0.xyz; v_id = ivec2(int(CUSTOM0.w + 0.5), int(CUSTOM1.z + 0.5)); v_ao = CUSTOM1.x; v_nl = CUSTOM2.xyz; if (part_off[v_id.x]) VERTEX = vec3(0.0); v_wp = VERTEX; }
vec3 dec(vec3 c){ return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c)); }
vec3 enc(vec3 c){ return mix(c * 12.92, 1.055 * pow(max(c, 0.0), vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c)); }
float st(float e, float x){ float w = fwidth(x) * 0.7 + 1e-5; return smoothstep(e - w, e + w, x); }
float so(float e, float k, float x){ float w = max(fwidth(x) * 0.7, k); return smoothstep(e - w, e + w, x); }
//PAINT
void fragment(){
	int me = v_id.y; vec3 N = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); vec3 K = normalize(key_dir);
	vec3 base = base_c[me], s1 = s1_c[me], s2 = s2_c[me], hi = hi_c[me];
	vec4 pc = paint(v_id.x, v_loc, normalize(v_nl), u_expr); bool unlit = pc.a > 1.5;
	if (pc.a > 0.01) { base = dec(pc.rgb); s1 = base * vec3(0.60, 0.50, 0.70) + vec3(0.006, 0.0, 0.016); s2 = base * vec3(0.30, 0.22, 0.44) + vec3(0.004, 0.001, 0.018); hi = mix(base, vec3(1.0, 0.97, 0.9), 0.5); }
	vec3 an = abs(normalize(v_nl)); vec2 uv = an.y > 0.75 ? v_wp.xz : (an.x > 0.75 ? v_wp.zy : v_wp.xy); vec3 br = texture(brush, uv * 0.16).rgb - 0.5; float fine = texture(brush, uv * 0.61 + 0.37).g - 0.5;
	float v = dot(N, K) * 0.5 + 0.5 - (1.0 - v_ao) * 0.34 + br.r * 0.060 + fine * 0.035;
	vec3 mid = mix(s1, s2, 0.35 * so(0.0, 0.25, -N.y - 0.1));
	vec3 c = mix(s2, mix(mid, base, so(0.52, 0.012, v)), so(0.25, 0.035, v));
	c = mix(c, mix(base, hi, 0.55), so(0.86, 0.015, v) * 0.8);                                             // where the sun hits square
	c = mix(c, c * bounce_col * 1.25 + 0.02, clamp(-N.y, 0.0, 1.0) * 0.55);                              // cloud light from below
	c = mix(c, c * fill_col * 1.22, clamp(N.y, 0.0, 1.0) * (1.0 - so(0.52, 0.02, v)) * 0.40);            // sky light into shadows that look up
	c *= 1.0 + br.b * 0.16 + fine * 0.10; c = mix(c, c * vec3(1.06, 0.99, 0.92), clamp(br.g * 2.0, 0.0, 1.0)); // uneven gouache
	if (type_c[me] == 3) c = base * (1.0 + 0.25 * clamp(N.z, 0.0, 1.0));
	if (unlit) c = base;
	float rim = dot(N, normalize(rim_dir)); if (type_c[me] != 3 && !unlit) c = mix(c, rim_col, (1.0 - so(0.42, 0.02, N.z)) * so(0.36, 0.02, rim) * step(0.4, v_ao) * rim_amt);
	c = mix(c, vec3(dot(c, vec3(0.3, 0.6, 0.1))), gray); c = mix(c, calm_col, calm); c = mix(c, flash.rgb, flash.a);
//FRAG
	ALBEDO = enc(clamp(c, 0.0, 1.0));
}
"""
static var brush_tex: Texture2D = null

static func _shader(pid: String, paint: String, painted: bool) -> Shader:
	var key := pid + ("|p" if painted else "|t")
	if not _shaders.has(key):
		var s := Shader.new(); var pc := paint if paint != "" else "vec4 paint(int part, vec3 p, vec3 n, int expr){ return vec4(0.0); }"
		if painted: s.code = PAINT_SHADER.replace("//PAINT", pc).replace("//DECL", HAZE_DECL).replace("//VERT", HAZE_VERT).replace("//FRAG", HAZE_FRAG)
		else:
			var src := FileAccess.get_file_as_string("res://shaders/toon.gdshader.txt").replace("//PAINT", pc)
			var vi := src.find("void vertex(){"); var fi := src.rfind("ALBEDO = enc(")
			if vi < 0 or fi < 0: push_warning("PropModel: toon shader changed, haze and wind are off")
			else: src = src.substr(0, vi) + HAZE_DECL + "void vertex(){" + HAZE_VERT + src.substr(vi + 14, fi - vi - 14) + HAZE_FRAG + "\t" + src.substr(fi)
			s.code = src
		_shaders[key] = s
	return _shaders[key]

## opts: palette:int, ink:bool (default false), ink_px:float (default 2), wind:float, painted:bool (default false: the fighters' toon look; true: the scenery look)
func setup(pid: String, opts := {}) -> PropModel:
	id = pid; var d := load_model(pid); meta = d.meta
	mi = MeshInstance3D.new(); mi.mesh = d.mesh; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	mat = ShaderMaterial.new(); mat.shader = _shader(pid, meta.get("paint", ""), opts.get("painted", false)); mi.material_override = mat
	if opts.get("ink", false):
		if _ink == null: _ink = load("res://shaders/ink.gdshader")
		ink = ShaderMaterial.new(); ink.shader = _ink; ink.set_shader_parameter("width_px", float(opts.get("ink_px", 2.0))); mat.next_pass = ink
	if meta.get("sway", false): mat.set_shader_parameter("wind", float(opts.get("wind", 0.0)))
	if opts.get("painted", false) and brush_tex != null: mat.set_shader_parameter("brush", brush_tex)
	set_palette(int(opts.get("palette", 0)))
	return self

func set_palette(k: int) -> void:
	var pals: Array = meta.get("palettes", []); var ms: Array = pals[k % pals.size()].materials if pals.size() > 0 else meta.materials
	var g := {"base": PackedVector3Array(), "s1": PackedVector3Array(), "s2": PackedVector3Array(), "hi": PackedVector3Array(), "line": PackedVector3Array()}; var ty := PackedInt32Array()
	for i in 24:
		var m: Dictionary = ms[mini(i, ms.size() - 1)]
		for key in g: g[key].append(Vector3(m[key][0], m[key][1], m[key][2]))
		ty.append(int(m.type))
	for key in g: mat.set_shader_parameter(key + "_c", g[key])
	mat.set_shader_parameter("type_c", ty)
	if ink: ink.set_shader_parameter("line_c", g.line)

static func _lin(c: Color) -> Vector3: var l := c.srgb_to_linear(); return Vector3(l.r, l.g, l.b)

## Mixes toward an sRGB colour: amount `near_a` at world z `z_near`, `far_a` at `z_far` and beyond.
func set_haze(c: Color, near_a: float, far_a := -1.0, z_near := 0.0, z_far := -20.0) -> void:
	mat.set_shader_parameter("haze_col", _lin(c)); mat.set_shader_parameter("haze_amt", Vector2(near_a, near_a if far_a < 0.0 else far_a)); mat.set_shader_parameter("haze_z", Vector2(z_near, z_far))

## Lets the bottom melt into cloud: none at world height y_top, `amount` at y_bottom.
func set_mist(c: Color, y_top: float, y_bottom: float, amount := 1.0) -> void:
	mat.set_shader_parameter("mist_col", _lin(c)); mat.set_shader_parameter("mist_y", Vector3(y_top, y_bottom, amount))

func set_rim(c: Color, d := Vector3(0.78, 0.42, -0.42)) -> void: mat.set_shader_parameter("rim_col", _lin(c)); mat.set_shader_parameter("rim_dir", d)
func set_flash(c: Color, a: float) -> void: mat.set_shader_parameter("flash", Vector4(c.r, c.g, c.b, a)); if ink: ink.set_shader_parameter("flash", Vector4(c.r, c.g, c.b, a))
## Wing beat for birds: height of the wing tips (sway weight = distance from the body).
func set_flap(v: float) -> void: mat.set_shader_parameter("flap", v)
func set_gust(k: float) -> void: mat.set_shader_parameter("wind_gust", k)
## Pulls every colour toward one calm colour (background behind the fight): amount 0..1.
func set_calm(c: Color, a: float) -> void: mat.set_shader_parameter("calm_col", _lin(c)); mat.set_shader_parameter("calm", a)
func has_tag(tag: String) -> bool: return meta.get("tags", {}).has(tag)
func set_tag_visible(tag: String, on: bool) -> void:
	if _off.is_empty(): _off.resize(96)
	for i in meta.get("tags", {}).get(tag, []): _off[int(i)] = 0 if on else 1
	mat.set_shader_parameter("part_off", _off); if ink: ink.set_shader_parameter("part_off", _off)
func triangles() -> int: return int(_cache[id].tris)

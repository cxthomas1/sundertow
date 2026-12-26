shader_type spatial;
// Living skin in one pass, for WebGL 2: light that creeps round into the shadow and turns warm there, light through thin parts, two layers of shine.
render_mode cull_back, depth_draw_opaque, specular_schlick_ggx;
#include "res://look_test/fighter.gdshaderinc"
uniform sampler2D t_albedo : source_color, filter_linear_mipmap_anisotropic; // a = how thin
uniform sampler2D t_normal : hint_default_white, filter_linear_mipmap_anisotropic; // b = wet
uniform sampler2D t_orm : hint_default_white, filter_linear_mipmap_anisotropic; // openness, roughness, blood
uniform vec3 scatter : source_color = vec3(0.62, 0.66, 0.30);
uniform vec3 through : source_color = vec3(0.55, 0.90, 0.26);
uniform float wrap = 0.24;
uniform float thin_gain = 0.55;
uniform float hurt_flush = 0.0;
uniform float gain = 0.68; // how light the paint is, for arenas with much light
varying vec3 v_geo; varying vec4 v_mask; // thin, wet, blood, openness
void fragment() {
	vec4 a = texture(t_albedo, UV); vec3 nt = texture(t_normal, UV).rgb; vec3 orm = texture(t_orm, UV).rgb;
	vec2 xy = nt.xy * 2.0 - 1.0; float z = sqrt(max(1.0 - dot(xy, xy), 0.0)); vec3 g = normalize(NORMAL); vec3 n = normalize(TANGENT * xy.x + BINORMAL * xy.y + g * z);
	v_geo = normalize(mix(n, g, 0.45)); v_mask = vec4(a.a, nt.b, orm.b, orm.r);
	vec3 dx = dFdx(n), dy = dFdy(n); float r = orm.g; r = sqrt(r * r + min(0.5 * (dot(dx, dx) + dot(dy, dy)), 0.16));
	NORMAL = n; ALBEDO = mix(a.rgb, a.rgb * vec3(1.18, 0.86, 0.80), hurt_flush * orm.b); ROUGHNESS = r; SPECULAR = 0.38; METALLIC = 0.0;
	AO = orm.r; AO_LIGHT_AFFECT = 0.22;
	// shadowed skin is never grey: the last light in a crease is warm
	ALBEDO *= mix(vec3(1.0), vec3(1.02, 0.98, 0.82), (1.0 - orm.r) * 0.7);
	ALBEDO *= gain;
	// soft down on the edge
	float f = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 3.0); ALBEDO = mix(ALBEDO, ALBEDO * 1.35 + 0.03, f * 0.6);
	vec3 nw_ = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; float nv_ = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float ss_ = side_shade(nw_, nv_); ALBEDO *= ss_; AO *= ss_; EMISSION = edge_light(nw_, nv_, orm.r) * mix(a.rgb, vec3(1.0), 0.4);
}
float ggx(vec3 n, vec3 h, float nl, float nv, float r) { float a = r * r, a2 = a * a, d = clamp(dot(n, h), 0.0, 1.0); d = d * d * (a2 - 1.0) + 1.0; float k = a * 0.5; return a2 / (3.14159 * d * d) * 0.25 / ((nl * (1.0 - k) + k) * (nv * (1.0 - k) + k)); }
void light() {
	vec3 n = NORMAL; float nl = dot(n, LIGHT), gl = dot(v_geo, LIGHT);
	vec3 w = scatter * wrap; vec3 soft = vec3(mix(nl, gl, scatter.r), mix(nl, gl, scatter.g), mix(nl, gl, scatter.b));
	vec3 d = clamp((soft + w) / (1.0 + w), 0.0, 1.0); d *= mix(vec3(1.0), d, 0.45);
	vec3 sh = pow(vec3(clamp(ATTENUATION, 0.0, 1.0)), 1.0 / (1.0 + scatter * 1.1)) ; // edge of a shadow bleeds warm
	vec3 back = through * pow(clamp(dot(VIEW, -normalize(LIGHT + n * 0.45)), 0.0, 1.0), 2.5) * v_mask.x * thin_gain * mix(0.35, 1.0, ATTENUATION);
	back += through * 0.35 * v_mask.x * clamp(0.5 - gl * 0.7, 0.0, 1.0) * ATTENUATION;
	DIFFUSE_LIGHT += LIGHT_COLOR * (d * sh + back) / 3.14159;
	float l = clamp(nl, 0.0, 1.0); if (l > 0.0) {
		vec3 h = normalize(LIGHT + VIEW); float nv = clamp(dot(n, VIEW), 0.02, 1.0); float fr = 0.034 + 0.966 * pow(1.0 - clamp(dot(h, LIGHT), 0.0, 1.0), 5.0);
		float s = ggx(n, h, l, nv, ROUGHNESS) * 0.78 + ggx(normalize(mix(n, v_geo, 0.5)), h, l, nv, max(ROUGHNESS * 0.52, 0.12)) * mix(0.22, 0.7, v_mask.y);
		SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * s * l * fr * mix(0.35, 1.0, v_mask.w) * SPECULAR_AMOUNT;
	}
}

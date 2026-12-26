shader_type spatial;
// All hard and woven parts in one draw: painted plate, bare steel, cloth, leather, rubber, ceramic, fuel light.
render_mode cull_back, depth_draw_opaque, specular_schlick_ggx;
#include "res://look_test/fighter.gdshaderinc"
uniform sampler2D t_albedo : source_color, filter_linear_mipmap_anisotropic; // a = glow
uniform sampler2D t_normal : hint_default_white, filter_linear_mipmap_anisotropic; // b = cloth sheen
uniform sampler2D t_orm : hint_default_white, filter_linear_mipmap_anisotropic; // openness, roughness, metal
uniform sampler2D t_weave : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable; // fine weave, rg = slope, b = height
uniform float glow = 2.2;
uniform float gain = 0.70;
uniform float studio = 0.70;
uniform float weave_scale = 92.0;
void fragment() {
	vec4 a = texture(t_albedo, UV); vec3 nt = texture(t_normal, UV).rgb; vec3 orm = texture(t_orm, UV).rgb; float sh = nt.b; float cloth = smoothstep(0.45, 0.9, sh); vec2 th = fwidth(UV) * weave_scale * 8.0; cloth *= 1.0 - 0.85 * smoothstep(0.14, 0.45, max(th.x, th.y)); // threads finer than a pixel melt away
	vec3 wv = texture(t_weave, UV * weave_scale).rgb;
	vec2 xy = nt.xy * 2.0 - 1.0 + (wv.xy * 2.0 - 1.0) * 0.42 * cloth; float z = sqrt(max(1.0 - dot(xy, xy), 0.02)); vec3 n = normalize(TANGENT * xy.x + BINORMAL * xy.y + normalize(NORMAL) * z);
	vec3 dx = dFdx(n), dy = dFdy(n); float r = orm.g; r = sqrt(r * r + min(0.5 * (dot(dx, dx) + dot(dy, dy)), 0.20));
	float nv = clamp(dot(n, VIEW), 0.0, 1.0);
	NORMAL = n; vec3 c = a.rgb * mix(1.0, 0.80 + 0.40 * wv.b, cloth); c = mix(c, c * 1.9 + vec3(0.035, 0.022, 0.05), pow(1.0 - nv, 3.0) * sh * 0.75);
	ALBEDO = c * gain; ROUGHNESS = r; METALLIC = orm.b; SPECULAR = mix(0.5, 0.32, cloth); AO = orm.r; AO_LIGHT_AFFECT = 0.25; EMISSION = a.rgb * a.rgb * a.a * glow;
	// bare metal shows a bright sky, a dark horizon and the pale deck, in every arena
	vec3 rw = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; float up = smoothstep(0.0, 0.18 + r, rw.y), dn = smoothstep(-0.12, -0.45 - r, rw.y);
	EMISSION += a.rgb * (vec3(0.84, 0.86, 0.92) * up * (1.0 - 0.45 * smoothstep(0.55, 1.0, rw.y)) + vec3(0.30, 0.25, 0.34) * dn) * orm.b * orm.r * studio;
	vec3 nw_ = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; float nv_ = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float ss_ = side_shade(nw_, nv_); ALBEDO *= ss_; AO *= ss_; EMISSION += edge_light(nw_, nv_, orm.r) * mix(a.rgb, vec3(1.0), 0.45);
}

shader_type spatial;
// Skin: light bleeds a little past the shadow edge and more in red, two soft highlights, oil-free cheeks, wetter lips.
render_mode cull_back;
#include "res://look_test/fighter.gdshaderinc"
uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic; // r occlusion, g roughness, b thinness
uniform sampler2D pore_tex : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float pore_scale = 26.0;
uniform float pore = 0.35;
uniform float bleed = 1.0;
uniform vec3 tint = vec3(0.75, 0.68, 0.64); // the arena light is made for skin of 0.35 to 0.6
varying float shade;
uniform bool from_vertex = false; // rough preview
varying flat float dummy;
void fragment() {
	vec4 a = texture(albedo_tex, UV); vec3 o = texture(orm_tex, UV).rgb;
	if (from_vertex) { a = vec4(COLOR.rgb, 1.0); o = vec3(COLOR.a, 0.48, 0.0); }
	else {
		vec3 n = texture(normal_tex, UV).xyz; vec3 p = texture(pore_tex, UV * pore_scale).xyz;
		n.xy += (p.xy - 0.5) * pore; NORMAL_MAP = n; o.r *= COLOR.r;
	}
	ALBEDO = a.rgb * tint * (from_vertex ? vec3(1.0) : mix(vec3(0.68, 0.52, 0.48), vec3(1.0), smoothstep(0.05, 0.85, COLOR.r))); shade = o.r; AO = o.r; AO_LIGHT_AFFECT = 0.35; ROUGHNESS = o.g; SPECULAR = 0.10; METALLIC = 0.0; dummy = 0.0;
	BACKLIGHT = vec3(o.b); vec3 nw_ = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; float nv_ = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float ss_ = mix(1.0, side_shade(nw_, nv_), 0.55); ALBEDO *= ss_; AO *= ss_; EMISSION = edge_light(nw_, nv_, o.r) * 0.5 * vec3(1.0, 0.9, 0.85) + ALBEDO * vec3(0.105, 0.080, 0.078) * (0.35 + 0.65 * o.r);
}
void light() {
	float behind = smoothstep(0.15, 0.6, dot(LIGHT, -VIEW)); float edge = mix(1.0, smoothstep(0.35, 0.92, 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0)), behind); // lamps from behind cast no shadow here: let them reach the outline only
	edge *= mix(1.0, smoothstep(0.72, 0.99, shade), behind);
	float nl = dot(NORMAL, LIGHT); vec3 w = vec3(0.17, 0.08, 0.055) * bleed;
	vec3 d = clamp((vec3(nl) + w) / ((1.0 + w) * (1.0 + w * 0.5)), 0.0, 1.0);
	vec3 s = pow(vec3(clamp(ATTENUATION, 0.0, 1.0)), 1.0 - vec3(0.14, 0.04, 0.0) * bleed);
	s = mix(vec3(0.34, 0.26, 0.24), vec3(1.0), s);      // light finds its way round a nose and under a fringe: a shadow on skin is never a hard dark patch
	s = mix(vec3(0.45), s, smoothstep(-0.05, 0.2, nl)); // the soft edge lies on the side turned away: no speckles from the shadow map there
	DIFFUSE_LIGHT += d * s * LIGHT_COLOR / PI * edge;
	DIFFUSE_LIGHT += BACKLIGHT.r * vec3(1.0, 0.28, 0.14) * pow(clamp(dot(VIEW, -LIGHT) * 0.5 + 0.5, 0.0, 1.0), 2.0) * clamp(0.6 - nl, 0.0, 1.0) * LIGHT_COLOR / PI * 0.8;
	vec3 h = normalize(LIGHT + VIEW); float nh = clamp(dot(NORMAL, h), 0.0, 1.0), nv = clamp(dot(NORMAL, VIEW), 0.05, 1.0), n1 = clamp(nl, 0.0, 1.0), vh = clamp(dot(VIEW, h), 0.0, 1.0);
	float f = 0.03 + 0.97 * pow(1.0 - vh, 5.0);
	float r1 = ROUGHNESS * ROUGHNESS, r2 = r1 * 0.35; float s1 = (nh * nh) * (r1 * r1 - 1.0) + 1.0, s2 = (nh * nh) * (r2 * r2 - 1.0) + 1.0;
	float dd = mix(r1 * r1 / (PI * s1 * s1), r2 * r2 / (PI * s2 * s2), 0.18); float k = r1 * 0.5; float vis = 0.25 / ((nv * (1.0 - k) + k) * (n1 * (1.0 - k) + k));
	SPECULAR_LIGHT += dd * vis * f * n1 * ATTENUATION * LIGHT_COLOR * edge * (1.0 - 0.8 * behind);
}

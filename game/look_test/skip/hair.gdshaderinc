// Hair cards: one small atlas (strand tone, across, depth, cover). Two shifted highlights along the strand, light through the ends.
#include "res://look_test/fighter.gdshaderinc"
uniform sampler2D strands : hint_default_white, repeat_disable, filter_linear_mipmap_anisotropic;
uniform vec3 root_col : source_color = vec3(0.30, 0.175, 0.075);
uniform vec3 mid_col : source_color = vec3(0.60, 0.41, 0.185);
uniform vec3 tip_col : source_color = vec3(0.83, 0.67, 0.40);
uniform float shine = 1.0;
uniform float level = 1.0;
uniform float cut = 0.42;
varying vec3 tang;
varying float tone; varying float cover;
void vertex() { tang = normalize((MODELVIEW_MATRIX * vec4(TANGENT.xyz, 0.0)).xyz); }
void fragment() {
	bool cap = UV.x > 1.5; vec2 uv = UV; if (cap) { float u = fract((UV.x - 2.0) * 9.0) * 2.0 - 1.0; uv = vec2((0.03 + 0.94 * abs(u)) * 0.125 * 3.0, UV.y * 0.30); } // the cap under the cards: same strands, no holes
	vec4 s = texture(strands, uv); if (cap) s.a = 1.0; float t = COLOR.b; float id = mix(s.r, COLOR.r, 0.35);
	vec3 c = mix(root_col, mid_col, smoothstep(0.02, 0.42, t + (id - 0.5) * 0.16)); c = mix(c, tip_col, smoothstep(0.25, 1.0, t + (id - 0.5) * 0.5) * 0.85);
	c *= mix(0.80, 1.14, id); c *= mix(0.46, 1.0, smoothstep(0.0, 0.85, s.b));
	float occ = COLOR.g; c = mix(mix(c * c * vec3(1.0, 0.80, 0.60), c, 0.10), c, smoothstep(0.02, 0.92, occ));
	ALBEDO = c * level; AO = occ * mix(0.45, 1.0, s.b); AO_LIGHT_AFFECT = 0.65; ROUGHNESS = 0.62; SPECULAR = 0.25; tone = s.r - 0.5;
	float across = (s.g - 0.5) * 1.3; NORMAL = normalize((FRONT_FACING ? NORMAL : -NORMAL) + cross(normalize(tang), NORMAL) * across * 0.45);
	cover = s.a; vec3 nw_ = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; float nv_ = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float ss_ = side_shade(nw_, nv_); ALBEDO *= ss_ * mix(vec3(1.0), vec3(0.92, 0.84, 0.70), bold); AO *= ss_; EMISSION = edge_light(nw_, nv_, occ) * c * 1.2;
#ifdef SOFT
	ALPHA = clamp(s.a * 1.25, 0.0, 1.0);
#else
	ALPHA = s.a; ALPHA_SCISSOR_THRESHOLD = IN_SHADOW_PASS ? (COLOR.a > 0.86 ? 1.1 : 0.62) : cut; // single hairs and the fringe cast no hard shadow: it looks like dirt on the face
	ALPHA_ANTIALIASING_EDGE = 0.25; ALPHA_TEXTURE_COORDINATE = uv * vec2(textureSize(strands, 0));
#endif
}
void light() {
	float behind = smoothstep(0.15, 0.6, dot(LIGHT, -VIEW)); float edge = mix(1.0, smoothstep(0.25, 0.85, 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0)), behind);
	vec3 T = normalize(tang), N = NORMAL, H = normalize(LIGHT + VIEW); float nl = dot(N, LIGHT); float at = ATTENUATION * edge;
	float dif = clamp(nl * 0.62 + 0.38, 0.0, 1.0); DIFFUSE_LIGHT += LIGHT_COLOR / PI * dif * dif * mix(0.10 * edge, 0.88, at);
	float back = pow(clamp(dot(-LIGHT, VIEW) * 0.5 + 0.5, 0.0, 1.0), 4.0) * clamp(0.5 - nl, 0.0, 1.0); DIFFUSE_LIGHT += LIGHT_COLOR / PI * back * 0.30 * at;
	vec3 T1 = normalize(T + N * (0.16 + tone * 0.35)), T2 = normalize(T - N * (0.10 - tone * 0.45)); float a = dot(T1, H), b = dot(T2, H);
	float s1 = pow(max(1.0 - a * a, 0.0), 90.0), s2 = pow(max(1.0 - b * b, 0.0), 14.0); float lit = clamp(nl * 0.7 + 0.45, 0.0, 1.0) * at;
	SPECULAR_LIGHT += LIGHT_COLOR / PI * lit * shine * (1.0 - 0.45 * bold) * (s1 * 0.30 * vec3(1.0, 0.95, 0.85) + s2 * 0.42 * ALBEDO);
}

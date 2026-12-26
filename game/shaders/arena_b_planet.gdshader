shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/arena_b.gdshaderinc"
// The striped giant. One map says to which band a point of the clouds belongs, a strip of colours says what that band looks like by day and by night. The clouds slide, the light stays.
uniform sampler2D field : filter_linear, repeat_enable; uniform sampler2D bands : filter_linear_mipmap, repeat_disable; uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform vec3 nrm; uniform vec3 sun; uniform vec3 glow; uniform vec3 eye; uniform vec3 star; uniform vec4 span; uniform float drift = 0.0;   // span: s0, s1 of the map, t0, t1 of the colours
varying vec3 v_n; varying vec2 v_u;
void vertex(){ v_n = VERTEX; v_u = CUSTOM0.xy; POSITION = far_clip(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX); }
void fragment(){
	vec3 N = normalize(v_n); vec2 u = vec2(v_u.x + drift, v_u.y);
	float t = texture(field, vec2(u.x, (u.y - span.x) / (span.y - span.x))).r; vec4 g1 = texture(grain, vec2(u.x * 2.0, u.y * 1.4)); vec4 g2 = texture(grain, vec2(u.x * 1.0, u.y * 0.8 + 0.3));
	float x = (t - span.z) / (span.w - span.z);
	vec3 day = mix(texture(bands, vec2(x, 0.17)).rgb, texture(bands, vec2(x, 0.50)).rgb, st(0.52, g2.g)); vec3 night = texture(bands, vec2(x, 0.86)).rgb;
	day = mix(day, day * vec3(0.966, 0.945, 0.975), st(0.70, g1.r)); day = mix(day, min(day * 1.028, vec3(1.0)), st(-0.26, -g1.r));
	float wob = 0.050 * (g2.b - 0.5) + 0.005 * (g1.r - 0.5); float g = dot(N, glow) + wob; float s = dot(N, sun) + wob * 0.5;
	vec3 c = day; c = mix(c, day * vec3(0.90, 0.80, 0.93), st(-0.155, -g)); c = mix(c, vec3(0.690, 0.376, 0.498) * mix(vec3(1.0), day * 1.15, 0.35), st(-0.052, -g)); c = mix(c, night, st(-0.012, -g)); c = mix(c, night * vec3(0.62, 0.60, 0.76), st(0.115, -g));
	c = mix(c, 1.0 - (1.0 - c) * vec3(0.42, 0.56, 0.74), st(0.430, s) * 0.85); c = mix(c, vec3(1.0, 0.945, 0.84), st(0.665, s) * 0.72);                    // the morning side
	vec3 V = normalize(eye - v_n); float mu = max(dot(N, V), 0.0); float near = exp(-pow(acos(clamp(dot(normalize(N - V * mu), normalize(star - V * dot(star, V))), -1.0, 1.0)) / 0.62, 2.0));
	float rim = clamp(1.0 - mu / 0.20, 0.0, 1.0); rim *= rim; float lit = clamp(g * 1.6 + 0.5, 0.25, 1.0); c = mix(c, mix(vec3(0.561, 0.863, 1.0), vec3(1.0, 0.953, 0.847), near), rim * 0.80 * max(lit, near));
	ALBEDO = c;
}

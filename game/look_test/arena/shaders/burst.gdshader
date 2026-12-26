shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_premul_alpha, depth_draw_never, depth_test_disabled;
// The flash of a hit, drawn on one card: a white core, uneven blades of light, a thin ring that runs out, and a dark edge so that it also reads before a bright sky.
uniform vec3 color : source_color = vec3(1.0, 0.30, 0.42); uniform vec3 hot : source_color = vec3(1.0, 0.93, 0.86); uniform float power = 3.2; uniform float age : hint_range(0.0, 1.0) = 0.25; uniform float lean = 0.0; uniform float seed = 3.0;
float h1(float x){ return fract(sin(x * 127.1 + seed * 31.7) * 43758.5453); }
void fragment(){
	vec2 p = UV * 2.0 - 1.0; float c0 = cos(lean), s0 = sin(lean); p = vec2(p.x * c0 + p.y * s0, -p.x * s0 + p.y * c0); float r = length(p) + 1e-4; float a = atan(p.y, p.x); float blades = 0.0;
	for (int i = 0; i < 26; i++) { float k = float(i); float ang = (k + 0.7 * h1(k)) / 26.0 * TAU; float d = abs(atan(sin(a - ang), cos(a - ang))); float len = mix(0.16, 0.92, pow(h1(k + 40.0), 2.2)) * mix(0.55, 1.0, abs(cos(ang))) * mix(0.75, 1.15, age); float w = mix(0.020, 0.055, h1(k + 80.0)) * (1.0 - smoothstep(0.0, len, r)); blades = max(blades, smoothstep(w, w * 0.25, d * r / 0.32) * smoothstep(len, len * 0.55, r)); }
	float core = exp(-pow(r / 0.060, 2.0)) * 1.4 + exp(-r * 13.0) * 0.35; float rr = 0.30 + 0.42 * age; float e = length(p * vec2(1.0, 1.55)); float ring = exp(-pow((e - rr) / 0.010, 2.0)) * 0.8 + exp(-pow((e - rr) / 0.045, 2.0)) * 0.18; ring *= 0.45 + 0.55 * sin(a * 3.0 + seed);
	float glow = exp(-r * 4.2) * 0.35; vec3 c = hot * (core * power + blades * power * 0.60 * exp(-r * 5.5)) + color * (blades * 2.4 + max(ring, 0.0) * 3.2 + glow * 0.25); float dark = clamp(smoothstep(0.75, 0.12, r) * 0.22 + blades * 0.45, 0.0, 0.8) * smoothstep(1.0, 0.7, r); ALBEDO = c * smoothstep(1.0, 0.75, r); ALPHA = clamp(dark + core, 0.0, 1.0);
}

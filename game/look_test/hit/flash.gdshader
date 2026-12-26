shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_premul_alpha, depth_draw_never;
// The first moment of a hit as light, not as a drawn star: a small white-hot heart, fibres of uneven length pushed in the direction of the blow, a thin wave that runs out in space, soft glow in the air.
uniform vec3 color : source_color = vec3(0.16, 0.48, 1.0); uniform vec3 warm : source_color = vec3(1.0, 0.62, 0.30); uniform float power = 1.0; uniform float lean = 0.0; uniform float age = 0.35; uniform float seed = 2.0; uniform float part = 0.0; // 0 = rays, wave and glow: they stand BEHIND the one who is hit. 1 = the small white heart in front, not larger than the tip of the boot
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex(){ vec4 c = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0); POSITION = PROJECTION_MATRIX * (c + vec4(VERTEX.xy * length(MODEL_MATRIX[0].xyz), 0.0, 0.0)); }
void fragment(){
	vec2 p = (UV * 2.0 - 1.0) * vec2(1.0, -1.0); float cl = cos(lean), sl = sin(lean); p = vec2(p.x * cl + p.y * sl, -p.x * sl + p.y * cl); float r = length(p) + 1e-4; vec2 d = p / r; float fwd = d.x * 0.5 + 0.5;
	// fibres: two layers of noise round the circle, longer ahead than behind
	float a1 = n(d * 9.0 + seed) , a2 = n(d * 26.0 + seed * 3.0), a3 = n(d * 70.0 + seed * 7.0); float len = mix(0.12, 0.60, pow(fwd, 1.8)) * (0.35 + 1.1 * a1 * a1 + 0.5 * a2 * a1); float f = max(1.0 - r / max(len, 0.02), 0.0); float fib = f * f * (0.25 + 1.5 * pow(a2 * 0.55 + a3 * 0.45, 3.0) * 4.0);
	float heart = exp(-pow(length(p * vec2(0.80, 1.15)) / (0.050 * (1.0 - 0.45 * age)), 2.0)); float bloom = exp(-r * 11.0) * 0.45;
	// the wave: a ring seen from the side, brighter ahead, torn
	vec2 q = vec2(p.x - 0.10 * age, p.y); float e = length(q * vec2(1.75, 1.0)); float rr = 0.30 + 0.55 * age; float th = n(d * 6.0 + 11.0 + seed); float wave = exp(-pow((e - rr) / 0.0045, 2.0)) * (0.15 + 0.85 * smoothstep(0.35, 0.85, th)) * 0.45 * (0.4 + 0.6 * fwd) + smoothstep(rr - 0.16, rr, e) * smoothstep(rr + 0.004, rr - 0.004, e) * 0.10 * th * fwd;
	float line = exp(-abs(p.y) * 95.0) * exp(-abs(p.x) * 4.2);
	if (part > 0.5) { float st = exp(-abs(p.y) * 26.0) * exp(-abs(p.x) * 7.0) + exp(-abs(p.x) * 30.0) * exp(-abs(p.y) * 9.0) * 0.7; float ht = exp(-pow(r / 0.17, 2.0)), hl = exp(-r * 6.0) * 0.30; vec3 cc = vec3(1.0, 0.98, 0.95) * ht * 4.0 + mix(vec3(0.75, 0.90, 1.0), color, smoothstep(0.0, 0.6, r)) * (st * 1.6 + hl); float kk = smoothstep(1.0, 0.7, r); ALBEDO = cc * power * kk; ALPHA = clamp(ht * 1.3 + st * 0.5 + hl * 0.2, 0.0, 1.0) * kk * min(power, 1.0); }
	else {
	heart *= 0.0;
	vec3 c = vec3(1.0, 0.97, 0.92) * (heart * 4.2 + fib * 0.7 * exp(-r * 6.0)) + mix(warm, color, smoothstep(0.03, 0.30, r)) * (fib * 1.35 + bloom * 0.6) + color * (wave * 1.6 + bloom * 0.35) + vec3(0.75, 0.88, 1.0) * line * 0.9;
	float k = smoothstep(1.0, 0.72, r); ALBEDO = c * power * k; ALPHA = clamp(heart * 1.2 + fib * 0.55 + bloom * 0.25 + wave * 0.35, 0.0, 1.0) * k * min(power, 1.0); }
}

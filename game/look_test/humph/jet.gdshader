shader_type spatial;
// one plume: hot white throat with shock diamonds, mint body, torn end
render_mode blend_premul_alpha, cull_disabled, unshaded, depth_draw_never, shadows_disabled;
uniform vec3 c_body : source_color = vec3(0.02, 0.86, 0.56); uniform vec3 c_edge : source_color = vec3(0.0, 0.52, 0.42); uniform float power = 1.0; uniform float seed = 0.0;
float h2(vec2 p) { return fract(sin(dot(p, vec2(41.7, 289.3))) * 43758.5453); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + 1.0), f.x), f.y); }
void fragment() {
	float v = UV.y; float nv = abs(dot(normalize(NORMAL), VIEW)); float u = UV.x * 8.0; float t = TIME + seed; float n = n2(vec2(u, v * 5.0 - t * 7.0)) * 0.6 + n2(vec2(u * 2.0, v * 11.0 - t * 12.0)) * 0.4;
	float body = pow(nv, 1.6) * smoothstep(1.0, 0.05, v + (n - 0.5) * 0.55 * v); float core = pow(nv, 5.0) * smoothstep(0.55, 0.0, v); float dia = pow(nv, 3.5) * smoothstep(0.62, 0.0, v) * pow(0.5 + 0.5 * cos(v * 40.0), 3.0);
	float s = smoothstep(0.04, 0.30, body), third = smoothstep(0.42, 0.12, v); core *= third; dia *= smoothstep(0.75, 0.2, v);
	vec3 c = mix(c_edge * 1.1, c_body * 1.45, smoothstep(0.15, 0.65, body)); c = mix(c, vec3(0.80, 1.0, 0.92) * 2.0, clamp(core * 2.2, 0.0, 1.0)); c += c_body * dia * 0.9;      // white only in the first third, mint all round
	float k = s * mix(0.94, 0.55, smoothstep(0.25, 0.95, v)) * min(power, 1.0); ALBEDO = c * k; ALPHA = k * mix(0.92, 0.6, core);
}

shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_premul_alpha, depth_draw_never;
// The way the boot came: a curved band of light, bright at the boot and along its outer edge, torn into threads behind. UV.x 0 = old end, 1 = boot. UV.y 0 = inner edge, 1 = outer edge
uniform vec3 color : source_color = vec3(0.10, 0.40, 1.0); uniform vec3 hot : source_color = vec3(0.80, 0.94, 1.0); uniform float power = 1.0; uniform float seed = 1.0;
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y); }
void fragment(){
	float x = UV.x, y = UV.y; float th = n(vec2(x * 3.0 + seed, y * 16.0)) * 0.6 + n(vec2(x * 5.0, y * 44.0 + seed)) * 0.4; float edge = exp(-pow((y - 0.86) / 0.05, 2.0)); float body = smoothstep(0.0, 0.75, y) * smoothstep(1.0, 0.90, y);
	float old = smoothstep(0.0, 1.0, x); float a = (body * smoothstep(0.75 - 0.75 * old, 1.05 - 0.55 * old, th + 0.15) * 0.75 + edge * (0.25 + 0.75 * th)) * pow(old, 1.6);
	vec3 c = mix(color * 1.5, hot * 2.2, clamp(edge * old + pow(old, 6.0) * body, 0.0, 1.0)); ALBEDO = c * a * power; ALPHA = a * 0.55 * min(power, 1.0);
}

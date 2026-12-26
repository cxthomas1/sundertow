shader_type spatial;
// Star fire from the heel of the boot. One card that turns round its own axis towards the camera: white heart, blue body, thin tongues that tear off.
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, skip_vertex_transform;
uniform vec3 axis = vec3(0.0, 0.0, -1.0); // in the space of the figure
uniform float len = 0.5;
uniform float wide = 0.16;
uniform float seed = 0.0;
uniform float power = 1.0;
uniform vec3 outer : source_color = vec3(0.06, 0.26, 1.0);
uniform vec3 body : source_color = vec3(0.22, 0.62, 1.0);
uniform vec3 heart : source_color = vec3(0.86, 0.97, 1.0);
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y); }
float fb(vec2 p) { return n(p) * 0.55 + n(p * 2.1 + 7.0) * 0.29 + n(p * 4.3 + 3.0) * 0.16; }
void vertex() {
	vec3 c = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz; vec3 u = normalize((MODELVIEW_MATRIX * vec4(axis, 0.0)).xyz), r = normalize(cross(u, normalize(c)));
	VERTEX = c + r * VERTEX.x * wide * 2.4 + u * (VERTEX.y + 0.5) * len; NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float y = 1.0 - UV.y, t = TIME * 3.0 + seed; float x = (UV.x - 0.5) * 2.0 * 1.2; // y 0 at the nozzle, 1 at the tip
	x += (fb(vec2(y * 2.2 - t * 0.9, seed)) - 0.5) * 0.9 * y; x += (fb(vec2(y * 6.0 - t * 1.6, seed + 9.0)) - 0.5) * 0.35 * smoothstep(0.1, 0.6, y);
	float w = mix(0.22, 0.66, smoothstep(0.0, 0.30, y)) * pow(max(1.0 - y, 0.0), 0.42); // swells behind the nozzle, then thins out
	float q = x * 2.6 + 0.5 + seed; float tong = 1.0 - abs(fract(q) * 2.0 - 1.0); float tear = fb(vec2(x * 3.2 + seed, y * 2.4 - t * 1.1));
	float d = 1.0 - abs(x) / max(w, 0.01); d -= smoothstep(0.18, 1.0, y) * (1.45 - 1.05 * tong - 0.75 * tear);
	float s = smoothstep(0.0, 0.16, d), m = smoothstep(0.18, 0.55, d), hh = smoothstep(0.50, 0.95, d - y * 0.95 + 0.14);
	float ring = 0.5 + 0.5 * cos((y - 0.06) * 44.0); hh = clamp(hh + ring * smoothstep(0.55, 0.9, d) * smoothstep(0.5, 0.05, y) * 0.35, 0.0, 1.0);
	vec3 c = mix(mix(outer * 1.1, body * 1.5, m), heart * 2.6, hh); float cover = clamp(s * 0.60 + m * 0.22 + hh * 0.18, 0.0, 1.0) * smoothstep(0.0, 0.03, y) * power;
	ALBEDO = c * cover; ALPHA = cover * 0.62;
}

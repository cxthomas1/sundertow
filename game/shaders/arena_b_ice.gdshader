shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/arena_b.gdshaderinc"
// Loose pieces of ice, four flat tones. far: INSTANCE_CUSTOM = distance from the planet, angle, size, chance; they drift along the ring. near (is_near): x, y, z, size in u; they pass under the arena.
uniform bool is_near = false; uniform vec3 nrm; uniform vec3 ax; uniform vec3 az; uniform vec3 sun; uniform vec3 star; uniform vec3 eye; uniform vec3 arc; // arc: first angle, length, speed
uniform vec4 calm = vec4(0.0); varying flat vec3 v_c;
vec3 turn(vec3 v, vec3 a, float r){ float c = cos(r), s = sin(r); return v * c + cross(a, v) * s + a * dot(a, v) * (1.0 - c); }
void vertex(){
	vec4 I = INSTANCE_CUSTOM; float h = is_near ? fract(I.x * 0.0371 + I.z * 0.013) : I.w; vec3 a = normalize(vec3(sin(h * 91.0), 0.6 + cos(h * 57.0), sin(h * 33.0 + 1.0))); float r = h * 40.0 + u_t * (0.10 + 0.22 * fract(h * 7.0)) * (h > 0.5 ? 1.0 : -1.0);
	vec3 sq = vec3(1.0, 0.72 + 0.3 * fract(h * 13.0), 0.80 + 0.35 * fract(h * 29.0)); vec3 v = turn(VERTEX * sq, a, r); vec3 n = normalize(turn(NORMAL / sq, a, r)); float l = dot(n, normalize(vec3(-0.62, 0.72, 0.20)));
	if (is_near) {
		float x = mod(I.x + u_t * (9.0 + 5.0 * h) + 280.0, 560.0) - 280.0; vec3 p = vec3(x, I.y - x * 0.03, I.z) * 0.1 + v * I.w * 0.1; POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(p, 1.0));
		v_c = l > 0.50 ? vec3(0.918, 0.973, 1.0) : l > 0.02 ? vec3(0.549, 0.710, 0.914) : l > -0.45 ? vec3(0.255, 0.318, 0.659) : vec3(0.141, 0.145, 0.400);
	} else {
		float w = arc.z * (1.0 - 0.42 * (I.x - 1.7)); float go = mod(I.y + w * u_t, arc.y); float th = arc.x - go; float edge = smoothstep(0.0, 0.12, go) * smoothstep(arc.y, arc.y - 0.12, go);
		vec3 q = (ax * cos(th) + az * sin(th)) * I.x + nrm * (0.002 + 0.011 * fract(h * 17.0)); float s = dot(q, sun); bool dark = s < 0.0 && dot(q, q) - s * s < 1.0; POSITION = far_clip(MODELVIEW_MATRIX, PROJECTION_MATRIX, q + v * I.z * edge);
		vec3 H = normalize(normalize(eye - q) + star); float off = dot(H, normalize(cross(nrm, star))) / max(dot(H, nrm), 0.05); float road = exp(-off * off / 0.045);
		v_c = l > 0.45 ? mix(vec3(0.957, 0.984, 1.0), vec3(1.0, 0.965, 0.86), road) : l > 0.02 ? mix(vec3(0.640, 0.775, 0.940), vec3(0.95, 0.80, 0.74), road * 0.8) : l > -0.45 ? vec3(0.330, 0.430, 0.745) : vec3(0.160, 0.200, 0.510); if (dark) v_c = v_c * vec3(0.44, 0.40, 0.58) + vec3(0.02, 0.01, 0.06);
	}
}
void fragment(){ ALBEDO = mix(v_c, calm.rgb, calm.a); }

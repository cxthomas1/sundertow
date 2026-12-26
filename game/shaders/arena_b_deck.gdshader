shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/arena_b.gdshaderinc"
// The arena itself. Flat tones chosen face by face (CUSTOM0), lines of light (kind 1), the field with the shadows of the fighters (2), windows (3), the well of light in the keel (4), the light of the carrying ring (5).
uniform vec4 calm = vec4(0.0); uniform vec4 shade[4]; // shade: x, height of the floor under the fighter, half width, 1 = on; in u
uniform vec4 beat = vec4(0.0);                        // x: 0..1 a hit that will send somebody flying: the lines answer
varying vec3 v_c; varying flat int v_k; varying vec3 v_w; varying float v_x;
void vertex(){ v_c = CUSTOM0.xyz; v_k = int(CUSTOM1.z + 0.5); v_x = CUSTOM1.x; v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz * 10.0; }
vec3 lamp(float a, float core){ vec3 g = mix(vec3(1.0, 0.780, 0.400), vec3(1.0, 0.655, 0.255), st(0.86, a)); return mix(vec3(1.0, 0.992, 0.949), g, st(core, a)); }   // white with a gold rim, as in the logo
void fragment(){
	vec3 c = v_c; float keep = 0.0;
	if (v_k == 1) { float a = abs(v_c.x * 2.0 - 1.0); float s = abs(v_c.y) / max(v_c.z, 1.0); float p = fract(u_t / 7.0) * 1.9; float wave = v_c.z > 9.5 || v_x < 0.95 ? smoothstep(0.10, 0.0, abs(s - p)) : 0.0; c = lamp(a, 0.56 + 0.20 * wave + 0.25 * beat.x); if (v_x < 0.95) c = mix(c, vec3(1.0, 0.80, 0.50), 0.35); keep = 1.0; }
	else if (v_k == 2) { for (int i = 0; i < 4; i++) { vec4 q = shade[i]; if (q.w > 0.0 && abs(v_w.y - q.y) < 0.8) { vec2 d = vec2(v_w.x - q.x, v_w.z * 2.3) / q.z; c = mix(c, c * vec3(0.66, 0.61, 0.83), (1.0 - st(1.0, dot(d, d))) * q.w); } } }
	else if (v_k == 3) keep = 0.6;
	else if (v_k == 4) { float b = 0.62 + 0.05 * sin(u_t * 1.1) + 0.2 * beat.x; c = lamp(abs(v_c.x), b); keep = 1.0; }
	else if (v_k == 5) { float a = abs(v_c.x * 2.0 - 1.0); float d = fract(v_c.y + u_t * 0.25); float p = smoothstep(0.30, 0.0, min(d, 1.0)) ; c = lamp(a, 0.30 + 0.45 * p); c = mix(c * vec3(0.93, 0.86, 0.90), c, max(p, step(0.9, v_x) * 0.6)); keep = 1.0; }
	ALBEDO = mix(c, mix(calm.rgb, c, keep * 0.62), calm.a);
}

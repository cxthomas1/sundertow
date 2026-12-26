shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/arena_b.gdshaderinc"
// Small things far away in one draw call: stars that breathe (kind 1), the core of the hypergiant (6), the sister decks that follow the road (5, 7). Everything else stands still.
uniform vec3 burst; uniform vec3 centre; uniform vec3 nrm; uniform vec3 ax; uniform vec3 az; uniform vec4 road = vec4(1.31, 3.16, 1.05, 0.005); // road: distance, first angle, length, speed
varying vec3 v_c;
void vertex(){
	int k = int(CUSTOM1.z + 0.5); vec3 p = VERTEX; v_c = CUSTOM0.xyz;
	if (k == 1) v_c *= 0.90 + 0.10 * sin(u_t * (0.5 + 0.05 * CUSTOM0.w) + CUSTOM0.w * 2.4);
	if (k == 6) { float d = -p.z / burst.z * -1.0; vec3 b = burst * (p.z / burst.z); p = b + (p - b) * (1.0 + 0.05 * sin(u_t * 0.9)); }
	if (k == 5 || k == 7) {
		float go = mod(CUSTOM0.w * road.z / 3.0 + 0.12 + u_t * road.w, road.z); float th = road.y - go; float size = 0.050 * smoothstep(0.0, 0.15, go) * smoothstep(road.z, road.z - 0.10, go);
		p = centre + (ax * cos(th) + az * sin(th)) * road.x + nrm * (0.030 + 0.003 * sin(u_t * 0.5 + CUSTOM0.w * 2.0)) + (ax * p.x + nrm * p.y + vec3(0.0, 0.0, 1.0) * p.z * 0.2) * size;
	}
	POSITION = far_clip(MODELVIEW_MATRIX, PROJECTION_MATRIX, p);
}
void fragment(){ ALBEDO = v_c; }

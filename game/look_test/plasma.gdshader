shader_type spatial;
// Fire from a nozzle: one card that turns round its own axis towards the camera.
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, skip_vertex_transform;
#include "res://look_test/energy.gdshaderinc"
uniform vec3 axis = vec3(0.0, 0.0, -1.0); // in the space of the figure
uniform float len = 0.5; uniform float wide = 0.16; uniform float seed = 0.0; uniform float power = 1.0; uniform float shocks = 1.0;
uniform vec3 deep : source_color = vec3(0.03, 0.14, 0.95); uniform vec3 body : source_color = vec3(0.10, 0.48, 1.0); uniform vec3 heart : source_color = vec3(0.82, 0.95, 1.0);
void vertex() {
	vec3 c = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz; vec3 u = normalize((MODELVIEW_MATRIX * vec4(axis, 0.0)).xyz), r = normalize(cross(u, normalize(c)));
	VERTEX = c + r * VERTEX.x * wide * 3.2 + u * (VERTEX.y + 0.5) * len; NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float y = 1.0 - UV.y, x = (UV.x - 0.5) * 3.2, t = TIME * 2.2 + seed; float k = len / wide; // y 0 at the nozzle, 1 at the tip; x in widths of the nozzle
	x += (ef(vec2(seed, y * 1.6 - t * 0.7)) - 0.5) * 1.1 * y * y;
	float w = mix(0.42, 0.72, smoothstep(0.0, 0.22, y)) * pow(max(1.0 - y, 0.0), 0.62) + 0.02; float d = 1.0 - abs(x) / w; d = d > 0.0 ? pow(d, 0.75) : d * 1.5;
	vec4 q = burn(vec2(x + seed, y * k * 0.55), d, y, t, deep, body, heart);
	float s = pow(0.5 + 0.5 * cos((y - 0.05) * 40.0), 3.0) * smoothstep(0.35, 0.9, d) * smoothstep(0.42, 0.04, y) * shocks; q.rgb += heart * s * 1.6; q.a = min(q.a + s * 0.3, 1.0);
	float edge = smoothstep(1.55, 1.15, abs(x)) * smoothstep(0.0, 0.02, y) * power; ALBEDO = q.rgb * edge; ALPHA = q.a * edge;
}

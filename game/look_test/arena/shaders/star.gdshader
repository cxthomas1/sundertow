shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add, depth_draw_never;
#include "far.gdshaderinc"
// The rising star: a white disc, a corona and thin streaks, as a good lens would draw them. UV -1..1.
uniform float power = 1.0;
void vertex(){ POSITION = far_clip(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX); }
void fragment(){
	vec2 p = UV * 2.0 - 1.0; float r = length(p); float a = atan(p.y, p.x); float disc = smoothstep(0.0375, 0.0335, r); float corona = exp(-r * 26.0) * 1.6 + exp(-r * 8.5) * 0.36 + exp(-r * 3.4) * 0.10;
	float ray = 0.0; for (int i = 0; i < 3; i++) { float t = float(i) * 1.0472 + 0.26; vec2 q = vec2(p.x * cos(t) + p.y * sin(t), -p.x * sin(t) + p.y * cos(t)); ray += exp(-abs(q.y) * (190.0 + 260.0 * abs(q.x))) * exp(-abs(q.x) * (i == 0 ? 6.0 : 8.5)) * (i == 0 ? 0.75 : 0.34); }
	float fine = pow(abs(sin(a * 17.0 + 1.3 * sin(a * 5.0))), 9.0) * exp(-r * 13.0) * 0.30; float fade = smoothstep(1.0, 0.6, r);
	vec3 c = vec3(1.0, 0.95, 0.86) * disc * 7.0 + mix(vec3(1.0, 0.86, 0.62), vec3(1.0, 0.50, 0.26), smoothstep(0.03, 0.40, r)) * (corona + ray + fine) * fade; ALBEDO = c * power;
}

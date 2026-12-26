shader_type spatial;
// The aura of the star shard: plasma that leaves the stone and leans away from the motion. One card that always faces the camera; it lies behind the arm.
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, skip_vertex_transform;
uniform vec2 lean = vec2(-.53, .85); // on the screen
uniform vec2 size = vec2(.86, .66);
uniform vec2 from = vec2(0.0); // the root moves on the screen, when a body hides it
uniform float power = 1.0;
uniform float seed = 0.0;
uniform vec3 edge : source_color = vec3(.80, .03, .20);
uniform vec3 body : source_color = vec3(1., .16, .32);
uniform vec3 heart : source_color = vec3(1., .86, .82);
#include "res://look_test/energy.gdshaderinc"
void vertex() {
	vec3 c = (VIEW_MATRIX * MODEL_MATRIX * vec4(0., 0., 0., 1.)).xyz; vec2 u = normalize(lean), r = vec2(u.y, -u.x);
	vec2 q = r * VERTEX.x * size.x + u * (VERTEX.y + .5 - .14) * size.y;
	VERTEX = c + vec3(q + from, -.15); NORMAL = vec3(0., 0., 1.);
}
// one tongue of plasma: a long pointed flame that bends in the current. returns 1 in the middle, 0 at its outline
float tongue(vec2 p, float a, float len, float w, float sd, float t) {
	vec2 d = vec2(sin(a), cos(a)); float s = dot(p, d) / len, x = dot(p, vec2(d.y, -d.x)); if (s < -0.15 || s > 1.05) return 0.0;
	x += (ef(vec2(s * 2.2 - t * 1.2, sd)) - 0.5) * 0.20 * len * s; x += (en(vec2(s * 9.0 - t * 3.0, sd + 5.0)) - 0.5) * 0.05 * smoothstep(0.1, 0.7, s);
	float hw = w * pow(max(1.0 - s, 0.0), 0.85) * (0.70 + 0.55 * smoothstep(-0.15, 0.25, s)) * (0.88 + 0.30 * (en(vec2(s * 7.0 - t * 2.2, sd * 3.1 + sign(x))) - 0.5)); return clamp(1.0 - abs(x) / max(hw, 0.001), 0.0, 1.0);
}
void fragment() {
	vec2 p = vec2((UV.x - .5) * 2. * size.x / size.y, 1. - UV.y - .14); float t = TIME * 1.5 + seed; float r = length(p);
	float f = tongue(p, 0.06, 0.82, 0.235, 1.0, t); f = max(f, tongue(p, -0.60, 0.68, 0.215, 4.0, t)); f = max(f, tongue(p, 0.64, 0.62, 0.205, 7.0, t)); f = max(f, tongue(p, -1.14, 0.52, 0.170, 11.0, t)); f = max(f, tongue(p, 1.18, 0.46, 0.160, 15.0, t));
	f = max(f, clamp(1.0 - r / 0.27, 0.0, 1.0));      // the root: all tongues come out of the shard
	float far = clamp(r / 0.80, 0.0, 1.0), root = exp(-r * r / 0.012); vec2 d = p / max(r, 1e-3); float a = atan(d.x, d.y);
	vec4 q = burn(vec2(a * 2.1, r * 2.6), pow(f, 0.8) * 0.98 + root * 0.8 - 0.06, far, t, edge, body, heart); float k = smoothstep(-0.135, 0.02, p.y) * clamp(power, 0.0, 1.2);      // it dies out before the lower edge of the card, else one sees the card
	ALBEDO = q.rgb * k; ALPHA = q.a * k;
}

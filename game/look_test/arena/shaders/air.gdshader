shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, blend_add, depth_draw_never;
#include "far.gdshaderinc"
// Air outside the edge of the planet: a ball a little larger, seen from inside its far half.
uniform vec3 sun; uniform vec3 eye; uniform vec3 star; uniform float high = 0.075; uniform vec3 nrm;
varying vec3 v_n;
void vertex(){ v_n = VERTEX * (1.0 + high); POSITION = far_clip(MODELVIEW_MATRIX, PROJECTION_MATRIX, v_n); }
void fragment(){
	vec3 d = normalize(v_n - eye); float t = -dot(eye, d); vec3 p = eye + d * t; float h = (length(p) - 1.0) / high; vec3 n = normalize(p); float near = exp(-pow(acos(clamp(dot(n, normalize(star - d * dot(star, d))), -1.0, 1.0)) / 0.80, 2.0)); float lit = smoothstep(-0.30, 0.45, dot(n, sun));
	float a = exp(-max(h, 0.0) * 6.5) * smoothstep(1.0, 0.45, h) * smoothstep(-0.10, 0.02, h); vec3 c = mix(vec3(0.16, 0.42, 1.0), vec3(0.45, 0.80, 1.0), a) * lit * 0.85 + vec3(1.0, 0.62, 0.32) * near * 1.5; float k = -dot(eye, nrm) / dot(d, nrm); if (k > 0.0) { float rr = length(eye + d * k); a *= 1.0 - smoothstep(1.22, 1.32, rr) * (1.0 - smoothstep(3.3, 3.6, rr)) * step(k, length(p - eye)); } ALBEDO = c * a;
}

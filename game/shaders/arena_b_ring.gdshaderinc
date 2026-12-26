#include "res://shaders/arena_b.gdshaderinc"
// The ring of ice, worked out from the distance to the planet and the angle: lanes, drawn dashes that stream along them, the shadow of the planet, the road of light.
uniform sampler2D lanes : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D grain : filter_linear, repeat_enable;
uniform vec3 nrm; uniform vec3 ax; uniform vec3 az; uniform vec3 sun; uniform vec3 star; uniform vec3 eye; uniform vec2 span; // span: inner and outer edge
varying vec3 v_q;
void vertex(){ v_q = VERTEX; POSITION = far_clip(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX); }
vec4 ice(vec3 Q){
	float r = length(Q); vec4 L = texture(lanes, vec2((r - span.x) / (span.y - span.x), 0.5)); vec3 c = L.rgb; vec3 V = eye - Q; float far = length(V);
	float th = atan(-dot(Q, az) * 0.1736 - dot(Q, ax) * 0.9848, dot(Q, az) * 0.9848 - dot(Q, ax) * 0.1736);          // the seam lies where nobody looks, behind the camera
	float q = r * 56.0; float id = floor(q); float f = abs(fract(q) * 2.0 - 1.0); float lw = fwidth(q); float show = 1.0 - smoothstep(0.20, 0.62, lw);
	float run = u_t * 0.028 * (1.0 - (r > 0.0 ? 0.42 * (id / 56.0 - 1.7) : 0.0)); vec2 u = vec2((th + run) * 0.27 + fract(id * 0.618), (id + 0.5) / 256.0); float n = 1.0 - abs(texture(grain, u).a * 2.0 - 1.0); float d = 1.0 - abs(texture(grain, u + vec2(0.31, 0.37)).a * 2.0 - 1.0);     // ridges: dashes with pointed ends
	float ft = fwidth(th); float w = lw * 0.9 + ft * 8.0 + 0.008; float shape = f * f * 0.9;
	c = mix(c, c * 1.26 + vec3(0.016, 0.024, 0.045), smoothstep(-w, w, n - 0.80 - shape) * show * L.a * 0.9); c = mix(c, c * vec3(0.66, 0.64, 0.74), smoothstep(-w, w, d - 0.84 - shape) * show * L.a * 0.8);
	float s = dot(Q, sun); float p = sqrt(max(r * r - s * s, 0.0)); float sh = st(0.0, 1.0 - p) * step(s, 0.0); c = mix(c, c * vec3(0.52, 0.48, 0.66) + vec3(0.012, 0.010, 0.05), sh);
	c = mix(c, vec3(0.330, 0.350, 0.690), clamp((far - 2.2) * 0.22, 0.0, 0.50));                                             // far away it sinks into the light of the air
	vec3 H = normalize(V / far + star); float off = dot(H, normalize(cross(nrm, star))) / max(dot(H, nrm), 0.05); float lit = min(1.0, L.a * 1.7) * (1.0 - sh);
	c = mix(c, vec3(0.86, 0.60, 0.56), exp(-off * off / 0.060) * 0.34 * lit);
	float n2 = 1.0 - abs(texture(grain, vec2(u.x * 3.4 + 0.4, u.y)).a * 2.0 - 1.0); float wide = 0.055 + 0.105 * fract(id * 0.381); float k = 1.0 - abs(off) / wide + (n2 - 0.55) * 1.9 - shape * 0.85 * show; float soft = lw * 0.8 + ft * 60.0 + clamp((far - 1.7) * 0.7, 0.0, 1.2) + 0.02;
	c = mix(c, vec3(1.0, 0.765, 0.450), clamp((k - 0.40) / soft + 0.5, 0.0, 1.0) * lit * 0.95); c = mix(c, vec3(1.0, 0.970, 0.880), clamp((k - 0.58) / soft + 0.5, 0.0, 1.0) * lit);      // glints: white with a gold edge, like every light here
	return vec4(c, L.a);
}

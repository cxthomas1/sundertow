shader_type spatial;
// Eye: the iris lies behind a clear cornea (refracted), the white is soft and pinkish at the corners, the lids shade it (vertex colour).
uniform vec3 iris_a : source_color = vec3(0.42, 0.52, 0.45);
uniform vec3 iris_b : source_color = vec3(0.60, 0.56, 0.38);
uniform vec3 ring : source_color = vec3(0.12, 0.16, 0.16);
uniform float iris_r = 0.77;
uniform float pupil_r = 0.27;
uniform vec2 gaze = vec2(0.0); // where the eyes point, in radians: to her left, up
varying vec3 lp; varying vec3 ln; varying vec3 lv;
float h1(float x) { return fract(sin(x * 127.1) * 43758.5453); }
float n1(float x) { float i = floor(x), f = fract(x); return mix(h1(i), h1(i + 1.0), f * f * (3.0 - 2.0 * f)); }
mat3 aim() { float a = gaze.x, b = gaze.y; return mat3(vec3(cos(a), -sin(a) * sin(b), sin(a) * cos(b)), vec3(0.0, cos(b), sin(b)), vec3(-sin(a), -cos(a) * sin(b), cos(a) * cos(b))); }
void vertex() { lp = VERTEX; ln = NORMAL; vec3 cam = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; lv = cam - VERTEX; }
void fragment() {
	vec3 V = normalize(lv), N = normalize(ln); vec3 d = refract(-V, N, 1.0 / 1.34); mat3 m = aim(); vec3 q = m * lp * 87.6; d = m * d; // the ball is 1.78 cm, the numbers below are for 1.56
	float zi = 1.24; float k = d.z < -0.05 ? clamp((zi - q.z) / d.z, 0.0, 1.2) : 0.0; vec2 p = q.xy + d.xy * k * step(0.0, q.z); float r = length(p); float a = atan(p.y, p.x);
	float fib = n1(a * 14.0 + 40.0) * 0.5 + n1(a * 31.0 + 9.0) * 0.35 + n1(a * 67.0) * 0.15; float fr = r / iris_r;
	vec3 c = mix(iris_b, iris_a, smoothstep(0.38, 0.72, fr + (fib - 0.5) * 0.25)); c *= mix(0.74, 1.18, fib); c *= mix(1.0, 0.45, smoothstep(0.74, 1.0, fr)); c *= 1.15 - 0.5 * smoothstep(-0.5, 0.6, p.y / iris_r); c = mix(c, ring, smoothstep(0.80, 1.0, fr) * 0.8);
	c *= smoothstep(0.0, 0.09, r - pupil_r) * 0.985 + 0.015; float w = q.z > 0.0 ? length(q.xy) : 9.0;
	vec3 sc = mix(vec3(0.80, 0.77, 0.75), vec3(0.72, 0.42, 0.38), smoothstep(0.95, 1.5, abs(q.x)) * 0.55); sc = mix(sc, sc * vec3(0.82, 0.86, 0.92), smoothstep(0.95, 0.62, w) * 0.5);
	c = mix(c, sc, smoothstep(iris_r - 0.045, iris_r + 0.055, w)); ALBEDO = c * COLOR.r * 0.80; AO = COLOR.r; AO_LIGHT_AFFECT = 0.7; ROUGHNESS = 0.06; SPECULAR = 0.55; METALLIC = 0.0;
	vec3 R = reflect(-VIEW, NORMAL); float g = smoothstep(0.940, 0.956, dot(R, normalize(vec3(-0.46, 0.60, 0.66)))); EMISSION = vec3(1.0, 0.97, 0.93) * g * 1.5 * smoothstep(0.08, 0.35, COLOR.r) * step(w, 1.05); // one window of light, so that she never looks dead
}

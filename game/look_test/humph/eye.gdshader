shader_type spatial;
// Amber slit eye with depth: the iris lies behind a clear cornea, light falls in on one side and gathers on the other, the lid shades it, the film of tears shines.
render_mode cull_back, depth_draw_opaque, specular_schlick_ggx;
uniform vec3 c_out : source_color = vec3(0.88, 0.40, 0.02);
uniform vec3 c_mid : source_color = vec3(1.0, 0.72, 0.05);
uniform vec3 c_in : source_color = vec3(1.0, 0.85, 0.20);
uniform vec2 look = vec2(0.0, -0.01); // where the pupil sits
uniform float depth = 0.13;
uniform float slit = 0.062;
uniform float open_up = 1.0; uniform float open_low = 1.0;
uniform float glow = 0.22;
varying float v_side;
void vertex() { v_side = TANGENT.x > -9.0 ? BINORMAL.y : 1.0; }
float h1(float x) { return fract(sin(x * 127.1) * 43758.5453); }
float n1(float x) { float i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(h1(i), h1(i + 1.0), f); }
void fragment() {
	vec3 vt = vec3(dot(VIEW, TANGENT), dot(VIEW, BINORMAL), dot(VIEW, normalize(NORMAL)));
	vec3 rf = refract(-vt, vec3(0.0, 0.0, 1.0), 1.0 / 1.336); vec2 e = UV; float nearc = 1.0 - smoothstep(0.35, 1.0, dot(e / vec2(0.62, 0.43), e / vec2(0.62, 0.43)));
	vec2 p = e + rf.xy / max(-rf.z, 0.35) * depth * (0.35 + 0.65 * nearc); vec2 q = (p - look); float r = length(q * vec2(0.92, 1.18)); float ang = atan(q.y, q.x);
	// fibres run from the pupil outwards, in two depths
	float fib = n1(ang * 21.0 + 40.0 + 1.5 * sin(r * 9.0)) * 0.6 + n1(ang * 47.0 + 90.0) * 0.4; float fib2 = n1(ang * 33.0 + 7.0 + r * 3.0); float cr = n1(ang * 12.0 + 3.0);
	float ring = smoothstep(0.23, 0.17, r + 0.035 * (fib - 0.5)); float lim = smoothstep(0.33, 0.56, r);
	vec3 c = mix(c_mid, c_in, ring * 0.75); c *= 0.62 + 0.62 * fib; c = mix(c, c_in * 1.05, 0.30 * smoothstep(0.55, 0.95, fib2) * (1.0 - lim)); c = mix(c, c_out, lim * 0.86); c = mix(c, c_out * 0.7, 0.35 * smoothstep(0.62, 0.9, cr) * smoothstep(0.12, 0.3, r));
	float t = clamp(abs(q.y) / 0.36, 0.0, 1.0); float w = slit * (1.0 - t * t) ; float aa = fwidth(q.x) + 0.012; float pu = smoothstep(w + aa, w - aa * 0.6, abs(q.x)) * step(abs(q.y), 0.37); float halo = smoothstep(w + 0.09, w, abs(q.x)) * (1.0 - t) * 0.45;
	c = mix(c, c_out * 0.55, halo); c = mix(c, vec3(0.006, 0.004, 0.012), pu);
	// shade of the lids
	float m = -0.0175 - 0.285 * 0.0 ; float a_ = 0.235 - 0.52 * (e.x - 0.12) * (e.x - 0.12) - 0.05 * e.x, b_ = -0.27 + 0.62 * (e.x + 0.05) * (e.x + 0.05); m = (a_ + b_) * 0.5; float hh = max((a_ - b_) * 0.5, 0.02) * sqrt(sqrt(max(1.0 - e.x * e.x / 0.36, 0.0))); float lu = m + hh * open_up, ll = m - hh * open_low;
	float occ = smoothstep(-0.02, 0.21, lu - e.y) * 0.66 + 0.34; occ *= 0.45 + 0.55 * smoothstep(-0.01, 0.07, e.y - ll); occ *= 0.35 + 0.65 * smoothstep(0.62, 0.46, abs(e.x + 0.02));
	// pink corner near the nose
	float car = smoothstep(-0.47, -0.55, e.x); c = mix(c, vec3(0.42, 0.12, 0.10), car);
	// the wet film: one window of light high on the side of the key, one faint one below
	vec2 k = (e - vec2(-0.125, 0.085) - vt.xy * 0.10) / vec2(0.060, 0.052); k = mat2(vec2(0.93, 0.37), vec2(-0.37, 0.93)) * k; float win = smoothstep(1.15, 0.80, length(k * k)) * smoothstep(0.0, 0.05, lu - e.y); vec2 k2 = (e - vec2(0.15, -0.13) - vt.xy * 0.10) / vec2(0.075, 0.030); win += 0.16 * smoothstep(1.1, 0.4, length(k2)) * smoothstep(0.0, 0.05, e.y - ll);
	ALBEDO = c * occ * vec3(0.70, 0.70, 0.55); EMISSION = c * c * glow * occ * (1.0 - pu) + vec3(1.0, 0.97, 0.90) * win * 0.95; ROUGHNESS = 0.055; SPECULAR = 0.62; AO = occ; AO_LIGHT_AFFECT = 0.55;
}
void light() {
	// iris: light enters at one side and collects on the far side
	float nl = clamp(dot(NORMAL, LIGHT) * 0.75 + 0.25, 0.0, 1.0); vec3 l = LIGHT - NORMAL * dot(NORMAL, LIGHT); float c = clamp(-dot(l, normalize(VIEW + vec3(0.0001))) * 0.5 + 0.5, 0.0, 1.0);
	DIFFUSE_LIGHT += LIGHT_COLOR * mix(0.35, 1.0, ATTENUATION) * (nl * 0.85 + c * nl * 0.5) / 3.14159;
	vec3 h = normalize(LIGHT + VIEW); float d = clamp(dot(NORMAL, h), 0.0, 1.0); float s = smoothstep(0.9930, 0.9975, d) * 5.0 + pow(d, 220.0) * 0.8; SPECULAR_LIGHT += LIGHT_COLOR * s * 0.16 * clamp(ATTENUATION + 0.25, 0.0, 1.0);
}

shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
// Takes the place of the background for a moment. mode 0: an ultimate starts, light runs past in the dark. mode 1: the last hit, the core behind the contact point turns loose.
// All tones are close to each other: the fighters stay the brightest thing, and stripes stay harmless.
uniform int mode = 0; uniform vec2 centre = vec2(0.0); uniform float aspect = 1.7778; uniform float t = 0.0; uniform float reveal = 1.0; uniform float hole = 0.0; uniform float turn = 0.0;
uniform vec3 c0 = vec3(0.094, 0.035, 0.196); uniform vec3 c1 = vec3(0.165, 0.071, 0.310); uniform vec3 c2 = vec3(0.290, 0.150, 0.470); uniform vec3 c3 = vec3(1.0, 0.76, 0.13); uniform vec3 c4 = vec3(0.42, 0.24, 0.62);
varying vec2 v_p;
float h1(float n){ return fract(sin(n * 91.345 + 7.13) * 47453.55); }
void vertex(){ v_p = (UV - 0.5) * vec2(aspect, -1.0) * 1.12; }
vec2 rot(vec2 p, float a){ float c = cos(a), s = sin(a); return vec2(c * p.x + s * p.y, -s * p.x + c * p.y); }
float streaks(float a, float r, float n, float s, float speed){
	float id = floor(a * n); float f = abs(fract(a * n) - 0.5) * 2.0; float k = h1(id + s); if (k < 0.45) return 0.0;
	float ph = fract(h1(id * 1.7 + s) + t * speed * (0.7 + 0.6 * k)); float r0 = 0.20 + ph * 1.5; float l = 0.18 + 0.55 * h1(id + s * 2.0); float q = clamp((r - r0) / l, 0.0, 1.0); if (r < r0 || r > r0 + l) return 0.0;
	float w = (0.30 + 0.45 * k) * (q < 0.75 ? q / 0.75 : (1.0 - q) / 0.25); return step(f, w);
}
void fragment(){
	vec2 d = v_p - centre; float r = length(d); float a = atan(d.y, d.x) / 6.2831853 + 0.5; vec3 c = c0;
	if (mode == 0) {
		float n = 18.0; float aa = a + t * 0.004; float id = mod(floor(aa * n), n); float f = abs(fract(aa * n) - 0.5) * 2.0; if (f < 0.35 + 0.55 * h1(id)) c = c1;
		if (streaks(a, r, 60.0, 11.0, 0.085) > 0.5) c = c2; if (streaks(a, r, 34.0, 3.0, 0.12) > 0.5) c = c4; if (streaks(a, r, 90.0, 29.0, 0.10) > 0.5 && h1(floor(a * 90.0)) > 0.86) c = c3 * vec3(0.92, 0.74, 0.6);
		float sp = 0.17 * (1.0 + 0.34 * abs(fract(a * 13.0 + 0.2 * h1(floor(t))) - 0.5) * 2.0); if (r < sp) c = c4; if (r < sp * 0.86) c = c2;
	} else {
		float n = 22.0; float id = floor(a * n); float f = abs(fract(a * n) - 0.5) * 2.0; if (f < 0.30 + 0.5 * h1(id)) c = c1;
		vec2 q = rot(d, turn); float k = atan(q.y, q.x) / 6.2831853 + 0.5; float cut = abs(fract(k * 11.0) - 0.5) * 2.0; float h = r / (1.0 + 0.34 * cut * (0.35 + 0.65 * h1(floor(k * 11.0))));      // a core that is about to go: an uneven crown of points round a disc
		if (h < 0.400) c = c1; if (h < 0.372) c = c2; if (r < 0.330) c = c4 * 0.92; if (r < 0.305) c = c2 * 1.08; if (length(d - vec2(-0.03, 0.05)) < 0.215) c = mix(c2, c4, 0.45);
		vec2 o = rot(d, 0.42 - 0.02 * t) * vec2(1.0, 3.3); float orb = abs(length(o) - 0.66); if (orb < 0.010 && (r > 0.33 || o.y < 0.0)) c = c4 * 1.12;                                  // one thin orbit, in front below, behind above
		vec2 z = sqrt(abs(q) / 0.27); if (z.x + z.y < 1.0) c = c4 * 1.10;                                // the star in its middle
		float ring = h - 0.47 - 0.022 * t; if (ring > 0.0 && ring < max(0.0, 0.03 - 0.0022 * t)) c = c3 * vec3(0.85, 0.66, 0.55);
	}
	float sp2 = 1.0 + 0.30 * (abs(fract(a * 19.0) - 0.5) * 2.0) * (0.6 + 0.8 * h1(floor(a * 19.0))); float rr = r / sp2; float R = reveal * 1.5; float al = 1.0;
	if (rr > R) al = 0.0; else if (rr > R - 0.018 && reveal < 0.99) c = c3; else if (rr > R - 0.045 && reveal < 0.99) c = vec3(1.0, 0.98, 0.9);
	float H = hole * 1.5; if (hole > 0.0) { if (rr < H) al = 0.0; else if (rr < H + 0.022) c = c3; }
	ALBEDO = c; ALPHA = al;
}

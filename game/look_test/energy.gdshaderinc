// One recipe for all fire of the star shards: white-hot heart, coloured body with bright threads, a darker torn edge that moves, a soft end. Used by plasma.gdshader (boot of Skip, tank of Humph) and by the aura of High Five.
float eh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float en(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(eh(i), eh(i + vec2(1.0, 0.0)), f.x), mix(eh(i + vec2(0.0, 1.0)), eh(i + vec2(1.0, 1.0)), f.x), f.y); }
float ef(vec2 p) { return en(p) * 0.54 + en(p * 2.1 + 7.0) * 0.29 + en(p * 4.3 + 3.0) * 0.17; }
// p.y runs with the stream, p.x across it. dens 0 at the outline .. 1 in the heart; far 0 at the root .. 1 at the tip. Returns premultiplied colour and cover.
vec4 burn(vec2 p, float dens, float far, float t, vec3 c0, vec3 c1, vec3 c2) {
	vec2 bend = vec2(ef(p * vec2(1.6, 0.9) + vec2(3.0, -t * 0.8)), ef(p * vec2(1.4, 1.1) + vec2(8.0, -t * 0.7))) - 0.5;
	float tear = ef((p + bend * 0.55) * vec2(3.4, 1.5) + vec2(0.0, -t * 1.9)); float thread = ef((p + bend * 0.40) * vec2(9.0, 1.3) + vec2(5.0, -t * 2.6)); thread = pow(1.0 - abs(thread * 2.0 - 1.0), 5.0);
	thread = mix(thread, 0.32, smoothstep(0.30, 1.0, max(length(dFdx(p * vec2(9.0, 1.3))), length(dFdy(p * vec2(9.0, 1.3))))));      // seen from afar the threads are finer than a pixel: they melt into one tone instead of sparkling
	float r = dens + (tear - 0.52) * mix(0.35, 1.70, smoothstep(0.02, 0.75, far)) - 0.18 * far; float a = smoothstep(0.0, 0.42, r) * smoothstep(1.0, 0.70, far);
	float m = smoothstep(0.10, 0.60, r), h = smoothstep(0.78, 1.25, r - far * 1.10 + 0.12);
	vec3 c = mix(c0 * 0.55, c1 * 1.35, m) + c1 * thread * (0.35 + 1.5 * m) * (1.0 - h) + c2 * h * 2.8; float k = a * mix(0.62, 1.0, m);
	return vec4(c * k, k * mix(0.80, 0.45, m));
}

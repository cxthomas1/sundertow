shader_type spatial;
// star fuel in the tube: level stays flat to the ground, denser at the rim, brighter round the shard, small bubbles
render_mode blend_mix, cull_disabled, depth_draw_never, unshaded, shadows_disabled;
uniform vec3 c_deep : source_color = vec3(0.0, 0.42, 0.40);
uniform vec3 c_light : source_color = vec3(0.10, 0.95, 0.68);
uniform vec3 surface_point; uniform vec3 surface_up = vec3(0.0, 1.0, 0.0);
uniform vec3 shard_point; uniform float unit = 0.1; uniform float energy = 1.25;
varying vec3 v_w;
void vertex() { VERTEX -= NORMAL * 0.050; v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float hh(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	float d = dot(v_w - surface_point, surface_up) / unit + 0.012 * sin(UV.x * 50.0); if (d > 0.0) discard;
	float nv = abs(dot(normalize(NORMAL), VIEW)); float s = exp(-pow(length(v_w - shard_point) / unit / 0.55, 2.0));
	vec3 c = mix(c_deep, c_light, smoothstep(0.05, 0.9, nv) * 0.75 + 0.25 * smoothstep(-1.8, 0.0, d)); c += vec3(0.55, 1.0, 0.85) * s * 0.55;
	vec2 g = vec2(UV.x * 26.0, UV.y * 30.0 - TIME * 0.9); vec2 id = floor(g); vec2 f = fract(g) - 0.5 - (vec2(hh(id), hh(id + 9.0)) - 0.5) * 0.5; float rr = 0.10 + 0.16 * hh(id + 3.0); float b = hh(id + 21.0) > 0.80 ? smoothstep(rr, rr * 0.7, length(f)) - 0.7 * smoothstep(rr * 0.75, rr * 0.35, length(f)) : 0.0;
	c += vec3(0.6, 1.0, 0.9) * b * 0.6; float line = smoothstep(-0.075, -0.02, d); c = mix(c, vec3(0.75, 1.0, 0.92), line * 0.8);
	ALBEDO = c * energy; ALPHA = FRONT_FACING ? mix(0.92, 0.62, nv) : 0.85;
}

// Shared by all fighters. In a match a fighter is only some 200 pixels high: then the light must draw bigger shapes than in a portrait.
uniform float bold = 0.0; // 0 = portrait, 1 = seen from the distance of a match (ice_road.gd sets it from the camera)
uniform float far_k = 0.0; // 0 = usual distance, 1 = the widest picture of a match: the two edges of light grow
uniform vec3 key_dir = vec3(-0.38, 0.79, 0.49);
uniform vec3 edge_dir = vec3(0.80, 0.42, -0.62); uniform vec3 edge_col : source_color = vec3(0.56, 0.83, 1.0);      // cold, from behind on the right
uniform vec3 star_dir = vec3(-0.80, 0.42, -0.42); uniform vec3 star_col : source_color = vec3(1.0, 0.74, 0.42);      // gold, from the star behind on the left: this edge does the work of the old ink line
uniform float edge_gain = 1.0; uniform float star_gain = 1.0;
// The side turned away from the key light sinks a little: a clear big form.
float side_shade(vec3 nw, float nv) { float s = smoothstep(-0.55, 0.45, dot(nw, normalize(key_dir))); return mix(1.0, mix(0.58, 1.0, s), bold); }
// A gold edge on the side of the star, a cold one on the other. The further the camera, the broader and brighter.
vec3 edge_light(vec3 nw, float nv, float open) {
	float w = mix(2.8, 1.7, clamp(bold * 0.6 + far_k * 0.5, 0.0, 1.0)); float e = pow(1.0 - nv, w); float k = mix(0.35, 1.0, bold) * (1.0 + 0.8 * far_k);
	vec3 a = star_col * smoothstep(0.05, 0.70, dot(nw, normalize(star_dir))) * star_gain * 3.4, b = edge_col * smoothstep(0.10, 0.75, dot(nw, normalize(edge_dir))) * edge_gain * 1.3;
	return (a + b) * e * mix(0.5, 1.0, open) * k;
}

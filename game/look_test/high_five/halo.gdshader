shader_type spatial;
// The light that hangs in the air round the blade: one strip along the blade that always turns its flat side to the camera. Thick in the middle, nothing at its edge.
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled, skip_vertex_transform;
uniform vec3 col : source_color = vec3(1., .13, .30);
uniform float power = .95;
uniform float len = .456;   // length of the blade
uniform float wide = .13; // reach of the light
varying vec2 q;            // place in metres: along, across
varying float seen;        // length of the blade as the camera sees it
void vertex() {
	vec3 a = (MODELVIEW_MATRIX * vec4(0., 0., 0., 1.)).xyz, b = (MODELVIEW_MATRIX * vec4(0., 0., len, 1.)).xyz;
	vec3 d = b - a; vec3 v = normalize((a + b) * .5); vec3 dp = d - v * dot(d, v); seen = max(length(dp), .001); vec3 u = dp / seen, s = normalize(cross(u, v));
	q = vec2(mix(-wide, seen + wide, UV.x), (UV.y - .5) * 2. * wide);
	VERTEX = a + d * (q.x / seen) + s * q.y; VERTEX -= normalize(VERTEX) * .035; // a little towards the eye, so that it also lies over the edge of the blade
	 NORMAL = vec3(0., 0., 1.);
}
void fragment() {
	float x = max(max(-q.x + wide * .5, q.x - seen + wide * 1.0), 0.); // round ends
	float k = clamp(1. - length(vec2(x, q.y)) / wide, 0., 1.);
	ALBEDO = col * power * (k * k * .55 + pow(k, 5.) * .9);
}

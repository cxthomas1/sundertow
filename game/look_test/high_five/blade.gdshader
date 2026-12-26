shader_type spatial;
// The light sword. UV.x = distance to the outline in units of the drawing, UV.y = place along the blade.
render_mode unshaded, cull_back, shadows_disabled;
uniform vec3 edge_col : source_color = vec3(1., .10, .27);
uniform float power = 2.6; uniform float bold = 0.0;
void fragment() {
	float d = UV.x, nv = clamp(dot(normalize(NORMAL), VIEW), 0., 1.);
	float w = max(fwidth(d), .001);
	float k0 = mix(.19, .23, bold); float core = smoothstep(k0 - w, k0 + .12 + w, d) * mix(1.0, 0.75, bold), mid = smoothstep(.03, .15, d);      // a narrow white thread in a coral blade, as drawn
	float flow = .94 + .06 * sin(UV.y * 60. - TIME * 24.) * sin(UV.y * 23. - TIME * 15.);
	vec3 c = mix(edge_col * 1.15, mix(edge_col, vec3(1., .42, .52), .55) * 1.35, mid);
	c = mix(c, vec3(1., .95, .93), core);
	float hilt = smoothstep(.0, .05, UV.y);
	ALBEDO = c * mix(1.0, power, core) * flow * mix(1.6, 1., hilt);
}

shader_type spatial;
// Five thin lines of light that the lamps of the crest leave behind in a dash.
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
uniform vec3 col : source_color = vec3(1.);
uniform float power = 1.0;
void fragment() {
	float y = abs(UV.y - .5) * 2., w = mix(.95, .30, UV.x);
	float a = smoothstep(w, w * .35, y) * pow(1. - UV.x, 1.3) * smoothstep(0., .03, UV.x);
	ALBEDO = (col * a + vec3(1.) * smoothstep(w * .35, 0., y) * pow(1. - UV.x, 4.) * .5) * power;
}

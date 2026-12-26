shader_type spatial;
#include "res://look_test/fighter.gdshaderinc"
// The visor: dark glass. The two eyes lie a hand's breadth behind it (parallax), so they move against the frame when he turns.
render_mode cull_back, specular_schlick_ggx;
uniform sampler2D t_eye : filter_linear_mipmap, repeat_disable; // r = distance to the eye outline (.5 = edge), g = brow side shade
uniform sampler2D t_sky : filter_linear_mipmap, repeat_enable;
uniform float depth = .16;
uniform float power = 1.9;
uniform vec3 eye_col : source_color = vec3(1., .90, .74);
uniform vec3 halo_col : source_color = vec3(1., .24, .42);
vec3 pano(vec3 d, float lod) { return textureLod(t_sky, vec2(atan(d.x, -d.z) * .1591549 + .5, acos(clamp(d.y, -1., 1.)) * .3183099), lod).rgb; }
void fragment() {
	vec3 n = normalize(NORMAL), t = normalize(TANGENT), b = normalize(cross(n, t));
	b *= sign(dot(b, (VIEW_MATRIX * MODEL_MATRIX * vec4(0., 1., 0., 0.)).xyz) + 1e-4);
	float nv = clamp(dot(n, VIEW), 0.05, 1.);
	vec3 v = refract(-VIEW, n, .72);
	vec2 off = vec2(dot(v, t), -dot(v, b)) / max(-dot(v, n), .3) * depth;
	float d = texture(t_eye, UV + off * vec2(1., 1.)).r, d2 = texture(t_eye, UV + off * 2.1).r;
	float g = mix(0.075, 0.15, bold), w = max(fwidth(d) * 0.9, .022);      // seen from afar the band of light is broader, and its edge is as soft as the pixels need: a thin hard one broke into white steps that looked like teeth
	float core = smoothstep(.505 - g - w, .505 - g + w, d), hal = smoothstep(.12, .52, d), deep = smoothstep(.05, .5, d2);
	float hot = smoothstep(.51 - g, .64 - g, d);
	float f = .05 + .95 * pow(1. - nv, 5.);
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.)).xyz;
	ALBEDO = vec3(.006, .006, .02);
	ROUGHNESS = .06; METALLIC = 0.; SPECULAR = .6;
	EMISSION = halo_col * hal * hal * .22 + halo_col * deep * .05 + mix(mix(halo_col, eye_col, mix(.45, .30, bold)), eye_col, hot) * core * mix(power, power * .72, bold) * (.6 + .4 * nv);
	EMISSION += vec3(.010, .014, .05) * nv + pano(r, 3.) * f * .7;
}

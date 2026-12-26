shader_type spatial;
// Round landing plate for the test pictures: satin metal, a ring of light, soft contact shadow under both feet.
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
uniform sampler2D t_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D t_orm : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D t_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 ring : source_color = vec3(.62, .84, 1.);
uniform float ring_power = 2.4;
uniform vec4 foot[4]; // x, z, direction, on
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment() {
	vec2 u = wp.xz / 5.2 + .5;
	float top = step(.5, normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.)).xyz).y);
	vec4 a = texture(t_albedo, u), o = texture(t_orm, u);
	float occ = 1.;
	for (int i = 0; i < 4; i++) { vec2 d = wp.xz - foot[i].xy; float c = cos(foot[i].z), s = sin(foot[i].z); d = vec2(c * d.x - s * d.y, s * d.x + c * d.y); d -= vec2(0., .065); float k = length(max(abs(d) - vec2(.03, .13), 0.)); occ *= 1. - foot[i].w * (.88 * exp(-k * k / .0028) + .42 * exp(-k * k / .035)) * .95; }
	a.a = max(a.a - .1, 0.) / .9;
	vec3 vn = normalize((VIEW_MATRIX * vec4(0., 1., 0., 0.)).xyz), vx = normalize((VIEW_MATRIX * vec4(1., 0., 0., 0.)).xyz), vz = normalize((VIEW_MATRIX * vec4(0., 0., 1., 0.)).xyz);
	vec2 q = texture(t_normal, u).rg * 2. - 1.;
	if (top > .5) NORMAL = normalize(vn + vx * q.x - vz * q.y);
	ALBEDO = mix(vec3(.10, .11, .20), a.rgb, top); AO = o.r * occ * .62; AO_LIGHT_AFFECT = .9; ROUGHNESS = mix(.4, o.g, top); METALLIC = mix(.6, o.b, top);
	EMISSION = ring * a.a * ring_power * top + ring * (1. - top) * smoothstep(-.02, -.012, wp.y) * 1.6;
}

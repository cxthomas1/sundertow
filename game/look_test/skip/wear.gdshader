shader_type spatial;
// Clothes, leather, armour, gloves with bare fingers: one material for all, told apart by the textures.
// albedo.a = glow, normal.b = kind (0 hard, 0.5 cloth with a soft sheen, 1 skin), orm = occlusion, roughness, metal. vertex colour r = shade of the whole figure in this pose.
render_mode cull_disabled;
#include "res://look_test/fighter.gdshaderinc"
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D weave_tex : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D lining_tex : source_color, hint_default_black, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float weave_scale = 60.0;
uniform float weave = 0.5;
uniform float glow = 1.7;
uniform bool lined = false;
uniform float level = 0.78; // the arena light turns anything above 0.8 into flat white
varying float kind; varying float shade;
void fragment() {
	vec4 a = texture(albedo_tex, UV); vec3 n = texture(normal_tex, UV).xyz; vec3 o = texture(orm_tex, UV).rgb; kind = n.z;
	vec2 xy = n.xy * 2.0 - 1.0; float cloth = smoothstep(0.3, 0.45, kind) * (1.0 - smoothstep(0.55, 0.8, kind)); vec3 w = texture(weave_tex, UV * weave_scale).xyz; xy += (w.xy * 2.0 - 1.0) * weave * cloth;
	float z = sqrt(clamp(1.0 - dot(xy, xy), 0.05, 1.0)); vec3 c = a.rgb;
	if (lined && !FRONT_FACING) { c = texture(lining_tex, UV * 2.6).rgb; xy *= vec2(-1.0, 1.0); o = vec3(1.0, 0.62, 0.0); }
	c *= mix(1.0, 0.80 + 0.20 * w.z, cloth);
	NORMAL = normalize(normalize(TANGENT) * xy.x + normalize(BINORMAL) * xy.y + normalize(NORMAL) * z);
	float pearl = smoothstep(0.05, 0.10, kind) * smoothstep(0.24, 0.16, kind); float nv0 = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0); c *= mix(vec3(1.0), mix(vec3(0.80, 0.90, 1.08), vec3(1.05, 1.0, 0.97), smoothstep(0.15, 0.85, nv0)), pearl); // mother of pearl: warm to the eye, blue at the turning edge
	ALBEDO = c * level * mix(vec3(1.0), vec3(0.93, 0.855, 0.815), smoothstep(0.8, 0.98, kind)); shade = o.r * COLOR.r; ROUGHNESS = o.g; METALLIC = o.b; AO = o.r * COLOR.r; AO_LIGHT_AFFECT = 0.30; SPECULAR = mix(0.5, 0.35, cloth); EMISSION = a.rgb * a.a * glow; vec3 nw_ = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; float nv_ = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float ss_ = side_shade(nw_, nv_); ALBEDO *= ss_; AO *= ss_; EMISSION += edge_light(nw_, nv_, shade) * mix(c, vec3(1.0), 0.35);
}
void light() {
	float behind = smoothstep(0.15, 0.6, dot(LIGHT, -VIEW)); float edge = mix(1.0, smoothstep(0.35, 0.92, 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0)), behind); // lamps from behind cast no shadow here: let them reach the outline only
	edge *= mix(1.0, smoothstep(0.30, 0.75, shade), behind);
	float nl = dot(NORMAL, LIGHT), nv = clamp(dot(NORMAL, VIEW), 0.04, 1.0), n1 = clamp(nl, 0.0, 1.0); vec3 h = normalize(LIGHT + VIEW); float nh = clamp(dot(NORMAL, h), 0.0, 1.0), vh = clamp(dot(VIEW, h), 0.0, 1.0);
	float skin = smoothstep(0.8, 0.98, kind); vec3 wr = mix(vec3(0.03), vec3(0.17, 0.08, 0.055), skin); vec3 d = clamp((vec3(nl) + wr) / ((1.0 + wr) * (1.0 + wr * 0.5)), 0.0, 1.0);
	DIFFUSE_LIGHT += d * edge * ATTENUATION * LIGHT_COLOR / PI * (1.0 - METALLIC);
	float r = ROUGHNESS * ROUGHNESS; float s = nh * nh * (r * r - 1.0) + 1.0; float dd = r * r / (PI * s * s); float k = r * 0.5; float vis = 0.25 / ((nv * (1.0 - k) + k) * (n1 * (1.0 - k) + k));
	vec3 f0 = mix(vec3(0.04), ALBEDO, METALLIC); vec3 f = f0 + (1.0 - f0) * pow(1.0 - vh, 5.0);
	float cloth = clamp(1.0 - abs(kind - 0.5) * 5.0, 0.0, 1.0); float sh = pow(1.0 - nv, 3.0) * cloth * 0.30; // fibres catch light at the rim
	SPECULAR_LIGHT += (dd * vis * f * (1.0 - cloth * 0.6) + sh * ALBEDO) * n1 * ATTENUATION * LIGHT_COLOR * edge;
}

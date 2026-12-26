shader_type spatial;
// Armour of HIGH FIVE: coloured base coat (partly metal) under a clear coat, bare metal, rubber and light, all in one surface and three pictures.
// The clear coat takes its mirror picture from the sky panorama, because the Compatibility renderer gives a clear coat only the direct light.
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
#include "res://look_test/fighter.gdshaderinc"
uniform sampler2D t_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_disable; // rgb colour, a clear coat
uniform sampler2D t_orm : filter_linear_mipmap_anisotropic, repeat_disable;                  // occlusion, roughness, metal, light
uniform sampler2D t_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D t_sky : filter_linear_mipmap, repeat_enable;                                // the panorama that also lights the scene
uniform float coat_gain = 1.3;
uniform float glow = 3.0;
uniform float bump = 1.0;
uniform vec3 rim_dir = vec3(.8, .35, -.5);
uniform vec3 rim_col : source_color = vec3(.56, .88, 1.);
uniform float rim = .95;
uniform float level = 1.0;    // how light the paint is, for arenas with much light
uniform float depth = 0.0;    // 0 to 1: seams, undersides and the side away from the light sink deeper
vec3 pano(vec3 d, float lod) { return textureLod(t_sky, vec2(atan(d.x, -d.z) * .1591549 + .5, acos(clamp(d.y, -1., 1.)) * .3183099), lod).rgb; }
void fragment() {
	vec4 a = texture(t_albedo, UV), o = texture(t_orm, UV);
	a.a = max(a.a - .1, 0.) / .9;
	vec2 q = (texture(t_normal, UV).rg * 2. - 1.) * bump;
	vec3 ng = normalize(NORMAL), n = normalize(TANGENT * q.x + BINORMAL * q.y + ng * sqrt(max(1. - dot(q, q), .04)));
	n = normalize(n + VIEW * max(.10 - dot(n, VIEW), 0.)); // at the outline a normal may look away from the eye: that gave white dots
	vec3 nc = normalize(mix(ng, n, .55));
	float nv = clamp(dot(nc, VIEW), 0., 1.), f = a.a * (.17 + .55 * pow(1. - max(nv, .04), 5.));
	// a normal that turns faster than the pixels can follow becomes roughness: no sparkling lines
	vec3 dx = dFdx(n), dy = dFdy(n); float var = min(.5 * (dot(dx, dx) + dot(dy, dy)), .22);
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, nc), 0.)).xyz, nw = (INV_VIEW_MATRIX * vec4(nc, 0.)).xyz;
	float lod = clamp(log2(1. + length(fwidth(r)) * 160.), .6, 5.);
	float so = clamp(pow(nv + o.r, 2.) - 1. + o.r, 0., 1.);
	float down = clamp(.5 - .5 * (INV_VIEW_MATRIX * vec4(n, 0.)).y, 0., 1.);
	ALBEDO = mix(a.rgb, a.rgb * a.rgb * 1.15, .35 * depth) * level * (1. - f) * (1. - .75 * smoothstep(.12, .5, o.a));
	NORMAL = n;
	AO = mix(o.r, o.r * o.r * (1. - .55 * down), depth); AO_LIGHT_AFFECT = .5;
	ROUGHNESS = sqrt(clamp(o.g * o.g + var, 0., 1.)); METALLIC = o.b; SPECULAR = .5 * smoothstep(-.02, .16, dot(ng, VIEW));
	CLEARCOAT = a.a * smoothstep(.02, .22, dot(ng, VIEW)); CLEARCOAT_ROUGHNESS = .12;
	float e = min(pow(1. - nv, 3.2), .55) * smoothstep(.0, .06, nv) * smoothstep(-.15, .75, dot(nw, normalize(rim_dir))) * o.r;
	EMISSION = min(pano(r, lod), vec3(2.6)) * f * so * coat_gain + rim_col * mix(a.rgb, vec3(1.), .35) * e * rim + a.rgb * o.a * o.a * glow; vec3 nw_ = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; float nv_ = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float ss_ = side_shade(nw_, nv_); ALBEDO *= ss_; AO *= ss_; EMISSION += edge_light(nw_, nv_, o.r) * mix(a.rgb, vec3(1.0), 0.45);
}

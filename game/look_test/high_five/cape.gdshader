shader_type spatial;
// Woven half cape: blue outside, coral inside, cream border. Light from behind shines through and takes the colour of the lining.
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://look_test/fighter.gdshaderinc"
uniform sampler2D t_weave : filter_linear_mipmap_anisotropic, repeat_enable; // rg relief, b height of the thread
uniform sampler2D t_sky : filter_linear_mipmap, repeat_enable;
uniform vec3 outer : source_color = vec3(.090, .150, .50);
uniform vec3 inner : source_color = vec3(.80, .150, .290);
uniform vec3 border : source_color = vec3(.95, .92, .86);
uniform vec3 through : source_color = vec3(1., .26, .35);
uniform float weave = 1.1;
uniform float relief = .8;
uniform float light_through = .30;
uniform vec3 rim_dir = vec3(.8, .35, -.5);
uniform vec3 rim_col : source_color = vec3(.56, .88, 1.);
varying vec4 vc;
void vertex() { vc = COLOR; }
void fragment() {
	vec3 w = texture(t_weave, UV * weave).rgb;
	float far = clamp(1.25 - fwidth(UV.x + UV.y) * weave * 16. * 1.6, 0., 1.); // the threads fade before they get smaller than a pixel
	w = mix(vec3(.5, .5, .62), w, far);
	vec2 q = (w.rg * 2. - 1.) * relief;
	float side = FRONT_FACING ? 1. : -1.;
	vec3 n = normalize(NORMAL + TANGENT * q.x * side + BINORMAL * q.y);
	float e = min(vc.g, vc.b), px = fwidth(e) + .0005;
	float trim = 1. - smoothstep(.070 - px, .070 + px, e);
	float seam = 1. - smoothstep(.003, .006 + px, abs(e - .078));
	float fold = clamp(vc.r, 0., 1.); fold = FRONT_FACING ? fold : 1. - fold;
	float occ = mix(.16, 1., smoothstep(.22, .66, fold)) * (1. - .55 * clamp(seam, 0., 1.));
	vec3 c = mix(FRONT_FACING ? outer : inner, border, trim);
	c *= (.70 + .45 * w.b) * mix(.55, 1.08, smoothstep(.20, .75, fold)); // the depth of a fold is in the dye too: it holds in every light
	ALBEDO = c; NORMAL = n; AO = occ; AO_LIGHT_AFFECT = .9;
	ROUGHNESS = mix(.78, .62, trim); METALLIC = 0.; SPECULAR = .32;
	BACKLIGHT = through * light_through * (1. - .75 * trim) * (.75 + .25 * w.b);
	float nv = clamp(dot(n, VIEW), 0., 1.);
	vec3 nw = (INV_VIEW_MATRIX * vec4(n, 0.)).xyz;
	float ss_ = side_shade(nw, nv); ALBEDO *= ss_; AO *= ss_;
	// the cloth has no light of its own: only a thin edge from the lamp behind, and what shines through (BACKLIGHT)
	EMISSION = rim_col * mix(c, vec3(1.), .20) * pow(1. - nv, 4.) * smoothstep(.0, .8, dot(nw, normalize(rim_dir))) * .30 * occ + edge_light(nw, nv, occ) * c * .8;
}

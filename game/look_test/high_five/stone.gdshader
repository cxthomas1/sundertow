shader_type spatial;
// The star shard: a cut stone with its own light. Facets come from the geometry, a second set of facets shines up from inside.
render_mode cull_back, specular_schlick_ggx;
uniform sampler2D t_sky : filter_linear_mipmap, repeat_enable;
uniform float power = 1.0;
varying vec3 lp;
vec3 pano(vec3 d, float lod) { return textureLod(t_sky, vec2(atan(d.x, -d.z) * .1591549 + .5, acos(clamp(d.y, -1., 1.)) * .3183099), lod).rgb; }
void fragment() {
	vec3 n = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	n *= sign(dot(n, NORMAL));
	n = normalize(mix(n, NORMAL, .25));
	vec2 p = (UV - .5) * vec2(1., 1.) * 2.;
	float nv = clamp(dot(n, VIEW), 0., 1.), rr = length(p * vec2(1.05, .95));
	vec3 rf = refract(-VIEW, n, .6);
	float ang = atan(p.y + rf.y * .5, p.x + rf.x * .5);
	float fac = abs(fract(ang * .4774648 + .25) - .5) * 2.;
	float heart = smoothstep(.55, .0, length(p + rf.xy * .35));
	vec3 deep = vec3(.72, .02, .11), mid = vec3(1., .10, .24), hot = vec3(1., .72, .74);
	vec3 c = mix(deep, mid, smoothstep(.05, .9, fac) * .7 + nv * .3);
	c = mix(c, hot, heart * heart);
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.)).xyz;
	ALBEDO = c * .35; ROUGHNESS = .08; SPECULAR = .9; METALLIC = 0.;
	EMISSION = c * (0.9 + 2.6 * heart * heart) * power + pano(r, 0.) * (.08 + .92 * pow(1. - nv, 4.)) * .8;
}

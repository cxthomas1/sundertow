shader_type sky;
// test studio in space: deep blue above, a warm bright planet below left as bounce, one large soft light
uniform float power = 1.0;
void sky() {
	vec3 d = EYEDIR; vec3 c = mix(vec3(0.16, 0.15, 0.26), vec3(0.22, 0.30, 0.52), smoothstep(-0.6, 0.9, d.y));
	c += vec3(0.95, 0.62, 0.42) * 0.55 * smoothstep(0.15, 0.95, dot(d, normalize(vec3(-0.4, -0.75, 0.35))));
	c += vec3(1.0, 0.95, 0.88) * 2.6 * smoothstep(0.80, 0.96, dot(d, normalize(vec3(-0.62, 0.62, 0.60))));
	c += vec3(0.60, 0.82, 1.0) * 1.8 * smoothstep(0.86, 0.97, dot(d, normalize(vec3(0.85, 0.25, -0.45))));
	COLOR = c * power;
}

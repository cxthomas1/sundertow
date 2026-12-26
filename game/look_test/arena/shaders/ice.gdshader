shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;
// A piece of the ring close by: frosted outside, blue and deep inside, light comes through the thin edges, single faces flash.
uniform sampler2D surf : filter_linear_mipmap_anisotropic, repeat_enable; uniform vec3 star_dir = vec3(-0.5, 0.2, -0.85); uniform float through = 1.0; uniform vec3 haze : source_color = vec3(0.22, 0.20, 0.48); uniform float haze_k = 0.0; uniform float spin = 0.0;
varying vec3 l_p; varying vec3 l_n; varying float v_id; varying vec3 w_n;
mat3 turn(vec3 a, float t){ float c = cos(t), s = sin(t), o = 1.0 - c; return mat3(vec3(o*a.x*a.x+c, o*a.x*a.y+a.z*s, o*a.z*a.x-a.y*s), vec3(o*a.x*a.y-a.z*s, o*a.y*a.y+c, o*a.y*a.z+a.x*s), vec3(o*a.z*a.x+a.y*s, o*a.y*a.z-a.x*s, o*a.z*a.z+c)); }
void vertex(){ v_id = INSTANCE_CUSTOM.x; l_p = VERTEX; l_n = NORMAL; mat3 m = turn(normalize(vec3(sin(v_id * 51.0), 1.0, cos(v_id * 37.0))), spin * (0.4 + v_id) + v_id * 40.0); VERTEX = m * VERTEX; NORMAL = m * NORMAL; w_n = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment(){
	vec3 w = pow(abs(l_n), vec3(6.0)); w /= w.x + w.y + w.z; float k = 0.42; vec4 s = texture(surf, l_p.zy * k + v_id) * w.x + texture(surf, l_p.xz * k + v_id) * w.y + texture(surf, l_p.xy * k + v_id) * w.z;
	vec3 vn = normalize(NORMAL + (vec3(s.rg - 0.5, 0.0)) * 0.9); NORMAL = vn; float mu = clamp(dot(vn, VIEW), 0.0, 1.0); vec3 wv = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float deep = clamp(length(l_p) - 0.55, 0.0, 1.0); vec3 col = mix(vec3(0.52, 0.61, 0.73), vec3(0.92, 0.93, 0.95), smoothstep(0.28, 0.70, s.a)); col = mix(col, vec3(0.93, 0.97, 1.0), smoothstep(0.15, 0.9, w_n.y) * 0.45);
	float back = pow(clamp(dot(-wv, normalize(star_dir)) * 0.5 + 0.5, 0.0, 1.0), 3.0); float thin = pow(1.0 - mu, 1.6); vec3 sss = mix(vec3(0.24, 0.46, 0.90), vec3(1.0, 0.74, 0.46), thin * 0.75) * (0.10 + thin * 0.95) * back * smoothstep(-0.6, 0.6, dot(w_n, normalize(star_dir)) + 0.35) * through;
	vec2 cell = floor(l_p.xy * 34.0) + floor(l_p.zx * 29.0); float h = fract(sin(dot(cell, vec2(12.9898, 78.233)) + v_id * 9.0) * 43758.5453); float flash = step(0.985, h) * pow(clamp(dot(reflect(-wv, w_n), normalize(star_dir + vec3(h - 0.5, h * 0.7 - 0.35, 0.0))) , 0.0, 1.0), 6.0);
	ALBEDO = mix(col, haze, haze_k) * (1.0 - 0.72 * haze_k); METALLIC = 0.0; SPECULAR = 0.45; ROUGHNESS = clamp(0.30 + (s.b - 0.5) * 0.9, 0.08, 0.9); EMISSION = mix(sss * 0.9 + vec3(1.0, 0.92, 0.80) * flash * 5.0 + vec3(0.03, 0.08, 0.20) * (1.0 - deep), haze * 0.5, haze_k);
}

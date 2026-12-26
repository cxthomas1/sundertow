shader_type spatial;
// test stand: hull plates, soft dark spot where the fighter hovers
uniform sampler2D t_deck : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D t_n : filter_linear_mipmap_anisotropic, repeat_enable; uniform vec4 spot = vec4(0.0, 0.0, 0.7, 0.45); varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { vec2 p = w.xz * 0.55; vec4 d = texture(t_deck, p); vec2 n = texture(t_n, p).xy * 2.0 - 1.0; float up = step(0.5, (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y); NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * vec3(n.x, 0.0, n.y) * 0.5 * up); float r = length(w.xz); float ring = smoothstep(0.012, 0.004, abs(r - 2.05)); float s = 1.0 - spot.w * exp(-dot(w.xz - spot.xy, w.xz - spot.xy) / (spot.z * spot.z));
	ALBEDO = mix(d.rgb * vec3(0.62, 0.60, 0.56), vec3(0.42, 0.40, 0.40), smoothstep(2.10, 2.12, r) * 0.9) ; ROUGHNESS = d.a * d.a * 1.1 + 0.05; METALLIC = 0.55 * (1.0 - smoothstep(2.10, 2.12, r)); AO = s; AO_LIGHT_AFFECT = 0.6; EMISSION = vec3(1.0, 0.86, 0.62) * ring * up * 1.6; }

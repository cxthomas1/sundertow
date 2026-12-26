shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
// Dust that the blow throws up: dark and blue outside, lit from the flash inside. INSTANCE_CUSTOM: x number, y how near the flash is.
uniform sampler2D surf : filter_linear_mipmap, repeat_enable; uniform vec3 color : source_color = vec3(1.0, 0.42, 0.40); varying vec2 v_c;
void vertex(){ v_c = INSTANCE_CUSTOM.xy; }
void fragment(){ vec2 p = UV * 2.0 - 1.0; float r = length(p); float n = texture(surf, UV * 0.16 + v_c.x * 3.7).a * 0.75 + texture(surf, UV * 0.45 + v_c.x * 1.3).a * 0.25; float d = smoothstep(1.0, 0.0, r + (0.5 - n) * 1.1); vec2 g = vec2(texture(surf, UV * 0.16 + v_c.x * 3.7 + vec2(0.02, 0.0)).a - texture(surf, UV * 0.16 + v_c.x * 3.7 - vec2(0.02, 0.0)).a, 0.0); float l = clamp(0.5 - p.y * 0.5 + g.x * 3.0, 0.0, 1.0); ALBEDO = mix(vec3(0.13, 0.12, 0.26), vec3(0.62, 0.62, 0.80), l * 0.75) + color * v_c.y * (0.15 + 1.1 * l * n) * 0.75; ALPHA = d * 0.55; }

shader_type spatial;
render_mode cull_disabled, alpha_to_coverage, shadows_disabled;
uniform sampler2D strands : hint_default_white, repeat_disable, filter_linear_mipmap_anisotropic;
uniform vec3 color : source_color = vec3(0.16, 0.095, 0.065);
void fragment() { vec4 s = texture(strands, UV); ALBEDO = color; ROUGHNESS = 0.6; SPECULAR = 0.2; ALPHA = s.a; ALPHA_SCISSOR_THRESHOLD = 0.35; ALPHA_ANTIALIASING_EDGE = 0.25; ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(strands, 0)); }

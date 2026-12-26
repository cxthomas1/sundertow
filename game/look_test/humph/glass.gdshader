shader_type spatial;
// only the reflections of the tube, added on top of what is inside
render_mode blend_add, cull_back, depth_draw_never, shadows_disabled, specular_schlick_ggx;
void fragment() { float f = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 3.0); ALBEDO = vec3(0.0); METALLIC = 0.0; SPECULAR = 0.9; ROUGHNESS = 0.05; EMISSION = vec3(0.30, 0.62, 0.60) * f * 0.35; }

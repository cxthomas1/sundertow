shader_type spatial;
// plain check material: vertex colour, occlusion in alpha
render_mode cull_disabled;
void fragment() { ALBEDO = COLOR.rgb; AO = COLOR.a; AO_LIGHT_AFFECT = 0.5; ROUGHNESS = 0.6; }

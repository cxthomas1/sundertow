shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Splinters of star crystal that fly off: real little stones with facets, light inside, white where they are hot. INSTANCE_CUSTOM.x = heat
uniform vec3 color : source_color = vec3(0.12, 0.42, 1.0); varying flat float heat;
void vertex(){ heat = INSTANCE_CUSTOM.x; }
void fragment(){ float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float f = pow(1.0 - nv, 2.5); ALBEDO = mix(vec3(0.05, 0.14, 0.42), vec3(0.45, 0.66, 0.95), nv * 0.6); ROUGHNESS = 0.10; SPECULAR = 0.8; METALLIC = 0.0; EMISSION = color * (0.20 + 1.1 * heat * nv) + vec3(0.8, 0.93, 1.0) * (pow(nv, 9.0) * heat * 2.6 + f * 0.25); }

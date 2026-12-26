shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
void fragment() { float f = abs(dot(normalize(NORMAL), VIEW)); ALBEDO = mix(vec3(0.25, 1.0, 0.78), vec3(1.0), smoothstep(0.2, 0.85, f)) * mix(1.6, 3.6, f); }

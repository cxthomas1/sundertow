shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add, depth_draw_never;
// Glowing chips that fly off: long thin cards, hot at the head, coloured at the tail. INSTANCE_CUSTOM.x = heat.
uniform vec3 color : source_color = vec3(1.0, 0.36, 0.30); uniform vec3 hot : source_color = vec3(1.0, 0.86, 0.62); varying float v_h;
void vertex(){ v_h = INSTANCE_CUSTOM.x; }
void fragment(){ float y = abs(UV.y * 2.0 - 1.0); float x = UV.x; float w = mix(0.15, 1.0, x); float a = smoothstep(w, 0.0, y) * smoothstep(0.0, 0.25, x) * smoothstep(1.0, 0.93, x); ALBEDO = mix(color * 2.6, hot * 4.0, pow(x, 6.0) * v_h) * a * (0.35 + v_h); }

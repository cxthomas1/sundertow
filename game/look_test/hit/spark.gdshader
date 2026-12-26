shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add, depth_draw_never;
// Sparks drawn as the eye sees them: a thread along the flight, white at the head, colour behind. INSTANCE_CUSTOM: x heat, y 0 = blue star light, 1 = warm chip of metal
uniform vec3 cool : source_color = vec3(0.14, 0.48, 1.0); uniform vec3 warm : source_color = vec3(1.0, 0.45, 0.14); varying flat vec2 v_h;
void vertex(){ v_h = INSTANCE_CUSTOM.xy; }
void fragment(){ float y = abs(UV.y * 2.0 - 1.0); float x = UV.x; float w = mix(0.12, 1.0, x * x); float a = pow(max(1.0 - y / w, 0.0), 1.5) * pow(x, 1.7) * smoothstep(1.0, 0.95, x); vec3 c = mix(cool, warm, v_h.y); ALBEDO = (c * 2.4 + vec3(1.0, 0.95, 0.9) * pow(x, 9.0) * 4.5) * a * v_h.x; }

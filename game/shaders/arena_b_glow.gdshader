shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
// Soft light round the lines: thin faces only. CUSTOM0 = 0 at the line to 1 outside, strength.
uniform float power = 1.0; varying vec2 v_u;
void vertex(){ v_u = CUSTOM0.xy; }
void fragment(){ float a = 1.0 - v_u.x; ALBEDO = vec3(1.0, 0.80, 0.47); ALPHA = a * a * v_u.y * power; }

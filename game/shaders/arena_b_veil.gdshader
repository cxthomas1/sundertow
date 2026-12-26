shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
#include "res://shaders/arena_b_ring.gdshaderinc"
// The thin inner edge of the ring: the only large thing one can see through.
void fragment(){ vec4 c = ice(v_q); ALBEDO = c.rgb; ALPHA = clamp(c.a * 1.05, 0.0, 0.62); }

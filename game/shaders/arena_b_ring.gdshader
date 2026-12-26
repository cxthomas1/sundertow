shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://shaders/arena_b_ring.gdshaderinc"
void fragment(){ ALBEDO = ice(v_q).rgb; }

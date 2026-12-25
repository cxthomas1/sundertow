shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
// Drawn effect cels: every triangle carries a tone slot in UV.x, the family table gives the final sRGB colour (rgb) and cover (a).
uniform vec4 pal[8];
varying flat int v_slot;
void vertex(){ v_slot = int(UV.x + 0.5); }
void fragment(){ vec4 c = pal[v_slot]; ALBEDO = c.rgb; ALPHA = c.a; }

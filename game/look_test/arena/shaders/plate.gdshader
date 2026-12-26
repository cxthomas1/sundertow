shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
#include "far.gdshaderinc"
// A picture taken from the eye of the game, laid back on what it shows. VERTEX is in radii of the planet, the eye stands at 0.
uniform sampler2D pic : source_color, filter_linear_mipmap, repeat_disable; uniform float f_px = 1766.26; uniform float gain = 1.0; uniform bool see_through = false; uniform vec3 tone = vec3(1.0); uniform vec3 haze : source_color = vec3(0.13, 0.13, 0.33); uniform float haze_k = 0.0; uniform float soft = 0.0;      // soft: which smaller copy of the picture is used, 0 = sharp
varying vec3 v_p;
void vertex(){ v_p = VERTEX; POSITION = far_clip(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX); }
void fragment(){ vec2 px = vec2(v_p.x, -v_p.y) / max(-v_p.z, 1e-3) * f_px + vec2(960.0, 540.0); vec2 u = (px + vec2(160.0, 90.0)) / vec2(2240.0, 1260.0); u.x = u.x < 0.0 ? -u.x : (u.x > 1.0 ? 2.0 - u.x : u.x); vec4 c = textureLod(pic, u, soft); float g = max(c.r, max(c.g, c.b)); ALBEDO = mix(c.rgb, haze, haze_k) * tone * gain * (1.0 + 1.2 * smoothstep(0.80, 1.0, g) * (1.0 - min(haze_k * 2.0, 1.0))); ALPHA = see_through ? c.a : 1.0; }

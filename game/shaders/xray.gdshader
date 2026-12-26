shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_never, depth_test_inverted, blend_mix;
stencil_mode read, compare_not_equal, 1;
// A fighter behind a platform, an awning or ivy: drawn through it in the colour of the player. Strong at the edge of every form, thin inside, with slanted cuts, so it reads as "behind".
uniform vec3 col = vec3(1.0, 0.35, 0.3); uniform bool part_off[96]; uniform float floor_y = -1000.0;
void vertex(){ if (part_off[int(CUSTOM0.w + 0.5)]) VERTEX = vec3(0.0); else { float dy = floor_y - (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; if (dy > 0.0) VERTEX += inverse(mat3(MODEL_MATRIX)) * vec3(0.0, dy, 0.0); } }
void fragment(){ float e = 1.0 - smoothstep(0.42, 0.50, NORMAL.z); float cut = step(0.5, fract((FRAGCOORD.x + FRAGCOORD.y) / 9.0)); ALBEDO = mix(col, col * 0.45, e * 0.6); ALPHA = mix(0.55 + 0.20 * cut, 0.95, e); }

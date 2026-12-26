shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
#include "res://shaders/arena_b.gdshaderinc"
// The thin light round the planet: one sharp line, then a glow that runs out. CUSTOM0 = height over the clouds, nearness to the star.
varying vec2 v_u;
void vertex(){ v_u = CUSTOM0.xy; POSITION = far_clip(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX); }
void fragment(){
	float e = v_u.x, n = v_u.y; float a = exp(-e / (0.016 + 0.026 * n)) * (0.36 + 0.55 * n) * smoothstep(0.085, 0.05, e); vec3 c = mix(vec3(0.345, 0.722, 1.0), vec3(1.0, 0.824, 0.627), n * 0.9);
	float l = 1.0 - st(0.0032 + 0.0050 * n, e); ALBEDO = mix(c, mix(vec3(0.749, 0.918, 1.0), vec3(1.0, 0.965, 0.878), n), l); ALPHA = max(a, l * (0.85 + 0.15 * n));
}

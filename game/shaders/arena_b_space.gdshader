shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://shaders/arena_b.gdshaderinc"
// Deep space: dark blue, violet round the rising star, its light in soft steps, a few flat veils of gas. UV = place in pixels of 1920 x 1080.
uniform sampler2D grain : filter_linear_mipmap, repeat_enable; uniform vec2 star = vec2(436.0, 250.0); varying vec2 v_p;
void vertex(){ v_p = UV; POSITION = far_clip(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX); }
void fragment(){
	vec2 d = v_p - star; float sd = length(d);
	vec3 c = mix(vec3(0.030, 0.044, 0.185), vec3(0.082, 0.096, 0.375), clamp(v_p.y / 760.0, 0.0, 1.0)); c = mix(c, vec3(0.290, 0.184, 0.604), 0.86 * exp(-sd / 330.0));
	vec2 q = vec2(v_p.x * 0.98 + v_p.y * 0.19, v_p.y * 0.98 - v_p.x * 0.19) * vec2(0.00016, 0.00052) + 0.11; float n = texture(grain, q).b * 0.62 + texture(grain, q * 2.7 + 0.31).b * 0.38; float up = smoothstep(560.0, 120.0, v_p.y);
	c = mix(c, c * 1.16 + vec3(0.036, 0.012, 0.050), st(0.560, n) * up * 0.75); c = mix(c, c * 1.12 + vec3(0.040, 0.014, 0.040), st(0.655, n) * up * 0.75);
	c = mix(c, vec3(0.847, 0.475, 0.722), 0.60 * exp(-pow(sd / 150.0, 1.3))); c = mix(c, vec3(1.0, 0.725, 0.549), 0.80 * exp(-sd * sd / 6084.0)); c = mix(c, vec3(1.0, 0.90, 0.72), 0.88 * exp(-max(sd - 34.0, 0.0) / 13.0));
	c += (fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 255.0;   // no steps in the dark blue
	ALBEDO = c;
}

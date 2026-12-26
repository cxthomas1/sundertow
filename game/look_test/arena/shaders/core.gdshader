shader_type spatial;
render_mode unshaded, shadows_disabled;
// The well of light under a deck: hot in the middle, amber at the wall, light that climbs. COLOR.r = 1 in the middle to 0 at the wall, COLOR.g = way down.
uniform vec3 hot : source_color = vec3(1.0, 0.93, 0.78); uniform vec3 wall : source_color = vec3(1.0, 0.50, 0.14); uniform float power = 3.2; uniform float lamp = 1.0; uniform float now = 0.0;
uniform sampler2D surf : filter_linear_mipmap, repeat_enable;
void fragment(){
	vec2 u = vec2(COLOR.r * 0.35, COLOR.g * 1.4); float n = texture(surf, u * vec2(0.6, 0.35) + vec2(0.0, now * 0.05)).a + texture(surf, u * vec2(1.1, 0.5) + vec2(0.4, now * 0.09)).a - 1.0;
	float f = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float c = smoothstep(0.05, 1.0, COLOR.r * f + n * 0.55); vec3 col = mix(wall * 0.35, wall, smoothstep(0.0, 0.45, c)); col = mix(col, hot, smoothstep(0.35, 0.95, c));
	ALBEDO = col * mix(0.7, power, c) * lamp * mix(1.0, 0.55, smoothstep(0.55, 1.0, COLOR.g));
}

shader_type spatial;
render_mode cull_disabled, shadows_disabled, blend_mix, depth_draw_never, specular_disabled;
// Smoke that takes light. Each cloud was calculated as a solid thing and stores how light passes through it from six sides (make/smoke.py), so the flash, the sun and the blue edge light it as they stand.
// INSTANCE_CUSTOM: x which cloud (0 to 7), y how thick, z turn, w how much of it is burnt away
uniform sampler2D from_a : filter_linear_mipmap, repeat_disable; uniform sampler2D from_b : filter_linear_mipmap, repeat_disable; uniform vec3 tone : source_color = vec3(0.62, 0.60, 0.68); uniform float gain = 1.0;
varying vec3 pos; varying vec3 neg; varying vec2 ax; varying flat vec4 v_c;
void vertex(){ v_c = INSTANCE_CUSTOM; vec4 c = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0); float s = length(MODEL_MATRIX[0].xyz), h = length(MODEL_MATRIX[1].xyz); float a = v_c.z; vec2 q = VERTEX.xy * vec2(s, h); ax = vec2(cos(a), sin(a)); POSITION = PROJECTION_MATRIX * (c + vec4(q.x * ax.x - q.y * ax.y, q.x * ax.y + q.y * ax.x, 0.0, 0.0)); }
void fragment(){
	float i = floor(v_c.x + 0.5); vec2 u = (UV * 0.985 + 0.0075 + vec2(mod(i, 4.0), floor(i / 4.0))) * vec2(0.25, 0.5); vec4 a = texture(from_a, u); vec3 b = texture(from_b, u).rgb; pos = a.rgb; neg = b;
	float al = smoothstep(v_c.w, v_c.w + 0.55 + 0.45 * (1.0 - v_c.w), a.a); ALBEDO = tone; NORMAL = vec3(0.0, 0.0, 1.0); AO = 0.45 + 0.55 * a.g; ROUGHNESS = 1.0; ALPHA = al * v_c.y;
}
void light(){
	vec3 l = LIGHT; l.xy = vec2(l.x * ax.x + l.y * ax.y, -l.x * ax.y + l.y * ax.x); vec3 w = l * l; vec3 t = mix(neg, pos, step(vec3(0.0), l)); DIFFUSE_LIGHT += dot(w, t) * ATTENUATION * LIGHT_COLOR / PI * gain;
}

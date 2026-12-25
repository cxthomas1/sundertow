shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, blend_mix, shadows_disabled, fog_disabled;
// The impact frame: the whole picture in two flat tones for one or two drawings, with ink scratches that run to the point of contact.
uniform sampler2D dep : hint_depth_texture, repeat_disable, filter_nearest; uniform float near_z = -1.3; uniform float split_near = 0.905;   // what stands in the fight plane turns to ink, except its whites
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_nearest; uniform vec2 centre = vec2(0.5); uniform float aspect = 1.7778; uniform float flip = 0.0; uniform float seed = 0.0; uniform float split = 0.52; uniform float show = 1.0; // 0 while the shader is only being warmed up
uniform vec3 dark = vec3(0.102, 0.059, 0.141); uniform vec3 pale = vec3(1.0, 0.973, 0.90); uniform vec3 hue = vec3(1.0, 0.76, 0.13);
float h1(float n){ return fract(sin(n * 91.345 + 7.13) * 47453.55); }
void vertex(){ POSITION = vec4(VERTEX.xy * 2.0, 0.0, 1.0); }
void fragment(){
	vec3 s = texture(scr, SCREEN_UV).rgb; float l = dot(s, vec3(0.30, 0.59, 0.11)); vec2 d = (SCREEN_UV - centre) * vec2(aspect, 1.0); float r = length(d); float a = atan(d.y, d.x) / 6.2831853 + 0.5;
	vec4 w = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, texture(dep, SCREEN_UV).r) * 2.0 - 1.0, 1.0); w = INV_VIEW_MATRIX * vec4(w.xyz / w.w, 1.0); bool close = w.z > near_z;
	float n = 130.0; float id = floor(a * n); float f = abs(fract(a * n) - 0.5) * 2.0; float k = h1(id + seed); float r0 = 0.24 + 0.5 * h1(id * 1.3 + seed); float q = !close && k > 0.62 && r > r0 ? step(f, clamp((r - r0) * 1.6, 0.0, 0.85)) : 0.0;
	float v = close ? step(split_near, l) : 1.0; v = abs(v - flip); v = q > 0.5 ? (flip > 0.5 ? 1.0 : 0.0) : v; vec3 c = mix(dark, pale, v);
	if (!close && r < 0.30 * (1.0 + 0.5 * abs(fract(a * 11.0) - 0.5))) c = hue;                 // the burst stands behind the fighters
	ALBEDO = c; ALPHA = show;
}

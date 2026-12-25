shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
// The place where a fighter just was: its body in two flat tones, cut into slanted strips that get thinner on 2s.
uniform vec3 tone_a = vec3(0.5, 0.8, 1.0); uniform vec3 tone_b = vec3(0.3, 0.3, 0.7); uniform float cut = 0.0; uniform float seed = 0.0; uniform float lean = 0.5;
uniform bool part_off[96]; varying vec3 v_w;
void vertex(){ if (part_off[int(CUSTOM0.w + 0.5)]) VERTEX = vec3(0.0); v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h1(float n){ return fract(sin(n * 91.345 + 7.13) * 47453.55); }
void fragment(){
	float y = (v_w.y + v_w.x * lean) * 3.6 + seed; float i = floor(y); float f = abs(fract(y) - 0.5) * 2.0;
	if (f > 1.0 - cut * (0.55 + 0.9 * h1(i + seed)) ) discard;
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); ALBEDO = dot(n, normalize(vec3(-0.45, 0.75, 0.62))) > 0.18 ? tone_a : tone_b;
}

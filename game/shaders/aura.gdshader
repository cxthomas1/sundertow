shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// The giant's power round one part of a body: a few drawn flame tongues on a flat card BEHIND the body, so they never cover a pose. Two flat tones, hard edges.
// Each tongue is a leaf with a bent spine. It grows from the long axis of the part and leans away from the motion. Lengths in world units, in the plane of the card.
uniform float reach = 2.0; uniform vec2 axis = vec2(0.2, 0.0); uniform float thick = 0.1;     // size of the card, half the length of the part as a vector, half its height
uniform vec2 lean = vec2(0.0, 1.0); uniform float tall = 0.5; uniform float wide = 0.1; uniform float clock = 0.0; uniform int count = 3; uniform float wild = 0.0;
uniform vec3 col = vec3(0.01, 0.26, 1.0); uniform vec3 core = vec3(0.6, 0.85, 1.0); uniform float floor_y = -1000.0;
varying vec2 at; varying float height;
void vertex(){ at = VERTEX.xy * reach; height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
vec3 enc(vec3 c){ return mix(c * 12.92, 1.055 * pow(max(c, 0.0), vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c)); }
float rnd(float n){ return fract(sin(n * 91.7) * 4375.85); }
// > 0 inside a tongue of height h and half width w, that starts at 0 and goes up y
float leaf(vec2 q, float h, float w, float bend){
	float t = q.y / h; if (t < 0.0) return w - length(q);
	if (t > 1.0) return -1.0;
	float x = q.x - bend * t * t - bend * 0.45 * sin(t * 5.2);
	return w * pow(1.0 - t, 0.72) * (1.0 + 0.95 * t) - abs(x);
}
void fragment(){
	if (height < floor_y) discard;
	vec2 p = at; float outer = -1.0; float inner = -1.0; float n = float(count); vec2 up = normalize(lean);
	for (int i = 0; i < count; i++){
		float k = (float(i) + 0.5) / n; float r = rnd(float(i) + 3.0); float c = clock * (0.8 + 0.4 * r) + r * 6.28;
		vec2 base = axis * mix(-1.10, 0.98 - 0.30 * wild, k);                                 // from the heel to the toes
		vec2 d = normalize(up + normalize(axis + 1e-5) * (k - 0.45) * (0.95 - 0.10 * wild)); vec2 s = vec2(d.y, -d.x);
		float size = mix(i == 0 ? 1.0 : (i == count - 1 ? 0.80 : 0.66), i == count / 2 ? 1.0 : 0.62 + 0.2 * r, step(0.5, wild)) * (1.0 + (0.10 + 0.16 * wild) * sin(c * 1.7));      // one tall one, small ones beside it
		vec2 q = p - base; q = vec2(dot(q, s), dot(q, d)); float bend = (0.10 + 0.10 * wild) * tall * sin(c);
		outer = max(outer, leaf(q, tall * size, wide * (0.75 + 0.35 * size), bend)); inner = max(inner, leaf(q, tall * size * (0.60 - 0.08 * wild), wide * (0.75 + 0.35 * size) * 0.48, bend * 0.5));
	}
	vec2 a = normalize(axis + 1e-5); float along = clamp(dot(p, a), -length(axis), length(axis)); outer = max(outer, wild < 0.01 ? -1.0 : thick * (1.0 - 0.45 * along / length(axis)) - length(p - a * along));   // the glow they grow from, only when she strikes
	float px = fwidth(at.x) * 0.75; float edge = smoothstep(-px, px, outer);   // edges one pixel soft, like the ink
	if (edge <= 0.0) discard;
	ALBEDO = enc(mix(col, core, smoothstep(-px, px, inner))); ALPHA = edge;
}

shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// The light of the star shard in one part of a body: a drawn fire on a flat card BEHIND the body, so it never covers a pose. Two flat tones, hard edges, sharp tips that curl back.
// It starts at one place of the part (the heel of a shoe) and hugs it. Every number comes from data/aura.json through FighterModel. Lengths in world units, in the plane of the card.
uniform float reach = 2.0; uniform vec2 root = vec2(0.0); uniform vec2 axis = vec2(0.2, 0.0); uniform float thick = 0.1;     // size of the card, where the fire starts, half the length of the part as a vector, half its height
uniform vec4 tongue[6]; uniform int count = 3;                       // place along the axis, height, width, lean in radians
uniform vec2 lean = vec2(0.0, 1.0); uniform float side = 1.0; uniform float tall = 0.5; uniform float wide = 0.1; uniform float curl = 0.3; uniform float sway = 0.1; uniform float clock = 0.0;
uniform float hug = 0.03; uniform float along = -0.35; uniform float wild = 0.0; uniform float piece = -1.0;     // piece: 0..1 = how far the broken-off bit has risen, below 0 = none
uniform vec3 col = vec3(0.01, 0.26, 1.0); uniform vec3 core = vec3(0.6, 0.85, 1.0); uniform float floor_y = -1000.0;
varying vec2 at; varying float height;
void vertex(){ at = VERTEX.xy * reach; height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
vec3 enc(vec3 c){ return mix(c * 12.92, 1.055 * pow(max(c, 0.0), vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c)); }
float rnd(float n){ return fract(sin(n * 91.7) * 4375.85); }
// The bent spine: a little against the wind at first, then the tip curls over.
float spine(float t, float b){ return b * (t * t * t * 1.15 - 0.42 * t * (1.0 - t)); }
// > 0 inside a tongue of height h and half width w that starts at 0 and goes up y: a belly low down, straight flanks to a point.
float flame(vec2 q, float h, float w, float b){
	float t = q.y / h; if (t < 0.0) return w * 0.80 - length(q * vec2(1.0, 0.8)); if (t > 1.0) return -1.0;
	return w * (1.0 - t) * (0.80 + 2.05 * t * (1.0 - t) + 0.35 * t) - abs(q.x - spine(t, b));
}
void fragment(){
	if (height < floor_y) discard;
	float outer = -1.0; float inner = -1.0; vec2 up = normalize(lean);
	for (int i = 0; i < count; i++){
		vec4 g = tongue[i]; if (g.y < 0.02) continue;
		float r = rnd(float(i) + 3.0); float c = clock * (0.8 + 0.4 * r) + r * 6.28; float an = -g.w * side; vec2 d = vec2(cos(an) * up.x - sin(an) * up.y, sin(an) * up.x + cos(an) * up.y); vec2 s = vec2(d.y, -d.x);
		float h = tall * g.y * (1.0 + (0.09 + 0.10 * wild) * sin(c * 1.7)); if (i == 0 && piece >= 0.0) h *= 0.80 + 0.20 * piece;      // it gives a bit away and grows back
		float w = wide * g.z; float b = (-side * curl + sway * sin(c)) * h; vec2 q = at - root - axis * g.x; q = vec2(dot(q, s), dot(q, d));
		outer = max(outer, flame(q, h, w, b)); inner = max(inner, flame(q - vec2(0.0, w * 0.10), h * (0.60 - 0.06 * wild), w * 0.50, b * 0.42));
		if (i == 0 && piece >= 0.0){ // the bit that breaks off: a small curved blade, pointed at both ends
			float y = h * mix(1.0, 1.34, piece); float l = h * 0.20 * (1.0 - 0.55 * piece); float u = (q.y - y) / l; float x = q.x - spine(1.0, b) * (1.0 + 0.5 * piece) - b * 0.20 * u;
			if (abs(u) < 1.0) outer = max(outer, w * 0.34 * (1.0 - 0.5 * piece) * (1.0 - u * u) - abs(x - 0.10 * l * u * u * side));
		}
	}
	// where it starts it shows round the part itself, so it never floats beside it: from the core up to `along` on the part (-1 heel, 1 toes), thinner on the way
	vec2 a = axis / max(dot(axis, axis), 1e-6); float s0 = clamp(dot(at, a), -1.0, along); outer = max(outer, thick * (1.0 - 0.45 * smoothstep(-0.4, 0.8, s0)) * (1.0 - 0.15 * wild) + hug - length(at - axis * s0));
	float px = fwidth(at.x) * 0.75; float edge = smoothstep(-px, px, outer);   // edges one pixel soft, like the ink
	if (edge <= 0.0) discard;
	ALBEDO = enc(mix(col, core, smoothstep(-px, px, inner))); ALPHA = edge;
}

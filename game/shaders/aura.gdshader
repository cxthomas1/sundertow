shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_opaque;
// A drawn aura round some parts of a body: the same mesh, blown up in screen space, with flame tips that lean away from the motion. Flat colour, hard edges.
uniform bool aura_part[96]; uniform float size = 0.030; uniform float tip = 0.12; uniform float push = 0.30; uniform float power = 1.0; uniform float clock = 0.0;
uniform vec2 lean = vec2(0.0, 1.0); uniform vec2 heart = vec2(0.0); uniform vec3 col = vec3(0.10, 0.60, 1.0); uniform float floor_y = -1000.0;
void vertex(){
	bool on = aura_part[int(CUSTOM0.w + 0.5)] && power > 0.01;
	vec4 vp = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); vec2 n = (MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xy; n /= max(length(n), 0.35);
	vec2 r = vp.xy - (VIEW_MATRIX * vec4(heart, 0.0, 1.0)).xy; vec2 side = vec2(-lean.y, lean.x); float q = dot(r, side);   // place across the flame direction
	float w = 0.5 + 0.5 * sin(q * 46.0 + clock * 2.1); w = pow(w, 1.6); float h = 0.55 + 0.45 * sin(q * 17.0 - clock * 1.3);   // sharp tongues of different heights
	float up = smoothstep(-0.05, 0.75, dot(n, lean)); vp.xy += (n * size + (lean - side * q * 0.9) * up * (0.10 + w * h) * tip) * power;
	vp.y = max(vp.y, (VIEW_MATRIX * vec4(0.0, floor_y, 0.0, 1.0)).y); vp.z -= push;
	POSITION = on ? PROJECTION_MATRIX * vp : vec4(2.0, 2.0, 2.0, 1.0);
}
vec3 enc(vec3 c){ return mix(c * 12.92, 1.055 * pow(max(c, 0.0), vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c)); }
void fragment(){ ALBEDO = enc(col); }

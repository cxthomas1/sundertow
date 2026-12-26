shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
stencil_mode write, compare_always, 1;
// Inverted hull outline with a constant pixel width, heavier on the shadow side, pushed back so joints of one body do not get lines.
uniform float width_px = 3.0; uniform vec3 ink = vec3(0.0065, 0.0035, 0.017); uniform vec3 line_c[24]; uniform float push = 0.045; uniform vec2 key2 = vec2(-0.51, 0.86); uniform vec4 flash = vec4(1.0, 1.0, 1.0, 0.0); uniform vec4 line = vec4(0.0);
uniform bool part_off[96]; varying flat int v_m;
uniform float floor_y = -1000.0;
void vertex(){
	{ float dy = floor_y - (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; if (dy > 0.0) VERTEX += inverse(mat3(MODEL_MATRIX)) * vec3(0.0, dy, 0.0); }
	v_m = int(CUSTOM1.z + 0.5);
	vec4 vp = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); vec3 nn = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float nl = length(nn.xy); vec2 o = nn.xy / max(nl, 0.40); float w = width_px * CUSTOM1.y * (1.0 - 0.35 * dot(o, key2));
	vp.z -= push; vec4 cp = PROJECTION_MATRIX * vp; vec4 c0 = PROJECTION_MATRIX * vec4(vp.xy, vp.z + push, 1.0);
	cp.xy = c0.xy / c0.w * cp.w; o.y *= sign(PROJECTION_MATRIX[1][1]); /* viewports are drawn upside down in Compatibility */ cp.xy += o * w / VIEWPORT_SIZE * 2.0 * cp.w; POSITION = part_off[int(CUSTOM0.w + 0.5)] ? vec4(2.0, 2.0, 2.0, 1.0) : cp;
}
vec3 enc(vec3 c){ return mix(c * 12.92, 1.055 * pow(max(c, 0.0), vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c)); }
void fragment(){ ALBEDO = enc(mix(mix(ink, line_c[v_m], 0.25), line.rgb, line.a)); /* the line never takes part in a flash: it carries the pose */ }

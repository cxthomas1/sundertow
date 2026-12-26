shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
// Light lines and windows. A line is one thin wire of light high in a dark groove, cut into pieces of different length; only near the two ends of a floor it burns bright, because there a player looks for the edge.
// COLOR.r = 0 at the lower edge of the line .. 1 at the upper (deck.py, across). flat_on = 1 for windows: a room behind glass, a dim lamp under its ceiling, most of them dark.
uniform vec3 color : source_color = vec3(1.0, 0.66, 0.26); uniform vec3 hot : source_color = vec3(1.0, 0.88, 0.66); uniform float power = 1.0; uniform float lamp = 1.0; uniform float flat_on = 0.0; uniform float half_w = 8.0; uniform float end_power = 2.6;
varying vec3 v_p;
void vertex(){ v_p = VERTEX; }
float h(float x){ return fract(sin(x * 91.7) * 4371.3); }
void fragment(){
	float y = COLOR.r, w = fwidth(y) * 0.75; float u = v_p.x * 10.0; float f = 0.65 + 0.35 * abs(dot(NORMAL, VIEW));
	if (flat_on < 0.5) {
		bool front = v_p.y > -0.32; float at = front ? 0.66 : 0.5, th = front ? 0.15 : 0.20;      // place and half width of the wire
		float wire = smoothstep(th + w + 0.05, th - w * 0.5, abs(y - at)) * min(1.0, th / max(w, 0.001) * 0.9); float air = exp(-pow((y - at) / 0.34, 2.0));
		float k = 1.0; if (front) { float c = floor(u / 11.0 + 0.5 * sin(floor(u / 11.0) * 2.7)); float q = abs(fract(u / 11.0 + 0.5 * sin(c * 2.7)) - 0.5); k = mix(1.0, 0.10, smoothstep(0.455, 0.475, q)); k *= 0.80 + 0.20 * h(c); }
		float end = front ? smoothstep(half_w - 0.95, half_w - 0.25, abs(v_p.x)) : 0.0; float p = power * mix(0.62, end_power, end);
		vec3 groove = vec3(0.020, 0.018, 0.034) + color * color * air * 0.16 * k * (1.0 + end); ALBEDO = (groove + mix(color, hot, 0.35 + 0.4 * end) * wire * k * p) * f * lamp;
	} else {
		float c = floor(u / 1.5); float on = step(0.60, h(c + 3.0)) * (0.5 + 0.5 * h(c * 1.7)); bool ring = v_p.y > -0.05; if (ring) on = 1.0;
		float room = smoothstep(0.0, 0.25, y) * smoothstep(1.0, 0.92, y); float top = exp(-pow((y - 0.80) / 0.10, 2.0)), fall = smoothstep(0.05, 0.85, y);
		ALBEDO = ring ? color * color * 0.30 * power : (vec3(0.012, 0.016, 0.040) + (color * color * fall * 0.22 + hot * top * 0.60) * on * room * power) * f * lamp;
	}
}

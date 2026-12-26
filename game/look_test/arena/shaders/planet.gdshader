shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, blend_mix, depth_draw_never;
#include "far.gdshaderinc"
// The striped giant as a real ball: day and night, relief of the clouds, thicker air at the rim, shadow of the ring.
uniform sampler2D clouds : source_color, filter_linear_mipmap, repeat_enable; uniform sampler2D lanes : filter_linear_mipmap, repeat_disable;
uniform vec3 nrm; uniform vec3 ax; uniform vec3 az; uniform vec3 sun; uniform vec3 eye; uniform vec3 star; uniform float drift = 0.0; uniform vec2 span = vec2(1.22, 3.6);
uniform float day_gain = 0.92; uniform vec3 tint = vec3(1.0, 0.86, 1.10); uniform float day_end = 0.62; uniform float soft = 1.6; uniform float calm = 0.0; uniform float rich = 1.0; uniform vec3 haze : source_color = vec3(0.80, 0.86, 0.97); uniform float haze_k = 0.0; // the air between the fight and the planet: paler and quieter, never blurred
uniform sampler2D fine : filter_linear_mipmap_anisotropic, repeat_enable; uniform float fine_k = 0.0; // small clouds for close views      // calm: 0 as it is, 1 quiet and pale
varying vec3 v_n;
void vertex(){ v_n = VERTEX; POSITION = far_clip(MODELVIEW_MATRIX, PROJECTION_MATRIX, VERTEX); }
vec2 place(vec3 n){ return vec2(atan(dot(n, az), dot(n, ax)) / TAU + drift, 0.5 - asin(clamp(dot(n, nrm), -1.0, 1.0)) / PI); }
void fragment(){
	vec3 N = normalize(v_n); vec3 V = normalize(eye - v_n); float mu = max(dot(N, V), 0.0); vec2 u = place(N); vec2 dx = dFdx(u), dy = dFdy(u); dx.x -= round(dx.x); dy.x -= round(dy.x); dx *= soft; dy *= soft;
	vec4 c = textureGrad(clouds, u, dx, dy); vec3 T = normalize(cross(nrm, N)); vec3 B = cross(N, T); float st = 1.0 / 2048.0; float hx = textureGrad(clouds, u + vec2(st, 0.0), dx, dy).a - textureGrad(clouds, u - vec2(st, 0.0), dx, dy).a; float hy = textureGrad(clouds, u + vec2(0.0, st), dx, dy).a - textureGrad(clouds, u - vec2(0.0, st), dx, dy).a;
	if (fine_k > 0.0) { vec2 fu = u * vec2(44.0, 22.0); vec2 bend = vec2(hy, hx) * 6.0; float f1 = textureGrad(fine, fu + bend, dx * 44.0, dy * 22.0).a, f2 = textureGrad(fine, fu * 0.37 + bend * 0.5, dx * 16.0, dy * 8.0).a; float fc = (f1 - 0.5) * 0.45 + (f2 - 0.5) * 0.75; c.rgb *= 1.0 + fc * fine_k; c.a += fc * 0.05 * fine_k; }
	vec3 n = normalize(N + (T * hx - B * hy) * -0.55); float g = dot(N, sun); float l = dot(n, sun);
	float day = smoothstep(-0.10, day_end, l * 0.75 + g * 0.25 + 0.06); day = pow(day, 0.85); vec3 dusk = mix(vec3(0.95, 0.30, 0.22), vec3(1.0), smoothstep(-0.06, 0.38, g));      // low light turns red
	float tr = -dot(N, nrm) / dot(sun, nrm); vec3 q = N + sun * tr; float r = length(q); float sh = 0.0; if (tr > 0.0) { float x = (r - span.x) / (span.y - span.x); if (x > 0.0 && x < 1.0) sh = texture(lanes, vec2(x, 0.5)).r * smoothstep(0.0, 0.03, x); }
	c.rgb = max(mix(vec3(dot(c.rgb, vec3(0.3, 0.55, 0.15))), c.rgb, rich), 0.0) * tint;
	{ float hi = max(c.r, max(c.g, c.b)), lo = min(c.r, min(c.g, c.b)); float cream = smoothstep(0.01, 0.12, c.r - c.b) * smoothstep(0.62, 0.30, (hi - lo) / max(hi, 0.01)); c.rgb = mix(c.rgb, dot(c.rgb, vec3(0.3, 0.55, 0.15)) * vec3(0.98, 0.88, 1.32), cream * 0.75); }      // a pale cream band turns to mud when it is dark: here it turns to cool lilac
	vec3 alb = mix(c.rgb, mix(vec3(dot(c.rgb, vec3(0.3, 0.55, 0.15))), c.rgb, 0.72) * 0.86 + vec3(0.09, 0.095, 0.13), calm); vec3 col = alb * dusk * day * (1.0 - 0.55 * sh) * day_gain; col += alb * vec3(0.10, 0.12, 0.30) * 0.16;
	// air: blue from the side, gold near the star
	vec3 side = normalize(N - V * mu); float near = exp(-pow(acos(clamp(dot(side, normalize(star - V * dot(star, V))), -1.0, 1.0)) / 0.85, 2.0)); float rim = pow(1.0 - mu, 3.4); float thick = pow(1.0 - mu, 1.4); float lit = smoothstep(-0.25, 0.35, g);
	col = mix(col, vec3(0.42, 0.60, 1.0) * 0.80, thick * 0.34 * lit); col += mix(vec3(0.30, 0.62, 1.0), vec3(1.0, 0.72, 0.42), near) * rim * (0.75 * lit + 1.1 * near);
	float hz = haze_k * smoothstep(-0.05, 0.45, g) * (1.0 - 0.75 * near * rim); col = mix(col, haze * mix(0.86, 1.02, clamp(dot(c.rgb, vec3(0.3, 0.55, 0.15)), 0.0, 1.0)), hz);
	// what lies behind the ice of the ring sinks into its dust
	vec3 d = v_n - eye; float k = -dot(eye, nrm) / dot(d, nrm); float cover = 0.0; if (k > 0.0 && k < 1.0) { float rr = length(eye + d * k); cover = smoothstep(span.x, span.x + 0.10, rr) * 0.93; }
	float edge = smoothstep(0.0, 0.05, mu); ALBEDO = col; ALPHA = edge * (1.0 - cover);
}

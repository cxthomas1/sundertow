shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
// The shield: a faceted cell of energy around the fighter. Every facet is one flat tone. The back half is drawn behind the fighter, the front half is almost clear in the middle, so the fighter keeps its own colours.
uniform vec3 base = vec3(1.0, 0.35, 0.3); uniform vec3 deep = vec3(0.4, 0.1, 0.3); uniform vec3 pale = vec3(1.0, 0.8, 0.8); uniform vec3 ink = vec3(0.10, 0.06, 0.14);
uniform vec3 hit_dir = vec3(1.0, 0.0, 0.0); uniform float hit_t = 9.0; uniform float crack = 0.0; uniform float open = 1.0; uniform float beat = 0.0; uniform float pulse = 0.0;
varying flat vec3 v_n; varying flat float v_id; varying vec3 v_b;
float h1(float n){ return fract(sin(n * 91.345 + 7.13) * 47453.55); }
void vertex(){ v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); v_id = UV2.x; v_b = vec3(UV, 1.0 - UV.x - UV.y); }
void fragment(){
	vec3 n = v_n; float r = h1(v_id); float lit = dot(n, normalize(vec3(-0.50, 0.72, 0.48))); bool back = n.z < 0.0; float fz = abs(n.z);
	vec3 c = base; float a;
	if (back) { c = mix(deep, base, step(0.55, r) * 0.45); a = fz < 0.55 ? 0.58 : (fz < 0.93 ? 0.34 : 0.13); }      // the pane right behind the fighter is almost clear
	else {
		a = 0.02 + 0.05 * step(0.6, r); c = pale;
		if (fz < 0.44) { c = lit > 0.0 ? base : deep; a = 0.34; }
		if (fz < 0.27) a = 0.70;
		if (lit > 0.78) { c = pale; a = 0.30; }
		if (lit > 0.92) { c = vec3(1.0); a = 0.66; }
	}
	// the hit runs over the facets in a ring, facet by facet
	float d = acos(clamp(dot(n, normalize(hit_dir)), -1.0, 1.0)) / 3.1416; float w = hit_t * 0.16; 
	if (hit_t < 6.0 && !back) { if (d < w + 0.10 && d > w - 0.16) { c = d > w - 0.02 ? vec3(1.0) : pale; a = (0.88 - 0.10 * hit_t) * mix(1.0, 0.42, smoothstep(0.45, 0.8, fz)); } }
	// facet edges: thin light lines, and they are where it breaks
	float e = min(v_b.x, min(v_b.y, v_b.z)); float fw = fwidth(e); float line = 1.0 - smoothstep(fw * 0.7, fw * 1.7, e);
	if (!back) { a = mix(a, mix(0.72, 0.20, smoothstep(0.35, 0.85, fz)), line); c = mix(c, pale, line); }
	// the current: a slow band of brighter facets climbs the shell, facet by facet
	float band = fract(n.y * 0.5 + 0.5 - pulse); if (!back && fz < 0.70 && band < 0.13) { c = mix(c, pale, 0.75); a = max(a, 0.46); }
	float bad = crack * 1.05 - h1(v_id + 40.0);
	if (bad > 0.0) {                                                                    // one jagged ink line per pane, wide enough to read when the guard is small
		float j = 0.07 * sin(v_b.x * 15.0 + v_id * 3.0) + 0.04 * sin(v_b.y * 23.0 + v_id); float s1 = abs(v_b.x - v_b.y * (0.6 + 0.8 * h1(v_id + 3.0)) + j); float wd = max(0.030 + 0.05 * clamp(bad, 0.0, 0.5), min(fwidth(s1) * 1.1, 0.085));
		float cr = 1.0 - smoothstep(wd * 0.8, wd, s1); if (h1(v_id + 9.0) > 0.5) cr = max(cr, 1.0 - smoothstep(min(fw * 1.6, 0.07), min(fw * 2.4, 0.10), e));
		if (bad > 0.60) { a = back ? 0.10 : 0.0; cr *= step(0.5, h1(v_id + 9.0)); }                                        // the pane has fallen out
		c = mix(c, ink, cr); a = mix(a, back ? 0.0 : 0.95, cr);
		if (beat > 0.5 && cr < 0.5 && !back) { c = mix(c, vec3(1.0), 0.6); a = max(a, 0.34); }
	}
	ALBEDO = c; ALPHA = a * open;
}

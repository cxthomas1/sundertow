shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;
// One material for the whole arena: ceramic, dark metal, bright metal, seals. What differs are the numbers and the surface picture.
// COLOR.r = how light this plate is among its neighbours. UV = surface pattern, UV2 = place on the baked light.
uniform vec3 tint_a : source_color = vec3(0.90, 0.90, 0.93); uniform vec3 tint_b : source_color = vec3(0.74, 0.75, 0.82);
uniform float metal = 0.0; uniform float rough = 0.3; uniform float rough_swing = 0.5; uniform float relief = 0.6; uniform float grime = 0.5; uniform float tile = 1.0; uniform float mottle = 0.5; uniform float floor_tone = 1.0; uniform float spec = 0.5;
uniform sampler2D surf : filter_linear_mipmap_anisotropic, repeat_enable;      // R G normal, B roughness, A light and dark
uniform sampler2D baked : filter_linear_mipmap, repeat_disable;                  // RGB warm light of the light lines (root), A shade in seams and corners
uniform float shine = 1.0; uniform float lamp = 1.0;                                                        // strength of the light lines
uniform vec3 lamp_color : source_color = vec3(1.0, 0.78, 0.50);
uniform bool floor_mirror = false; uniform sampler2D mirror : filter_linear, repeat_disable, source_color; uniform float mirror_on = 0.0;   // the fighters, seen from below the floor
uniform vec4 feet[8];                                                            // x, y, z of a sole, w = half its width; 0 = none
uniform vec4 drops[8];                                                           // the soft dark spot straight below a fighter: x, floor, half width, strength. It is there in the air too: it says where he will land
uniform vec4 rings[4]; uniform vec3 ring_cols[4] : source_color;      // a thin ring in the colour of the player: x, floor, radius, strength
uniform vec4 fly[4];      // where the cast shadow of somebody in the air falls: x, z of its near end, x of its far end, how much of it is taken away. In the air the soft spot straight below speaks alone
varying float v_air; varying vec3 w_pos; varying vec3 w_nrm;
void vertex(){ w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; w_nrm = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment(){
	vec4 s = texture(surf, UV * tile); vec4 b = texture(baked, UV2); float ao = b.a;
	NORMAL_MAP = vec3(s.rg, 1.0); NORMAL_MAP_DEPTH = relief;
	float dirt = clamp((1.0 - ao) * 1.5 - 0.15 + (0.5 - s.a) * 0.8, 0.0, 1.0) * grime;            // seams and corners keep a little dust
	vec3 base = mix(tint_b, tint_a, COLOR.r) * (1.0 + (s.a - 0.5) * mottle * 2.0) * mix(1.0, floor_tone, smoothstep(0.7, 0.95, w_nrm.y)); base = mix(base, base * vec3(0.42, 0.40, 0.46), dirt);
	float r = clamp(rough + (s.b - 0.5) * rough_swing + (COLOR.g - 0.5) * 0.06 + dirt * 0.25, 0.06, 1.0);
	vec2 dn = fwidth(w_nrm.xy) + fwidth(w_nrm.zz); r = sqrt(r * r + min(dot(dn, dn) * 0.35, 0.12));     // far away, small bevels would sparkle: make them rougher instead
	float contact = 1.0; float up = smoothstep(0.6, 0.95, w_nrm.y);
	for (int i = 0; i < 8; i++) if (feet[i].w > 0.0) { vec3 d = w_pos - feet[i].xyz; float h = max(-d.y, 0.0); float q = length(vec2(d.x, d.z * 1.25)) / (feet[i].w * (1.0 + h * 1.6)); contact *= 1.0 - up * 0.90 * exp(-q * q * 1.1) / (1.0 + h * h * 5.0) * step(d.y, 0.06); }
	float spot = 1.0; for (int i = 0; i < 8; i++) if (drops[i].w > 0.0) { vec2 q = vec2(w_pos.x - drops[i].x, (w_pos.z - 0.05) * 1.45) / drops[i].z; spot *= 1.0 - up * drops[i].w * smoothstep(1.30, 0.10, length(q)) * step(abs(w_pos.y - drops[i].y), 0.08); }
	base *= mix(1.0, contact, 0.55) * mix(vec3(0.16, 0.15, 0.34), vec3(1.0), spot); contact *= mix(1.0, spot, 0.8);      // a shadow in this sky is deep blue, never black
	v_air = 0.0; for (int i = 0; i < 4; i++) if (fly[i].w > 0.0) { float x = clamp(w_pos.x, min(fly[i].x, fly[i].z), max(fly[i].x, fly[i].z)); v_air = max(v_air, up * fly[i].w * smoothstep(1.25, 0.75, abs(w_pos.x - x)) * smoothstep(-0.10, 0.10, 1.4 - abs(w_pos.z - fly[i].y))); }
	ALBEDO = base; METALLIC = metal; ROUGHNESS = r; SPECULAR = spec * contact * contact; AO = ao * contact; AO_LIGHT_AFFECT = 0.45;
	vec3 warm = b.rgb * b.rgb * 4.0 * lamp_color * lamp * shine; vec3 e = warm * mix(base, vec3(dot(base, vec3(0.333))) + 0.12, metal) * mix(1.0, contact, 0.5);
	for (int i = 0; i < 4; i++) if (rings[i].w > 0.0) { vec2 q = vec2(w_pos.x - rings[i].x, (w_pos.z - 0.05) * 1.25); float d = length(q), px = max(fwidth(d), 0.004), l = smoothstep(0.020 + px * 1.2, 0.012, abs(d - rings[i].z)); e += ring_cols[i] * (l * 1.35 + smoothstep(0.16, 0.0, abs(d - rings[i].z)) * 0.10) * rings[i].w * up * step(abs(w_pos.y - rings[i].y), 0.08); }
	if (floor_mirror) {
		float f = up * mirror_on; if (f > 0.0) {
			vec3 vn = normalize(NORMAL); vec2 wob = (s.rg - 0.5) * 0.035; vec2 px = r * r * vec2(0.10, 0.26); vec4 m = vec4(0.0); float sw = 0.0;
			for (int k = -2; k <= 2; k++) for (int j = -1; j <= 1; j++) { float w = exp(-float(k * k) * 0.35 - float(j * j) * 0.6); m += w * texture(mirror, vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + wob + px * vec2(float(j), float(k)) * 0.5); sw += w; }
			m /= sw; float c = 1.0 - clamp(dot(vn, VIEW), 0.0, 1.0); float fr = 0.20 + 0.80 * c * c * c * c; fr *= f * (1.0 - r);      // more than real lacquer gives (0.04): seen from this height one would not notice it
			 SPECULAR *= 1.0 - m.a; e += m.rgb * fr * ao;
		}
	}
	EMISSION = e;
}
// The same light as the engine's own (soft diffuse, one highlight), but a cast shadow lets cold sky in: a shadow on the warm half of the deck was brown and looked like a stain.
void light(){
	float nl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0); if (nl > 0.0) {
		vec3 h = normalize(VIEW + LIGHT); float nv = max(dot(NORMAL, VIEW), 1e-4), nh = clamp(dot(NORMAL, h), 0.0, 1.0), lh = clamp(dot(LIGHT, h), 0.0, 1.0);
		float g = 2.0 * lh * lh * ROUGHNESS - 0.5; float burley = (1.0 + g * pow(1.0 - nv, 5.0)) * (1.0 + g * pow(1.0 - nl, 5.0));
		float att = LIGHT_IS_DIRECTIONAL ? mix(ATTENUATION, 1.0, v_air) : ATTENUATION;
		vec3 cold = LIGHT_IS_DIRECTIONAL ? (1.0 - att) * dot(LIGHT_COLOR, vec3(0.33)) * vec3(0.018, 0.036, 0.125) : vec3(0.0);
		DIFFUSE_LIGHT += (LIGHT_COLOR * att + cold) * burley * nl / PI * (1.0 - METALLIC);
		float a = ROUGHNESS * ROUGHNESS, q = (nh * nh) * (a * a - 1.0) + 1.0; float d = a * a / (PI * q * q), v = 0.5 / mix(2.0 * nl * nv, nl + nv, a);
		vec3 f0 = mix(vec3(0.16 * spec * spec), ALBEDO, METALLIC); vec3 f = f0 + (vec3(clamp(50.0 * f0.g, METALLIC, 1.0)) - f0) * pow(1.0 - lh, 5.0);
		SPECULAR_LIGHT += nl * d * v * f * att * LIGHT_COLOR * SPECULAR_AMOUNT;
	}
}

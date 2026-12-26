// The Ice Road (arena_b): what its shaders share. Colours are sRGB from start to end: the Compatibility renderer writes unshaded colour straight to the screen.
uniform vec2 far_k = vec2(0.0, 1.0); // depth of the far picture: 1 / distance = far_k.x + far_k.y / w
uniform float u_t = 0.0;             // seconds since the arena began, counted in ticks
float st(float e, float x){ float w = fwidth(x) * 0.75 + 1e-6; return smoothstep(e - w, e + w, x); }
float band(float a, float w){ return clamp(0.5 - a / max(w, 1e-6), 0.0, 1.0); }   // 1 inside (a < 0), one pixel soft, w = pixel size of a
// The far picture hangs on the camera and has its own lens. Its depths are pressed together so that they always lie behind the arena and in front of the far limit.
vec4 far_clip(mat4 mv, mat4 p, vec3 v){ vec4 c = p * (mv * vec4(v, 1.0)); c.z = c.w * (-p[2][2] + p[3][2] * (far_k.x + far_k.y / max(c.w, 1e-3))); return c; }

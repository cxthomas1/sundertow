// The far picture has a lens of its own and hangs on the camera. Its depth is a fixed number per layer: always behind the arena.
uniform float layer = 0.0;      // 0 furthest .. 1 nearest
vec4 far_clip(mat4 mv, mat4 p, vec3 v){ vec4 c = p * (mv * vec4(v, 1.0)); float z0 = -c.w; c.z = mix(-0.99999, -0.9975, layer) * c.w; return c; }

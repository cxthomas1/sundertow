shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
// Outline of the arena: the same body a little larger, seen from inside. No stencil, so that it never takes part in the outline of the fighters.
uniform float w = 0.026; uniform vec4 calm = vec4(0.0); uniform vec3 ink = vec3(0.080, 0.063, 0.230);
void vertex(){ if (CUSTOM1.y < 0.01) VERTEX = vec3(0.0, -1e5, 0.0); else VERTEX += NORMAL * w * CUSTOM1.y; vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); vec4 c = PROJECTION_MATRIX * v; vec4 b = PROJECTION_MATRIX * vec4(v.xy, v.z - 0.05, 1.0); c.z = b.z / b.w * c.w; POSITION = c; }
void fragment(){ ALBEDO = mix(ink, calm.rgb, calm.a * 0.7); }

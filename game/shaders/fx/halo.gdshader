shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled, fog_disabled;
// The one faint light around energy: two flat steps with an uneven edge, never a soft blob, never more than a fifth strong.
uniform vec3 col = vec3(1.0, 0.8, 0.4); uniform float amount = 1.0;
void fragment(){ vec2 p = UV * 2.0 - 1.0; float a = atan(p.y, p.x) / 6.2831853 + 0.5; float d = length(p) * (1.0 + 0.55 * abs(fract(a * 9.0) - 0.5) + 0.22 * abs(fract(a * 5.0 + 0.3) - 0.5)); float f = (d < 0.98 ? 0.09 : 0.0) + (d < 0.66 ? 0.09 : 0.0); if (f == 0.0) discard; ALBEDO = col * f; ALPHA = amount; }

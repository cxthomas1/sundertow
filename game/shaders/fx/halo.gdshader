shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add, shadows_disabled, fog_disabled;
// The one faint light around energy. Never more than a quarter strong: the drawn shape does the work.
uniform vec3 col = vec3(1.0, 0.8, 0.4); uniform float amount = 0.22;
void fragment(){ float d = length(UV * 2.0 - 1.0); float f = clamp(1.0 - d, 0.0, 1.0); ALBEDO = col * f * f; ALPHA = amount; }

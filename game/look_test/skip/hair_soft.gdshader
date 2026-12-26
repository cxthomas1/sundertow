shader_type spatial;
// Second pass over the same cards: the thin ends fade out softly instead of breaking into pixel stairs.
render_mode cull_disabled, depth_draw_never, shadows_disabled;
#define SOFT
#include "hair.gdshaderinc"

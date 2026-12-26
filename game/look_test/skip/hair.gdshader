shader_type spatial;
// The dense part of the hair: solid, writes depth, casts shadow.
render_mode cull_disabled, alpha_to_coverage;
#include "hair.gdshaderinc"

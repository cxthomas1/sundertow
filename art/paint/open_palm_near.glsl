#define A (R.x/R.y)
#include "open_palm_cloudlib.glsl"
vec4 paint4(vec2 uv){vec2 p=uv*vec2(A,1.);vec2 ld=normalize(vec2(.55,.75));vec4 c=vec4(.95,.97,1.,0.);
 c=bank(c,p,.60,.26,3.,41.3,1.25,L(255.,253.,243.),L(236.,244.,242.),L(184.,220.,234.),L(146.,192.,222.),L(190.,226.,238.),ld,.85);
 return c;}

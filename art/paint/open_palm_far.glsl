#define A (R.x/R.y)
#include "open_palm_cloudlib.glsl"
vec4 paint4(vec2 uv){vec2 p=uv*vec2(A,1.);vec2 ld=normalize(vec2(.62,.70));vec4 c=vec4(1.,.88,.76,0.);vec3 hz=L(255.,232.,214.);
 c=bank(c,p,.66,.20,5.,3.1,.62,L(255.,244.,226.),L(255.,228.,206.),L(247.,205.,192.),L(232.,192.,200.),hz,ld,.42);
 c=bank(c,p,.44,.20,4.,8.4,.86,L(255.,248.,232.),L(255.,232.,210.),L(244.,201.,190.),L(218.,186.,206.),hz,ld,.44);
 return c;}

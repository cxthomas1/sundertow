#define A (R.x/R.y)
#include "open_palm_cloudlib.glsl"
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+1.),f.x),f.y);}
float fbm(vec2 p){float a=.5,s=0.;for(int i=0;i<5;i++){s+=a*vn(p);p=p*2.03+7.1;a*=.5;}return s;}
vec4 paint4(vec2 uv){
 vec2 p=(uv-.5)*vec2(A,1.);float y=p.y; // horizon at about y = -.05
 float w=.018*(fbm(p*vec2(3.,9.))-.5)*4.;y+=w*.5;
 vec3 c=mix(L(255.,226.,200.),L(255.,238.,214.),smoothstep(-.12,.03,y));c=mix(c,L(214.,238.,236.),smoothstep(.0,.17,y));c=mix(c,L(150.,214.,232.),smoothstep(.12,.33,y));c=mix(c,L(108.,186.,222.),smoothstep(.28,.56,y));
 vec2 sun=vec2(.36,.035);vec2 ld=normalize(vec2(.55,.60));float sd=length((p-sun)*vec2(.8,1.)),sr=length(p-sun);c=mix(c,L(255.,246.,218.),.85*smoothstep(.50,.0,sd));
 float a=atan(p.y-sun.y,p.x-sun.x);float ray=smoothstep(.54,.60,vn(vec2(a*6.+3.,1.)))*.6+smoothstep(.58,.62,vn(vec2(a*13.,4.)))*.4;c=mix(c,L(255.,250.,228.),ray*.22*smoothstep(.62,.08,sd)*smoothstep(-.05,.05,p.y-sun.y+.03));
 // small far moons and first stars, only high up
 vec2 g=p*26.;vec2 i=floor(g);vec2 r=h2(i);float st=length(fract(g)-.25-.5*r);c=mix(c,vec3(1),step(st,.035+.03*step(.9,h1(i+4.)))*step(.76,h1(i+9.))*smoothstep(.22,.40,y)*.9);
 {vec2 q=p-vec2(.07,.335);float d=length(q);if(d<.021){float t=dot(vec3(q/.021,sqrt(max(0.,1.-d*d/.021/.021))),normalize(vec3(ld,.3)));c=mix(c,t>-.1?L(255.,246.,226.):L(196.,216.,232.),.9);}}
 // ringed planet: pale, a memory of peach in blue air
 vec2 q=p-vec2(-.335,.235);float R0=.150;float pd=length(q);float ca=cos(.36),sa=sin(.36);vec2 rq=vec2(q.x*ca+q.y*sa,(-q.x*sa+q.y*ca)*4.0);float rd=length(rq);
 bool ring=rd>.205&&rd<.312&&!(rd>.249&&rd<.257)&&!(rd>.292&&rd<.296);bool back=rq.y>0.;vec3 rc=rd<.249?L(255.,236.,200.):rd<.292?L(252.,214.,182.):L(255.,232.,206.);
 float ringSh=step(length(q-ld*-.10)*1.,R0)*step(0.,dot(q,-ld));
 if(ring&&back)c=mix(c,rc,.80);
 if(pd<R0){float t=dot(vec3(q/R0,sqrt(max(0.,1.-pd*pd/R0/R0))),normalize(vec3(ld,.35)));float bw=(-q.x*sa+q.y*ca)+.012*sin(rq.x*19.+rq.y*3.)+.02*(fbm(rq*9.)-.5);float k=fract(bw*9.+.2);vec3 b=k<.34?L(250.,190.,160.):k<.62?L(255.,214.,180.):k<.72?L(246.,176.,152.):L(255.,226.,194.);
  vec3 sh=L(206.,178.,204.),dp=L(176.,170.,208.);float tt=t+.05*(fbm(q*30.)-.5);b=tt>.18?b:tt>-.22?mix(b*vec3(.86,.78,.94),sh,.35):mix(b*vec3(.76,.72,.94),dp,.5);
  // shadow of the ring across the ball
  float rs=length(vec2(rq.x,rq.y+.13*4.*.5));if(rs>.205&&rs<.292&&tt>-.22)b*=vec3(.90,.84,.95);
  c=mix(c,b,.90);if(pd>R0*.962&&t>.30)c=mix(c,L(255.,250.,234.),.9);}
 if(ring&&!back){c=mix(c,rc,.95);}
 // sun
 if(sr<.054)c=L(255.,254.,244.);else if(sr<.063)c=mix(c,L(255.,240.,196.),.9);
 // high thin cloud, combed by wind
 {vec2 u=vec2(p.x*1.5+p.y*.7,p.y*8.-p.x*.9);float f=fbm(u*1.6+4.)+.35*fbm(u*vec2(5.,6.));float m=smoothstep(.02,.16,p.y)*smoothstep(.50,.36,p.y);float e=f-.86+.10*sin(p.x*5.);float al=smoothstep(.0,.015,e)*.42+smoothstep(.05,.065,e)*.30;c=mix(c,L(255.,248.,236.),al*m);}
 c*=1.+.018*(fbm(p*vec2(20.,60.))-.5)*2.;
 return vec4(c,1.);}

vec3 L(float r,float g,float b){return pow(vec3(r,g,b)/255.,vec3(2.2));}
float h1(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
vec2 h2(vec2 p){return vec2(h1(p),h1(p+17.7));}
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+1.),f.x),f.y);}
float fbm(vec2 p){float a=.5,s=0.;for(int i=0;i<5;i++){s+=a*vn(p);p=p*2.03+7.1;a*=.5;}return s;}
// cumulus bank: spheres scattered under a ragged top line; the front-most sphere gives the normal, so puffs shade as forms
float topl(float x,float base,float amp,float fr,float seed){return base+amp*((fbm(vec2(x*fr+seed,seed))-.45)*2.6+.55*sin(x*fr*1.7+seed));}
vec3 lay(vec3 c,vec2 p,float base,float amp,float fr,float seed,vec3 lit,vec3 mid,vec3 dark,vec2 ld,float k){
 float bz=-1e3;vec3 N=vec3(0);float bt=0.;
 for(int s=0;s<3;s++){float sz=(s==0?.15:s==1?.085:.046)*k;vec2 i=floor(p/sz);
  for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 id=i+vec2(x,y),r=h2(id+seed+float(s)*31.);vec2 ce=(id+.5+(r-.5)*.9)*sz;float rad=sz*(.55+.38*h1(id+seed+5.));
   float tp=topl(ce.x,base,amp,fr,seed);float dp=tp-ce.y-rad*.35;if(dp<0.)continue; if(s==1&&dp>sz*2.2)continue; if(s==2&&(dp>sz*1.8||r.x>.7))continue;
   vec2 q=p-ce;float d2=rad*rad-dot(q,q);if(d2<0.)continue;float z=sqrt(d2)+dp*1.1+r.y*.02+float(2-s)*-.004;if(z>bz){bz=z;N=vec3(q,sqrt(d2))/rad;bt=dp;}}}
 float tp=topl(p.x,base,amp,fr,seed); if(bz<-1e2){if(tp-p.y>.10*k){N=vec3(0,0,1);bt=tp-p.y;}else return c;}
 float v=dot(N,normalize(vec3(ld,.42)))-smoothstep(.0,.30*k,bt)*.62+.05*(vn(p*38./k)-.5); vec3 r=v>.66?lit:v>.18?mix(mid,lit,.42):v>-.16?mid:dark;
 float dn=smoothstep(.05,.34*k,tp-p.y);return mix(r,dark,dn*.72);}
vec3 paint(vec2 p){
 float y=p.y; vec3 c=mix(L(255.,214.,150.),L(255.,158.,128.),smoothstep(-.32,-.02,y)); c=mix(c,L(92.,196.,206.),smoothstep(-.06,.22,y)); c=mix(c,L(30.,104.,176.),smoothstep(.18,.56,y));
 vec2 sun=vec2(.44,.02); vec2 ld=normalize(vec2(.55,.75)); float sd=length(p-sun); c=mix(c,L(255.,236.,184.),.75*smoothstep(.62,.0,sd)); 
 float a=atan(p.y-sun.y,p.x-sun.x); float ray=smoothstep(.55,.62,vn(vec2(a*7.,1.))); c=mix(c,L(255.,244.,206.),ray*.16*smoothstep(.95,.1,sd));
 // stars in the upper sky
 vec2 g=p*34.;vec2 i=floor(g);vec2 r=h2(i);float st=length(fract(g)-.2-.6*r);float big=step(.93,h1(i+4.));c=mix(c,vec3(1),step(st,.045+.05*big)*step(.72,h1(i+9.))*smoothstep(.12,.34,y));
 // ringed planet
 vec2 q=p-vec2(-.46,.23);float R0=.155;float pd=length(q);float ca=cos(.35),sa=sin(.35);vec2 rq=vec2(q.x*ca+q.y*sa,(-q.x*sa+q.y*ca)*4.2);float rd=length(rq);
 bool ring=rd>.215&&rd<.315&&!(rd>.262&&rd<.270);bool back=rq.y>0.; vec3 rc=rd<.262?L(255.,226.,170.):L(247.,176.,132.);
 if(ring&&back)c=mix(c,rc,.92);
 if(pd<R0){float t=dot(q/R0,ld);float w=.03*sin(rq.x*22.+rq.y*4.);float bd=(-q.x*sa+q.y*ca)+w*.18;vec3 b=mod(bd*22.,2.)<.9?L(250.,150.,120.):L(255.,190.,140.);b=t>-.05?b:t>-.50?b*vec3(.66,.50,.74):b*vec3(.40,.30,.62);c=mix(c,b,.93);if(pd>R0*.955&&t>.35)c=L(255.,246.,220.);if(abs(rd-.24)<.05&&back==false){}}
 if(ring&&!back)c=mix(c,rc,.97);
 if(ring&&!back&&pd<R0*1.0&&rq.y>-.06)c=c;
 // sun disc
 if(sd<.075)c=L(255.,252.,236.); else if(sd<.088)c=L(255.,226.,150.);
 // cloud sea, far to near
 c=lay(c,p,-.02,.050,2.2,3.1,L(255.,232.,206.),L(247.,190.,178.),L(214.,160.,186.),ld,.7);
 c=lay(c,p,-.12,.070,1.7,8.4,L(255.,240.,214.),L(246.,170.,160.),L(178.,132.,186.),ld,1.);
 c=lay(c,p,-.24,.085,1.3,15.2,L(255.,246.,224.),L(120.,196.,206.),L(72.,138.,186.),ld,1.45);
 c=lay(c,p,-.39,.090,1.05,23.7,L(214.,250.,240.),L(52.,150.,180.),L(28.,84.,142.),ld,2.1);
 return c;}

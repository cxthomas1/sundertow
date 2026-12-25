// Cumulus that repeat in x. x runs 0..A, y is up, 1 = height of the picture. Front-most ball gives the form, two finer ball fields scallop the terminator like brushwork.
vec3 L(float r,float g,float b){return pow(vec3(r,g,b)/255.,vec3(2.2));}
float h1(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
vec2 h2(vec2 p){return vec2(h1(p),h1(p+17.7));}
float vp(float x,float y,float n,float s){vec2 p=vec2(x*n/A,y),i=floor(p),f=fract(p);f=f*f*(3.-2.*f);float a=mod(i.x,n),b=mod(i.x+1.,n);return mix(mix(h1(vec2(a,i.y)+s),h1(vec2(b,i.y)+s),f.x),mix(h1(vec2(a,i.y+1.)+s),h1(vec2(b,i.y+1.)+s),f.x),f.y);}
float topl(float x,float base,float amp,float n,float s){float a=vp(x,1.5,n,s),b=vp(x,2.5,n*2.3-fract(n*2.3),s+3.),c=vp(x,3.5,n*5.,s+7.);return base+amp*(1.7*a*a+.55*b+.22*c-.75);}
// smooth ball field: weights by height, so neighbours melt into each other
vec3 field(vec2 p,float sz,float s){float n=floor(A/sz+.5);sz=A/n;vec2 i=floor(p/sz);vec3 N=vec3(0,0,1e-3);float W=1e-3;for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 id=i+vec2(x,y),k=vec2(mod(id.x,n),id.y),r=h2(k+s);vec2 q=p-(id+.5+(r-.5)*.8)*sz;float R=sz*(.70+.3*h1(k+s+5.)),d=R*R-dot(q,q);if(d>0.){float z=sqrt(d),w=exp((z+r.y*sz*.2)/(sz*.10));N+=w*vec3(q,z)/R;W+=w;}}return N/W;}
// four tones: lit, half, shade, deep. haze: what the foot of the bank melts into. k: size of the balls
vec4 bank(vec4 bg,vec2 p,float base,float amp,float n,float s,float k,vec3 lit,vec3 hal,vec3 shd,vec3 deep,vec3 haze,vec2 ld,float foot){
 float bz=-1e3,bt=0.,W=0.,T=0.;vec3 N=vec3(0);float tau=.030*k;
 for(int q=0;q<4;q++){float z0=(q==0?.21:q==1?.125:q==2?.070:.036)*k;float m=floor(A/z0+.5),sz=A/m;vec2 i=floor(p/sz);
  for(int y=-2;y<=2;y++)for(int x=-2;x<=2;x++){vec2 id=i+vec2(x,y),kd=vec2(mod(id.x,m),id.y),r=h2(kd+s+float(q)*31.);vec2 ce=(id+.5+(r-.5)*.9)*sz;float R=sz*(.62+.42*h1(kd+s+5.+float(q)));
   float dp=topl(ce.x,base,amp,n,s)-ce.y-R*.45;if(dp<0.)continue;if(q==1&&(dp>sz*2.6||r.x>.9))continue;if(q==2&&(dp>sz*2.0||r.x>.75))continue;if(q==3&&(dp>sz*1.6||r.x>.55))continue;
   vec2 e=p-ce;e.y*=1.10;float d2=R*R-dot(e,e);if(d2<0.)continue;float z=sqrt(d2)+dp*1.0+r.y*.05*k-float(q)*.012*k;bz=max(bz,z);float w=exp((z-dp*.0)/tau-20.);W+=w;N+=w*vec3(e,sqrt(d2))/R;T+=w*dp;}}
 float tp=topl(p.x,base,amp,n,s);if(bz<-1e2){if(tp-p.y>.14*k){N=vec3(0,.2,1);bt=tp-p.y;}else return bg;}else{N/=W;bt=T/W;}
 vec3 f1=field(p,.060*k,s+61.),f2=field(p,.026*k,s+83.);float vb=dot(N,normalize(vec3(ld,.50)));N=normalize(N+vec3(f1.xy*.34+f2.xy*.17*smoothstep(.5,.2,abs(vb-.3)),0.));
 float v=dot(N,normalize(vec3(ld,.50)))-smoothstep(.02*k,.55*k,bt)*.50+.04*(vp(p.x,p.y*30./k,floor(40.*A/k),s)-.5);
 vec3 c=mix(deep,shd,smoothstep(-.22,-.10,v));c=mix(c,hal,smoothstep(.185,.215,v));c=mix(c,lit,smoothstep(.435,.455,v));c=mix(c,mix(c,vec3(1.,.995,.97),.6),smoothstep(.72,.80,v));
 c*=1.+.05*(vp(p.x,p.y*9./k,floor(9.*A/k),s+2.)-.5);
 c=mix(c,haze,smoothstep(foot*.15,foot,tp-p.y));return vec4(c,1.);}

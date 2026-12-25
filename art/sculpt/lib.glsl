// ---- SDF helpers. Work in bone space: front = +z, up = +y. In mirrored parts (sides:true) +x points away from the body. ----
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float smax(float a,float b,float k){return -smin(-a,-b,k);}
mat2 R2(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
vec3 rX(vec3 p,float a){p.yz=R2(a)*p.yz;return p;}
vec3 rY(vec3 p,float a){p.xz=R2(a)*p.xz;return p;}
vec3 rZ(vec3 p,float a){p.xy=R2(a)*p.xy;return p;}
float sph(vec3 p,vec3 c,float r){return length(p-c)-r;}
float ell(vec3 p,vec3 r){float k0=length(p/r),k1=length(p/(r*r));return k0*(k0-1.)/max(k1,1e-4);}
float box(vec3 p,vec3 b,float r){vec3 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-r;}
float tor(vec3 p,float R,float r){return length(vec2(length(p.xy)-R,p.z))-r;}          // ring lying in the xy plane
float cyl(vec3 p,float r,float h,float e){vec2 d=abs(vec2(length(p.xz),p.y))-vec2(r,h)+e;return min(max(d.x,d.y),0.)+length(max(d,0.))-e;} // along y
float cap(vec3 p,vec3 a,vec3 b,float r1,float r2){ // round cone between two joints
  vec3 ba=b-a;float l2=dot(ba,ba),rr=r1-r2,a2=l2-rr*rr,il2=1./l2;vec3 pa=p-a;float y=dot(pa,ba),z=y-l2;
  vec3 xx=pa*l2-ba*y;float x2=dot(xx,xx),y2=y*y*l2,z2=z*z*l2,k=sign(rr)*rr*rr*x2;
  if(sign(z)*a2*z2>k)return sqrt(x2+z2)*il2-r2; if(sign(y)*a2*y2<k)return sqrt(x2+y2)*il2-r1;
  return (sqrt(x2*a2*il2)+y*rr)*il2-r1;}
// nearest point on a quadratic bezier: returns param t, writes the offset vector
float bez(vec3 p,vec3 A,vec3 B,vec3 C,out vec3 off){
  float bt=0.,bd=1e9;for(int i=0;i<=6;i++){float t=float(i)/6.;vec3 q=mix(mix(A,B,t),mix(B,C,t),t)-p;float d=dot(q,q);if(d<bd){bd=d;bt=t;}}
  for(int i=0;i<4;i++){vec3 q=mix(mix(A,B,bt),mix(B,C,bt),bt)-p;vec3 d1=2.*mix(B-A,C-B,bt),d2=2.*(C-2.*B+A);
    float den=dot(d1,d1)+dot(q,d2);bt=clamp(bt-dot(q,d1)/max(den,1e-3),0.,1.);}
  off=p-mix(mix(A,B,bt),mix(B,C,bt),bt);return bt;}
float tube(vec3 p,vec3 A,vec3 B,vec3 C,float r1,float r2){vec3 o;float t=bez(p,A,B,C,o);return length(o)-mix(r1,r2,t);}
// tapered lock (hair, horns, tails): fat in the middle, pointed tip
float lock(vec3 p,vec3 A,vec3 B,vec3 C,float r){vec3 o;float t=bez(p,A,B,C,o);return (length(o)-r*(1.-t*t)*(.75+.5*t))*.8;}
// flat ribbon (scarf, cape, sash, blade): s = width direction
float ribbon(vec3 p,vec3 A,vec3 B,vec3 C,vec3 s,float w1,float w2,float th){vec3 o;float t=bez(p,A,B,C,o);s=normalize(s);
  float u=dot(o,s);vec3 r=o-s*u;vec2 q=vec2(abs(u)-mix(w1,w2,t)+th,length(r)-th*.3);return (length(max(q,0.))+min(max(q.x,q.y),0.)-th*.7)*.8;}

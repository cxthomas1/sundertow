"""Ink-and-cel renderer for concept figures. All our own code: solid parts (signed distance functions in C) on a skeleton,
three hard tones per material plus one highlight, cast shadows, and pen lines whose weight follows depth and light.
Used by humph.py. The C text is compiled once per change with gcc into out/concepts/v3/work_humph."""
import ctypes, hashlib, math, os, subprocess
import numpy as np
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
WORK = os.path.join(ROOT, 'out/concepts/v3/work_humph'); os.makedirs(WORK, exist_ok=True)

LIB = r'''
#include <math.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <omp.h>
typedef struct{float x,y,z;} V3;
typedef struct{int mat; float ink; float bias; int nosh;} Surf;
static float U[64]; static float PX=.02f;            /* PX: size of one sheet pixel at this depth, in local units */
#define PI 3.14159265f
static inline V3 v3(float x,float y,float z){V3 r={x,y,z};return r;}
static inline V3 add(V3 a,V3 b){return v3(a.x+b.x,a.y+b.y,a.z+b.z);}
static inline V3 sub(V3 a,V3 b){return v3(a.x-b.x,a.y-b.y,a.z-b.z);}
static inline V3 mul(V3 a,float k){return v3(a.x*k,a.y*k,a.z*k);}
static inline float dot(V3 a,V3 b){return a.x*b.x+a.y*b.y+a.z*b.z;}
static inline float len(V3 a){return sqrtf(dot(a,a));}
static inline float len2(float x,float y){return sqrtf(x*x+y*y);}
static inline V3 nrm(V3 a){float l=len(a);return mul(a,1.f/(l>1e-9f?l:1e-9f));}
static inline float mn(float a,float b){return a<b?a:b;}
static inline float mx(float a,float b){return a>b?a:b;}
static inline float cl(float x,float a,float b){return x<a?a:(x>b?b:x);}
static inline float mixf(float a,float b,float t){return a+(b-a)*t;}
static inline float ss(float a,float b,float x){float t=cl((x-a)/(b-a),0,1);return t*t*(3-2*t);}
static inline float smin(float a,float b,float k){float h=mx(k-fabsf(a-b),0)/k;return mn(a,b)-h*h*k*.25f;}
static inline float smax(float a,float b,float k){return -smin(-a,-b,k);}
/* chamfered join: leaves a flat facet instead of a soft roll */
static inline float cmax(float a,float b,float c){return mx(mx(a,b),(a+b+c)*.70710678f);}
static inline float cmin(float a,float b,float c){return -cmax(-a,-b,c);}
static inline V3 rX(V3 p,float a){float c=cosf(a),s=sinf(a);return v3(p.x,c*p.y-s*p.z,s*p.y+c*p.z);}
static inline V3 rY(V3 p,float a){float c=cosf(a),s=sinf(a);return v3(c*p.x+s*p.z,p.y,-s*p.x+c*p.z);}
static inline V3 rZ(V3 p,float a){float c=cosf(a),s=sinf(a);return v3(c*p.x-s*p.y,s*p.x+c*p.y,p.z);}
static inline float sph(V3 p,V3 c,float r){return len(sub(p,c))-r;}
static inline float ell(V3 p,V3 c,V3 r){V3 q=sub(p,c);V3 a=v3(q.x/r.x,q.y/r.y,q.z/r.z),b=v3(a.x/r.x,a.y/r.y,a.z/r.z);float k=len(a),m=len(b);return m<1e-6f?-mn(r.x,mn(r.y,r.z)):k*(k-1)/m;}
/* tapered capsule */
static inline float cap(V3 p,V3 a,V3 b,float ra,float rb){V3 q=sub(p,a),d=sub(b,a);float h=cl(dot(q,d)/dot(d,d),0,1);return len(sub(q,mul(d,h)))-mixf(ra,rb,h);}
static inline float box(V3 p,V3 c,V3 b,float r){V3 q=sub(p,c);float x=fabsf(q.x)-b.x+r,y=fabsf(q.y)-b.y+r,z=fabsf(q.z)-b.z+r;return len(v3(mx(x,0),mx(y,0),mx(z,0)))+mn(mx(x,mx(y,z)),0)-r;}
/* box with flat cut edges */
static inline float cbox(V3 p,V3 c,V3 b,float k){V3 q=sub(p,c);float x=fabsf(q.x)-b.x,y=fabsf(q.y)-b.y,z=fabsf(q.z)-b.z;return cmax(cmax(x,y,k),z,k);}
static inline float cylY(V3 p,V3 c,float r,float h,float k){V3 q=sub(p,c);return cmax(len2(q.x,q.z)-r,fabsf(q.y)-h,k);}
static inline float cylZ(V3 p,V3 c,float r,float h,float k){V3 q=sub(p,c);return cmax(len2(q.x,q.y)-r,fabsf(q.z)-h,k);}
static inline float cylX(V3 p,V3 c,float r,float h,float k){V3 q=sub(p,c);return cmax(len2(q.z,q.y)-r,fabsf(q.x)-h,k);}
static inline float torY(V3 p,V3 c,float R,float r){V3 q=sub(p,c);return len2(len2(q.x,q.z)-R,q.y)-r;}
static inline float oct2(float x,float y){x=fabsf(x);y=fabsf(y);return mx(mx(x,y),(x+y)*.70710678f);}
/* signed distance to a closed polygon */
static float poly(float x,float y,const float *P,int n){float d=1e9f,s=1;for(int i=0,j=n-1;i<n;j=i++){float ax=P[2*i],ay=P[2*i+1],bx=P[2*j],by=P[2*j+1];float ex=bx-ax,ey=by-ay,wx=x-ax,wy=y-ay;float t=cl((wx*ex+wy*ey)/(ex*ex+ey*ey),0,1);float qx=wx-ex*t,qy=wy-ey*t;d=mn(d,qx*qx+qy*qy);int c1=y>=ay,c2=y<by,c3=ex*wy>ey*wx;if((c1&&c2&&c3)||(!c1&&!c2&&!c3))s=-s;}return s*sqrtf(d);}
/* plate cut from a polygon, thickness 2h, flat cut edges k */
static inline float plate(float d2,float t,float h,float k){return cmax(d2,fabsf(t)-h,k);}
/* tube along points {x,y,z,r} */
static float tube(V3 p,const float *T,int n,float k){float d=1e9f;for(int i=0;i<n-1;i++){const float*a=T+4*i,*b=a+4;float e=cap(p,v3(a[0],a[1],a[2]),v3(b[0],b[1],b[2]),a[3],b[3]);d=k>0?smin(d,e,k):mn(d,e);}return d;}
/* loft along y: rows {y,cx,cz,rx,rz,facet}, rows ordered by y. facet 0 = round, 1 = eight flat planes */
static float loft(V3 p,const float *T,int n,float capk){
  float y=cl(p.y,T[0],T[6*(n-1)]);int i=0;while(i<n-2&&y>T[6*(i+1)])i++;
  const float*a=T+6*i,*b=a+6;const float*z=i>0?a-6:a,*c=i<n-2?b+6:b;float h=b[0]-a[0],t=(y-a[0])/h,v[5];
  for(int k=0;k<5;k++){float m0=(b[k+1]-z[k+1])/(b[0]-z[0])*h,m1=(c[k+1]-a[k+1])/(c[0]-a[0])*h;float t2=t*t,t3=t2*t;v[k]=(2*t3-3*t2+1)*a[k+1]+(t3-2*t2+t)*m0+(-2*t3+3*t2)*b[k+1]+(t3-t2)*m1;}
  float x=(p.x-v[0])/v[2],w=(p.z-v[1])/v[3];float r=len2(x,w);if(v[4]>0){float o=oct2(x,w)*1.02f;r=mixf(r,o,v[4]);}
  float d=(r-1)*mn(v[2],v[3]);float mid=(T[0]+T[6*(n-1)])*.5f,hh=(T[6*(n-1)]-T[0])*.5f;return smax(d,fabsf(p.y-mid)-hh,capk);}
/* cloth folds round a limb: rows {y, angle, slope, half length in rad, depth, line width px}. Returns the height to add; *ln = distance to the pen line */
static float folds(V3 p,const float *T,int n,float *ln){float a=atan2f(p.x,p.z),s=0,best=9;for(int i=0;i<n;i++){const float*f=T+6*i;float da=a-f[1];if(da>PI)da-=2*PI;if(da<-PI)da+=2*PI;float u=da/f[3];if(fabsf(u)<1){float k=1-u*u;float v=p.y-f[0]-f[2]*da+.10f*u*u;float w=.085f+.05f*k;float b=v/w,c=(v-1.5f*w)/(1.3f*w);b=1/(1+b*b);c=1/(1+c*c);s+=f[4]*k*(b*b-.75f*c*c);if(ln){float e=fabsf(v)-f[5]*PX*.5f*k*(1-.35f*u);if(k<.12f)e=9;best=mn(best,e);}}}if(ln)*ln=best;return s;}
static inline void INKL(Surf*s,float d,float w){if(fabsf(d)<w*PX*.5f)s->ink=1;}         /* pen line, w in sheet pixels */
static inline void SEAM(Surf*s,float d,float w){if(fabsf(d)<w*PX*.62f&&s->ink<.5f)s->ink=.5f;}   /* quieter line in the dark tone of the material */
/* a pen stroke between two points on a face seen along z, thick in the middle */
static inline float stroke(float x,float y,float ax,float ay,float bx,float by,float bend){float dx=bx-ax,dy=by-ay,l2=dx*dx+dy*dy;float t=((x-ax)*dx+(y-ay)*dy)/l2;if(t<0||t>1)return 9;float l=sqrtf(l2);float n=((x-ax)*-dy+(y-ay)*dx)/l-bend*4*t*(1-t);float w=4*t*(1-t);return fabsf(n)/mx(.05f,sqrtf(w));}
/* chipped enamel: jagged island round c */
static inline float tri(float x){x-=floorf(x);return fabsf(x-.5f)*4-1;}
static inline int chip(V3 p,V3 c,float r,float seed){V3 q=sub(p,c);float a=(atan2f(q.y,q.x)+PI)/(2*PI);float k=r*(.92f+.24f*tri(a*5+seed)+.16f*tri(a*2+seed*1.7f));return len(q)<k;}
'''

ENGINE = r'''
typedef float(*SDF)(V3); typedef void(*PNT)(V3,V3,Surf*);
typedef struct{SDF f;PNT c;int bone,group,mat;float bx,by,bz,br;float lip;} Part;
/*PARTS*/
typedef struct{float o[3],r[9],s;} Bone;       /* world = o + s * R * local ; r row-major, columns = axes */
static inline V3 toL(const Bone*b,V3 p){V3 q=v3(p.x-b->o[0],p.y-b->o[1],p.z-b->o[2]);float k=1/b->s;return v3((b->r[0]*q.x+b->r[3]*q.y+b->r[6]*q.z)*k,(b->r[1]*q.x+b->r[4]*q.y+b->r[7]*q.z)*k,(b->r[2]*q.x+b->r[5]*q.y+b->r[8]*q.z)*k);}
static inline V3 dL(const Bone*b,V3 q){return v3(b->r[0]*q.x+b->r[3]*q.y+b->r[6]*q.z,b->r[1]*q.x+b->r[4]*q.y+b->r[7]*q.z,b->r[2]*q.x+b->r[5]*q.y+b->r[8]*q.z);}
static inline V3 dW(const Bone*b,V3 q){return v3(b->r[0]*q.x+b->r[1]*q.y+b->r[2]*q.z,b->r[3]*q.x+b->r[4]*q.y+b->r[5]*q.z,b->r[6]*q.x+b->r[7]*q.y+b->r[8]*q.z);}
static int ready=0; static float BC[NP][4];
static void bounds(void){ /* tighten the bounding spheres by sampling; only parts in world space change between pictures */
  #pragma omp parallel for schedule(dynamic)
  for(int i=0;i<NP;i++){const Part*P=&PARTS[i];if(ready&&P->bone!=WORLD)continue;float R=P->br;int n=30;V3 lo=v3(1e9,1e9,1e9),hi=v3(-1e9,-1e9,-1e9);float st=2*R/n;int any=0;
    for(int x=0;x<=n;x++)for(int y=0;y<=n;y++)for(int z=0;z<=n;z++){V3 p=v3(P->bx-R+x*st,P->by-R+y*st,P->bz-R+z*st);if(P->f(p)<st*.9f){any=1;lo.x=mn(lo.x,p.x);lo.y=mn(lo.y,p.y);lo.z=mn(lo.z,p.z);hi.x=mx(hi.x,p.x);hi.y=mx(hi.y,p.y);hi.z=mx(hi.z,p.z);}}
    if(!any){BC[i][3]=-1;continue;}
    BC[i][0]=(lo.x+hi.x)/2;BC[i][1]=(lo.y+hi.y)/2;BC[i][2]=(lo.z+hi.z)/2;V3 c=v3(BC[i][0],BC[i][1],BC[i][2]);float r2=0;
    for(int x=0;x<=n;x++)for(int y=0;y<=n;y++)for(int z=0;z<=n;z++){V3 p=v3(P->bx-R+x*st,P->by-R+y*st,P->bz-R+z*st);if(P->f(p)<st*.9f)r2=mx(r2,len(sub(p,c)));}
    BC[i][3]=r2+st*.5f;}
  ready=1;
}
static float trace(int i,const Bone*B,V3 o,V3 d,float tmax,float eps){ /* world t or -1 */
  const Part*P=&PARTS[i];const Bone*b=&B[P->bone];V3 ol=toL(b,o),dl=dL(b,d);float k=1/b->s;V3 c=sub(ol,v3(BC[i][0],BC[i][1],BC[i][2]));float R=BC[i][3];
  float bb=dot(c,dl),cc=dot(c,c)-R*R,D=bb*bb-cc;if(D<0)return -1;D=sqrtf(D);float t=-bb-D,te=-bb+D;if(te<0)return -1;if(t<0)t=0;float tm=tmax*k;if(t>tm)return -1;
  for(int s=0;s<110;s++){V3 p=add(ol,mul(dl,t));float h=P->f(p);if(h<eps)return t*b->s;t+=h*P->lip;if(t>te||t>tm)return -1;}
  return -1;}
static float mapd(const Bone*B,const uint8_t*vis,V3 p,float lim){float d=lim;for(int i=0;i<NP;i++){if(!vis[i]||BC[i][3]<0)continue;const Bone*b=&B[PARTS[i].bone];V3 q=toL(b,p);float e=(len(sub(q,v3(BC[i][0],BC[i][1],BC[i][2])))-BC[i][3])*b->s;if(e>=d)continue;d=mn(d,PARTS[i].f(q)*b->s);}return d;}
/* cam: eye xyz, focal in px, cx, cy, then rotation 9 (rows right, up, back). mats: NM x {type, lit3, sh3, deep3, hi3, line3, th, hith} = 18 floats */
void render(int W,int H,const float*cam,const Bone*B,const uint8_t*vis,const float*u,const float*mats,int nm,float ssf,float lw,const float*Ld,int shadows,uint8_t*out,float*zout){
  memcpy(U,u,sizeof(U));PX=.02f;prep();bounds();
  V3 E=v3(cam[0],cam[1],cam[2]);float F=cam[3],CX=cam[4],CY=cam[5];const float*R=cam+6;V3 L=nrm(v3(Ld[0],Ld[1],Ld[2])),Rm=nrm(v3(Ld[3],Ld[4],Ld[5]));
  int N=W*H;float*Z=malloc(N*4);short*id=malloc(N*2);for(int i=0;i<N;i++){Z[i]=1e9f;id[i]=-1;}
  #define RAY(x,y) nrm(v3(R[0]*(x)+R[3]*(y)-R[6],R[1]*(x)+R[4]*(y)-R[7],R[2]*(x)+R[5]*(y)-R[8]))
  for(int i=0;i<NP;i++){if(!vis[i]||BC[i][3]<0)continue;const Bone*b=&B[PARTS[i].bone];V3 c=v3(BC[i][0],BC[i][1],BC[i][2]);V3 w=add(v3(b->o[0],b->o[1],b->o[2]),mul(dW(b,c),b->s));float r=BC[i][3]*b->s;V3 q=sub(w,E);
    float vx=R[0]*q.x+R[1]*q.y+R[2]*q.z,vy=R[3]*q.x+R[4]*q.y+R[5]*q.z,vz=-(R[6]*q.x+R[7]*q.y+R[8]*q.z);if(vz<r)continue;float pr=F*r/(vz-r)*1.02f+2;float sx=CX+F*vx/vz,sy=CY-F*vy/vz;
    int x0=cl(sx-pr,0,W),x1=cl(sx+pr,0,W),y0=cl(sy-pr,0,H),y1=cl(sy+pr,0,H);float eps=.25f*vz/F/b->s;
    #pragma omp parallel for schedule(dynamic,8)
    for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){V3 d=RAY((x+.5f-CX)/F,(CY-y-.5f)/F);float t=trace(i,B,E,d,Z[y*W+x],eps);if(t>0&&t<Z[y*W+x]){Z[y*W+x]=t;id[y*W+x]=i;}}
  }
  V3*NN=malloc(N*sizeof(V3)),*PP=malloc(N*sizeof(V3));uint8_t*tone=calloc(N,1);short*mt=malloc(N*2);uint8_t*ink=calloc(N,1);
  #pragma omp parallel for schedule(dynamic,8) firstprivate(PX)
  for(int y=0;y<H;y++)for(int x=0;x<W;x++){int k=y*W+x;mt[k]=-1;if(id[k]<0)continue;
    const Part*P=&PARTS[id[k]];const Bone*b=&B[P->bone];V3 d=RAY((x+.5f-CX)/F,(CY-y-.5f)/F);V3 w=add(E,mul(d,Z[k]));PP[k]=w;V3 p=toL(b,w);float e=.006f/b->s;
    V3 g=v3(P->f(v3(p.x+e,p.y,p.z))-P->f(v3(p.x-e,p.y,p.z)),P->f(v3(p.x,p.y+e,p.z))-P->f(v3(p.x,p.y-e,p.z)),P->f(v3(p.x,p.y,p.z+e))-P->f(v3(p.x,p.y,p.z-e)));V3 nl=nrm(g),n=nrm(dW(b,g));NN[k]=n;
    Surf s={P->mat,0,0,0};float pxl=Z[k]/F*ssf*lw/b->s;
    extern float PXs[];PXs[omp_get_thread_num()*16]=pxl;if(P->c)P->c(p,nl,&s);mt[k]=s.mat;const float*M=mats+18*s.mat;ink[k]=dot(n,d)>-.22f?0:s.ink>.9f?2:(s.ink>.4f?1:0);
    if(M[0]==2){tone[k]=1;continue;}
    float t=dot(n,L)+s.bias;int sh=0;float ao=1;
    if(shadows&&!s.nosh){if(t>0){V3 o=add(w,add(mul(n,.05f),mul(L,.05f)));for(int i=0;i<NP&&!sh;i++){if(!vis[i]||BC[i][3]<0)continue;if(mats[18*PARTS[i].mat]==2)continue;V3 oo=i==id[k]?add(o,mul(L,.12f)):o;if(trace(i,B,oo,L,30,.004f)>0)sh=1;}}
      ao=mn(mapd(B,vis,add(w,mul(n,.16f)),.16f)/.16f,mapd(B,vis,add(w,mul(n,.5f)),.5f)/.5f);}
    int T;float th=M[16];V3 V=mul(d,-1);
    if(M[0]==1){V3 rr=sub(mul(n,2*dot(n,V)),V);float a=dot(rr,nrm(v3(-.62f,.66f,.30f)))+s.bias;T=a>.80f?1:a>.52f?3:a>.12f?1:a>-.20f?2:a>-.42f?4:a>-.70f?2:1; /* 0 deep4 */
      if(sh)T=T==3?1:T==1?2:4;if(ao<.18f)T=4;tone[k]=T;continue;}
    T=t>th&&!sh?1:2;if(t<-.50f||ao<.22f)T=4;if(T==1&&ao<.30f)T=2;
    V3 h=nrm(add(L,V));if(T==1&&M[17]<1&&dot(n,h)>M[17])T=3;
    if(M[0]<.3f&&T!=1&&T!=3&&dot(n,V)<.36f&&dot(n,Rm)>.45f&&ao>.75f)T=5;
    tone[k]=T;}
  /* pen lines */
  uint8_t*pen=calloc(N,1);float SX=.55f,SY=-.83f; /* shadow side in the picture: right and down */
  int hw=(int)(12*ssf*lw)+2;(void)hw;
  float*rad=calloc(N,4);uint8_t*kind=calloc(N,1);short*own=malloc(N*2);
  for(int y=1;y<H-1;y++)for(int x=1;x<W-1;x++){int k=y*W+x;static const int DX[4]={1,-1,0,0},DY[4]={0,0,1,-1};
    if(id[k]<0)continue;float best=0;int kd=0;
    for(int q=0;q<4;q++){int j=(y+DY[q])*W+x+DX[q];V3 n=NN[k];float nx=R[0]*n.x+R[1]*n.y+R[2]*n.z,ny=R[3]*n.x+R[4]*n.y+R[5]*n.z,l=len2(nx,ny)+1e-5f;float side=(nx*SX+ny*SY)/l;
      if(id[j]<0){float w=(5.6f+1.9f*side)*ssf*lw;if(w>best||kd!=1){best=w;kd=1;}continue;}
      if(kd==1)continue;
      if(Z[j]<Z[k])continue; /* the nearer pixel owns the line */
      V3 df=sub(PP[j],PP[k]);float g1=fabsf(dot(NN[k],df)),g2=fabsf(dot(NN[j],df)),gap=mn(g1,g2);int gi=PARTS[id[k]].group,gj=PARTS[id[j]].group;float w=0;
      float pz=Z[k]/F;
      if(gi!=gj)w=1.9f+2.3f*ss(.05f,1.3f,gap);else if(gap>.045f+3*pz)w=.9f+3.0f*ss(.05f,.9f,gap);
      if(w>0){w*=(1+.28f*side)*ssf*lw;if(w>best){best=w;kd=gi!=gj?2:gap<.34f?5:6;}}
      else if(id[k]==id[j]&&mt[k]!=mt[j]&&mats[18*mt[k]]!=2&&mats[18*mt[j]]!=2){w=1.7f*ssf*lw;if(w>best){best=w;kd=3;}}
      else if(id[k]==id[j]&&mt[k]==mt[j]&&!(q&1)){int j2=j+(DY[q])*W+DX[q];if(j2>=0&&j2<N&&id[j2]==id[k]&&dot(NN[k],NN[j2])<.84f){w=1.3f*ssf*lw;if(w>best&&kd==0){best=w;kd=4;}}}
    }
    rad[k]=best;kind[k]=kd;}
  /* drop scraps: short runs of same-part lines, creases and seams */
  {int*st=malloc(N*4);uint8_t*seen=calloc(N,1);for(int pass=0;pass<2;pass++){memset(seen,0,N);
    #define HIT(j) (pass?ink[j]>0:(kind[j]>=4))
    for(int k=0;k<N;k++){if(seen[k]||!HIT(k))continue;int a=0,b=0,x0=W,x1=0,y0=H,y1=0,c5=0;st[b++]=k;seen[k]=1;
      while(a<b){int q=st[a++],X=q%W,Y=q/W;c5+=kind[q]>=5;if(X<x0)x0=X;if(X>x1)x1=X;if(Y<y0)y0=Y;if(Y>y1)y1=Y;for(int v=-1;v<=1;v++)for(int u=-1;u<=1;u++){int xx=X+u,yy=Y+v;if(xx<0||yy<0||xx>=W||yy>=H)continue;int j=yy*W+xx;if(!seen[j]&&HIT(j)){seen[j]=1;st[b++]=j;}}}
      if(mx(x1-x0,y1-y0)<(pass?4.5f:c5*2>b?20.f:9.f)*ssf*lw)for(int i=0;i<b;i++){if(pass)ink[st[i]]=0;else kind[st[i]]=0;}}}
    free(st);free(seen);}
  for(int y=1;y<H-1;y++)for(int x=1;x<W-1;x++){int k=y*W+x;if(!kind[k])continue;float r=kind[k]==1?rad[k]:rad[k]*.5f;int m=(int)ceilf(r);
    for(int b=-m;b<=m;b++)for(int a=-m;a<=m;a++){if(a*a+b*b>r*r)continue;int X=x+a,Y=y+b;if(X<0||Y<0||X>=W||Y>=H)continue;int j=Y*W+X;
      if(kind[k]==1){if(id[j]<0)pen[j]=2;else if(a*a+b*b<r*r*.05f)pen[j]=2;}
      else if(kind[k]==4||kind[k]==5){if(!pen[j]&&id[j]>=0&&PARTS[id[j]].group==PARTS[id[k]].group)pen[j]=1;}
      else if(id[j]>=0)pen[j]=2;}}
  int IR=29,IG=18,IB=48;if(U[60]+U[61]+U[62]>0){IR=U[60];IG=U[61];IB=U[62];}   /* ink: coloured for things made of light */
  #pragma omp parallel for
  for(int k=0;k<N;k++){uint8_t*o=out+4*k;if(zout)zout[k]=Z[k];if(pen[k]==2||(ink[k]==2&&id[k]>=0)){o[0]=IR;o[1]=IG;o[2]=IB;o[3]=255;continue;}
    if(id[k]<0){o[0]=IR;o[1]=IG;o[2]=IB;o[3]=0;continue;}
    const float*M=mats+18*mt[k];const float*c;int T=tone[k];if(pen[k]==1||ink[k]==1)c=M+13;else c=T==1?M+1:T==2?M+4:T==4?M+7:T==3?M+10:M+13;
    float r=c[0],g=c[1],b=c[2];if(T==5&&!pen[k]&&!ink[k]){c=M+4;r=c[0]*.45f+143*.55f;g=c[1]*.45f+190*.55f;b=c[2]*.45f+235*.55f;}
    o[0]=r;o[1]=g;o[2]=b;o[3]=255;}
  free(Z);free(id);free(NN);free(PP);free(tone);free(mt);free(ink);free(pen);free(rad);free(kind);free(own);
}
int nparts(void){return NP;}
'''

class Model:
    """parts: list of dicts name, bone, group, mat, at=(x,y,z,r) loose bounding sphere, sdf (C, uses p, returns float), paint (C, uses p, n, s)."""
    def __init__(self, parts, consts=''):
        self.parts = parts; self.bones = sorted({p['bone'] for p in parts}); bi = {b: i for i, b in enumerate(self.bones)}
        groups = {}; mats = []
        for p in parts:
            groups.setdefault(p['group'], len(groups))
            if p['mat'] not in mats: mats.append(p['mat'])
        self.src_parts = ''
        src = LIB.replace('static float PX=.02f;', 'float PXs[64*16];\n#define PX (PXs[omp_get_thread_num()*16])\n') .replace('PX=.02f;', '') + '/*MATS*/\n' + consts
        rows = []; seen = {}
        for i, p in enumerate(parts):
            if p['sdf'] in seen: f = seen[p['sdf']]
            else: f = f's_{i}'; seen[p['sdf']] = f; src += f"static float {f}(V3 p){{{p['sdf']}}}\n"
            c = '0'
            if p.get('paint'): c = f'c_{i}'; src += f"static void {c}(V3 p,V3 n,Surf*s){{{p['paint']}}}\n"
            x, y, z, r = p['at']; rows.append(f"{{{f},{c},{bi[p['bone']]},{groups[p['group']]},M_{p['mat']},{x}f,{y}f,{z}f,{r}f,{p.get('lip', .8)}f}}".replace('.0f', '.f').replace(' ', ''))
        import re
        self.mats = mats + sorted(set(re.findall(r'\bM_(\w+)', src)) - set(mats))
        src = src.replace('/*MATS*/', ''.join(f'#define M_{m} {i}\n' for i, m in enumerate(self.mats)))
        rows = [re.sub(r'(?<![\w.])(-?\d+)f', r'\1.f', r) for r in rows]
        eng = ENGINE.replace('/*PARTS*/', f'#define NP {len(parts)}\n#define WORLD {bi["world"]}\nstatic const Part PARTS[NP]={{\n' + ',\n'.join(rows) + '};\n').replace(' firstprivate(PX)', '').replace('PX=.02f;', 'for(int i=0;i<64;i++)PXs[i*16]=.02f;').replace('extern float PXs[];', '')
        src += eng; key = hashlib.md5(src.encode()).hexdigest()[:12]; so = os.path.join(WORK, f'm_{key}.so')
        if not os.path.exists(so):
            c = os.path.join(WORK, 'model.c'); open(c, 'w').write(src)
            for f in os.listdir(WORK):
                if f.startswith('m_') and f.endswith('.so'): os.remove(os.path.join(WORK, f))
            r = subprocess.run(['gcc', '-O3', '-march=native', '-ffast-math', '-fopenmp', '-shared', '-fPIC', '-w', '-o', so, c, '-lm'], capture_output=True, text=True)
            if r.returncode: raise SystemExit(r.stderr[:3000])
        self.lib = ctypes.CDLL(so)
    def render(self, W, H, eye, target, focal, bones, mats, u=(), hide=(), ss=3, lw=1.0, light=(-.52, .70, .50), rim=(.85, .25, -.45), shadows=True, center=None):
        """focal in sheet px. bones: name -> (o, R 3x3 columns = axes, scale). Returns uint8 RGBA (H, W)."""
        w, h = W*ss, H*ss; eye = np.array(eye, float); t = np.array(target, float); b = eye - t; b /= np.linalg.norm(b); r = np.cross([0, 1, 0], b); r /= np.linalg.norm(r); up = np.cross(b, r)
        cx, cy = center or (W/2, H/2); cam = np.array([*eye, focal*ss, cx*ss, cy*ss, *r, *up, *b], np.float32)
        B = np.zeros((len(self.bones), 13), np.float32)
        for i, n in enumerate(self.bones):
            o, R, s = bones[n]; B[i, :3] = o; B[i, 3:12] = np.asarray(R).reshape(9); B[i, 12] = s
        vis = np.array([not any(p['name'].startswith(q) for q in hide) for p in self.parts], np.uint8); uu = np.zeros(64, np.float32); uu[:len(u)] = u
        M = np.zeros((len(self.mats), 18), np.float32)
        for i, m in enumerate(self.mats):
            d = mats[m]; hx = lambda c: [int(c[k:k+2], 16) for k in (1, 3, 5)]
            M[i] = [d.get('type', 0), *hx(d['lit']), *hx(d.get('sh', d['lit'])), *hx(d.get('deep', d.get('sh', d['lit']))), *hx(d.get('hi', d['lit'])), *hx(d.get('line', d.get('deep', d['lit']))), d.get('th', .16), d.get('hith', 2)]
        out = np.zeros((h, w, 4), np.uint8); L = np.array([*light, *rim], np.float32); f = lambda a, t=ctypes.c_float: a.ctypes.data_as(ctypes.POINTER(t))
        self.lib.render(w, h, f(cam), f(B), f(vis, ctypes.c_uint8), f(uu), f(M), len(self.mats), ctypes.c_float(ss), ctypes.c_float(lw), f(L), int(shadows), f(out, ctypes.c_uint8), None)
        self.cam = (eye, r, up, b, focal, cx, cy)
        a = out[..., 3:].astype(np.float32); c = out[..., :3]*a; a4 = a.reshape(H, ss, W, ss, 1).mean((1, 3)); c4 = c.reshape(H, ss, W, ss, 3).mean((1, 3)); rgb = np.where(a4 > 0, c4/np.maximum(a4, 1e-3), 0)
        return np.concatenate([rgb, a4], 2).round().clip(0, 255).astype(np.uint8)
    def project(self, p):
        eye, r, up, b, f, cx, cy = self.cam; q = np.asarray(p, float) - eye; z = -q @ b; return cx + f*(q @ r)/z, cy - f*(q @ up)/z

# ---- small linear algebra for skeletons ----
def rot(x=0, y=0, z=0):
    """degrees; applied z, then x, then y."""
    a, b, c = map(math.radians, (x, y, z)); X = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]]); Y = np.array([[math.cos(b), 0, math.sin(b)], [0, 1, 0], [-math.sin(b), 0, math.cos(b)]]); Z = np.array([[math.cos(c), -math.sin(c), 0], [math.sin(c), math.cos(c), 0], [0, 0, 1]]); return Y @ X @ Z
def unit(v): v = np.asarray(v, float); return v/np.linalg.norm(v)
def frame(y, z):
    """axes as columns from an exact y direction and a wished z direction."""
    y = unit(y); x = unit(np.cross(y, z)); return np.stack([x, y, np.cross(x, y)], 1)
def ik(a, c, l1, l2, hint):
    a, c = np.asarray(a, float), np.asarray(c, float); d = c - a; L = np.linalg.norm(d); m = min(L, (l1 + l2)*.999)
    if L > m + 1e-6: print(f'  ik: target {L:.2f} is out of reach {l1+l2:.2f}'); c = a + d/L*m
    u = d/L; k = (l1*l1 - l2*l2 + m*m)/(2*m); h = math.sqrt(max(l1*l1 - k*k, 0)); v = np.asarray(hint, float); v = unit(v - u*(v @ u)); return a + u*k + v*h, c, v

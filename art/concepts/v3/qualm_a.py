"""QUALM, direction A, "THE ECLIPSE". One solid figure on a skeleton, inked like Humph and High Five.
python3 art/concepts/v3/qualm_a.py            -> out/concepts/v3/qualm_a.png and qualm_a_figure.png
python3 art/concepts/v3/qualm_a.py work VIEW OUT [ss]   -> one view for checking (VIEW: main, face, act)
Two kinds of form go into one picture: solid parts (signed distance functions in C: head, body, hands, shard, comets) and
cloth (surfaces with folds: mantle, robe, collar, hair). Both get the same three hard tones and the same pen.
The inside of mantle and hair is an opening: its picture is fixed on the sheet, not on the cloth, like a window.
Units: she is 17.5 high. World: x right in the picture, y up, z to the viewer. The opponent stands on the left."""
import ctypes, hashlib, math, os, subprocess, sys, tempfile
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy.interpolate import CubicSpline
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter, grey_dilation, map_coordinates, zoom
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(os.path.dirname(HERE), 'v2'))
from humph_render import LIB, rot, unit, frame, ik, ROOT      # the C vocabulary for solid parts and the skeleton helpers of the approved Humph
OUT = os.path.join(ROOT, 'out/concepts/v3'); os.makedirs(OUT, exist_ok=True)
CACHE = os.path.join(tempfile.gettempdir(), 'qualm_a_build'); os.makedirs(CACHE, exist_ok=True)
INK = (29, 18, 48)
V = lambda *a: np.array(a, float)
hx = lambda c: tuple(int(c[k:k+2], 16) for k in (1, 3, 5))

# type 0 = three hard tones, 2 = flat light, 3 = opening into space
MATS = dict(
    skin=dict(lit='#e2eff8', sh='#6e98c8', deep='#27407f', hi='#ffffff', line='#27407f', th=.22, hith=2),
    robe=dict(lit='#4c5284', sh='#2a2b53', deep='#171634', hi='#8c9bd0', line='#131129', th=.44, hith=.985),
    robe2=dict(lit='#2e2e54', sh='#1e1d3d', deep='#121029', hi='#6673a8', line='#0e0b20', th=.16, hith=.97),
    black=dict(lit='#231e3c', sh='#161228', deep='#0c0919', hi='#231e3c', line='#36345c', th=.24, hith=2),
    burnt=dict(lit='#4a4166', sh='#271f3e', deep='#140e24', hi='#8f8ab4', line='#0f0a1c', th=.12, hith=.95),
    nail=dict(lit='#3b3560', sh='#211a3a', deep='#130d24', hi='#a9b8e0', line='#130d24', th=.05, hith=.93),
    lip=dict(lit='#4063a4', sh='#1d2f66', deep='#141f4a', hi='#a9cbe8', line='#1c2d5e', th=.1, hith=2),
    ice=dict(lit='#a9c4e2', sh='#4d6aa3', deep='#222f63', hi='#ffffff', line='#1b2450', th=.26, hith=.965),
    space=dict(type=3, lit='#ffffff', line='#5f86e6'),
    hair=dict(type=3, lit='#000000', line='#7fa8f5'),
    light=dict(type=2, lit='#c9f1ff'), white=dict(type=2, lit='#ffffff'), glow=dict(type=2, lit='#5cbcf2'), pale=dict(type=2, lit='#c9f1ff'),
    deep_=dict(type=2, lit='#2f7fd6'), ink=dict(type=2, lit='#1d1230'), lash=dict(type=2, lit='#141033'),
)

ENGINE = r'''
typedef float(*SDF)(V3); typedef void(*PNT)(V3,V3,Surf*);
typedef struct{SDF f;PNT c;int bone,group,mat;float bx,by,bz,br;float lip;} Part;
/*PARTS*/
typedef struct{float o[3],r[9],s;} Bone;
static inline V3 toL(const Bone*b,V3 p){V3 q=v3(p.x-b->o[0],p.y-b->o[1],p.z-b->o[2]);float k=1/b->s;return v3((b->r[0]*q.x+b->r[3]*q.y+b->r[6]*q.z)*k,(b->r[1]*q.x+b->r[4]*q.y+b->r[7]*q.z)*k,(b->r[2]*q.x+b->r[5]*q.y+b->r[8]*q.z)*k);}
static inline V3 dL(const Bone*b,V3 q){return v3(b->r[0]*q.x+b->r[3]*q.y+b->r[6]*q.z,b->r[1]*q.x+b->r[4]*q.y+b->r[7]*q.z,b->r[2]*q.x+b->r[5]*q.y+b->r[8]*q.z);}
static inline V3 dW(const Bone*b,V3 q){return v3(b->r[0]*q.x+b->r[1]*q.y+b->r[2]*q.z,b->r[3]*q.x+b->r[4]*q.y+b->r[5]*q.z,b->r[6]*q.x+b->r[7]*q.y+b->r[8]*q.z);}
static int ready=0; static float BC[NP][4];
static void bounds(void){ if(ready)return;
  #pragma omp parallel for schedule(dynamic)
  for(int i=0;i<NP;i++){const Part*P=&PARTS[i];float R=P->br;int n=30;V3 lo=v3(1e9,1e9,1e9),hi=v3(-1e9,-1e9,-1e9);float st=2*R/n;int any=0;
    for(int x=0;x<=n;x++)for(int y=0;y<=n;y++)for(int z=0;z<=n;z++){V3 p=v3(P->bx-R+x*st,P->by-R+y*st,P->bz-R+z*st);if(P->f(p)<st*.9f){any=1;lo.x=mn(lo.x,p.x);lo.y=mn(lo.y,p.y);lo.z=mn(lo.z,p.z);hi.x=mx(hi.x,p.x);hi.y=mx(hi.y,p.y);hi.z=mx(hi.z,p.z);}}
    if(!any){BC[i][3]=-1;continue;}
    BC[i][0]=(lo.x+hi.x)/2;BC[i][1]=(lo.y+hi.y)/2;BC[i][2]=(lo.z+hi.z)/2;V3 c=v3(BC[i][0],BC[i][1],BC[i][2]);float r2=0;
    for(int x=0;x<=n;x++)for(int y=0;y<=n;y++)for(int z=0;z<=n;z++){V3 p=v3(P->bx-R+x*st,P->by-R+y*st,P->bz-R+z*st);if(P->f(p)<st*.9f)r2=mx(r2,len(sub(p,c)));}
    BC[i][3]=r2+st*.5f;}
  ready=1;}
static float trace(int i,const Bone*B,V3 o,V3 d,float tmax,float eps){
  const Part*P=&PARTS[i];const Bone*b=&B[P->bone];V3 ol=toL(b,o),dl=dL(b,d);float k=1/b->s;V3 c=sub(ol,v3(BC[i][0],BC[i][1],BC[i][2]));float R=BC[i][3];
  float bb=dot(c,dl),cc=dot(c,c)-R*R,D=bb*bb-cc;if(D<0)return -1;D=sqrtf(D);float t=-bb-D,te=-bb+D;if(te<0)return -1;if(t<0)t=0;float tm=tmax*k;if(t>tm)return -1;
  for(int s=0;s<200;s++){V3 p=add(ol,mul(dl,t));float h=P->f(p);if(h<eps)return t*b->s;t+=h*P->lip;if(t>te||t>tm)return -1;}
  return -1;}
static float mapd(const Bone*B,const uint8_t*vis,V3 p,float lim){float d=lim;for(int i=0;i<NP;i++){if(!vis[i]||BC[i][3]<0)continue;const Bone*b=&B[PARTS[i].bone];V3 q=toL(b,p);float e=(len(sub(q,v3(BC[i][0],BC[i][1],BC[i][2])))-BC[i][3])*b->s;if(e>=d)continue;d=mn(d,PARTS[i].f(q)*b->s);}return d;}
/* triangles: p = x,y,depth (larger = nearer) and 1/w */
static void tri3(const float*a,const float*b,const float*c,int W,int H,int k,float*Z,int*tid,float*b1,float*b2,int persp){
  float A=(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0]);if(fabsf(A)<1e-9f)return;float q=1.f/A;
  int x0=(int)floorf(mn(a[0],mn(b[0],c[0]))),x1=(int)ceilf(mx(a[0],mx(b[0],c[0]))),y0=(int)floorf(mn(a[1],mn(b[1],c[1]))),y1=(int)ceilf(mx(a[1],mx(b[1],c[1])));if(x0<0)x0=0;if(y0<0)y0=0;if(x1>W-1)x1=W-1;if(y1>H-1)y1=H-1;
  for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){float X=x+.5f,Y=y+.5f;float v=((X-a[0])*(c[1]-a[1])-(Y-a[1])*(c[0]-a[0]))*q,w=((b[0]-a[0])*(Y-a[1])-(b[1]-a[1])*(X-a[0]))*q,u=1-v-w;if(u<-1e-5f||v<-1e-5f||w<-1e-5f)continue;
    int i=y*W+x;if(persp){float s=u*a[2]+v*b[2]+w*c[2],z=1/s;if(z<Z[i]){Z[i]=z;tid[i]=k;b1[i]=v*b[2]/s;b2[i]=w*c[2]/s;}}else{float z=u*a[2]+v*b[2]+w*c[2];if(z>Z[i])Z[i]=z;}}}
/* VX: nv x 9 (pos, normal, u, v, e). TR: nt x 3. TP: mesh part per triangle. MP: per mesh part 8 floats {front, back, group, band width, band material, casts, fold line, rim} */
void render(int W,int H,const float*cam,const Bone*B,const uint8_t*vis,const float*u,const float*mats,int nm,float ssf,float lw,const float*Ld,int nv,const float*VX,int nt,const int*TR,const int*TP,const float*MP,const uint8_t*tex,const uint8_t*tex2,uint8_t*out,int*pidout,float*zout){
  memcpy(U,u,sizeof(U));for(int i=0;i<64;i++)PXs[i*16]=.02f;bounds();
  V3 E=v3(cam[0],cam[1],cam[2]);float F=cam[3],CX=cam[4],CY=cam[5];const float*R=cam+6;V3 L=nrm(v3(Ld[0],Ld[1],Ld[2])),Rm=nrm(v3(Ld[3],Ld[4],Ld[5]));
  int N=W*H;float*Z=malloc(N*4);int*id=malloc(N*4);for(int i=0;i<N;i++){Z[i]=1e9f;id[i]=-1;}
  #define RAY(x,y) nrm(v3(R[0]*(x)+R[3]*(y)-R[6],R[1]*(x)+R[4]*(y)-R[7],R[2]*(x)+R[5]*(y)-R[8]))
  for(int i=0;i<NP;i++){if(!vis[i]||BC[i][3]<0)continue;const Bone*b=&B[PARTS[i].bone];V3 c=v3(BC[i][0],BC[i][1],BC[i][2]);V3 w=add(v3(b->o[0],b->o[1],b->o[2]),mul(dW(b,c),b->s));float r=BC[i][3]*b->s;V3 q=sub(w,E);
    float vx=R[0]*q.x+R[1]*q.y+R[2]*q.z,vy=R[3]*q.x+R[4]*q.y+R[5]*q.z,vz=-(R[6]*q.x+R[7]*q.y+R[8]*q.z);if(vz<r)continue;float pr=F*r/(vz-r)*1.02f+2;float sx=CX+F*vx/vz,sy=CY-F*vy/vz;
    int x0=cl(sx-pr,0,W),x1=cl(sx+pr,0,W),y0=cl(sy-pr,0,H),y1=cl(sy+pr,0,H);float eps=.25f*vz/F/b->s;
    #pragma omp parallel for schedule(dynamic,8)
    for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){V3 d=RAY((x+.5f-CX)/F,(CY-y-.5f)/F);float t=trace(i,B,E,d,Z[y*W+x],eps);if(t>0&&t<Z[y*W+x]){Z[y*W+x]=t;id[y*W+x]=i;}}}
  /* cloth: depth is along the view axis, turned into ray length before the comparison */
  float*MZ=malloc(N*4),*b1=malloc(N*4),*b2=malloc(N*4);int*tid=malloc(N*4);for(int i=0;i<N;i++){MZ[i]=1e9f;tid[i]=-1;}
  float*SP=malloc(nv*12+12);for(int i=0;i<nv;i++){V3 q=sub(v3(VX[9*i],VX[9*i+1],VX[9*i+2]),E);float vx=R[0]*q.x+R[1]*q.y+R[2]*q.z,vy=R[3]*q.x+R[4]*q.y+R[5]*q.z,vz=-(R[6]*q.x+R[7]*q.y+R[8]*q.z);SP[3*i]=CX+F*vx/vz;SP[3*i+1]=CY-F*vy/vz;SP[3*i+2]=1/vz;}
  for(int k=0;k<nt;k++)tri3(SP+3*TR[3*k],SP+3*TR[3*k+1],SP+3*TR[3*k+2],W,H,k,MZ,tid,b1,b2,1);
  #define SQ 1800
  V3 lu=nrm(v3(L.z,0,-L.x)),lv=v3(L.y*lu.z-L.z*lu.y,L.z*lu.x-L.x*lu.z,L.x*lu.y-L.y*lu.x);float*SM=malloc(SQ*SQ*4);for(int i=0;i<SQ*SQ;i++)SM[i]=-1e9f;float lo0=1e9f,lo1=1e9f,hi0=-1e9f,hi1=-1e9f;float*LP=malloc(nv*12+12);
  for(int i=0;i<nv;i++){V3 q=v3(VX[9*i],VX[9*i+1],VX[9*i+2]);LP[3*i]=dot(q,lu);LP[3*i+1]=dot(q,lv);LP[3*i+2]=dot(q,L);lo0=mn(lo0,LP[3*i]);hi0=mx(hi0,LP[3*i]);lo1=mn(lo1,LP[3*i+1]);hi1=mx(hi1,LP[3*i+1]);}
  float lk=(SQ-4)/mx(mx(hi0-lo0,hi1-lo1),1e-3f);for(int i=0;i<nv;i++){LP[3*i]=(LP[3*i]-lo0)*lk+2;LP[3*i+1]=(LP[3*i+1]-lo1)*lk+2;}
  for(int k=0;k<nt;k++)if(MP[8*TP[k]+5]>0)tri3(LP+3*TR[3*k],LP+3*TR[3*k+1],LP+3*TR[3*k+2],SQ,SQ,k,SM,0,0,0,0);
  V3*NN=malloc(N*sizeof(V3)),*PP=malloc(N*sizeof(V3));uint8_t*tone=calloc(N,1);short*mt=malloc(N*2);uint8_t*ink=calloc(N,1);short*grp=malloc(N*2);
  #pragma omp parallel for schedule(dynamic,8)
  for(int y=0;y<H;y++)for(int x=0;x<W;x++){int k=y*W+x;mt[k]=-1;grp[k]=-1;V3 d=RAY((x+.5f-CX)/F,(CY-y-.5f)/F);int mesh=0;
    if(tid[k]>=0){float ca=-(R[6]*d.x+R[7]*d.y+R[8]*d.z);float t=MZ[k]/ca;if(t<Z[k]){Z[k]=t;mesh=1;id[k]=NP+TP[tid[k]];}}
    if(id[k]<0)continue;V3 w=add(E,mul(d,Z[k])),n;PP[k]=w;Surf s={0,0,0,0,0};float px1=Z[k]/F*ssf*lw;int self=-1;float rimk=1;
    if(mesh){const int*T=TR+3*tid[k];float a[9];float w1=b1[k],w2=b2[k],w0=1-w1-w2;for(int j=0;j<9;j++)a[j]=w0*VX[9*T[0]+j]+w1*VX[9*T[1]+j]+w2*VX[9*T[2]+j];n=nrm(v3(a[3],a[4],a[5]));
      const float*A=SP+3*T[0],*Bb=SP+3*T[1],*C=SP+3*T[2];float ar=(Bb[0]-A[0])*(C[1]-A[1])-(Bb[1]-A[1])*(C[0]-A[0]);int back=ar>0;{V3 A0=v3(VX[9*T[0]],VX[9*T[0]+1],VX[9*T[0]+2]),A1=v3(VX[9*T[1]],VX[9*T[1]+1],VX[9*T[1]+2]),A2=v3(VX[9*T[2]],VX[9*T[2]+1],VX[9*T[2]+2]);V3 e1=sub(A1,A0),e2=sub(A2,A0);V3 gn=v3(e1.y*e2.z-e1.z*e2.y,e1.z*e2.x-e1.x*e2.z,e1.x*e2.y-e1.y*e2.x);if(dot(gn,d)>0)gn=mul(gn,-1);if(dot(gn,n)<0)n=mul(n,-1);}const float*m=MP+8*TP[tid[k]];s.mat=(int)(back?m[1]:m[0]);grp[k]=1000+(int)m[2];rimk=m[7];
      if(m[3]>0&&a[8]<m[3])s.mat=(int)m[4];}
    else{const Part*P=&PARTS[id[k]];const Bone*b=&B[P->bone];V3 p=toL(b,w);float e=.006f/b->s;self=id[k];
      V3 g=v3(P->f(v3(p.x+e,p.y,p.z))-P->f(v3(p.x-e,p.y,p.z)),P->f(v3(p.x,p.y+e,p.z))-P->f(v3(p.x,p.y-e,p.z)),P->f(v3(p.x,p.y,p.z+e))-P->f(v3(p.x,p.y,p.z-e)));V3 nl=nrm(g);n=nrm(dW(b,g));s.mat=P->mat;PXs[omp_get_thread_num()*16]=px1/b->s;if(P->c)P->c(p,nl,&s);grp[k]=P->group;}
    NN[k]=n;mt[k]=s.mat;const float*M=mats+18*s.mat;ink[k]=dot(n,d)>-.16f?0:s.ink>.9f?2:(s.ink>.4f?1:0);
    if(M[0]==2){tone[k]=1;continue;}
    float t=dot(n,L)+s.bias;int sh=0;float ao=1;
    if(!s.nosh){if(t>0){V3 o=add(w,add(mul(n,.05f),mul(L,.05f)));
        int sx=(int)((dot(o,lu)-lo0)*lk+2),sy=(int)((dot(o,lv)-lo1)*lk+2);if(sx>=0&&sy>=0&&sx<SQ&&sy<SQ&&SM[sy*SQ+sx]>dot(o,L)+.14f)sh=1;
        for(int i=0;i<NP&&!sh;i++){if(!vis[i]||BC[i][3]<0)continue;if(mats[18*PARTS[i].mat]==2)continue;V3 oo=i==self?add(o,mul(L,.12f)):o;if(trace(i,B,oo,L,30,.004f)>0)sh=1;}}
      ao=mn(mapd(B,vis,add(w,mul(n,.16f)),.16f)/.16f,mapd(B,vis,add(w,mul(n,.5f)),.5f)/.5f);}
    float th=M[16];V3 VV=mul(d,-1);int T=t>th&&!sh?1:2;if(t<-.50f||ao<.20f)T=4;if(T==1&&ao<.30f)T=2;
    V3 h=nrm(add(L,VV));if(T==1&&M[17]<1&&dot(n,h)>M[17])T=3;
    if(s.tone)T=s.tone;
    else if(M[0]<.3f&&rimk>0&&T!=1&&T!=3&&dot(n,VV)<.36f*rimk&&dot(n,Rm)>.45f&&ao>.6f)T=5;
    tone[k]=T;}
  /* pen lines */
  uint8_t*pen=calloc(N,1);float SX=.55f,SY=-.83f;float*rad=calloc(N,4);uint8_t*kind=calloc(N,1);
  for(int y=1;y<H-1;y++)for(int x=1;x<W-1;x++){int k=y*W+x;static const int DX[4]={1,-1,0,0},DY[4]={0,0,1,-1};if(id[k]<0)continue;float best=0;int kd=0;
    for(int q=0;q<4;q++){int j=(y+DY[q])*W+x+DX[q];V3 n=NN[k];float nx=R[0]*n.x+R[1]*n.y+R[2]*n.z,ny=R[3]*n.x+R[4]*n.y+R[5]*n.z,l=len2(nx,ny)+1e-5f;float side=(nx*SX+ny*SY)/l;
      if(id[j]<0){float w=(5.2f+1.7f*side)*ssf*lw;if(w>best||kd!=1){best=w;kd=1;}continue;}
      if(kd==1)continue;if(Z[j]<Z[k])continue;
      V3 df=sub(PP[j],PP[k]);float g1=fabsf(dot(NN[k],df)),g2=fabsf(dot(NN[j],df)),gap=mn(g1,g2);float w=0,pz=Z[k]/F;int gi=grp[k],gj=grp[j];
      if(gi!=gj)w=1.9f+2.3f*ss(.05f,1.3f,gap);else if(gap>.045f+3*pz)w=.9f+3.0f*ss(.05f,.9f,gap);
      if(w>0){w*=(1+.28f*side)*ssf*lw;if(w>best){best=w;kd=gi!=gj?2:gap<.34f?5:6;}}
      else if(id[k]==id[j]&&mt[k]!=mt[j]&&mats[18*mt[k]]!=2&&mats[18*mt[j]]!=2){w=1.7f*ssf*lw;if(w>best){best=w;kd=3;}}
      else if(id[k]==id[j]&&id[k]<NP&&mt[k]==mt[j]&&!(q&1)){int j2=j+(DY[q])*W+DX[q];if(j2>=0&&j2<N&&id[j2]==id[k]&&dot(NN[k],NN[j2])<.84f){w=1.3f*ssf*lw;if(w>best&&kd==0){best=w;kd=4;}}}}
    rad[k]=best;kind[k]=kd;}
  {int*st=malloc(N*4);uint8_t*seen=calloc(N,1);for(int pass=0;pass<2;pass++){memset(seen,0,N);
    #define HIT(j) (pass?ink[j]>0:(kind[j]>=4))
    for(int k=0;k<N;k++){if(seen[k]||!HIT(k))continue;int a=0,b=0,x0=W,x1=0,y0=H,y1=0,c5=0;st[b++]=k;seen[k]=1;
      while(a<b){int q=st[a++],X=q%W,Y=q/W;c5+=kind[q]>=5;if(X<x0)x0=X;if(X>x1)x1=X;if(Y<y0)y0=Y;if(Y>y1)y1=Y;for(int v=-1;v<=1;v++)for(int u=-1;u<=1;u++){int xx=X+u,yy=Y+v;if(xx<0||yy<0||xx>=W||yy>=H)continue;int j=yy*W+xx;if(!seen[j]&&HIT(j)){seen[j]=1;st[b++]=j;}}}
      if(mx(x1-x0,y1-y0)<(pass?4.5f:c5*2>b?16.f:9.f)*ssf*lw)for(int i=0;i<b;i++){if(pass)ink[st[i]]=0;else kind[st[i]]=0;}}}
    free(st);free(seen);}
  for(int y=1;y<H-1;y++)for(int x=1;x<W-1;x++){int k=y*W+x;if(!kind[k])continue;float r=kind[k]==1?rad[k]:rad[k]*.5f;int m=(int)ceilf(r);
    for(int b=-m;b<=m;b++)for(int a=-m;a<=m;a++){if(a*a+b*b>r*r)continue;int X=x+a,Y=y+b;if(X<0||Y<0||X>=W||Y>=H)continue;int j=Y*W+X;
      if(kind[k]==1){if(a*a+b*b<=1)if(id[j]>=0)pen[j]=2;}
      else if(kind[k]==4||kind[k]==5){if(!pen[j]&&id[j]>=0&&grp[j]==grp[k])pen[j]=1;}
      else if(id[j]>=0)pen[j]=2;}}
  #pragma omp parallel for
  for(int k=0;k<N;k++){uint8_t*o=out+4*k;pidout[k]=id[k];if(zout)zout[k]=Z[k];if(pen[k]==2||(ink[k]==2&&id[k]>=0)){o[0]=29;o[1]=18;o[2]=48;o[3]=255;continue;}
    if(id[k]<0){o[0]=29;o[1]=18;o[2]=48;o[3]=0;continue;}
    const float*M=mats+18*mt[k];const float*c;int T=tone[k];float r,g,b;
    if(M[0]==3&&!(pen[k]==1||ink[k]==1)){const uint8_t*t=(M[1]>254?tex:tex2)+3*k;float q=(t[0]+t[1]+t[2]>640)?1:T==4?.62f:T==2?.80f:T==5?.80f:1;r=t[0]*q;g=t[1]*q;b=t[2]*q;}
    else{if(pen[k]==1||ink[k]==1)c=M+13;else c=T==1?M+1:T==2?M+4:T==4?M+7:T==3?M+10:M+13;r=c[0];g=c[1];b=c[2];if(T==5&&!pen[k]&&!ink[k]){c=M+4;r=c[0]*.35f+150*.65f;g=c[1]*.35f+214*.65f;b=c[2]*.35f+250*.65f;}}
    o[0]=r;o[1]=g;o[2]=b;o[3]=255;}
  free(Z);free(id);free(NN);free(PP);free(tone);free(mt);free(ink);free(pen);free(rad);free(kind);free(MZ);free(b1);free(b2);free(tid);free(SP);free(LP);free(SM);free(grp);
}
'''

# ------------------------------------------------------------------ solid parts
CONST = r'''
static const float CH[]={-.45f,0,0,.70f,.52f,.1f, .10f,0,.02f,.70f,.53f,.1f, .9f,0,.06f,.90f,.66f,.1f, 1.7f,0,.06f,1.08f,.74f,.1f, 2.35f,0,.00f,1.10f,.70f,.1f, 2.85f,0,-.04f,.78f,.54f,.1f, 3.2f,0,-.04f,.44f,.42f,0};
static float chest(V3 p){float d=loft(p,CH,7,.2f);V3 q=v3(fabsf(p.x),p.y,p.z);d=smin(d,cap(q,v3(.1f,2.62f,-.06f),v3(1.28f,2.46f,-.05f),.36f,.38f),.3f);return smin(d,ell(q,v3(.40f,1.72f,.46f),v3(.46f,.44f,.36f)),.42f);}
static const float PE[]={-1.4f,0,0,.92f,.70f,.1f, -.7f,0,-.03f,1.06f,.76f,.1f, 0,0,-.02f,1.0f,.70f,.1f, .6f,0,0,.80f,.58f,.1f, 1.2f,0,0,.70f,.52f,.1f};
static const float UA[]={-3.1f,0,0,.26f,.28f,.1f, -2.0f,0,.0f,.33f,.36f,.1f, -1.0f,0,.02f,.38f,.41f,.1f, -.3f,0,0,.42f,.43f,.1f, .1f,0,0,.38f,.40f,0, .35f,0,0,.26f,.28f,0};
/* sleeve: narrow at the elbow, wider at the wrist, cut to a point over the back of the hand */
static const float FA[]={-2.95f,0,0,.46f,.40f,.1f, -2.3f,0,0,.40f,.38f,.1f, -1.4f,0,.01f,.34f,.36f,.1f, -.5f,0,.02f,.34f,.36f,.1f, 0,0,0,.31f,.33f,.1f, .3f,0,0,.24f,.26f,0};
static const float SHN[]={-4.5f,0,0,.22f,.26f,.1f, -3.2f,0,-.06f,.32f,.38f,.1f, -2.0f,0,-.10f,.42f,.48f,.1f, -.6f,0,0,.42f,.46f,.1f, 0,0,.02f,.44f,.46f,.1f, .4f,0,0,.36f,.38f,0};
static const float THG[]={-4.4f,0,.02f,.40f,.42f,.1f, -2.4f,0,.05f,.54f,.58f,.1f, -.6f,0,0,.66f,.68f,.1f, .2f,0,0,.60f,.62f,0};
static const float BOOT[]={-2.45f,0,.16f,.02f,.03f,0, -2.0f,0,.13f,.10f,.10f,.1f, -1.45f,0,.08f,.19f,.19f,.1f, -.85f,0,.02f,.25f,.30f,.1f, -.38f,0,-.10f,.24f,.38f,.1f, .05f,0,-.03f,.21f,.26f,.1f, .6f,0,0,.24f,.28f,.1f, 1.3f,0,0,.33f,.37f,.1f, 1.6f,0,0,.38f,.42f,0};
/* ---- head: chin at y 0.05, crown at 2.5, front +z ---- */
static float skull(V3 p){V3 q=v3(sqrtf(p.x*p.x+.0012f),p.y,p.z);
  float d=ell(q,v3(0,1.66f,-.14f),v3(.80f,.85f,1.0f));
  float f=ell(q,v3(0,1.12f,.20f),v3(.66f,.96f,.70f));d=smin(d,f,.22f);
  float j=cap(q,v3(.49f,.78f,.02f),v3(.07f,.19f,.66f),.14f,.085f);j=smin(j,ell(q,v3(0,.46f,.50f),v3(.37f,.38f,.37f)),.22f);d=smin(d,j,.18f);
  d=smin(d,ell(q,v3(0,.17f,.73f),v3(.115f,.125f,.125f)),.12f);                       /* chin */
  d=smin(d,ell(q,v3(.46f,1.02f,.46f),v3(.18f,.13f,.26f)),.18f);                    /* cheekbone */
  d=smin(d,cap(q,v3(.08f,1.50f,.80f),v3(.50f,1.60f,.62f),.09f,.08f),.14f);         /* brow */
  d=smax(d,-ell(q,v3(.33f,1.29f,1.02f),v3(.27f,.15f,.24f)),.16f);                  /* socket */
  float n=cap(q,v3(0,1.44f,.80f),v3(0,.95f,1.055f),.045f,.058f);n=smin(n,ell(q,v3(.066f,.895f,.95f),v3(.05f,.045f,.08f)),.05f);n=smin(n,cap(q,v3(0,1.42f,.72f),v3(0,.95f,.90f),.06f,.085f),.06f);d=smin(d,n,.09f);   /* the second one fills the bridge down to the face */
  d=smin(d,ell(q,v3(0,.595f,.850f),v3(.23f,.055f,.09f)),.08f);d=smin(d,ell(q,v3(0,.485f,.845f),v3(.17f,.055f,.09f)),.07f);
  return d;}
static float hairline(V3 p){ /* >0 = hair. A sharp point in the middle of the forehead, high over the temples, back behind the ear */
  float x=fabsf(p.x);float a=p.y-(1.90f+1.75f*x-3.1f*x*x);float s=.20f-.12f*(p.y-1.0f)-p.z;
  return mx(a,s);}
static inline float flow(V3 p){return atan2f(p.x,p.y-1.05f);}                     /* the hair is swept back: strands run from front to back */
static float haircap(V3 p){float k=flow(p);float g=fabsf(sinf(k*5.2f+.5f*sinf(p.z*2.f)));float up=ss(1.5f,2.5f,p.y);return skull(p)-.09f-.10f*up-.05f*g*ss(.75f,.2f,p.z)*(.4f+.6f*up);}
static inline float eyeT(float x){return cl((x-.135f)/.43f,0,1);}
static inline float eyeB(float t){return 1.200f+.165f*t;}
static inline float eyeU(float t){return eyeB(t)+U[1]*.128f*powf(4*t*(1-t),.60f)*(.80f+.24f*t);}
static inline float eyeL(float t){return eyeB(t)-U[1]*.046f*powf(4*t*(1-t),.8f);}
static inline float brow(float x){return 1.375f+.62f*(x-.08f)-.62f*mx(0,x-.40f)*mx(0,x-.40f)*4.f;}
static void face(V3 p,V3 n,Surf*s){float x=fabsf(p.x);
  if(p.z<.16f||p.y>2.3f){s->tone=p.y<.9f?4:2;return;}
  /* light: only the lower face catches it, like a moon in its first quarter. The brow keeps the rest in the dark */
  float e=1.00f+.05f*ss(.16f,.40f,x);if(x<.075f)e=1.26f;float near=p.x-(.47f-.42f*cl((.98f-p.y)/.85f,0,1)*cl((.98f-p.y)/.85f,0,1));
  int T=1;if(p.y>e||near>0)T=2;
  if(p.x>.030f&&p.x<.235f&&p.y>.83f&&p.y<1.30f)T=2;                          /* side of the nose */
  if(p.y<.845f&&p.y>.72f+.55f*x&&x<.13f&&p.z>.7f)T=2;                               /* under the nose */
  if(p.y<.405f&&p.y>.360f+.5f*x*x&&x<.12f)T=2;
  if(p.y<.12f)T=2;
  float t=(x-.135f)/.43f,tc=cl(t,0,1);float bi=brow(x);                             /* eye socket: deep shade up to the brow */
  if(p.y<bi+.02f&&p.y>eyeB(tc)-.105f+.05f*tc&&x>.075f&&x<.68f-.25f*fabsf(p.y-1.42f))T=4;
  if(x<.10f&&p.y>1.30f&&p.y<1.50f-.8f*x)T=4;
  s->tone=T;
  float bw=x<.12f?.052f*ss(.055f,.12f,x):.052f*ss(.74f,.14f,x)+.004f;if(x>.06f&&x<.73f&&fabsf(p.y-bi-.02f)<bw){s->mat=M_lash;return;}
  if(p.z>.3f){float u=eyeU(tc),l=eyeL(tc);
    if(t>0&&t<1&&p.y<u&&p.y>l){s->mat=M_white;float ex=x-.335f,ey=p.y-1.325f;float r=len2(ex,ey);if(r<.082f)s->mat=M_pale;if(r<.034f)s->mat=M_white;}
    float up=p.y-u;if(t>-.12f&&t<1.36f){float w=.022f+.046f*tc;float yy=t>1?p.y-(eyeB(1)+.62f*(x-.565f)):up;if(t>1)w=.066f*(1.36f-t)/.36f;if(t<0){w=.022f*(t+.12f)/.12f;yy=p.y-(eyeB(0)+.5f*(x-.135f));}if(yy>=-.004f&&yy<w)s->mat=M_lash;}
    if(t>.15f&&t<1.02f&&p.y<l&&p.y>l-.016f*tc)s->mat=M_lash;}
  /* mouth: closed, the corners go down */
  if(p.z>.5f&&x<.25f){float q=x/.25f,m=.540f-.85f*x*x+.10f*x-.014f*ss(.05f,0,x);float top=m+.075f*(1-q)*(1-q*.2f)-.020f*ss(.045f,0,x),bot=m-.088f*(1-(x/.20f)*(x/.20f));
    if(fabsf(p.y-m)<.013f*(1-.3f*q))s->mat=M_lash;
    else if(p.y>m&&p.y<top){s->mat=M_lip;s->tone=2;}
    else if(p.y<m&&p.y>bot&&x<.20f){s->mat=M_lip;s->tone=p.y>m-.055f&&p.x<.02f&&p.x>-.10f?3:1;}}
  if(p.x>.028f&&p.x<.100f&&fabsf(p.y-.862f+.3f*(p.x-.06f))<.013f&&p.z>.8f)s->mat=M_lash;
}
static float hands_palm(V3 p){static const float P[]={-.25f,0,0,.20f,.16f,.1f, .1f,0,0,.24f,.16f,.1f, .5f,0,0,.35f,.165f,.2f, .85f,0,0,.40f,.15f,.2f, 1.05f,0,0,.37f,.12f,.1f};float d=loft(p,P,5,.08f);return smin(d,cap(p,v3(.16f,.18f,-.06f),v3(.42f,.56f,-.14f),.15f,.13f),.12f);}
static inline float crack(V3 p,float sx,float w){float y=p.y*2.7f+sx;return fabsf(p.x-.10f*tri(y)-.05f*tri(y*2.3f+.4f)-.02f)-w;}
/* a broken lump of ice: flat cuts from many sides */
static float rockd(V3 p,float seed){p.x=p.x>0?p.x/1.05f:p.x/1.75f;float d=-1e9f;for(int i=0;i<18;i++){float a=i*2.39996f+seed,z=1-2*(i+.5f)/18,r=sqrtf(1-z*z);float k=.84f+.20f*sinf(i*7.13f+seed*3.1f);d=mx(d,p.x*z+p.y*r*cosf(a)+p.z*r*sinf(a)-k);}
  for(int i=0;i<6;i++){float a=i*1.0472f+seed;d=mx(d,(-p.x*.62f+p.y*.78f*cosf(a)+p.z*.78f*sinf(a)-.60f-.05f*(i%3)));}
  for(int i=0;i<7;i++){float a=i*2.39996f+seed*2.f,z=.72f-.20f*i,r=sqrtf(1-z*z);d=smax(d,-(len(v3(p.x-z*1.02f,p.y-r*cosf(a)*1.02f,p.z-r*sinf(a)*1.02f))-.20f-.10f*(i%3)),.03f);}return d;}
static float shard(V3 p){float a=1e9f;float r=mx(fabsf(p.x),mx(fabsf(p.x*.5f+p.z*.866f),fabsf(p.x*.5f-p.z*.866f)));float s=r-.40f;float y=p.y-.10f;float t=(r*.70f+(y>0?y*.62f:-y*.42f)-.42f*1.12f);return mx(s,t);}
'''
CONST += r'''
static const float FUA[]={-2.75f,0.2f,0.05f,1.5f,0.085f,2.6f, -2.35f,-0.5f,0.18f,1.3f,0.07f,2.2f, -.65f,1.6f,0.25f,1.2f,0.06f,2.2f, -0.55f,-1.9f,-0.25f,1.2f,0.06f,2.2f, -1.5f,-.2f,.22f,1.1f,.045f,1.6f};
static const float FFA[]={-0.22f,0.1f,0.f,1.5f,0.08f,2.6f, -0.55f,-0.5f,0.18f,1.2f,0.065f,2.2f, -0.95f,0.9f,-0.16f,1.1f,0.05f,2.f, -1.6f,-0.6f,0.24f,1.1f,0.05f,1.8f, -2.25f,.6f,-.2f,1.2f,.05f,1.8f};
'''
P = []
def add(name, bone, mat, at, sdf, paint='', group=None, lip=.8): P.append(dict(name=name, bone=bone, mat=mat, at=at, sdf=sdf, paint=paint, group=group or name, lip=lip))
add('chest', 'chest', 'robe', (0, 1.4, 0, 2.6), 'return chest(p);',
    'float x=fabsf(p.x);if(p.z>0){INKL(s,p.x-.05f*(p.y>0),1.6f);}float c=len2(p.x,p.y-3.55f)-2.05f;if(p.z>0)SEAM(s,c,2.0f);if(p.z>0&&c<0)s->mat=M_robe2;SEAM(s,p.y-.10f+.35f*x,1.8f);', 'body')
add('pelvis', 'pelvis', 'robe2', (0, -.2, 0, 2.0), 'return loft(p,PE,5,.2f);', '', 'body')
add('neck', 'neck', 'robe2', (0, .4, 0, 1.2), 'return cap(p,v3(0,-.5f,-.05f),v3(0,1.05f,.05f),.40f,.36f);', 'SEAM(s,p.y-.62f,1.5f);SEAM(s,p.y-.30f,1.5f);')
add('head', 'head', 'skin', (0, 1.3, 0, 1.7), 'return skull(p);', 'face(p,n,s);')
add('clasp', 'chest', 'light', (0, 2.4, .9, .8), 'V3 q=sub(p,v3(0,2.42f,.93f));q=rX(q,.10f);float a=len2(q.x,q.y)-.40f,b=.36f-len2(q.x-.02f,q.y-.15f);return smax(mx(a,b),fabsf(q.z)-.07f,.02f);')
add('ear', 'head', 'skin', (.72, 1.2, -.1, .5), 'V3 q=rX(sub(p,v3(.72f,1.16f,-.08f)),-.2f);return smax(ell(q,v3(0,0,0),v3(.12f,.30f,.18f)),-ell(q,v3(.10f,.02f,.02f),v3(.06f,.20f,.10f)),.03f);', 's->tone=2;')
add('cap', 'head', 'hair', (0, 1.6, -.1, 1.7), 'return smax(haircap(p),-hairline(p),.05f);',
    'float k=(flow(p)*5.2f+.5f*sinf(p.z*2.f))/PI;k-=floorf(k+.5f);if(fabsf(k)<.05f*ss(.7f,.1f,p.z)&&p.y>1.f)s->ink=.5f;', 'hair')
for k, s in (('L', 1), ('R', -1)):
    add('uarm'+k, 'uarm'+k, 'robe', (0, -1.4, 0, 2.2), 'return loft(p,UA,6,.1f)+folds(p,FUA,5,0);', 'float l;folds(p,FUA,5,&l);if(l<0)s->ink=1;', 'arm'+k)
    add('farm'+k, 'farm'+k, 'robe', (0, -1.5, 0, 2.0), 'float d=loft(p,FA,6,.02f)+folds(p,FFA,5,0);float cut=-(p.y+2.95f)+.75f*(.5f-.5f*p.z/.42f);d=mx(d,cut);return mx(d,-mx(loft(p,FA,6,.02f)+.07f,p.y+2.2f));',
        'float cut=-(p.y+2.95f)+.75f*(.5f-.5f*p.z/.42f);float l;folds(p,FFA,5,&l);if(l<0)s->ink=1;if(cut>-.10f){s->mat=M_light;s->ink=0;}' + ('float q=atan2f(p.x,p.z)*.42f;q-=.66f*floorf(q/.66f+.5f);if(p.y<-1.1f&&crack(v3(q,p.y,0),1.3f,.030f*ss(-1.1f,-2.6f,p.y))<0){s->mat=M_light;s->ink=0;}' if s < 0 else ''), 'farm'+k)
    hm = 'skin' if s > 0 else 'burnt'
    add('palm'+k, 'palm'+k, hm, (0, .4, 0, 1.0), 'return hands_palm(p);', '' if s > 0 else 'if(crack(p,.3f,.026f)<0||crack(v3(p.y*.8f-.35f,p.x*1.2f,0),.7f,.02f)<0)s->mat=M_light;', 'hand'+k)
    for f in range(5):
        for g in range(3):
            ra, rb = ((.30, .245), (.27, .20), (.215, .02))[g]
            if s < 0: pt = f'if(crack(p,{f*.37+g*.21:.2f}f,.05f)<0&&p.y<.9f)s->mat=M_light;' if g == 0 else ''
            else: pt = 'if(p.y>.30f+.25f*p.z)s->mat=M_nail;' if g == 2 else ''
            add(f'f{k}{f}{g}', f'f{k}{f}{g}', hm, (0, .5, 0, 1.0), f'return cap(p,v3(0,0,0),v3(0,1.f,0),{ra}f,{rb}f);', pt, 'hand'+k)
    add('thigh'+k, 'thigh'+k, 'robe2', (0, -2, 0, 3.0), 'return loft(p,THG,4,.1f);', '', 'leg'+k)
    add('shin'+k, 'shin'+k, 'robe2', (0, -2, 0, 3.0), 'return loft(p,SHN,6,.1f);', '', 'leg'+k)
    add('boot'+k, 'boot'+k, 'robe', (0, -.4, 0, 2.4), 'return loft(p,BOOT,9,.03f);', 'if(fabsf(p.y-1.02f+.5f*p.z)<.055f)s->mat=M_light;if(p.y<-.12f-.9f*p.z&&p.z<.0f&&p.y>-.9f)s->mat=M_robe2;SEAM(s,p.y-.18f-.6f*p.z,1.6f);', 'boot'+k)
add('shard', 'shard', 'pale', (0, .1, 0, 1.3), 'return shard(p);', 'float a=atan2f(n.x,n.z);s->mat=n.y>.35f?(n.x<.2f?M_white:M_pale):n.y<-.35f?(n.x<-.1f?M_pale:M_deep_):n.x>.55f?M_deep_:n.x<-.5f?M_glow:M_pale;float c=len2(p.x+.02f,(p.y-.10f)*.55f);if(c<.21f)s->mat=M_white;')
for i in range(3):
    add(f'comet{i}', f'comet{i}', 'ice', (-.3, 0, 0, 2.1), f'return rockd(p,{1.7+i*2.3}f);', 'float y=p.y-.16f*tri(p.x*.9f+.2f)-.05f*tri(p.x*2.7f);if(p.x>-1.25f&&fabsf(y-.12f)<.050f*ss(-1.3f,.6f,p.x))s->mat=M_light;if(p.x>-.4f&&fabsf(y+.36f-.25f*p.x)<.036f)s->mat=M_glow;')

class Rig:
    lib = None
    @classmethod
    def build(c):
        c.bones = sorted({p['bone'] for p in P}); bi = {b: i for i, b in enumerate(c.bones)}; g = {}; seen = {}; rows = []
        src = LIB.replace('int nosh;} Surf;', 'int nosh; int tone;} Surf;').replace('static float PX=.02f;', 'float PXs[64*16];\n#define PX (PXs[omp_get_thread_num()*16])\n')
        c.mats = list(MATS); src += ''.join(f'#define M_{m} {i}\n' for i, m in enumerate(c.mats)) + CONST
        for i, p in enumerate(P):
            g.setdefault(p['group'], len(g)); f = seen.get(p['sdf'])
            if not f: f = seen[p['sdf']] = f's_{i}'; src += f"static float {f}(V3 p){{{p['sdf']}}}\n"
            q = '0'
            if p['paint']: q = f'c_{i}'; src += f"static void {q}(V3 p,V3 n,Surf*s){{{p['paint']}}}\n"
            rows.append(f"{{{f},{q},{bi[p['bone']]},{g[p['group']]},M_{p['mat']}," + ','.join(f'{float(v)}f' for v in (*p['at'], p['lip'])) + '}')
        src += ENGINE.replace('/*PARTS*/', f'#define NP {len(P)}\nstatic const Part PARTS[NP]={{\n' + ',\n'.join(rows) + '};\n'); so = os.path.join(CACHE, 'q_' + hashlib.md5(src.encode()).hexdigest()[:12] + '.so')
        if not os.path.exists(so):
            t = os.path.join(CACHE, 'q.c'); open(t, 'w').write(src); r = subprocess.run(['gcc', '-O3', '-march=native', '-ffast-math', '-fopenmp', '-shared', '-fPIC', '-w', '-o', so, t, '-lm'], capture_output=True, text=True)
            if r.returncode: raise SystemExit(r.stderr[:3000])
        c.lib = ctypes.CDLL(so)

# ------------------------------------------------------------------ cloth
def spl(P, x):
    """smooth curve through rows of points at positions x (0 .. n-1)"""
    P = np.asarray(P, float); return CubicSpline(np.arange(len(P)), P, axis=0, bc_type='natural')(x)
class Cloth:
    def __init__(s, name, D, front, back, group=None, band=0, bandmat='light', edges='uUV', flip=False, cast=1, rim=0, swell=None):
        """D (r, c, 3): rows go down (v), columns go round (u). edges: which borders carry the line of light"""
        r, c = D.shape[:2]; du = np.gradient(D, axis=1); dv = np.gradient(D, axis=0); n = np.cross(du, dv); n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9); n = -n if flip else n
        a = np.linalg.norm(np.diff(D, axis=1), axis=-1); b = np.linalg.norm(np.diff(D, axis=0), axis=-1); lu = np.concatenate([np.zeros((r, 1)), np.cumsum(a, 1)], 1); lv = np.concatenate([np.zeros((1, c)), np.cumsum(b, 0)], 0); e = np.full((r, c), 9.0)
        if 'u' in edges: e = np.minimum(e, lu)
        if 'U' in edges: e = np.minimum(e, lu[:, -1:]-lu)
        if swell is not None: e = np.minimum(np.where(lu < lu[:, -1:]*.5, lu/swell(np.linspace(0, 1, r))[:, None], 9), e)
        if 'v' in edges: e = np.minimum(e, lv)
        if 'V' in edges: e = np.minimum(e, lv[-1:]-lv)
        uv = np.stack(np.meshgrid(np.linspace(0, 1, c), np.linspace(0, 1, r)), -1); s.vx = np.concatenate([D, n, uv, e[..., None]], -1).reshape(-1, 9); i = np.arange(r*c).reshape(r, c); p, q, t, w = i[:-1, :-1], i[:-1, 1:], i[1:, :-1], i[1:, 1:]
        s.tr = np.concatenate([np.stack([p, q, w], -1).reshape(-1, 3), np.stack([p, w, t], -1).reshape(-1, 3)]); s.tr = s.tr[:, ::-1] if not flip else s.tr
        s.name, s.front, s.back, s.group, s.band, s.bandmat, s.cast, s.rim = name, front, back, group or name, band, bandmat, cast, rim
def drape(C, nu, nv, hem=None, fold=None, amp=None, M=None):
    """C (R, K, 3) control net, rows from top to hem. hem(u) = how far down this rib goes. fold(u, v) = phase, amp(u, v) = depth along the normal"""
    C = np.asarray(C, float); R, K = C.shape[:2]; u = np.linspace(0, 1, nu); v = np.linspace(0, 1, nv); A = spl(C.transpose(1, 0, 2), u*(K-1)).transpose(1, 0, 2); f = CubicSpline(np.arange(R), A, axis=0, bc_type='natural')
    h = np.ones(nu) if hem is None else np.array([hem(x) for x in u]); D = np.stack([f(v*h[j]*(R-1))[:, j] for j in range(nu)], 1)
    if fold is not None:
        n = np.cross(np.gradient(D, axis=1), np.gradient(D, axis=0)); n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9); U_, V_ = np.meshgrid(u, v); V_ = V_*h[None]; ph = fold(U_, V_); D = D+n*(amp(U_, V_)*(np.abs(np.sin(np.pi*ph))**.75-.5))[..., None]
    return D if M is None else D @ M[1].T*M[2]+M[0]
def teeth(pts, sharp=1.6):
    """hem profile: points (u, depth); peaks are sharp, valleys round"""
    pts = sorted(pts)
    def f(x):
        for (a, p), (b, q) in zip(pts[:-1], pts[1:]):
            if a <= x <= b: t = (x-a)/(b-a); t = t**sharp if p < q else 1-(1-t)**sharp; return p+(q-p)*t
        return pts[0][1] if x < pts[0][0] else pts[-1][1]
    return f
def blade(name, pts, widths, thick=.35, face=(0, 0, 1), n=60, **k):
    """a lock of hair: a flat lens along a curve that ends in a point"""
    C = spl(pts, np.linspace(0, len(pts)-1, n)); w = np.interp(np.linspace(0, 1, n), np.linspace(0, 1, len(widths)), widths); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); f = np.broadcast_to(np.array(face, float), T.shape); S = np.cross(T, f); S /= np.maximum(np.linalg.norm(S, axis=1, keepdims=True), 1e-6); B = np.cross(S, T); a = np.linspace(0, 2*np.pi, 17)
    D = C[:, None]+S[:, None]*(np.sin(a)[None, :, None]*w[:, None, None])+B[:, None]*(np.sign(np.cos(a))*np.abs(np.cos(a))**1.0)[None, :, None]*(w*thick)[:, None, None]
    return Cloth(name, D, 'hair', 'hair', edges='', flip=True, **k)

# ------------------------------------------------------------------ the opening: a picture of deep space, fixed on the sheet
def star(d, x, y, r, col, k=.16):
    d.polygon([(x+math.cos(i*math.pi/4)*r*(1 if i % 2 == 0 else k), y+math.sin(i*math.pi/4)*r*(1 if i % 2 == 0 else k)) for i in range(8)], fill=col)
MANTLE = ('#10103c', '#171d58', '#20307f', '#2c49b4', '#4b7fe0'); HAIR = ('#151a55', '#1f2d7c', '#2b46a8', '#3f6bd6', '#5f93ea')
def deep(W, H, px, seed=4, cols=MANTLE):
    """px = pixels per unit. A bright band runs from low left to high right; its light falls off in hard steps"""
    rng = np.random.default_rng(seed); q = 4; w, h = W//q+1, H//q+1; k = px/q; y, x = np.mgrid[0:h, 0:w]/k; a = math.radians(52); al, ac = x*math.cos(a)-y*math.sin(a), x*math.sin(a)+y*math.cos(a); F = np.zeros((h, w), np.float32)
    for sc, am in ((3.2, 1.0), (1.3, .55), (.55, .22)):
        n = rng.normal(0, 1, (int(60/sc)+4, int(160/sc)+4)); u = np.clip((ac+30)/sc, 0, n.shape[0]-1.01); v = np.clip((al+80)/(sc*2.3), 0, n.shape[1]-1.01); F += am*map_coordinates(n, [u, v], order=3, mode='nearest')
    m = ac.mean()+(-.6 if seed % 2 == 0 else .8); F = F*.62+1.5*np.exp(-((ac-m)/3.6)**2)-.55+.55*np.exp(-((ac-m)/8)**2); F = zoom(F, q, order=1)[:H, :W]; F = np.pad(F, ((0, H-F.shape[0]), (0, W-F.shape[1])), mode='edge')
    im = Image.fromarray(np.array([hx(c) for c in cols], np.uint8)[np.digitize(F, (.05, .62, 1.22, 1.95))]); d = ImageDraw.Draw(im); pts = []
    for i in range(6000):
        x, y = rng.uniform(0, W), rng.uniform(0, H); r = rng.choice([.035, .05, .075, .22, .34], p=[.40, .32, .18, .07, .03])
        if all(math.hypot(x-a, y-b) > (.55+1.9*(r+q))*px for a, b, q in pts): pts.append((x, y, r))
    for x, y, r in pts:
        if r > .2: star(d, x, y, r*px, '#ffffff', .15)
        else: d.ellipse([x-r*px, y-r*px, x+r*px, y+r*px], fill='#e4f4ff')
    return np.asarray(im)

# ------------------------------------------------------------------ picture
class Shot:
    def __init__(s, W, H, S, look, at, eye_y=6.0, dist=62., ss=2, yaw=0.):
        """S = pixels per unit. 'look' (x, y, z) lands on pixel 'at'"""
        s.W, s.H, s.S, s.ss = W, H, S, ss; s.win = min(S, 44+.12*S); t = V(*look); s.eye = V(t[0]+dist*math.sin(math.radians(yaw)), eye_y, t[2]+dist*math.cos(math.radians(yaw))); b = V(0, 0, 1); s.r, s.up, s.b = V(1, 0, 0), V(0, 1, 0), b; s.f = S*dist; z = (s.eye-t) @ b; q = t-s.eye; s.cx = at[0]-s.f*(q @ s.r)/z; s.cy = at[1]+s.f*(q @ s.up)/z
    def xy(s, p): q = np.asarray(p, float)-s.eye; z = -q @ s.b; return s.cx+s.f*(q @ s.r)/z, s.cy-s.f*(q @ s.up)/z
    def draw(s, bones, cloth, lw=1., light=(-.52, .70, .50), rim=(.85, .30, -.42), hide=(), tex=None, seed=4, eyes=1., comets=False):
        if Rig.lib is None: Rig.build()
        ss = s.ss; w, h = s.W*ss, s.H*ss; B = np.zeros((len(Rig.bones), 13), np.float32)
        bones = {k: v for k, v in bones.items() if (k.startswith('comet')) == comets}; hide = tuple(hide)+('thigh',)
        vis = np.array([p['bone'] in bones and not any(p['name'].startswith(q) for q in hide) for p in P], np.uint8)
        for i, n in enumerate(Rig.bones):
            o, R, k = bones.get(n, (V(0, 0, 0), np.eye(3), 1.)); B[i, :3] = o; B[i, 3:12] = np.asarray(R).reshape(9); B[i, 12] = k
        M = np.zeros((len(Rig.mats), 18), np.float32); mi = {m: i for i, m in enumerate(Rig.mats)}
        for i, m in enumerate(Rig.mats): d = MATS[m]; a = d['lit']; sh = d.get('sh', a); M[i] = [d.get('type', 0), *hx(a), *hx(sh), *hx(d.get('deep', sh)), *hx(d.get('hi', a)), *hx(d.get('line', d.get('deep', a))), d.get('th', .16), d.get('hith', 2)]
        cloth = [c for c in cloth if c.name not in hide]; gr = {}; vx, tr, tp, mp, o = [np.zeros((0, 9))], [np.zeros((0, 3), int)], [np.zeros(0, int)], [], 0
        for j, c in enumerate(cloth): gr.setdefault(c.group, len(gr)); vx.append(c.vx); tr.append(c.tr+o); tp.append(np.full(len(c.tr), j)); o += len(c.vx); mp.append([mi[c.front], mi[c.back], gr[c.group], c.band, mi[c.bandmat], c.cast, 0, c.rim])
        vx = np.ascontiguousarray(np.concatenate(vx), np.float32); tr = np.ascontiguousarray(np.concatenate(tr), np.int32); tp = np.ascontiguousarray(np.concatenate(tp), np.int32); mp = np.array(mp or [[0]*8], np.float32)
        tex, tex2 = [np.ascontiguousarray(t, np.uint8) for t in (tex or (deep(w, h, s.win*ss, seed), deep(w, h, s.win*ss, seed+7, HAIR)))]; u = np.zeros(64, np.float32); u[1] = eyes
        cam = np.array([*s.eye, s.f*ss, s.cx*ss, s.cy*ss, *s.r, *s.up, *s.b], np.float32); Ld = np.array([*light, *rim], np.float32); out = np.zeros((h, w, 4), np.uint8); pid = np.zeros((h, w), np.int32); f = lambda a, t=ctypes.c_float: a.ctypes.data_as(ctypes.POINTER(t)); fl = ctypes.c_float; I = ctypes.c_int; by = ctypes.c_uint8
        Rig.lib.render(w, h, f(cam), f(B), f(vis, by), f(u), f(M), len(M), fl(ss), fl(lw), f(Ld), len(vx), f(vx), len(tr), f(tr, I), f(tp, I), f(mp), f(tex, by), f(tex2, by), f(out, by), f(pid, I), None)
        s.pid = pid; return outline(out, pid >= 0, ss, lw)       # still at ss size

def outline(a, on, ss, lw):
    """the outer pen line: heavier on the shadow side (right, below), and it runs out where the form runs out, so that points stay sharp"""
    k = ss*lw; D, (iy, ix) = edt(~on, return_indices=True); t = grey_dilation(edt(on)[::2, ::2], footprint=disk(int(4.5*k))); t = np.repeat(np.repeat(t, 2, 0), 2, 1)[:on.shape[0], :on.shape[1]]
    if t.shape != on.shape: t = np.pad(t, ((0, on.shape[0]-t.shape[0]), (0, on.shape[1]-t.shape[1])), mode='edge')
    yy, xx = np.mgrid[0:on.shape[0], 0:on.shape[1]]; dy, dx = yy-iy, xx-ix; l = np.maximum(D, 1e-6); w = (5.3+1.6*(dx*.55+dy*.83)/l)*k; w = np.minimum(w, 1.1*k+1.25*t[iy, ix]); w = gaussian_filter(w.astype(np.float32), 1.5*k); m = (~on) & (gaussian_filter((on | (D < w)).astype(np.float32), .6*ss) > .5)
    a = a.copy(); a[m] = (*INK, 255); return Image.fromarray(a)
def disk(r): y, x = np.mgrid[-r:r+1, -r:r+1]; return x*x+y*y <= r*r

# ------------------------------------------------------------------ poses
def finger_bones(B, k, wrist, Y, Z, side, curls, spread, size=1., thumb=((.75, .60, -.25), 18, 22), lens=(1.0, 1.12, 1.04, .84)):
    """Y = from wrist to knuckles, Z = back of the hand, side +1 left hand, -1 right hand. curls: degrees per joint of index .. little finger"""
    Y = unit(Y); X = unit(np.cross(Y, Z))*side; Zz = np.cross(X, Y)*side; H = np.stack([X, Y, Zz], 1); B['palm'+k] = (np.asarray(wrist, float), H, size)
    for i in range(5):
        if i < 4: o = V((.29, .10, -.10, -.27)[i], (.97, 1.02, .98, .88)[i], 0); L = lens[i]; a = math.radians(spread[i]); base = V(math.sin(a), math.cos(a), 0); dn = V(0, 0, -1); c = [math.radians(q) for q in curls[i]]; seg = (.52*L, .44*L, .46*L); fat = 1.
        else: o = V(.34, .42, -.10); base = unit(thumb[0]); dn = unit(np.cross(np.cross(base, V(-.7, .55, -.5)), base)); c = [0, math.radians(thumb[1]), math.radians(thumb[2])]; seg = (.46, .42, .44); fat = 1.1
        ang = 0; p = o
        for g in range(3):
            ang += c[g]; d = base*math.cos(ang)+dn*math.sin(ang); R = frame(d, V(0.3, .1, 1)); B[f'f{k}{i}{g}'] = (np.asarray(wrist)+H @ p*size, H @ R, seg[g]*size); p = p+d*seg[g]
    return H
def arm(B, k, sh, wr, hint, side, back):
    e, w, _ = ik(sh, wr, 2.95, 2.75, hint); B['uarm'+k] = (sh, frame(sh-e, V(-.4, 0, 1)), 1.); B['farm'+k] = (e, frame(e-w, back), 1.); return e, w
def base_bones(pelvis, chest_y, face, head_ypr, front=(-.72, 0, .69)):
    B = {}; F = V(*front); B['pelvis'] = (V(*pelvis), frame(V(*chest_y)*V(.5, 1, .5), F), 1.); w = B['pelvis'][0]+B['pelvis'][1] @ V(0, 1.1, 0); C = frame(V(*chest_y), F); B['chest'] = (w, C, 1.); c = lambda *p: w+C @ V(*p); hp = c(*face); y, p, r = head_ypr; B['head'] = (hp, rot(y=y) @ rot(x=p) @ rot(z=r), 1.); n = c(0, 3.05, -.04); B['neck'] = (n, frame(hp+B['head'][1] @ V(0, .55, -.12)-n, F), 1.); return B, c

def shoulders(c_, C):
    """collar and shoulder mantle, in chest space"""
    w0 = c_(0, 0, 0); M = (w0, C, 1.); L = []
    def ring(a, r, y, k=.92): a = math.radians(a); return (math.sin(a)*r, y, math.cos(a)*r*k-.05)
    A = (22, 55, 95, 135, 180, 225, 265, 305, 338)
    # mantle over the shoulders: neck -> shoulder -> hem with two hooks
    up = [ring(a, .56, 3.12) for a in A]; mid = [(math.sin(math.radians(a))*r, y, math.cos(math.radians(a))*k) for a, r, y, k in zip(A, (1.3, 1.36, 1.62, 1.35, .9, 1.35, 1.62, 1.36, 1.3), (2.72, 2.90, 2.96, 2.9, 2.9, 2.9, 2.96, 2.90, 2.72), (.86, .86, .8, .84, .86, .84, .8, .86, .86))]
    low = [(math.sin(math.radians(a))*r, y, math.cos(math.radians(a))*k) for a, r, y, k in zip(A, (1.7, 2.0, 2.34, 1.9, 1.1, 1.9, 2.34, 2.0, 1.7), (1.95, 2.02, 2.28, 2.1, 2.0, 2.1, 2.28, 2.02, 1.95), (1.12, 1.16, 1.05, 1.1, 1.15, 1.1, 1.05, 1.16, 1.12))]
    tip = [(math.sin(math.radians(a))*r, y, math.cos(math.radians(a))*k) for a, r, y, k in zip(A, (2.0, 2.55, 3.05, 2.2, 1.2, 2.2, 3.05, 2.55, 2.0), (.95, 1.35, 1.75, 1.4, 1.1, 1.4, 1.75, 1.35, .95), (1.25, 1.5, 1.35, 1.3, 1.3, 1.3, 1.35, 1.5, 1.25))]
    D = drape([up, mid, low, tip], 121, 26, teeth([(0, .92), (.09, .70), (.22, 1.), (.33, .72), (.5, .85), (.67, .72), (.78, 1.), (.91, .70), (1, .92)], 1.5), lambda u, v: u*17, lambda u, v: .16*np.clip(v-.35, 0, 1), M); L.append(Cloth('mantle_top', D, 'black', 'space', band=.13, edges='uUV', group='mantle_top'))
    # collar: a high shell behind the head, two points that lean forward
    lo = [ring(a, .62, 3.0) for a in A]; mi = [ring(a, r, y) for a, r, y in zip(A, (.92, 1.02, 1.12, 1.10, 1.08, 1.10, 1.12, 1.02, .92), (3.45, 3.62, 3.75, 3.8, 3.8, 3.8, 3.75, 3.62, 3.45))]; hi = [ring(a, r, y, k) for a, r, y, k in zip(A, (1.10, 1.60, 1.95, 1.85, 1.65, 1.55, 1.55, 1.50, 1.35), (3.70, 4.45, 5.0, 4.85, 4.4, 4.0, 3.5, 3.12, 2.98), (.95, 1.0, .9, .9, .9, .9, .9, .95, 1.05))]
    D = drape([lo, mi, hi], 101, 18, teeth([(0, .52), (.21, 1.), (.38, .74), (.56, .84), (.75, .70), (1, .62)], 1.9), M=M); L.append(Cloth('collar', D, 'black', 'space', band=.13, edges='uUV', group='collar'))
    return L

def hair(H):
    """locks in head space, H = (origin, R, scale)"""
    o, R, _ = H; T = lambda P: [o+R @ V(*p) for p in P]; f = R @ V(.75, 0, .6); L = []
    def lock(n, P, w, th=.35, fc=None): L.append(blade('hair_'+n, T(P), w, th, f if fc is None else R @ V(*fc), group='hair_'+n))
    # swept back from the forehead
    lock('t1', [(.16, 2.02, .66), (.34, 2.46, .28), (.40, 2.60, -.5), (.34, 2.20, -1.5), (.25, 1.55, -2.5), (.2, 1.25, -3.4), (.2, 1.5, -4.2)], (.06, .22, .34, .38, .32, .18, .0), .5)
    lock('t2', [(.44, 1.92, .50), (.68, 2.10, .05), (.78, 1.90, -.7), (.72, 1.2, -1.5), (.6, .2, -2.2), (.5, -.5, -3.1), (.45, -.6, -4.0)], (.05, .20, .32, .38, .34, .18, .0), .5)
    # one heavy stream away from the opponent, two that leave it, all with a hook at the end
    lock('b0', [(0, 2.20, -.2), (0, 2.42, -1.0), (.0, 1.95, -2.1), (.0, 1.15, -3.2), (0, .75, -4.7), (0, 1.15, -6.5), (0, 2.6, -7.9)], (.42, .74, .86, .78, .60, .34, .0))
    lock('b1', [(0, 2.0, -.6), (.1, 1.5, -1.4), (.2, .5, -2.2), (.2, -.6, -3.2), (.2, -1.3, -4.6), (.2, -1.15, -6.1), (.2, -.2, -7.1)], (.5, .80, .84, .70, .46, .22, .0))
    lock('b2', [(.3, 1.6, -.5), (.45, .6, -1.0), (.55, -.7, -1.4), (.55, -2.0, -2.1), (.55, -2.8, -3.1), (.55, -2.8, -4.1)], (.36, .56, .58, .44, .24, .0))
    lock('b3', [(0, 2.35, -.4), (0, 2.85, -1.2), (0, 2.95, -2.3), (0, 2.75, -3.4), (0, 3.1, -4.6), (0, 4.0, -5.3)], (.2, .34, .40, .32, .18, .0))
    # two sickles along the cheeks: they point at the opponent
    lock('n', [(.60, 2.0, .16), (.81, 1.62, .14), (.86, 1.05, .16), (.79, .42, .34), (.61, -.10, .68), (.40, -.40, 1.10)], (.0, .05, .19, .17, .10, .0), .5, (1, 0, .3))
    lock('f', [(-.58, 2.0, .20), (-.79, 1.62, .20), (-.83, 1.0, .28), (-.75, .40, .44), (-.57, -.08, .78), (-.36, -.34, 1.18)], (.0, .05, .17, .15, .09, .0), .5, (.3, 0, 1))
    return L

def pose(act=False):
    """main: she floats, leans over him and waits. act: GO BIG, the hand is closed and the comet comes down"""
    an = math.radians(20 if act else 0); co, si = math.cos(an), math.sin(an); T = lambda *p: V(co*p[0]-si*(p[1]-9.7)+(1.6 if act else 0), si*p[0]+co*(p[1]-9.7)+9.7, p[2]); TR = lambda p: tuple(T(*p))
    B, c = base_bones(T(.45, 9.7, 0), (-.62, 1, .12) if act else (-.23, 1, .06), (0, 3.52, .26), (-52, 12, 8) if act else (-47, 11, 3)); C = B['chest'][1]
    if act:
        e, w = arm(B, 'R', c(-1.36, 2.46, -.02), c(-1.9, 1.7, 3.6)+V(-1.2, 1.6, 0), V(-.2, -1, .3), -1, V(.6, .6, -.4)); Y, Z = V(-.50, .86, .10), V(.70, .30, -.62)
        H = finger_bones(B, 'R', w+unit(Y)*.16, Y, Z, -1, [(74, 78, 40), (76, 80, 40), (78, 80, 40), (80, 80, 40)], (-6, -2, 2, 6), 1.22, ((.30, .62, -.72), 20, 40)); B['shard'] = (w+H @ V(.02, 1.05, -.50), rot(z=20) @ rot(y=18), .80)
        e2, w2 = arm(B, 'L', c(1.36, 2.46, -.02), c(1.36, 2.46, -.02)+V(-4.1, -2.6, 2.4), V(.5, -1, -.2), 1, V(-.1, 1, .5))
        finger_bones(B, 'L', w2+unit(V(-.9, -.30, .3))*.10, V(-.94, -.26, .15), V(-.15, .90, .40), 1, [(-4, 4, 4), (34, 50, 30), (44, 56, 34), (50, 58, 36)], (-6, 0, 5, 12), 1.12, ((.62, .78, -.25), 16, 16))
    else:
        e, w = arm(B, 'R', c(-1.36, 2.46, -.02), V(-4.7, 12.5, 1.5), V(.1, -1, .2), -1, V(.6, .6, -.4)); Y, Z = V(-.42, .90, .12), V(.80, .30, -.50)
        H = finger_bones(B, 'R', w+unit(Y)*.16, Y, Z, -1, [(10, 40, 44), (-4, 40, 44), (-6, 46, 46), (4, 52, 50)], (-18, -4, 10, 26), 1.25, ((.60, .50, -.66), 12, 34), (1.10, 1.24, 1.16, .94)); B['shard'] = (w+H @ V(.02, 1.48, -1.02), rot(z=20) @ rot(y=18), .90)
        e2, w2 = arm(B, 'L', c(1.36, 2.46, -.02), V(-1.5, 9.35, 3.1), V(1, -.35, -.5), 1, V(-.1, 1, .5))
        finger_bones(B, 'L', w2+unit(V(-.9, -.55, .3))*.10, V(-.95, -.22, .15), V(-.12, .92, .38), 1, [(-2, 10, 12), (10, 16, 18), (18, 22, 20), (26, 28, 24)], (-10, -1, 8, 19), 1.18, ((.62, .78, -.25), 10, 12), (1.08, 1.22, 1.12, .90))
    F = V(-.72, 0, .69); hL, hR = B['pelvis'][0]+B['pelvis'][1] @ V(.5, -.5, 0), B['pelvis'][0]+B['pelvis'][1] @ V(-.5, -.5, 0)
    for k, h, kn, ak, toe in (('L', hL, T(1.0, 5.0, .5), T(1.70, -.15, .5), T(.95, -2.6, 1.1)), ('R', hR, T(.5, 5.3, -.1), T(.95, .45, -.2), T(-.05, -1.7, .4))):
        B['thigh'+k] = (h, frame(h-kn, F), 1.); B['shin'+k] = (kn, frame(kn-ak, F), .95); B['boot'+k] = (ak, frame(ak-toe, F), 1.)
    # comets and their paths
    X = dict(orbits=[], tails={}); hd = B['head'][0]
    if act:
        X['sun'] = (hd+V(1.5, 1.7, -5), 3.1, dict(k=1.5)); X['rays'] = 1.7
        B['comet0'] = (V(-10.4, 4.7, -3), rot(12, 0, 30), 3.3); X['tails']['comet0'] = (-33, 7.6, -.10)
        B['comet1'] = (V(9.5, 14.8, -4), rot(30, 20, 12), .5); X['tails']['comet1'] = (-14, 9, .10); B['comet2'] = (V(-6.8, 16.4, -4), rot(0, 40, 14), .44); X['tails']['comet2'] = (-16, 9, .10)
    else:
        X['sun'] = (hd+V(1.0, 1.85, -5), 3.15, {})
        for i, (o, t, dr, span, r, R_, tl) in enumerate(((Orbit((.2, 6.2, 0), 7.2, 13, 10), 146, 1, 150, .62, rot(10, 0, 14), (14, 9.0, -.10)), (Orbit((.6, 9.4, 0), 6.6, 16, -20), 42, 1, 165, .50, rot(30, 20, -8), (-16, 8.5, .12)), (Orbit((1.0, 17.4, 0), 7.4, 16, 10), 205, -1, 150, .50, rot(0, 40, 10), (-9, 9.5, .09)))):
            B[f'comet{i}'] = (o.at(t), R_, r); X['tails'][f'comet{i}'] = tl; X['orbits'].append((o, t, dr, span))
    # robe: a long narrow bell round both legs, open in front, its points turn to the left
    rows = []; yaw = math.atan2(F[0], F[2]); cy, sy = math.cos(yaw), math.sin(yaw)
    for y, cx, cz, rx, rz in ((10.85, .26, 0, .80, .62), (9.7, .45, 0, 1.12, .86), (7.6, .62, .15, 1.20, 1.0), (5.4, .86, .2, 1.18, 1.02), (3.4, 1.25, .1, 1.22, 1.05), (1.6, 1.25, 0, 1.35, 1.1), (.1, .5, .1, 1.5, 1.1)):
        rows.append([T(cx+cy*math.sin(a)*rx+sy*math.cos(a)*rz, y, cz-sy*math.sin(a)*rx+cy*math.cos(a)*rz) for a in map(math.radians, (-352, -300, -250, -200, -150, -100, -50, 6))])
    if act: d = c(0, .05, 0)-np.mean(rows[0], 0); rows[0] = [p+d for p in rows[0]]; rows[1] = [p+d*.35 for p in rows[1]]
    robe = Cloth('robe', drape(rows, 221, 80, teeth([(0, .86), (.14, .72), (.34, .86), (.52, .74), (.72, .88), (.88, .76), (1, .86)], 1.7), lambda u, v: u*13+.5*v+.22*np.sin(v*4+u*9), lambda u, v: .16*np.clip(v*5, 0, 1)+.26*np.clip(v-.2, 0, 1)), 'robe', 'space', band=.11, edges='uUV', group='robe', rim=1)
    B['shinR'] = (B['shinR'][0]+V(.25, 0, 0), *B['shinR'][1:])
    # the long mantle: near edge N, right-hand contour R, back B and C, far edge F
    net = [[(1.8, 13.0, 1.75), (2.5, 13.3, .3), (1.5, 13.6, -1.5), (-.1, 13.7, -2.0), (-1.5, 13.4, -1.7)],
           [(2.9, 11.2, 2.2), (4.5, 11.4, .4), (3.3, 11.7, -2.2), (.6, 11.7, -3.0), (-1.3, 11.7, -2.3)],
           [(3.8, 8.2, 2.4), (6.3, 8.4, .3), (4.8, 8.6, -2.8), (1.6, 8.6, -3.8), (-.6, 8.8, -2.8)],
           [(3.4, 4.8, 2.4), (6.5, 4.9, .2), (4.7, 5.0, -3.0), (1.9, 5.2, -4.0), (-.3, 5.6, -3.0)],
           [(1.2, 2.5, 2.2), (4.9, 1.9, .1), (3.2, 2.5, -2.8), (.4, 2.3, -3.6), (-1.7, 2.9, -2.9)],
           [(-4.6, 1.3, 1.8), (-2.2, -.2, -.5), (-1.0, 1.4, -2.2), (-3.4, 1.9, -2.8), (-6.4, 2.3, -2.6)]]
    net = [[TR(p) for p in r] for r in net]
    if act:
        top = [c(1.25, 2.55, .95), c(1.75, 2.75, -.4), c(.8, 3.0, -1.2), c(-.5, 3.0, -1.3), c(-1.5, 2.75, -.9)]; k = (1, .45, .12, 0, 0, 0); dl = [np.array(a)-np.array(b) for a, b in zip(top, net[0])]; net = [[np.array(p)+dl[i]*k[r]+V(.9, .5, 0)*(r/5.)*(2.2 if i < 3 else 1.) for i, p in enumerate(row)] for r, row in enumerate(net)]
    man = Cloth('mantle', drape(net, 241, 90, teeth([(0, 1.), (.045, .90), (.15, .83), (.25, .90), (.295, 1.02), (.34, .90), (.46, .83), (.62, .95), (.85, .84), (.955, .90), (1, 1.)], 1.25), lambda u, v: u*15+.7*v, lambda u, v: .55*np.clip(v-.05, 0, 1)**.8), 'black', 'space', band=.10, edges='uUV', group='mantle', swell=lambda v: 1+3.6*np.sin(np.pi*np.clip(v*1.05, 0, 1))**2)
    return B, [robe, man]+shoulders(c, C)+hair(B['head']), X

# ------------------------------------------------------------------ drawn light: sun, corona, orbits, tails (flat shapes, two layers, no blur)
GLOW, PALE = '#4db2f0', '#dcf6ff'
class Lay:
    def __init__(s, S): s.S = S; s.im = Image.new('RGBA', (S.W*S.ss, S.H*S.ss), (0, 0, 0, 0)); s.d = ImageDraw.Draw(s.im)
    def poly(s, P, c): s.d.polygon([(x*s.S.ss, y*s.S.ss) for x, y in P], fill=c)
    def pen(s, P, w, c):
        """a stroke with a width per point"""
        P = np.asarray(P, float); t = np.gradient(P, axis=0); t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-6); n = np.stack([-t[:, 1], t[:, 0]], 1)*np.broadcast_to(np.asarray(w, float), (len(P),))[:, None]/2; s.poly(np.concatenate([P+n, (P-n)[::-1]]), c)
    def circle(s, x, y, r, c): k = s.S.ss; s.d.ellipse([(x-r)*k, (y-r)*k, (x+r)*k, (y+r)*k], fill=c)
def corona(L, x, y, r, seed=3, k=1., lean=math.radians(205)):
    """thin and uneven, longer towards the opponent; every tongue bends to his side"""
    rng = np.random.default_rng(seed); N = 30; T = []
    for i in range(N):
        a = 2*math.pi*(i+rng.uniform(-.3, .3))/N; to = (.5+.5*math.cos(a-lean))**1.5; l = .03+.05*rng.random()+.10*to
        if i % 3 == 0: l += .07+.40*to*rng.uniform(.5, 1)
        T.append((a, l*k, .16*math.sin(lean-a)*(1+3*l)))
    for q, c, base in ((1., GLOW, 1.055), (.50, PALE, 1.022)):
        P = []
        for i, (a, l, b) in enumerate(T):
            a2 = T[(i+1) % N][0]+(2*math.pi if i == N-1 else 0); th = .5+.5*math.cos(a-lean); R0 = r*(base+.035*th*q)
            tip = (a+b+.02, r*(base+l*q*(1.25 if q < 1 else 1))); m = (a+a2)/2
            for t in np.linspace(0, 1, 8, endpoint=False): u = t**.55; P.append((a-.5*(a2-a)*(1-u)+(tip[0]-a)*u, R0+(tip[1]-R0)*t**1.7))
            for t in np.linspace(0, 1, 8, endpoint=False): u = 1-(1-t)**.55; P.append((tip[0]+(m-tip[0])*(1-(1-t)**.6 if False else t**1.0), tip[1]+(R0-tip[1])*(1-(1-t)**2.2)))
        L.poly([(x+math.cos(a)*q_, y+math.sin(a)*q_) for a, q_ in P], c)
def sun(L, S, p, r, **k):
    x, y = S.xy(p); R = r*S.S; corona(L, x, y, R, **k); L.circle(x, y, R*1.012, '#ffffff'); L.circle(x, y, R, '#1d1230'); L.circle(x, y, R*.988, '#0d0919'); return x, y, R
class Orbit:
    def __init__(s, c, r, tilt, turn, sq=1.): s.c, s.r = V(*c), r; s.R = rot(z=turn) @ rot(x=tilt)
    def at(s, t): t = math.radians(t); return s.c+s.R @ V(math.cos(t)*s.r, 0, math.sin(t)*s.r)
    def draw(s, back, front, S, w=2.2, c=GLOW, t0=0., span=230, dirn=1):
        """from the comet (t0) backwards; the line gets thinner and ends"""
        n = int(span/3)+1; T = [t0-dirn*3.*i for i in range(n)]; P = [s.at(t) for t in T]; X = [S.xy(p) for p in P]; F = [p[2] > 0 for p in P]; W = w*np.linspace(1.15, .10, n); i = 0
        while i < n-1:
            j = i
            while j < n-1 and F[j+1] == F[i]: j += 1
            e = min(j+1, n-1)
            (front if F[i] else back).pen(X[i:e+1], W[i:e+1], c); i = max(j, i)+1 if j == i else j+(0 if F[min(j+1, n-1)] == F[i] else 1)
def tail(L, x, y, a, l, w, bend=.5, seed=0):
    """two tails: the gas tail straight and narrow, the dust tail wide and bent. a = direction of the tails"""
    rng = np.random.default_rng(seed); u, n = V(math.cos(a), math.sin(a)), V(-math.sin(a), math.cos(a))
    if bend < 0: n = -n; bend = -bend
    def fan(l, w, bend, side, c, teeth):
        A = []; B = []
        for t in np.linspace(0, 1, 26): m = V(x, y)+u*l*t+n*(bend*l*t*t+side*w*t); hw = w*(.62*math.sqrt(max(1-t, 0))*(.55+1.1*t)+.12*(1-t)); A.append(m-n*hw); B.append(m+n*hw)
        L.poly(A+B[::-1], c)
        for q, ll in teeth: m = [V(x, y)+u*l*ll*t+n*(bend*l*t*t*ll*ll+side*w*t*ll+q*w*t) for t in np.linspace(.15, 1, 16)]; L.pen(m, np.linspace(w*.55, 0, 16), c)
    fan(l*.84, w*1.25, bend, .60, GLOW, [(.85, 1.05), (-.40, .90), (.3, 1.16)]); fan(l*.62, w*.66, bend, 1.0, PALE, [(.5, 1.10), (-.3, .9)])
    fan(l*1.18, w*.50, 0, -.62, GLOW, []); fan(l*.92, w*.22, 0, -1.4, PALE, [])
def coma(L, x, y, r, a):
    """the bow wave: close in front of the nose, it runs out into the tails"""
    u, n = V(math.cos(a), math.sin(a)), V(-math.sin(a), math.cos(a))
    for k, c, z in ((1., GLOW, 1.), (.76, PALE, .72)):
        A, B = [], []
        for t in np.linspace(0, 1, 40): h = 1.16*k*min(1, t/.30)**.5*(1-.72*max(0, (t-.30)/.70)**1.3); A.append(V(x, y)+u*r*(-1.22*k+t*4.1*z)-n*r*h); B.append(V(x, y)+u*r*(-1.22*k+t*3.5*z)+n*r*h)
        L.poly(A+B[::-1], c)
def flame(L, x, y, r, a, seed=5, k=1.):
    """the light of the stolen star: it burns, and it pulls away from her"""
    rng = np.random.default_rng(seed); N = 13; T = sorted(a+q for q in (np.linspace(-2.7, 2.7, N)+rng.uniform(-.12, .12, N)))
    for q, c in ((1., GLOW), (.62, PALE)):
        P = []
        for i, t in enumerate(T):
            f = max(0, math.cos((t-a)*.62)); l = r*(.95+(.35+1.75*f**2*(1 if i % 2 else .5)*rng.uniform(.8, 1.1))*k*q); w = .20; b = (a-t)*.16*f
            P += [(t-w, r*.98*(.9+.12*q)), (t-w*.35+b*.5, (r+l)*.5), (t+b, l), (t+w*.45+b*.4, (r+l)*.48), (t+w, r*.98*(.9+.12*q))]
        P += [(t, r*.95) for t in np.linspace(T[-1]+.3, T[0]+2*math.pi-.3, 8)]
        L.poly([(x+math.cos(t)*l, y+math.sin(t)*l) for t, l in P], c)

def compose(S, pose, lw=1., parts='all', **k):
    """everything of one picture. Returns the picture and the black mask without the light"""
    B, cl, X = pose; back, front = Lay(S), Lay(S); nb = {n: v for n, v in B.items() if n.startswith('comet')}; h = B['head']; ss = S.ss
    if parts != 'figure':
        for o, t0, dr, span in X['orbits']: o.draw(back, front, S, 3.0*lw, GLOW, t0, span, dr)
    com = {True: None, False: None}
    for n, v in nb.items():
        p, _, r = v; x, y = S.xy(p); L = front if p[2] > 0 else back; a, l, b = X['tails'][n]; tail(L, x, y, math.radians(a), l*r*S.S, r*S.S*1.05, b); coma(L, x, y, r*S.S*1.28, math.radians(a))
    if 'sun' in X: p, r, kw = X['sun']; sun(back, S, p, r, **kw)
    if 'shard' in B: x, y = S.xy(B['shard'][0]+B['shard'][1] @ V(0, .1, 0)*B['shard'][2]); flame(back, x, y, B['shard'][2]*S.S*.86, math.radians(X.get('burn', 200)), k=X.get('rays', 1))
    fig = S.draw(B, cl, lw, **k); im = back.im.copy(); mask = np.asarray(fig)[..., 3].copy()
    def comets(f):
        sub_ = {n: v for n, v in nb.items() if (v[0][2] > 0) == f}
        if not sub_: return None
        return S.draw(sub_, [], lw, comets=True)
    if 'sun' in X: d = Lay(S); d.circle(*S.xy(X['sun'][0]), X['sun'][1]*S.S+2, '#000000'); mask = np.maximum(mask, np.asarray(d.im)[..., 3])
    b = comets(False)
    if b: im.alpha_composite(b); mask = np.maximum(mask, np.asarray(b)[..., 3])
    im.alpha_composite(fig); im.alpha_composite(front.im); b = comets(True)
    if b: im.alpha_composite(b); mask = np.maximum(mask, np.asarray(b)[..., 3])
    return im, Image.fromarray(mask)

# ------------------------------------------------------------------ the sheet
BG = '#cfe7ea'
font = lambda f, z: ImageFont.truetype(os.path.join(ROOT, 'game/assets/fonts', f), z)
def small(im, W, H): return im.resize((W, H), Image.BOX)
def black(mask, h, W=None):
    b = mask.getbbox(); m = mask.crop(b); w = round(m.width*h/m.height); m = m.resize((w, h), Image.LANCZOS); o = Image.new('RGBA', (w, h), (*INK, 255)); o.putalpha(m); return o
FIG = dict(W=860, H=1010, S=41, look=(0, 8.6, 0), at=(440, 530))
def main_figure(ss=3):
    S = Shot(**FIG, ss=ss); im, m = compose(S, pose()); return im, m
def sheet(out, ss=3):
    W, H = 1500, 1125; im = Image.new('RGBA', (W, H), BG); d = ImageDraw.Draw(im); D = lambda t, x, y, z: d.text((x, y), t, font=font('SundertowDisplay.ttf', z), fill=INK, anchor='ls'); N = lambda t, x, y, z=19, a='ls': d.text((x, y), t, font=font('Inter-SemiBold.otf', z), fill=INK, anchor=a)
    d.rectangle([0, 1022, W, H], fill='#b5d3d8'); d.ellipse([240, 1070, 630, 1096], fill='#8fb3bd')
    big, m = main_figure(ss); fig = small(big, FIG['W'], FIG['H']); im.alpha_composite(fig, (0, 56))
    b = m.getbbox(); full = big.crop(big.getbbox()); full.resize((round(full.width*900/full.height), 900), Image.LANCZOS).save(os.path.join(OUT, 'qualm_a_figure.png'))
    def panel(x, y, w, h, S_, ps, lw, bg, extra=None, **k):
        q, _ = compose(S_, ps, lw, **k); q = small(q, w, h); p = Image.new('RGBA', (w, h), bg); 
        if extra: extra(ImageDraw.Draw(p), w, h)
        p.alpha_composite(q); im.paste(p, (x, y)); ImageDraw.Draw(im).rectangle([x-3, y-3, x+w+2, y+h+2], outline=INK, width=5)
    ps = pose(); h = ps[0]['head'][0]
    D('QUALM A', 46, 84, 66); D('THE ECLIPSE', 48, 122, 30); N('Villain, floating psychic.', 48, 150, 18); N('Concept, not a game model.', 48, 174, 18)
    D('UP CLOSE', 880, 78, 25); w, hh = 350, 420; panel(880, 96, w, hh, Shot(w, hh, 112, tuple(h+V(.25, 1.0, 0)), (168, 212), eye_y=9, ss=ss), ps, .92, '#8fb6d8')
    D('IN BLACK', 1262, 78, 25); k = black(m, 300); im.alpha_composite(k, (1262+(200-k.width)//2, 96)); t = black(m, 64); y = 440; im.alpha_composite(t, (1262, y))
    c = fig.crop(fig.getbbox()); c = c.resize((round(c.width*64/c.height), 64), Image.LANCZOS); im.alpha_composite(c, (1328, y)); a = c.getchannel('A'); g = c.convert('L').convert('RGBA'); g.putalpha(a); im.alpha_composite(g, (1400, y)); N('64 px', 1262, y+92, 18)
    D('GO BIG: THE COMET', 880, 572, 25); w, hh = 580, 392; act = pose(True); panel(880, 590, w, hh, Shot(w, hh, 17.4, (-1.0, 9.0, 0), (322, 196), ss=ss), act, .62, '#b4d3e2')
    N('The star burns her hand. She does not let go.', 880, 1058, 21); N('Old light still arrives: every blow lands twice.', 880, 1090, 21)
    im.convert('RGB').save(out)

if __name__ == '__main__':
    m = sys.argv[1] if len(sys.argv) > 1 else 'sheet'
    if m == 'sheet': sheet(os.path.join(OUT, 'qualm_a.png'), int(sys.argv[2]) if len(sys.argv) > 2 else 3)
    if m == 'work':
        v, o = sys.argv[2:4]; ss = int(sys.argv[4]) if len(sys.argv) > 4 else 2; ps = B, cl, X = pose(v == 'act')
        z = lambda b, q, S_=120: Shot(700, 620, S_, tuple(B[b][0]+V(*q)), (350, 310), eye_y=9, ss=ss)
        S, lw = dict(main=lambda: (Shot(**FIG, ss=ss), 1), face=lambda: (Shot(700, 840, 224, tuple(B['head'][0]+V(.25, 1., 0)), (336, 424), eye_y=9, ss=ss), 1.5), hand=lambda: (z('palmR', (-.3, .8, 0)), 1.4), hand2=lambda: (z('palmL', (-.9, -.2, 0)), 1.4), body=lambda: (z('chest', (0, .4, 0), 90), 1.3), feet=lambda: (z('bootL', (-.6, .6, 0), 80), 1.2), act=lambda: (Shot(1160, 784, 34.8, (-1.0, 9.0, 0), (644, 392), ss=ss), 1.))[v]()
        im, _ = compose(S, ps, lw); im = small(im, S.W, S.H); bg = Image.new('RGBA', im.size, BG); bg.alpha_composite(im); bg.convert('RGB').save(o)

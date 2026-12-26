"""HUMPH, wants his deposit back, version 3 (space theme). The approved figure of version 2; only dish, tank, gauge and paint are new. Inked by humph_render.py.
python3 art/concepts/v3/humph.py            -> out/concepts/v3/humph.png and humph_figure.png
python3 art/concepts/v3/humph.py work NAME  -> out/concepts/v3/work_humph/NAME.png (one view, for checking)
Units: 1 = one game unit, he stands 14 high. Body space: +z front, +y up, +x HIS LEFT. He faces left in the picture, so his left side is on our side."""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from humph_render import Model, rot, unit, frame, ik, ROOT, WORK

MATS = dict(
    skin=dict(lit='#b4db8d', sh='#69a37b', deep='#356661', hi='#e6f8bf', line='#356661', th=.20, hith=.965),
    skin2=dict(lit='#79b283', sh='#457c70', deep='#295258', hi='#b4dfa0', line='#295258', th=.20, hith=.97),
    suit=dict(type=.5, lit='#62426f', sh='#412a52', deep='#271739', hi='#9b7aa6', line='#201031', th=.22, hith=.975),
    suit2=dict(type=.5, lit='#48304f', sh='#30203f', deep='#1f132d', hi='#7f6185', line='#1a0f28', th=.22, hith=.975),
    cream=dict(lit='#fbf0da', sh='#cdb4c0', deep='#8d7396', hi='#ffffff', line='#8d7396', th=.10, hith=.97),
    pearl=dict(lit='#fdf4e2', sh='#d3bcc4', deep='#957c9c', hi='#ffffff', line='#a58ba6', th=.06, hith=.955),
    plate=dict(type=.5, lit='#dd7b3e', sh='#a14a33', deep='#5c2433', hi='#ffd9a8', line='#5c2433', th=.10, hith=.955),
    graph=dict(type=.5, lit='#5a5478', sh='#3b3557', deep='#251c3b', hi='#a9a6c8', line='#1d1230', th=.14, hith=.96),
    copper=dict(type=.5, lit='#dd7b3e', sh='#a14a33', deep='#5c2433', hi='#ffd9a8', line='#5c2433', th=.10, hith=.955),
    chrome=dict(type=1, lit='#cddbed', sh='#8292b8', deep='#3f3f68', hi='#ffffff', line='#3f3f68'),
    iron=dict(type=1, lit='#6a6485', sh='#443d60', deep='#271e3d', hi='#a9a6c8', line='#1d1230'),
    red=dict(lit='#e23a3f', sh='#9a1f43', deep='#5e1238', hi='#ffb09c', line='#5e1238', th=.1, hith=.93),
    eye=dict(type=2, lit='#ffb41e'), eye_r=dict(type=2, lit='#f07c12'), eye_p=dict(type=2, lit='#ffe487'), pupil=dict(type=2, lit='#1d1230'), white=dict(type=2, lit='#ffffff'),
    fuel=dict(type=2, lit='#19d3a2'), fuel_p=dict(type=2, lit='#b8fce2'), fuel_d=dict(type=2, lit='#0a8f82'), glass=dict(type=2, lit='#dff3f1'), glass_d=dict(type=2, lit='#3a3158'),
)
S_ = lambda s: f'p.x*={s};'          # mirrored parts are written for his left side, +x outward
CONST = r'''
static const float CH[]={-.35f,0,-.01f,.80f,.60f,.1f, .45f,0,.04f,.98f,.72f,.15f, 1.15f,0,.12f,1.20f,.86f,.25f, 1.75f,0,.08f,1.26f,.84f,.25f, 2.2f,0,-.02f,.98f,.66f,.2f, 2.62f,0,-.04f,.52f,.5f,0};
static float chest(V3 p){float d=loft(p,CH,6,.2f);V3 q=v3(fabsf(p.x),p.y,p.z);return smin(d,cap(q,v3(.1f,2.34f,-.06f),v3(1.22f,1.96f,-.04f),.38f,.40f),.3f);}
static const float WA[]={-.75f,0,0,.76f,.58f,.1f, -.1f,0,.02f,.67f,.51f,.1f, .7f,0,.02f,.80f,.60f,.1f};
static const float PE[]={-.62f,0,-.02f,.50f,.46f,0, -.25f,0,-.03f,.80f,.60f,.1f, .25f,0,-.02f,.84f,.62f,.1f, .8f,0,0,.72f,.55f,.1f};
static float pelvis(V3 p){float d=loft(p,PE,4,.25f);V3 q=v3(fabsf(p.x),p.y,p.z);return smin(d,ell(q,v3(.42f,-.18f,-.30f),v3(.46f,.52f,.42f)),.2f);}
static const float TH[]={-2.95f,0,.02f,.33f,.35f,.2f, -2.4f,0,.03f,.37f,.41f,.2f, -1.4f,0,.07f,.46f,.53f,.2f, -.5f,0,.03f,.56f,.60f,.15f, 0,0,0,.58f,.60f,.1f, .35f,0,0,.46f,.46f,0};
static const float SH[]={-2.45f,0,-.02f,.27f,.30f,.1f, -1.8f,0,-.06f,.30f,.34f,.2f, -1.0f,0,-.10f,.36f,.41f,.2f, -.35f,0,-.02f,.34f,.36f,.2f, 0,0,.02f,.35f,.37f,.1f, .3f,0,0,.30f,.32f,0};
static const float BT[]={-2.75f,0,0,.38f,.42f,.15f, -2.2f,0,-.01f,.39f,.44f,.15f, -1.5f,0,-.06f,.44f,.49f,.2f, -.95f,0,-.06f,.50f,.55f,.2f, -.35f,0,-.03f,.58f,.63f,.2f};
static const float UA[]={-2.4f,0,0,.25f,.26f,.15f, -1.8f,0,.01f,.28f,.30f,.2f, -1.0f,0,.04f,.34f,.38f,.2f, -.35f,.02f,0,.41f,.42f,.15f, 0,0,0,.42f,.42f,.1f, .3f,-.04f,0,.32f,.34f,0};
static const float FA[]={-2.2f,0,0,.20f,.23f,.1f, -1.5f,0,.01f,.27f,.30f,.2f, -.8f,0,.02f,.32f,.34f,.2f, -.2f,0,0,.30f,.31f,.15f, .25f,0,0,.26f,.28f,0};
static const float GC[]={-2.3f,0,0,.25f,.28f,.1f, -1.85f,0,0,.31f,.34f,.2f, -1.4f,0,0,.42f,.45f,.25f, -1.02f,0,0,.55f,.57f,.25f};
static const float FT[]={-.66f,0,-.44f,.24f,.30f,0, -.35f,0,-.36f,.39f,.52f,.1f, .10f,0,-.34f,.41f,.52f,.1f, .65f,.02f,-.50f,.46f,.40f,.15f, 1.15f,.03f,-.62f,.44f,.30f,.15f, 1.55f,.03f,-.70f,.28f,.20f,.1f};
static float foot(V3 p){return loft(v3(p.x,p.z,p.y),FT,6,.12f);}
static const float SOLE[]={-.24f,-.70f, .24f,-.70f, .41f,-.40f, .40f,.10f, .49f,.62f, .50f,1.10f, .33f,1.52f, .05f,1.66f, -.24f,1.52f, -.41f,1.10f, -.44f,.62f, -.38f,.10f, -.40f,-.40f};
/* ---- skull: a wedge face under two crests that sweep back, with a valley between them ---- */
static inline V3 EY(V3 p){V3 q=v3(p.x-.655f,p.y-1.16f,p.z-1.02f);q=rY(q,-.46f);q=rX(q,-.05f);return rZ(q,-.40f);}
static const V3 ER={.63f,.44f,.40f};
static inline float lidU(float x){return U[1]*(.235f-.52f*(x-.12f)*(x-.12f)-.05f*x);}
static inline float lidL(float x){return U[2]*(-.27f+.62f*(x+.05f)*(x+.05f));}
static const float CR[]={.56f,2.02f,1.10f,.16f, .59f,2.48f,.92f,.18f, .61f,2.92f,.36f,.20f, .63f,3.20f,-.55f,.19f, .67f,3.36f,-1.55f,.16f, .66f,3.42f,-2.35f,.14f, .62f,3.44f,-2.95f,.12f};
static float skull(V3 p){V3 q=v3(sqrtf(p.x*p.x+.0025f),p.y,p.z);
  float d=ell(q,v3(0,1.80f,-.16f),v3(1.28f,1.16f,1.38f));
  float l=cap(q,v3(.56f,2.24f,.22f),v3(.62f,2.72f,-1.10f),.82f,.60f);l=smin(l,cap(q,v3(.62f,2.72f,-1.10f),v3(.66f,3.05f,-2.25f),.60f,.34f),.45f);l=smin(l,cap(q,v3(.66f,3.05f,-2.25f),v3(.62f,3.26f,-2.85f),.33f,.21f),.25f);d=smin(d,l,.30f);
  float r=tube(q,CR,7,.14f);d=smin(d,r,.24f);
  d=smin(d,ell(q,v3(0,1.78f,.80f),v3(.92f,.44f,.62f)),.25f);
  float j=ell(q,v3(0,.86f,.52f),v3(.94f,.98f,.92f));j=smin(j,cap(q,v3(0,.10f,1.10f),v3(0,.28f,1.00f),.30f,.40f),.30f);d=smin(d,j,.30f);
  d=smin(d,ell(q,v3(.86f,.80f,.76f),v3(.30f,.22f,.42f)),.22f);                        /* cheekbone */
  d=smin(d,cap(q,v3(.52f,.52f,.62f),v3(.12f,.12f,1.0f),.30f,.24f),.2f);                 /* jaw line */
  float b=cap(q,v3(.13f,1.33f,1.46f),v3(.72f,1.60f,1.40f),.19f,.22f);b=smin(b,cap(q,v3(.72f,1.60f,1.40f),v3(1.32f,2.04f,.62f),.22f,.13f),.12f);d=smin(d,b,.13f+.16f*ss(1.62f,1.95f,q.y)); /* brow */
  d=smin(d,cap(q,v3(0,1.22f,1.42f),v3(0,.74f,1.60f),.10f,.115f),.14f);                 /* nose */
  d=smin(d,ell(q,v3(.10f,.70f,1.50f),v3(.11f,.09f,.13f)),.06f);
  d=smin(d,ell(q,v3(0,.375f,1.345f),v3(.27f,.085f,.12f)),.10f);d=smin(d,ell(q,v3(0,.20f,1.355f),v3(.19f,.085f,.12f)),.09f); /* lips */
  V3 e=EY(q);d=smax(d,-ell(e,v3(0,0,.05f),v3(.70f,.50f,.46f)),.07f);
  return d;}
static float eyeb(V3 p){V3 e=EY(v3(fabsf(p.x),p.y,p.z));return ell(e,v3(0,0,0),ER);}
static float lids(V3 p){V3 e=EY(v3(fabsf(p.x),p.y,p.z));float o=ell(e,v3(0,0,0),v3(.72f,.53f,.49f));float a=smax(o,-(e.y-lidU(e.x)),.04f),b=smax(o+.025f,e.y-lidL(e.x),.04f);return smax(mn(a,b),-(e.z+.06f),.03f);}
/* ---- the listening dish: a swept, hollow reflector in two plates. -x = to the front, +x = to the back, +z = the hollow side ---- */
static const float DOUT[]={-.08f,-1.22f, .42f,-1.12f, .98f,-.50f, 1.20f,.16f, 1.27f,.80f, 1.24f,1.50f, 1.04f,1.80f, .16f,1.56f, -.02f,1.40f, -.66f,.06f, -.68f,-.50f, -.46f,-.96f};
#define ND 12
static inline V3 DQ(V3 p){float ty=mx(p.y+.2f,0);p.x-=.13f*ty*ty;return p;}               /* swept back like a fin */
static inline float drad(V3 q){return len2((q.x-.24f)/.95f,(q.y-.18f)/1.55f);}
static inline float dsur(float r){return -.38f+.46f*r*r+.075f*ss(.585f,.615f,r);}         /* one step: the hollow has an inner and an outer ring */
static inline float dcut(V3 q){return (q.y+.30f)-.34f*(q.x+.62f);}                          /* the line between the pearl and the graphite plate, rises to the back */
static inline float dslot(V3 q){float v=dcut(q);return mx(fabsf(v)-.045f-.34f*mx(q.x-.58f,0),.58f-q.x);}   /* one deep notch in the back edge, it opens outwards */
static float dish(V3 p){V3 q=DQ(p);float o=poly(q.x,q.y,DOUT,ND),r=drad(q),z=q.z-dsur(r),c=-dslot(q);
  float skin=mx(cmax(o,fabsf(z)-.06f,.03f),c);
  float rim=mx(cmax(fabsf(o+.06f)-.06f,fabsf(z)-.13f,.05f),c);
  float back=cmax(oct2(q.x-.10f,q.y+.02f)-.42f,fabsf(q.z+.46f)-.14f,.08f);return mn(mn(skin,rim),back)*.86f;}
/* ---- blaster outlines in (z, y), muzzle to +z ---- */
static const float RCV[]={-1.55f,.30f, -1.30f,.52f, -.55f,.62f, 1.35f,.58f, 1.75f,.40f, 1.75f,-.06f, 1.25f,-.34f, .30f,-.42f, -.55f,-.34f, -1.35f,-.10f, -1.60f,.05f};
static const float GRP[]={-.28f,-.20f, .26f,-.20f, .06f,-.85f, -.06f,-1.42f, -.16f,-1.60f, -.72f,-1.46f, -.66f,-1.20f, -.46f,-.70f};
static const float JU[]={3.55f,.10f, 3.45f,.42f, 3.95f,.52f, 4.70f,.42f, 5.30f,.16f, 5.52f,-.12f, 5.34f,-.05f, 4.9f,.07f};
static const float JL[]={3.45f,-.02f, 4.75f,-.08f, 5.02f,-.20f, 4.55f,-.40f, 3.90f,-.46f, 3.40f,-.36f};
static const float SGT[]={-.70f,.58f, -.62f,.86f, -.10f,.92f, 1.9f,.80f, 2.2f,.56f};
static void hosep(int i,float*o){float t=i/16.f,a=(1-t)*(1-t)*(1-t),b=3*(1-t)*(1-t)*t,c=3*(1-t)*t*t,d=t*t*t;for(int k=0;k<3;k++)o[k]=a*U[8+k]+b*U[11+k]+c*U[14+k]+d*U[17+k];}
static float HO[17][3];static void prep(void){for(int i=0;i<=16;i++)hosep(i,HO[i]);}
static float hose(V3 p,float*tt){float d=1e9f;for(int i=1;i<=16;i++){float*o=HO[i-1],*q=HO[i];V3 w=v3(p.x-o[0],p.y-o[1],p.z-o[2]),e=v3(q[0]-o[0],q[1]-o[1],q[2]-o[2]);float h=cl(dot(w,e)/dot(e,e),0,1);V3 r=sub(w,mul(e,h));float l=dot(r,r);if(l<d){d=l;if(tt)*tt=(i-1+h)/16;}}return sqrtf(d);}
/* fold tables */
static const float FTH[]={-0.3f,0.2f,0.4f,1.3f,0.085f,2.8f, -0.62f,0.f,0.36f,1.1f,0.07f,2.4f, -0.95f,0.35f,0.32f,0.8f,0.05f,2.f, -2.3f,2.9f,0.05f,1.5f,0.085f,2.8f, -2.6f,-2.8f,0.14f,1.3f,0.08f,2.6f, -2.05f,2.4f,-0.22f,1.1f,0.06f,2.2f, -1.65f,2.f,-0.3f,0.8f,0.045f,1.8f};
static const float FSH[]={-0.28f,3.f,0.05f,1.4f,0.07f,2.6f, -0.56f,2.7f,0.14f,1.2f,0.06f,2.2f, -0.8f,-2.6f,-0.12f,1.f,0.04f,1.8f};
static const float FUA[]={-2.08f,0.2f,0.05f,1.5f,0.075f,2.8f, -1.78f,-0.4f,0.18f,1.3f,0.065f,2.4f, -0.5f,2.2f,0.25f,1.1f,0.05f,2.2f, -0.42f,-2.4f,-0.25f,1.1f,0.05f,2.2f};
static const float FFA[]={-0.18f,0.1f,0.f,1.5f,0.075f,2.8f, -0.44f,-0.5f,0.18f,1.2f,0.06f,2.4f, -0.72f,0.9f,-0.16f,1.1f,0.05f,2.f, -0.96f,-0.9f,0.14f,1.f,0.04f,1.8f};
static const float FWA[]={-0.05f,0.7f,0.16f,1.2f,0.075f,2.6f, 0.24f,-0.5f,-0.18f,1.3f,0.075f,2.6f, 0.46f,1.6f,0.12f,1.1f,0.06f,2.2f, -0.3f,-1.2f,0.16f,1.1f,0.06f,2.2f, -0.38f,1.7f,-0.12f,1.f,0.05f,2.f};
static const float FCH[]={0.18f,1.35f,0.34f,0.9f,0.07f,2.6f, 0.52f,1.5f,0.46f,0.9f,0.06f,2.4f, 0.88f,1.7f,0.5f,0.7f,0.05f,2.f, 0.2f,-1.35f,-0.34f,0.9f,0.07f,2.6f, 0.55f,-1.5f,-0.46f,0.9f,0.06f,2.4f};
static const float FPE[]={-0.18f,0.4f,0.5f,0.8f,0.07f,2.6f, -0.2f,-0.4f,-0.5f,0.8f,0.07f,2.6f, 0.1f,1.25f,0.36f,0.8f,0.06f,2.2f, 0.1f,-1.25f,-0.36f,0.8f,0.06f,2.2f, -0.12f,1.8f,0.5f,0.7f,0.05f,2.f};
static const float SEG[]={0};
'''
P = []
def add(name, bone, mat, at, sdf, paint='', group=None, lip=.8): P.append(dict(name=name, bone=bone, mat=mat, at=at, sdf=sdf, paint=paint, group=group or name, lip=lip))

# ---- torso ----
add('chest', 'chest', 'suit', (0, 1.2, 0, 2.3), 'return chest(p)+folds(p,FCH,5,0);', 'float l;folds(p,FCH,5,&l);if(l<0)s->ink=1;SEAM(s,p.x,1.6f);SEAM(s,p.y-1.02f-.25f*fabsf(p.x),1.4f);', 'suit')
add('waist', 'waist', 'suit', (0, 0, 0, 1.4), 'return loft(p,WA,3,.1f)+folds(p,FWA,5,0);', 'float l;folds(p,FWA,5,&l);if(l<0)s->ink=1;', 'suit')
add('pelvis', 'pelvis', 'suit', (0, 0, 0, 1.6), 'return pelvis(p)+folds(p,FPE,5,0);', 'float l;folds(p,FPE,5,&l);if(l<0)s->ink=1;if(p.z>0)SEAM(s,p.x,1.5f);', 'suit')
add('neck', 'neck', 'skin2', (0, .4, 0, 1.2), 'float d=cap(p,v3(0,-.3f,-.05f),v3(0,1.0f,.05f),.31f,.33f);V3 q=v3(fabsf(p.x),p.y,p.z);return smin(d,cap(q,v3(.08f,-.3f,.26f),v3(.26f,.8f,.16f),.07f,.08f),.06f);', '')
add('collar_in', 'chest', 'suit2', (0, 2.62, 0, 1.1), 'V3 q=rX(sub(p,v3(0,2.62f,.02f)),-.20f);return smax(fabsf(len2(q.x,q.z*1.05f)-.60f+.10f*q.y)-.05f,fabsf(q.y-.05f)-.24f,.04f);')
add('collar', 'chest', 'cream', (0, 2.62, 0, 1.2), 'V3 q=rX(sub(p,v3(0,2.60f,.02f)),-.20f);float r=len2(q.x,q.z*1.05f)-.76f+.16f*q.y;return cmax(fabsf(r)-.125f,fabsf(q.y)-.17f,.055f);',
    'V3 q=rX(sub(p,v3(0,2.60f,.02f)),-.20f);float a=atan2f(q.x,q.z);SEAM(s,q.y+.03f,1.5f);if(fabsf(a)<.16f&&len2(q.x,q.z)>.7f)s->mat=M_copper;')
VEST = 'static const float V[]={-.2f,.86f, 0,.86f, .30f,.98f, .74f,.86f, 1.10f,1.24f, 1.14f,1.70f, .92f,2.06f, .52f,2.22f, .30f,2.02f, 0,1.90f, -.2f,1.90f};'
add('vest', 'chest', 'plate', (0, 1.3, .4, 1.7), VEST + 'float q=poly(fabsf(p.x),p.y,V,11);return mx(cmax(cmax(chest(p)-.15f+.12f*fabsf(p.x)*.5f,q,.06f),-(chest(p)-.01f),.0f),-p.z);',
    VEST + 'float q=poly(fabsf(p.x),p.y,V,11);SEAM(s,q+.11f,1.5f);SEAM(s,p.x,1.3f);for(int i=0;i<3;i++){float a=fabsf(p.x)-.80f+.0f*i,b=p.y-1.26f-.13f*i-.15f*fabsf(p.x);if(fabsf(a)<.15f&&fabsf(b)<.026f)s->ink=1;}')
# harness: over the shoulders, down to the belt
STR = 'float x=fabsf(p.x)-.46f-.10f*p.y-.42f*mx(0,p.y-1.55f)*mx(0,p.y-1.55f);float c=chest(p);'
add('strap', 'chest', 'cream', (0, 1.2, 0, 2.2), STR + 'return smax(cmax(c-.20f,fabsf(x)-.135f,.03f),-(c-.05f),.01f);', STR + 'if(c>.1f)SEAM(s,fabsf(x)-.085f,1.2f);')
add('strap2', 'chest', 'cream', (0, .9, 0, 1.8), 'float c=chest(p);return smax(cmax(c-.17f,fabsf(p.y-.42f+.0f*p.z)-.12f,.03f),-(c-.02f),.01f);', 'SEAM(s,fabsf(p.y-.42f)-.075f,1.2f);')
add('buckle', 'chest', 'chrome', (0, 1.2, .8, 1.2), 'float x=fabsf(p.x)-.46f-.10f*p.y-.42f*mx(0,p.y-1.55f)*mx(0,p.y-1.55f);float c=chest(p);float k=cmax(c-.29f,mx(fabsf(x)-.21f,fabsf(p.y-.98f)-.17f),.05f);k=mx(k,-mx(fabsf(x)-.12f,fabsf(p.y-.98f)-.075f));return mx(mx(k,-(c-.12f)),-p.z);')
add('latch', 'chest', 'copper', (0, .45, .8, .7), 'V3 q=sub(p,v3(0,.42f,.86f));float o=mx(oct2(q.x,q.y)-.25f,0);return cmax(oct2(q.x,q.y)-.25f,fabsf(q.z)-.12f,.05f);', 'SEAM(s,oct2(p.x,p.y-.42f)-.14f,1.6f);')
add('belt', 'pelvis', 'suit2', (0, .5, 0, 1.4), 'float c=pelvis(p);return smax(cmax(c-.12f,fabsf(p.y-.42f-.05f*p.z)-.19f,.04f),-(c+.02f),.01f);', 'SEAM(s,fabsf(p.y-.42f-.05f*p.z)-.13f,1.3f);')
add('beltb', 'pelvis', 'copper', (0, .45, .7, .7), 'V3 q=sub(p,v3(0,.45f,.76f));float a=plate(mx(fabsf(q.x)-.30f,fabsf(q.y)-.24f)+0*q.z,q.z,.10f,.05f);a=mx(a,-mx(fabsf(q.x)-.17f,fabsf(q.y)-.11f));return mn(a,box(q,v3(.04f,0,.03f),v3(.04f,.2f,.06f),.02f));')
add('pouch', 'pelvis', 'suit2', (.95, .1, -.1, .8), 'V3 q=rY(sub(p,v3(.98f,.10f,-.12f)),.12f);return mn(cbox(q,v3(0,-.04f,0),v3(.17f,.34f,.32f),.07f),cbox(q,v3(.03f,.20f,0),v3(.19f,.16f,.35f),.05f));', 'V3 q=rY(sub(p,v3(.98f,.10f,-.12f)),.12f);INKL(s,q.y-.04f+.10f*(1-fabsf(q.z)*3),2.0f);if(len2(q.y-.02f,q.z)<.06f)s->mat=M_chrome;')
# the key to the front door he no longer has
add('key', 'key', 'chrome', (0, -.55, 0, .9), 'float d=smax(fabsf(len2(p.x*0+p.z,p.y+.22f)-.17f)-.055f,fabsf(p.x)-.05f,.03f);d=mn(d,cap(p,v3(0,-.40f,0),v3(0,-1.05f,0),.05f,.05f));d=mn(d,box(p,v3(0,-.98f,.10f),v3(.04f,.055f,.12f),.01f));return mn(d,box(p,v3(0,-.80f,.08f),v3(.04f,.05f,.09f),.01f));')
# ---- limbs, both sides ----
for s, k in ((1, 'n'), (-1, 'f')):
    m = S_(s)
    add('uarm_'+k, 'uarm_'+k, 'suit', (0, -1, 0, 1.7), m+'return loft(p,UA,6,.1f)+folds(p,FUA,4,0);',
        m+'float l;folds(p,FUA,4,&l);if(l<0)s->ink=1;' + ('for(int i=0;i<9;i++){float y=p.y+.78f+i*.128f+.45f*(p.z);if(fabsf(y)<.040f&&p.x>.05f&&fabsf(p.z)<.22f){s->mat=M_cream;s->ink=0;}}' if s > 0 else ''), 'arm_'+k)
    add('farm_'+k, 'farm_'+k, 'suit', (0, -1, 0, 1.6), m+'return loft(p,FA,5,.1f)+folds(p,FFA,4,0);', m+'float l;folds(p,FFA,4,&l);if(l<0)s->ink=1;', 'arm_'+k)
    CUF = 'float a=atan2f(p.x,p.z);float d=loft(p,GC,4,.02f);float t=p.y+1.06f+.10f*cosf(a*2);'
    add('cuff_'+k, 'farm_'+k, 'cream', (0, -1.6, 0, 1.0), m+CUF+'return mx(cmax(d,t,.03f),-(d+.07f)*step(p.y+1.5f));'.replace('step(p.y+1.5f)', '(p.y>-1.6f?1:-1)'), m+CUF+'if(t>-.13f)s->mat=M_plate;SEAM(s,p.y+1.88f,1.6f);SEAM(s,p.x,1.3f);')
    PAD = 'V3 q=rX(rZ(sub(p,v3(.10f,.10f,0)),.36f),-.05f);float o=ell(q,v3(.06f,-.22f,0),v3(.70f,.52f,.62f));'
    add('pad2_'+k, 'pad_'+k, 'plate', (.1, 0, 0, 1.2), m+PAD+'return smax(cmax(o-.015f,mx(-(q.y+.30f-.10f*q.x-.06f*fabsf(q.z)),q.y-.10f),.03f),-(o+.08f),.02f);', '')
    add('pad_'+k, 'pad_'+k, 'plate', (.1, .1, 0, 1.3), m+PAD+'float e=cmax(o-.10f,-(q.y+.0f-.10f*q.x-.10f*fabsf(q.z)),.05f);return smax(mx(e,-(q.x+.52f)),-(o+.02f),.02f);', m+PAD+'SEAM(s,q.y-.10f*q.x-.10f*fabsf(q.z)-.10f,1.5f);SEAM(s,(fabsf(q.z)-.13f)*(q.y>.05f?1:9),1.3f);')
    add('thigh_'+k, 'thigh_'+k, 'suit', (0, -1.3, 0, 2.1), m+'return loft(p,TH,6,.1f)+folds(p,FTH,7,0);', m+'float l;folds(p,FTH,7,&l);if(l<0)s->ink=1;if(p.x>0)SEAM(s,p.z+.05f*p.y,1.4f);', 'suit')
    add('pocket_'+k, 'thigh_'+k, 'suit', (.4, -1.35, 0, 1.0), m+'static const float K[]={-.30f,.36f, .30f,.36f, .30f,-.24f, .20f,-.36f, -.20f,-.36f, -.30f,-.24f};float t=loft(p,TH,6,.1f);float d=poly(p.z-.05f,p.y+1.32f,K,6);return mx(mx(cmax(t-.085f,d,.03f),-(t+.02f)),-p.x+.1f);', m+'float w=p.y+1.32f-.14f+.10f*fabsf(p.z-.05f);INKL(s,w,1.8f);SEAM(s,p.y+1.62f,1.2f);', 'pocket_'+k)
    add('shin_'+k, 'shin_'+k, 'suit', (0, -1, 0, 1.8), m+'return loft(p,SH,6,.1f)+folds(p,FSH,3,0);', m+'float l;folds(p,FSH,3,&l);if(l<0)s->ink=1;', 'leg_'+k)
    KN = 'static const float K[]={0,-.50f, .22f,-.34f, .34f,.06f, .24f,.36f, 0,.46f};float q=poly(fabsf(p.x),p.y,K,5);float r=ell(p,v3(0,-.02f,-.02f),v3(.50f,.62f,.52f))+.05f*fabsf(p.x);'
    add('knee_'+k, 'knee_'+k, 'plate', (0, 0, .4, .9), m+KN+'return mx(mx(cmax(r-.10f,q,.06f),-(r+.0f)),-p.z);', m+KN+'SEAM(s,p.y+.02f-.3f*fabsf(p.x),1.5f);', )
    BTP = 'float a=atan2f(p.x,p.z);float top=p.y+.92f-.22f*cosf(a)-.05f*cosf(2*a);float d=loft(p,BT,5,.05f);'
    add('boot_'+k, 'shin_'+k, 'suit2', (0, -1.8, 0, 1.6), m+BTP+'return mx(mx(d,top),-(p.y+2.70f));', m+BTP+'SEAM(s,p.x*(p.z<0?1:9),1.5f);if(p.y<-2.2f){float w=fabsf(p.y+2.42f+.08f*p.z)-.075f;if(w<0)s->mat=M_cream;}', 'boot_'+k)
    add('bcuff_'+k, 'shin_'+k, 'cream', (0, -.9, 0, 1.2), m+BTP+'return mx(cmax(d-.09f,fabsf(top+.10f)-.15f,.04f),-(d+.02f));', m+BTP+'SEAM(s,top+.12f,1.4f);')
    add('foot_'+k, 'foot_'+k, 'suit2', (0, -.4, .5, 1.6), m+'return mx(foot(p),-(p.y+.82f));', m+'INKL(s,(p.z-.52f-.35f*p.y)*(p.y>-.8f?1:9),1.8f);if(p.x>0)SEAM(s,p.y+.55f+.25f*p.z,1.3f);', 'boot_'+k)
    add('toe_'+k, 'foot_'+k, 'copper', (0, -.6, 1.2, .8), m+'float f=foot(p);return mx(mx(cmax(f-.055f,-(p.z-.98f-.5f*p.y*0+.25f*p.x*p.x),.04f),-(f+.03f)),-(p.y+.82f));')
    add('sole_'+k, 'foot_'+k, 'iron', (0, -.9, .5, 1.5), m+'float d=poly(p.x,p.z,SOLE,13);float lo=p.z<-.02f?-1.04f:-.98f;float a=cmax(d-.02f,mx(p.y+.78f,-(p.y-lo)),.04f);return mx(a,-(len2(p.y+1.10f,p.z-.16f)-.20f));', m+'')

# ---- hands: palm + 5 fingers of 3 bones ----
FL = [(.36, .27, .22), (.40, .30, .23), (.37, .28, .22), (.29, .22, .19)]; FR = [.118, .122, .116, .102]; FX = [.27, .09, -.09, -.265]; TL = (.36, .32, .26)
for s, k in ((1, 'n'), (-1, 'f')):
    m = S_(s)
    add('palm_'+k, 'hand_'+k, 'cream', (0, -.4, 0, .9), m+'float d=cbox(v3(p.x+.02f*p.y,p.y,p.z),v3(0,-.42f,0),v3(.37f-.06f*mx(0,.2f+p.y),.34f,.15f),.08f);d=smin(d,cap(p,v3(0,.12f,0),v3(0,-.2f,0),.22f,.24f),.15f);return smin(d,ell(p,v3(.24f,-.30f,.10f),v3(.17f,.28f,.15f)),.1f);',
        m+'if(p.z<0)for(int i=-1;i<2;i++)SEAM(s,(p.x-i*.17f)*(p.y<-.40f&&p.y>-.66f?1:9),1.3f);', 'hand_'+k)
    for i in range(4):
        for j in range(3):
            r0 = FR[i]*(1 - .07*j); r1 = FR[i]*(1 - .07*(j+1)); L = FL[i][j]
            add(f'f{i}{j}_{k}', f'f{i}{j}_{k}', 'cream', (0, -L/2, 0, L/2 + .2), f'float d=cap(p,v3(0,0,0),v3(0,{-L}f,0),{r0:.4f}f,{r1:.4f}f);d=smax(d,fabsf(p.x)-{r0*.90:.4f}f,.03f);return smax(d,-p.z-{r0*.88:.4f}f,.03f);', 'SEAM(s,p.y*(p.z<0?1:9)+.0f,1.2f);' if j else '', f'f{i}_{k}')
    for j in range(3):
        r0 = .150 - .014*j; L = TL[j]; add(f't{j}_{k}', f't{j}_{k}', 'cream', (0, -L/2, 0, L/2 + .22), f'float d=cap(p,v3(0,0,0),v3(0,{-L}f,0),{r0:.4f}f,{r0-.014:.4f}f);return smax(d,fabsf(p.z)-{r0*.86:.4f}f,.03f);', '', f't_{k}')

# ---- head ----
FACE = r'''
if(p.z<.2f||p.y<1.9f){}
float x=fabsf(p.x);V3 e=EY(v3(x,p.y,p.z));
if(p.z>.4f){
 float w=2.6f*PX*.5f, w2=1.9f*PX*.5f;
 if(stroke(p.x,p.y,-.29f,.265f,.26f,.30f,.045f)<4.2f*PX*.5f)s->ink=1;                 /* mouth: short, one corner down */
 if(stroke(p.x,p.y,-.28f,.275f,-.40f,.13f,-.02f)<3.4f*PX*.5f)s->ink=1;if(stroke(p.x,p.y,.25f,.30f,.36f,.22f,.015f)<2.6f*PX*.5f)s->ink=1;
 if(stroke(p.x,p.y,-.11f,.115f,.12f,.125f,-.02f)<w2)s->ink=mx(s->ink,.5f);
 if(stroke(x,p.y,.20f,.66f,.46f,.22f,.05f)<w)s->ink=1;                                   /* nose to mouth */
 if(stroke(x,p.y,.40f,.70f,.98f,.62f,-.10f)<w2)s->ink=mx(s->ink,.5f);                    /* bag under the eye */
 if(stroke(x,p.y,.60f,.42f,.86f,.56f,-.05f)<w2)s->ink=mx(s->ink,.5f);
 if(stroke(x,p.y,.085f,1.42f,.13f,1.74f,.02f)<w)s->ink=1;                                /* frown */
 if(stroke(x,p.y,.27f,1.56f,.37f,1.84f,.02f)<w2)s->ink=1;
 if(stroke(x,p.y,.05f,1.98f,.42f,2.10f,-.05f)<w2)s->ink=mx(s->ink,.5f);
 if(len2((x-.085f)*1.0f+.5f*(p.y-.66f),(p.y-.66f)*2.0f)<.055f&&p.z>1.3f)s->ink=1;        /* nostrils */
}
if(stroke(e.x,e.y,.76f,.06f,1.12f,.20f,-.02f)<2.2f*PX*.5f&&e.z>-1.1f)s->ink=mx(s->ink,1);  /* crow's feet */
if(stroke(e.x,e.y,.76f,-.10f,1.06f,-.10f,.02f)<1.8f*PX*.5f&&e.z>-1.1f)s->ink=mx(s->ink,.5f);
/* darker jade: a long blade along each crest that opens to the back, three short dashes behind the eye */
{float t=-p.z,yc=p.y-(1.62f+.44f*(t+1.2f));float w=ss(-1.3f,1.2f,t);float dx=fabsf(x-.66f);if(p.y>2.2f&&t>-.72f&&dx<.05f+.30f*w&&yc>.55f-.35f*w)s->mat=M_skin2;if(t>2.25f+.5f*dx)s->mat=M_skin2;
 for(int i=0;i<3;i++){float y=p.y-(1.95f+.30f*i)-.35f*(t-.2f),u=(t-.25f-.16f*i)/.42f;if(x>.6f&&fabsf(u)<1&&fabsf(y)<.062f*(1-u*u))s->mat=M_skin2;}}
'''
add('head', 'head', 'skin', (0, 1.6, -.4, 3.4), 'return skull(p);', FACE, 'head', .7)
EYE = r'''V3 e=EY(v3(fabsf(p.x),p.y,p.z));float sg=p.x>0?1:-1;float lx=U[3]*sg,ly=U[4];float x=e.x-lx,y=e.y-ly;float r=len2(x,y);
s->mat=r>.36f?M_eye_r:r>.20f&&r<.27f?M_eye_p:M_eye;float h=.36f,t=cl(fabsf(y)/h,0,1);if(fabsf(x+.10f*y*0)<.075f*(1-t*t))s->mat=M_pupil;
if(y>.19f-.1f*x)s->mat=s->mat==M_pupil?M_pupil:M_eye_r;V3 c=v3(sg>0?-.13f:.13f,.10f,0);if(len2((x-c.x)*1.2f,y-c.y)<.062f)s->mat=M_white;'''
add('eye', 'head', 'eye', (0, 1.16, 1.0, 1.6), 'return eyeb(p);', EYE)
add('lids', 'head', 'skin2', (0, 1.16, 1.0, 1.7), 'return lids(p);', '')

# ---- jetpack: one clean cylinder in painted hull plate, its glass on our side, the star shard behind the glass ----
add('tank', 'pack', 'copper', (0, -.1, 0, 3.0), 'return cmax(len2(p.x,p.z)-.88f,fabsf(p.y+.06f)-2.02f,.24f);', 's->nosh=1;if(p.y>1.50f||p.y<-1.62f)s->mat=M_graph;if(fabsf(p.y-1.44f)<.045f)s->mat=M_fuel;INKL(s,p.y-1.50f,1.8f);INKL(s,p.y-1.385f,1.8f);INKL(s,p.y+1.62f,1.8f);float a=atan2f(p.z,p.x);SEAM(s,(a+1.75f)*(p.y<1.36f&&p.y>-1.6f?1:9),1.5f);SEAM(s,(a-1.05f)*(p.y<1.36f&&p.y>-1.6f?1:9),1.5f);SEAM(s,(p.y+.62f)*(a<-1.75f||a>1.05f?1:9),1.4f);', 'pack')
add('band', 'pack', 'graph', (0, .9, 0, 1.6), 'return cmax(fabsf(len2(p.x,p.z)-.93f)-.06f,fabsf(p.y-.93f)-.11f,.03f);', '', 'pack2')
add('cap', 'pack', 'pearl', (0, 2.1, 0, .8), 'return cylY(p,v3(0,2.02f,0),.40f,.12f,.05f);', 'SEAM(s,len2(p.x,p.z)-.24f,1.4f);', '')
GA = 'V3 q=rY(p,-.80f);q.x-=1.22f;'
add('gauge', 'pack', 'glass', (.7, 0, -1.1, 1.8), GA+'return cmax(len2(q.x,q.z)-.29f,fabsf(q.y)-1.05f,.05f);', GA+r"""float t=atan2f(q.x,q.z)-U[20];t=(t-2*PI*floorf(t/(2*PI)+.5f))*.29f;float y=-1.05f+2.05f*U[0];float w=.018f*sinf(t*20);if(q.y<y+w)s->mat=q.y>y-.075f+w?M_fuel_p:(t<-.20f?M_fuel_d:M_fuel);else if(t<-.21f)s->mat=M_glass_d;
if(t<-.10f)for(int i=0;i<6;i++)if(fabsf(q.y-.86f+.34f*i)<.018f)s->ink=1;if(t>.17f&&t<.225f&&q.y>-.05f&&q.y<.92f)s->mat=M_white;
{float X=fabsf(t),Y=fabsf(q.y+.52f);float h=mx(X-.15f,(Y*.5f+X-.21f)*.9f);if(h<.05f){s->mat=M_fuel_d;s->ink=0;}if(h<0)s->mat=t>0?M_fuel_p:M_fuel;if(h<-.05f)s->mat=M_white;}""")
add('gframe', 'pack', 'graph', (.7, 0, -1.0, 2.0), GA+'float d=mn(cbox(q,v3(-.06f,-1.14f,0),v3(.36f,.15f,.36f),.09f),cbox(q,v3(-.06f,1.14f,0),v3(.36f,.15f,.36f),.09f));return mn(d,cbox(q,v3(-.26f,0,0),v3(.16f,1.2f,.40f),.08f));', GA+'if(fabsf(fabsf(q.y)-1.14f)<.035f&&q.x>.1f)s->mat=M_pearl;')
for s, k in ((1, 'n'), (-1, 'f')):
    add('noz_'+k, 'noz_'+k, 'chrome', (0, -.3, 0, 1.0), 'float r=.24f+.16f*ss(.1f,-.75f,p.y);float d=cmax(len2(p.x,p.z)-r,fabsf(p.y+.30f)-.42f,.03f);return mx(d,-mx(len2(p.x,p.z)-r+.07f,p.y+.35f));', 'if(len2(p.x,p.z)<.24f+.16f*ss(.1f,-.75f,p.y)-.045f&&p.y<-.2f)s->mat=M_glass_d;INKL(s,p.y+.18f,1.6f);')
    add('nneck_'+k, 'noz_'+k, 'graph', (0, .3, 0, .8), 'return cylY(p,v3(0,.26f,0),.27f,.22f,.06f);', '')
# ---- the listening dish on its arm ----
add('dish', 'dish', 'pearl', (.3, .2, 0, 2.3), 'return dish(p);', r"""V3 q=DQ(p);float r=drad(q),z=q.z-dsur(r),o=poly(q.x,q.y,DOUT,ND),c=dcut(q);
if(z<-.03f||c<0)s->mat=M_graph;INKL(s,o+.12f,1.5f);if(o<-.12f){INKL(s,c,1.8f);INKL(s,r-.60f,1.3f);if(c>0){if(fabsf(r-.665f)<.026f)s->mat=M_fuel;if(r<.6f)s->bias=-.12f;}}""", lip=.6)
add('recv_arm', 'dish', 'graph', (0, -.4, .4, 1.2), 'float d=cap(p,v3(-.10f,-1.04f,.02f),v3(-.20f,-.62f,.60f),.065f,.055f);return mn(d,cap(p,v3(-.20f,-.62f,.60f),v3(.16f,.14f,.74f),.055f,.045f));', '')
add('recv', 'dish', 'graph', (.2, .12, .75, .5), 'V3 q=sub(p,v3(.20f,.22f,.74f));return cmax(oct2(q.x,q.y)-.125f-.10f*q.z,fabsf(q.z)-.17f,.04f);', 'if(p.z<.66f)s->mat=M_fuel_p;SEAM(s,p.z-.80f,1.4f);')
add('dishmount', 'dish', 'graph', (.1, -.1, -.6, .8), 'return mn(cylZ(p,v3(.12f,-.05f,-.56f),.26f,.12f,.05f),sph(p,v3(.12f,-.05f,-.72f),.17f));', '')
add('disharm', 'pack', 'graph', (1.2, 1.2, -.2, 1.5), 'float d=cap(p,v3(.55f,.93f,-.25f),v3(U[5],U[6],U[7]),.12f,.085f);return d;', '')

# ---- the blaster ----
GS = 'float z=p.z,y=p.y,x=p.x;'
add('g_body', 'gun', 'copper', (0, .1, .1, 2.0), GS+'float t=.36f-.10f*ss(-.6f,-1.6f,z);return cmax(poly(z,y,RCV,11),fabsf(x)-t,.16f);', GS+'if(fabsf(x)>.2f){SEAM(s,(z-1.12f+.25f*y),1.6f);SEAM(s,(z+.95f+.2f*y),1.6f);}', 'gun')
add('g_side', 'gun', 'chrome', (0, .1, .1, 1.3), GS+'static const float A[]={-.72f,.02f, -.55f,.34f, .85f,.36f, 1.0f,.16f, .72f,-.20f, -.40f,-.20f};float d=poly(z,y,A,6);return cmax(d,fabsf(x)-.42f,.05f);', GS+'SEAM(s,poly(z,y,(const float[]){-.72f,.02f, -.55f,.34f, .85f,.36f, 1.0f,.16f, .72f,-.20f, -.40f,-.20f},6)+.07f,1.3f);', 'gun1')
add('g_glass', 'gun', 'fuel', (0, .1, .2, .9), GS+'V3 q=p;q.x=fabsf(q.x);return smax(ell(q,v3(.38f,.08f,.22f),v3(.13f,.155f,.42f)),0*x-1,.01f);', GS+'float v=U[0];if(z>-.20f+.84f*v)s->mat=M_glass_d;if(y>.12f&&y<.17f&&fabsf(z-.2f)<.24f)s->mat=M_white;if(y<.0f&&s->mat==M_fuel)s->mat=M_fuel_d;', 'gun2')
add('g_top', 'gun', 'chrome', (0, .7, .7, 1.8), GS+'float d=plate(poly(z,y,SGT,5),x,.17f,.05f);d=mx(d,-mx(mx(fabsf(z-.55f)-.42f,.68f-y),-9));return d;', '', 'gun1')
add('g_barrel', 'gun', 'chrome', (0, .1, 2.7, 1.6), GS+'float r=.40f-.09f*ss(1.6f,3.4f,z);float o=oct2(x,y-.12f)-r;float d=cmax(o,fabsf(z-2.65f)-1.05f,.04f);float f=mx(mx(fabsf(y-.12f)-.055f,fabsf(z-2.55f)-.62f),r-.07f-fabsf(x));return mx(d,-f);', GS+'if(fabsf(y-.12f)<.05f&&fabsf(z-2.55f)<.6f)s->mat=M_glass_d;', 'gun3')
add('g_tube', 'gun', 'copper', (0, -.35, 2.4, 1.6), GS+'float d=cap(p,v3(0,-.18f,1.2f),v3(0,-.44f,1.7f),.17f,.17f);d=smin(d,cap(p,v3(0,-.44f,1.7f),v3(0,-.44f,3.2f),.17f,.17f),.05f);d=smin(d,cap(p,v3(0,-.44f,3.2f),v3(0,-.16f,3.75f),.17f,.15f),.05f);return d;', '', 'gun4')
add('g_fore', 'gun', 'suit2', (0, -.45, 2.4, .9), GS+'return cmax(oct2(x,y+.44f)-.245f,fabsf(z-2.42f)-.52f,.07f);', GS+'for(int i=-2;i<3;i++)SEAM(s,z-2.42f-i*.18f+.35f*y,1.4f);', 'gun5')
add('g_ju', 'gun', 'chrome', (0, .2, 4.5, 1.3), GS+'float t=.30f-.17f*ss(4.0f,5.4f,z);return cmax(poly(z,y+.0f,JU,8),fabsf(x)-t,.07f);', GS+'if(z>4.98f-.6f*(y-.1f))s->mat=M_iron;', 'gun6')
add('g_jl', 'gun', 'chrome', (0, -.2, 4.2, 1.2), GS+'float t=.27f-.14f*ss(3.9f,5.0f,z);return cmax(poly(z,y,JL,6),fabsf(x)-t,.06f);', '', 'gun7')
add('g_tongue', 'gun', 'fuel_p', (0, 0, 4.3, .9), GS+'return ell(p,v3(0,.02f,4.25f),v3(.13f,.10f,.62f));', GS+'if(y<.0f)s->mat=M_fuel;', 'gun8')
add('g_neck', 'gun', 'copper', (0, .0, 3.6, .7), GS+'return cmax(oct2(x,y-.03f)-.40f,fabsf(z-3.52f)-.16f,.06f);', '', 'gun9')
add('g_grip', 'gun', 'suit2', (0, -.8, -.2, 1.2), GS+'return cmax(poly(z,y,GRP,8),fabsf(x)-.19f,.08f);', GS+'if(fabsf(x)>.1f){for(int i=0;i<4;i++)SEAM(s,(y+.55f+.17f*i+.3f*z),1.3f);}if(y<-1.36f+.25f*(z+.4f)*0-.0f)s->mat=M_copper;', 'gun10')
add('g_guard', 'gun', 'chrome', (0, -.6, .4, .9), GS+'float d=poly(z,y,(const float[]){.10f,-.36f, 1.02f,-.36f, .92f,-.72f, .62f,-.92f, .10f,-.92f, -.02f,-.70f},6);return cmax(fabsf(d+.04f)-.045f,fabsf(x)-.07f,.02f);', '', 'gun11')
add('g_trig', 'gun', 'red', (0, -.55, .35, .5), GS+'return box(rX(sub(p,v3(0,-.58f,.36f)),.25f),v3(0,0,0),v3(.06f,.20f,.055f),.03f);', '', 'gun12')
add('g_lever', 'gun', 'red', (.3, .6, -.9, .8), GS+'float d=cap(p,v3(.30f,.40f,-.80f),v3(.44f,.80f,-1.10f),.055f,.05f);return mn(d,sph(p,v3(.45f,.86f,-1.14f),.12f));', '', 'gun13')
add('g_tail', 'gun', 'chrome', (0, .1, -1.8, .7), GS+'float d=cylZ(p,v3(0,.14f,-1.66f),.24f,.17f,.05f);return mn(d,cylZ(p,v3(0,.14f,-1.92f),.18f,.14f,.04f));', '', 'gun14')
add('hose', 'world', 'copper', (0, 7, 0, 8.5), 'return hose(p,0)-.15f;', 'float t=0;hose(p,&t);float k=t*26;k-=floorf(k);if(fabsf(k-.5f)<.10f)s->ink=1;', lip=.9)

# ==================== skeleton and poses ====================
def pose(root=(0, 0, 0), tilt=0, yaw=-42, lean=(0, 0, 0), hips=(0, 6.42, 0), pel=(0, 0, 0), waist=(0, 0, 0), chest=(0, 0, 0), head=(0, 0, 0), gun=None, gun_at='chest', hand_n=None, hand_f=None, elb_n=(.5, -.6, -1), elb_f=(-.6, -.6, -1),
         foot_n=((.75, 1.02, -.3), (0, 12, 0)), foot_f=((-.75, 1.02, .5), (0, -12, 0)), knee_n=(.25, 0, 1), knee_f=(-.25, 0, 1), curl_n='trigger', curl_f='hold', dish_k=.94, dish_turn=(6, 34, -16), dish_at=(1.95, 2.0, -.45), jet=(14, 0), pack=(-6, 0, 0), key=8, lift=(0, 0), dish_free=None):
    """Angles in degrees. gun = (position, turn) in the chest frame (gun_at='chest') or root frame. hand_x: None = holds the gun, or (wrist position in the root frame, 3x3 or frame args)."""
    B = {}; Q = rot(z=tilt) @ rot(y=yaw) @ rot(*lean); o = np.array(root, float); W = lambda p: o + Q @ np.array(p, float)
    B['world'] = (np.zeros(3), np.eye(3), 1); B['root'] = (o, Q, 1); v = lambda *a: np.array(a, float)
    Rp = Q @ rot(*pel); op = W(hips); B['pelvis'] = (op, Rp, 1)
    Rw = Rp @ rot(*[a*.5 for a in waist]); ow = op + Rp @ v(0, .62, 0); B['waist'] = (ow, Rw, 1)
    Rc = Rp @ rot(*waist) @ rot(*chest); oc = ow + Rw @ v(0, .55, 0); B['chest'] = (oc, Rc, 1)
    on = oc + Rc @ v(0, 2.52, .0); Rh = Q @ rot(*head); oh = on + (Rc @ v(0, .42, .10) + Rh @ v(0, .28, -.05)); B['head'] = (oh - Rh @ v(0, .28, -.02), Rh, 1); B['neck'] = (on, frame(oh - on, Rh @ v(0, 0, 1)), 1)
    B['pack'] = (oc + Rc @ v(0, 1.05, -1.66), Rc @ rot(*pack), 1); bp = B['pack']; at = lambda b, p: B[b][0] + B[b][1] @ v(*p)*B[b][2]
    B['dish'] = (at('pack', dish_at), bp[1] @ rot(*dish_turn), dish_k)
    if dish_free: B['dish'] = (W(dish_free[0]), Q @ rot(*dish_free[1]), dish_k)
    for s, k in ((1, 'n'), (-1, 'f')): B['noz_'+k] = (at('pack', (s*.40, -2.42, .02)), bp[1] @ rot(jet[0], 0, s*7), 1)
    if gun:
        gp, gr = gun; b = B[gun_at]; B['gun'] = (b[0] + b[1] @ v(*gp), b[1] @ rot(*gr), 1)
    fin = {'pistol': ([(24, 34, 30), (74, 70, 46), (76, 72, 46), (78, 72, 46)], [8, 0, 0, -2], ((20, 40), 20, 20)), 'trigger': ([(24, 34, 30), (74, 70, 46), (76, 72, 46), (78, 72, 46)], [8, 0, 0, -2], ((20, 40), 20, 20)), 'hold': ([(46, 62, 40), (50, 64, 42), (54, 64, 42), (58, 62, 42)], [4, 1, -1, -5], ((22, 58), 30, 28)),
           'fist': ([(82, 88, 50)]*4, [3, 1, -1, -3], ((48, 30), 44, 30)), 'open': ([(12, 16, 12), (6, 12, 10), (10, 14, 12), (18, 20, 16)], [12, 3, -6, -16], ((14, 62), 12, 10)), 'point': ([(6, 8, 6), (70, 80, 50), (78, 84, 50), (80, 84, 50)], [3, 1, -1, -3], ((50, 34), 40, 30)), 'relax': ([(24, 32, 22), (32, 40, 26), (40, 44, 30), (48, 48, 32)], [6, 2, -3, -8], ((24, 46), 20, 18))}
    for s, k, hand, el, cu in ((1, 'n', hand_n, elb_n, curl_n), (-1, 'f', hand_f, elb_f, curl_f)):
        sh = oc + Rc @ v(s*(1.34 + lift[0]), 1.90 + lift[1], -.02)
        if hand is None:
            g = B['gun']
            if cu in ('trigger', 'pistol'): wl, yv, zv = (s*.43, -.50, -.66), (0, .30, -.95), (-s, 0, 0)
            else: wl, yv, zv = (-.62 if s < 0 else .62, -.92, 2.36), (-1 if s < 0 else 1, .16, -.05), (0, 1, 0)
            w = g[0] + g[1] @ v(*wl); Rhd = frame(g[1] @ v(*yv), g[1] @ v(*zv))
        elif hand == 'dish': e = B['dish']; w = e[0] + e[1] @ v(.12, -.05, -.62)*e[2] + e[1] @ v(.30, -.35, -.62); Rhd = frame(e[1] @ v(.25, -.55, -.75), e[1] @ v(-1, -.1, -.1))
        else: w = W(hand[0]); Rhd = Q @ frame(*hand[1])
        el_, w, hv = ik(sh, w, 2.30, 2.15, Q @ v(*el)); B['uarm_'+k] = (sh, frame(sh - el_, -hv), 1); B['farm_'+k] = (el_, frame(el_ - w, -hv), 1); B['hand_'+k] = (w, Rhd, 1.12)
        B['pad_'+k] = (sh + Rc @ v(s*.02, .10, 0), Rc @ rot(z=s*4) if True else None, 1)
        cs, sp, th = fin[cu]
        for i in range(4):
            q = v(s*FX[i], -.74 + (.03 if i in (0, 3) else 0), .0); R = rot(z=s*sp[i]); pos = w + Rhd @ q*1.12
            for j in range(3):
                R = R @ rot(x=-cs[i][j]); B[f'f{i}{j}_{k}'] = (pos, Rhd @ R, 1.12); pos = pos + Rhd @ R @ v(0, -FL[i][j], 0)*1.12
        R = rot(z=s*th[0][1]) @ rot(x=-th[0][0]); pos = w + Rhd @ v(s*.27, -.20, .07)*1.12
        for j in range(3):
            if j: R = R @ rot(x=-th[j]*.5) @ rot(z=-s*th[j])
            B[f't{j}_{k}'] = (pos, Rhd @ R, 1.12); pos = pos + Rhd @ R @ v(0, -TL[j], 0)*1.12
    for s, k, ft, kh in ((1, 'n', foot_n, knee_n), (-1, 'f', foot_f, knee_f)):
        hj = op + Rp @ v(s*.50, -.12, 0); kn, an, kv = ik(hj, W(ft[0]), 2.85, 2.45, Q @ v(*kh)); B['thigh_'+k] = (hj, frame(hj - kn, kv), 1); B['shin_'+k] = (kn, frame(kn - an, kv), 1); B['foot_'+k] = (an, Q @ rot(*ft[1]), 1)
        B['knee_'+k] = (kn, frame(unit(hj - kn) + unit(kn - an), kv), 1)
    B['key'] = (at('pelvis', (.74, .28, .72)), np.eye(3) if False else rot(y=yaw) @ rot(key, 24, 6), 1.1)
    a = np.linalg.inv(bp[1]) @ (at('dish', (.12, -.05, -.72)) - bp[0]); U = np.zeros(64); U[5:8] = a
    if gun:
        g0 = at('gun', (0, .14, -2.0)); g1 = at('gun', (.9, .0, -3.3)) - v(0, 2.4, 0); p1 = at('pack', (.62, -1.75, -.1)); p0 = at('pack', (2.6, -3.7, -.9)); U[8:20] = np.concatenate([g0, g1, p0, p1])
    return B, U
def look(level=.72, up=1.0, low=1.0, x=0.0, y=-.01): return {0: level, 1: up, 2: low, 3: x, 4: y}
BODY = tuple({p['name'] for p in P if p['bone'] not in ('pack', 'gun', 'world', 'noz_n', 'noz_f')})
DISH = tuple(p['name'] for p in P if p['bone'] == 'dish')
HIDES = dict(big=('disharm',), gear=BODY + ('disharm',))
MODEL = None
def shot(B, U, face, W, H, center, eye_d=46, eye_y=6, focal=57, target=(0, 7, 0), hide=(), ss=3, lw=1.0, shadows=True, mats=MATS):
    """focal here = pixels per unit at the target."""
    global MODEL
    MODEL = MODEL or Model(P, CONST); U = U.copy()
    for k, v in face.items(): U[k] = v
    if 'gun' not in B: hide = tuple(hide) + ('g_', 'hose'); B = {**B, 'gun': (np.zeros(3), np.eye(3), 1)}
    t = np.array(target, float); e = t + np.array([0, eye_y, eye_d]); d = np.linalg.norm(e - t)
    o, R, s = B['pack']; g = R.T @ (e - (o + R @ np.array([.85, 0, -.875])*s)); U[20] = math.atan2(math.cos(.8)*g[0] - math.sin(.8)*g[2], math.sin(.8)*g[0] + math.cos(.8)*g[2])     # the crystal in the glass is seen from every side
    return MODEL.render(W, H, e, t, focal*d, B, mats, U, hide, ss, lw, center=center, shadows=shadows)
LIGHT = {**MATS, 'pearl': dict(type=.5, lit='#dcfff2', sh='#93f3d3', deep='#4fe0b8', hi='#ffffff', line='#12b391', th=.10, hith=.95), 'graph': dict(type=.5, lit='#4fe3bb', sh='#19c79b', deep='#0f9f80', hi='#e4fff6', line='#0a8f82', th=.14, hith=.955)}
INKL = (10, 122, 110)
def save(a, name, bg=(207, 231, 234)):
    from PIL import Image
    im = Image.fromarray(a); 
    if bg: b = Image.new('RGBA', im.size, bg + (255,)); b.alpha_composite(im); im = b
    im.save(name); return im
POSES = dict(
    turn=lambda y=-42: pose(yaw=y, gun=((.35, .2, 1.05), (8, -18, 0))),
    hover=lambda: pose(root=(0, 0, 0), tilt=13, yaw=-43, lean=(-6, 0, -4), waist=(14, 8, 2), chest=(6, -12, 4), head=(18, 6, -9), gun=((.78, 7.75, 1.95), (6, -2, -2)), gun_at='root', foot_f=((-.85, 4.0, 1.6), (34, -14, 0)), foot_n=((1.0, 1.55, -1.75), (74, 10, 0)), jet=(22, 0), elb_n=(.35, -1, -.55), elb_f=(-1, -.7, -.3)),
    officer=lambda: pose(yaw=-34, hips=(.18, 6.35, 0), pel=(0, 8, 5), waist=(-4, -6, -6), chest=(-4, -6, -3), head=(8, 4, -5), gun=((.95, 8.6, .75), (-62, 14, -14)), gun_at='root', curl_f='fist', hand_f=((-1.35, 6.75, .15), ((-.75, .35, -.55), (0, .3, -1))), elb_f=(-1, .1, -.5), foot_n=((.55, 1.02, -.35), (0, 14, 0)), foot_f=((-1.2, 1.02, .55), (0, -30, 0))),
    strafe=lambda: pose(root=(2.2, .6, 0), tilt=0, yaw=-60, lean=(44, 0, 0), waist=(-12, -4, 0), chest=(-10, -12, 0), head=(-30, 14, -6), gun=((1.15, 9.2, 1.75), (-26, 8, 0)), gun_at='root', curl_f='fist', hand_f=((-2.0, 6.3, -.2), ((.25, .9, .25), (1, 0, .2))), elb_n=(.6, -.6, -1), foot_f=((-.55, 2.1, 1.0), (62, 0, 0)), foot_n=((.6, 1.05, -.7), (70, 0, 0)), jet=(34, 0)),
    big=lambda: pose(root=(4.2, 0, 0), tilt=0, yaw=-54, hips=(0, 5.6, -.2), pel=(8, 12, 0), waist=(6, -4, 0), chest=(4, 8, 0), head=(8, 18, 4), dish_k=2.35, dish_free=((1.5, 6.3, 5.9), (-4, 34, 34)), hand_n='dish', curl_n='fist', elb_n=(1, -.7, -.3), gun=((-1.9, 6.6, -1.6), (30, -30, 0)), gun_at='root', curl_f='pistol', elb_f=(-1, .1, -1), foot_n=((.9, 1.02, 2.3), (0, 8, 0)), foot_f=((-.9, 1.05, -3.2), (12, -30, 0)), knee_f=(-.5, 0, 1)),
    gear=lambda: pose(yaw=-84, gun=((1.3, 6.6, -.35), (0, 0, 0)), gun_at='root', pack=(0, -46, 0), jet=(0, 0)),
)

# ==================== drawn effects: flat shapes, no blur ====================
MINT = '#12cf9c'; PALE = '#b4fbde'; TEAL = '#0a9a88'
def tongue(b, d, L, w, bend, hook=.35):
    """One flame: root at b, direction d, length L, half width w, S-curve to one side, pointed and hooked at the tip."""
    d = np.asarray(d, float); d = d/np.hypot(*d); n = np.array([-d[1], d[0]]); b = np.asarray(b, float); q = lambda t, o: b + d*L*t + n*(o + bend*L*(math.sin(t*math.pi)*.55 - hook*t*t)); f = lambda p: f'{p[0]:.1f},{p[1]:.1f}'
    return f'M{f(q(-.05,-w))} C{f(q(.30,-w*1.25))} {f(q(.62,-w*.75))} {f(q(1,0))} C{f(q(.66,w*.25))} {f(q(.38,w*.8))} {f(q(-.05,w))}Z'
CORE = (.85, -.56, -.875)      # the star shard behind the glass, in the frame of the jetpack
def aura(M, B, k, lean, grow=1.0, T=None):
    """The aura of the star shard: every tongue starts in the core behind the gauge and runs with lean (picture, y down). Two flat layers. k = px per unit."""
    o, R, s = B['pack']; at = np.array(M.project(o + R @ np.array(CORE)*s)); base = math.atan2(lean[1], lean[0]); out = ''
    T = T or [(-60, 3.9, .80), (-33, 5.6, 1.05), (-6, 7.0, 1.20), (20, 5.7, 1.0), (47, 4.3, .85), (76, 2.8, .60)]
    for lk, wk, col in ((1.0, 1.0, MINT), (.70, .66, PALE)):
        d = ''
        for a, l, w in T:
            t = base + math.radians(a); dr = np.array([math.cos(t), math.sin(t)]); pr = np.array([-dr[1], dr[0]])*(1 if a > 0 else -1); l = l*k*grow; w = w*wk*k*grow; v = np.linspace(0, 1, 26)[:, None]; u = v*lk
            ce = at + dr*l*u + pr*(np.sin(u*np.pi)*l*.05) - pr*(u**3*l*.15); tg = np.gradient(ce, axis=0); tg /= np.linalg.norm(tg, axis=1, keepdims=True); nn = np.stack([-tg[:, 1], tg[:, 0]], 1); wd = w*(1 - v)**1.02*(1 + .25*np.sin(v*3.2))
            d += 'M' + ' L'.join(f'{x:.1f},{y:.1f}' for x, y in np.concatenate([ce + nn*wd, (ce - nn*wd)[::-1]])) + 'Z '
        out += f'<path d="{d}" fill="{col}"/>'
    return '<g class="aura">' + out + '</g>'
def jets(M, B, k, L=5.0, w=.40, spread=0):
    """Fuel jets from both nozzles: dark edge, mint, pale heart with three hard white diamonds."""
    g = ''
    for s, b in ((-1, 'noz_f'), (1, 'noz_n')):
        o, R, z = B[b]; a = np.array(M.project(o + R @ np.array([0, -.62, 0]))); e = np.array(M.project(o + R @ np.array([0, -1.7, 0]))); d = (e - a)/np.linalg.norm(e - a); n = np.array([-d[1], d[0]]); K = L*k; W = w*k
        for col, lk, wk in ((TEAL, 1.0, 1.18), (MINT, .92, .92), (PALE, .62, .55)):
            p = ''.join(tongue(a + n*W*q*wk, d + n*(q*.09), K*lk*ln, W*wk*ww, bd) for q, ln, ww, bd in ((-.62, .60, .55, .10), (.62, .66, .55, -.10), (0, 1.0, .85, .05)))
            g += f'<path d="{p}" fill="{col}"/>'
        for i in range(3):
            c = a + d*K*(.10 + .13*i); q = W*(.34 - .08*i); g += '<path d="M' + ' L'.join(f'{x:.1f},{y:.1f}' for x, y in (c - d*q*1.7, c + n*q, c + d*q*1.7, c - n*q)) + 'Z" fill="#ffffff"/>'
    return g
def bolt_shot(x, y, dx, dy, L, w):
    """One shot: a hard mint dart with a white heart."""
    d = np.array([dx, dy], float); d /= np.hypot(*d); n = np.array([-d[1], d[0]]); c = np.array([x, y], float); g = ''
    for col, a in ((TEAL, 1.0), (MINT, .80), ('#ffffff', .45)):
        q = [c + d*L*.5*a, c + n*w*a + d*L*.18*a, c + n*w*.5*a - d*L*.25*a, c - d*L*.62*a, c - n*w*.5*a - d*L*.25*a, c - n*w*a + d*L*.18*a]; g += '<path d="M' + ' L'.join(f'{u:.1f},{v:.1f}' for u, v in q) + f'Z" fill="{col}"/>'
    return g
def flash(x, y, dx, dy, r):
    d = np.array([dx, dy], float); a0 = math.atan2(d[1], d[0]); g = ''
    for col, k in ((TEAL, 1.0), (MINT, .80), ('#ffffff', .46)):
        q = []
        for i in range(14):
            t = a0 + i*math.pi/7; f = (1.25 if i == 0 else .95 if i in (2, 12) else .72 if i in (4, 10) else .55) if i % 2 == 0 else .34; q.append((x + r*k*f*math.cos(t), y + r*k*f*math.sin(t)))
        g += '<path d="M' + ' L'.join(f'{u:.1f},{v:.1f}' for u, v in q) + f'Z" fill="{col}"/>'
    return g

# ==================== the sheet ====================
sys.path.insert(0, os.path.join(ROOT, 'art/concepts')); OUT = os.path.join(ROOT, 'out/concepts/v3')
SCALE = 14/14.18           # measured: the raw model stands 14.18, he is 14 units
def view(name, k, face=None, w=None, h=None, center=None, ss=3, lw=None, hide=None, tag='', ink=None, **kw):
    """Renders a pose at k px per unit, cuts the empty edge away. Returns file, x, y, w, h inside its canvas, bones."""
    B, U = POSES[name](); U[60:63] = ink or 0; W = int(w or 34*k); H = int(h or 24*k); k2 = k*SCALE
    a = shot(B, U, face or look(), W, H, center or (W/2, H*.55), eye_d=28, eye_y=2.5, focal=k2, ss=ss, lw=lw or max(.42, k/57), hide=HIDES.get(name, ()) if hide is None else hide, **kw)
    ys, xs = np.where(a[..., 3] > 0); x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1; f = f'{WORK}/s_{name}{tag}_{int(k)}.png'; save(a[y0:y1, x0:x1], f, None)
    print(f'{name}: {x1-x0} x {y1-y0} px', flush=True); return f, x0, y0, x1 - x0, y1 - y0, B
def place(v, fx_back='', fx_front='', black=False):
    """SVG group in canvas coordinates of the view."""
    from kit import picture
    from PIL import Image
    f, x, y, w, h, B = v
    if black: im = np.array(Image.open(f)); im[..., :3] = (29, 18, 48); f = f.replace('.png', '_b.png'); Image.fromarray(im).save(f)
    return fx_back + picture(f, x, y, h) + fx_front
def sheet_main():
    import kit
    from kit import title, note, swatches, group, INK
    K = 57.5
    hero = view('hover', K); fx = jets(MODEL, hero[5], K, 5.4) + aura(MODEL, hero[5], K, (.50, -.88), .66); hx, hy = 455 - (hero[1] + hero[3]/2), 998 - (hero[2] + hero[4])
    fly = view('strafe', 21, look(level=.45)); g = fly[5]['gun']; tip = lambda b, z: np.array(MODEL.project(b[0] + b[1] @ np.array([0, .0, z]))); m = tip(g, 5.9); d = m - tip(g, 4.0); u = d/np.hypot(*d)
    ffx = jets(MODEL, fly[5], 21, 5.6, .5) + aura(MODEL, fly[5], 21, (.70, -.70), .66); fff = flash(*m, *d, 32)
    big = view('big', 22.5, hide=DISH + ('disharm',)); lit = view('big', 22.5, hide=tuple(p['name'] for p in P if p['bone'] != 'dish'), tag='_light', ink=INKL, mats=LIGHT, shadows=False); bfx = aura(MODEL, big[5], 22.5, (.45, -.9), .62)
    face = view_face(1136, 226, 268, 340)
    gear = ''
    for i, (lv, L) in enumerate(((1.0, 5.0), (.45, 3.2), (0, 0))):
        v = view('gear', 20, look(level=lv), lw=.66); f2 = v[0].replace('.png', f'_{int(lv*100)}.png'); os.replace(v[0], f2); v = (f2, *v[1:]); m = tip(v[5]['gun'], 5.85)
        gear += group(place(v, jets(MODEL, v[5], 20, L*.86, .42) if L else '', (flash(*m, -1, 0, 24 if lv > .5 else 19)) if L else ''), 926 + 181*i - v[1], 662 - v[2])
    ar = lambda x, y: f'<path d="M{x},{y-11} L{x+18},{y} L{x},{y+11}Z" fill="{INK}"/>'
    small = 64/hero[4]
    bar = lambda x, y, q: f'<rect x="{x}" y="{y}" width="88" height="18" fill="#dff3f1"/><rect x="{x}" y="{y}" width="{88*q:.0f}" height="18" fill="{MINT}"/><rect x="{x}" y="{y}" width="88" height="18" fill="none" stroke="{INK}" stroke-width="5"/>'
    body = ('<ellipse cx="470" cy="1026" rx="270" ry="13" fill="#8fb4bd"/>' + group(place(hero, fx), hx, hy)
      + title('HUMPH', 60, 112, 92) + note('Wants his deposit back. Hero, jetpack gunfighter. Concept sheet 3, not a game model.', 64, 152, 25)
      + note('He rented a quiet rock in the light of the star for 900 years: nine stripes on the sleeve.', 64, 1070, 19.5) + note('The star is gone. He still has the key, and he wants his deposit back.', 64, 1098, 19.5)
      + title('IN BLACK', 900, 205) + group(place(hero, black=True), 900 - hero[1]*.345, 230 - hero[2]*.345, .345) + group(place(hero, black=True), 912 - hero[1]*small, 502 - hero[2]*small, small)
      + title('FACE', 1136, 205) + face
      + title('FULL BURN', 1470, 205) + group(place(fly, ffx, fff), 1480 - fly[1], 236 - fly[2])
      + title('FLY OR SHOOT: ONE TANK', 900, 640) + gear + ''.join(bar(985 + 181*i, 872, q) for i, q in enumerate((1.0, .45, 0))) + ar(1084, 881) + ar(1265, 881)
      + ''.join(note(t, 1030 + 181*i, 914, 21, 'middle') for i, t in enumerate(('Full', 'Half', 'Dry')))
      + note('Warning Shot and Full Burn empty the same tank.', 900, 954) + note('Everybody can read the glass on his back.', 900, 983)
      + title('GO BIG: THE DISH', 1456, 640) + group(place(big, bfx) + place(lit), 1520 - min(big[1], lit[1]), 668 - min(big[2], lit[2]))
      + swatches([(MATS['skin']['lit'], 'Pistachio'), (MATS['suit']['lit'], 'Plum'), (MATS['copper']['lit'], 'Copper'), (MATS['chrome']['lit'], 'Chrome'), (MATS['cream']['lit'], 'Cream'), (MATS['eye']['lit'], 'Amber'), (MATS['red']['lit'], 'Cherry'), (MATS['graph']['lit'], 'Graphite'), (MINT, 'Mint')], 900, 1022, 78, 18))
    kit.sheet(os.path.join(OUT, 'humph.png'), body)
def view_face(x, y, w, h):
    from kit import picture, INK
    B, U = pose(yaw=-22, head=(12, -16, -5), chest=(0, -8, 0), gun=((.35, .2, 1.05), (8, -18, 0))); t = B['head'][0] + B['head'][1] @ np.array([0, 1.45, 0]); f = WORK + '/s_face.png'
    save(shot(B, U, look(up=.84), w, h, (w*.485, h*.525), eye_d=22, eye_y=1.0, focal=64, target=tuple(t), ss=4, lw=.95), f, None); X, Y, c = x + w, y + h, 20
    from PIL import Image; from scipy.ndimage import distance_transform_edt as edt
    im = Image.open(f); al = np.asarray(im)[..., 3] > 128; h_ = np.zeros((*al.shape, 4), np.uint8); h_[..., :3] = (214, 238, 236); h_[..., 3] = np.clip(3.2 - edt(~al), 0, 1)*255; o = Image.fromarray(h_); o.alpha_composite(im); o.save(f)     # a dark sky: he gets a thin pale outer line
    r = np.random.default_rng(4); st = ''
    for i in range(34): a, b_, q = x + w*r.random(), y + h*.9*r.random(), (1.6, 2.3, 3.8)[int(r.random()**2.5*3)]; st += f'<path d="M{a:.1f},{b_-q*1.5:.1f} L{a+q:.1f},{b_:.1f} L{a:.1f},{b_+q*1.5:.1f} L{a-q:.1f},{b_:.1f}Z" fill="#fff" opacity="{.95 if q > 2 else .6}"/>'
    # his rock: small, quiet, no light on it any more
    rock = f'<g transform="translate({x+44},{y+58})"><ellipse cx="0" cy="0" rx="58" ry="15" fill="none" stroke="#5b6cc0" stroke-width="2.5" transform="rotate(-18)"/><path d="M-22,-10 L-8,-22 L12,-20 L24,-6 L20,12 L4,21 L-16,16 L-25,3Z" fill="#6f74a8"/><path d="M-8,-22 L12,-20 L24,-6 L20,12 L4,21 L6,4 L-4,-8Z" fill="#454a80"/><path d="M-15,-2 l7,-3 l3,6 l-7,3Z" fill="#454a80"/><path d="M-54,17 A58,15 -18 0 0 54,-17" fill="none" stroke="#8fa4ef" stroke-width="2.5"/></g>'
    e = f'M{x},{y} L{X-c},{y} L{X},{y+c} L{X},{Y} L{x+c},{Y} L{x},{Y-c}Z'
    return f'<clipPath id="fc"><path d="{e}"/></clipPath><g clip-path="url(#fc)"><rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#1b1d52"/><path d="M{x},{Y} L{X},{y+h*.2} L{X},{y+h*.6} L{x+w*.5},{Y}Z" fill="#23266a"/>' + st + rock + picture(f, x, y, h) + f'</g><path d="{e}" fill="none" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>'
def figure_main():
    from PIL import Image
    v = view('hover', 40, lw=40/57); Image.open(v[0]).save(os.path.join(OUT, 'humph_figure.png'))
if __name__ == '__main__' and len(sys.argv) == 1: sheet_main(); figure_main()
if __name__ == '__main__' and len(sys.argv) > 2 and sys.argv[1] == 'work':
    from PIL import Image
    names = sys.argv[2].split(','); HIDE = HIDES; q = float(sys.argv[3]) if len(sys.argv) > 3 else 40; out = []
    for n in names:
        B, U = POSES[n](); w = int(16*q); h = int(20*q); a = shot(B, U, look(), w, h, (w*.5, h*.52), eye_d=28, eye_y=2.5, focal=q, hide=HIDE.get(n, ()), ss=2, lw=q/57, shadows='flat' not in sys.argv)
        if 'black' in sys.argv: a[..., :3] = (29, 18, 48)
        out.append(save(a, f'{WORK}/{n}.png'))
    s = Image.new('RGB', (sum(i.width for i in out), out[0].height)); x = 0
    for i in out: s.paste(i.convert('RGB'), (x, 0)); x += i.width
    s.save(WORK + '/view.png')

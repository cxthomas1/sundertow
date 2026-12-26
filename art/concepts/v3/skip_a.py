"""SKIP, direction A: RELIC HUNTER. Body, clothes and gear are one solid figure on a skeleton (engine: ../v2/humph_render.py),
face and hair are drawn by hand in ink and tone (engine: ../v2/skip_draw.py) and laid into the figure by depth.
python3 art/concepts/v3/skip_a.py              -> out/concepts/v3/skip_a.png and skip_a_figure.png
python3 art/concepts/v3/skip_a.py work POSE [px per unit] [crop x,y,w,h in units from the feet] -> one view for checking, in the scratch folder
Units: 1 = one game unit, he stands 16 high. Body space: +z front, +y up, +x HIS LEFT. He faces left in the picture, so the left boot is on our side."""
import ctypes, math, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, '../v2'))
import humph_render as hr
from humph_render import Model, rot, unit, frame, ik
from skip_draw import Canvas, curve, stroke, hexc, M as Map, P as pts
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as ndi
ROOT = os.path.abspath(os.path.join(HERE, '../../..')); OUT = os.path.join(ROOT, 'out/concepts/v3')
WORK = os.environ.get('SKIP_A_WORK', '/tmp/claude-0/s/105515422491/scratchpad/skip_a'); os.makedirs(WORK, exist_ok=True); hr.WORK = WORK
INK = (29, 18, 48)

# ==================== materials ====================
MATS = dict(
    skin=dict(lit='#c07a4b', sh='#8f4d38', deep='#5f2f30', hi='#e6a672', line='#5f2f30', th=.12, hith=.972),
    jak=dict(type=.5, lit='#f2ab20', sh='#c06f18', deep='#7d3d1d', hi='#ffe08d', line='#87431a', th=.16, hith=.98),
    jak2=dict(type=.5, lit='#d08322', sh='#99521b', deep='#632f1d', hi='#f4bb5d', line='#63301c', th=.16, hith=.965),
    lin=dict(type=.5, lit='#3f438c', sh='#2b2c63', deep='#1c1b43', hi='#6f79c6', line='#17153a', th=.10, hith=.98),
    chart=dict(type=2, lit='#a9bcf5'),
    shirt=dict(type=.5, lit='#434260', sh='#2d2b45', deep='#1d1930', hi='#6e6e94', line='#151024', th=.2, hith=.975),
    trs=dict(type=.5, lit='#5b5c78', sh='#3e3c57', deep='#28243c', hi='#8a8dac', line='#221c34', th=.18, hith=.972),
    web=dict(type=.5, lit='#ead9b8', sh='#b59b92', deep='#7a6274', hi='#fffaea', line='#86697a', th=.12, hith=.98),
    lea=dict(type=.5, lit='#8f5a35', sh='#643a2d', deep='#412428', hi='#cf955c', line='#351b22', th=.16, hith=.965),
    dark=dict(type=.5, lit='#4a455f', sh='#312c45', deep='#1f1a30', hi='#7b7797', line='#171126', th=.18, hith=.97),
    pearl=dict(lit='#f3f5fb', sh='#b7bedd', deep='#7b80af', hi='#ffffff', line='#8a90bd', th=.10, hith=.97),
    gra=dict(type=1, lit='#62658a', sh='#3e3e5e', deep='#24213b', hi='#abb2d0', line='#1a1530'),
    steel=dict(type=1, lit='#cddbed', sh='#8292b8', deep='#3f3f68', hi='#ffffff', line='#3f3f68'),
    red=dict(lit='#e8392f', sh='#a31730', deep='#64102e', hi='#ffa38b', line='#64102e', th=.1, hith=.94),
    glass=dict(type=1, lit='#d9852c', sh='#8f4524', deep='#4d1f28', hi='#ffd98a', line='#4d1f28'),
    dummy=dict(type=2, lit='#ff00fe'),
    lite=dict(type=2, lit='#22a2ff'), lite_p=dict(type=2, lit='#bfeeff'), core_w=dict(type=2, lit='#ffffff'), core_d=dict(type=2, lit='#1262d8'), hole=dict(type=2, lit='#1a1430'),
)
S_ = lambda s: f'p.x*={s};'          # mirrored parts are written for his left side, +x outward

# ==================== forms ====================
CONST = r'''
static const float CH[]={-.45f,0,-.01f,.92f,.66f,.1f, .45f,0,.05f,1.08f,.76f,.15f, 1.25f,0,.12f,1.27f,.88f,.22f, 1.95f,0,.08f,1.30f,.84f,.22f, 2.45f,0,-.02f,1.02f,.64f,.2f, 2.95f,0,-.04f,.50f,.48f,0};
static float chest(V3 p){float d=loft(p,CH,6,.2f);V3 q=v3(fabsf(p.x),p.y,p.z);return smin(d,cap(q,v3(.1f,2.60f,-.06f),v3(1.30f,2.24f,-.04f),.36f,.40f),.3f);}
static const float WA[]={-.85f,0,0,.88f,.64f,.1f, -.05f,0,.02f,.80f,.59f,.1f, .85f,0,.02f,.93f,.67f,.1f};
static const float PE[]={-.70f,0,-.02f,.58f,.52f,0, -.28f,0,-.03f,.90f,.67f,.1f, .30f,0,-.02f,.93f,.68f,.1f, .9f,0,0,.84f,.61f,.1f};
static float pelvis(V3 p){float d=loft(p,PE,4,.25f);V3 q=v3(fabsf(p.x),p.y,p.z);return smin(d,ell(q,v3(.46f,-.20f,-.34f),v3(.50f,.58f,.46f)),.2f);}
static const float TH[]={-3.95f,0,.02f,.41f,.43f,.2f, -3.2f,0,.04f,.45f,.50f,.2f, -2.0f,0,.08f,.53f,.60f,.2f, -.8f,0,.04f,.62f,.69f,.15f, 0,0,0,.63f,.67f,.1f, .45f,0,0,.50f,.50f,0};
static const float SH[]={-3.4f,0,-.02f,.33f,.36f,.1f, -2.4f,0,-.07f,.39f,.45f,.2f, -1.3f,0,-.10f,.45f,.53f,.2f, -.4f,0,-.01f,.41f,.44f,.2f, 0,0,.02f,.41f,.43f,.1f, .4f,0,0,.36f,.38f,0};
/* ---- the jacket: a stiff cropped shell that hangs open ---- */
static const float JK[]={-.98f,0,.06f,1.12f,.95f,.1f, -.70f,0,.08f,1.22f,1.04f,.12f, -.1f,0,.10f,1.30f,1.08f,.15f, .9f,0,.12f,1.44f,1.06f,.2f, 1.75f,0,.08f,1.48f,1.00f,.2f, 2.35f,0,-.02f,1.22f,.80f,.15f, 2.85f,0,-.05f,.80f,.70f,.0f};
static const float FJK[]={.35f,1.45f,.30f,1.0f,.075f,2.6f, -.10f,1.25f,.16f,1.1f,.07f,2.4f, -.46f,1.7f,.10f,.9f,.05f,2.0f, .35f,-1.45f,-.30f,1.0f,.075f,2.6f, -.10f,-1.25f,-.16f,1.1f,.07f,2.4f, 1.55f,.95f,-.55f,.45f,.05f,2.0f, 1.55f,-.95f,.55f,.45f,.05f,2.0f};
static inline float jbase(V3 p){float d=loft(p,JK,7,.06f);V3 q=v3(fabsf(p.x),p.y,p.z);return smin(d,cap(q,v3(.35f,2.52f,-.05f),v3(1.34f,2.24f,-.03f),.46f,.52f),.28f);}
static inline float jopen(V3 p){float w=.60f+.24f*ss(.9f,-.9f,p.y)+.10f*ss(1.6f,2.7f,p.y);return p.z<0?9.f:fabsf(p.x-.02f)-w;}
/* collar: a stiff stand, higher at the back, two points in front. q = local, y 0 at the seam */
static inline V3 KO(V3 p){return rX(sub(p,v3(0,2.62f,.0f)),-.16f);}
static inline float kor(V3 q){return len2(q.x,q.z*1.06f)-(.70f+.34f*cl(q.y,-.2f,1.3f));}
static inline float kotop(V3 q){float a=fabsf(atan2f(q.x,q.z));return .86f+.10f*ss(.9f,.55f,a)+.10f*ss(1.6f,3.1f,a);}
static inline float kocut(V3 q){float a=fabsf(atan2f(q.x,q.z));return (.50f+.30f*cl(q.y,0,1)-a)*.8f;}
/* sleeves and arms */
static const float UA[]={-2.95f,0,0,.42f,.44f,.15f, -2.2f,0,.01f,.42f,.45f,.2f, -1.2f,0,.04f,.46f,.50f,.2f, -.4f,.02f,0,.52f,.54f,.15f, 0,0,0,.53f,.53f,.1f, .4f,-.05f,0,.40f,.42f,0};
static const float FS[]={-1.15f,0,.01f,.42f,.45f,.1f, -.6f,0,.02f,.44f,.47f,.2f, 0,0,0,.42f,.44f,.15f, .4f,0,0,.36f,.38f,0};
static const float FA[]={-2.55f,0,0,.215f,.255f,.1f, -1.9f,0,.01f,.25f,.28f,.15f, -1.1f,0,.03f,.34f,.35f,.15f, -.4f,0,.02f,.35f,.36f,.1f, .2f,0,0,.30f,.31f,0};
static const float GC[]={-2.62f,0,0,.26f,.30f,.1f, -2.2f,0,0,.275f,.31f,.15f, -1.92f,0,0,.31f,.34f,.15f};
/* ---- right boot: plain, heavy, resoled more than once ---- */
static const float BT[]={-3.75f,0,0,.41f,.46f,.15f, -3.1f,0,-.01f,.43f,.49f,.15f, -2.3f,0,-.06f,.49f,.56f,.2f, -1.5f,0,-.07f,.55f,.62f,.2f};
static const float FT[]={-.78f,0,-.58f,.27f,.36f,0, -.42f,0,-.46f,.44f,.62f,.1f, .12f,0,-.42f,.46f,.62f,.1f, .80f,.02f,-.62f,.51f,.47f,.15f, 1.40f,.03f,-.76f,.49f,.34f,.15f, 1.88f,.03f,-.86f,.31f,.22f,.1f};
static float foot(V3 p){return loft(v3(p.x,p.z,p.y),FT,6,.12f);}
static const float SOLE[]={-.28f,-.84f, .28f,-.84f, .47f,-.46f, .45f,.12f, .54f,.74f, .55f,1.34f, .37f,1.84f, .05f,2.00f, -.26f,1.84f, -.45f,1.34f, -.49f,.74f, -.43f,.12f, -.46f,-.46f};
/* ---- left boot: the relic ---- */
static const float RS[]={-3.72f,0,.02f,.36f,.42f,.25f, -3.1f,0,-.01f,.39f,.46f,.25f, -2.2f,0,-.08f,.50f,.60f,.28f, -1.4f,0,-.10f,.56f,.67f,.28f, -.7f,0,-.04f,.55f,.63f,.28f, -.1f,0,.02f,.50f,.60f,.28f};
static const float RF[]={-.70f,0,-.52f,.25f,.34f,.2f, -.36f,0,-.42f,.42f,.58f,.25f, .14f,0,-.38f,.45f,.62f,.28f, .82f,.02f,-.56f,.49f,.48f,.32f, 1.36f,.03f,-.68f,.47f,.38f,.35f, 1.74f,.03f,-.74f,.37f,.30f,.33f, 1.95f,.03f,-.78f,.22f,.20f,.2f, 2.05f,.03f,-.80f,.08f,.09f,.0f};
static float rfoot(V3 p){return loft(v3(p.x,p.z,p.y),RF,8,.05f);}
static const float RSO[]={-.20f,-.42f, .20f,-.42f, .42f,-.10f, .44f,.30f, .53f,.86f, .51f,1.36f, .36f,1.80f, .05f,2.02f, -.28f,1.80f, -.45f,1.36f, -.47f,.86f, -.40f,.30f, -.40f,-.10f};
static const float FIN[]={-.40f,-2.95f, -.74f,-2.45f, -.96f,-1.7f, -1.42f,-.62f, -1.60f,-.18f, -1.08f,-.62f, -.66f,-1.05f, -.40f,-1.25f};
static inline float rtop(V3 p){float a=atan2f(p.x,p.z);return p.y+.72f-.36f*cosf(a)-.10f*cosf(2*a);}
/* the lining is printed with an old escape chart: thin star lines, dots where they meet. u, v in units on the cloth */
static const float ST[]={.10f,.12f, .34f,.40f, .62f,.30f, .80f,.62f, .52f,.78f, .22f,.66f};
static int chartl(float u,float v){u=u/.95f;v=v/.95f;u-=floorf(u);v-=floorf(v);int hit=0;for(int i=0;i<6;i++){const float*a=ST+2*i,*b=ST+2*((i+1)%6);if(len2(u-a[0],v-a[1])<.050f)hit=1;if(i==2||i==5)continue;float dx=b[0]-a[0],dy=b[1]-a[1];float t=cl(((u-a[0])*dx+(v-a[1])*dy)/(dx*dx+dy*dy),0,1);if(len2(u-a[0]-dx*t,v-a[1]-dy*t)<.55f*PX)hit=1;}return hit;}
static inline float seg2(float x,float y,float ax,float ay,float bx,float by){float dx=bx-ax,dy=by-ay;float t=cl(((x-ax)*dx+(y-ay)*dy)/(dx*dx+dy*dy),0,1);return len2(x-ax-dx*t,y-ay-dy*t);}
static inline void LINE(Surf*s,float d,float w,int m){if(fabsf(d)<w*PX*.5f){s->mat=m;s->ink=0;}}
/* harness on the chest: two straps from the shoulders meet at a ring, one goes on to the belt, one round the ribs */
static inline float harn(V3 p){float x=fabsf(p.x);float a=seg2(x,p.y,.10f,1.10f,1.05f,2.75f);a=mn(a,seg2(p.x,p.y,0,1.0f,0,-.42f));return mn(a,seg2(x,p.y,.1f,1.02f,1.5f,.72f));}
static inline float moon(float x,float y,float r,float ph,int*on){float d=len2(x,y)-r;*on=len2(x-ph*r,y)<r*(ph<.5f?0.f:1.0f);return d;}
/* cables: two Bezier curves in world space */
static float HO[2][25][3];
static void prep(void){for(int c=0;c<2;c++)for(int i=0;i<=24;i++){float t=i/24.f,a=(1-t)*(1-t)*(1-t),b=3*(1-t)*(1-t)*t,g=3*(1-t)*t*t,d=t*t*t;const float*Q=U+8+12*c;for(int k=0;k<3;k++)HO[c][i][k]=a*Q[k]+b*Q[3+k]+g*Q[6+k]+d*Q[9+k];}}
static float cable(V3 p,int c){float d=1e9f;for(int i=1;i<=24;i++){float*o=HO[c][i-1],*q=HO[c][i];V3 w=v3(p.x-o[0],p.y-o[1],p.z-o[2]),e=v3(q[0]-o[0],q[1]-o[1],q[2]-o[2]);float ee=dot(e,e);float h=ee>1e-9f?cl(dot(w,e)/ee,0,1):0;V3 r=sub(w,mul(e,h));d=mn(d,dot(r,r));}return sqrtf(d);}
/* folds: y, angle, slope, half length, depth, line px */
static const float FTH[]={-.40f,.2f,.42f,1.3f,.10f,2.8f, -.80f,0.f,.36f,1.1f,.08f,2.4f, -1.22f,.35f,.32f,.8f,.06f,2.0f, -3.05f,2.9f,.05f,1.5f,.10f,2.8f, -3.5f,-2.8f,.14f,1.3f,.09f,2.6f, -2.7f,2.4f,-.22f,1.1f,.07f,2.2f, -2.2f,2.0f,-.3f,.8f,.05f,1.8f, -3.35f,.9f,.2f,.8f,.05f,2.0f};
static const float FSH[]={-.38f,3.0f,.05f,1.4f,.08f,2.6f, -.75f,2.7f,.14f,1.2f,.07f,2.2f, -1.1f,-2.6f,-.12f,1.0f,.05f,1.8f, -1.35f,.6f,.12f,1.3f,.07f,2.2f};
static const float FUA[]={-2.62f,.2f,.05f,1.5f,.085f,2.8f, -2.25f,-.4f,.18f,1.3f,.075f,2.4f, -1.85f,.9f,-.2f,1.0f,.055f,2.2f, -.62f,2.2f,.25f,1.1f,.055f,2.2f, -.55f,-2.4f,-.25f,1.1f,.055f,2.2f, -1.25f,.2f,.3f,.8f,.045f,2.0f};
static const float FFA[]={-.22f,.1f,0.f,1.5f,.085f,2.6f, -.56f,-.5f,.18f,1.2f,.065f,2.2f};
static const float FWA[]={-.05f,.7f,.16f,1.2f,.07f,2.4f, .30f,-.5f,-.18f,1.3f,.07f,2.4f, .58f,1.6f,.12f,1.1f,.06f,2.0f, -.4f,-1.2f,.16f,1.1f,.06f,2.0f};
static const float FPE[]={-.20f,.4f,.5f,.8f,.08f,2.6f, -.22f,-.4f,-.5f,.8f,.08f,2.6f, .1f,1.25f,.36f,.8f,.06f,2.2f, .1f,-1.25f,-.36f,.8f,.06f,2.2f};
'''
PARTS = []
def add(name, bone, mat, at, sdf, paint='', group=None, lip=.8): PARTS.append(dict(name=name, bone=bone, mat=mat, at=at, sdf=sdf, paint=paint, group=group or name, lip=lip))

MOONS = r"""if(p.x>0||p.z>.2f){float u=(atan2f(p.x,p.z)-.66f)*.5f,v=p.y+1.38f;float q=mx(fabsf(u)-.17f,fabsf(v)-.66f);if(q<.02f)s->ink=0;if(q<0)s->mat=M_dark;for(int i=0;i<4&&q<0;i++){float y=v-.48f+.32f*i;float r=.115f,d=len2(u,y)-r;if(d<0){float ph[4]={9,.95f,.40f,0};int lit=i==0?1:(i==3?0:len2(u-ph[i]*r,y)>r*.98f);s->mat=lit?M_web:M_dark;}if(i>0&&fabsf(d+.012f)<.6f*PX)s->mat=M_web;if(i==3&&fabsf(u+y)<.026f&&d<.03f)s->mat=M_red;}}"""
# ---- body under the clothes ----
add('chest', 'chest', 'shirt', (0, 1.3, 0, 2.5), 'return chest(p);', 'SEAM(s,p.x,1.4f);SEAM(s,p.y-1.12f+.30f*fabsf(p.x),1.5f);', 'shirt')
add('waist', 'waist', 'shirt', (0, 0, 0, 1.5), 'return loft(p,WA,3,.1f)+folds(p,FWA,4,0);', 'float l;folds(p,FWA,4,&l);if(l<0)s->ink=1;', 'shirt')
add('pelvis', 'pelvis', 'trs', (0, 0, 0, 1.8), 'return pelvis(p)+folds(p,FPE,4,0);', 'float l;folds(p,FPE,4,&l);if(l<0)s->ink=1;if(p.z>0)SEAM(s,p.x,1.6f);', 'trs')
add('dneck', 'neck', 'dummy', (0, .4, 0, 1.2), 'return cap(p,v3(0,-.3f,-.05f),v3(0,.9f,.02f),.40f,.38f);', '', 'dummy')
add('dhead', 'head', 'dummy', (0, 1.2, 0, 1.6), 'return ell(p,v3(0,1.25f,.02f),v3(.72f,1.02f,.88f));', '', 'dummy')
add('scol', 'chest', 'shirt', (0, 2.75, 0, 1.0), 'V3 q=rX(sub(p,v3(0,2.72f,.0f)),-.22f);return cmax(fabsf(len2(q.x,q.z*1.05f)-.56f+.10f*q.y)-.06f,fabsf(q.y-.05f)-.20f,.04f);', 'V3 q=rX(sub(p,v3(0,2.72f,.0f)),-.22f);SEAM(s,q.y+.02f,1.4f);', 'scol')

# ---- jacket ----
add('jacket', 'chest', 'jak', (0, 1.0, 0, 2.7), 'float d=jbase(p)+folds(p,FJK,7,0);float o=jopen(p);return cmax(mx(d,-(d+.13f)),-o,.03f);',
    r"""float d=jbase(p);float l;folds(p,FJK,7,&l);if(d<-.085f){s->mat=M_lin;if(chartl(atan2f(p.x,p.z)*1.2f+5,p.y+5))s->mat=M_chart;return;}if(l<0&&p.y>-.55f)s->ink=.5f;float o=jopen(p);float yk=p.y-1.70f-.16f*fabsf(p.x);
if(p.z>0&&o<.13f){s->ink=0;SEAM(s,o-.13f,1.5f);if(o<.06f){float t=p.y*8.5f;t-=floorf(t);s->mat=M_steel;if(t<.42f)s->ink=1;}}
else if(yk>0){s->mat=M_jak2;}SEAM(s,yk,1.7f);if(p.z>0)SEAM(s,(yk+.075f),1.1f);
/* a tear, closed by hand */
{float a=(p.x-1.02f)*.85f+(p.y+.02f)*.5f,b=-(p.x-1.02f)*.5f+(p.y+.02f)*.85f;if(p.z>.2f&&p.x>0){float q=mx(fabsf(a)-.25f,fabsf(b)-.17f);if(q<0){s->mat=M_jak2;s->ink=0;}INKL(s,q,1.3f);if(q>-.03f&&q<.085f){float t=(fabsf(a)-.25f>fabsf(b)-.17f?b:a)*7.5f;t-=floorf(t);if(t<.26f)s->ink=1;}}}""", 'jacket')
add('hem', 'chest', 'dark', (0, -.8, 0, 1.6), 'float d=jbase(p)-.02f;float o=jopen(p);return cmax(mx(mx(d,-(d+.17f)),fabsf(p.y+.83f)-.155f),-o-.01f,.035f);', 'float a=atan2f(p.x,p.z)*9.f;float t=a-floorf(a);if(fabsf(p.y+.83f)<.135f&&jbase(p)>-.05f&&fabsf(t-.5f)<.11f)s->ink=1;', 'hem')
add('jpock', 'chest', 'jak2', (.95, .85, .8, .7), 'float x=p.x-1.03f,y=p.y-.98f+.10f*x;float q=mx(fabsf(x)-.24f,mx(y-.12f,-(y+.14f+.10f*(1-fabsf(x)*4))));return mx(cmax(jbase(p)-.055f,q,.03f),-p.z);', 'float x=p.x-1.03f,y=p.y-.98f+.10f*x;if(len2(x,y+.12f)<.05f)s->mat=M_steel;SEAM(s,y-.06f,1.1f);', 'jpock')
add('jstrap', 'chest', 'dark', (.8, 2.0, .7, .9), 'float x=p.x-.80f,y=p.y-2.02f+.0f*x;float q=mx(fabsf(x+.10f*y)-.085f,fabsf(y)-.34f);return mx(cmax(jbase(p)-.06f,q,.03f),-p.z);', 'float y=p.y-2.02f;INKL(s,fabsf(y+.16f)-.05f,1.3f);', 'jstrap')
add('collar', 'chest', 'jak', (0, 3.0, 0, 1.6), 'V3 q=KO(p);float r=kor(q);float d=cmax(fabsf(r)-.065f,mx(q.y-kotop(q),-q.y-.10f),.03f);return cmax(d,kocut(q),.03f);', 'V3 q=KO(p);float r=kor(q);float a=atan2f(q.x,q.z);if(r<-.02f){s->mat=M_lin;if(chartl(a*.9f+5,q.y+3))s->mat=M_chart;}else{SEAM(s,q.y-kotop(q)+.10f,1.3f);SEAM(s,q.y-.10f,1.4f);SEAM(s,(fabsf(a-1.9f)-.015f)*(q.y<kotop(q)-.1f?1:9),1.3f);}', 'collar')

# ---- belt and webbing ----
add('belt', 'pelvis', 'lea', (0, .5, 0, 1.6), 'float c=pelvis(p);return smax(cmax(c-.13f,fabsf(p.y-.50f-.05f*p.z)-.20f,.04f),-(c+.02f),.01f);', 'SEAM(s,fabsf(p.y-.50f-.05f*p.z)-.14f,1.3f);')

HA = 'float h=harn(p);float c=chest(p);'
add('harn', 'chest', 'web', (0, 1.3, .3, 2.4), HA+'return mx(smax(cmax(c-.10f,h-.095f,.03f),-(c-.01f),.01f),-p.z);', HA+'SEAM(s,h-.060f,1.1f);', 'harn')
add('harnw', 'waist', 'web', (0, 0, .5, 1.2), 'float c=loft(p,WA,3,.1f);return mx(mx(smax(cmax(c-.10f,fabsf(p.x)-.095f,.03f),-(c-.01f),.01f),-p.z),mx(-(p.y+.30f),p.y-.62f));', 'SEAM(s,fabsf(p.x)-.060f,1.1f);', 'harn')
add('hadj', 'chest', 'steel', (0, -.40, .8, .5), 'V3 q=sub(p,v3(0,-.40f,.78f));return cmax(mx(fabsf(q.x)-.155f,fabsf(q.y)-.125f),fabsf(q.z)-.12f,.03f);', 'float y=p.y+.40f;if(p.z>.8f)INKL(s,fabsf(y)-.045f,1.5f);', 'hadj')
add('hring', 'chest', 'steel', (0, 1.05, 1.0, .5), 'V3 q=rX(sub(p,v3(0,1.06f,1.07f)),-.06f);float a=len2(q.x,q.y);return mn(cmax(fabsf(a-.185f)-.055f,fabsf(q.z)-.065f,.03f),cmax(oct2(q.x,q.y)-.10f,fabsf(q.z)-.05f,.03f));', '', 'hring')
add('beltb', 'pelvis', 'gra', (0, .5, .8, .7), 'V3 q=sub(p,v3(0,.53f,.86f));static const float K[]={-.36f,-.10f, -.24f,-.24f, .24f,-.24f, .36f,-.10f, .36f,.10f, .24f,.24f, -.24f,.24f, -.36f,.10f};float d=poly(q.x,q.y,K,8);float a=cmax(d,fabsf(q.z)-.10f,.05f);return mx(a,-mx(d+.11f,-(q.z-.04f)));', 'V3 q=sub(p,v3(0,.53f,.86f));if(q.z<.06f&&fabsf(fabsf(q.x)-.07f)<.8f*PX)s->ink=1;', 'beltb')
SL = 'float c=pelvis(p);float t=p.y-.10f+.34f*p.x;'
add('sling', 'pelvis', 'lea', (0, .0, 0, 1.7), SL+'return smax(cmax(c-.17f,fabsf(t)-.10f,.03f),-(c-.05f),.01f);', SL+'SEAM(s,fabsf(t)-.065f,1.1f);', 'sling')
add('pouch1', 'pelvis', 'lea', (-.55, .35, .75, .6), 'V3 q=rY(sub(p,v3(-.60f,.36f,.80f)),.52f);return mn(cbox(q,v3(0,-.05f,0),v3(.20f,.27f,.13f),.05f),cbox(q,v3(0,.10f,.03f),v3(.225f,.14f,.145f),.05f));', 'V3 q=rY(sub(p,v3(-.60f,.36f,.80f)),.52f);if(len2(q.x,q.y-.03f)<.045f)s->mat=M_steel;', 'pouch1')
# visor: a wrap-round screen with a notch for the nose, pulled down round the neck
VIS = 'V3 q=rX(sub(p,v3(0,2.70f,.06f)),.22f);float g=atan2f(q.x,q.z);float u=g*.72f;static const float K[]={-.66f,.17f, .66f,.17f, .68f,-.06f, .50f,-.20f, .20f,-.20f, .07f,-.07f, -.07f,-.07f, -.20f,-.20f, -.50f,-.20f, -.68f,-.06f};float o=poly(u,q.y,K,10);float a=len2(q.x,q.z)-.665f-.10f*q.y;'
add('visor', 'chest', 'glass', (0, 2.7, .3, 1.1), VIS+'return mx(cmax(fabsf(a)-.05f,o,.03f),-q.z);', VIS+'if(q.y>.085f||o>-.045f)s->mat=M_gra;else if(fabsf(u+.26f+.6f*q.y)<.045f)s->mat=M_core_w;', 'visor')
add('pouch2', 'pelvis', 'lea', (.85, .30, -.55, .7), 'V3 q=rY(sub(p,v3(.86f,.28f,-.52f)),.98f);return mn(cbox(q,v3(0,-.06f,0),v3(.27f,.30f,.12f),.05f),cbox(q,v3(0,.10f,.03f),v3(.295f,.15f,.135f),.05f));', 'V3 q=rY(sub(p,v3(.86f,.28f,-.52f)),.98f);if(len2(q.x,q.y-.02f)<.05f)s->mat=M_steel;', 'pouch2')
# thigh case on our side, with two signal flares, and the webbing that holds it
HO_ = 'V3 q=rY(rX(sub(p,v3(.74f,-1.30f,.02f)),.04f),-.06f);'
add('case', 'thigh_n', 'lea', (.75, -1.3, 0, 1.1), HO_+'return mn(cbox(q,v3(0,-.10f,0),v3(.17f,.56f,.33f),.07f),cbox(q,v3(.03f,-.02f,0),v3(.175f,.27f,.355f),.05f));', HO_+'float w=q.y+.22f+.12f*(1-fabsf(q.z)*3);if(q.x>.05f){INKL(s,w*(fabsf(q.z)<.34f?1:9),1.9f);if(len2(q.y+.20f,q.z)<.055f)s->mat=M_steel;SEAM(s,(q.y+.52f),1.2f);}', 'case')
for i, (z0, h) in enumerate(((.13, .30), (-.13, .20))):
    add(f'flare{i}', 'thigh_n', 'red', (.75, -.7, z0, .7), HO_+f'return cylY(q,v3(.0f,{.42+h/2:.3f}f,{z0}f),.105f,{.18+h/2:.3f}f,.035f);', HO_+f'if(q.y<{.44+h:.3f}f&&q.y>{.34+h:.3f}f)s->mat=M_web;', f'flare{i}')
add('tloop_n', 'thigh_n', 'lea', (0, -1.75, 0, 1.0), 'float t=loft(p,TH,6,.1f);float y=p.y+1.72f-.16f*p.z;return smax(cmax(t-.085f,fabsf(y)-.105f,.03f),-(t-.0f),.01f);', 'float y=p.y+1.72f-.16f*p.z;SEAM(s,fabsf(y)-.07f,1.1f);if(fabsf(p.x-.12f)<.12f&&p.z>0){s->mat=M_steel;INKL(s,fabsf(p.x-.12f)-.05f,1.5f);}', 'tloop_n')
add('pkt_f', 'thigh_f', 'trs', (-.4, -1.5, .2, 1.1), 'p.x*=-1;static const float K[]={-.34f,.40f, .34f,.40f, .34f,-.30f, .24f,-.42f, -.24f,-.42f, -.34f,-.30f};float t=loft(p,TH,6,.1f);float d=poly(p.z-.12f,p.y+1.62f,K,6);return mx(mx(cmax(t-.08f,d,.03f),-(t+.02f)),-p.x+.1f);', 'float w=p.y+1.62f-.16f+.10f*fabsf(p.z-.12f);INKL(s,w,1.8f);', 'pkt_f')

# ---- limbs, both sides ----
for s, k in ((1, 'n'), (-1, 'f')):
    m = S_(s)
    add('uarm_'+k, 'uarm_'+k, 'jak', (0, -1.2, 0, 2.0), m+'return loft(p,UA,6,.1f)+folds(p,FUA,6,0);', m+'float l;folds(p,FUA,6,&l);if(l<0)s->ink=.5f;' + (MOONS if s > 0 else 's->nosh=1;'), 'arm_'+k)
    add('fslv_'+k, 'farm_'+k, 'jak', (0, -.4, 0, 1.1), m+'return loft(p,FS,4,.05f)+folds(p,FFA,2,0);', m+'float l;folds(p,FFA,2,&l);if(l<0)s->ink=.5f;', 'arm_'+k)
    ROLL = 'float a=atan2f(p.x,p.z);float r=len2(p.x,p.z);float y=p.y+1.02f+.05f*sinf(a*2+.5f)+.03f*sinf(a*3);'
    add('roll_'+k, 'farm_'+k, 'lin', (0, -1.0, 0, .9), m+ROLL+'float d=cmax(fabsf(r-.44f)-.09f,fabsf(y)-.17f,.05f);return mn(d,cmax(fabsf(r-.42f)-.075f,fabsf(y+.25f)-.12f,.05f));', m+ROLL+'if(chartl(a*.42f+5,y+5))s->mat=M_chart;', 'roll_'+k)
    add('farm_'+k, 'farm_'+k, 'skin', (0, -1.3, 0, 1.6), m+'return loft(p,FA,5,.1f);', '', 'fore_'+k)
    add('gcuf_'+k, 'farm_'+k, 'dark', (0, -2.3, 0, .7), m+'return cmax(loft(p,GC,3,.02f)-.02f,fabsf(p.y+2.24f)-.32f,.03f);', m+'SEAM(s,p.y+2.0f,1.5f);', 'gcuf_'+k)
    add('thigh_'+k, 'thigh_'+k, 'trs', (0, -1.75, 0, 2.6), m+'return loft(p,TH,6,.1f)+folds(p,FTH,8,0);', m+'float l;folds(p,FTH,8,&l);if(l<0)s->ink=1;if(p.x>0)SEAM(s,p.z+.05f*p.y,1.5f);', 'trs')
    add('shin_'+k, 'shin_'+k, 'trs', (0, -1.5, 0, 2.3), m+'return loft(p,SH,6,.1f)+folds(p,FSH,4,0);', m+'float l;folds(p,FSH,4,&l);if(l<0)s->ink=1;', 'leg_'+k)
    KN = 'static const float K[]={0,-.66f, .28f,-.46f, .42f,.04f, .32f,.46f, .14f,.56f, 0,.52f};float q=poly(fabsf(p.x),p.y,K,6);float r=ell(p,v3(0,-.02f,-.02f),v3(.60f,.80f,.62f))+.06f*fabsf(p.x);'
    add('knee_'+k, 'knee_'+k, 'jak', (0, 0, .4, 1.1), m+KN+'return mx(mx(cmax(r-.10f,q,.06f),-(r+.0f)),-p.z);', m+KN+'SEAM(s,p.y+.02f-.3f*fabsf(p.x),1.6f);SEAM(s,(q+.075f)*(p.y>.02f?1:9),1.2f);if(stroke(p.x,p.y,-.20f,-.10f,-.02f,-.30f,0)<1.6f*PX||stroke(p.x,p.y,-.08f,-.10f,.03f,-.22f,0)<1.3f*PX)s->ink=.5f;')
    add('kstr_'+k, 'knee_'+k, 'dark', (0, 0, 0, .9), m+'float r=len2(p.x/.50f,(p.z+.02f)/.52f)-1;return mx(cmax(r*.5f-.03f,fabsf(p.y+.02f+.12f*p.z)-.13f,.03f),p.z-.25f);', '', 'kstr_'+k)

# ---- right boot (far side): bought used, resoled twice ----
m = S_(-1)
add('boot_f', 'shin_f', 'lea', (0, -2.6, 0, 1.7), m+'float a=atan2f(p.x,p.z);float top=p.y+1.62f-.14f*cosf(a);return mx(mx(loft(p,BT,4,.05f),top),-(p.y+3.66f));', m+'float a=atan2f(p.x,p.z);SEAM(s,(fabsf(a)-1.5f)*.5f,1.4f);', 'boot_f')
add('bcuf_f', 'shin_f', 'dark', (0, -1.7, 0, 1.1), m+'float a=atan2f(p.x,p.z);float top=p.y+1.62f-.14f*cosf(a);float d=loft(p,BT,4,.05f);return mx(cmax(d-.07f,fabsf(top+.10f)-.14f,.05f),-(d+.02f));', '', 'bcuf_f')
for i, y in enumerate((2.35, 3.05)):
    add(f'bstr{i}_f', 'shin_f', 'dark', (0, -y, 0, 1.0), m+f'float d=loft(p,BT,4,.05f);float t=p.y+{y}f-.10f*p.z;return mx(cmax(d-.06f,fabsf(t)-.12f,.03f),-(d+.01f));', m+f'float t=p.y+{y}f-.10f*p.z;float u=atan2f(p.x,p.z);if(fabsf(u-.35f)<.24f){{s->mat=M_steel;INKL(s,(fabsf(u-.35f)-.12f)*.5f,1.5f);}}else if(u>.75f&&u<1.6f&&fabsf(t)<.02f){{float q=u*6;q-=floorf(q);if(q<.3f)s->ink=1;}}', f'bstr{i}_f')
add('foot_f', 'foot_f', 'lea', (0, -.5, .6, 1.9), m+'return mx(foot(p),-(p.y+.90f));', m+'INKL(s,(p.z-.62f-.35f*p.y)*(p.y>-.8f?1:9),1.8f);SEAM(s,p.y+.62f+.12f*p.z,1.3f);', 'boot_f')
add('toe_f', 'foot_f', 'dark', (0, -.7, 1.4, .9), m+'float f=foot(p);return mx(mx(cmax(f-.045f,-(p.z-1.16f+.22f*p.x*p.x),.04f),-(f+.03f)),-(p.y+.90f));', m+'SEAM(s,p.z-1.28f+.22f*p.x*p.x,1.1f);')
add('sole_f', 'foot_f', 'web', (0, -.95, .6, 1.8), m+'float d=poly(p.x,p.z,SOLE,13);float lo=p.z<0?-1.08f:-1.02f;float a=cmax(d-.02f,mx(p.y+.80f,-(p.y-lo)),.04f);return mx(a,-(len2(p.y+1.14f,p.z-.16f)-.20f));', m+'SEAM(s,p.y+.93f,1.3f);')

# ---- left boot (near side): the relic. White shells, thin lines of light, one shard in the ankle, a rocket for a heel ----
RL = 'float a=atan2f(p.x,p.z);'
add('rliner', 'shin_n', 'dark', (0, -.6, 0, 1.1), 'float d=loft(p,RS,6,.05f)+.06f;float t=rtop(p);return cmax(d,fabsf(t-.0f)-.17f,.05f);', '', 'rliner')
add('rankle', 'shin_n', 'dark', (0, -3.4, 0, .8), 'return cmax(loft(p,RS,6,.02f)-.01f,fabsf(p.y+3.36f)-.42f,.03f);', 'float t=p.y*7.5f;t-=floorf(t);if(fabsf(t-.5f)<.10f)s->ink=1;', 'relic1')
add('rshaft', 'shin_n', 'pearl', (0, -1.9, 0, 2.3), RL+'float d=loft(p,RS,6,.05f);return cmax(cmax(d-.03f,rtop(p),.04f),-(p.y+3.06f-.20f*cosf(a+.35f)),.04f);',
    RL+'float e=rtop(p);LINE(s,e+.26f,1.7f,M_lite);float o=p.y+2.62f-.30f*cosf(a-.5f);LINE(s,o,1.6f,M_lite);float w=(a-1.32f+.42f*ss(-2.42f,-.95f,p.y))*.5f;if(p.y<-.90f&&p.y>-2.42f)LINE(s,w,2.3f,M_lite);if(p.y<-1.0f&&p.y>-2.02f)LINE(s,w-.11f,1.4f,M_lite);{float r=len2((a-1.32f)*.5f,o);if(r<.115f)s->mat=M_pearl;if(fabsf(r-.10f)<.85f*PX)s->mat=M_lite;if(r<.052f)s->mat=M_lite;}', 'relic')
add('rguard', 'shin_n', 'pearl', (0, -1.6, .5, 1.6), 'static const float K[]={0,-2.75f, .16f,-2.35f, .27f,-1.5f, .30f,-.72f, .17f,-.36f, 0,-.22f};float q=poly(fabsf(p.x),p.y,K,6);float d=loft(p,RS,6,.05f)-.10f*(1-fabsf(p.x)*1.6f);return mx(mx(cmax(d-.05f,q,.05f),-(d+.10f)),-p.z);', 'if(fabsf(p.x)<.9f*PX&&p.y<-.75f&&p.y>-2.2f)s->mat=M_lite;', 'rguard')
add('rfin', 'shin_n', 'pearl', (0, -1.5, -.9, 1.9), 'float t=.13f-.07f*ss(-.7f,-1.5f,p.z);return plate(poly(p.z,p.y,FIN,8),p.x,t,.05f);', 'float q=poly(p.z,p.y,FIN,8);if(fabsf(p.x)>.03f&&p.y>-2.5f&&p.y<-.55f)LINE(s,q+.13f,2.0f,M_lite);', 'rfin')
add('rfoot', 'foot_n', 'pearl', (0, -.5, .7, 2.0), 'float f=rfoot(p);return cmax(mx(f,-(p.y+.90f)),(p.z-1.02f+.35f*fabsf(p.x)+.30f*(p.y+.6f)),.04f);', 'float w=p.y+.60f+.10f*p.z;LINE(s,(p.z>-.1f?w:9),2.2f,M_lite);SEAM(s,(p.z-.52f-.55f*p.y),1.4f);', 'relic2')
add('rtoe', 'foot_n', 'pearl', (0, -.7, 1.5, 1.1), 'float f=rfoot(p)-.03f;return cmax(mx(f,-(p.y+.90f)),-(p.z-1.06f+.35f*fabsf(p.x)+.30f*(p.y+.6f)),.04f);', 'float g=p.z-1.06f+.35f*fabsf(p.x)+.30f*(p.y+.6f);LINE(s,g-.13f,1.7f,M_lite);SEAM(s,fabsf(p.x)-.0f,1.2f);', 'rtoe')
add('rinst', 'foot_n', 'pearl', (0, -.2, .7, 1.0), 'static const float K[]={0,.10f, .24f,.16f, .30f,.55f, .20f,1.0f, 0,1.18f};float q=poly(fabsf(p.x),p.z,K,5);float f=rfoot(p);return mx(mx(cmax(f-.10f,q,.05f),-(f+.02f)),-(p.y+.62f));', 'if(fabsf(p.x)<.9f*PX&&p.z>.25f&&p.z<1.0f)s->mat=M_lite;', 'rinst')
add('rsole', 'foot_n', 'gra', (0, -.95, .8, 1.9), 'float d=poly(p.x,p.z,RSO,13);float lift=.12f*ss(1.2f,2.0f,p.z);return cmax(d,mx(p.y+.84f-lift,-(p.y+1.05f-lift)),.03f);', '', 'rsole')
NOZ = 'V3 q=rX(sub(p,v3(0,-.50f,-.80f)),-1.66f);'          # -y = out of the nozzle, back and down
add('rnoz', 'foot_n', 'pearl', (0, -.5, -1.0, 1.2), NOZ+'float r=.37f-.12f*q.y;float d=cmax(oct2(q.x,q.z)-r,fabsf(q.y+.10f)-.50f,.05f);return mx(d,-mx(len2(q.x,q.z)-r+.09f,q.y+.05f));', NOZ+'float r=.37f-.12f*q.y;if(len2(q.x,q.z)<r-.05f&&q.y<-.1f){s->mat=q.y<-.48f?M_lite:(q.y<-.36f?M_lite_p:M_core_w);}else{LINE(s,q.y+.30f,1.8f,M_lite);SEAM(s,q.y-.10f,1.4f);}', 'rnoz')
add('rnozr', 'foot_n', 'gra', (0, -.5, -.8, .9), NOZ+'float r=.37f-.12f*q.y;return cmax(oct2(q.x,q.z)-r-.045f,fabsf(q.y+.02f)-.075f,.03f);', '', 'rnozr')
# the shard: a cut crystal in a round window on the outside of the ankle
CO = 'V3 q=sub(p,v3(.50f,-.02f,-.04f));q=rY(q,-.10f);'
add('rdisc', 'foot_n', 'pearl', (.5, 0, 0, .9), CO+'float r=len2(q.y,q.z);float d=cmax(r-.56f,fabsf(q.x)-.13f,.05f);return mx(d,-mx(r-.41f,-(q.x-.055f)));', CO+'float r=len2(q.y,q.z);if(r<.415f)s->mat=r>.345f?M_lite:M_hole;else if(q.x>.0f)LINE(s,r-.480f,1.7f,M_lite);', 'rdisc')
add('core', 'foot_n', 'lite', (.55, 0, 0, .7), CO+'V3 r=rX(q,.30f);float x=fabsf(r.x-.07f)/.12f,y=fabsf(r.y)/.42f,z=fabsf(r.z)/.29f;return (x+y+z-1)*.085f;', CO+'V3 r=rX(q,.30f);float y=r.y/.42f,z=r.z/.29f;float e=fabsf(y)+fabsf(z);s->mat=e<.50f?M_core_w:(y>0?(z>0?M_core_w:M_lite_p):(z>0?M_lite_p:M_lite));', 'core', .7)
# a cargo strap, because it does not fit him
CS = 'float d=loft(p,RS,6,.05f);float t=p.y+1.42f+.16f*p.z;'
add('cstrap', 'shin_n', 'jak', (0, -1.4, 0, 1.0), CS+'return mx(cmax(d-.12f,fabsf(t)-.125f,.03f),-(d-.03f));', CS+'float a=atan2f(p.x,p.z);SEAM(s,fabsf(t)-.08f,1.1f);if(fabsf(a-.62f)<.26f){s->mat=M_steel;INKL(s,(fabsf(a-.62f)-.13f)*.6f,1.5f);}', 'cstrap')
add('ctail', 'shin_n', 'jak', (.55, -1.8, .3, .7), 'V3 q=rZ(rY(sub(p,v3(.52f,-1.80f,.40f)),-.95f),.10f);return cmax(cmax(fabsf(q.x)-.10f,fabsf(q.y)-.34f-.4f*q.x,.02f),fabsf(q.z)-.03f,.01f);', 'V3 q=rZ(rY(sub(p,v3(.52f,-1.80f,.40f)),-.95f),.10f);SEAM(s,fabsf(q.x)-.06f,1.0f);', 'ctail')

# ---- hands: palm + 5 fingers of 3 bones ----
FL = [(.36, .27, .22), (.40, .30, .23), (.37, .28, .22), (.29, .22, .19)]; FR = [.112, .116, .110, .098]; FX = [.26, .087, -.087, -.255]; TL = (.36, .32, .26); HS = 1.10
for s, k in ((1, 'n'), (-1, 'f')):
    m = S_(s)
    add('palm_'+k, 'hand_'+k, 'dark', (0, -.4, 0, .9), m+'float d=cbox(v3(p.x+.02f*p.y,p.y,p.z),v3(0,-.42f,0),v3(.355f-.06f*mx(0,.2f+p.y),.34f,.145f),.08f);d=smin(d,cap(p,v3(0,.05f,0),v3(0,-.25f,0),.16f,.19f),.20f);return smin(d,ell(p,v3(.23f,-.30f,.10f),v3(.16f,.28f,.15f)),.1f);',
        m+'if(p.z<0)for(int i=-1;i<2;i++)SEAM(s,(p.x-i*.17f)*(p.y<-.42f&&p.y>-.66f?1:9),1.3f);', 'hand_'+k)
    for i in range(4):
        for j in range(3):
            r0 = FR[i]*(1 - .07*j) + (.012 if j == 0 else 0); r1 = FR[i]*(1 - .07*(j+1)) + (.012 if j == 0 else 0); Ln = FL[i][j]
            add(f'f{i}{j}_{k}', f'f{i}{j}_{k}', 'dark' if j == 0 else 'skin', (0, -Ln/2, 0, Ln/2 + .2), f'float d=cap(p,v3(0,0,0),v3(0,{-Ln}f,0),{r0:.4f}f,{r1:.4f}f);d=smax(d,fabsf(p.x)-{r0*.90:.4f}f,.03f);return smax(d,-p.z-{r0*.88:.4f}f,.03f);', 'SEAM(s,p.y*(p.z<0?1:9)+.0f,1.2f);' if j else '', f'f{i}_{k}')
    for j in range(3):
        r0 = .142 - .014*j; Ln = TL[j]; add(f't{j}_{k}', f't{j}_{k}', 'dark' if j == 0 else 'skin', (0, -Ln/2, 0, Ln/2 + .22), f'float d=cap(p,v3(0,0,0),v3(0,{-Ln}f,0),{r0:.4f}f,{r0-.014:.4f}f);return smax(d,fabsf(p.z)-{r0*.86:.4f}f,.03f);', '', f't_{k}')

# ---- red line ----
add('coil', 'coil', 'red', (0, -.7, 0, 1.4), 'float d=9;for(int i=0;i<5;i++){V3 q=rZ(rY(v3(p.x,p.y+.72f+.03f*(i%3),p.z-.10f*(i-2)),.10f*(i-2)),.07f*((i*3)%5-2));float e=len2(q.x/.50f,q.y/.78f);float r=(e-1)*.56f;d=mn(d,len2(r,q.z)-.062f);}return d;', '', 'coil', .6)
add('cab0', 'world', 'red', (0, 8, 0, 10), 'return cable(p,0)-.062f;', '', 'cab0', .9)
add('cab1', 'world', 'red', (0, 8, 0, 10), 'return cable(p,1)-.055f;', '', 'cab1', .9)
add('loop', 'loop', 'red', (0, 0, 0, 1.6), 'float e=len2(p.x/1.15f,p.z/1.15f);return len2((e-1)*1.15f,p.y)-.055f;', '', 'loop', .8)
add('rock', 'root', 'gra', (.4, 1.2, 3.0, 3.6), 'static const float K[]={1.1f,0, 1.5f,1.1f, 1.9f,2.35f, 2.6f,2.75f, 4.6f,2.85f, 5.3f,2.2f, 5.6f,.9f, 5.9f,0};return cmax(poly(p.z,p.y,K,8),fabsf(p.x-.6f)-1.7f,.30f);', '', 'rock')

# ==================== skeleton ====================
FIN_ = {'fist': ([(82, 88, 50)]*4, [3, 1, -1, -3], ((48, 30), 44, 30)), 'open': ([(12, 16, 12), (6, 12, 10), (10, 14, 12), (18, 20, 16)], [12, 3, -6, -16], ((14, 62), 12, 10)), 'relax': ([(24, 32, 22), (32, 40, 26), (40, 44, 30), (48, 48, 32)], [6, 2, -3, -8], ((24, 46), 20, 18)),
        'point': ([(6, 8, 6), (70, 80, 50), (78, 84, 50), (80, 84, 50)], [3, 1, -1, -3], ((50, 34), 40, 30)), 'two': ([(6, 8, 6), (4, 8, 6), (78, 84, 50), (80, 84, 50)], [5, 0, -1, -3], ((50, 30), 44, 36)), 'belt': ([(18, 22, 16), (22, 26, 18), (27, 30, 20), (34, 34, 22)], [7, 2, -3, -9], ((30, 34), 10, 10)),
        'grip': ([(58, 74, 44), (62, 76, 46), (66, 78, 46), (70, 78, 46)], [4, 1, -1, -4], ((34, 46), 36, 30))}
def pose(yaw=-40, tilt=0, lean=(0, 0, 0), root=(0, 0, 0), hips=(0, 8.3, 0), pel=(0, 0, 0), waist=(0, 0, 0), chest=(0, 0, 0), head=(0, 0, 0), hand_n=((2.2, 7.5, 0), ((0, 1, 0), (0, 0, -1))), hand_f=((-2.2, 7.5, 0), ((0, 1, 0), (0, 0, -1))), elb_n=(.6, -.3, -1), elb_f=(-.6, -.3, -1), curl_n='relax', curl_f='relax',
         foot_n=((.7, 1.05, 0), (0, 12, 0)), foot_f=((-.7, 1.05, 0), (0, -12, 0)), knee_n=(.15, 0, 1), knee_f=(-.15, 0, 1), lift_n=(0, 0), lift_f=(0, 0), face='smirk', face_rot=0, rock=False, hoff=(0, 0, 0), loop=None, coil=(0, 0, 0), cab=((-.40, -.95, .45), (-2.3, -1.3, .8), (-2.6, -2.6, .4)), wind=(0, 0), hide=()):
    """Angles in degrees. Hands: (wrist position in the root frame, frame (direction of the forearm end, palm normal)). Returns bones, U, extras."""
    B = {}; Q = rot(z=tilt) @ rot(y=yaw) @ rot(*lean); o = np.array(root, float); W = lambda p: o + Q @ np.array(p, float); v = lambda *a: np.array(a, float)
    B['world'] = (np.zeros(3), np.eye(3), 1); B['root'] = (o, Q, 1); at = lambda b, p: B[b][0] + B[b][1] @ v(*p)*B[b][2]
    Rp = Q @ rot(*pel); op = W(hips); B['pelvis'] = (op, Rp, 1)
    Rw = Rp @ rot(*[a*.5 for a in waist]); ow = op + Rp @ v(0, .78, 0); B['waist'] = (ow, Rw, 1)
    Rc = Rp @ rot(*waist) @ rot(*chest); oc = ow + Rw @ v(0, .70, 0); B['chest'] = (oc, Rc, 1)
    on = oc + Rc @ v(0, 2.80, .02); Rh = Q @ rot(*head); oh = on + Rc @ v(0, .42, .12) + Rh @ v(0, .12, .04) + Q @ v(*hoff); B['head'] = (oh, Rh, 1); B['neck'] = (on, frame(oh - on, Rh @ v(0, 0, 1)), 1)
    for s, k, hand, el, cu, lf in ((1, 'n', hand_n, elb_n, curl_n, lift_n), (-1, 'f', hand_f, elb_f, curl_f, lift_f)):
        sh = oc + Rc @ v(s*(1.46 + lf[0]), 2.20 + lf[1], -.03); w = W(hand[0]); Rhd = Q @ frame(*hand[1])
        el_, w, hv = ik(sh, w, 2.75, 2.50, Q @ v(*el)); B['uarm_'+k] = (sh, frame(sh - el_, -hv), 1); B['farm_'+k] = (el_, frame(el_ - w, -hv), 1); B['hand_'+k] = (w, Rhd, HS)
        cs, sp, th = FIN_[cu]
        for i in range(4):
            q = v(s*FX[i], -.74 + (.03 if i in (0, 3) else 0), .0); R = rot(z=s*sp[i]); ps = w + Rhd @ q*HS
            for j in range(3):
                R = R @ rot(x=-cs[i][j]); B[f'f{i}{j}_{k}'] = (ps, Rhd @ R, HS); ps = ps + Rhd @ R @ v(0, -FL[i][j], 0)*HS
        R = rot(z=s*th[0][1]) @ rot(x=-th[0][0]); ps = w + Rhd @ v(s*.27, -.20, .07)*HS
        for j in range(3):
            if j: R = R @ rot(x=-th[j]*.5) @ rot(z=-s*th[j])
            B[f't{j}_{k}'] = (ps, Rhd @ R, HS); ps = ps + Rhd @ R @ v(0, -TL[j], 0)*HS
    for s, k, ft, kh in ((1, 'n', foot_n, knee_n), (-1, 'f', foot_f, knee_f)):
        hj = op + Rp @ v(s*.52, -.12, 0); kn, an, kv = ik(hj, W(ft[0]), 3.80, 3.55, Q @ v(*kh)); B['thigh_'+k] = (hj, frame(hj - kn, kv), 1); B['shin_'+k] = (kn, frame(kn - an, kv), 1); B['foot_'+k] = (an, Q @ rot(*ft[1]), 1)
        B['knee_'+k] = (kn, frame(unit(hj - kn) + unit(kn - an), kv), 1)
    c0 = at('pelvis', (-1.0, .42, .30)); B['coil'] = (c0, rot(y=yaw) @ rot(coil[0], -52 + coil[1], coil[2]), 1)
    U = np.zeros(64); hide = list(hide)
    b0 = at('shin_n', cab[0]); b3 = c0 + v(0, -1.35, 0); U[8:20] = np.concatenate([b3, b3 + v(*cab[1]), b0 + v(*cab[2]), b0])
    if loop: B['loop'] = (at('hand_f', loop[0]), rot(*loop[1]), loop[2]); h = at('hand_f', (0, -.75, .12)); U[20:32] = np.concatenate([h, h + v(-.1, -1.4, .2), c0 + v(-1.0, -1.0, .3), c0 + v(0, -.2, .1)])
    else: B['loop'] = (v(0, -50, 0), np.eye(3), 1); hide += ['loop', 'cab1']
    if not rock: hide.append('rock')
    return B, U, dict(hide=hide, face=face, face_rot=face_rot, wind=wind)

STAND = dict(yaw=-47, hips=(-.15, 7.42, -.85), pel=(-3, 6, -6), waist=(-7, 4, 6), chest=(-7, 4, 6), head=(5, 6, -7), foot_n=((.62, 1.18, 2.75), (-20, -12, 0)), foot_f=((-.85, 1.05, -2.35), (0, -30, 0)), knee_f=(-.6, 0, 1), knee_n=(.1, 0, 1), hand_n=((1.62, 8.36, .10), ((.66, .70, -.10), (-.45, .10, -.9))), elb_n=(1, .0, -.8), curl_n='belt')
POSES = dict(
    twirl=lambda: pose(**{**STAND, **dict(hand_f=((-2.2, 11.6, 1.5), ((-.10, -.96, -.25), (.75, .0, -.65))), elb_f=(-.9, -.9, -.3), curl_f='point', loop=((-.25, -1.80, .1), (16, 0, -14), 1.0))}),
    salute=lambda: pose(**{**STAND, **dict(hand_f=((-1.35, 12.75, 1.45), ((-.50, -.84, .10), (.10, .0, -1))), elb_f=(-1, -.5, .2), curl_f='two')}),
    kick=lambda: pose(yaw=-58, tilt=6, hips=(0, 8.2, -.6), pel=(-40, 8, -12), waist=(14, -10, 2), chest=(12, -16, 4), head=(-4, 8, -10), hoff=(.05, .22, .30), hand_n=((3.2, 9.0, -2.9), ((-.45, .30, .85), (.2, -.9, .3))), elb_n=(.4, -.3, -1), curl_n='open', hand_f=((-1.7, 12.6, 2.2), ((.05, -.95, -.35), (.95, .1, -.1))), elb_f=(-1, -.8, .3), curl_f='fist',
        foot_n=((.35, 9.75, 5.9), (-20, -8, 0)), foot_f=((-.5, 5.5, -1.5), (64, 0, 0)), knee_n=(.1, .4, 1), knee_f=(-.3, -.5, 1), face='grin', cab=((-.40, -.95, .45), (-1.4, -2.0, 1.2), (.4, -2.2, .6))),
    bust=lambda: pose(**{**STAND, **dict(yaw=-40, hand_f=((-2.4, 8.6, .8), ((.1, 1, .1), (.8, 0, .2))), elb_f=(-1, -.2, -.6), curl_f='relax')}),
    ledge=lambda: pose(yaw=-46, hips=(-.1, 8.05, -.5), pel=(6, 6, -3), waist=(10, -6, 3), chest=(8, -10, 4), head=(-8, 14, -6), hand_n=((1.1, 8.6, 2.6), ((.1, .5, -.85), (0, -.85, -.4))), elb_n=(.9, -.3, -.4), curl_n='relax',
        hand_f=((-1.62, 8.8, .3), ((-.62, .70, -.20), (.45, .15, -.9))), elb_f=(-1, 0, -.6), curl_f='belt', foot_n=((.75, 3.9, 2.6), (0, 6, 0)), foot_f=((-.62, 1.05, -.95), (0, -26, 0)), knee_n=(.3, .2, 1), rock=True),
)

# ==================== the head: drawn, not modelled. Local units: crown y 0, chin y 257, he looks to the left in three-quarter view ====================
HM = {
 'ink': ['#1d1230']*4, 'skin': ['#e6a672', '#c07a4b', '#8f4d38', '#5f2f30', '#b98f9c'],
 'hair': ['#8ea3e0', '#3d4578', '#282b4e', '#191832', '#6f8fc4'], 'streak': ['#ffffff', '#dcefff', '#9dbde8', '#5c7bb8', '#cfeaff'],
 'eye': ['#ffffff', '#fbf4ea', '#c4b0bd', '#8d7687'], 'iris': ['#ffe58a', '#f0a01e', '#a8560f', '#4a210f'], 'lip': ['#cf8a68', '#a35a42', '#7a3d35', '#4c1f28'], 'brow': ['#3d4578', '#282b4e', '#1b1a36', '#191832'],
 'red': ['#ffa38b', '#e8392f', '#a31730', '#64102e'], 'steel': ['#ffffff', '#cddbed', '#8292b8', '#3f3f68'], 'line_s': ['#5f2f30']*4, 'line_h': ['#121027']*4, 'line_k': ['#5c7bb8']*4, 'lite': ['#ffffff', '#bfeeff', '#22a2ff', '#1262d8'],
}
el = lambda x, y, a, b: [(x + a*math.cos(t*math.pi/8), y + b*math.sin(t*math.pi/8), None, False) for t in range(16)]
HK = dict(r=20, soft=3.0, w=2.5, t1=.40, t2=-.25, th=2)
def strands(c, T, f, ls, w=1.6, mat='line_h'):
    for q in ls: c.ink(q, w, mat=mat, T=T, clip=f, taper=(.2, 0), cover=False)
def head_back(c, T, neck=True):
    """Everything behind the face: tied tail, back of the head, neck."""
    f = c.part('236,150! 262,146 292,160 318,186 336,222! 318,212 306,208! 316,226 318,250! 300,232 282,218! 280,232 272,244! 262,222 246,196 230,176!', 'hair', T=T, cast=(2, 5), sh=['240,176! 270,180 296,196 318,214 336,222! 318,250! 270,250! 230,190!'], dk=['236,184! 262,196 282,218! 272,244! 240,200!'], hi=['262,154! 286,164 304,182 284,172!'], **HK)
    strands(c, T, f, ['244,162 280,172 314,204', '244,170 276,188 304,228'])
    c.part('228,146! 244,140! 254,166! 238,180! 226,168!', 'red', r=6, T=T, w=2.2, cast=(1, 3))
    f = c.part('70,10! 120,-24 190,-22 236,14 258,64 262,112 250,154! 246,176 232,196! 226,190 222,180! 214,200 198,214! 190,190 186,150! 120,60!', 'hair', T=T, sh=['206,60! 236,90 246,130 250,170! 230,200! 190,216! 180,140!'], dk=['206,110! 224,140 226,176 200,214! 186,160!'], hi=['196,-4! 224,14 242,48 220,26!'], **HK)
    strands(c, T, f, ['176,4 226,40 244,96 240,146', '180,30 214,72 226,120 226,170', '176,60 200,110 206,160 204,196'])
def neck(c, T):
    f = c.part('114,214! 120,262 112,306 98,350! 220,350! 208,300 202,250 202,190!', 'skin', flat=True, T=T, w=2.6)
    c.shade('110,240! 150,250 190,214 206,180! 240,180! 240,360! 176,360! 170,320 150,292 116,284!', 2, clip=f, T=T); c.shade('116,246! 150,250 186,226 206,200! 212,240 196,262 160,276 118,272!', 3, clip=f, T=T)
    c.ink('198,232 180,286 150,336', 2.0, T=T, mat='line_s'); c.ink('130,300 134,318 130,334', 1.8, T=T, mat='line_s'); c.ink('112,338 132,346 150,344', 1.6, T=T, mat='line_s')
def head(c, T, mood='smirk'):
    face = '62,60 48,90 42,118 48,138 42,158 44,182 51,206 57,228 64,246 76,257 96,260 114,256 138,242 164,222 186,198! 198,176 204,152 206,130 206,96 190,46 150,16 100,18'
    f = c.part(face, 'skin', flat=True, w=2.9, T=T); S = lambda p, t=2: c.shade(p, t, clip=f, T=T)
    # planes: the side of the face turns away from the light
    S('214,60! 178,84 172,120 176,146 170,166 158,184 150,200 142,220 122,240 108,250 112,266! 230,266!'); S('216,150! 200,166 190,190 160,220 130,242 112,262! 230,266!', 3)
    S('86,140 90,154 89,168 95,180 97,190 88,188 80,176 80,156')                                        # side of the nose
    S('63,192! 72,198 86,199 100,195! 95,206 82,210 70,205')                                                  # under the nose
    S('96,134 108,130 134,128 158,136 162,146! 150,142 128,134 108,138 100,148'); S('82,138 68,132 50,134 46,146! 60,140 74,142 84,150')   # sockets
    c.fill('112,170! 128,175 146,170 160,158! 156,172 140,183 122,183!', 'skin', 0, clip=f, T=T); c.fill('86,241 96,238 108,239 98,246', 'skin', 0, clip=f, T=T)
    # hair throws a shadow on the forehead
    S('30,40! 40,112 58,104 66,112 84,96 100,110 120,92 150,86 176,96 186,130! 230,130! 220,20! 100,0!')
    n = '106,152! 116,143.5 131,139.5 146,141 156,147! 146,154.5 131,158 116,156.5'; r = '53,149! 60,142.5 68,140.5 76,143.5 82,152! 75,157 66,158 58,155'
    if mood == 'grin': n = '108,152! 118,142 132,138 146,140 155,147! 145,152 131,153 117,154'; r = '54,146! 60,139 68,137.5 76,142 82,151! 74,153 66,153 58,151'
    for e, (ix, iy, rx, ry), up in ((n, (125, 147, 11, 13), '102,155,.5 109,147,1.5 119,141,2.3 132,138,2.6 146,139.5,2.6 157,146,2.0 163,151,.4'), (r, (65.5, 147, 8, 13), '49,148,.6 56,143.5,1.9 67,139.5,2.4 76,142,2.1 82,150,1.2 84,155,.4')):
        g = c.part(e, 'eye', flat=True, w=0, T=T); c.fill(el(ix, iy, rx+1.6, ry+1.6), 'ink', clip=g, T=T); c.fill(el(ix, iy, rx, ry), 'iris', 1, clip=g, T=T)
        c.fill([(ix-rx-1, iy-ry, None, True), (ix+rx+1, iy-ry, None, True), (ix+rx+1, iy-1, None, False), (ix, iy-4, None, False), (ix-rx-1, iy-1, None, False)], 'iris', 2, clip=c._mask_full(el(ix, iy, rx, ry), T) & g, T=T)
        c.fill(el(ix, iy+.5, rx*.42, ry*.42), 'ink', clip=g, T=T); c.fill(el(ix-rx*.42, iy-ry*.30, rx*.28, ry*.24), 'eye', 0, clip=g, T=T); c.fill(el(ix+rx*.35, iy+ry*.45, rx*.20, ry*.16), 'iris', 0, clip=g, T=T)
        c.shade([(q[0], q[1], None, q[3]) for q in pts(e)][:5] + [(q[0], q[1]+4.5, None, False) for q in pts(e)[1:4]][::-1], 2, clip=g, T=T); c.ink(up, 2.7, taper=None, T=T)
    c.ink('110,136,.4 128,130,1 148,133,.7', 1.6, mat='line_s', T=T); c.ink('118,159 131,162 146,157', 1.5, mat='line_s', T=T); c.ink('58,158 66,161 74,159', 1.4, mat='line_s', T=T)
    # brows: ours goes up, the other stays down. An old cut runs through the raised one
    c.fill('95,127! 104,110 124,97 146,94 174,110! 150,104 130,107 112,117 102,130!', 'brow', 2, T=T); c.fill('90,143! 80,132 62,125 41,126! 43,134 62,134 78,140 88,149!', 'brow', 2, T=T); c.fill('151,88! 157,88! 150,110! 144,110!', 'skin', 1, clip=f, T=T); c.ink('152,87,.6 146,112,1', 1.1, mat='line_s', T=T, taper=None)
    # nose
    c.ink('84,144,.2 79,156,.7 69,171,1.0 61,181,1.2 60.5,187,1.2 66,193,1.1 74,194,.5', 2.0, T=T, taper=None); c.ink('93,182,.4 97,188,1.1 95,195,1.1 88,197,.6', 1.9, T=T, taper=None); c.fill('76,164 78,160 73,176 66,186 65,182', 'skin', 0, T=T); c.ink('77,197 83,194.5 89,197.5', 2.0, T=T)
    c.ink('92,126,.6 89,134,1', 1.4, mat='line_s', T=T)
    if mood == 'grin':
        g = c.part('62,215! 82,216 106,210 130,196! 131,208 122,223 104,231 84,231 69,225', 'ink', flat=True, w=0, T=T); c.fill('58,214! 82,216 106,210 132,195! 131,206 108,221 84,225 66,221', 'eye', 0, clip=g, T=T)
        c.ink('57,212,.7 63,215,1.2 82,216.5,1 106,210.5,1.1 130,196,1.5 136,189,.6', 2.3, taper=None, T=T); c.ink('63,217 70,226 84,232 104,232 122,224 131,208', 1.7, T=T, taper=None); c.ink('140,182 146,196 140,212', 1.7, mat='line_s', T=T); S('74,237 90,240 106,236 94,245 82,244')
    else:
        c.fill('68,221! 84,219 106,217 118,212! 110,224 95,228 78,227', 'lip', 1, clip=f, T=T); c.fill('78,223 90,223 100,221 91,226', 'lip', 0, clip=f, T=T)
        c.ink('60,221,.6 67,219,1.1 78,216.5,1.0 88,218,1.1 106,214.5,1.1 123,205,1.6 130,197,.7', 2.3, taper=None, T=T); c.ink('134,189 140,200 136,212', 1.7, mat='line_s', T=T); S('73,232 88,235 102,231 93,239 81,239')
    c.ink('84,248 90,245 97,247', 1.2, mat='line_s', T=T)
def ear(c, T):
    g = c.part('198,136! 200,124 212,118 224,126 226,146 218,168 208,184 198,180!', 'skin', flat=True, w=2.4, T=T); c.shade('204,130 216,126 220,142 212,162 206,174 200,170! 206,152', 2, clip=g, T=T); c.shade('206,140 214,138 212,152 205,162', 3, clip=g, T=T); c.ink('204,132 214,126 220,138 214,156', 1.6, mat='line_s', T=T)
    c.part(el(207, 183, 4.2, 4.2), 'steel', r=3, w=1.9, T=T)
def hair_front(c, T):
    """Swept over from a parting on our side: heavy over the far brow, loose on top, one lock burnt white by the star."""
    f = c.part('186,34! 214,50 230,86 230,112! 222,106 214,104! 218,126 212,142! 204,128 198,116! 198,146 192,168! 184,146 178,112 172,70!', 'hair', cast=(-2, 6), T=T, sh=['206,60! 222,84 230,112! 210,146! 190,170! 182,120 186,90!'], dk=['196,96! 204,120 192,168! 184,140!'], **HK); strands(c, T, f, ['196,52 212,82 218,106', '188,62 200,98 206,126', '182,76 190,116 192,150'])
    f = c.part('176,52! 150,30 104,30 66,48 38,80 22,118! 40,106 54,100! 46,118 46,132! 64,112 80,98! 78,112 82,126! 98,104 122,84 150,76 184,78!', 'hair', cast=(3, 7), T=T, sh=['176,60! 140,58 100,68 70,84 48,104 22,118! 46,136! 82,130! 130,90 184,82!'], dk=['150,72! 116,80 92,96 82,126! 70,110 96,84!'], hi=['140,36! 108,38 78,52 60,70! 82,60 110,48!'], **HK); strands(c, T, f, ['168,56 120,48 76,70 42,104', '170,62 126,64 84,90 62,114', '172,68 136,74 100,94'])
    f = c.part('184,58! 186,26 170,-6 140,-28 104,-36 72,-28! 84,-20 90,-14! 62,-14 38,4 22,34! 38,28 50,26! 34,46 28,72! 48,54 78,42 112,40 150,48!', 'hair', cast=(1, 7), T=T, sh=['184,60! 170,36 140,24 106,26 74,34 50,48 28,72! 28,60! 60,30 100,14 140,14 166,30!', '90,-14! 62,-8 40,8 22,34! 42,18 66,4!'], dk=['176,56! 150,40 120,34 90,38 110,30 150,34!'], hi=['132,-18! 108,-24 90,-22! 108,-16 126,-8 146,8 150,2!'], **HK); strands(c, T, f, ['178,40 150,4 116,-14 88,-20', '176,46 136,18 92,14 50,34', '90,-12 74,-6 52,12'])
    f = c.part('168,40! 176,12 192,-12 214,-28 240,-34! 232,-24 230,-14! 240,-14 252,-8! 230,2 214,16 206,36!', 'hair', cast=(1, 4), T=T, sh=['176,40! 190,14 208,-4 228,-14! 254,-8! 226,4 210,36!'], **HK); strands(c, T, f, ['180,34 194,4 218,-20 236,-32'])
    f = c.part('172,62! 168,38 178,14 200,0 228,4 250,22 264,48 272,74 288,94! 274,96 262,90! 268,108 266,124! 254,116 244,104! 246,118 240,132! 228,118 218,102 206,92 190,88!', 'hair', cast=(-1, 6), T=T, sh=['186,74! 194,52 212,40 232,48 248,68 258,84 288,94! 270,128! 244,134! 222,112! 190,90!'], dk=['194,82! 204,66 218,66 232,82 244,104! 246,134! 226,118!'], hi=['190,24! 204,14 222,17 238,32 218,25 202,30 192,42!'], **HK); strands(c, T, f, ['178,52 192,26 214,18 238,38 256,68 278,92', '182,60 200,42 222,48 242,76 260,112', '188,70 204,60 222,80 238,118'])
    f = c.part('170,58! 150,44 122,46 98,62 84,90 82,122 90,150! 94,128 104,112! 104,124 110,136! 114,108 128,86 150,74 178,76!', 'streak', cast=(4, 7), r=13, soft=2.2, w=2.5, T=T, t1=.40, t2=-.25, th=2, sh=['172,64! 146,62 122,72 106,96 96,124 90,150! 110,140! 124,96 178,80!'], hi=['140,50! 116,58 98,78 92,98! 104,80 122,64!']); strands(c, T, f, ['164,62 130,62 106,86 96,118', '168,68 138,72 118,96 110,124'], mat='line_k')
def draw_head(c, T, mood='smirk'):
    head_back(c, T); neck(c, T); head(c, T, mood); ear(c, T); hair_front(c, T)

# ==================== blue fire: drawn, flat layers, no blur ====================
FM = {'ink': ['#1d1230']*4, 'fire': ['#ffffff', '#b9e8ff', '#1f94ff', '#1560d0']}
def tongues(c, T, spines, layers=((1.22, 3), (1.0, 2), (.62, 1), (.28, 0))):
    """Bent tapering tongues, one flat layer inside the other. Spine points carry the width."""
    Q = [curve(p, n=14) for p in spines]
    for k, tone in layers:
        for q in Q:
            r = q.copy(); n = len(r); m = max(4, int(n*(1.0 if k >= 1 else .50 + .5*k))); r = r[:m].copy(); r[:, 2] *= k*(np.clip((1 - np.linspace(0, 1, m))*4, 0, 1)**.8 if k < 1 else 1); c.fill(stroke(r), 'fire', tone, T=T)
def fire(p, W, H, k, ss=3, kind='rest'):
    """The jet out of the heel on its own layer, behind the figure. Local: x = out of the nozzle, 100 = one unit."""
    B = p[0]; o, R, _ = B['foot_n']; at = lambda q: np.array(MODEL.project(o + R @ np.array(q, float))); a = np.array([0, -.50, -.80]); d = np.array([0, -math.cos(1.66), -math.sin(1.66)]); m, e = at(a + d*.50), at(a + d*1.5); r = math.degrees(math.atan2(*(e - m)[::-1])); c = Canvas(W, H, 1, 0, 0, ss, 1, FM); T = Map.at(*m, r, k/100)
    up = 1 if math.cos(math.radians(r)) < 0 else -1          # which side of the jet is up in the picture
    f = lambda s_: ' '.join(','.join([t.split(',')[0], str(float(t.split(',')[1])*up)] + t.split(',')[2:]) for t in s_.split())
    lo, hi_ = (np.array(MODEL.project(B['shin_n'][0] + B['shin_n'][1] @ np.array([0, y, 0]))) for y in (-3.4, -.5)); r2 = math.degrees(math.atan2(*(hi_ - lo)[::-1])); A = Map.at(*lo, r2, k/100)          # x = up the shin, y = to the right of it
    if kind == 'rest':
        L1 = ['-30,-20,90 40,-62,64 110,-96,42 170,-150,18 206,-214,0', '60,-20,96 140,-60,70 220,-74,44 290,-116,18 352,-150,0', '-60,-60,60 -40,-120,44 6,-160,26 34,-214,0', '150,20,100 250,70,70 330,104,42 400,170,18 440,190,0', '60,40,90 150,110,64 230,170,40 286,250,16 318,262,0']
        L2 = ['-10,-20,70 50,-56,46 104,-84,26 146,-124,0', '80,-20,76 150,-54,48 214,-64,26 268,-94,0', '-56,-56,40 -34,-104,26 -4,-134,0', '160,20,80 250,64,48 320,96,24 372,136,0', '70,40,70 150,104,42 214,150,22 256,204,0']
        tongues(c, A, L1, ((1.14, 3), (1.0, 2))); tongues(c, A, L2, ((.72, 1),))
        core = '-20,0,62 40,0,66 110,10,50 170,34,28 214,78,0'
        tongues(c, T, [f('-10,12,46 40,26,46 90,56,30 124,104,10 128,140,0'), f('-10,-14,40 70,-20,36 150,-10,24 230,14,10 268,44,0'), core], ((1.2, 3), (1.0, 2))); tongues(c, T, [f('-10,12,34 36,24,32 74,48,16 96,78,0'), f('-10,-12,26 60,-18,22 130,-10,10 170,0,0'), core], ((.62, 1),)); tongues(c, T, [core], ((.30, 0),))
        for q in ('250,84,13 272,100,9 284,124,0', '150,140,11 162,160,7 164,180,0'): c.fill(stroke(curve(f(q))), 'fire', 2, T=T)
    else:
        core = '-30,0,76 60,3,92 180,-4,84 320,8,54 450,-6,26 570,4,0'
        tongues(c, T, [f('0,20,50 100,50,56 200,54,44 300,92,22 352,136,0'), f('0,-20,50 120,-46,54 230,-44,38 330,-70,18 410,-64,0'), core, f('220,30,6 290,44,30 360,36,20 420,62,0')], ((1.2, 3), (1.0, 2))); tongues(c, T, [f('0,20,40 100,46,40 190,50,24 250,70,0'), f('0,-20,40 110,-44,36 220,-42,18 290,-54,0'), core], ((.62, 1),)); tongues(c, T, [core], ((.28, 0),))
        for q in ('440,60,16 480,72,11 520,66,0', '500,-46,14 540,-54,9 580,-50,0'): c.fill(stroke(curve(f(q))), 'fire', 2, T=T)
    return shrink(full(c), ss)

# ==================== picture ====================
class Solid(Model):
    """The same renderer, but it also hands out the depth, so that the drawn head can be laid between the parts."""
    def deep(self, W, H, eye, target, focal, bones, mats, u=(), hide=(), ss=3, lw=1.0, light=(-.52, .70, .50), rim=(.85, .25, -.45), shadows=True, center=None):
        w, h = W*ss, H*ss; eye = np.array(eye, float); t = np.array(target, float); b = eye - t; b /= np.linalg.norm(b); r = np.cross([0, 1, 0], b); r /= np.linalg.norm(r); up = np.cross(b, r)
        cx, cy = center or (W/2, H/2); cam = np.array([*eye, focal*ss, cx*ss, cy*ss, *r, *up, *b], np.float32); B = np.zeros((len(self.bones), 13), np.float32)
        for i, n in enumerate(self.bones): o, R, s = bones[n]; B[i, :3] = o; B[i, 3:12] = np.asarray(R).reshape(9); B[i, 12] = s
        vis = np.array([not any(p['name'].startswith(q) for q in hide) for p in self.parts], np.uint8); uu = np.zeros(64, np.float32); uu[:len(u)] = u; Mt = np.zeros((len(self.mats), 18), np.float32); hx = lambda c: [int(c[k:k+2], 16) for k in (1, 3, 5)]
        for i, m in enumerate(self.mats): d = mats[m]; Mt[i] = [d.get('type', 0), *hx(d['lit']), *hx(d.get('sh', d['lit'])), *hx(d.get('deep', d.get('sh', d['lit']))), *hx(d.get('hi', d['lit'])), *hx(d.get('line', d.get('deep', d['lit']))), d.get('th', .16), d.get('hith', 2)]
        out = np.zeros((h, w, 4), np.uint8); Z = np.zeros((h, w), np.float32); Ld = np.array([*light, *rim], np.float32); f = lambda a, t=ctypes.c_float: a.ctypes.data_as(ctypes.POINTER(t))
        self.lib.render(w, h, f(cam), f(B), f(vis, ctypes.c_uint8), f(uu), f(Mt), len(self.mats), ctypes.c_float(ss), ctypes.c_float(lw), f(Ld), int(shadows), f(out, ctypes.c_uint8), f(Z))
        self.cam = (eye, r, up, b, focal, cx, cy); return out, Z
MODEL = None
def shrink(a, ss, m=None):
    """Average down; m = optional mask that becomes part of the alpha."""
    H, W = a.shape[0]//ss, a.shape[1]//ss; al = a[..., 3:].astype(np.float32); al = al if m is None else al*m[..., None]; c = (a[..., :3]*al).reshape(H, ss, W, ss, 3).mean((1, 3)); a4 = al.reshape(H, ss, W, ss, 1).mean((1, 3))
    return Image.fromarray(np.concatenate([np.where(a4 > 0, c/np.maximum(a4, 1e-3), 0), a4], 2).round().clip(0, 255).astype(np.uint8), 'RGBA')
def full(c):
    """A drawn canvas at its full inner size as RGBA."""
    col = np.zeros((len(c.names), 5, 3), np.uint8); col[0] = INK
    for i, n in enumerate(c.names[1:], 1): v = [hexc(q) for q in c.mats[n]]; v += [v[-1]]*(5 - len(v)); col[i] = v[:5]
    out = np.zeros((c.H, c.W, 4), np.uint8); out[c.cov, :3] = col[c.mat[c.cov], c.tone[c.cov]]; out[c.cov, 3] = 255; return out
def shot(p, W, H, k, center, ss=3, lw=None, target=(0, 8, 0), eye_d=34, eye_y=2.0, with_head=True, hide=(), shadows=True, black=False):
    """k = px per unit at the target. Body and drawn head, sorted by depth. Returns RGBA picture; MODEL.project() gives picture points afterwards."""
    global MODEL
    MODEL = MODEL or Solid(PARTS, CONST); B, U, X = p; lw = lw or k/57; t = np.array(target, float); e = t + np.array([0, eye_y, eye_d]); d = np.linalg.norm(e - t)
    a, Z = MODEL.deep(W, H, e, t, k*d, B, MATS, U, tuple(X['hide']) + tuple(hide), ss, lw, center=center, shadows=shadows)
    for m in ('jak', 'jak2', 'trs', 'lea', 'dark', 'shirt'):          # a highlight is a shape, never a speck
        h = (a[..., :3] == hexc(MATS[m]['hi'])).all(-1); lb, n = ndi.label(h)
        if n: sz = np.bincount(lb.ravel()); sm = sz < (5.5*lw*ss)**2; sm[0] = False; a[sm[lb], :3] = hexc(MATS[m]['lit'])
    if with_head:
        o, R, _ = B['head']; pr = lambda q: np.array(MODEL.project(o + R @ np.array(q, float))); c0, c1, m = pr((0, .1, 0)), pr((0, 2.3, 0)), pr((0, 1.26, 0)); r = math.degrees(math.atan2(c1[0] - c0[0], c0[1] - c1[1])) + X['face_rot']; kk = k*d/np.linalg.norm(o + R @ np.array([0, 1.2, 0]) - e)
        c = Canvas(W, H, 1, 0, 0, ss, lw*1.02, HM); q = Map.at(*m, r, kk*2.36/257) @ Map.at(-140, -126); draw_head(c, q, X['face']); c.rimlight(2.0); h = full(c); back = c.outline(5.6)
        z0 = np.linalg.norm(B['neck'][0] + np.array([0, .4, 0]) - e); dm = (a[..., :3] == (255, 0, 254)).all(-1); a[dm, :3] = hexc(MATS['skin']['deep']); f = (Z < z0 - .12) & ~ndi.binary_dilation(ndi.binary_closing(np.pad(dm, 40), iterations=int(5*lw*ss))[40:-40, 40:-40], iterations=int(2.2*lw*ss)); ink = (a[..., :3] == INK).all(-1) & (a[..., 3] > 0); n = max(1, int(1.4*lw*ss)); f |= ndi.binary_dilation(f, iterations=n) & ink & (Z < 1e8)
        g = np.zeros_like(a); g[back] = (*INK, 255); m1 = a[..., 3] > 0; g[m1] = a[m1]; m2 = c.cov & ~f; g[m2] = h[m2]; a = g
    if black: a[..., :3] = INK
    return shrink(a, ss)

# ==================== the sheet ====================
FONT = ROOT + '/game/assets/fonts/'; SW, SH_ = 1500, 1125
KEY = open(os.path.abspath(__file__)).read().split('# ==================== the sheet')[0]
def view(name, k, W, H, center, ss=3, lw=None, kind='rest', target=None, eye_d=34, eye_y=2.0):
    """One pose with its fire: (figure without fire, figure with fire). Kept on disk until the drawing changes. target = (bone, offset in the picture's axes) or a point."""
    import hashlib
    h = hashlib.md5((KEY + repr((name, k, W, H, center, ss, lw, kind, target, eye_d, eye_y))).encode()).hexdigest()[:10]; f = [f'{WORK}/v_{h}_{i}.png' for i in (0, 1)]
    if not os.path.exists(f[1]):
        p = POSES[name](); t = (0, 8, 0) if target is None else tuple(p[0][target[0]][0] + np.array(target[1])) if isinstance(target[0], str) else target
        im = shot(p, W, H, k, center, ss, lw, target=t, eye_d=eye_d, eye_y=eye_y); a = fire(p, W, H, k, ss, kind) if kind else Image.new('RGBA', (W, H)); a.alpha_composite(im); im.save(f[0]); a.save(f[1]); print('drew', name, k, flush=True)
    return Image.open(f[0]).convert('RGBA'), Image.open(f[1]).convert('RGBA')
def dark(im): q = np.array(im); q[..., :3] = INK; return Image.fromarray(q)
def fit(im, h): b = im.getbbox(); q = im.crop(b); return q.resize((max(1, round(q.width*h/q.height)), h), Image.LANCZOS)
def grey(im): q = np.array(im).astype(float); q[..., :3] = (q[..., :3] @ [.2126, .7152, .0722])[..., None]; return Image.fromarray(q.round().astype(np.uint8))
def panel(sh, x, y, w, h, draw, paint):
    """A framed picture. paint(d) draws the ground on a double-size sheet, draw = the figure layer."""
    b = Image.new('RGBA', (w*2, h*2)); paint(ImageDraw.Draw(b)); b = b.resize((w, h), Image.LANCZOS); b.alpha_composite(draw); sh.paste(b, (x, y)); ImageDraw.Draw(sh).rectangle((x-3, y-3, x+w+2, y+h+2), outline=INK, width=6)
def sheet():
    sh = Image.new('RGBA', (SW, SH_), hexc('#cfe7ea')); d = ImageDraw.Draw(sh); d.rectangle((0, 1012, SW, SH_), fill=hexc('#b5d2d8'))
    D = lambda k: ImageFont.truetype(FONT + 'SundertowDisplay.ttf', k); S = lambda k: ImageFont.truetype(FONT + 'Inter-SemiBold.otf', k)
    title = lambda t, x, y, k=30: d.text((x, y), t, font=D(k), fill=INK, anchor='ls'); note = lambda t, x, y, k=21, a='ls': d.text((x, y), t, font=S(k), fill=INK, anchor=a)
    k = 57.6; W, H = 720, 1100; im, al = view('salute', k, W, H, (400, 560)); b = im.getbbox(); print('hero', b, im.size); ox, oy = 320 - (b[0]+b[2])//2, 1072 - b[3]
    e = Image.new('L', (SW*2, SH_*2)); ImageDraw.Draw(e).ellipse((110*2, 1008*2, 640*2, 1084*2), fill=255); sh.paste(Image.new('RGBA', (SW, SH_), hexc('#8fb4bd')), (0, 0), e.resize((SW, SH_), Image.LANCZOS)); sh.alpha_composite(al.crop((max(0, -ox), max(0, -oy), W, H)), (max(0, ox), max(0, oy)))
    q = im.crop(b); q.save(WORK + '/hero_raw.png'); f = al.crop(al.getbbox()); r = 900/f.height; f.resize((round(f.width*r), round(f.height*r)), Image.LANCZOS).save(OUT + '/skip_a_figure.png')
    # face
    x, y, w, h = 690, 196, 392, 410; im2 = view('bust', 102, w, h, (w*.5, h*.5), 3, 1.25, None, ('head', (.12, .80, 0)), 30, 1.0)[1]
    def sky(g): g.rectangle((0, 0, 9999, 9999), fill=hexc('#b3c0ec')); g.ellipse((300, -190, 1100, 610), fill=hexc('#ccd6f6')); g.ellipse((330, -160, 1070, 580), fill=hexc('#dde5fb')); g.ellipse((560, 60, 660, 150), fill=hexc('#ccd6f6')); g.ellipse((420, 250, 480, 304), fill=hexc('#ccd6f6')); g.ellipse((-500, 330, 1500, 700), outline=hexc('#f1f5ff'), width=5)
    panel(sh, x, y, w, h, im2, sky)
    # black and small
    bl = fit(dark(im), 404); sh.alpha_composite(bl, (1128, 198))
    for i, (t, q) in enumerate((('colour', al), ('grey', grey(al)), ('black', dark(im)))): q = q.crop(b); q = q.resize((round(q.width*64/q.height), 64), Image.LANCZOS); sh.alpha_composite(q, (1410 - q.width//2, 214 + 118*i)); note(t, 1410, 304 + 118*i, 19, 'ms')
    # action
    x, y, w, h = 690, 672, 446, 384; a3 = view('kick', 28.5, w, h, (w*.635, h*.60), 3, .68, 'jet')[1]
    def sky2(g): g.rectangle((0, 0, 9999, 9999), fill=hexc('#bccaf0')); g.ellipse((430, 330, 1330, 1230), fill=hexc('#d3dcf8')); g.ellipse((455, 355, 1305, 1205), fill=hexc('#e3eafc')); g.ellipse((120, 560, 1640, 860), outline=hexc('#f4f7ff'), width=6); [g.polygon([(420+a, 470+b_), (980, 480+b_), (980, 486+b_)], fill=hexc('#eef3ff')) for a, b_ in ((60, -60), (0, 40), (120, 150))]
    panel(sh, x, y, w, h, a3, sky2)
    # the relic
    x, y, w, h = 1172, 672, 288, 384; f4 = view('salute', 66, w, h, (w*.5, h*.5), 3, 1.0, 'rest', (-1.9, 2.0, 0))[1]
    panel(sh, x, y, w, h, f4, lambda g: (g.rectangle((0, 0, 9999, 9999), fill=hexc('#7f8fd0')), g.ellipse((-260, 180, 760, 1200), fill=hexc('#94a3dd')), g.ellipse((-300, 420, 800, 640), outline=hexc('#b7c4f0'), width=5)))
    title('A: RELIC HUNTER', 48, 96, 66); note('Skip. Hero, acrobat, light weight. Concept drawing, not a game model.', 51, 134, 23)
    title('UP CLOSE', 688, 180); title('IN BLACK', 1128, 180); title('64 PX', 1362, 180); title('ROCKET HEEL', 688, 656); title('THE RELIC', 1170, 656)
    note('He found the boot on a dead moon. It does not fit. It chose him anyway.', 690, 1092, 22)
    sh.convert('RGB').save(OUT + '/skip_a.png')
if __name__ == '__main__' and sys.argv[1:2] == ['thumbs']:
    k = 30; ims = []
    for n in sys.argv[2].split(','):
        im = shot(POSES[n](), 460, 600, k, (250, 330), ss=2, shadows=False, black='black' in sys.argv)
        ims.append(im)
    s = Image.new('RGBA', (460*len(ims), 600), (207, 231, 234, 255))
    for i, im in enumerate(ims): s.alpha_composite(im, (460*i, 0))
    s.convert('RGB').save(WORK + '/thumbs.png')

if __name__ == '__main__' and sys.argv[1:2] == ['head']:
    mood = (sys.argv[2:] or ['smirk'])[0]; c = Canvas(900, 900, 1, 0, 0, 2, 2.2, HM); draw_head(c, Map.at(150, 130, 0, 2.05), mood); im = Image.new('RGBA', (900, 900), hexc('#cfe7ea')); im.alpha_composite(c.rgba(w=5)); im.convert('RGB').save(WORK + '/head.png')

if __name__ == '__main__' and sys.argv[1:2] == ['work']:
    n = sys.argv[2]; k = float(sys.argv[3]) if len(sys.argv) > 3 else 40; x, y, w, h = [float(q) for q in sys.argv[4].split(',')] if len(sys.argv) > 4 else (-6.5, -1.2, 13, 19); W, H = int(w*k), int(h*k)
    im = shot(POSES[n](), W, H, k, (-x*k, H - (8 - y)*k), ss=2, lw=k/57 if k <= 60 else 1.0 + (k/57 - 1)*.75); b = Image.new('RGBA', im.size, (207, 231, 234, 255)); b.alpha_composite(fire(POSES[n](), W, H, k, 2, 'rest' if n in ('salute', 'twirl', 'ledge') else 'jet')); b.alpha_composite(im); b.convert('RGB').save(f'{WORK}/w_{sys.argv[5] if len(sys.argv) > 5 else n}.png'); print(im.size)

if __name__ == '__main__' and len(sys.argv) == 1: sheet()

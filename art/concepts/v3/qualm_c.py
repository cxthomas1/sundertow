"""Qualm, direction C: THE COLLAPSED STAR. Concept drawing, all by this code, no pictures from outside.
python3 art/concepts/v3/qualm_c.py thumbs | work | sheet | figure          -> out/concepts/v3/qualm_c*.png
python3 art/concepts/v3/qualm_c.py crop OUT x y w h | act OUT              to look closer (figure units)
Her outline: a crescent that leans over the opponent, put through a thin tilted disc of dust like a needle through a ring.
Drawing method (from our own v2 sheets): every form is a Part (shape, hard tones, thin line); grp() puts one heavy line round Parts that belong
together; Rib is a tube or ribbon that finds its hard-edged shade from the light; the shard is a second, cold light from inside (Rib.lit).
1500 units = the body from crown to toe. k = ink factor, so that small pictures keep a readable line."""
import math, os, sys, subprocess, tempfile
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import ROOT, f64
INK='#14102A'; OUT=os.path.join(ROOT,'out/concepts/v3')
# ------------------------------------------------------------------ geometry
def _tan(P,i,closed):
    n=len(P); a=P[(i-1)%n] if closed or i>0 else P[i]; b=P[(i+1)%n] if closed or i<n-1 else P[i]
    d=np.array(b[:2],float)-np.array(a[:2],float); l=np.hypot(*d) or 1; return d/l
def bez(P,closed):
    n=len(P); out=[]; cor=lambda i: len(P[i%n])>2 and isinstance(P[i%n][2],str)
    for i in range(n if closed else n-1):
        j=(i+1)%n; a,b=np.array(P[i][:2],float),np.array(P[j][:2],float); l=np.hypot(*(b-a))/3
        ta=(b-a)/(3*l or 1) if cor(i) else _tan(P,i,closed); tb=(b-a)/(3*l or 1) if cor(j) else _tan(P,j,closed)
        out.append((a,a+ta*l,b-tb*l,b))
    return out
def _d(B,closed): return f'M{B[0][0][0]:.1f},{B[0][0][1]:.1f}'+''.join(f'C{b[0]:.1f},{b[1]:.1f} {c[0]:.1f},{c[1]:.1f} {e[0]:.1f},{e[1]:.1f}' for _,b,c,e in B)+('Z' if closed else '')
def shp(P): return _d(bez(P,True),True)
def opn(P): return _d(bez(P,False),False)
def poly(P): return 'M'+' L'.join(f'{x:.1f},{y:.1f}' for x,y in P)+'Z'
def sample(P,n=10):
    """Even points on the smooth open curve; a third value (half width) is carried along."""
    xy=[]; ex=[]; B=bez([p[:2] for p in P],False)
    for k,(a,b,c,e) in enumerate(B):
        for t in np.linspace(0,1,n,endpoint=False):
            u=1-t; xy.append(u**3*a+3*u*u*t*b+3*u*t*t*c+t**3*e)
            if len(P[0])>2: s=t*t*(3-2*t); ex.append(P[k][2]*(1-s)+P[k+1][2]*s)
    xy.append(B[-1][3])
    if len(P[0])>2: ex.append(P[-1][2])
    return np.array(xy),np.array(ex)
def normals(xy):
    d=np.gradient(xy,axis=0); l=np.hypot(d[:,0],d[:,1]); l[l==0]=1; d=d/l[:,None]; return np.stack([d[:,1],-d[:,0]],1)   # left of the direction of travel
def ribbon(P,n=10):
    xy,w=sample(P,n); N=normals(xy); return poly(list(xy+N*w[:,None])+list((xy-N*w[:,None])[::-1]))
def rot2(p,a): c,s=math.cos(math.radians(a)),math.sin(math.radians(a)); return (c*p[0]-s*p[1],s*p[0]+c*p[1])
def render(out,body,w,h,bg=None,scale=1):
    svg=(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><style>@font-face{{font-family:D;src:url(data:font/ttf;base64,{f64("SundertowDisplay.ttf")})}}'
         f'@font-face{{font-family:I;src:url(data:font/otf;base64,{f64("Inter-SemiBold.otf")})}}.d{{font-family:D}}.s{{font-family:I}}</style>'
         +(f'<rect width="{w}" height="{h}" fill="{bg}"/>' if bg else '')+body+'</svg>')
    with tempfile.TemporaryDirectory() as t:
        open(t+'/s.html','w').write('<meta charset="utf-8"><body style="margin:0;background:transparent">'+svg)
        open(t+'/s.js','w').write("const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:%d,height:%d},deviceScaleFactor:%s});await p.goto('file://%s/s.html');await p.waitForTimeout(200);await p.screenshot({path:%r,omitBackground:true});await b.close()})()"%(w,h,scale,t,os.path.abspath(out)))
        subprocess.run(['node',t+'/s.js'],check=True,timeout=90)
def title(t,x,y,s=30,c=INK): return f'<text x="{x}" y="{y}" class="d" font-size="{s}" fill="{c}">{t}</text>'
def note(t,x,y,s=19,c=INK,a='start'): return f'<text x="{x}" y="{y}" class="s" font-size="{s}" fill="{c}" text-anchor="{a}">{t}</text>'
def at(svg,x,y,s): return f'<g transform="translate({x},{y}) scale({s})">{svg}</g>'
# ------------------------------------------------------------------ colours: base, shade, deep, light
PORC=('#DDE5F4','#9FB0D8','#5E70A8','#FFFFFF')       # face and hands: cold porcelain
PLATE=('#434B6C','#2A304F','#1A1D38','#AFC0E4'); PLIT,RIM='#5F6B94','#79C6FF'       # broad light facet; back light      # graphite armour
CLOTH=('#263477','#19225A','#11153C','#4A6CC4')      # deep space cloth
HAIR=('#232D62','#171E48','#0F1434','#7FA6EE')
PEARL=('#E8EEF8','#AEBBDB','#7383B4','#FFFFFF')
SUIT=('#1F2450','#161A3E','#0F102C','#43569C')
MOON=('#C3CEE6','#8795C0','#515D93','#F2F6FF')
ICE=('#2F78D8','#74CDFF','#DDF7FF','#FFFFFF')         # the one light colour: deep, mid, pale, core
DUST=('#22347F','#17235C','#101640')
LIGHT=np.array([-.62,-.70]); LZ=.36                  # key light, upper left
CORE=np.array([770.,745.])                           # the stolen shard: second light
_n=[0]
def nid(): _n[0]+=1; return f'q{_n[0]}'
def fil(d,c,o=1): return f'<path d="{d}" fill="{c}"'+(f' opacity="{o}"' if o!=1 else '')+'/>'
def lin(d,w,c=INK): return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w:.2f}" stroke-linecap="round" stroke-linejoin="round"/>'
def taper(t,peak,a,b):
    f=lambda x:np.clip(np.sin(np.pi/2*np.clip(x,0,1)),0,1)**.8
    return np.where(t<peak,a+(1-a)*f(t/max(peak,1e-6)),b+(1-b)*f((1-t)/max(1-peak,1e-6)))
def stroke(xy,w,c,a=0,b=0,peak=.5):
    xy=np.asarray(xy,float); t=np.linspace(0,1,len(xy)); N=normals(xy); h=(w/2*taper(t,peak,a,b))[:,None]; return fil(poly(list(xy+N*h)+list((xy-N*h)[::-1])),c)
def brush(P,w,c=INK,a=0,b=0,n=10,peak=.5):
    """Tapered pen stroke: full width w at `peak`, a and b = share of w left at the ends."""
    return stroke(sample([p[:2] for p in P],n)[0],w,c,a,b,peak)
class Part:
    """One solid shape: d, base colour, tones inside (clipped), thin contour lw, extra ink on top."""
    def __init__(s,d,base,inside='',lw=4.2,over='',rib=None,cut=4,edge=None): s.d,s.base,s.inside,s.lw,s.over,s.rib,s.cut,s.edge=d,base,inside,lw,over,rib,cut,edge or d
    def svg(s):
        i=nid(); return (f'<clipPath id="{i}"><path d="{s.d}"/></clipPath><path d="{s.d}" fill="{s.base}"/>'+(f'<g clip-path="url(#{i})">{s.inside}</g>' if s.inside else '')
            +(lin(s.edge,s.lw) if s.lw else '')+s.over)
def grp(parts,w=8,ox=1.5,oy=2.5):
    """Parts that belong together: one heavy line round all of them, a little heavier on the shadow side."""
    o=''
    for p in [p for p in parts if isinstance(p,Part)] if w else []:
        if p.rib: o+=f'<path d="{p.rib.fat(w)}" fill="{INK}" transform="translate({ox},{oy})"/>'
        else: o+=f'<path d="{p.d}" fill="{INK}" stroke="{INK}" stroke-width="{2*w:.1f}" stroke-linejoin="{'miter' if p.cut else 'round'}" stroke-miterlimit="{p.cut or 4}" transform="translate({ox},{oy})"/>'
    return o+''.join(p.svg() if isinstance(p,Part) else p for p in parts)
class Rib:
    """A ribbon or tube along a curve of (x, y, half width). u = -1 (right of travel) .. 1 (left of travel), t = 0 .. 1."""
    def __init__(s,P,n=16):
        xy,w=sample(P,n); l=np.r_[0,np.cumsum(np.hypot(*np.diff(xy,axis=0).T))]; s.len=l[-1]; m=max(24,int(s.len/5)); g=np.linspace(0,l[-1],m)
        s.xy=np.stack([np.interp(g,l,xy[:,0]),np.interp(g,l,xy[:,1])],1); s.w=np.interp(g,l,w); s.N=normals(s.xy); s.t=np.linspace(0,1,m); s.m=m
        s.d=poly(list(s.xy+s.N*s.w[:,None])+list((s.xy-s.N*s.w[:,None])[::-1]))
    def fat(s,w):
        h=s.w+w*np.clip(s.w/3.5,0,1); a,b=s.xy[0],s.xy[-1]; ea=s.xy[0]-s.xy[1]; eb=s.xy[-1]-s.xy[-2]; ea=ea/np.hypot(*ea); eb=eb/np.hypot(*eb)
        L=s.xy+s.N*h[:,None]; R=s.xy-s.N*h[:,None]; A=[a+ea*w*1.8] if s.w[0]<=5 else [R[0]+ea*w,L[0]+ea*w]; B=[b+eb*w*1.8] if s.w[-1]<=5 else [L[-1]+eb*w,R[-1]+eb*w]
        return poly(A+list(L)+B+list(R[::-1]))
    def at(s,t,u):
        f=lambda a:np.interp(t,s.t,a); return np.array([f(s.xy[:,0])+f(s.N[:,0])*f(s.w)*u, f(s.xy[:,1])+f(s.N[:,1])*f(s.w)*u])
    def path(s,t0,t1,u0,u1=None,m=0):
        u1=u0 if u1 is None else u1; m=m or int(np.clip(abs(t1-t0)*s.len/9,22,90)); T=np.linspace(t0,t1,m); return np.array([s.at(t,u0+(u1-u0)*(k/(m-1))) for k,t in enumerate(T)])
    def strand(s,t0,t1,u0,u1,w,c,peak=.45,a=0,b=0): return stroke(s.path(t0,t1,u0,u1),w,c,a,b,peak)
    def _edge(s,S,th,c,inv=False,fade=None):
        g=np.linspace(-1,1,81); o=''
        for sd in (-1,1):
            row=S if sd==-1 else S[:,::-1]; ok=(row<th) if inv else (row>=th); k=np.where(ok.any(1),ok.argmax(1),80); u=g[k] if sd==-1 else -g[k]
            if fade is not None: u=np.where(fade,u,sd)
            u=np.convolve(np.r_[[u[0]]*4,u,[u[-1]]*4],np.ones(9)/9,'valid')
            e=s.xy+s.N*(s.w*sd*1.06)[:,None]; f=s.xy+s.N*(s.w*u)[:,None]; o+=fil(poly(list(e)+list(f[::-1])),c)
        return o
    def tone(s,th,c,lz=LZ,L=LIGHT):
        """Area that gets less key light than th, as hard-edged patches."""
        g=np.linspace(-1,1,81); return s._edge((s.N@L)[:,None]*g[None]+lz*np.sqrt(np.clip(1-g*g,0,1))[None],th,c)
    def lit(s,th,c,reach=420,src=None):
        """Area that faces the shard by more than th (0 .. 1): the cold light from inside. Ends hard at `reach`."""
        v=(CORE if src is None else np.array(src,float))-s.xy; d=np.hypot(*v.T); v=v/np.maximum(d,1)[:,None]; g=np.linspace(-1,1,81); a=(s.N*v).sum(1)
        return s._edge(a[:,None]*g[None],th,c,True,fade=(d<reach)&(np.abs(a)>.12))
def cloth(P,col=CLOTH,k=1,folds=(),lw=4.2,th=(.14,-.30),inside='',lit=None,point=False):
    """A sleeve, leg or tube. folds = (t0, t1, u0, u1, width share, tone 1 shade / 2 deep / 3 light)."""
    r=Rib(P); o=r.tone(th[0],col[1])+r.tone(th[1],col[2]); m=r.w.max()
    for t0,t1,u0,u1,w,c in folds: o+=r.strand(t0,t1,u0,u1,m*w,col[c],peak=.4)
    if lit: o+=r.lit(*lit)
    return Part(r.d,col[0],o+inside,lw*k,rib=r if point else None)
SWEEP=[0,0]
def swept(p):
    """In flight the lower body trails behind."""
    q=max(0,(p[1]-1040)/760); return (p[0]+SWEEP[0]*q*q,p[1]+SWEEP[1]*q*q,*p[2:])
def panel(A,B,tip,col=PLATE,k=1,folds=(),trim=0,keel=.0,lw=4.2,inside='',tw=5.5,deep=.62,hl=(.10,.62),seams=(),rim=None):
    """A long plate or cloth between two edges A and B (top to tip). One keel at u = keel: lit plane before it, shade behind it, a deep strip at the far edge.
    trim = 1 or 2: pearl edge along A or B, 3 = both. folds = extra pen folds (t0, t1, u0, u1, width, tone)."""
    ev=lambda x,n=60:(lambda l:np.stack([np.interp(np.linspace(0,l[-1],n),l,x[:,0]),np.interp(np.linspace(0,l[-1],n),l,x[:,1])],1))(np.r_[0,np.cumsum(np.hypot(*np.diff(x,axis=0).T))])
    A,B,tip=[swept(p) for p in A],[swept(p) for p in B],swept(tip); a,b=(ev(sample([(*p[:2],0) for p in E+[tip]],14)[0]) for E in (A,B)); d=poly(list(a)+list(b[::-1][1:])); mix=lambda u:a+(b-a)*(u+1)/2
    o=fil(poly(list(mix(keel))+list(b[::-1])),col[1])+(fil(poly(list(mix(deep))+list(b[::-1])),col[2]) if deep<1 else '')
    if hl: i0,i1=int(hl[0]*59),int(hl[1]*59); o+=(fil(poly(list(mix(-.80)[i0:i1])+list((mix(-.80)+(mix(keel-.22)-mix(-.80))*np.sin(np.linspace(0,math.pi,60)*1.0)[:,None]**.5*.9)[i0:i1][::-1])),PLIT) if col is PLATE else '')+stroke(mix(keel-.10)[i0:i1],5.5,col[3],0,0,.3)
    for t in seams:
        j=int(t*59); q=[a[j],mix(keel)[min(59,j+3)],b[j]]; o+=brush([(p[0],p[1]+4) for p in q],3.4,col[3] if t<.3 else PLIT,.2,.2)+brush(q,3.6*k,INK,1,1)
    if rim: i0,i1=int(rim[0]*59),int(rim[1]*59); o+=stroke(mix(.86)[i0:i1],5,RIM,0,0,.4)
    for t0,t1,u0,u1,w,c in folds: i0,i1=int(t0*59),int(t1*59); q=np.linspace(u0,u1,i1-i0); o+=stroke(np.array([a[i]+(b[i]-a[i])*(q[i-i0]+1)/2 for i in range(i0,i1)]),w,(col+(INK,))[c],0,0,.3)
    ov=''
    for i,(e,g) in enumerate(((a,b),(b,a))):
        if trim&(i+1):
            n=(g-e)[::3]; L=np.hypot(*n.T); L[L==0]=1; e=[(p[0]+n[j][0]/L[j]*min(tw*1.3,L[j]*.4),p[1]+n[j][1]/L[j]*min(tw*1.3,L[j]*.4)) for j,p in enumerate(e[::3])]; ov+=brush(e,tw+6*k,INK,.9,0,peak=.3)+brush(e,tw,PEARL[0],.9,0,peak=.3)
    return Part(d,col[0],o+inside+ov,lw*k,cut=16)
def lock(P,col=HAIR,seed=1,k=1.0,lw=4.2,n=9,hi=(.2,.45),light=None):
    """One lock of hair. hi = where the glossy band sits. light = (t0, share): from t0 on the hair turns into star light."""
    r=Rib(P); R=np.random.default_rng(seed); base,sh,dp,lt=col; o=r.tone(.22,sh)+r.tone(-.16,dp); a=np.sign(np.interp(np.mean(hi),r.t,r.N@LIGHT)) or 1
    for j in range(n): u=R.uniform(-.85,.85); t0=R.uniform(0,.75); o+=r.strand(t0,min(1,t0+R.uniform(.12,.3)),u,u+R.uniform(-.12,.12),r.w.max()*R.uniform(.05,.13),sh if R.random()<.7 else dp)
    for j in range(n): u=a*R.uniform(-.2,.75); c=np.mean(hi)+R.normal(0,.02); L=(hi[1]-hi[0])*R.uniform(.35,1.1); o+=r.strand(max(0,c-L/2),min(1,c+L/2),u,u,r.w.max()*R.uniform(.04,.15),lt)
    if light:
        t0,q=light
        for w,c,dt in ((.42,ICE[0],0),(.26,ICE[1],.07),(.12,ICE[2],.15)):
            for u in np.linspace(-.88,.88,q): o+=r.strand(min(.98,t0+dt+R.uniform(-.05,.06)),1.01,u,u*.8,r.w.max()*w*R.uniform(.5,1.1),c,peak=.75,b=.5)
    for j in range(max(2,n//3)): u=R.uniform(-.7,.7); t0=R.uniform(.05,.6); o+=r.strand(t0,min(1,t0+R.uniform(.2,.4)),u,u*.8,3*k,INK,peak=.3)
    return Part(r.d,base,o,lw*k,rib=r)
def crack(P,w,k=1,seed=0,sub=()):
    """Broken line with star light behind it: ink, deep, pale core."""
    P=[np.array(p[:2],float) for p in P]; o=['','','']
    for Q,m in [(P,1)]+[([np.array(p,float) for p in s],.62) for s in sub]:
        n=len(Q); h=[m*w*(.35+.65*math.sin(math.pi*(i+.7)/(n+.4))**.7)*(1 if i%2 else .72) for i in range(n)]
        for j,(f,e) in enumerate(((1,3.6*k),(1,0),(.45,0))):
            L=[];R=[]
            for i,p in enumerate(Q):
                t=Q[min(i+1,n-1)]-Q[max(i-1,0)]; t=t/(np.hypot(*t) or 1); N=np.array([t[1],-t[0]]); q=(h[i]*f+e)/2 if 0<i<n-1 else e*.4; L.append(p+N*q); R.append(p-N*q)
            o[j]+=fil(poly(L+R[::-1]),(INK,ICE[1],'#FFFFFF')[j])
    return ''.join(o)
# ------------------------------------------------------------------ head, drawn 400 units high
UA,UC=-6.5,(875,1010)
def up(p): u=rot2((p[0]-UC[0],p[1]-UC[1]),UA); return (UC[0]+u[0],UC[1]+u[1],*p[2:])
def upg(svg): return f'<g transform="rotate({UA} {UC[0]} {UC[1]})">{svg}</g>'
HS,HA,HC=.54,-5,(738,430)
def H(x,y,*w): u,v=rot2(((x-200)*HS,(y-200)*HS),HA); return (HC[0]+u,HC[1]+v,*w)
def headg(svg): return f'<g transform="translate({HC[0]},{HC[1]}) rotate({HA}) scale({HS}) translate(-200,-200)">{svg}</g>'
FACE=[(106,92),(92,140),(83,186),(88,212),(76,240),(79,268),(97,314),(116,352),(138,385),(158,396),(180,388),(222,352),(268,304),(294,252),(326,180),(306,80),(200,36)]
def face(q=1.0):
    b,s,dp,l=PORC; o=''
    # lower face in the shard's light, side plane and everything above the cheekbones in shadow
    o+=fil(shp([(340,150,'c'),(262,206,'c'),(258,244),(238,276),(214,302),(204,330,'c'),(206,362,'c'),(230,356),(290,310),(350,240,'c')]),s)
    o+=fil(shp([(60,20,'c'),(60,236,'c'),(84,232),(112,238),(134,240,'c'),(142,262,'c'),(150,240,'c'),(172,240),(214,244),(262,232),(340,196,'c'),(340,20,'c')]),s)
    o+=fil(shp([(60,20,'c'),(60,214,'c'),(90,206),(112,202),(138,216,'c'),(146,234,'c'),(158,214,'c'),(206,196),(262,190),(340,170,'c'),(340,20,'c')]),dp)
    o+=fil(shp([(146,236,'c'),(152,268),(158,286),(150,300,'c'),(136,298,'c'),(142,276),(138,250)]),s)        # shadow side of the nose
    o+=fil(shp([(112,304,'c'),(128,300),(146,303,'c'),(132,310)]),l)                                            # light from below: nose, lip, chin, jaw
    o+=fil(shp([(118,356,'c'),(140,350),(166,354),(178,372,'c'),(158,398),(136,390)]),l)+fil(shp([(186,384,'c'),(224,342),(262,300),(284,262,'c'),(280,292),(230,352)]),ICE[2])
    o+=fil(shp([(84,262,'c'),(98,284),(108,310,'c'),(98,314),(82,284)]),l)+fil(shp([(178,292,'c'),(206,270),(232,254,'c'),(214,286),(190,316,'c')]),l)
    f=Part(shp(FACE),b,o,4.4*q); x=''
    def eye(c,inn,top,out,low,wing,lid,ir):
        E=[(*inn,'c'),top,(*out,'c'),low]; i=nid(); g=f'<clipPath id="{i}"><path d="{shp(E)}"/></clipPath>'
        g+=fil(shp([(inn[0]+c*6,inn[1]+7,'c'),(inn[0]-c*2,inn[1]-9),lid,(*wing,'c'),(out[0],out[1]+15),(low[0],low[1]+13)]),PORC[2])            # socket
        g+=fil(shp([(inn[0]+c*2,inn[1]+4,'c'),(low[0],low[1]+12),(out[0]-c*3,out[1]+11,'c'),(out[0],out[1]+4),low]),ICE[1])                        # light on the lower lid
        g+=fil(shp(E),'#FFFFFF')+f'<g clip-path="url(#{i})"><circle cx="{ir[0]}" cy="{ir[1]}" r="12.5" fill="{ICE[2]}"/><circle cx="{ir[0]}" cy="{ir[1]}" r="12.5" fill="none" stroke="{ICE[1]}" stroke-width="1.6"/><circle cx="{ir[0]}" cy="{ir[1]}" r="2.8" fill="{ICE[1]}"/></g>'
        g+=brush([inn,top,out,wing],10*q,INK,.35,0,peak=.6)+brush([inn,low,(out[0]-c*4,out[1]+3)],3*q,INK,.4,.3,peak=.7)
        return g+brush([(inn[0]-c*1,inn[1]-9),lid,(wing[0]-c*5,wing[1]-7)],3*q,INK,0,0)
    x+=eye(-1,(166,229),(202,213),(252,203),(214,231),(282,184),(208,196),(197,221))
    x+=eye(1,(134,229),(112,213),(91,211),(108,231),(79,200),(110,198),(112,221))
    # brows: low, thin, without a question in them
    x+=fil(shp([(154,212,'c'),(158,202),(206,180),(250,170),(284,164,'c'),(250,178),(208,190),(170,208)]),INK)+fil(shp([(140,212,'c'),(136,202),(112,186),(86,184,'c'),(110,194),(130,208)]),INK)
    x+=brush([(148,216),(150,230)],3*q,PORC[1],0,0)
    x+=brush([(134,236),(128,258),(118,280),(113,293),(120,302)],4*q,INK,0,.4,peak=.8)+brush([(120,302),(130,304),(138,300)],3.6*q,INK,.5,0)+brush([(142,288),(152,294),(147,303)],3.4*q,PORC[2],0,0)
    # mouth: closed, level, corners slightly down
    x+=fil(shp([(108,340,'c'),(120,331),(129,327),(136,330),(144,326),(160,329),(184,338,'c'),(158,350),(138,353),(120,348)]),'#3E4A8C')+fil(shp([(108,340,'c'),(120,331),(129,327),(136,330),(144,326),(160,329),(184,338,'c'),(158,338),(136,341)]),'#262A5E')
    x+=brush([(124,348),(140,349),(156,345)],3.4,ICE[1],0,0)+brush([(105,343),(120,339),(136,341),(158,338),(180,338),(190,343)],4.4*q,INK,.2,0,peak=.4)
    # the one crack: from the jaw through the eye into the hair
    x+=crack([(205,376),(210,352),(203,337),(214,318),(211,301),(221,287),(216,268),(222,251),(217,238)],7.5,q,sub=(((214,318),(231,309),(236,295),(252,288)),((216,268),(203,263),(198,252))))
    x+=crack([(213,204),(207,188),(214,171),(206,156),(212,137),(203,122),(208,102),(199,80)],7.5,q,sub=(((214,171),(229,163),(234,147),(248,140)),))
    return f,x
def head(k=1):
    f,x=face(k*1.5); return headg(grp([f],11*k)+x)
# ------------------------------------------------------------------ hair: rises, falls and becomes the disc
def hair_back(k=1):
    """The free ends run on along the ring: hair, dust and light are one stream."""
    R=lambda r,t,w:(*ring(r,t),w)
    A=lock([up(H(250,40,30)),up((890,352,64)),(1040,322,66),(1210,398,60),(1332,530,48),(1398,676,36),R(.945,.02,25),R(.945,.42,15),R(.95,.90,8),R(.95,1.45,0)],seed=11,k=k,n=9,hi=(.22,.34),light=(.40,6))
    B=lock([up(H(330,90,40)),up((910,452,62)),(1040,442,62),(1186,514,54),(1290,636,42),(1338,752,28),R(.835,.16,17),R(.83,.55,10),R(.835,1.05,0)],seed=23,k=k,n=9,hi=(.22,.35),light=(.44,5))
    C=lock([up(H(330,190,40)),up((900,540,46)),(1000,560,46),(1118,630,38),(1206,730,27),R(.76,-.12,17),R(.75,.28,9),R(.75,.75,0)],seed=5,k=k,n=6,hi=(.22,.36),light=(.46,4))
    D=lock([up(H(200,20,8)),up((860,306,24)),(1000,258,28),(1180,300,24),(1330,396,17),(1436,540,12),(1474,690,10),R(1.05,.22,7),R(1.09,.55,0)],seed=8,k=k,n=4,hi=(.25,.4),light=(.60,3))
    E=lock([(1180,430,10),(1300,470,20),(1404,580,18),(1450,700,13),R(1.01,.16,9),R(1.02,.55,5),R(1.05,.95,0)],seed=3,k=k,n=3,hi=(.2,.4),light=(.36,3))
    return grp([D,E],8*k)+grp([A],8*k)+grp([C],8*k)+grp([B],8*k)
def hair_ends(k=1):
    """The same stream once more, in front of the ring, only at the right tip."""
    i=nid(); return f'<clipPath id="{i}"><path d="M1160,560 H1700 V1400 H1000 V1010 L1160,880Z"/></clipPath><g clip-path="url(#{i})"><g opacity=".999">{hair_back(k)}</g></g>'
def hair_front(k=1):
    cap=Part(shp([H(98,118),H(88,66),H(120,14),H(196,-20),H(300,-10),H(386,56),H(424,160),H(410,262),H(356,312),H(318,262),H(304,170),H(262,104),H(196,70),H(140,80)]),HAIR[1],'',4.2*k)
    a=lock([H(150,60,0),H(214,24,26),H(306,56,40),H(380,128,48),H(470,196,46),(930,470,34),(1040,488,20),(1160,540,0)],seed=31,k=k,n=8,hi=(.16,.36))
    b=lock([H(152,68,0),H(224,66,18),H(294,112,28),H(344,196,32),H(396,276,32),(908,556,24),(990,590,14),(1080,650,0)],seed=35,k=k,n=7,hi=(.16,.40))
    c=lock([H(158,58,0),H(112,52,18),H(84,96,14),H(68,156,9),H(50,216,7),H(16,268,6),H(-36,296,4),H(-104,268,0)],seed=37,k=k,n=4,hi=(.1,.3))
    d=lock([H(318,150,0),H(330,236,8),H(314,316,10),H(316,390,10),H(340,470,9),H(396,540,6),H(470,590,0)],seed=39,k=k,n=2,hi=(.2,.5),lw=3.4)
    return grp([cap,a,b,c],7*k)+grp([d],2*k)
# ------------------------------------------------------------------ the disc
DC,DA,DB,DT=(842,985),592,150,-19
def ring(r,th): p=rot2((DA*r*math.cos(th),DB*r*math.sin(th)),DT); return (DC[0]+p[0],DC[1]+p[1])       # th 0 = right, pi/2 = front, pi = left, 3pi/2 = back
def band(r0,r1,t0,t1,c,n=90,rag=0,seed=1):
    R=np.random.default_rng(seed); T=np.linspace(t0,t1,n); f=lambda v,t:v(t) if callable(v) else v
    return fil(poly([ring(f(r1,t)+(R.uniform(-rag,rag) if rag else 0),t) for t in T]+[ring(f(r0,t),t) for t in T[::-1]]),c)
def disc(half,k=1,seed=4):
    """Dust that has been falling for a very long time. It turns towards the opponent on the side that we see; the side that comes at him is the bright one."""
    pi=math.pi; t0,t1=(0,pi) if half=='front' else (pi,2*pi); R=np.random.default_rng(seed+(half=='back')); o=''
    out=lambda t:1+.018*math.sin(7*t)+.012*math.sin(17*t+1); inn=.70
    o+=band(inn-.012,lambda t:out(t)+.014,t0,t1,INK)+band(inn,out,t0,t1,DUST[0])+band(.885,out,t0,t1,DUST[1])+band(.80,.815,t0,t1,DUST[1])
    bright=lambda t:.5-.5*math.cos(t)                                              # 0 right, 1 left
    N=46 if half=='front' else 30
    for i in range(N):
        t=R.uniform(t0,t1); b=bright(t)*(1 if half=='front' else .7); r=R.uniform(.72,.99); L=R.uniform(.12,.42); w=R.uniform(3,9)*(.7+.5*b)*(1 if half=='front' else .7)
        c=ICE[2] if R.random()<b*.42 else ICE[1] if R.random()<.30+.4*b else ICE[0] if R.random()<.7 else DUST[2]
        a,z=max(t0,t-L/2),min(t1,t+L/2); o+=stroke([ring(r,x) for x in np.linspace(a,z,20)],w,c,.0 if a>t0 else 1,.0 if z<t1 else 1,peak=.6)
    o+=band(.872,.886,t0,t1,INK)
    o+=stroke([ring(.712,x) for x in np.linspace(t0,t1,80)],9 if half=='front' else 7,ICE[1],1,1)+stroke([ring(.708,x) for x in np.linspace(t0,t1,80)],4.5 if half=='front' else 3.4,'#FFFFFF',1,1)
    # torn outer edge: hooks of dust, all of them curl the way the disc turns
    for t,L,h in (((1.25,.42,.09),(2.0,.40,.10)) if half=='front' else ()):
        P=[(*ring(1.0,t-L*.7),1),(*ring(1.012,t-L*.3),11),(*ring(1.03,t+L*.15),9),(*ring(1.03+h,t+L*.62),0)]; r=Rib(P); o+=fil(r.fat(5*k),INK)+fil(r.d,DUST[0])+r.strand(.2,1,-.2,-.1,5,ICE[1])
    return o
def shard_bit(x,y,s,a,k=1,col=MOON,seed=0):
    """A splinter: long, uneven, points along a."""
    R=np.random.default_rng(seed+int(x)); P=[(x+u,y+v) for u,v in (rot2((s*l*R.uniform(.85,1.15),s*w*R.uniform(.75,1.25)),a) for l,w in ((1.25,-.10),(.35,-.56),(-.62,-.42),(-1.0,.12),(-.30,.55),(.62,.34)))]; c=(x+s*.12,y-s*.05)
    o=''
    for i in range(6): p,q=P[i],P[(i+1)%6]; m=np.array([(p[0]+q[0])/2-x,(p[1]+q[1])/2-y]); l=float(m@LIGHT)/(np.hypot(*m) or 1); o+=fil(poly([p,q,c]),col[3 if l>.72 else 0 if l>.1 else 1 if l>-.55 else 2])
    return grp([Part(poly(P),col[0],o,3*k,cut=3)],3.6*k)
def moon(x,y,r,k=1):
    """A dead moon that she has broken open. It breaks towards her hand."""
    A=np.linspace(-20,-300,16); rim=[(x+r*math.cos(math.radians(a)),y+r*math.sin(math.radians(a))) for a in A]                # from the right round the left to the lower right
    A=np.linspace(28,250,18); rim=[(x+r*math.cos(math.radians(a)),y+r*math.sin(math.radians(a))) for a in A]
    brk=[(x-.26*r,y-.62*r),(x-.02*r,y-.50*r),(x+.02*r,y-.16*r),(x+.30*r,y-.20*r),(x+.38*r,y+.12*r),(x+.66*r,y+.10*r)]; P=[(*p,) for p in rim]+[(*p,'c') for p in brk]; P[0]=(*P[0],'c'); P[17]=(*P[17],'c')
    b,s,d,l=MOON; o=fil(shp([(x-.2*r,y+1.2*r,'c'),(x-.62*r,y+.52*r),(x-.1*r,y+.42*r),(x+.36*r,y+.16*r),(x+1.2*r,y-.2*r,'c'),(x+1.2*r,y+1.2*r,'c')]),s)+fil(shp([(x-.1*r,y+1.2*r,'c'),(x-.1*r,y+.80*r),(x+.40*r,y+.52*r),(x+1.2*r,y+.2*r,'c'),(x+1.2*r,y+1.2*r,'c')]),d)
    e=lambda cx,cy,a,c:fil(shp([(x+r*cx+r*a*math.cos(t),y+r*cy+r*a*.8*math.sin(t)) for t in np.linspace(0,2*math.pi,9)[:-1]]),c)
    for cx,cy,a in ((-.52,-.10,.17),(-.30,.34,.12),(-.66,.30,.08),(.12,.52,.15),(-.36,-.42,.08)): o+=e(cx,cy,a,s if cy<.4 else d)+e(cx+.03,cy+.035,a*.74,b if cy<.4 else s)
    o+=brush([(x-.80*r,y-.36*r),(x-.62*r,y-.62*r),(x-.36*r,y-.80*r)],r*.09,l)
    o+=''.join(brush([p,(p[0]-.10*r,p[1]+.16*r)],3*k,INK,1,0,peak=.1) for p in brk[1:5:2])
    inside=[(p[0]+.10*r,p[1]-.10*r) for p in brk]; core=Part(poly([brk[0]]+inside+[brk[-1]]+brk[::-1]),ICE[1],lin('M'+' L'.join(f'{p[0]},{p[1]}' for p in inside),r*.07,'#FFFFFF'),3.4*k,cut=2)
    bits=''.join(shard_bit(x+r*u,y+r*v,r*s_,a,k,seed=i) for i,(u,v,s_,a) in enumerate(((.36,-.56,.32,-62),(.80,-.30,.20,-20),(-.02,-1.02,.22,-96),(.62,-.98,.12,-50),(-.42,-1.40,.15,-104),(.18,-1.58,.10,-70),(-.74,-1.74,.09,-110))))
    return grp([core,Part(shp(P),b,o,4*k,cut=3)],7*k)+bits
def cells(n,seed):
    """Uneven plates on a unit disc: every point keeps the ground that is nearest to it."""
    R=np.random.default_rng(seed); p=[]
    while len(p)<n:
        q=R.uniform(-1,1,2)
        if np.hypot(*q)<1.0 and all(np.hypot(*(q-o))>.30+.12*R.random() for o in p): p.append(q)
        elif R.random()<.004: n-=1
    out=[]
    for a in p:
        c=[np.array([math.cos(t),math.sin(t)])*.985 for t in np.linspace(0,2*math.pi,49)[:-1]]
        for b in p:
            if b is a: continue
            m,d=(a+b)/2,b-a; r=[]
            for i in range(len(c)):
                u,v=c[i],c[(i+1)%len(c)]; su,sv=(u-m)@d,(v-m)@d
                if su<=0: r.append(u)
                if su*sv<0: r.append(u+(v-u)*su/(su-sv))
            c=r
            if not c: break
        if len(c)>2: out.append(np.array(c))
    return out
def dying(x,y,r,k=1,hot=85,seed=5):
    """A star at its end: the crust has gone cold, on the side where its gas is drawn off (hot, degrees) it has already fallen in."""
    h=np.array([math.cos(math.radians(hot)),math.sin(math.radians(hot))]); T=lambda P:[(x+r*p[0],y+r*p[1]) for p in P]; R=np.random.default_rng(seed)
    rnd=[np.array([math.cos(t),math.sin(t)]) for t in np.linspace(0,2*math.pi,17)[:-1]]
    inn=fil(shp(T([p*.95-h*.02 for p in rnd])),ICE[2])+fil(shp(T([p*.86+h*.05 for p in rnd])),'#FFFFFF'); pl=''
    for c in cells(17,seed):
        m=c.mean(0); u=float(m@h)
        if u>.52: continue
        g=.035+.30*max(0,u+.25)**1.6; q=T([p+(m-p)*min(.8,g/max(.05,np.hypot(*(p-m)))) + h*.10*max(0,u) for p in c]); l=float(m@LIGHT); ba,sh,hi=PLATE[:2]+(PLATE[3],) if l>-.05 else (PLATE[1],PLATE[2],PLATE[0]); i=nid(); z=np.array(T([m])[0])
        pl+=f'<clipPath id="{i}"><path d="{poly(q)}"/></clipPath><path d="{poly(q)}" fill="{sh}"/><g clip-path="url(#{i})">{fil(poly([(p[0]-r*.055,p[1]-r*.06) for p in q]),ba)}</g>{lin(poly(q),3.4*k)}'
    for a,b,w in ((.62,-.30,.07),(.74,.05,.10),(.60,.34,.06),(.86,-.18,.05),(.84,.30,.045)):   # what is left of the crust there
        n=np.array([-h[1],h[0]]); c=h*a+n*b; q=T([c+w*np.array(rot2(p,R.uniform(0,90))) for p in ((-1,-.3),(.1,-.9),(1.1,.1),(.1,.8))]); pl+=fil(poly(q),PLATE[1])+lin(poly(q),3*k)
    return grp([Part(shp(T(rnd)),ICE[1],inn+pl,4*k)],7*k)
def comet(x,y,s=1,k=1,a=0):
    """Dirty ice: a rock in a drop of light. The straight tail of blue gas and the bent one of pale dust part only far behind the head."""
    f=lambda *P:[(x+s*rot2(p,a)[0],y+s*rot2(p,a)[1],p[2]*s) for p in P]
    D=Rib(f((-54,4,0),(-42,4,20),(-14,4,34),(40,6,40),(130,8,42),(250,14,34),(370,8,19),(500,-30,0)),24); M=Rib(f((0,-10,10),(120,-14,26),(260,-34,20),(400,-76,0))); I=Rib(f((0,-16,10),(130,-48,18),(280,-92,13),(430,-138,6),(610,-196,0)))
    o=''.join(fil(q.fat(7*k),INK) for q in (I,M,D))+fil(I.d,ICE[0])+I.strand(.05,.95,.25,.2,15*s,ICE[1],peak=.3)+fil(M.d,ICE[1])+M.strand(.2,1,-.2,.0,8*s,ICE[0])+fil(D.d,ICE[1])
    o+=D.strand(.20,1,-.92,-.8,24*s,ICE[0],peak=.5)+D.strand(.34,1,-.30,-.2,6*s,ICE[0])+D.strand(.02,.96,.40,.40,40*s,ICE[2],peak=.2)+D.strand(.30,.95,.72,.6,5*s,ICE[1])+D.strand(.0,.60,.24,.36,38*s,'#FFFFFF',peak=.15)+D.strand(.05,.46,-.45,-.45,14*s,ICE[2],peak=.3)
    return o+shard_bit(*f((-14,4,0))[0][:2],16*s,a+200,k*.8,(PLATE[3],PLATE[0],PLATE[1],'#FFFFFF'),2)
# ------------------------------------------------------------------ body
def stars(P,seed=3,n=26,s=1):
    """The lining is the night itself: few stars, one faint band."""
    x0,y0,x1,y1=P; R=np.random.default_rng(seed); o=''
    for i in range(n):
        x,y=R.uniform(x0,x1),R.uniform(y0,y1); r=s*R.choice([1.6,2.2,3.0,4.6],p=[.4,.3,.2,.1]); c=ICE[2] if r>2 else ICE[1]
        o+=f'<path d="M{x-r*1.5:.1f},{y:.1f} L{x:.1f},{y-r*1.5:.1f} L{x+r*1.5:.1f},{y:.1f} L{x:.1f},{y+r*1.5:.1f}Z" fill="{c}"/>'
    return o
NIGHT=('#1B2560','#141B4A','#0E1236','#2F4BA0')
def gown_back(k=1):
    t=panel([(940,1040),(1020,1160),(1130,1214),(1250,1172),(1340,1060)],[(985,1020),(1056,1106),(1150,1146),(1246,1104),(1318,1010)],(1400,850),NIGHT,k,(),0,.1,inside=stars((960,1040,1330,1200),5,10))
    r=panel([(930,1040),(994,1200),(1036,1380),(1040,1560)],[(988,1020),(1056,1180),(1102,1380),(1104,1570)],(1022,1810),NIGHT,k,(),0,-.2,rim=(.12,.85),inside=stars((960,1100,1120,1750),7,12))
    l=panel([(780,1040),(720,1190),(682,1350),(640,1500)],[(860,1040),(820,1200),(790,1370),(720,1560)],(540,1712),NIGHT,k,(),0,.2,inside=stars((580,1200,800,1650),9,12))
    c=panel([(800,1040),(780,1200),(770,1400),(760,1580)],[(970,1040),(990,1200),(970,1400),(910,1600)],(790,1790),NIGHT,k,(),0,.0,hl=None,inside=stars((760,1100,1000,1700),11,16))
    return grp([t,r,l],8*k)+grp([c],8*k)
def legs(k=1):
    f=cloth([swept(p) for p in ((890,1560,34),(872,1680,26),(850,1766,18),(828,1826,16),(796,1880,12),(756,1926,0))],PLATE,k,((.1,.6,.4,.3,.14,3),),lw=4,point=True)
    n=cloth([swept(p) for p in ((846,1560,40),(832,1690,31),(806,1790,20),(784,1856,19),(744,1922,13),(696,1974,0))],PLATE,k,((.05,.55,.45,.35,.14,3),(.1,.6,-.4,-.3,.2,2)),lw=4,point=True,
        inside=brush([swept(p) for p in ((776,1790),(806,1802),(832,1796))],10*k,INK,1,1)+brush([swept(p) for p in ((776,1788),(806,1799),(832,1793))],4.6,PEARL[0],1,1))
    return grp([f],8*k)+grp([n],8*k)
def gown_front(k=1):
    far=panel([(774,1016),(744,1180),(718,1340),(680,1490)],[(846,1040),(818,1200),(794,1370),(740,1546)],(596,1684),PLATE,k,(),2,.25,deep=.75,seams=(.42,.66))
    near=panel([(880,1030),(910,1190),(930,1360),(916,1540)],[(988,1004),(1014,1180),(1018,1360),(984,1556)],(872,1786),PLATE,k,(),1,-.15,seams=(.30,.58),rim=(.10,.80))
    mid=panel([(790,1030),(786,1200),(784,1390),(762,1570)],[(918,1030),(926,1200),(912,1390),(858,1600)],(730,1826),PLATE,k,(),3,.10,seams=(.36,.62))
    return grp([far],8*k)+grp([near],8*k)+grp([mid],8*k)
def torso(k=1):
    # dark suit at the waist with fine ribs, then the lamellae that lead into the gown
    w=Part(shp([(716,800,'c'),(752,900),(784,960),(776,1040,'c'),(988,1040,'c'),(960,960),(936,900),(934,800,'c')]),SUIT[0],fil(shp([(880,800,'c'),(886,900),(908,960),(910,1050,'c'),(1010,1050,'c'),(1000,800,'c')]),SUIT[2])
        +''.join(brush([(740+i*6,872+i*17),(810+i*3,892+i*17),(880+i*2,884+i*17),(940+i*2,858+i*17)],3.2*k,INK,.5,.5)+brush([(748+i*6,879+i*17),(800+i*3,896+i*17)],3,SUIT[3],0,0) for i in range(6)),4.2*k)
    b1=Part(shp([(779,984),(812,1000),(862,1002),(920,988),(964,962),(984,980),(990,1010,'c'),(936,1060),(862,1130,'c'),(806,1066),(766,1030,'c')]),PLATE[0],fil(shp([(866,990,'c'),(862,1134,'c'),(1010,1020,'c'),(980,940,'c')]),PLATE[1])+fil(shp([(940,970,'c'),(916,1080,'c'),(1010,1020,'c'),(980,940,'c')]),PLATE[2])+brush([(784,1010),(816,1024),(850,1026)],22,PLIT,0,0)+brush([(782,1002),(816,1012),(846,1012)],6,PLATE[3],0,0)+brush([(978,980),(976,1004),(950,1034)],5,RIM,0,0),4.2*k,cut=2,
        over=brush([(768,1030),(808,1064),(862,1126)],11*k,INK,.8,1)+brush([(862,1126),(934,1058),(988,1010)],11*k,INK,1,.8)+brush([(770,1027),(812,1061),(862,1118)],5.4,PEARL[0],.8,1)+brush([(862,1118),(930,1054),(985,1006)],5.4,PEARL[0],1,.8))
    # breastplate: calm big planes round a wound of light
    B=[(728,604,'c'),(688,636),(664,694),(668,752),(696,820),(738,872),(784,926,'c'),(842,884),(900,836),(936,770),(948,700),(926,640),(862,600,'c'),(800,632),(770,640)]
    p=Part(shp(B),PLATE[0],fil(shp([(768,630,'c'),(780,740),(782,912,'c'),(960,880,'c'),(980,600,'c'),(860,590,'c')]),PLATE[1])+fil(shp([(900,600,'c'),(904,700),(880,790),(806,910,'c'),(980,900,'c'),(980,600,'c')]),PLATE[2])
        +fil(shp([(690,770,'c'),(730,800),(782,816,'c'),(782,912,'c'),(730,880),(690,820)]),PLATE[1])+fil(shp([(700,632,'c'),(676,690),(680,752),(704,800,'c'),(716,740),(722,680)]),PLIT)+brush([(698,652),(688,700),(692,752)],9,PLATE[3],0,0)+fil(shp([(812,632,'c'),(862,612),(892,640),(890,700,'c'),(862,668)]),PLATE[0])+brush([(938,690),(930,750),(906,806)],5,RIM,0,0)
        +lin(opn([(768,636),(778,740),(782,904)]),3.2*k),4.2*k,
        over=brush([(668,752),(698,820),(740,872),(784,922)],11*k,INK,.4,1)+brush([(784,922),(842,880),(898,833),(934,770)],11*k,INK,1,.4)+brush([(672,756),(703,819),(744,869),(784,914)],5.4,PEARL[0],.4,1)+brush([(784,914),(838,876),(893,830),(929,772)],5.4,PEARL[0],1,.4))
    return grp([w,b1],8*k)+grp([p],8*k)
def wound(k=1):
    """Where she put the shard in. It was never made for her: the plate is torn from throat to rib, and her armour has grown fingers to hold it down."""
    x,y=CORE; Q=lambda P,s=1,t=1:[(x+u*s,y+v*t) for u,v in P]; o=''
    H0=[(-4,-122),(12,-92),(34,-74),(30,-40),(52,-14),(42,24),(50,52),(26,84),(18,112),(2,146),(-12,110),(-34,90),(-32,54),(-52,24),(-42,-12),(-48,-46),(-24,-74),(-20,-100)]
    for P in ([(44,48),(66,58),(73,71),(92,77),(97,92),(118,100)],[(-30,66),(-43,76),(-45,90),(-58,98),(-61,110)],[(10,106),(24,114),(27,127),(42,134)]): o+=crack(Q(P),7,k)
    rim=Part(poly(Q(H0,1.16,1.07)),PLATE[3],fil(poly(Q([(60,-130),(0,-130),(10,0),(0,160),(80,160)],1.1)),PLATE[0]),3.6*k,cut=3)
    hole=Part(poly(Q(H0)),ICE[0],fil(poly(Q(H0,.78,.86)),ICE[1])+fil(poly(Q(H0,.52,.70)),ICE[2]),3.6*k,cut=3)
    S=lambda P:[(x+rot2(p,5)[0],y+rot2(p,5)[1]) for p in P]
    top,rt,rb,bot,lb,lt,mt,mb=S([(2,-112),(29,-52),(26,48),(-2,122),(-27,50),(-26,-48),(5,-42),(3,52)])
    cr=Part(poly([top,rt,rb,bot,lb,lt]),ICE[1],fil(poly([top,mt,lt]),'#FFFFFF')+fil(poly([top,rt,mt]),ICE[2])+fil(poly([lt,mt,mb,lb]),ICE[2])+fil(poly([mt,rt,rb,mb]),ICE[1])+fil(poly([lb,mb,bot]),ICE[1])+fil(poly([mb,rb,bot]),ICE[0])
        +fil(poly(S([(0,-70),(13,-8),(2,66),(-15,2)])),'#FFFFFF'),3.4*k,over=lin('M%.1f,%.1f L%.1f,%.1f'%(*mt,*mb),2,ICE[0]),cut=3)
    cl=''                                                                      # hooks that grow out of the plate and close over the shard
    for P,u in (([(676,722,0),(690,676,9),(722,656,14),(756,674,11),(784,716,0)],.4),([(676,800,0),(694,762,9),(722,750,14),(752,768,11),(774,812,0)],.4),([(906,716,0),(886,668,10),(850,646,15),(808,664,12),(776,708,0)],-.4),([(900,808,0),(882,764,10),(848,746,15),(806,764,12),(772,812,0)],-.4)):
        r=Rib(P); cl+=grp([Part(r.d,PLATE[0],r.tone(.30,PLATE[1])+r.tone(-.1,PLATE[2])+r.strand(.12,.92,u,u,5.5,PEARL[0],peak=.4),3.2*k,rib=r)],5*k)
    return o+grp([rim],4*k)+hole.svg()+grp([cr],3*k)+cl
def neck(k=1):
    n=Part(shp([(712,498,'c'),(728,560),(722,618),(768,650,'c'),(846,622),(840,560),(838,470,'c')]),SUIT[0],fil(shp([(770,480,'c'),(790,560),(784,650,'c'),(870,640,'c'),(860,460,'c')]),SUIT[2])+''.join(brush([(718,556+i*17),(752,572+i*17),(790,570+i*17),(840,548+i*17)],3.2*k,INK,.5,.5) for i in range(5))
        +fil(shp([(712,498,'c'),(730,536),(770,548),(800,520),(840,470,'c'),(700,470,'c')]),INK),4.2*k)
    return grp([n],7*k)
def collar_far(k=1):
    p=Part(shp([(768,648,'c'),(740,628),(712,592),(690,548),(652,506,'c'),(658,560),(676,604),(706,640),(740,664,'c')]),PLATE[0],fil(shp([(768,648,'c'),(730,626),(704,590),(690,556,'c'),(676,580,'c'),(720,660,'c')]),PLATE[1])+fil(shp([(768,646,'c'),(740,628),(712,592),(692,552,'c'),(706,600),(736,640)]),ICE[1]),4*k)
    return grp([p],7*k)
def collar_near(k=1):
    p=Part(shp([(770,652,'c'),(794,604),(836,560),(872,508),(890,436,'c'),(916,500),(918,566),(898,620),(850,660),(800,668,'c')]),PLATE[0],fil(shp([(892,430,'c'),(890,520),(862,590),(812,672,'c'),(930,680,'c'),(940,430,'c')]),PLATE[1])+fil(shp([(908,470,'c'),(906,560),(880,620),(840,672,'c'),(960,680,'c'),(960,430,'c')]),PLATE[2]),4*k,
        over=brush([(774,650),(797,607),(840,563),(876,510),(889,446)],11*k,INK,.8,.3)+brush([(778,650),(801,610),(844,567),(879,514),(890,456)],5.4,PEARL[0],.9,.3)+crack([(790,648),(801,630),(799,614),(812,600),(811,584),(824,570),(823,552)],7,k))
    return grp([p],7*k)
def blade(P,k,sh,hl,tr=None):
    o=''.join(fil(shp(q),PLATE[c]) for q,c in sh)+brush(hl,21,PLIT,0,0)+brush(hl,7,PLATE[3],0,0)
    return Part(shp(P),PLATE[0],o,4*k,over=(brush(tr,10.5*k,INK,.6,.1)+brush(tr,5,PEARL[0],.6,.1)) if tr else '',cut=8)
def shoulder_near(k=1):
    c=blade([(930,752,'c'),(976,770),(1010,812),(1040,896,'c'),(994,860),(936,836,'c')],k,[([(930,800,'c'),(990,826),(1046,900,'c'),(960,900,'c')],1)],[(946,768),(978,784),(1000,812)],[(934,830),(990,852),(1030,884)])
    b=blade([(922,684,'c'),(984,706),(1030,752),(1072,846,'c'),(1010,800),(930,776,'c')],k,[([(922,732,'c'),(1000,762),(1078,850,'c'),(980,830,'c')],1)],[(946,702),(986,720),(1014,750)],[(930,770),(1006,792),(1060,834)])
    a=blade([(842,622,'c'),(890,606),(950,614),(1010,648),(1064,706),(1112,806,'c'),(1034,744),(950,716),(886,702),(852,668)],k,[([(860,664,'c'),(950,676),(1040,718),(1112,804,'c'),(1010,780,'c'),(870,730,'c')],1)],[(892,624),(950,638),(1010,672)],[(858,664),(890,693),(952,707),(1036,734),(1096,790)])
    return grp([c],7*k)+grp([b],7*k)+grp([a],8*k)
def shoulder_far(k=1):
    b=blade([(700,690,'c'),(646,700),(604,736),(566,800,'c'),(620,770),(690,762,'c')],k,[([(700,740,'c'),(640,746),(566,804,'c'),(690,800,'c')],1)],[(680,700),(646,710),(616,736)],[(692,758),(624,764),(580,792)])
    a=blade([(752,622,'c'),(692,612),(626,644),(574,694),(528,776,'c'),(592,726),(660,700),(728,704,'c')],k,[([(740,668,'c'),(660,676),(590,708),(524,780,'c'),(600,760,'c'),(730,720,'c')],1)],[(724,626),(680,630),(626,660)],[(724,698),(658,694),(590,720),(542,764)])
    return grp([b],7*k)+grp([a],8*k)
def arm_near(k=1):
    """Behind her back. She does not need it for this."""
    f=cloth([(1078,930,32),(1010,990,30),(930,1010,24),(880,1000,20)],CLOTH,k,((.1,.8,.2,.2,.3,1),))
    u=cloth([(960,720,42),(1006,800,39),(1054,880,34),(1086,936,28)],CLOTH,k,((.1,.6,.4,.4,.14,3),(.6,.95,-.7,.3,.3,2),(.55,.85,.8,.0,.2,1)),inside=brush([(1016,762),(1050,822),(1080,886)],5,RIM,0,0))
    e=blade([(1030,846,'c'),(1078,862),(1112,910),(1150,1010,'c'),(1092,976),(1046,968,'c'),(1056,910)],k,[([(1070,890,'c'),(1092,930),(1156,1016,'c'),(1050,990,'c')],1)],[(1056,862),(1082,882),(1102,914)],[(1052,962),(1096,966),(1138,996)])
    return grp([f],7*k)+grp([u],8*k)+grp([e],7*k)
def finger(P,k=1,w=(12,10.5,8.6,5.2),lit=True):
    """Long, five separate ones, each ends in a point of dark glass."""
    e=np.array(P[-1])-np.array(P[-2]); e=e/np.hypot(*e); Q=[(*p,x) for p,x in zip(P,w)]+[(P[-1][0]+e[0]*34,P[-1][1]+e[1]*34,0)]; r=Rib(Q)
    o=r.tone(.30,PORC[1])+r.tone(-.16,PORC[2])+(r.lit(.62,ICE[2],700) if lit else ''); T=.77
    a,b=r.at(T,-1.1),r.at(T,1.1); o+=fil(poly([a,b]+list(r.path(T,1,1.3))+list(r.path(1,T,-1.3))),PLATE[1])+r.strand(T+.01,.97,.3,.2,3.4,ICE[1],a=.6)+brush([a,r.at(T-.02,0),b],2.8*k,INK,1,1)
    ov=''.join(brush([r.at(t,-.7),r.at(t+.012,0),r.at(t,.5)],2.2*k,PORC[2],0,0) for t in (.30,.56))
    L=list((r.xy+r.N*r.w[:,None])[2:]); Q2=list((r.xy-r.N*r.w[:,None])[2:]); return Part(r.d,PORC[0],o,3*k,over=ov,rib=r,edge='M'+' L'.join(f'{x:.1f},{y:.1f}' for x,y in L+Q2[::-1]))
def hand_claw(k=1):
    """Palm down over the opponent. Slowly closing."""
    fs=[finger([(262,776),(212,778),(170,812),(154,862)],k),finger([(256,790),(206,810),(176,858),(176,914)],k,(12.5,11,9,5.4)),finger([(262,806),(222,838),(204,890),(214,944)],k,(12.5,11,9,5.4)),finger([(276,820),(250,858),(242,906),(258,952)],k,(12,10.5,8.6,5))]
    th=finger([(326,808),(322,852),(302,888),(282,908)],k,(14,12,9.5,5.4))
    bk=Part(shp([(352,752),(318,744),(280,754),(250,772),(246,796),(262,824),(292,834),(326,828),(352,806)]),PORC[0],fil(shp([(250,800,'c'),(290,804),(352,784,'c'),(360,840,'c'),(250,850,'c')]),PORC[1])+fil(shp([(262,824,'c'),(300,818),(356,796,'c'),(356,850,'c'),(262,850,'c')]),PORC[2])+brush([(268,768),(294,758),(326,754)],6,PORC[3],0,0),0,
        over=brush([(258,776),(276,770),(298,768)],2.6*k,PORC[2],0,0)+brush([(258,792),(280,788),(304,786)],2.6*k,PORC[2],0,0)+brush([(268,808),(288,804),(308,802)],2.6*k,PORC[2],0,0))
    return grp(fs+[bk,th],4*k,1,1.5)
def arm_far(k=1):
    s=cloth([(690,700,42),(620,776,40),(548,836,36),(500,858,33),(430,836,29),(370,796,24),(340,782,22)],CLOTH,k,((.42,.60,.9,-.2,.26,2),(.36,.55,-.9,.1,.2,1),(.46,.62,-.2,.7,.14,1),(.05,.36,-.5,-.5,.14,3),(.6,.9,-.5,-.5,.12,3)),lit=(.55,'#4E86DC',330))
    # the long plate on the forearm runs out past the elbow into a hook
    v=blade([(338,742,'c'),(392,750),(452,778),(520,806),(570,850),(606,934,'c'),(540,900),(478,886),(420,862),(372,834),(326,822,'c'),(326,782)],k,[([(332,790,'c'),(400,812),(470,846),(540,866),(612,940,'c'),(470,900,'c'),(330,830,'c')],1),([(332,804,'c'),(400,836),(470,870),(540,888),(612,940,'c'),(470,920,'c'),(330,840,'c')],2)],[(372,762),(430,782),(500,812)],[(331,814),(374,828),(424,856),(480,879),(540,893),(592,922)])
    v.over+=brush([(340,747),(331,782),(331,816)],11*k,INK,1,1)+brush([(343,748),(335,782),(335,815)],5.4,PEARL[0],1,1)
    return hand_claw(k)+grp([s],8*k)+grp([v],7.5*k)
def hand_trail(k=1):
    """The other hand, open, carried behind in the fall. Drawn at the wrist (0, 0), fingers along +x."""
    fs=[finger([(70,-24),(118,-36),(160,-34),(198,-16)],k,lit=False),finger([(76,-10),(130,-14),(176,-4),(214,20)],k,(12.5,11,9,5.4),lit=False),finger([(74,6),(126,12),(168,28),(200,56)],k,(12.5,11,9,5.4),lit=False),finger([(66,20),(106,34),(140,56),(164,84)],k,(11.5,10,8,5),lit=False)]
    th=finger([(22,-18),(50,-52),(84,-74),(116,-82)],k,(14,12,9.5,5.4),lit=False)
    bk=Part(shp([(-14,-22),(20,-28),(58,-34),(82,-24),(88,0),(78,26),(52,34),(16,24),(-14,20)]),PORC[0],fil(shp([(-20,8,'c'),(30,10),(90,6,'c'),(90,50,'c'),(-20,40,'c')]),PORC[1])+brush([(4,-16),(36,-22),(66,-22)],6,PORC[3],0,0),0,
        over=''.join(brush([(40,u*.6),(58,u*.8),(76,u)],2.6*k,PORC[2],0,0) for u in (-16,-4,8)))
    return grp([th],4*k,1,1.5)+grp(fs+[bk],4*k,1,1.5)
def vamb(P,k=1):
    """Forearm plate for other poses: along the sleeve, hook past the elbow."""
    r=Rib(P); o=r.tone(.16,PLATE[1])+r.tone(-.25,PLATE[2])+r.strand(.08,.8,.45,.4,20,PLIT,peak=.3)+r.strand(.12,.7,.45,.4,7,PLATE[3],peak=.3); e=[r.at(t,-.86) for t in np.linspace(.02,.99,14)]
    return Part(r.d,PLATE[0],o,4*k,over=brush(e,10.5*k,INK,1,0)+brush(e,5,PEARL[0],1,0)+brush([r.at(.02,-1),r.at(.02,1)],11*k,INK,1,1)+brush([r.at(.045,-1),r.at(.045,1)],5.4,PEARL[0],1,1),cut=8)
def outline(svg,w=5,c=INK): return f'<g style="filter:drop-shadow({w*.5:.1f}px {w*.6:.1f}px 0 {c}) drop-shadow(-{w*.25:.1f}px -{w*.2:.1f}px 0 {c})">{svg}</g>'
def figure(k=1,objs=True,line=True):
    b=(disc('back',k)+hair_back(k)+gown_back(k)+upg(arm_near(k))+legs(k)+gown_front(k)+upg(shoulder_far(k)+f'<g transform="rotate(7 690 700)">{arm_far(k)}</g>'+shoulder_far(k)+neck(k)+collar_far(k)+head(k)+collar_near(k)+torso(k)+wound(k)+shoulder_near(k)+hair_front(k))
       +(comet(1176,1400,.74,k,-24) if objs else '')+disc('front',k)+hair_ends(k)+(moon(350,1180,92,k) if objs else ''))
    return outline(b,5*k) if line else b
class pose:
    """Other angles for one drawing."""
    def __init__(s,**kw): s.kw=kw
    def __enter__(s): s.old={a:globals()[a] for a in s.kw}; globals().update(s.kw)
    def __exit__(s,*a): globals().update(s.old)
FA=-37                                                                          # how far she tips forward in the fall
def fall(k=1,line=True,objs=True):
    """THE FALL. The whole system tips over the opponent: ring, hair, body. A dying star has grown under her hand."""
    L=rot2(LIGHT,-FA)
    with pose(LIGHT=np.array(L),HA=9,UA=-13,SWEEP=[230,-70]):
        fa=(grp([cloth([(690,700,42),(600,672,40),(520,640,36),(470,610,33),(400,560,28),(340,520,23)],CLOTH,k,((.40,.58,.9,-.2,.26,2),(.36,.55,-.9,.1,.2,1),(.05,.36,.5,.5,.14,3)),lit=(.55,'#4E86DC',330))],8*k)
            +grp([vamb([(330,512,31),(400,556,38),(470,602,42),(540,650,36),(590,712,16),(610,764,0)],k)],7.5*k))
        fh=f'<g transform="translate(14,-262) rotate(30 340 780)">{hand_claw(k)}</g>'
        na=(f'<g transform="translate(1196,1016) rotate(52)">{hand_trail(k)}</g>'+grp([cloth([(956,716,42),(1024,786,40),(1086,862,36),(1118,904,33),(1158,962,28),(1190,1010,22)],CLOTH,k,((.1,.45,.4,.4,.14,3),(.45,.62,-.8,.3,.26,2),(.42,.60,.8,.0,.2,1)))],8*k)
            +grp([vamb([(1196,1018,30),(1158,962,36),(1118,900,40),(1086,840,32),(1078,790,16),(1070,750,0)],k)],7.5*k))
        st=''
        if objs:
            P=[(*ring(1.0,1.75),4),(*ring(1.04,2.3),34),(*ring(1.13,2.8),64),(196,1010,88),(152,920,96)]; q=Rib(P)
            st=f'<g class="aura">{fil(q.fat(6*k),INK)}{fil(q.d,ICE[0])}{q.strand(.1,1,.35,.2,70,ICE[1],peak=.8,b=1)}{q.strand(.3,1,.1,0,30,ICE[2],peak=.8,b=1)}{q.strand(.2,1,-.6,-.7,14,DUST[1],peak=.8)}{q.strand(.3,1,-.3,-.35,8,DUST[1],peak=.8)}</g>'+dying(140,850,172,k,82)
        b=(disc('back',k)+hair_back(k)+gown_back(k)+legs(k)+gown_front(k)+upg(shoulder_far(k)+neck(k)+collar_far(k)+head(k)+collar_near(k)+torso(k)+wound(k))+upg(fh+fa+shoulder_far(k))
           +disc('front',k)+hair_ends(k)+upg(na+shoulder_near(k)+hair_front(k))+st)
        if line: b=outline(b,5*k)
    return f'<g transform="rotate({FA} {UC[0]} {UC[1]})">{b}</g>'
BG,FLOOR,SPACE='#cfe7ea','#b5d3d8','#141A44'
def pale(svg,w=3.5): return f'<g style="filter:drop-shadow({w}px 0 0 #A9CDF5) drop-shadow(-{w}px 0 0 #A9CDF5) drop-shadow(0 {w}px 0 #A9CDF5) drop-shadow(0 -{w}px 0 #A9CDF5)">{svg}</g>'
FS,FX,FY=.5125,16,42                                                            # figure on the sheet
def sheet(o):
    b=f'<path d="M0,1040 H1500 V1125 H0Z" fill="{FLOOR}"/><ellipse cx="372" cy="1090" rx="150" ry="13" fill="#8fb4be"/>'
    b+=at(figure(),FX,FY,FS)
    b+=title('C: THE COLLAPSED STAR',48,78,40)+note('Qualm. Villain, floating psychic.',50,112,20)+note('Concept, not a game model.',50,138,16)
    # face
    x,y,w,h,z=846,84,330,400,1.42; b+=title('UP CLOSE',x,64,26)+f'<clipPath id="fc"><path d="M{x},{y}h{w}v{h}h-{w}Z"/></clipPath><g clip-path="url(#fc)"><path d="M{x},{y}h{w}v{h}h-{w}Z" fill="#34458F"/>'+at(figure(.62,objs=False,line=False),x-z*552,y-z*316,z)+f'</g><path d="M{x},{y}h{w}v{h}h-{w}Z" fill="none" stroke="{INK}" stroke-width="6"/>'
    # black and small
    b+='<filter id="blk" color-interpolation-filters="sRGB"><feColorMatrix values="0 0 0 0 .078  0 0 0 0 .063  0 0 0 0 .165  0 0 0 1 0"/></filter><filter id="gry" color-interpolation-filters="sRGB"><feColorMatrix type="saturate" values="0"/></filter>'
    b+=title('IN BLACK',1206,64,26)+f'<g filter="url(#blk)">{at(figure(1.5),1190,56,.178)}</g>'
    q=64/1756; b+=''.join(f'<g{e}>{at(figure(1.7),X,408,q)}</g>' for X,e in ((1206,''),(1292,' filter="url(#gry)"')))+note('64 px',1378,448,18)
    # the fall
    x,y,w,h=846,552,606,470; z=.318; b+=title('THE FALL',x,538,26)+f'<clipPath id="ac"><path d="M{x},{y}h{w}v{h}h-{w}Z"/></clipPath><g clip-path="url(#ac)"><path d="M{x},{y}h{w}v{h}h-{w}Z" fill="{SPACE}"/>'
    b+=f'<circle cx="{x+470}" cy="{y+610}" r="330" fill="#1D2658"/><circle cx="{x+498}" cy="{y+640}" r="330" fill="#192050"/>'+stars((x+16,y+16,x+88,y+150),4,6,.8)+stars((x+14,y+170,x+60,y+262),9,3,.8)+stars((x+400,y+16,x+w-16,y+250),8,13,.8)+stars((x+470,y+270,x+w-16,y+h-30),15,6,.8)+stars((x+16,y+330,x+30,y+h-20),2,2,.8)
    b+=at(pale(fall(1.25),3),x+38,y-60,z)+f'</g><path d="M{x},{y}h{w}v{h}h-{w}Z" fill="none" stroke="{INK}" stroke-width="6"/>'
    b+=note('The light of a star still arrives when the star is long gone. So do her blows.',x,1090,16.5)
    render(o,b,1500,1125,BG)
if __name__=='__main__':
    m=sys.argv[1] if len(sys.argv)>1 else 'work'; W=OUT+'/work'; os.makedirs(W,exist_ok=True); o=sys.argv[2] if len(sys.argv)>2 else W+'/qualm_c_work.png'
    if m=='work': render(o,at(figure(),-90,-130,.62),900,1120,'#cfe7ea')
    if m=='crop': x,y,w,h=map(float,sys.argv[3:7]); s=1200/w; render(o,f'<g transform="scale({s}) translate({-x},{-y})">{figure()}</g>',1200,int(h*s),'#cfe7ea')
    if m=='act': render(o,at(fall(),70,-40,.62),1100,1130,'#cfe7ea')
    if m=='actcrop': x,y,w,h=map(float,sys.argv[3:7]); s=1200/w; render(o,f'<g transform="scale({s}) translate({-x},{-y})">{fall()}</g>',1200,int(h*s),'#cfe7ea')
    if m=='sheet': sheet(o if len(sys.argv)>2 else OUT+'/qualm_c.png')
    if m=='figure':
        from PIL import Image
        t=W+'/_f.png'; render(t,at(figure(),60,60,.62),1100,1300); im=Image.open(t); bb=im.getchannel('A').point(lambda v:255 if v>8 else 0).getbbox(); print('box',bb,'units',[round((v-60)/.62) for v in bb])
        z=.62*892/(bb[3]-bb[1]); w=int((bb[2]-bb[0])*z/.62)+9; render(o if len(sys.argv)>2 else OUT+'/qualm_c_figure.png',at(figure(),4-(bb[0]-60)*z/.62,4-(bb[1]-60)*z/.62,z),w,900)

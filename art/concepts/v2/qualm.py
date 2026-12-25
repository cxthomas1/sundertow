"""Concept sheet v2: Qualm, the back of the giant's mind.
python3 art/concepts/v2/qualm.py sheet | figure            -> out/concepts/v2/qualm.png, qualm_figure.png
python3 art/concepts/v2/qualm.py work | verdict | crop OUT x y w h | zoom OUT x y w h [scale]   to look closer
Her outline is a question mark: the hair is the hook, she is the stem, the bolt that was never screwed in is the dot, and the empty hole sits in her crown.
How it works: every form is a Part (shape, tones, thin line); grp() puts one heavy line round Parts that belong together; Rib is a tube or ribbon that
finds its own hard-edged shade from the light; lean() bends the whole body; k = ink factor, so that small pictures keep a readable line."""
import math, os, sys, subprocess, tempfile
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import ROOT, f64, title, note, INK
OUT=os.path.join(ROOT,'out/concepts/v2')
# ------------------------------------------------------------------ geometry
def _tan(P,i,closed):
    n=len(P); a=P[(i-1)%n] if closed or i>0 else P[i]; b=P[(i+1)%n] if closed or i<n-1 else P[i]
    d=np.array(b[:2],float)-np.array(a[:2],float); l=np.hypot(*d) or 1; return d/l
WARP=[None]
def lean(p):
    """Bends the whole body: she leans back on nothing. Hips forward, near shoulder low, near hip high."""
    x,y=p[0],p[1]; f=np.clip((y-600)/1270,0,1); dx=-58*math.sin(math.pi*f)+30*f*f
    a=np.interp(y,[640,760,900,1060,1260,1500],[3,7,2,-4,-2,0]); return (x+dx,y+math.tan(math.radians(a))*float(np.clip(x-815,-170,170)),*p[2:])
class flat_on:
    def __enter__(s): s.o=WARP[0]; WARP[0]=None
    def __exit__(s,*a): WARP[0]=s.o
def warped(f):
    def g(*a,**k):
        o=WARP[0]; WARP[0]=lean
        try: return f(*a,**k)
        finally: WARP[0]=o
    return g
def bez(P,closed):
    if WARP[0]: P=[WARP[0](p) for p in P]
    n=len(P); out=[]; cor=lambda i: len(P[i%n])>2 and P[i%n][2]=='c'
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
    """Even points on the smooth open curve; extra values (width) are carried along."""
    xy=[]; ex=[]; B=bez([p[:2] for p in P],False)
    for k,(a,b,c,e) in enumerate(B):
        for t in np.linspace(0,1,n,endpoint=False):
            u=1-t; xy.append(u**3*a+3*u*u*t*b+3*u*t*t*c+t**3*e)
            if len(P[0])>2: s=t*t*(3-2*t); ex.append(P[k][2]*(1-s)+P[k+1][2]*s)
    xy.append(B[-1][3]); 
    if len(P[0])>2: ex.append(P[-1][2])
    return np.array(xy),np.array(ex)
def normals(xy):
    d=np.gradient(xy,axis=0); l=np.hypot(d[:,0],d[:,1]); l[l==0]=1; d/=l[:,None]; return np.stack([d[:,1],-d[:,0]],1)   # left of the direction of travel
def ribbon(P,n=10):
    xy,w=sample(P,n); N=normals(xy); return poly(list(xy+N*w[:,None])+list((xy-N*w[:,None])[::-1]))
def render(out,body,w,h,bg='#cfe7ea',scale=1):
    svg=(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><style>@font-face{{font-family:D;src:url(data:font/ttf;base64,{f64("SundertowDisplay.ttf")})}}'
         f'@font-face{{font-family:I;src:url(data:font/otf;base64,{f64("Inter-SemiBold.otf")})}}.d{{font-family:D;fill:{INK}}}.s{{font-family:I;fill:{INK}}}</style>'
         +(f'<rect width="{w}" height="{h}" fill="{bg}"/>' if bg else '')+body+'</svg>')
    with tempfile.TemporaryDirectory() as t:
        open(t+'/s.html','w').write('<meta charset="utf-8"><body style="margin:0;background:transparent">'+svg)
        open(t+'/s.js','w').write("const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:%d,height:%d},deviceScaleFactor:%s});await p.goto('file://%s/s.html');await p.waitForTimeout(200);await p.screenshot({path:%r,omitBackground:true});await b.close()})()"%(w,h,scale,t,os.path.abspath(out)))
        subprocess.run(['node',t+'/s.js'],check=True,timeout=90)
# ------------------------------------------------------------------ ink and tone
SKIN=('#E3AE8A','#B9766A','#7E4557','#F8D6BA')       # base, shade, deep, light
HAIR=('#D5DBF0','#939CCB','#565B97','#FFFFFF')
WINE=('#66102F','#3D0A28','#22071B','#A42B4E')
NIGHT=('#3A3558','#262140','#181330','#6A6694')      # trousers, boots
CREAM=('#F5EAD2','#C3AFA9','#837088','#FFFFFF')
LIN=('#1597AE','#0C5C79','#0A3853','#6FE3EC')
FIRE=('#22CDE4','#0F5F86','#C6FBFF')
IRON=('#4A4766','#2E2A47','#1D1930','#7F7C9E')
BRS=('#E3A63C','#9A5A24','#5E3018','#FFE09A')
LIP='#8E2743'
LIGHT=np.array([-.62,-.70]); LZ=.36                  # key light from the upper left
_n=[0]
def nid(): _n[0]+=1; return f'q{_n[0]}'
def fil(d,c,o=1): return f'<path d="{d}" fill="{c}"'+(f' opacity="{o}"' if o!=1 else '')+'/>'
def lin(d,w,c=INK): return f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{w:.2f}" stroke-linecap="round" stroke-linejoin="round"/>'
def taper(t,peak,a,b):
    f=lambda x:np.clip(np.sin(np.pi/2*np.clip(x,0,1)),0,1)**.8
    return np.where(t<peak,a+(1-a)*f(t/max(peak,1e-6)),b+(1-b)*f((1-t)/max(1-peak,1e-6)))
def brush(P,w,c=INK,a=0,b=0,n=10,peak=.5):
    """Tapered stroke: full width w at `peak`, a and b = share of w left at the ends."""
    xy,_=sample([p[:2] for p in P],n); t=np.linspace(0,1,len(xy)); k=taper(t,peak,a,b)
    N=normals(xy); h=(w/2*k)[:,None]; return fil(poly(list(xy+N*h)+list((xy-N*h)[::-1])),c)
class Part:
    """One solid shape: d, base colour, tones inside (clipped), thin contour lw, extra ink on top."""
    def __init__(s,d,base,inside='',lw=4.5,over='',rib=None,cut=4,edge=None): s.d,s.base,s.inside,s.lw,s.over,s.rib,s.cut,s.edge=d,base,inside,lw,over,rib,cut,edge or d   # cut = how far a corner may reach, 0 = round
    def svg(s):
        i=nid(); return (f'<clipPath id="{i}"><path d="{s.d}"/></clipPath><path d="{s.d}" fill="{s.base}"/>'+(f'<g clip-path="url(#{i})">{s.inside}</g>' if s.inside else '')
            +(lin(s.edge,s.lw) if s.lw else '')+s.over)
def grp(parts,w=9,ox=1.5,oy=2.5):
    """Parts that belong together: one heavy line round all of them, a little heavier on the shadow side. Pointed ends stay pointed."""
    ps=[p for p in parts if isinstance(p,Part)]; o=''
    for p in ps if w else []:
        if p.rib: r=p.rib; o+=f'<path d="{r.fat(w)}" fill="{INK}" transform="translate({ox},{oy})"/>'
        else: o+=f'<path d="{p.d}" fill="{INK}" stroke="{INK}" stroke-width="{2*w:.1f}" stroke-linejoin="{'miter' if p.cut else 'round'}" stroke-miterlimit="{p.cut or 4}" transform="translate({ox},{oy})"/>'
    return o+''.join(p.svg() if isinstance(p,Part) else p for p in parts)
class Rib:
    """A ribbon or tube along a curve of (x, y, half width). u = -1 (right of travel) .. 1 (left of travel), t = 0 .. 1."""
    def __init__(s,P,n=16):
        xy,w=sample(P,n); l=np.r_[0,np.cumsum(np.hypot(*np.diff(xy,axis=0).T))]; s.len=l[-1]; m=max(24,int(s.len/5)); g=np.linspace(0,l[-1],m)
        s.xy=np.stack([np.interp(g,l,xy[:,0]),np.interp(g,l,xy[:,1])],1); s.w=np.interp(g,l,w); s.N=normals(s.xy); s.t=np.linspace(0,1,m); s.m=m
        s.d=poly(list(s.xy+s.N*s.w[:,None])+list((s.xy-s.N*s.w[:,None])[::-1]))
    def fat(s,w):
        h=s.w+w*np.clip(s.w/9,0,1); a,b=s.xy[0],s.xy[-1]; ea=(s.xy[0]-s.xy[1]); eb=(s.xy[-1]-s.xy[-2]); ea=ea/np.hypot(*ea); eb=eb/np.hypot(*eb)
        L=s.xy+s.N*h[:,None]; R=s.xy-s.N*h[:,None]; A=[a+ea*w*1.8] if s.w[0]<=5 else [R[0]+ea*w,L[0]+ea*w]; B=[b+eb*w*1.8] if s.w[-1]<=5 else [L[-1]+eb*w,R[-1]+eb*w]   # a thin end closes in a point
        return poly(A+list(L)+B+list(R[::-1]))
    def at(s,t,u):
        f=lambda a:np.interp(t,s.t,a); return np.array([f(s.xy[:,0])+f(s.N[:,0])*f(s.w)*u, f(s.xy[:,1])+f(s.N[:,1])*f(s.w)*u])
    def path(s,t0,t1,u0,u1=None,m=26):
        u1=u0 if u1 is None else u1; T=np.linspace(t0,t1,m); return np.array([s.at(t,u0+(u1-u0)*(k/(m-1))) for k,t in enumerate(T)])
    def strand(s,t0,t1,u0,u1,w,c,peak=.45,a=0,b=0):
        xy=s.path(t0,t1,u0,u1); t=np.linspace(0,1,len(xy)); k=taper(t,peak,a,b)
        N=normals(xy); h=(w/2*k)[:,None]; return fil(poly(list(xy+N*h)+list((xy-N*h)[::-1])),c)
    def tone(s,th,c,lz=LZ,L=LIGHT):
        """Area of the tube that gets less light than th, as hard-edged patches."""
        g=np.linspace(-1,1,81); a=(s.N@L); S=a[:,None]*g[None]+lz*np.sqrt(np.clip(1-g*g,0,1))[None]; o=''
        for sd in (-1,1):
            row=S if sd==-1 else S[:,::-1]; ok=row>=th; k=np.where(ok.any(1),ok.argmax(1),80); u=g[k] if sd==-1 else -g[k]
            u=np.convolve(np.r_[[u[0]]*4,u,[u[-1]]*4],np.ones(9)/9,'valid')
            e=s.xy+s.N*(s.w*sd*1.06)[:,None]; f=s.xy+s.N*(s.w*u)[:,None]; o+=fil(poly(list(e)+list(f[::-1])),c)
        return o
def lock(P,col=HAIR,seed=1,k=1.0,lw=4.5,n=9,hi=(.2,.45),tip=None,dark=0):
    """One lock of hair: tones from the light, then strands that follow the flow. hi = where the glossy band sits."""
    r=Rib(P); R=np.random.default_rng(seed); base,sh,dp,lt=col; o=r.tone(.24,sh)+r.tone(-.12,dp)
    if tip: o+=''.join(r.strand(tip[0]+R.uniform(0,.12),1.02,u,u*.6,r.w.max()*.55,tip[1],peak=.7,b=.4) for u in np.linspace(-.9,.9,7))
    a=np.sign(np.interp(np.mean(hi),r.t,r.N@LIGHT)) or 1
    for j in range(n):                                                        # shade strands
        u=R.uniform(-.85,.85); t0=R.uniform(0,.75); L=R.uniform(.12,.3); o+=r.strand(t0,min(1,t0+L),u,u+R.uniform(-.12,.12),r.w.max()*R.uniform(.05,.13),sh if R.random()<.75 else dp)
    for j in range(n):                                                        # glossy band
        u=a*R.uniform(-.25,.72); c=np.mean(hi)+R.normal(0,.02); L=(hi[1]-hi[0])*R.uniform(.35,1.1); o+=r.strand(max(0,c-L/2),min(1,c+L/2),u,u,r.w.max()*R.uniform(.05,.2),lt)
    for j in range(max(2,n//3)):                                              # ink strands
        u=R.uniform(-.7,.7); t0=R.uniform(.05,.6); o+=r.strand(t0,min(1,t0+R.uniform(.2,.4)),u,u*.8,3.2*k,INK,peak=.3)
    return Part(r.d,base,o,lw*k,rib=r)
# ------------------------------------------------------------------ the head, drawn 400 units high
FACE=[(104,100),(84,150),(84,190),(75,224),(80,262),(94,312),(112,356),(132,386),(158,396),(186,388),(240,352),(290,300),(308,250),(330,180),(310,80),(200,40)]
def face(q=1.0,eyes='idle'):
    b,s,dp,l=SKIN; e=FACE; o=''
    # planes: side of the head, hollow cheek, socket, nose, under the lip
    o+=fil(shp([(330,120),(276,150,'c'),(262,196),(268,236,'c'),(236,268),(210,300),(204,338,'c'),(196,356),(172,374),(166,400,'c'),(340,400,'c')]),s)
    o+=fil(shp([(330,230,'c'),(300,262),(262,312),(214,356),(176,382),(170,402,'c'),(340,402,'c')]),dp,.75)
    o+=fil(shp([(160,178,'c'),(150,200),(147,232),(140,262),(146,276),(136,290,'c'),(118,289,'c'),(130,272),(136,240),(136,206),(140,184,'c')]),s)
    o+=fil(shp([(88,176,'c'),(110,170),(136,184),(134,200,'c'),(110,186),(90,192,'c')]),s)+fil(shp([(162,184,'c'),(210,160),(262,166),(268,190,'c'),(216,176),(170,200,'c')]),s)
    o+=fil(shp([(124,357,'c'),(142,362),(166,354,'c'),(150,369)]),s)
    o+=fil(shp([(196,250,'c'),(226,238),(256,216,'c'),(244,240),(214,262)]),l)+fil(shp([(80,232,'c'),(90,238),(96,252,'c'),(86,256)]),l)+fil(shp([(118,118,'c'),(150,104),(206,104,'c'),(160,116)]),l)
    o+=fil(shp([(118,232,'c'),(127,226),(126,252),(117,268),(113,262)]),l)+fil(shp([(128,376,'c'),(146,372),(156,378),(146,384)]),l,.7)
    f=Part(shp(e),b,o,4.6*q)
    x=''
    # eyes
    def eye(inn,top,out,low,ic,r,wing,cr,near):
        E=[(*inn,'c'),top,(*out,'c'),low]; c=nid(); g=f'<clipPath id="{c}"><path d="{shp(E)}"/></clipPath>'
        lid=[inn,top,out]
        g+=fil(shp([(*inn,'c'),cr[0],cr[1],(*wing,'c'),out,top]),'#8C4A66')                    # painted lid
        g+=fil(shp(E),'#FBF7F0')+f'<g clip-path="url(#{c})">'+fil(shp([(inn[0],inn[1]-30,'c'),(out[0],out[1]-30,'c'),(out[0],out[1]+6),(top[0],top[1]+10),(inn[0],inn[1]+2)]),'#B9A9C6')
        g+=f'<circle cx="{ic[0]}" cy="{ic[1]}" r="{r}" fill="#0A3F5E"/><circle cx="{ic[0]}" cy="{ic[1]}" r="{r*.80:.1f}" fill="#17B7CF"/><path d="M{ic[0]-r*.72:.1f},{ic[1]+r*.05:.1f} A{r*.72:.1f},{r*.72:.1f} 0 0 0 {ic[0]+r*.72:.1f},{ic[1]+r*.05:.1f} Z" fill="#9DF3F5"/>'
        g+=f'<circle cx="{ic[0]}" cy="{ic[1]}" r="{r*.36:.1f}" fill="{INK}"/><circle cx="{ic[0]-r*.36:.1f}" cy="{ic[1]-r*.20:.1f}" r="{r*.22:.1f}" fill="#fff"/></g>'
        g+=brush([inn,top,out,wing],10*q if near else 9*q,INK,.3,0,peak=.62)                     # upper lid with the wing
        g+=brush([(inn[0],inn[1]),low,out],3.4*q,INK,.2,.5,peak=.8)
        g+=brush([(cr[0][0],cr[0][1]),cr[1],(wing[0]-2,wing[1]-9)],3.4*q,'#5A2440',0,0)
        return g
    x+=eye((171,219),(207,202),(253,203),(212,226),(204,207),18.5,(277,186),((175,199),(212,175)),True)
    x+=brush([(250,200),(262,196),(280,193)],5*q,INK,1,0,peak=.1)
    x+=eye((132,219),(111,203),(90,208),(109,225),(108,208),16,(79,196),((128,201),(107,180)),False)
    # brows: the near one is raised, she doubts you
    x+=fil(shp([(163,180,'c'),(168,166),(214,140),(240,138),(276,160,'c'),(238,150),(214,153),(178,176)]),'#4B4F86')+brush([(166,172),(214,146),(240,143),(272,157)],2.6*q,INK,0,0)
    x+=fil(shp([(136,184,'c'),(134,173),(108,166),(92,170),(82,184,'c'),(96,178),(112,177)]),'#4B4F86')+brush([(134,178),(110,170),(94,173)],2.4*q,INK,0,0)
    # nose
    x+=brush([(134,212),(127,236),(116,258),(110,272),(116,284)],4.6*q,INK,0,.3,peak=.75)+brush([(116,284),(124,288),(132,284)],4*q,INK,.4,0)+brush([(136,274),(145,280),(141,289)],3.6*q,'#5A2440',0,0)
    # mouth: closed, one corner knows better
    x+=fil(shp([(108,332,'c'),(119,324),(126,320),(133,323),(141,318),(156,321),(176,325,'c'),(156,346),(140,349),(122,345)]),LIP)
    x+=fil(shp([(108,332,'c'),(119,324),(126,320),(133,323),(141,318),(156,321),(176,325,'c'),(156,331),(134,334)]),'#5E1636')
    x+=fil(shp([(127,340,'c'),(140,339),(150,338,'c'),(140,344)]),'#D9808C')
    x+=brush([(106,332),(120,332),(134,334),(156,331),(175,326),(184,321)],4.6*q,INK,.2,0,peak=.4)
    x+=brush([(190,304),(195,316),(192,328)],2.8*q,'#8A4B55',0,0)
    return f,x
def ear(q=1.0):
    b,s,dp,l=SKIN; d=shp([(300,200),(318,184),(338,192),(342,220),(330,252),(312,276),(298,270),(296,236)])
    return Part(d,b,fil(shp([(312,206),(330,204),(330,226),(316,250),(306,262),(306,232)]),s)+fil(shp([(318,212),(328,214),(322,234),(312,246)]),dp),4.4*q,
        # a plain iron clip with a cyan drop
        brush([(306,208),(322,200),(332,212)],3*q,'#5A2440',0,0))
def drop(q=1.0):
    return Part(shp([(306,274,'c'),(316,300),(312,340,'c'),(304,342,'c'),(300,300)]),LIN[0],fil(shp([(312,270,'c'),(320,300),(314,344,'c'),(309,342,'c'),(309,300)]),LIN[1]),4*q)
# ------------------------------------------------------------------ the figure, in units (head = 204, crown to toe about 1440)
HS,HA,HC=.54,8,(806,512)
def H(x,y,*w):
    c,s=math.cos(math.radians(HA)),math.sin(math.radians(HA)); u,v=(x-200)*HS,(y-200)*HS
    return (HC[0]+c*u-s*v,HC[1]+s*u+c*v,*w)
def headg(svg): return f'<g transform="translate({HC[0]},{HC[1]}) rotate({HA}) scale({HS}) translate(-200,-200)">{svg}</g>'
ARC=Rib([(*p,1) for p in ((880,560),(992,600),(1112,580),(1214,476),(1252,326),(1208,160),(1088,44),(912,-8),(730,8),(588,90),(516,208),(502,318),(540,400))],20)
TH=lambda t:np.interp(t,[0,.12,.28,.44,.6,.75,.9,1],[52,72,102,112,92,60,28,8])
FREE=[[(1376,218,27),(1424,118,15),(1434,12,0)],[(820,-88,17),(706,-92,8),(604,-46,0)],[(1392,372,5),(1424,262,6),(1496,160,0)]]   # free ends of three locks in the hero pose
def along(ts,fs,hs): return [(*ARC.at(t,f*TH(t)),h*TH(t)) for t,f,h in zip(ts,fs,hs)]
def hair_back(k=1):
    A=along((0,.14,.3,.46,.6,.74,.88,1),(-.35,-.50,-.56,-.56,-.50,-.36,-.1,0),(.62,.52,.46,.44,.48,.60,.75,0))
    B=along((0,.14,.3,.46,.6,.72,.82),(.45,.52,.52,.50,.52,.75,1.9),(.52,.50,.48,.48,.46,.34,0))
    C=along((.03,.16,.3,.44,.58,.72,.84,.94),(.2,.10,.0,-.10,-.08,.10,-.3,-1.6),(.24,.28,.26,.28,.30,.34,.32,0))
    D=along((.02,.13,.23,.31),(-.55,-1.0,-1.0,-1.03),(.3,.38,.32,.29))+(FREE[0] or along((.48,.60,.70),(-1.35,-1.62,-1.5),(.22,.13,0)))
    E=along((.42,.52,.60),(-.86,-1.0,-1.08),(.05,.20,.24))+(FREE[1] or along((.72,.84,.93),(-1.5,-2.2,-4),(.16,.12,0)))
    G=[(*ARC.at(.19,-1.18*TH(.19)),0)]+(FREE[2] or along((.44,.58,.68),(-1.7,-2.0,-2.3),(.05,.06,0)))
    return grp([lock(D,seed=5,k=k,hi=(.42,.60),n=6),lock(E,seed=8,k=k,n=4,hi=(.3,.6)),lock(G,seed=2,k=k,n=0,lw=3),
        lock(A,seed=11,k=k,n=9,hi=(.50,.72)),lock(B,seed=23,k=k,n=9,hi=(.17,.36)),lock(C,seed=4,k=k,n=6,hi=(.52,.74))],9*k)
def hair_front(k=1):
    cap=Part(shp([H(104,104),H(100,66),H(140,20),H(216,-8),H(316,6),H(396,78),H(428,180),H(404,268),H(352,296),H(330,232),H(312,172),H(262,112),H(196,78),H(150,80)]),HAIR[1],'',4.5*k)
    back=lock([H(196,22,0),H(322,24,34),H(404,108,46),H(474,212,50),*along((.07,.15,.24,.33),(.10,.05,-.1,-.2),(.72,.46,.2,0))],seed=31,k=k,n=7,hi=(.12,.32))
    mid=lock([H(170,54,0),H(262,38,30),H(344,92,42),H(418,186,46),H(506,268,40),*along((.085,.17),(-.42,-.35),(.42,0))],seed=33,k=k,n=7,hi=(.2,.40))
    near=lock([H(158,66,0),H(232,70,19),H(302,108,31),H(362,180,37),H(432,254,36),H(524,312,24),*along((.075,.115),(-1.15,-1.05),(.17,0))],seed=35,k=k,n=7,hi=(.20,.44))
    far=lock([H(184,62,0),H(132,58,20),H(96,86,21),H(76,136,16),H(66,196,12),H(38,250,10),H(-14,272,8),H(-70,246,5),H(-98,196,0)],seed=37,k=k,n=4,hi=(.12,.3))
    far2=lock([H(108,76,3),H(80,120,9),H(58,176,9),H(24,214,7),H(-30,214,0)],seed=38,k=k,n=2,hi=(.2,.5),lw=3.6)
    wisp=lock([H(300,140,0),H(318,232,9),H(304,306,10),H(312,386,8),H(350,446,5),H(404,462,0)],seed=39,k=k,n=2,hi=(.2,.5),lw=3.6)
    return grp([far2],5*k)+grp([cap,back,mid,near,far],7*k)+grp([wisp],0)
# ---- the giant's part: pieces of the back of the skull, enamel over iron, cold lining inside
SC=(826,520)
def pol(a,r,c=SC): return (c[0]+r*math.cos(math.radians(a)),c[1]+r*math.sin(math.radians(a)))
def egg(a): return 1+.07*math.cos(math.radians(a-300))                        # longer towards the back of the skull
def hole(x,y,r,k=1):
    """Where the bolt belongs. Empty."""
    e=lambda q,dx=0,dy=0:shp([(x+dx+q*math.cos(a),y+dy+q*.86*math.sin(a)) for a in np.linspace(0,2*math.pi,11)[:-1]])
    return fil(e(r*1.5),CREAM[1])+fil(e(r*1.42,2,2.5),CREAM[3])+fil(e(r*1.3),IRON[0])+lin(e(r*1.3),3*k)+fil(e(r*.92,1,1),IRON[2])+brush([(x-r*.7,y+r*.35),(x,y+r*.72),(x+r*.7,y+r*.3)],r*.3,LIN[0],0,0)
def plate(a0,a1,r,ths,brk0,brk1,seam=None,chips=(),k=1,lining=40,sh=(0,0),dark=0,bore=None):
    """A piece of the dome. ths = (width at the first break, middle, second break). brk = degrees that the break moves, from the outer edge to the inner."""
    c=(SC[0]+sh[0],SC[1]+sh[1]); q=lambda a,x:pol(a,x*egg(a),c); T=lambda a:np.interp((a-a0)/(a1-a0),[0,.5,1],ths)
    def body(g,d):
        e0=[(*q(a0+b-g,r+d-(ths[0]+2*d)*f),'c') for f,b in brk0]; e1=[(*q(a1+b+g,r+d-(ths[2]+2*d)*f),'c') for f,b in brk1]
        return shp(e0[::-1]+[q(a,r+d) for a in np.linspace(a0,a1,8)[1:-1]]+e1+[q(a,r-T(a)-d) for a in np.linspace(a1,a0,8)[1:-1]])
    A=np.linspace(a0-3,a1+3,14); band=lambda f0,f1,x0=0,x1=1:poly([q(a,r-T(a)*f0) for a in A[int(13*x0):int(13*x1)+1]]+[q(a,r-T(a)*f1) for a in A[int(13*x0):int(13*x1)+1][::-1]])
    n=lambda a:float(np.array(pol(a,1,(0,0)))@LIGHT)                            # how much this part of the dome looks at the light
    lo=poly([q(a,r-T(a)*np.clip(.60+.55*n(a)-dark,-.1,.9)) for a in A]+[q(a,r-T(a)*1.2) for a in A[::-1]]); dp=poly([q(a,r-T(a)*np.clip(.90+.42*n(a)-dark,-.1,1.1)) for a in A]+[q(a,r-T(a)*1.3) for a in A[::-1]])
    o=fil(lo,CREAM[1])+fil(dp,CREAM[2])
    if n((a0+a1)/2)>.2: o+=brush([q(a,r-T(a)*.13) for a in np.linspace(a0+4,a0+(a1-a0)*.62,8)],8,CREAM[3],0,.2)+brush([q(a,r-T(a)*.13) for a in np.linspace(a0+(a1-a0)*.68,a0+(a1-a0)*.76,4)],7,CREAM[3],0,0)
    for a,w,h,ed in chips:                                                    # bites down to the iron
        P=[(*q(a+x*w,(r if ed>0 else r-T(a))-ed*h*y),'c') for x,y in ((-1.3,-.6),(-.9,.30),(-.35,.55),(.0,1),(.35,.62),(.8,.5),(1.1,-.6))]
        o+=fil(shp(P),IRON[0])+brush([P[1][:2],P[2][:2],P[3][:2],P[4][:2],P[5][:2]],9,IRON[2],.3,.3)+lin(shp(P),4*k)
    if seam:
        z=[q(seam+(-1)**i*(1.2+1.5*abs(math.sin(i*1.9)))+2.5*math.sin(i*.55),r-T(seam)*i/15) for i in range(16)]; o+=f'<path d="M'+' L'.join(f'{x:.1f},{y:.1f}' for x,y in z)+f'" fill="none" stroke="{INK}" stroke-width="{3.4*k}" stroke-linejoin="round"/>'
    if bore: o+=hole(*q(bore,r-T(bore)*.46),12,k)
    m=lambda i:(math.sin(math.pi*(.08+.84*i/8)))**.7
    li=shp([(*q(a0+2,r-T(a0)+10),'c')]+[q(a,r-T(a)+10) for a in np.linspace(a0+6,a1-6,5)]+[(*q(a1-2,r-T(a1)+10),'c')]+[q(a,r-T(a)-lining*m(i)) for i,a in enumerate(np.linspace(a1-3,a0+3,9))])
    lin_=Part(li,LIN[0],brush([q(a,r-T(a)-lining*.16) for a in np.linspace(a0,a1,9)],lining*.8,LIN[2],.6,.6)+brush([q(a,r-T(a)-lining*.55) for a in np.linspace(a0+4,a1-4,9)],lining*.35,LIN[1],0,0)+brush([q(a,r-T(a)-lining*.88) for a in np.linspace(a0+8,a0+(a1-a0)*.7,7)],5,LIN[3],0,0),4*k)
    iron=Part(body(2.2,3),IRON[1],brush([(*q(a0+b-1.2,r-ths[0]*f),) for f,b in brk0],5,IRON[3],0,0),4*k,cut=3)
    return [lin_,iron,Part(body(0,0),CREAM[0],o,4.2*k,cut=3)]
def plates(): return [
    (146,187,250,(66,82,54),((0,2),(.3,-2),(.62,5),(1,1)),((0,-3),(.35,1),(.7,-6),(1,-3)),None,((168,7,26,1),),(-16,10),.1),
    (195,264,247,(70,96,80),((0,4),(.28,-1),(.5,3),(.78,0),(1,5)),((0,-9),(.22,-2),(.48,-7),(.75,1),(1,-2)),240,((209,8,32,1),(222,5,22,-1)),(0,0),0),
    (271,328,245,(82,84,48),((0,-3),(.24,2),(.52,-2),(.8,5),(1,2)),((0,-8),(.4,-1),(.68,-7),(1,-4)),None,((306,8,28,1),),(10,-4),0),
    (18,58,262,(66,72,60),((0,0),(.5,4),(1,0)),((0,0),(.5,-4),(1,0)),None,(),(6,4),.2)]
def shell(k=1,only=None):
    o=''
    for a0,a1,r,th,b0,b1,sm,ch,sh,dk in plates(): o+=grp(plate(a0,a1,r,th,b0,b1,sm,ch,k,sh=sh,dark=dk,bore=289 if a0==271 else None),7.5*k)
    for a,r,s,t in ((190.5,292,14,10),(267.5,250,13,40),(334,276,16,70),(137,262,13,20),(268,300,9,15),(206,306,8,50)):
        x,y=pol(a,r); q=[(x+s*m*math.cos(math.radians(t+g)),y+s*m*math.sin(math.radians(t+g)),'c') for g,m in ((0,1.2),(80,.8),(150,1.1),(230,.8),(300,.9))]
        o+=grp([Part(shp(q),CREAM[0],fil(shp([(*q[1][:2],'c'),(x,y,'c'),(*q[4][:2],'c'),(x+3*s,y+3*s,'c')]),CREAM[1]),3.5*k)],5*k)
    return o
def flame(x,y,a,l,w,bend):
    """One tongue: a curved wedge that starts at (x, y) and leans."""
    a=math.radians(a); b=math.radians(bend); P=[(x,y,w)]
    for i,(u,v) in enumerate(((.33,1.0),(.66,.55),(1,0))): P.append((x+l*u*math.cos(a+b*u*u),y+l*u*math.sin(a+b*u*u),w*v))
    return ribbon(P,8)
def aura(k=1,which=(0,1,2)):
    """Cold fire on the skull pieces only. One wind for all tongues, three flat layers."""
    R=np.random.default_rng(7); lay=['','','']
    for (a0,a1,r,th,*_,sh,dk) in [plates()[i] for i in which]:
        a=a0+2
        while a<a1-1:
            big=R.random()<.45; l=R.uniform(120,168) if big else R.uniform(52,84); w=R.uniform(24,30) if big else R.uniform(15,20); c=(SC[0]+sh[0],SC[1]+sh[1])
            wind=-62; d=float(np.clip((wind-a+180)%360-180,-75,75)); bend=d*.75
            for i,(kl,kw,rr) in enumerate(((1,1,-16),(.76,.70,-16),(.48,.42,-14))): x,y=pol(a,(r+rr)*egg(a),c); lay[i]+=fil(flame(x,y,a+d*.12,l*kl,w*kw,bend),(FIRE[1],FIRE[0],FIRE[2])[i])
            a+=w*.42
    return f'<g class="aura">{"".join(lay)}</g>'
# ---- cloth
def cloth(P,col=WINE,seed=1,k=1,folds=(),lw=4.5,th=(.14,-.30),inside=''):
    """A sleeve or trouser leg. folds = (t0, t1, u0, u1, width share, tone 1 shade / 2 deep / 3 light)."""
    r=Rib(P); o=r.tone(th[0],col[1])+r.tone(th[1],col[2]); m=r.w.max()
    for t0,t1,u0,u1,w,c in folds: o+=r.strand(t0,t1,u0,u1,m*w,col[c],peak=.4)
    return Part(r.d,col[0],o+inside,lw*k)
def panel(A,B,tip,col=WINE,k=1,folds=(),cord=0,th=(.10,-.34),lw=4.5):
    """A piece of cloth between two edges A and B (top to tip). cord = 1 or 2: cream cord along edge A or B."""
    a,_=sample([(*p[:2],0) for p in A+[tip]],14); b,_=sample([(*p[:2],0) for p in B+[tip]],14)
    def ev(x,n=40): l=np.r_[0,np.cumsum(np.hypot(*np.diff(x,axis=0).T))]; g=np.linspace(0,l[-1],n); return np.stack([np.interp(g,l,x[:,0]),np.interp(g,l,x[:,1])],1)
    a,b=ev(a),ev(b); d=poly(list(a)+list(b[::-1]))
    with flat_on():
        c=(a+b)/2; w=np.hypot(*(a-b).T)/2; r=Rib([(*c[i],w[i]) for i in range(0,40,3)]); o=r.tone(th[0],col[1])+r.tone(th[1],col[2]); m=w.max()
        for t0,t1,u0,u1,wd,cc in folds: o+=r.strand(t0,t1,u0,u1,m*wd,col[cc],peak=.35)
        ov=''
        if cord: e=[tuple(p) for p in (a if cord==1 else b)[::3]]; n=(b-a if cord==1 else a-b)[::3]; L=np.hypot(*n.T); L[L==0]=1; e=[(p[0]+n[i][0]/L[i]*min(9,L[i]*.4),p[1]+n[i][1]/L[i]*min(9,L[i]*.4)) for i,p in enumerate(e)]; ov=brush(e,13*k,INK,.9,0,peak=.3)+brush(e,6.5,CREAM[0],.9,0,peak=.3)
    return Part(d,col[0],o+ov,lw*k,cut=16)
@warped
def tails_back(k=1):
    D=(LIN[1],LIN[2],'#07263D',LIN[0])
    l=panel([(772,1010),(722,1180),(690,1370),(668,1530)],[(830,1010),(800,1200),(764,1400),(722,1560)],(640,1712),D,k,((.1,.95,.1,.0,.24,1),(.1,.8,-.5,-.4,.12,3)))
    r=panel([(800,1010),(822,1200),(850,1400),(896,1590),(986,1726),(1080,1786)],[(880,1010),(940,1180),(1000,1370),(1034,1540),(1098,1670),(1170,1730)],(1276,1752),D,k,((.1,.95,-.3,-.15,.22,1),(.15,.9,.25,.2,.26,2),(.1,.85,.02,.05,.07,3),(.2,.95,.66,.5,.10,3)))
    return grp([l,r],8*k)
@warped
def legs(k=1):
    fl=cloth([(790,1040,56),(734,1170,60),(680,1290,51),(656,1372,43),(686,1462,42),(750,1540,33),(822,1605,24)],NIGHT,k=k,folds=((.50,.62,-.9,.3,.24,2),(.44,.58,.9,-.1,.16,1),(.05,.4,-.2,.3,.16,2),(.12,.45,.58,.66,.09,3),(.62,.8,.5,.4,.10,3)))
    fb=Part(shp([(724,1494,'c'),(760,1532),(806,1572),(858,1600),(904,1640),(944,1694),(974,1744),(980,1764,'c'),(956,1756),(914,1734),(884,1716,'c'),(868,1732,'c'),(846,1714,'c'),(848,1684),(806,1652),(744,1604),(690,1546,'c')]),NIGHT[1],
        fil(shp([(690,1546,'c'),(760,1590),(840,1640),(900,1700),(985,1766,'c'),(850,1770,'c'),(700,1620,'c')]),NIGHT[2])+brush([(738,1522),(800,1580),(866,1620),(920,1680)],8,NIGHT[3]),4.5*k,over=lin(opn([(730,1500),(712,1530),(694,1542)]),10*k)+lin(opn([(730,1500),(712,1530),(694,1542)]),4.5,CREAM[1])+brush([(836,1592),(842,1630),(832,1668)],4*k,INK,.5,.3))
    nl=cloth([(838,1040,74),(846,1170,69),(842,1300,55),(836,1390,45),(838,1470,45),(828,1580,34),(818,1660,25)],NIGHT,k=k,folds=((.05,.5,.35,.1,.2,2),(.50,.62,-.9,.2,.22,2),(.47,.60,.9,.1,.16,1),(.52,.60,-.2,.5,.10,3),(.08,.46,.70,.72,.09,3)))
    bt=Part(shp([(786,1452,'c'),(798,1424),(832,1386,'c'),(874,1418),(890,1446,'c'),(894,1510),(884,1576),(860,1636),(848,1680),(856,1706,'c'),(844,1748),(836,1790),(822,1832),(806,1862),(782,1896,'c'),(764,1868),(758,1822),(764,1776),(778,1730),(796,1690),(800,1650),(790,1580),(780,1510)]),NIGHT[1],
        fil(shp([(850,1400,'c'),(850,1500),(842,1590),(826,1660),(822,1720),(808,1790),(784,1902,'c'),(900,1880,'c'),(900,1400,'c')]),NIGHT[2])+brush([(800,1450),(802,1520),(810,1590),(812,1640)],11,NIGHT[3],0,0)+brush([(792,1716),(776,1766),(772,1826)],7,NIGHT[3],0,0)
        +brush([(796,1668),(822,1686),(850,1676)],8,NIGHT[2],0,0)+brush([(790,1604),(826,1622),(868,1606)],8,NIGHT[2],0,0)+brush([(868,1470),(872,1520),(860,1580)],5,NIGHT[0],0,0),4.5*k,
        over=lin(opn([(787,1462),(800,1436),(832,1399,'c'),(873,1430),(889,1457)]),11*k)+lin(opn([(787,1462),(800,1436),(832,1399,'c'),(873,1430),(889,1457)]),5,CREAM[1])
        +brush([(794,1646),(824,1660),(858,1642)],13*k,INK,.8,.8)+brush([(796,1644),(824,1657),(855,1640)],6,IRON[0],.8,.8)+grp([Part(shp([(812,1646,'c'),(832,1648,'c'),(831,1668,'c'),(811,1666,'c')]),IRON[0],brush([(815,1650),(829,1652)],3,IRON[3]),3*k)],1.5*k)
        +brush([(782,1890),(806,1856),(822,1824),(836,1782),(844,1744)],6*k,IRON[3],0,.4))
    bt.over+=brush([(762,1804),(784,1788),(810,1794),(830,1812)],4*k,INK,.4,.4)+brush([(820,1700),(808,1744),(790,1788)],3.4*k,INK,0,.4)+fil(shp([(772,1816,'c'),(786,1804),(800,1806,'c'),(790,1840),(780,1862,'c')]),NIGHT[0])+brush([(776,1822),(780,1846)],5,NIGHT[3],0,0)   # vamp seam and toe cap
    he=Part(shp([(850,1684,'c'),(872,1702,'c'),(882,1742,'c'),(858,1752,'c'),(844,1734,'c')]),IRON[1],brush([(866,1706),(872,1736)],5,IRON[3],0,0),4*k)
    return grp([fl,fb],7.5*k)+grp([nl,he,bt],8*k)
@warped
def tails_front(k=1):
    fl=panel([(792,1000),(768,1120),(740,1260),(712,1370),(662,1452)],[(760,1000),(736,1140),(738,1280),(742,1390),(694,1488)],(556,1536),LIN,k,((.3,.95,.2,.2,.3,1),(.3,.9,-.3,-.3,.12,3)))
    f=panel([(732,998),(694,1070),(668,1170),(650,1290),(618,1420)],[(798,1004),(776,1120),(748,1250),(716,1366),(660,1456)],(540,1522),WINE,k,((.03,.9,.2,.05,.26,1),(.15,.95,.6,.4,.2,2),(.05,.75,-.40,-.35,.13,3)),cord=2)
    nl=panel([(812,1004),(850,1140),(884,1290),(936,1440),(1036,1560),(1176,1604),(1300,1560)],[(860,1004),(900,1140),(960,1300),(1040,1420),(1150,1490),(1270,1484),(1360,1430)],(1432,1326),LIN,k,((.35,.98,-.1,-.2,.3,1),(.3,.95,-.75,-.6,.2,2),(.4,.95,.3,.1,.10,3)))
    n=panel([(812,1004),(852,1130),(906,1290),(985,1430),(1092,1514),(1222,1522),(1340,1450)],[(904,998),(954,1080),(1002,1210),(1068,1346),(1160,1424),(1262,1436),(1360,1392)],(1440,1310),WINE,k,((.03,.9,-.1,-.05,.22,1),(.12,.95,-.6,-.4,.22,2),(.05,.75,.36,.3,.12,3),(.0,.35,.8,.7,.16,2),(.3,.95,.70,.55,.10,1)),cord=1)
    return grp([fl,f],8*k)+grp([nl,n],8*k)
@warped
def bodice(k=1):
    b=Part(shp([(748,690,'c'),(700,712),(666,744),(670,800),(668,850),(690,905),(724,956),(740,1000,'c'),(888,1004,'c'),(896,945),(920,880),(946,815),(984,770),(962,724),(904,694,'c'),(856,740),(800,752)]),WINE[0],
        fil(shp([(905,690,'c'),(890,760),(862,830),(880,880),(862,950),(866,1010,'c'),(1000,1010,'c'),(1000,690,'c')]),WINE[1])
        +fil(shp([(674,872,'c'),(716,890),(776,880),(806,850,'c'),(792,898),(766,924),(738,944,'c'),(700,920)]),WINE[1])
        +fil(shp([(838,756,'c'),(832,800),(818,866),(796,936),(780,1004,'c'),(756,1004,'c'),(780,930),(800,860),(812,790),(814,756,'c')]),WINE[1])
        +fil(shp([(690,900,'c'),(716,918),(748,922,'c'),(742,960),(750,1004,'c'),(730,1010,'c'),(712,950)]),WINE[1])
        +fil(shp([(930,790,'c'),(906,866),(884,936),(874,1012,'c'),(1010,1012,'c'),(1010,780,'c')]),NIGHT[1])+fil(shp([(960,780,'c'),(926,880),(904,950),(896,1012,'c'),(1010,1012,'c'),(1010,780,'c')]),NIGHT[2])
        +brush([(926,812),(902,880),(886,946),(880,1000)],6,NIGHT[3],0,0)+brush([(930,790),(906,866),(884,936),(874,1012)],4.4*k,INK,.8,.8)
        +brush([(738,1000),(728,962),(700,930)],11,WINE[2],0,0)+brush([(764,1004),(760,966),(738,936)],9,WINE[2],0,0)+brush([(846,1004),(852,960),(874,920)],11,WINE[2],0,0)+brush([(826,1004),(824,962),(836,926)],8,WINE[2],0,0)
        +brush([(948,756),(912,800),(876,820)],15,WINE[2],0,0)+brush([(938,740),(900,776),(868,786)],8,WINE[2],0,0)+brush([(672,808),(696,826),(724,828)],10,WINE[2],0,0)
        +brush([(686,772),(698,806),(692,850)],12,WINE[3],0,0)+brush([(752,790),(764,820),(758,852)],11,WINE[3],0,0)+brush([(790,770),(788,810),(776,846)],7,WINE[3],0,0)+brush([(752,900),(764,936),(768,964)],7,WINE[3],0,0)+brush([(858,770),(856,806),(846,850)],7,WINE[0],0,0)+brush([(862,880),(850,924),(838,950)],6,WINE[0],0,0),4.5*k,
        over=brush([(716,716),(726,770),(734,850),(740,930),(746,1000)],3.6*k,INK,.2,.6)+brush([(842,744),(838,800),(824,870),(802,940),(788,1000)],13*k,INK,.8,.8)+brush([(840,744),(835,800),(821,870),(799,940),(785,1000)],6,CREAM[0],.9,.9)
        +''.join(grp([Part(shp([(x-24,y+3,'c'),(x+16,y-7,'c'),(x+24,y-2,'c'),(x-14,y+8,'c')]),IRON[0],brush([(x-14,y+2),(x+16,y-5)],3,IRON[3]),3*k)],2*k) for x,y in ((836,790),(827,846),(812,902))))
    belt=Part(shp([(730,966,'c'),(800,982),(898,970,'c'),(902,1008,'c'),(806,1024),(728,1006,'c')]),NIGHT[1],fil(shp([(840,960,'c'),(850,1040,'c'),(920,1040,'c'),(920,950,'c')]),NIGHT[2])+brush([(734,976),(790,990),(830,990)],5,NIGHT[3],0,0)
        +''.join(fil(f'M{x-3},{y-3}h6v7h-6Z',INK) for x,y in ((846,1002),(866,1000),(886,996))),4.5*k)
    sl=Part(shp([(724,1002,'c'),(762,1030),(830,1062),(918,1084,'c'),(926,1058,'c'),(850,1040),(790,1018),(748,1000,'c')]),NIGHT[1],fil(shp([(740,1022,'c'),(830,1056),(930,1078,'c'),(930,1100,'c'),(740,1060,'c')]),NIGHT[2])+brush([(748,1008),(800,1028),(870,1050)],4,NIGHT[3],0,0),4*k)
    tag=Part(shp([(884,1044,'c'),(908,1050,'c'),(906,1086,'c'),(880,1080,'c')]),IRON[0],brush([(888,1050),(886,1076)],4,IRON[3]),3.6*k)
    c1=cloth([(792,966,3),(774,984,7),(772,1010,7),(788,1036,3)],IRON,k=k,lw=3.6); c2=cloth([(800,968,3),(818,986,7),(818,1012,7),(800,1036,3)],IRON,k=k,lw=3.6)       # the clasp: ( )
    yk=Part(shp([(754,692,'c'),(702,702),(658,730),(630,776,'c'),(668,790),(712,776),(752,744,'c')]),WINE[0],fil(shp([(630,780,'c'),(680,768),(730,740),(760,720,'c'),(760,800,'c')]),WINE[1])+brush([(728,706),(690,718),(660,744)],10,WINE[3],0,0)+brush([(748,728),(708,757),(674,769),(642,762)],3.4*k,INK,.6,.6),4.5*k)
    return grp([sl,tag],5*k)+grp([b,belt],8*k)+grp([c1,c2],4*k)+grp([yk],7*k)
@warped
def collar_in(k=1): return grp([Part(shp([(714,618,'c'),(752,640),(850,640),(946,584,'c'),(930,690),(880,740),(770,730),(736,690)]),LIN[1],fil(shp([(740,640,'c'),(840,660),(960,600,'c'),(930,760,'c'),(760,760,'c')]),LIN[2]),4.5*k)],8*k)
@warped
def neck(k=1):
    b,s,d,l=SKIN; n=Part(shp([(772,580),(774,650),(756,712),(800,765,'c'),(850,740),(884,690),(876,640),(884,560)]),b,fil(shp([(770,580,'c'),(800,640),(822,660),(824,720),(812,770,'c'),(900,760,'c'),(900,560,'c')]),s)+fil(shp([(770,580,'c'),(790,640),(846,648),(856,700),(840,770,'c'),(900,760,'c'),(900,560,'c')]),d),4.5*k)
    v=Part(shp([(766,664,'c'),(790,688),(826,690),(862,672),(886,640,'c'),(900,720),(850,770),(800,772),(750,720)]),NIGHT[1],fil(shp([(822,680,'c'),(824,730),(810,780,'c'),(910,780,'c'),(900,640,'c')]),NIGHT[2])+brush([(772,676),(792,696),(824,699)],5,NIGHT[3],0,0),4*k)
    return grp([n,v],7*k)
@warped
def collar_front(k=1):
    n=Part(shp([(840,756,'c'),(852,712),(874,664),(904,620),(952,570,'c'),(958,628),(946,690),(912,732),(872,752)]),WINE[0],fil(shp([(955,570,'c'),(926,646),(890,704),(850,760,'c'),(990,760,'c')]),WINE[1])+brush([(944,606),(926,660),(896,708)],11,WINE[2],0,0)+brush([(842,752),(854,713),(876,666),(906,623),(950,575)],11*k,INK,.8,.5)+brush([(845,750),(858,714),(880,669),(909,627),(947,583)],5.5,CREAM[0],.9,.6),4.5*k)
    f=Part(shp([(806,762,'c'),(792,714),(770,672),(744,640),(712,604,'c'),(710,652),(720,694),(746,724),(776,748)]),WINE[0],fil(shp([(740,730,'c'),(770,730),(806,770,'c'),(740,780,'c')]),WINE[1])+brush([(722,642),(744,684),(778,730)],10,WINE[3],0,0)+brush([(804,758),(790,714),(768,674),(742,642),(714,609)],11*k,INK,.8,.5)+brush([(801,756),(787,716),(765,677),(739,646),(717,617)],5.5,CREAM[0],.9,.6),4.5*k)
    return grp([f,n],7*k)
# ---- hands
def finger(P,k=1,w=(10.5,9.6,8,5.6),nail=None):
    e=np.array(P[-1])-np.array(P[-2]); e=e/np.hypot(*e); Q=[(*p,x) for p,x in zip(P,w)]; Q.append((P[-1][0]+e[0]*5,P[-1][1]+e[1]*5,w[-1]*.5)); r=Rib(Q)
    o=r.tone(.16,SKIN[1])+r.tone(-.42,SKIN[2]); ov=''
    with flat_on():
        for t in (.36,.66): a,b=r.at(t,-.55),r.at(t,.25); ov+=brush([a,(a+b)/2,b],2.2*k,'#7A3F4C',0,0)
        if nail:
            a=r.at(.90,nail*.1); T=r.at(.97,0)-r.at(.8,0); an=math.degrees(math.atan2(T[1],T[0])); o+=f'<g transform="translate({a[0]:.1f},{a[1]:.1f}) rotate({an:.1f})"><ellipse rx="8.5" ry="4.6" fill="{LIN[2]}"/><ellipse cx="-1" cy="-1.5" rx="5" ry="1.5" fill="{LIN[3]}"/></g>'
    L=list((r.xy+r.N*r.w[:,None])[2:]); Q2=list((r.xy-r.N*r.w[:,None])[2:]); return Part(r.d,SKIN[0],o,3.2*k,over=ov,cut=0,edge=poly(L+Q2[::-1])[:-1])
def hand_up(k=1):
    """Palm up, the fingers hold a weight that is not there."""
    fs=[finger([(408,728),(396,692),(396,658),(410,628)],k,(13,11,9,6)),finger([(378,722),(338,690),(318,650),(322,608)],k),finger([(368,732),(322,706),(294,664),(290,620)],k),finger([(366,744),(320,726),(288,692),(277,654)],k),finger([(376,756),(336,748),(306,726),(290,697)],k,(9.5,8.6,7,5))]
    palm=Part(shp([(452,762),(424,722),(396,712),(368,716),(354,734),(362,758),(386,776),(420,798),(440,800)]),SKIN[0],fil(shp([(352,744,'c'),(384,758),(430,776),(460,800,'c'),(420,820,'c'),(350,780,'c')]),SKIN[1])+fil(shp([(400,712,'c'),(416,732),(440,752),(430,730)]),SKIN[1]),0,
        over=brush([(424,722),(398,712),(372,714)],3.4*k,INK,.4,0)+brush([(386,734),(404,742),(424,744)],3*k,'#7A3F4C',0,0)+brush([(362,758),(384,776),(420,798)],3*k,INK,.4,.4))
    return grp(fs[:4]+[palm]+fs[4:],3.6*k,1,1.5)
def hand_down(k=1):
    """Palm down, the wrist bent back: stay."""
    fs=[finger([(1222,1064),(1262,1044),(1292,1022),(1312,994)],k,(9.5,8.6,7,5),1),finger([(1232,1072),(1284,1060),(1326,1042),(1358,1016)],k,nail=1),finger([(1238,1084),(1292,1084),(1336,1074),(1374,1054)],k,nail=1),finger([(1232,1096),(1282,1107),(1322,1108),(1358,1097)],k,nail=1)]
    thumb=finger([(1186,1096),(1214,1126),(1244,1143),(1274,1146)],k,(13,11.5,9,6),nail=1)
    back=Part(shp([(1140,1050),(1170,1044),(1206,1050),(1234,1060),(1246,1080),(1236,1104),(1206,1112),(1172,1100),(1146,1082)]),SKIN[0],fil(shp([(1140,1076,'c'),(1190,1086),(1246,1098,'c'),(1220,1130,'c'),(1140,1110,'c')]),SKIN[1])+brush([(1176,1060),(1206,1064),(1230,1072)],5,SKIN[3],0,0),0,
        over=brush([(1200,1076),(1222,1080),(1240,1084)],2.4*k,'#7A3F4C',0,0)+brush([(1204,1064),(1222,1066),(1236,1072)],2.2*k,'#7A3F4C',0,0)+brush([(1196,1088),(1216,1094),(1234,1097)],2.4*k,'#7A3F4C',0,0))
    return grp(fs+[back,thumb],3.6*k,1,1.5)
def rot(svg,a,x,y,dx=0,dy=0): return f'<g transform="translate({dx},{dy}) rotate({a} {x} {y})">{svg}</g>'
@warped
def arm_far(k=1):
    sl=cloth([(708,752,52),(650,800,46),(598,844,40),(556,856,37),(512,838,36),(466,800,28),(440,780,24)],k=k,folds=((.44,.60,.9,-.2,.26,2),(.40,.55,-.9,.0,.2,1),(.46,.66,.8,.0,.12,1),(.08,.4,.42,.4,.12,3),(.6,.9,.45,.45,.12,3),(.05,.35,-.2,.1,.14,1)))
    cuff=Part(shp([(548,806,'c'),(508,790),(474,762),(450,728,'c'),(430,746),(416,772),(408,800,'c'),(446,826),(488,858),(528,882,'c'),(536,850),(546,830)]),WINE[0],fil(shp([(400,790,'c'),(460,812),(536,838,'c'),(530,890,'c'),(400,850,'c')]),WINE[1])+fil(shp([(400,806,'c'),(470,840),(536,866,'c'),(530,890,'c'),(400,850,'c')]),WINE[2])+brush([(466,762),(498,790),(536,812)],9,WINE[3],0,0)+brush([(451,730),(430,748),(417,773),(410,799)],12*k,INK,.8,.8)+brush([(458,734),(437,752),(424,776),(417,800)],6,CREAM[0],.9,.9),4.5*k)
    return hand_up(k)+grp([sl,cuff],8*k)
def yoke_part(k=1):
    return Part(shp([(906,694,'c'),(960,710),(1004,750),(1028,812,'c'),(988,820),(944,812),(900,788,'c')]),WINE[0],fil(shp([(890,752,'c'),(950,776),(1032,800,'c'),(1010,840,'c'),(890,820,'c')]),WINE[1])+brush([(922,708),(958,726),(988,758)],9,WINE[3],0,0)+brush([(904,768),(944,793),(986,802),(1020,796)],3.4*k,INK,.6,.6),4.5*k)
@warped
def yoke_near(k=1): return grp([yoke_part(k)],8*k)
@warped
def arm_near(k=1):
    sl=cloth([(944,752,52),(976,820,48),(1008,884,42),(1040,936,38),(1082,984,37),(1130,1034,28),(1152,1056,24)],k=k,folds=((.46,.62,.9,-.3,.26,2),(.42,.56,-.9,.1,.2,2),(.48,.66,-.6,.3,.12,1),(.05,.42,.5,.46,.13,3),(.6,.86,.5,.5,.12,3),(.02,.3,-.3,.1,.2,2)))
    cuff=Part(shp([(1078,926,'c'),(1114,968),(1152,998),(1190,1014,'c'),(1186,1046),(1168,1074),(1144,1096,'c'),(1106,1072),(1064,1034),(1020,986,'c'),(1044,968),(1064,946)]),WINE[0],fil(shp([(1030,1010,'c'),(1090,1040),(1186,1062,'c'),(1150,1120,'c'),(1040,1060,'c')]),WINE[1])+fil(shp([(1028,1010,'c'),(1080,1056),(1160,1094,'c'),(1150,1130,'c'),(1040,1060,'c')]),WINE[2])+brush([(1080,946),(1116,982),(1160,1012)],9,WINE[3],0,0)+brush([(1189,1016),(1185,1046),(1167,1074),(1144,1095)],12*k,INK,.8,.8)+brush([(1182,1015),(1178,1044),(1161,1070),(1138,1090)],6,CREAM[0],.9,.9),4.5*k)
    return hand_down(k)+grp([sl,cuff,yoke_part(k)],8*k)
def bolt3(x,y,r,k=1,turn=-18):
    """The bolt she never screwed in: round head, one slot, a little thread below."""
    th=Part(shp([(x-r*.42,y+r*.3,'c'),(x+r*.42,y+r*.3,'c'),(x+r*.38,y+r*1.32,'c'),(x,y+r*1.5,'c'),(x-r*.38,y+r*1.32,'c')]),BRS[1],''.join(brush([(x-r*.5,y+r*(.98+.2*i)),(x+r*.5,y+r*(.86+.2*i))],r*.09,BRS[2],1,1) for i in range(4))+brush([(x-r*.22,y+r*.9),(x-r*.2,y+r*1.5)],r*.14,BRS[0],0,0),4*k)
    e=lambda rx,ry,cx=0,cy=0:shp([(x+cx+rx*math.cos(a),y+cy+ry*math.sin(a)) for a in np.linspace(0,2*math.pi,13)[:-1]])
    side=Part(e(r,r*.80,0,r*.16),BRS[1],brush([(x-r*.9,y+r*.45),(x-r*.4,y+r*.85),(x+r*.2,y+r*.92)],r*.10,BRS[0],0,0),4.5*k)
    c,s=math.cos(math.radians(turn)),math.sin(math.radians(turn)); R=lambda u,v:(x+r*(u*c-v*s*1.0),y+r*.80*(u*s+v*c)-r*.05,'c')
    top=Part(e(r*.94,r*.74,0,-r*.05),BRS[0],fil(shp([(x+r*.2,y-r,'c'),(x+r*.45,y-r*.2),(x+r*.1,y+r*.4),(x-r*.5,y+r*.66,'c'),(x+r*1.2,y+r*1.2,'c'),(x+r*1.2,y-r,'c')]),BRS[1],.55)+brush([(x-r*.76,y-r*.06),(x-r*.52,y-r*.46),(x-r*.05,y-r*.64)],r*.13,BRS[3],0,0),4*k,
        over=fil(shp([R(-.66,-.13),R(.66,-.13),R(.66,.13),R(-.66,.13)]),BRS[2])+lin(shp([R(-.66,-.13),R(.66,-.13),R(.66,.13),R(-.66,.13)]),3.4*k)+brush([R(-.58,.09)[:2],R(.58,.09)[:2]],r*.05,BRS[3],0,0))
    return grp([th,side,top],8*k)
def head(k=1):
    f,x=face(k*1.4); return headg(grp([f],11*k)+x)+headg(grp([drop(1.5*k)],8*k)+grp([ear(1.5*k)],0))
def figure(k=1,aur=True,bolt=True,shl=True,line=True):
    b=((shell(k) if shl else '')+hair_back(k)+tails_back(k)+collar_in(k)+legs(k)+arm_far(k)+tails_front(k)+bodice(k)+neck(k)+head(k)+collar_front(k)+arm_near(k)+hair_front(k)+(bolt3(800,1978,46,k) if bolt else ''))
    return (aura(k) if aur else '')+(outline(b,5*k) if line else b)
def outline(svg,w=5):
    """One more line outside everything, heavier on the shadow side."""
    return f'<g style="filter:drop-shadow({w*.5:.1f}px {w*.6:.1f}px 0 {INK}) drop-shadow(-{w*.25:.1f}px -{w*.2:.1f}px 0 {INK})">{svg}</g>'
# ---- second pose: the verdict
def sleeve(P,k=1,folds=()):
    """Sleeve with its long cuff, for the smaller pictures."""
    r=Rib(P); sl=cloth(P,k=k,folds=folds); q=[(*r.at(t,0),float(np.interp(t,r.t,r.w))+4+4*(t-.6)/.4) for t in np.linspace(.62,1,6)]; c=Rib(q)
    o=c.tone(.14,WINE[1])+c.tone(-.3,WINE[2])+c.strand(.05,.85,.45,.45,9,WINE[3])+brush([c.at(.93,-1.1),c.at(.95,0),c.at(.93,1.1)],15*k,INK,1,1)+brush([c.at(.91,-1.1),c.at(.93,0),c.at(.91,1.1)],7*k,CREAM[0],1,1)
    return grp([sl,Part(c.d,WINE[0],o,4.5*k)],8*k)
class pose:
    """Another head angle, head place, hair arc and shell centre for one drawing."""
    def __init__(s,**kw): s.kw=kw
    def __enter__(s): s.old={a:globals()[a] for a in s.kw}; globals().update(s.kw)
    def __exit__(s,*a): globals().update(s.old)
FLY=Rib([(*p,1) for p in ((590,628),(706,650),(836,612),(950,516),(1070,420),(1220,384),(1370,430),(1440,560),(1400,690),(1310,726))],20)
def turn(svg,a,x,y,dx=0,dy=0,sc=1,mir=False): return f'<g transform="translate({x+dx},{y+dy}) rotate({a}) scale({-sc if mir else sc},{sc}) translate({-x},{-y})">{svg}</g>'
def verdict(k=1,aur=True,shard=True,line=True,big=False):
    """She falls forward through the air, one hand first. The biggest skull piece goes ahead of the hand."""
    fire=''
    with pose(HC=(530,596),HA=3,ARC=FLY,SC=(556,606),FREE=[None]*3):
        sh=shell_at(k,(1,2) if shard else (0,1,2)); fire=aura(k,(1,2) if shard else (0,1,2)) if aur else ''
        back=turn(tails_back(k)+legs(k)+collar_in(k),-35,815,1000); front=turn(tails_front(k)+bodice(k),-35,815,1000)
        nk=turn(neck(k),-22,820,690,-262,82); col=turn(collar_front(k),-30,820,740,-216,98)
        far=turn(hand_down(k),-8,1150,1066,-880,-290,1,True)+sleeve([(596,866,50),(520,852,45),(440,838,38),(386,822,36),(326,798,31),(276,782,25)],k,((.1,.5,.4,.4,.12,3),(.3,.5,-.8,.2,.2,2),(.25,.45,.8,-.1,.16,1)))
        near=turn(hand_down(k),-30,1150,1066,-8,-300)+sleeve([(792,734,52),(858,794,48),(930,842,41),(986,846,38),(1052,820,33),(1120,780,25)],k,((.35,.6,-.9,.2,.24,2),(.4,.6,.9,-.2,.2,1),(.05,.4,.4,.4,.12,3)))
        yoke=turn(yoke_near(k),-24,960,750,-168,-28)
        b=sh+hair_back(k)+back+far+front+nk+head(k)+col+near+yoke+hair_front(k)
    piece=''
    if shard:
        z=2.5 if big else 1; q=k/z
        with pose(SC=(0,0)): piece=grp(plate(142,222,250,(70,104,80),((0,4),(.28,-1),(.5,3),(.78,0),(1,5)),((0,-9),(.22,-2),(.48,-7),(.75,1),(1,-2)),188,((158,8,32,1),),q),7.5*q)
        piece=f'<g transform="translate({560 if big else 282},{850 if big else 800}) scale({z})">{piece}</g>'
        if aur:
            R=np.random.default_rng(3); lay=['','','']
            for a in np.arange(150,226,8.5):
                x,y=pol(a,236,(0,0)); l=R.uniform(70,130); d=float(np.clip((-50-a+180)%360-180,-80,80))
                for i,(kl,kw) in enumerate(((1,1),(.76,.70),(.48,.42))): lay[i]+=fil(flame(x,y,a+d*.15,l*kl,23*kw,d*.8),(FIRE[1],FIRE[0],FIRE[2])[i])
            fire+=f'<g class="aura" transform="translate({560 if big else 282},{850 if big else 800}) scale({z})">{"".join(lay)}</g>'
            fire+=smear(k,((860,170),(560,80),(270,140),(80,330),(20,560),(30,800)),(0,50,110,150,165,140)) if big else smear(k)
    b+=piece; return fire+(outline(b,5*k) if line else b)
def smear(k=1,P=((700,262),(520,262),(350,340),(210,480),(118,640),(92,760)),w=(0,20,44,62,68,60)):
    """The path of the skull piece: filled means it hurts."""
    o=''.join(fil(ribbon([(x+dx,y+dy,q*f) for (x,y),q in zip(P,w)],16),c) for f,c,dx,dy in ((1,FIRE[1],0,0),(.70,FIRE[0],8,10),(.30,FIRE[2],22,22)))
    return f'<g class="aura">{o}</g>'
def shell_at(k,which):
    o=''; P=plates()
    for i in which: a0,a1,r,th,b0,b1,sm,ch,sh,dk=P[i]; o+=grp(plate(a0,a1,r,th,b0,b1,sm,ch,k,sh=sh,dark=dk,bore=289 if a0==271 else None),7.5*k)
    return o
_cols=None
def ghost(svg):
    """A thought: the same drawing pressed flat into cold light."""
    import re
    def m(h):
        c=h.group(0); r,g,b=(int(c[i:i+2],16) for i in (1,3,5)); y=(.3*r+.59*g+.11*b)/255; a,z=((np.array([16,92,132]),np.array([60,214,232])) if y<.35 else (np.array([60,214,232]),np.array([222,253,255]))); f=y/.35 if y<.35 else (y-.35)/.65
        v=(a+(z-a)*f).astype(int); return '#%02x%02x%02x'%tuple(v)
    return re.sub(r'#[0-9a-fA-F]{6}',m,svg)
def rock(x,y,s,seed,turf=False,k=1,col=('#B6A6BC','#84759A','#5B4D78','#E2D6DE'),far=False):
    """A torn-off piece of ground: flat faces, light from the upper left."""
    R=np.random.default_rng(seed); n=R.integers(7,9); A=np.sort(R.uniform(0,2*np.pi,n)*.35+np.linspace(0,2*np.pi,n,endpoint=False)*1.0); r=R.uniform(.72,1.1,n); e=[np.array([x+s*q*math.cos(a)*1.12,y+s*q*math.sin(a)*.86]) for a,q in zip(A,r)]
    c=np.array([x-s*.20,y-s*.16]); c2=np.array([x+s*.28,y+s*.10]); o=''; L=LIGHT/np.hypot(*LIGHT)
    for i in range(n):
        p,q=e[i],e[(i+1)%n]; m=(p+q)/2-np.array([x,y]); l=m@L/np.hypot(*m); t=0 if l>.15 else 1 if l>-.62 else 2; ce=c if (m[0]<0) else c2; o+=fil(poly([p,q,ce]),col[3] if l>.86 else col[t])
    o+=fil(poly([c,c2,e[np.argmax([v[1] for v in e])]]),col[1]); d=poly(e); ov=''.join(brush([c if v[0]<x else c2,(v*.45+(c if v[0]<x else c2)*.55)],3*k,INK,1,0,peak=.05) for v in e[::2])
    tf=''
    if turf:
        top=sorted([v for v in e if v[1]<y-s*.05],key=lambda v:v[0]); g=[(*(v+np.array([0,-s*.05])),) for v in top]
        tf=fil(shp([(*g[0],'c')]+g[1:-1]+[(*g[-1],'c')]+[(g[-1][0]-(g[-1][0]-g[0][0])*f,g[-1][1]+(g[0][1]-g[-1][1])*f+s*(.30 if i%2 else .12),'c') for i,f in enumerate(np.linspace(.04,.96,8))]),'#7FC58E')
    if far: return f'<g opacity=".34">{fil(d,"#9FB3C8")}{fil(poly([c,c2,*[v for v in e if (v-np.array([x,y]))@L<-.1*s]][:2]+sorted([v for v in e if (v-np.array([x,y]))@L<.1*s],key=lambda v:math.atan2(v[1]-y,v[0]-x))),"#7F93AE")}</g>'
    return grp([Part(d,col[0],o+tf,4*k,over=ov,cut=2)],6*k)
def slab(x,y,a=0,s=1,k=1):
    """A piece of pavement with its bench, torn out in one go."""
    G=('#B6A6BC','#84759A','#5B4D78','#E2D6DE'); A,B,C,D=(-128,6),(10,-40),(130,-6),(-14,46)
    und=[(-128,6),(-14,46),(130,-6),(122,30),(96,44),(84,82),(48,88),(30,128),(4,104),(-22,140),(-40,92),(-74,88),(-86,54),(-120,40)]
    u=Part(poly(und),G[1],fil(poly([(-14,46),(130,-6),(122,30),(96,44),(84,82),(48,88),(30,128),(4,104),(-10,120)]),G[2])+fil(poly([(-128,6),(-14,46),(-30,76),(-60,56),(-92,60),(-122,36)]),G[0])
        +brush([(-60,34),(-66,60),(-58,84)],3*k,INK,1,0)+brush([(36,30),(30,64),(44,84)],3*k,INK,1,0)+brush([(-20,60),(-30,96),(-24,130)],3*k,INK,1,0)+brush([(-128,20),(-70,42),(-14,62)],6,'#6FB487',1,1)+brush([(-14,62),(60,34),(130,10)],6,'#3F7F6C',1,1),4*k,cut=2)
    t=Part(poly([A,B,C,D]),'#E9DFE2',fil(poly([(10,-40),(130,-6),(60,20),(-60,-16)]),'#D6C9D4')+''.join(lin(f'M{p[0]},{p[1]} L{q[0]},{q[1]}',3*k,'#8B7FA0') for p,q in (((-82,-9),(34,29)),((-36,-25),(82,12)),((-71,26),(70,-23)))),4*k,cut=2)
    W=lambda p:Part(poly(p),'#C9743A',brush([(p[0][0]+4,p[0][1]+3),(p[1][0]-4,p[1][1]+3)],3,'#F0A964'),3.2*k)
    leg=lambda x0,y0:Part(poly([(x0,y0),(x0+7,y0-2),(x0+7,y0+26),(x0,y0+28)]),IRON[0],'',3*k)
    be=grp([leg(-44,-34),leg(30,-58),W([(-54,-34),(34,-62),(46,-52),(-40,-22)]),leg(-34,-26),leg(40,-52),W([(-58,-66),(30,-94),(31,-82),(-57,-53)]),W([(-57,-50),(31,-78),(32,-68),(-56,-38)])],5*k)
    return f'<g transform="translate({x},{y}) rotate({a}) scale({s})">{grp([u,t],6*k)}{be}</g>'
def lamp(x,y,a,k=1,s=1):
    """A street lamp that is still on. It has not been told."""
    p=cloth([(0,0,7),(0,-90,5),(0,-150,5)],IRON,k=k,lw=3.4); h=Part(shp([(-15,-156,'c'),(15,-156,'c'),(21,-196,'c'),(-21,-196,'c')]),'#FFE08A',fil(shp([(2,-150,'c'),(4,-200,'c'),(24,-200,'c'),(20,-150,'c')]),'#F2B23E'),3.6*k); t=Part(shp([(-27,-196,'c'),(0,-220,'c'),(27,-196,'c')]),IRON[0],'',3.6*k)
    return f'<g transform="translate({x},{y}) rotate({a}) scale({s})">'+grp([p,h,t],6*k)+'</g>'
def foe(a=0):
    """Somebody else, no one in particular."""
    c='#8FA9B8'; l=lambda *p:fil(ribbon(p),c)
    return f'<g transform="rotate({a})">'+fil(shp([(-34,-560),(0,-600),(36,-562),(26,-500),(-24,-500)]),c)+l((0,-500,60),(6,-400,66),(0,-280,54))+l((-40,-470,30),(-120,-420,22),(-190,-470,14))+l((44,-470,30),(120,-400,22),(170,-330,14))+l((-20,-290,40),(-60,-150,28),(-150,-60,18))+l((24,-290,40),(80,-150,28),(60,-10,18))+'</g>'
def star(x,y,r,k=1):
    """Mark of a hit in her colours."""
    P=lambda m:shp([(x+r*m*(1 if i%2==0 else .42)*(1.25 if i%4==0 else .85)*math.cos(i*math.pi/8+.2),y+r*m*(1 if i%2==0 else .42)*(1.25 if i%4==0 else .85)*math.sin(i*math.pi/8+.2),'c') for i in range(16)])
    return fil(P(1),FIRE[1])+fil(P(.74),FIRE[0])+fil(P(.42),'#ffffff')
def at(svg,x,y,s): return f'<g transform="translate({x},{y}) scale({s})">{svg}</g>'
CHIPS=[(WINE[0],'Wine'),(HAIR[0],'Silver'),(NIGHT[1],'Night'),(CREAM[0],'Enamel'),(IRON[0],'Iron'),(LIN[0],'Lining'),(FIRE[0],'Cold fire'),(SKIN[0],'Skin'),(BRS[0],'Brass')]
def sheet(o):
    from kit import swatches
    b='<path d="M0,1010 L1800,1010 L1800,1125 L0,1125Z" fill="#b5d3d8"/><ellipse cx="512" cy="1036" rx="120" ry="14" fill="#8fb4be"/>'
    # hero, with the pieces of street that she has picked up
    S=.465; ox,oy=140,92
    b+=at(rock(500,1020,96,41,far=True)+rock(1330,640,88,12,True,far=True)+rock(1190,1010,70,27,far=True)+rock(250,1010,52,19,far=True)+rock(1500,1190,60,6,far=True)+rock(180,420,40,15,far=True),ox,oy,S)
    b+=at(lamp(322,520,-9,1.1,.95)+rock(330,552,66,3,True,1.1)+rock(1440,830,56,8,False,1.1)+rock(1520,540,50,14,True,1.1)+slab(196,1130,-13,1.25,1.0)+rock(90,930,26,5,False,1.1)+rock(1370,1120,26,21,False,1.1)+rock(90,620,24,9,False,1.1)+rock(1560,1000,22,31,False,1.1)+rock(430,1250,28,17,False,1.1)+rock(236,730,15,33,False,1),ox,oy,S)
    b+=at(figure(1),ox,oy,S)
    b+=title('QUALM',62,112,90)+note("The back of the giant's mind.",64,152,22)+note('Villain, floating psychic.',64,181,22)+note('Concept drawing,',64,208,17)+note('not a game model.',64,230,17)
    # face
    b+=title('UP CLOSE',900,150)+f'<clipPath id="fc"><path d="M900,172h330v410h-330Z"/></clipPath><g clip-path="url(#fc)"><path d="M900,172h330v410h-330Z" fill="#2B2350"/>'+at(figure(.6,line=False),900-1.3*666,172-1.3*386,1.3)+f'</g><path d="M900,172h330v410h-330Z" fill="none" stroke="{INK}" stroke-width="6"/>'
    # black
    b+='<filter id="blk" color-interpolation-filters="sRGB"><feColorMatrix values="0 0 0 0 .114  0 0 0 0 .071  0 0 0 0 .188  0 0 0 1 0"/></filter><filter id="gry" color-interpolation-filters="sRGB"><feColorMatrix type="saturate" values="0"/></filter>'
    b+=title('IN BLACK',1262,150)+f'<g filter="url(#blk)">{at(figure(1.4,aur=False),1206,188,.166)}</g>'
    b+=''.join(f'<g{e}>{at(figure(2.2,aur=a),x,552,.0305)}</g>' for x,e,a in ((1250,' filter="url(#blk)"',False),(1312,'',True),(1374,' filter="url(#gry)"',True)))+note('64 px',1436,592,19)
    # second pose
    b+=title('THE VERDICT',1478,150)+at(verdict(1.15),1450,146,.203)+note('She leans. It lands.',1478,538,20)
    # rule of the kit
    b+=title('SECOND THOUGHTS',900,668)
    b+=at(foe(-14),938,945,.23)+star(949,832,36)+at(verdict(1.6),932,726,.130)
    b+=at(foe(-34),1200,950,.23)+star(1211,832,36)+f'<g opacity=".9">{at(ghost(verdict(1.6)),1195,726,.130)}</g>'
    b+=f'<path d="M1322,740 Q1352,700 1388,706" fill="none" stroke="{INK}" stroke-width="5" stroke-dasharray="12 9"/><path d="M1386,694 L1411,714 L1383,722Z" fill="{INK}"/>'+at(figure(2),1372,738,.09)
    b+=note('1. She hits.',900,988)+note('2. She leaves. Her thought hits again.',1140,988)
    # go big
    b+=title('GO BIG: THE SKULL',1524,668,27)+at(verdict(1.5,big=True),1550,694,.14)
    b+=swatches(CHIPS,900,1022,78,17)
    b+=note('She has thought about it. Twice.',64,1056,22)+note('The bolt under her feet is the one she never screwed in.',64,1088,22)
    render(o,b,1800,1125)
if __name__=='__main__':
    m=sys.argv[1] if len(sys.argv)>1 else 'work'; o=sys.argv[2] if len(sys.argv)>2 else OUT+'/_qualm_work.png'
    if m=='work': render(o,f'<g transform="translate(-90,80) scale(.62)">{figure()}</g>',920,1360)
    if m=='sheet': sheet(OUT+'/qualm.png' if len(sys.argv)<3 else o)
    if m=='figure': f=704/1340; render(OUT+'/qualm_figure.png' if len(sys.argv)<3 else o,at(figure(1),-236*f,162*f,f),int(1340*f),int(2260*f),bg=None)   # 17.6 units tall when she stands, 40 px each
    if m=='zoom': z=float(sys.argv[7]) if len(sys.argv)>7 else 2; x,y,w,h=map(int,sys.argv[3:7]); from PIL import Image; t=o+'.t.png'; _r=render; globals()['render']=lambda a,b,c,d:_r(t,b,c,d,scale=z); sheet(t); Image.open(t).crop((int(x*z),int(y*z),int((x+w)*z),int((y+h)*z))).save(o); os.remove(t)
    if m=='verdict': render(o,f'<g transform="translate(40,-60) scale(.62)">{verdict()}</g>',1000,900)
    if m=='crop': x,y,w,h=map(float,sys.argv[3:7]); s=1300/w; render(o,f'<g transform="scale({s}) translate({-x},{-y})">{figure()}</g>',1300,int(h*s))

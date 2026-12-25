"""Concept sheet: High Five, the right hand. python3 art/concepts/high_five.py [out.png] ; python3 art/concepts/high_five.py zoom out.png = the figure alone, larger"""
import math, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
from kit import _id
def part(d,fill,shade,off=(-20,-14),w=9,inside='',over=''):
    """Like kit.part, but the shade tone is not eaten by the ink: one third more ink on the shadow side, then the shade, then the lit tone."""
    i=_id(); e=w*.35
    return (f'<clipPath id="{i}"><path d="{d}"/></clipPath><path d="{d}" fill="{shade}" stroke="{INK}" stroke-width="{w*2}" stroke-linejoin="round"/><g clip-path="url(#{i})"><path d="{d}" fill="{shade}" transform="translate({-e:.1f},{-e:.1f})"/>'
            f'<path d="{d}" fill="{fill}" transform="translate({off[0]},{off[1]})"/>{inside}</g>{over}')
COB='#2B4FD0'; COB_S='#1a2a84'; COB_L='#7f9dff'; CREAM='#F6F0E2'; CREAM_S='#C9B8C4'; NAVY='#3b3e7e'; NAVY_S='#1f1c48'; NAVY_L='#7476b4'
BEAM='#FF4F7B'; BEAM_S='#c22a63'; PALE='#FFB9C9'; WINE='#8c1747'
LAMP=['#ff62b4','#2fa8ff','#35c66a','#ffc928','#f0372f']; LAMP_S=['#b8327c','#1a63b8','#1c7f4a','#c08212','#97183a']   # little finger .. thumb
LC='#7f9dff'; LC_S='#4a63d2'; CR,CR_S=LC,LC_S; IRON='#4b4866'; WHITE='#fffdf6'
SKINS=['#f2c9a0','#8a5636','#c98a5e','#6b3f2a','#ffd9b8']

def tr(d,a=0,x=0,y=0,s=1.0,sx=1.0):
    """Turn, scale and move the points of an absolute path ('x,y' pairs), so that the light stays where it is."""
    c,n=math.cos(math.radians(a)),math.sin(math.radians(a))
    def f(m):
        u,v=float(m[1])*s*sx,float(m[2])*s
        return f'{u*c-v*n+x:.1f},{u*n+v*c+y:.1f}'
    return re.sub(r'(-?[\d.]+),(-?[\d.]+)',f,d)
def pt(u,v,a,x,y,s=1.0):
    c,n=math.cos(math.radians(a)),math.sin(math.radians(a)); return (u*c-v*n)*s+x,(u*n+v*c)*s+y
def pg(t): return 'M'+' L'.join(t.split())+' Z'
def cob(t,lit=(-18,-10),w=9,**k): return part(pg(t),COB,COB_S,lit,w,**k)
def crm(t,lit=(-16,-10),w=9,**k): return part(pg(t),CREAM,CREAM_S,lit,w,**k)
def nav(t,lit=(-12,-8),w=9,**k): return part(pg(t),NAVY,NAVY_S,lit,w,**k)
def ink(d,w=5): return line(d,INK,w)

# ---------- the crew ----------
def pilot(i,x,y,s=1.0):
    """The same pilot at panel size. Five people with five hats and five moods, not a team in one uniform."""
    I=f'stroke="{INK}" stroke-linecap="round" stroke-linejoin="round"'; C,D=LAMP[i],LAMP_S[i]
    eye=['M-4.5,2.5 L-4.5,3.5 M4.5,2.5 L4.5,3.5','M-6.5,3 L-2.5,3 M2.5,3 L6.5,3','M-4.5,2.5 L-4.5,3.5 M4.5,2.5 L4.5,3.5','M-4.5,3 L-4.5,4 M4.5,3 L4.5,4','M-4.5,2.5 L-4.5,3.5 M4.5,2.5 L4.5,3.5'][i]
    mouth=[f'<path d="M-3.5,7 Q0,10.5 3.5,7" fill="none" {I} stroke-width="2"/>',f'<path d="M-2,8.5 L2.5,8.5" fill="none" {I} stroke-width="2"/>',f'<path d="M-3,8.5 Q2,9.5 4,6.5" fill="none" {I} stroke-width="2"/>',f'<path d="M-3,9.5 Q0,6.5 3,9.5" fill="none" {I} stroke-width="2"/>',f'<path d="M-4,6.5 L4,6.5 Q3,11 0,11 Q-3,11 -4,6.5 Z" fill="{INK}"/>'][i]
    hat=[f'<circle cx="0" cy="-15" r="4.5" fill="#6b2f1d" {I} stroke-width="3"/><path d="M-12,0 Q-12,-11 0,-11 Q12,-11 12,0 Q6,-6 0,-6 Q-6,-6 -12,0 Z" fill="#6b2f1d" {I} stroke-width="3"/>',            # bun
         f'<path d="M-12,-1 Q-13,-14 0,-15 Q13,-14 12,-1 Z" fill="#fffdf4" {I} stroke-width="3.2"/><circle cx="0" cy="-17" r="3.6" fill="#fffdf4" {I} stroke-width="3"/>',                                             # woolly hat
         f'<path d="M-12,-2 Q-10,-13 4,-12 Q12,-10 12,-1 Q4,-8 -12,-2 Z" fill="#2b1a22" {I} stroke-width="3"/><path d="M-13,2 Q-14,-15 0,-15 Q14,-15 13,2" fill="none" {I} stroke-width="5.4"/><path d="M-13,2 Q-14,-15 0,-15 Q14,-15 13,2" fill="none" stroke="#fffdf4" stroke-width="2"/><path d="M-13,0 L-13,6 M13,0 L13,6" {I} stroke-width="7"/>',   # headset
         f'<path d="M-11,-3 Q-11,-15 0,-15 Q11,-15 11,-3 Z" fill="#fffdf4" {I} stroke-width="3.2"/><path d="M-15,-3 L15,-3" {I} stroke-width="5"/>',                                                                    # hard hat
         f'<path d="M-15,-12 Q0,-20 15,-12 L11,-3 L-11,-3 Z" fill="#fffdf4" {I} stroke-width="3.2"/><path d="M-12,-2 Q0,-6 12,-2 L10,0 Q0,-3 -10,0 Z" fill="{INK}" {I} stroke-width="3"/>'][i]                         # captain's cap
    return (f'<g transform="translate({x:.1f},{y:.1f}) scale({s})"><path d="M-13,24 Q-13,12 0,12 Q13,12 13,24 Z" fill="{D}" {I} stroke-width="3.4"/><circle cx="0" cy="2" r="12" fill="{SKINS[i]}" {I} stroke-width="3.6"/>'
            f'<path d="{eye}" fill="none" {I} stroke-width="3.2"/>{mouth}{hat}</g>')
def fl(t,c): return flat(pg(t),c)
def seg(d,a,x,y,s=1.0,w=7,f=COB,sh=COB_S,off=(-9,-4),**k): return part(tr(d,a,x,y,s),f,sh,off,w,**k)

# ---------- the crest: an open right hand, one shared palm plate, every finger ends in one lamp ----------
def finger(i,x,y,a,L,W=23,lit=True,w=7,bend=6):
    """Three tapered joints, root at x,y; each joint leans a little further forward. The last one carries the lamp."""
    o=''; l=(L*.33,L*.29,L*.44); ww=(W,W*.95,W*.90,W*.74)
    for k in range(3):
        p,q,h=ww[k],ww[k+1],l[k]
        if k<2: d=f'M{-p},6 L{-p*1.02},{-h*.35:.1f} L{-q},{-h-3:.1f} L{q},{-h-3:.1f} L{p*1.02},{-h*.35:.1f} L{p},6 Z'
        else: d=f'M{-p},4 L{-p*1.02:.1f},{-h*.60:.1f} Q{-p*.98:.1f},{-h:.1f} {-q*.34:.1f},{-h:.1f} L{q*.26:.1f},{-h:.1f} Q{p*.98:.1f},{-h:.1f} {p*1.02:.1f},{-h*.60:.1f} L{p},4 Z'   # rounded top: a six-sided window with a face in it looks like a coffin
        o+=seg(d,a,x,y,1,w,CR,CR_S)
        if k==2:
            g=f'M{-p*.67:.1f},-5 L{-p*.68:.1f},{-h*.56:.1f} Q{-p*.66:.1f},{-h+8:.1f} {-q*.24:.1f},{-h+8:.1f} L{q*.18:.1f},{-h+8:.1f} Q{p*.66:.1f},{-h+8:.1f} {p*.68:.1f},{-h*.56:.1f} L{p*.67:.1f},-5 Z'
            o+=part(tr(g,a,x,y),LAMP[i] if lit else NAVY_L,LAMP_S[i] if lit else NAVY,(-6,-2),3.5,inside=flat(tr(f'M{-p*.42:.1f},{-h*.36:.1f} L{-p*.42:.1f},{-h*.56:.1f} L{-q*.30:.1f},{-h+13:.1f} L{-q*.02:.1f},{-h+13:.1f} L{-p*.12:.1f},{-h*.52:.1f} L{-p*.12:.1f},{-h*.36:.1f} Z',a,x,y),'#ffffff') if lit else '')
        x,y=pt(0,-h,a,x,y); a+=bend
    return o
def thumb(x,y,a,lit=True,crew=True):
    """The thumb lies along the side of the helmet. Its lamp is the captain's cockpit, the only one with a face."""
    o=seg('M-25,14 L-28,-22 L-25,-46 L25,-46 L30,-20 L24,14 Z',a,x,y,1,8,CR,CR_S)
    x,y=pt(0,-40,a,x,y); a-=7
    o+=seg('M-27,6 L-28,-36 Q-27,-66 -6,-66 L6,-66 Q27,-66 28,-36 L27,6 Z',a,x,y,1,8,CR,CR_S)
    g='M-19,-1 L-20,-33 Q-19,-56 -5,-56 L5,-56 Q19,-56 20,-33 L19,-1 Z'
    px,py=pt(0,-26,a,x,y)
    o+=part(tr(g,a,x,y),LAMP[4] if lit else NAVY_L,LAMP_S[4] if lit else NAVY,(-6,-2),4,inside=f'<g transform="rotate({a*.7:.1f},{px:.1f},{py:.1f})">{pilot(4,px,py+4,1.12)}</g>' if crew and lit else '')
    return o

FX,FY,FS=432,338,1.07
def fa(t): return ' '.join(f'{FX+(float(u)-432)*FS:.1f},{FY+(float(v)-336)*FS:.1f}' for u,v in (q.split(',') for q in t.split()))
def fd(d): return re.sub(r'(-?[\d.]+),(-?[\d.]+)',lambda m: fa(m[0]),d)
def hand_crest(lit=5):
    o=[]
    # the crest is an open right hand that stands behind the head and holds it: palm plate wider than the helmet, heel at the neck
    for i,x,y,a,L in [(0,334,186,-23,88),(1,385,166,-11,116),(3,500,166,10,110),(2,443,161,-1,130)]: o.append(finger(i,x,y,a,L,26 if i else 23,i<lit))
    o.append(part(pg('300,228 310,184 338,164 394,151 474,150 534,163 558,194 568,262 552,296 500,316 372,316 330,290 310,262'),CR,CR,(0,0),8,
        inside=fl('516,146 562,186 580,262 560,330 520,310 526,240 512,190 460,176 372,180 392,168 470,164 520,170',CR_S)+fl('300,262 322,270 340,300 372,350 340,350 296,290',CR_S)))
    return ''.join(o)
def head(lit=5,crew=True):
    o=[]
    o.append(cob('342,224 352,194 388,180 442,175 496,180 518,204 522,262 512,292 482,326 430,344 388,332 352,296 338,254',(0,0),9,
        inside=fl('352,232 360,206 392,192 424,188 424,197 396,201 370,214 364,234',COB_L)+fl('484,170 536,200 536,290 486,336 430,352 400,340 470,320 500,280 500,204',COB_S)))
    o.append(crm(fa('370,226 490,213 498,262 490,300 466,328 429,335 394,311 371,276'),(-12,-10),7,inside=flat(fd('M450,214 L504,206 L504,262 L470,290 L446,294 L457,270 Z'),CREAM_S)+ink(fd('M386,276 L393,316'),5)+ink(fd('M487,268 L481,312'),5)))
    o.append(ink(fd('M457,268 L468,288 L446,293'),5.5))
    for d,cx,cy,r,lid in (('M378,246 L432,244 L428,268 Q404,283 385,271 Z',410,265,10,'M370,238 L438,235 L437,256 L372,258 Z'),('M459,243 L492,239 L494,260 Q478,272 463,265 Z',477,258,9.5,'M453,235 L500,228 L500,250 L453,255 Z')):
        cx,cy=map(float,fa(f'{cx},{cy}').split(','))
        o.append(part(fd(d),'#fffdf4','#fffdf4',(0,0),4.5,inside=f'<circle cx="{cx}" cy="{cy}" r="{r*FS}" fill="{INK}"/><circle cx="{cx-3.5}" cy="{cy-1}" r="3.4" fill="#fff"/>'+flat(fd(lid),COB_L,4)))
    o.append(cob(fa('370,223 434,228 436,242 372,238'),(-6,-4),5)+cob(fa('450,228 464,203 496,199 498,214 471,218 457,237'),(-6,-4),5))
    o.append(ink(fd('M404,304 Q432,318 464,306'),7.5)+ink(fd('M462,300 L470,309'),6.5)+ink(fd('M437,323 L438,330'),5))
    o.append(thumb(540,304,24,lit>4,crew))
    return ''.join(o)

# ---------- hands ----------
def blade(x,y,a,L,s=1.0,W=21,m=1):
    """Beam sword, grip centre at x,y, blade along -y before the turn. Energy has no black line: a dark coral edge, a pale core."""
    q=lambda d: tr(d,a,x,y,s,m)
    b=f'M{-W},-60 L{-W},{-L-14} L{-W*.2},{-L-50} L{W},{-L+4} L{W},-60 Z'; c=f'M{-W*.34},-50 L{-W*.34},{-L-10} L{-W*.12},{-L-22} L{W*.34},{-L+8} L{W*.34},-50 Z'
    o=f'<path d="{q(b)}" fill="{BEAM}" stroke="{WINE}" stroke-width="{max(6,10*s):.1f}" stroke-linejoin="round"/>'+flat(q(c),'#ffeef0')
    o+=part(q('M-11,-50 L11,-50 L11,76 L-11,76 Z'),NAVY,NAVY_S,(-4,-2),7)
    o+=part(q('M-58,-90 L-30,-78 L30,-78 L58,-90 L52,-60 L30,-54 L-30,-54 L-52,-60 Z'),COB,COB_S,(-7,-4),7)
    o+=part(q('M-17,66 L17,66 L13,88 L-13,88 Z'),COB,COB_S,(-5,-3),7)
    return o
def fist(x,y,a,s=1.0,w=8):
    """His RIGHT hand closed round the grip, palm side to us. Before the turn: blade up, wrist on the right, knuckles on the left, thumb on top."""
    q=lambda d: tr(d,a,x,y,s); P=lambda d,off=(-8,-7),ww=w,**k: part(q(d),CREAM,CREAM_S,(off[0]*s,off[1]*s),ww,**k)
    o=P('M-18,-46 L34,-50 L58,-30 L66,4 L58,40 L34,52 L-18,50 Z',(-12,-10))                                   # palm and heel
    for v,l,r in ((37,-44,10),(13,-53,17),(-12,-55,18),(-36,-50,14)):                                          # little finger first, index last: ends lie on the palm
        o+=P(f'M{l+9},{v-13} L{r-3},{v-12} L{r+3},{v-5} L{r+3},{v+6} L{r-3},{v+12} L{l+9},{v+13} L{l},{v+6} L{l},{v-6} Z',(-7,-7),w*.82,inside=line(q(f'M{l+27},{v-14} L{l+27},{v+14}'),INK,4.5*max(1,s*.7)))
    o+=P('M58,-34 L36,-56 L8,-54 L4,-36 L30,-22 L42,-2 L60,-6 Z',(-6,-6))                                      # thumb, first joint, from the ball of the hand
    o+=P('M14,-55 L-18,-50 L-30,-38 L-26,-26 L-12,-24 L14,-32 Z',(-5,-5))                                      # thumb, last joint, across the fingers
    return o
def palm(x,y,a,s=1.0,m=1,pal=(LC,LC_S,NAVY,NAVY_S),w=8):
    """Open hand, palm to us, thumb on our left (his left hand); m=-1 gives the right hand. Origin = wrist, fingers up."""
    f,sh,j,js=pal; q=lambda d,aa=0,xx=0,yy=0: tr(tr(d,aa,xx,yy),a,x,y,s,m); lo=(-7*s,-4*s); o=''
    for aa,l,px,py,h in ((27,54,35,-74,9.6),(9,70,17,-84,10.6),(-3,78,-6,-87,11),(-15,66,-28,-80,11)):
        d=f'M{-h},10 L{-h*1.08:.1f},{-l*.45:.1f} L{-h*.92:.1f},{-l+9} L{-h*.45:.1f},{-l} L{h*.45:.1f},{-l} L{h*.92:.1f},{-l+9} L{h*1.08:.1f},{-l*.45:.1f} L{h},10 Z'
        o+=part(q(d,aa,px,py),f,sh,lo,w,inside=''.join(line(q(f'M{-h*1.6:.1f},{-l*k:.1f} L{h*1.6:.1f},{-l*k:.1f}',aa,px,py),j,7*s) for k in (.34,.66)))
    d='M-15,14 L-15,-34 L-11,-60 L-4,-69 L8,-69 L15,-58 L16,-32 L18,14 Z'
    o+=part(q(d,-44,-31,-22),f,sh,lo,w,inside=line(q('M-24,-31 L26,-31',-44,-31,-22),j,7*s))
    o+=part(q('M-26,6 L-44,-22 L-44,-62 L-38,-86 L-6,-94 L18,-92 L42,-80 L46,-46 L42,-18 L28,6 Z'),sh,sh,(0,0),w,inside=
        flat(q('M-44,-68 L-40,-90 L-6,-96 L18,-94 L48,-80 L46,-64 L16,-72 L-10,-72 Z'),f)              # pads under the fingers
        +flat(q('M-48,-60 L-30,-54 L-12,-36 L-8,-12 L-12,10 L-30,10 L-50,-20 Z'),f)                      # ball of the thumb
        +flat(q('M48,-54 L30,-44 L12,-22 L6,10 L30,10 L48,-16 Z'),f))                                     # heel
    return o
def gauntlet(x,y,a,s=1.0,l=1.0,w=9):
    """The giant's right forearm: old cream enamel, three cut planes, two chips. Origin = elbow, forearm runs down (+y). l = length factor (foreshortening)."""
    q=lambda d: tr(re.sub(r'(-?[\d.]+),(-?[\d.]+)',lambda m: f'{m[1]},{float(m[2])*l:.1f}',d),a,x,y,s)
    chip=lambda d,e: flat(q(d),IRON,2.4)+(line(q(e),WHITE,4) if e else '')
    o=part(q('M-34,128 L32,128 L36,168 L-36,168 Z'),NAVY,NAVY_S,(-12,-4),w)
    o+=part(q('M-78,2 L-58,-30 L-22,2 L22,2 L52,-30 L74,-4 L62,66 L40,142 L-40,142 L-70,72 Z'),CREAM,CREAM,(0,0),w,inside=
        flat(q('M-90,2 L-58,-36 L-44,20 L-46,74 L-28,150 L-60,150 L-90,72 Z'),'#ffffff')+flat(q('M52,-36 L90,0 L76,70 L46,150 L6,150 L26,74 L24,6 Z'),CREAM_S)
        +chip('M-90,-4 L-58,-40 L-42,-24 L-50,-8 L-58,-8 L-62,8 L-72,12 L-90,22 Z','')+chip('M54,40 L74,30 L74,72 L56,78 L46,62 Z','M47,40 L39,62 L50,81'))
    return o

# ---------- body ----------
# one connected sheet of fire: few S-shaped tongues, all lean one way (away from where he looks), a pale inner layer
AURA=('M140,712 C84,704 44,668 -2,622 C24,630 46,628 58,614 C32,572 26,520 -4,470 C30,488 56,490 68,474 C48,432 64,384 42,326 C88,360 112,402 116,446 L214,470 C236,452 240,430 230,402 C268,438 280,484 268,528 C284,522 290,506 288,486 C312,556 292,640 236,700 Z',
            'M146,700 C100,696 72,668 48,646 C66,646 78,638 82,622 C62,580 58,544 38,512 C62,518 80,510 86,490 C74,452 84,414 72,376 C100,404 120,440 122,470 L210,490 C232,480 240,462 242,446 C258,480 260,520 246,562 C264,556 272,546 276,532 C282,590 262,650 220,690 Z')
def figure(big=1.0,L=246,lit=5,podium=True,crew=True):
    o=[]
    if big!=1: o.append(aura(*[tr(d,-4,-196,-352,1.58) for d in AURA],BEAM,PALE))
    # standing leg (his right): hip, cream thigh, kneecap, low greave, foot
    o.append(nav('292,650 390,656 382,722 288,716'))
    o.append(crm('316,512 430,530 412,620 390,698 288,690 296,600',(-10,-6),inside=fl('392,500 440,520 424,620 400,710 352,706 376,610',CREAM_S)))
    o.append(cob('274,700 384,706 400,748 366,814 212,802 246,750',(-6,-4),inside=fl('340,696 420,706 412,752 370,824 312,818 346,752',COB_S)+fl('274,696 300,700 268,756 240,808 206,804 240,750',COB_L)))
    o.append(cob('216,796 360,808 372,858 140,858 148,834 196,812',(-18,-8),inside=f'<path d="M126,862 L126,820 L192,804 L208,862 Z" fill="{CREAM}"/>{ink("M194,804 L210,862",7)}',over=f'<path d="M140,858 L372,858" stroke="{CREAM}" stroke-width="12"/><path d="M134,866 L378,866" stroke="{INK}" stroke-width="9"/>'))
    o.append(cob('288,632 350,638 368,680 338,722 286,716 248,680',(-6,-4),inside=fl('322,626 380,636 380,680 340,732 312,722 330,680',COB_S)+fl('288,626 306,630 280,680 302,724 280,718 240,680',COB_L)))
    if podium:
        o.append(crm('522,764 712,764 712,862 522,862',(-30,-10),over=f'<path d="M516,768 L718,768" stroke="{INK}" stroke-width="22" stroke-linecap="round"/><path d="M518,768 L716,768" stroke="{BEAM}" stroke-width="9" stroke-linecap="round"/>'+flat('M596,806 L618,786 L634,786 L634,836 L648,836 L648,850 L594,850 L594,836 L610,836 L610,810 L601,817 Z',BEAM,5)))
    # front leg on the podium
    o.append(crm('410,530 488,504 612,556 590,646 504,646 418,596',(-10,-8),inside=fl('400,570 500,610 600,600 600,660 500,660 410,610',CREAM_S)))
    o.append(cob('546,622 658,606 676,640 654,712 556,712',(-6,-4),inside=fl('622,600 690,606 664,720 608,720 622,650',COB_S)+fl('548,622 568,620 578,700 562,712 552,712',COB_L)))
    o.append(cob('554,700 652,700 664,716 716,732 722,752 546,752',(-16,-8),inside=f'<path d="M672,700 L730,720 L730,760 L664,760 Z" fill="{CREAM}"/>{ink("M672,712 L664,760",7)}',over=f'<path d="M546,752 L722,752" stroke="{CREAM}" stroke-width="10"/><path d="M542,759 L728,759" stroke="{INK}" stroke-width="7"/>'))
    o.append(cob('568,566 610,540 662,552 684,594 652,636 588,632',(-6,-4),inside=fl('632,536 690,546 694,600 654,648 620,636 646,592',COB_S)+fl('562,562 610,534 630,540 594,576 604,634 582,634',COB_L)))
    # hips
    o.append(nav('352,490 480,480 486,530 440,560 392,562 350,540'))
    o.append(cob('314,500 390,510 378,574 334,600 286,574',(-8,-6),inside=fl('360,500 400,506 394,600 334,640 334,598 350,560',COB_S)+fl('314,500 336,503 312,580 286,574',COB_L)))
    o.append(cob('446,506 508,484 556,540 530,580 460,572',(-8,-6),inside=fl('446,540 500,540 560,520 560,560 530,590 456,580',COB_S)))
    # waist
    o.append(nav('374,430 462,420 462,490 372,496',(-20,-6),over=ink('M368,464 L468,454',6)))
    o.append(crm('346,484 480,472 490,508 336,522',(-26,-8),8,inside=f'<path d="M330,509 L496,494" stroke="{BEAM}" stroke-width="9"/>'))
    # raised arm (his left)
    o.append(nav('620,310 704,332 716,384 610,376'))
    o.append(palm(716,212,5,1.08))
    o.append(nav('688,192 746,196 748,236 684,232',(-12,-6),8))
    o.append(nav('660,336 746,344 764,370 744,402 674,394 650,366',(-14,-10)))
    o.append(cob('668,224 762,232 774,292 760,350 656,340 646,296',(-6,-4),inside=fl('722,216 790,226 790,360 718,356 734,292',COB_S)+fl('660,220 686,222 672,296 680,350 650,346 640,296',COB_L)))
    # chest
    o.append(cob('268,340 346,304 446,292 552,294 572,356 510,438 440,456 350,452 282,404',(0,0),inside=
        fl('440,340 560,280 600,350 510,470 392,470',COB_S)+fl('423,386 433,386 410,448 400,448',COB_L)))
    # far shoulder
    o.append(cob('524,314 552,272 622,266 668,296 678,344 666,386 532,382',(0,0),inside=fl('520,316 552,266 622,260 676,296 620,290 562,294',COB_L)+fl('620,290 676,294 690,344 676,400 616,400',COB_S)
        +flat(pg('518,358 690,362 690,412 520,408'),CREAM)+flat(pg('618,360 690,362 690,412 616,410'),CREAM_S)+ink('M516,358 L690,362',6)))
    # crest behind, collar in front of the heel of the hand, then the head
    turn=lambda g: f'<g transform="translate(0,5) rotate(-5,430,320)">{g}</g>'
    o.append(turn(hand_crest(lit)))
    o.append(nav('396,290 474,286 482,322 392,328'))
    o.append(crm('312,280 352,286 430,344 506,300 530,276 540,312 434,382 326,322',(-12,-10),8,inside=line('M316,308 L433,371 L546,300',BEAM,8)))
    o.append(turn(head(lit,crew)))
    # sword arm (his right)
    ex,ey,ea=140,462,-6
    o.append(nav('158,360 240,372 196,466 112,440')); elbow=nav('100,424 142,402 186,416 196,462 146,492 96,470',(-14,-10),9)
    A=-130; hx,hy=174,654
    if big==1:
        o.append(aura(*AURA,BEAM,PALE))
        o+=[blade(hx,hy,A,L,1.08),elbow,gauntlet(ex,ey,ea),fist(hx,hy,A,1.15),bolt(140,530,20,15)]
    else:
        o+=[blade(122,722,-98,100,1.9),elbow,gauntlet(ex,ey,ea,big,.62),fist(122,722,-98,1.15*big,8),bolt(150,566,19*big,15)]
    o.append(cob('102,336 126,264 170,236 288,262 314,300 306,378 112,390',(0,0),inside=fl('96,330 126,262 170,230 288,256 322,302 270,284 172,264 140,286',COB_L)+fl('270,284 322,300 312,410 260,410',COB_S)
        +flat(pg('90,364 316,352 312,410 90,414'),CREAM)+flat(pg('262,354 316,352 312,410 258,410'),CREAM_S)+ink('M90,364 L316,352',6)))
    return ''.join(o)

def cockpit(i,x,y,lit):
    """One crest finger for the panel, 48 wide. Up: lit window with its pilot. Down: folded to a dark stub, so the count reads without colour."""
    if not lit:
        return part(pg(f'{x-22},{y+32} {x-22},{y+10} {x-15},{y+2} {x+15},{y+2} {x+22},{y+10} {x+22},{y+32}'),NAVY_L,NAVY,(-7,-4),5,inside=line(f'M{x-26},{y+17} L{x+26},{y+17}',INK,5))
    d=f'M{x-22},{y+32} L{x-22},{y-12} Q{x-22},{y-34} {x-5},{y-34} L{x+5},{y-34} Q{x+22},{y-34} {x+22},{y-12} L{x+22},{y+32} Z'; g=f'M{x-16},{y+27} L{x-16},{y-10} Q{x-16},{y-28} {x-4},{y-28} L{x+4},{y-28} Q{x+16},{y-28} {x+16},{y-10} L{x+16},{y+27} Z'
    return part(d,LC,LC_S,(-7,-4),5)+part(g,LAMP[i],LAMP_S[i],(-5,-3),3.5,inside=pilot(i,x,y+7,1.0))

def panel(x,y):
    """Fingers first, then the blade. Little finger on the left, thumb on the right, as on the helmet."""
    o=''
    for r,(n,L) in enumerate(((2,150),(5,384))):
        yy=y+r*84
        o+=''.join(cockpit(i,x+24+i*48,yy,i<n) for i in range(5))
        fx=x+302; fy=yy-6
        o+=blade(fx,fy,90,L,.5,24)+part(tr('M44,-26 L80,-24 L80,26 L44,28 Z',90,fx,fy,.5),NAVY,NAVY_S,(-6,-2),5)+fist(fx,fy,90,.5,5.5)
    return o

def grid(svg,w=1050,h=1050):
    return svg+''.join(f'<path d="M{k},0 L{k},{h} M0,{k} L{w},{k}" stroke="#000" stroke-width="{1.2 if k%100==0 else .4}" opacity=".5"/><text x="{k+2}" y="12" font-size="13">{k}</text><text x="2" y="{k-2}" font-size="13">{k}</text>' for k in range(0,w,50))
def zoom(out,x,y,k,w=1100,h=1100,g=True,**kw):
    """Work view: a window of the figure from x,y at k times its size, with figure coordinates."""
    sheet(out,f'<g transform="translate({-x*k},{-y*k}) scale({k})">{grid(figure(**kw)) if g else figure(**kw)}</g>',w,h,0)

if __name__=='__main__':
    if len(sys.argv)>2 and sys.argv[1]=='zoom':
        v=[float(t) for t in sys.argv[3:6]] or [-80,0,1.2]; zoom(sys.argv[2],*v,g='nogrid' not in sys.argv); sys.exit()
    # figure(): ground at y 866, 42 px = 1 u (20 u to the top of the crest). Skip picture: 25.4 px = 1 u.
    U=17.6; S=U/42; SK=428*U/25.4; FL=688; X=900; R=1440
    body=('<ellipse cx="440" cy="1002" rx="330" ry="19" fill="#8fb4bd"/>'+group(figure(),100,199,.926)
     +title('HIGH FIVE',60,112,92)+note('The right hand. Hero robot with a crew of five. Concept sketch, not a game model.',64,152,27)
     +title('BESIDE SKIP',X,215,34)+picture(os.path.join(ROOT,'docs/concepts/_skip_idle.png'),X-7,FL-SK*421/428,SK)+group(figure(),X+185,FL-866*S,S)
     +title('IN BLACK',R,215,34)+group(black(figure(crew=False)),R+26,236,.34)
     +title('FIVE LAMPS, FULL BLADE',X,760,34)+panel(X,813)+note('Each kind of attack raises one finger. All five up:',X,964)+note('the short sword grows to full length for one hit.',X,992)
     +title('GO BIG: THE HAND',R,612,34)+group(figure(2.1),R+66,696,.343)
     +swatches([(COB,'Cobalt'),(LC,'Palm'),(CREAM,'Cream'),(BEAM,'Coral'),(NAVY,'Night'),(BRASS,'Brass')],X,1022)
     +''.join(f'<rect x="{X+552+i*15.6:.1f}" y="1022" width="16" height="58" fill="{LAMP[4-i]}"/>' for i in range(5))+f'<rect x="{X+552}" y="1022" width="78" height="58" fill="none" stroke="{INK}" stroke-width="6"/>'+note('Lamps',X+591,1108,21,'middle')+note('He brings his own podium.',672,1052,21,'middle')+note('The crest is an open right hand.',64,1052)+note('The captain sits in the thumb.',64,1080))
    sheet(sys.argv[1] if len(sys.argv)>1 else os.path.join(ROOT,'docs/concepts/high_five.png'),body)

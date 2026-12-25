"""Concept sheet: Humph, the tenant of the left ear. python3 art/concepts/humph.py -> docs/concepts/humph.png
He faces left, because only then the ear on his near side is a LEFT ear."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
PIS='#a6df86'; PIS_S='#5b9c70'; PIS_D='#3d7560'; APR='#f8ae76'; APR_S='#cb6b5e'; COP='#cf6f38'; COP_S='#7d3331'; TIP='#d9634f'; CHE='#dc2f3a'; CHE_S='#8d1b3c'
CRM='#f8eed8'; CRM_S='#cbb3bb'; PLUM='#53395f'; PLUM_S='#2f1f42'; CHR='#e6edf5'; CHR_S='#8f9ab8'; MINT='#12cf9c'; MINT_P='#b4fbde'; WAT='#3fb4f0'; STM='#5f9fd0'

def S(pts, closed=True, k=.36):
    """Smooth path through points. (x, y) = smooth, (x, y, 0) = hard corner."""
    n=len(pts); d=f'M{pts[0][0]:.1f},{pts[0][1]:.1f}'
    def tan(i):
        p=pts[i%n]
        if len(p)==3 or (not closed and i in (0,n-1)): return (0,0)
        a=pts[(i-1)%n]; b=pts[(i+1)%n]; dx,dy=b[0]-a[0],b[1]-a[1]; l=math.hypot(dx,dy) or 1
        return (dx/l,dy/l)
    for i in range(n if closed else n-1):
        p,q=pts[i],pts[(i+1)%n]; l=math.hypot(q[0]-p[0],q[1]-p[1])*k; t,u=tan(i),tan((i+1)%n if closed else i+1)
        d+=f' C{p[0]+t[0]*l:.1f},{p[1]+t[1]*l:.1f} {q[0]-u[0]*l:.1f},{q[1]-u[1]*l:.1f} {q[0]:.1f},{q[1]:.1f}'
    return d+('Z' if closed else '')
def limb(pts, ws, tip=.9):
    """Outline of a tapered finger or strip along a middle line. ws = half width at each point. tip = roundness of the end (0 = cut off straight)."""
    L,R=[],[]
    for i,(x,y) in enumerate(pts):
        a,b=pts[max(i-1,0)],pts[min(i+1,len(pts)-1)]; dx,dy=b[0]-a[0],b[1]-a[1]; l=math.hypot(dx,dy) or 1; nx,ny=-dy/l,dx/l
        c=(0,) if i==0 or (tip==0 and i==len(pts)-1) else ()
        L.append((x+nx*ws[i],y+ny*ws[i])+c); R.append((x-nx*ws[i],y-ny*ws[i])+c)
    end=[(pts[-1][0]+dx/l*ws[-1]*tip,pts[-1][1]+dy/l*ws[-1]*tip)] if tip else []
    return S(L+end+R[::-1])
def ink(d, w=6, col=INK): return f'<path d="{d}" fill="none" stroke="{col}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def at(g, x, y, turn=0, s=1.0, flip=1): return f'<g transform="translate({x},{y}) rotate({turn}) scale({s*flip},{s})">{g}</g>'

def tap(drip=True):
    """Kitchen-tap blaster, muzzle to the left. Origin = the fist on the grip."""
    g=part(S([(-15,-20,0),(18,-20,0),(34,52,0),(2,60,0)]),COP,COP_S,(-8,-4),7)
    g+=line('M26,-40 L-66,-40 Q-112,-40 -118,-2',CHR_S,32,8)+line('M26,-46 L-66,-46 Q-104,-46 -116,-22',CHR,15)
    g+=part(S([(-142,-12,0),(-94,-6,0),(-96,20,0),(-146,14,0)]),CHR,CHR_S,(-12,-4),7)
    g+=part(S([(24,-62,0),(44,-62,0),(44,-20,0),(24,-20,0)]),COP,COP_S,(-6,-4),7)
    g+=part(S([(-44,-70,0),(4,-70,0),(12,-14,0),(-52,-14,0)]),CHR,CHR_S,(-16,-4),7)
    g+=line('M-20,-72 L-20,-88',CHR_S,12,6)
    g+=line('M-62,-104 L22,-98',CHE,17,7)+''.join(f'<circle cx="{x}" cy="{y}" r="15" fill="{CHE}" stroke="{INK}" stroke-width="7"/><path d="M{x-7},{y-5} q3,-6 9,-5" stroke="#ff9d8e" stroke-width="4" fill="none" stroke-linecap="round"/>' for x,y in ((-64,-105),(26,-98)))
    g+=part(S([(-34,-116,0),(-6,-114,0),(-8,-86,0),(-34,-88,0)]),CHE,CHE_S,(-7,-6),7)
    if drip: g+=flat(S([(-122,30,0),(-110,52),(-122,64),(-134,52)]),WAT,5)
    return g
def boiler(level=.7, pipes=True):
    """Copper boiler with a glass in it. Origin = middle."""
    g=line('M-26,86 L-30,120',COP_S,28,7)+line('M26,86 L30,120',COP_S,28,7) if pipes else ''
    h=104*level
    g+=line('M0,-110 L0,-138',BRASS,14,6)+part(S([(-16,-140,0),(16,-140,0),(20,-164),(0,-176),(-20,-164)]),BRASS,BRASS_S,(-8,-6),6)
    g+=part(S([(-58,-66),(-42,-104),(0,-118),(42,-104),(58,-66),(60,64,0),(42,96),(0,104),(-42,96),(-60,64,0)]),COP,COP_S,(-26,-8),9,
            inside=f'<path d="M-44,-78 Q-36,-98 -12,-104" fill="none" stroke="#f9c294" stroke-width="12" stroke-linecap="round"/>'+ink('M-70,-62 L70,-62 M-70,62 L70,62',6))
    g+=f'<rect x="-4" y="-56" width="34" height="112" rx="8" fill="{CRM}" stroke="{INK}" stroke-width="9"/><rect x="0" y="{52-h:.0f}" width="26" height="{h:.0f}" fill="{WAT}"/><path d="M5,-46 L5,46" stroke="#fff" stroke-width="5"/>'
    return g
def ear():
    """The giant's left ear, seen from outside: rim to the right, his front door in the middle. Corner on top, notch in front, waist, free lobe."""
    g=part(S([(-16,2,0),(-46,-20),(-56,-74),(-32,-116),(24,-138,0),(74,-112),(92,-56),(80,2),(52,44),(44,68),(42,92),(18,112),(-14,106),(-28,80),(-14,54),(-34,34)]),CRM,CRM_S,(-14,-9),10,
           inside=flat('M-60,-60 L-20,-40 L-6,10 L-20,60 L-40,50 L-30,20 L-50,-16Z',CRM)+ink(S([(-39,-58),(-34,-86),(-8,-111)],False),10,'#ffffff')+flat('M66,-108 L108,-106 L100,-70 L80,-78 L76,-92Z M64,4 L96,-12 L84,30 L62,26Z',COP_S))
    g+=flat(S([(-24,-34),(-31,-72),(-8,-102),(26,-112),(58,-90),(66,-50),(54,-6),(30,26),(8,40),(-6,14)]),CRM_S,6)
    g+=ink(S([(18,-108),(36,-88),(60,-78)],False),6)
    g+=part('M-12,22 L-14,-46 Q-12,-76 11,-76 Q34,-76 34,-46 L32,14 Q10,30 -12,22Z',CHE,CHE_S,(-8,-3),6,inside=ink('M-2,-48 Q0,-62 10,-62 Q21,-62 22,-48 Z',5))
    return g+f'<circle cx="24" cy="-16" r="5.5" fill="{BRASS}" stroke="{INK}" stroke-width="4"/>'
def flames():
    return aura('M-40,-50 Q-74,-120 -30,-172 Q-30,-138 2,-126 Q-6,-190 56,-234 Q42,-180 78,-150 Q92,-184 134,-200 Q110,-148 126,-108 Q146,-126 176,-126 Q146,-84 138,-34 Q120,50 40,74Z',
                'M-30,-50 Q-52,-104 -26,-136 Q-18,-106 14,-100 Q10,-156 44,-190 Q40,-144 74,-116 Q88,-148 112,-162 Q98,-114 108,-76 Q126,-92 146,-94 Q120,-54 112,-14 Q92,46 40,62Z',MINT,MINT_P)
def eye(x, y, r, look=-6, tilt=0, lid=.4):
    """Round bulging eye with a heavy skin lid. The pupil is a keyhole lying on its side, free of the lid: he is a tenant, and that is where the alien is."""
    i=f'e{x}{y}'.replace('-','m'); c=f'<circle cx="0" cy="0" r="{r}"'; b=r*(2*lid-1); px,py,q=look-r*.2,b+5+r*.43,r*.28
    return at(f'<clipPath id="{i}">{c}/></clipPath>{c} fill="#fffdf2" stroke="{INK}" stroke-width="18"/><g clip-path="url(#{i})"><rect x="{-r}" y="{-r}" width="{2*r}" height="{2*r}" fill="#fffdf2"/>'
            f'<circle cx="{px:.1f}" cy="{py:.1f}" r="{q:.1f}" fill="{INK}"/><path d="M{px:.1f},{py-q*.3:.1f} L{px+r*.92:.1f},{py-q*.8:.1f} L{px+r*.92:.1f},{py+q*.8:.1f} L{px:.1f},{py+q*.3:.1f}Z" fill="{INK}"/>'
            f'<path d="M{-r-9},{-r-9} L{r+9},{-r-9} L{r+9},{b:.1f} L{-r-9},{b:.1f}Z" fill="{APR_S}" stroke="{INK}" stroke-width="9"/><path d="M{-r*.6:.1f},{-r*.52:.1f} Q{-r*.3:.1f},{-r*.82:.1f} {r*.1:.1f},{-r*.8:.1f}" stroke="#ee9a7c" stroke-width="6" fill="none" stroke-linecap="round"/></g>',x,y,tilt)
def head():
    """The whole head is a frown: flat on top, two heavy jowls, a small chin between them with air on both sides. No nose, no ears of his own. Origin = middle."""
    g=part(S([(-43,10,0),(28,10,0),(29,56),(14,78),(-27,77),(-43,56)]),APR,APR_S,(-10,-6),9)
    g+=part(S([(-88,-56,0),(-60,-80),(58,-96,0),(98,-66),(110,16),(118,84),(102,112),(80,110),(74,87),(68,54),(44,28),(-40,24),(-64,44),(-74,82),(-88,102),(-108,98),(-118,74),(-107,8)]),APR,APR_S,(-20,-10),10,
            inside=ink('M-34,18 Q-58,30 -64,52 L-76,92',26,APR_S)+flat('M-140,72 Q-96,60 -60,70 L-60,120 L-140,120Z M44,78 Q84,62 140,64 L140,130 L44,130Z',TIP)+flat(S([(-76,-52,0),(-60,-68),(-40,-73,0),(-46,-58,0),(-70,-36,0)]),'#ffd9ae'))
    g+=eye(-73,-27,25,-6,-4,.44)+eye(14,-31,33,-9,-4,.38)
    g+=ink(S([(-30,65),(-6,56),(19,64)],False),8)
    return g+part(S([(-20,4,0),(-42,-1),(-62,14),(-74,47,0),(-44,46),(-21,34,0),(6,46),(36,48,0),(24,14),(2,-2)]),CRM,CRM_S,(-3,-7),8,inside=ink('M-21,40 L-20,20',6))
def hand_up():
    """His left hand, palm up, seen a little from above: thumb on our side. Three fingers wait, the first one beckons: pay up. Wrist at the origin, fingers to the left."""
    row=[limb([(-36,-18),(-80,-26),(-108,-48)],[10,9.5,7]),limb([(-40,-11),(-94,-17),(-128,-40)],[11,10,7.5]),limb([(-42,-2),(-100,-5),(-139,-27)],[11,10.5,8])]
    g=''.join(flat(d,INK,7) for d in row)+''.join(part(d,APR,APR_S,(-2,-7),2.5) for d in row)+flat('M-40,-24 L-84,-28 L-90,4 L-40,8Z',APR_S)
    g+=part(S([(10,-20,0),(-18,-28),(-42,-27),(-54,-14),(-59,-4,0),(-77,-5),(-88,-18),(-81,-42),(-87,-54),(-100,-45),(-109,-16),(-101,9),(-82,17),(-56,17),(-30,16,0),(-56,28),(-76,29),(-84,39),(-72,50),(-40,48),(-10,34),(10,20,0)]),APR,APR_S,(-2,-5),7)
    return g+ink(S([(-14,-10),(-30,-5),(-38,3)],False),5,APR_S)+ink('M-103,-6 L-93,-9',5,APR_S)+ink('M-52,14.5 L-29,13.6',7)
def fist():
    g=part(S([(-20,-24),(6,-30),(28,-18),(30,14),(8,28),(-16,26),(-24,0)]),APR,APR_S,(-6,-10),8)
    for y,l in ((22,-28),(5,-33),(-11,-32)): g+=part(S([(l,y-8),(l+8,y-10,0),(l+30,y-9),(l+38,y),(l+30,y+9),(l+6,y+9),(l-3,y)]),APR,APR_S,(-3,-6),5)
    return g+part(S([(26,-20),(6,-14),(-22,-18),(-38,-26),(-34,-38),(-10,-36),(14,-38),(30,-32)]),APR,APR_S,(-3,-6),6)
def slipper():
    """Toe to the left, open heel. Origin = ankle."""
    g=part(S([(-16,-24,0),(18,-24,0),(28,14),(20,30,0),(-60,30,0),(-40,6)]),APR,APR_S,(-6,-6),7)
    g+=part(S([(-20,0,0),(-8,32,0),(-88,34,0),(-96,16),(-74,-2),(-44,-12)]),PLUM,PLUM_S,(-6,-10),8)
    g+=part(S([(-38,-18),(-20,-24),(-6,-10),(4,6),(4,22),(-4,32,0),(-22,32,0),(-22,16),(-32,2)]),CRM,CRM_S,(-7,-5),7)
    g+=line('M-92,37 L30,37',CRM,7,6)
    return g+part(S([(-66,-28),(-52,-24),(-46,-10),(-56,2),(-72,2),(-82,-10),(-78,-24)]),CHE,CHE_S,(-6,-6),7)
def jets(L=226):
    """Flat steam jets, no ink, no blur: like the aura, but white."""
    a=f'M-14,-10 Q-22,{L*.3:.0f} -50,{L*.55:.0f} Q-66,{L*.74:.0f} -44,{L:.0f} Q-40,{L*.82:.0f} -22,{L*.78:.0f} Q-26,{L*.98:.0f} 2,{L*1.12:.0f} Q0,{L*.9:.0f} 20,{L*.8:.0f} Q24,{L*.94:.0f} 48,{L*.98:.0f} Q38,{L*.8:.0f} 44,{L*.62:.0f} Q46,{L*.4:.0f} 14,-10Z'
    b=f'M-10,-10 Q-14,{L*.3:.0f} -36,{L*.52:.0f} Q-48,{L*.66:.0f} -38,{L*.8:.0f} Q-28,{L*.66:.0f} -12,{L*.62:.0f} Q-14,{L*.8:.0f} 2,{L*.92:.0f} Q4,{L*.74:.0f} 18,{L*.64:.0f} Q22,{L*.72:.0f} 32,{L*.76:.0f} Q26,{L*.6:.0f} 30,{L*.48:.0f} Q28,{L*.3:.0f} 8,-10Z'
    return at(aura(a,b,STM,'#ffffff'),34,0,-7)+at(aura(a,b,STM,'#ffffff'),-28,0,5)
def steam():
    """Two jets that carry him, one sheet: pointed tongues hit the floor and split left and right. Figure units, nozzles at y 710, floor at y 888."""
    return aura('M460,704 Q476,756 438,794 Q400,828 356,804 Q338,792 338,756 Q298,812 326,852 Q280,858 228,824 Q258,898 372,898 L700,898 Q800,898 840,832 Q788,862 736,848 Q784,820 784,764 Q752,808 698,810 Q640,804 606,768 Q580,740 582,706 L530,706 Q528,760 560,800 Q584,830 592,864 Q562,856 548,818 Q534,858 486,866 Q500,820 507,776 Q514,740 512,704Z',
                'M478,704 Q496,764 456,810 Q416,846 366,832 Q362,860 396,870 Q336,884 282,866 Q316,890 390,890 L690,890 Q756,888 792,860 Q730,876 676,862 Q714,850 736,828 Q672,830 616,796 Q572,762 566,706 L544,706 Q546,756 574,792 Q604,830 614,880 Q568,874 548,846 Q526,876 464,880 Q484,826 493,776 Q502,740 498,704Z',STM,'#ffffff')
def even(svg, k):
    """Go Big rule: the part grows, the ink line does not."""
    return re.sub(r'stroke-width="([\d.]+)"',lambda m: f'stroke-width="{float(m[1])/k:.2f}"',svg)
def bill(pts, w=27):
    """The bill, his whole story: a long strip of paper, three thick lines, one big cherry stamp near the end. pts = 5 points of the middle line."""
    g=part(limb(pts,[w]*len(pts),0),'#fffdf6',CRM_S,(-3,-7),8)
    seg=[math.hypot(b[0]-a[0],b[1]-a[1]) for a,b in zip(pts,pts[1:])]
    def on(t):
        t*=sum(seg); i=0
        while t>seg[i]: t-=seg[i]; i+=1
        a,b=pts[i],pts[i+1]; t/=seg[i]; return a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,math.degrees(math.atan2(b[1]-a[1],b[0]-a[0]))
    for t in (.17,.255,.34):
        x,y,r=on(t); g+=at(ink('M0,-14 L0,12',9,PLUM),x,y,r)
    x,y,r=on(.65); return g+at(f'<rect x="-32" y="-22" width="64" height="35" rx="3" fill="#fffdf6" stroke="{CHE}" stroke-width="6"/><text x="0" y="5" text-anchor="middle" font-family="D" font-size="26" fill="{CHE}">DUE</text>',x,y,r+2)
def figure(pose='air', big=1.0, level=.7):
    """42.4 px = 1 u. air = he sits in the air as if it were his armchair, floor at y 888. floor = he stands, soles at y 822. big = Go Big on the ear."""
    air=pose=='air'; o=[]
    if air:
        o.append(steam())
        for d in ('M600,640 Q540,660 496,668 L488,706','M622,640 Q590,672 556,680 L552,712'): o.append(line(d,COP_S,26,8))
        o.append(line('M520,436 Q590,424 640,480',PLUM,22,8)+at(boiler(level,False),640,520,14))
        o.append(part(S([(540,590,0),(600,596,0),(660,628),(752,636,0),(744,672),(706,714,0),(640,712),(550,690,0)]),PIS_S,PIS_D,(-10,-14),inside=ink('M752,636 Q748,676 706,714',26,CRM_S)))
        o.append(part(S([(480,622,0),(370,622),(326,646),(316,752,0),(364,760,0),(382,696),(480,692,0)]),PLUM,PLUM_S,(-12,-8))+at(slipper(),342,778,6,.95))
    else:
        o.append(line('M520,436 Q590,424 640,470',PLUM,22,8)+at(boiler(level),632,512,8))
        o.append(part(S([(520,570,0),(590,570,0),(640,650),(666,716,0),(576,744,0)]),PIS_S,PIS_D,(-10,-6),inside=ink('M666,716 L576,744',26,CRM_S)))
        o.append(part(S([(396,600,0),(480,600,0),(446,690),(412,772,0),(360,764,0),(384,680)]),PLUM,PLUM_S,(-12,-4))+at(slipper(),384,776,0))
        o.append(part(S([(476,600,0),(576,600,0),(588,690),(586,770,0),(532,770,0),(508,690)]),PLUM,PLUM_S,(-14,-4))+at(slipper(),556,776,0))
    # hose, far arm, tap
    o.append(line(S([(420,470),(350,462),(286,474),(240,466),(214,424)],False),'#6b4a78',16,7))
    o.append(at(tap(),180,392,10)); o.append(part(S([(446,434,0),(330,402),(224,370,0),(208,424,0),(310,460),(440,498,0)]),PIS,PIS_S,(-4,-22)))
    o.append(part(S([(238,364,0),(210,356,0),(192,426,0),(220,436,0)]),CRM,CRM_S,(-5,-10),7)); o.append(at(fist(),174,392,12))
    # neck, chest, collar
    o.append(part(S([(454,290,0),(498,330,0),(532,428,0),(472,430,0)]),APR_S,'#8f3f52',(-24,0),9))
    o.append(part(S([(420,426,0),(544,420,0),(584,490),(576,610,0),(420,620,0),(396,548),(400,480)]),PIS,PIS_S,(-36,-8)))
    o.append(part(S([(424,424,0),(398,488),(412,612,0),(434,566,0),(508,424,0)]),CRM,CRM_S,(0,0),8,inside=flat('M496,420 L420,566 L440,566 L520,420Z',CRM_S)+ink('M390,500 L490,400 M390,566 L520,436',10,CRM_S)))
    if air:
        o.append(part(S([(540,640,0),(430,606),(338,580,0),(304,600),(224,684,0),(256,718,0),(352,664),(440,686),(540,700,0)]),PLUM,PLUM_S,(-10,-16))); o.append(at(slipper(),214,714,38))
        o.append(part(S([(404,574,0),(574,590,0),(600,640),(576,700,0),(480,694),(404,668,0),(398,622)]),PIS,PIS_S,(-16,-26),inside=ink('M404,667 Q480,694 576,700',26,CRM)))
        o.append(bill([(540,650),(600,664),(644,720),(716,766),(800,728)]))
        o.append(at(part(S([(-32,-14,0),(32,-14,0),(28,34,0),(-26,34,0)]),PIS,PIS_S,(-7,-8),7,inside=ink('M-40,-10 L40,-10',16,CRM)),540,652,70))
    else:
        o.append(part(S([(398,572,0),(452,576,0),(456,660),(436,724,0),(362,704,0),(388,640)]),PIS,PIS_S,(-14,-10),inside=ink('M444,726 L354,702',26,CRM)))
        o.append(part(S([(434,574,0),(576,584,0),(608,660),(618,736,0),(462,728,0),(434,660)]),PIS,PIS_S,(-20,-10),inside=ink('M626,737 L454,727',26,CRM)))
        o.append(at(part(S([(-42,-14,0),(42,-14,0),(37,38,0),(-36,38,0)]),PIS,PIS_S,(-7,-8),7,inside=ink('M-50,-10 L50,-10',16,CRM)),534,650,3))
        o.append(bill([(534,632),(544,682),(574,724),(618,750),(672,748)]))
    # near arm: forearm, then upper arm with the fold at the elbow
    o.append(part(S([(616,560,0),(604,596),(560,604),(452,576,0),(446,516,0),(560,536,0)]),PIS,PIS_S,(-6,-22)))
    o.append(part(S([(500,466),(522,428),(566,446),(596,506),(622,566,0),(566,556,0),(520,510)]),PIS,PIS_S,(-22,-8)))
    o.append(at(hand_up(),424,544,3,1.06)); o.append(part(S([(462,508,0),(428,502,0),(422,572,0),(458,584,0)]),CRM,CRM_S,(-8,-8),7))
    # head, band, ear
    if big==1:
        o.append(at(flames(),580,262,17,.92))
        o.append(line('M414,204 Q500,146 562,240',COP,20,8)+line('M424,194 Q498,148 548,212','#f9c294',5)+at(head(),396,282,0,.94))
        o+=[at(ear(),580,262,17,.92),bolt(554,346,16,15)]
    else:
        # only the ear grows, the ink does not; it stands on the band beside his head
        k=.92*big; t=math.radians(12); x,y=572+92*k*math.sin(t),340-92*k*math.cos(t)
        o+=[at(flames(),x,y,12,k*.86),line('M414,204 Q480,160 548,206',COP,20,8),at(head(),396,282,0,.94),at(even(ear(),k*.8),x,y,12,k),bolt(568,328,30,15)]
    return ''.join(o)
def one_tank(level, fly, shots):
    """Small picture: boiler, hose, tap."""
    g=at(aura('M-46,0 Q-40,46 -72,96 Q-34,88 -24,58 Q-20,100 6,128 Q6,90 18,62 Q32,92 68,102 Q40,54 48,0Z','M-34,0 Q-28,46 -46,78 Q-24,70 -16,34 Q-14,80 -2,100 Q0,70 16,36 Q26,68 46,84 Q28,44 34,0Z',STM,'#ffffff'),134,98,0,.5) if fly else ''
    g+=line(f'M134,60 Q110,118 74,92 Q62,82 64,60','#6b4a78',9,4)+at(boiler(level),134,30,0,.62)+at(tap(level==0),64,46,0,.5)
    for x in range(shots): g+=at(flat(S([(-34,0,0),(-8,-17),(22,-13,0),(12,0,0),(22,13,0),(-8,17)]),'#ffffff',5),-50-x*56,66,-24,.8)
    return g
SKIP=os.path.join(ROOT,'docs/concepts/_skip_idle.png')
if __name__=='__main__':
    arrow=lambda x,y: flat(f'M{x},{y-13} L{x+22},{y} L{x},{y+13}Z',CHE,4)
    k=380*.957/16*14/684   # Skip is 16 u (409 of 428 px in her picture), Humph is 14 u from the sole to the top of the ear
    body=('<ellipse cx="500" cy="1009" rx="380" ry="17" fill="#8fb4bd"/>'+group(figure(),50,140,.98)
      +title('HUMPH',60,112,92)+note('The alien tenant of the left ear. Hero, jetpack gunfighter. Concept sketch, not a game model.',64,152,27)
      +note('He rented the giant\'s left ear for 900 years.',64,1056,23)+note('Then the giant fell apart. He wants his deposit back.',64,1088,23)
      +title('BESIDE SKIP',900,215)+picture(SKIP,886,250,380)+group(figure('floor'),1096,626-822*k,k)+note('Skip: 16 units. Humph: 14 units.',900,668)
      +title('IN BLACK',1470,215)+group(black(figure()),1476,205,.36)
      +title('FLY OR SHOOT: ONE TANK',900,740)+group(one_tank(1,True,1),962,822,.72)+arrow(1100,845)+group(one_tank(.42,True,0),1138,822,.72)+arrow(1276,845)+group(one_tank(0,False,0),1314,822,.72)
      +note('Flying and shooting empty the same tank.',900,970)+note('Everybody can see the glass on his back.',900,998)
      +title('GO BIG: THE EAR',1470,612)+group(figure('floor',2.5),1472,992-822*.305,.305)
      +swatches([(PIS,'Pistachio'),(APR,'Apricot'),(COP,'Copper'),(CRM,'Cream'),(PLUM,'Plum'),(CHE,'Cherry'),(MINT,'Aura')],900,1022,78,20))
    sheet(sys.argv[1] if len(sys.argv)>1 else os.path.join(ROOT,'docs/concepts/humph.png'),body)

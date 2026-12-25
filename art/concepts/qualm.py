"""Concept sheet: Qualm, the back of the giant's mind. python3 art/concepts/qualm.py [out.png] [--work]
Her outline is a floating question mark: the shell (back of the giant's skull, worn ivory enamel) is the hook, she is the stem,
and the bolt she never screwed in is the dot. Drawn upright at 37 px for one unit, then leaned back as a whole."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
from kit import _id
PX=37.0                                                        # pixels for one unit of height in figure()
WINE='#B01F3C'; WINE_S='#6B1233'                               # coat
IVO='#F6EFDF'; IVO_S='#BDB3CB'; IRON='#4B4869'; IRON_S='#322D4C'  # worn enamel, the iron under it
PORC,PORC_S=IVO,IVO_S                                        # older names, used by qualm_thumbs.py
LIN='#12A3B8'; LIN_S='#0B5F7A'                                 # cold lining
COLD='#19C6DD'; NIGHT='#17304A'                                # aura: bright inside, dark outside
SKIN='#D99F78'; SKIN_S='#A2645F'; HAIR='#AFAECB'; HAIR_S='#6F6C95'
TEA='#D9731F'; TEA_S='#8F3F1A'

def cel(d,fill,shade,off=(-16,-12),w=9,inside='',over='',heavy=3.5):
    """part() from the kit with less extra ink on the shadow side, so that the shade tone stays visible in slim shapes."""
    i=_id(); return (f'<clipPath id="{i}"><path d="{d}"/></clipPath><path d="{d}" fill="{INK}" stroke="{INK}" stroke-width="{w*2}" stroke-linejoin="round"/>'
        f'<path d="{d}" fill="{shade}" stroke="{INK}" stroke-width="{max(1.5,heavy*2)}" stroke-linejoin="round"/>'
        f'<g clip-path="url(#{i})"><path d="{d}" fill="{fill}" transform="translate({off[0]},{off[1]})"/>{inside}</g>{over}')
def P(p): return 'M'+' L'.join(f'{x:.1f},{y:.1f}' for x,y in p)+' Z'
def ink(d,w=5,col=INK): return f'<path d="{d}" fill="none" stroke="{col}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'

# ---- the shell: outer edge, clockwise from the blunt front end; then thickness of enamel and of lining
RIM=[(240,246,28,12),(232,204,33,20),(246,146,36,25),(290,94,37,28),(356,60,40,28),(430,50,46,28),(504,68,55,28),(566,114,64,28),(604,184,74,27),(610,266,78,25),(584,346,74,22),(528,412,62,18),(462,452,48,12)]
def curve(n=16, pts=RIM):
    out=[]; Q=[pts[0]]+list(pts)+[pts[-1]]
    for i in range(1,len(Q)-2):
        a,b,c,d=Q[i-1:i+3]
        for k in range(n):
            t=k/n; out.append(tuple(.5*(2*b[j]+(c[j]-a[j])*t+(2*a[j]-5*b[j]+4*c[j]-d[j])*t*t+(3*b[j]-a[j]-3*c[j]+d[j])*t**3) for j in range(len(b))))
    out.append(tuple(pts[-1])); return out
def deep(S,i,d):
    """Point d pixels inside the outer edge at sample i."""
    a,b=S[max(0,i-1)],S[min(len(S)-1,i+1)]; dx,dy=b[0]-a[0],b[1]-a[1]; l=math.hypot(dx,dy) or 1
    return S[i][0]-dy/l*d, S[i][1]+dx/l*d
def shell(q=1.0):
    """q = ink factor, so that Go Big keeps the line width."""
    S=curve(); n=len(S)-1; R=range(n+1)
    e=lambda i:S[i][2]; o=[]
    o.append(cel(P([deep(S,i,e(i)-8) for i in R if i>12]+[deep(S,i,e(i)-6+(S[i][3]+6)*math.sin(math.pi/2*min(1,(i-12)/40))**.8) for i in reversed(R) if i>12]),LIN,LIN_S,(-7,10),8*q))
    # enamel: two bites in the edge down to the iron, a clean break at the front end
    bite={38:4,39:12,40:15,41:11,42:17,43:14,44:5, 127:6,128:15,129:19,130:16,131:21,132:18,133:8}
    d=P([deep(S,i,bite.get(i,0)) for i in R]+[deep(S,i,e(i)) for i in reversed(R) if i>3])
    chip=lambda a,b,ds:P([deep(S,i,-12) for i in range(a,b+1)]+[deep(S,i,x) for i,x in ds])
    c1=chip(35,48,[(48,7),(46,19),(44,30),(42,24),(40,29),(38,18),(35,5)]); c2=chip(123,137,[(137,6),(135,22),(132,38),(130,30),(127,34),(125,19),(123,5)])
    end=P([deep(S,0,-14),deep(S,6,-14),deep(S,5,4),deep(S,7,16),deep(S,7,28),deep(S,9,46),deep(S,0,60)])
    z=[(110,-8),(115,6),(109,16),(115,27),(108,37),(114,48),(108,58),(112,74)]
    o.append(cel(d,IVO,IVO_S,(-17,-13),9*q,inside=f'<path d="{P([deep(S,i,11) for i in range(54,90)]+[deep(S,i,19) for i in range(89,53,-1)])}" fill="#ffffff"/>'
        f'<path d="{c1} {c2} {end}" fill="{IRON}" stroke="{INK}" stroke-width="{7*q}" stroke-linejoin="round"/>'
        f'<path d="M{" L".join("%.1f,%.1f"%deep(S,i,x) for i,x in z)}" fill="none" stroke="{INK}" stroke-width="{6*q}" stroke-linejoin="round"/>'))
    return ''.join(o)
FIRE='M396,70 C404,44 428,26 476,20 C462,32 458,44 466,58 C482,24 520,2 560,-6 C592,-12 620,-20 644,-32 C644,4 606,30 578,48 C566,60 562,72 566,88 C584,70 606,62 652,60 C630,74 612,92 606,126 C626,110 652,106 680,102 C712,96 736,82 752,58 C760,110 722,146 684,168 C654,186 634,206 626,232 C644,222 664,220 696,222 C672,236 656,256 644,286 C628,326 592,366 540,398 L520,360 L560,200 L480,90 Z'
FIRE_IN='M426,74 C432,56 442,44 454,38 C450,48 454,64 464,82 C482,46 520,22 562,14 C586,8 606,4 624,-6 C616,14 588,32 566,44 C550,58 546,84 560,112 C576,90 592,82 616,78 C600,94 592,120 596,152 C616,130 646,124 680,120 C706,116 724,106 738,94 C732,124 706,142 676,156 C644,174 620,204 614,250 C632,240 646,236 664,237 C650,250 640,270 628,292 C614,324 586,352 540,384 L520,340 L560,200 L480,90 Z'

def ribbon(pts,n=12):
    """A strip along a curve; every point is (x, y, half width)."""
    S=curve(n,pts); R=range(len(S)); return P([deep(S,i,-S[i][2]) for i in R]+[deep(S,i,S[i][2]) for i in reversed(R)])

def head():
    """A woman past sixty who has heard your plan. Drawn at double size."""
    o=[]
    # roll at the back of the head, the lock at the nape, face
    o.append('<g transform="translate(34,2) scale(.86)">'+cel('M232,28 C244,-14 300,-24 324,12 C344,46 326,92 284,94 C250,94 226,64 232,28 Z',HAIR,HAIR_S,(-14,-12),17,inside=ink('M262,74 C304,76 318,36 292,22 C272,14 258,30 270,44',10,HAIR_S))+'</g>')
    o.append(cel('M206,176 C240,206 272,212 300,202 C322,194 338,180 350,156 C356,192 342,226 314,238 C284,250 236,256 200,254 Z',HAIR,HAIR_S,(-8,-12),17))
    face='M80,96 C66,120 60,140 60,158 L67,180 L60,204 L70,242 L76,278 L98,310 Q112,322 132,314 L186,274 L220,222 L234,150 L230,70 L120,50 Z'
    o.append(cel(face,SKIN,SKIN_S,(0,0),17,inside=f'<path d="M260,140 L228,196 L152,232 L166,266 L136,330 L260,330Z" fill="{SKIN_S}"/><path d="M116,176 L104,206 L92,240 L112,250 L122,232Z" fill="{SKIN_S}"/>'))
    # hair: swept up from the brow in one big wave, one lock hooks out in front
    o.append(cel('M76,126 C62,116 48,122 46,138 C30,112 34,78 58,60 C50,24 96,-6 146,-8 C206,-10 252,22 266,72 C280,120 272,166 248,196 C246,150 240,112 214,92 C176,64 108,72 76,126 Z',HAIR,HAIR_S,(-20,-16),17,
        inside=ink('M80,96 C76,44 134,16 184,28 C222,38 246,66 250,112 M118,74 C132,48 178,46 206,66',10,HAIR_S)))
    # eyes: heavy flat lids
    for e,lid,ix,iy,r in (('M70,184 L108,190 Q104,212 88,212 Q72,206 70,184 Z','M66,184 L74,164 L108,170 L112,190Z',92,196,11),('M132,190 L206,180 Q202,208 172,214 Q146,214 132,190 Z','M128,190 L142,164 L190,154 L212,180Z',176,195,15)):
        i=_id(); o.append(f'<path d="{lid}" fill="{HAIR_S}"/><clipPath id="{i}"><path d="{e}"/></clipPath><path d="{e}" fill="#fffdf6" stroke="{INK}" stroke-width="9" stroke-linejoin="round"/><g clip-path="url(#{i})"><circle cx="{ix}" cy="{iy}" r="{r}" fill="{COLD}"/><circle cx="{ix}" cy="{iy}" r="{r*.45}" fill="{INK}"/></g>')
    o.append(ink('M66,183 L112,190 M127,190 L208,179',13)+flat('M198,172 L230,159 L213,182 Z',INK))
    # brows: one flat, one that never comes down
    o.append(flat('M64,156 L112,166 L110,176 L64,167 Z',INK)+flat('M126,150 C142,118 166,100 190,104 C212,110 222,126 226,146 C210,130 196,122 180,122 C160,122 144,134 126,150 Z',INK))
    # nose, mouth, one line of age
    o.append(ink('M116,176 L103,204 L90,240 L98,250 L116,250',9)+ink('M128,244 Q140,252 144,264',6,SKIN_S))
    o.append(flat('M88,275 L102,266 L112,270 L122,265 L144,275 L130,290 Q114,296 104,290 Z',WINE)+ink('M86,277 L142,275 L151,284',8))
    return ''.join(o)

def boot(x,y,turn,s=1):
    """Long pointed enamel boot, toe hanging: shin, ankle, heel, arch, toe."""
    d='M-14,-120 L15,-122 C16,-76 10,-36 10,-12 L22,10 L18,26 C4,32 -4,46 -12,62 L-32,106 C-40,106 -43,90 -41,78 L-27,30 C-19,12 -11,2 -11,-12 C-11,-40 -15,-76 -14,-120 Z'
    return group(cel(d,HAIR,HAIR_S,(-8,-3),9,inside=f'<path d="M-60,50 L-16,72 L-30,120 L-70,110Z" fill="{IVO}" stroke="{INK}" stroke-width="6"/>',heavy=.5),x,y,s,turn)

def body():
    o=[]
    # inside of the coat, boots, far panel
    o.append(cel('M356,520 L462,540 L462,690 L438,706 L418,700 L396,712 L360,672 Z',LIN,LIN_S,(-30,0),8))
    o.append(boot(434,650,-9,.9)); o.append(boot(386,682,4,.96))
    o.append(cel('M352,470 L390,480 C388,540 376,580 360,624 L344,690 C330,646 328,596 338,540 Z',WINE,WINE_S,(-14,-5),9))
    # near panel: heavy cloth, cut to one long point
    o.append(cel('M368,470 L448,462 C470,510 480,570 480,634 C480,690 486,732 502,776 L440,714 C436,650 392,590 370,530 Z',WINE,WINE_S,(-20,-6),9,inside=f'<path d="M420,500 C442,560 456,630 463,692 L486,764 L440,716 C438,640 418,570 404,510Z" fill="{WINE_S}"/>'))
    # chest
    o.append(cel('M338,352 L474,340 L470,410 L454,480 L354,488 C352,460 332,430 334,398 Z',WINE,WINE_S,(-22,-8),9))
    # the long ivory edge: from the collar down the front and round the hem
    o.append(cel('M380,392 L398,392 C388,430 380,470 382,510 C388,570 440,620 452,704 L500,764 L502,778 L438,716 C428,640 374,590 366,520 C364,470 372,430 380,392 Z',IVO,IVO_S,(-4,-3),7,heavy=0))
    # neck
    o.append(cel('M360,290 L424,272 L424,352 L388,388 L370,356 Z',SKIN,SKIN_S,(-32,16),8))
    return ''.join(o)
def collar():
    return cel('M430,294 L460,280 L478,334 L446,364 L390,414 L388,384 L420,346 Z',IVO,IVO_S,(-12,-8),9)+cel('M356,318 L369,338 L378,370 L390,414 L368,388 L354,352 Z',IVO,IVO_S,(-6,-4),7)

def arms():
    o=[]
    # her right arm (far): elbow in the other hand, one finger up, back of the hand to us
    o.append(cel('M342,356 C322,366 306,392 298,424 L336,446 L350,410 Z',WINE,WINE_S,(-14,-8),8))
    r=cel('M282,416 Q306,398 332,412 L330,430 L286,434 Z',LIN,LIN_S,(-10,6),8)
    r+=cel('M295,430 L296,380 L288,356 L284,340 L286,318 L283,296 L286,272 Q292,262 298,272 L300,296 L304,314 Q309,305 316,306 L321,313 Q329,308 334,319 Q342,319 342,330 L338,352 L322,380 L321,430 Z',SKIN,SKIN_S,(-7,-5),8,over=ink('M305,315 L306,335 M321,314 L320,335 M333,321 L331,337',5)+flat('M288.5,284 L288.5,275 Q292,267 295.5,275 L295.5,284 Q292,286.500 288.5,284Z',WINE))
    r+=cel('M280,416 Q306,432 334,412 C342,440 340,468 330,490 L306,500 C292,494 283,476 280,456 Z',WINE,WINE_S,(-14,-8),9)
    o.append(group(r,-8,0))
    # her left arm (near)
    o.append(cel('M446,356 L482,328 C490,366 492,416 488,456 C485,482 474,494 456,498 L396,508 L390,456 L436,446 C444,420 444,386 446,356 Z',WINE,WINE_S,(-14,-10),9,inside=f'<path d="M432,440 L482,462 L466,484 L444,464 L428,460Z" fill="{WINE_S}"/>'))
    o.append(cel('M380,455 L400,452 L404,514 L384,518 Z',LIN,LIN_S,(-6,-4),8))
    o.append(cel('M382,464 L350,462 L336,444 Q328,438 324,446 L328,464 L302,465 Q289,467 291,476 L286,479 Q281,487 289,491 Q285,498 293,502 Q293,510 304,512 L350,514 L382,506 Z',SKIN,SKIN_S,(-6,-6),8,over=ink('M292,477 L327,476 M289,491 L327,489 M295,502 L329,501',5)+flat('M297,468 L305,467.500 L305,473.500 L296,473.500Z M289,481.500 L297,481 L297,486.500 L289,487Z M292,494 L300,494 L300,499 L294,499Z',WINE)))
    return ''.join(o)

def tea():
    """The tea has stopped on its way to the cup. She is still not sure."""
    o=''
    o+=cel('M-62,96 Q0,120 62,96 Q58,122 0,124 Q-58,122 -62,96 Z',IVO,IVO_S,(-12,-6),8)
    o+=f'<ellipse cx="0" cy="96" rx="62" ry="12" fill="{IVO}" stroke="{INK}" stroke-width="16"/><ellipse cx="0" cy="96" rx="62" ry="12" fill="{IVO}"/><ellipse cx="4" cy="98" rx="30" ry="5" fill="{IVO_S}"/>'
    o+=line('M44,28 Q80,20 74,46 Q66,66 34,62',IVO,9,8)
    o+=cel('M-50,14 L50,14 Q48,64 18,86 L-16,86 Q-48,64 -50,14 Z',IVO,IVO_S,(-18,-6),8,inside=f'<path d="M-60,34 L60,34 L60,46 L-60,46Z" fill="{WINE}"/>'+ink('M-37,28 Q-34,56 -22,70',6,'#ffffff'))
    o+=f'<ellipse cx="0" cy="14" rx="50" ry="13" fill="{IVO_S}" stroke="{INK}" stroke-width="16"/><ellipse cx="0" cy="14" rx="50" ry="13" fill="{IVO_S}"/><path d="M-44,18 Q0,2 44,18 Q0,34 -44,18Z" fill="{TEA_S}"/>'
    o+=cel('M-44,-92 C-58,-140 -14,-168 18,-156 C52,-142 52,-100 24,-80 C12,-70 12,-54 14,-38 C14,-20 -14,-20 -13,-40 C-14,-64 -8,-80 6,-94 C20,-108 16,-130 0,-132 C-18,-132 -20,-112 -22,-94 C-24,-80 -40,-80 -44,-92 Z',TEA,TEA_S,(-7,-6),8,over=ink('M-32,-112 C-32,-132 -16,-146 4,-146',7,'#FFC98A'))
    return o

LEAN=7
def figure(big=1.0, with_tea=True, dot=True):
    s=aura(FIRE,FIRE_IN,NIGHT,COLD)+shell(1 if big==1 else 1.25/big)
    if big!=1: s=f'<g transform="translate({450*(1-big)},{440*(1-big)}) scale({big})">{s}</g>'
    b=s+body()+group(head(),304,150,.5,5,150,300)+collar()+arms()
    o=group(b,0,0,1,LEAN,400,500)
    if dot: o+=bolt(364,822,29,20)
    if with_tea: o+=group(tea(),150,474,.92,-9)
    return o

def thought():
    """What stays behind: her outline in cold fire, without her. Bored already."""
    d=ribbon([(262,262,30),(256,206,34),(286,128,38),(356,82,41),(436,76,44),(516,108,48),(568,178,52),(572,262,55),(532,342,56),(468,412,56),(430,484,56),(414,566,52),(400,650,38),(384,744,8)])
    o=flat(d,NIGHT,14)+cel(d,COLD,'#0F9DB6',(-16,-12),1,heavy=0)
    o+=flat(ribbon([(258,196,3),(290,122,8),(358,74,9),(430,66,8),(480,78,3)]),'#D8FAFE')+flat(ribbon([(508,356,3),(446,414,8),(400,486,9),(384,560,3)]),'#D8FAFE')
    e=''
    for x,w,y in ((342,24,218),(416,35,216)):
        e+=f'<path d="M{x-w},{y} L{x+w},{y} Q{x+w-2},{y+40} {x},{y+42} Q{x-w+2},{y+40} {x-w},{y}Z" fill="#ffffff" stroke="{NIGHT}" stroke-width="13" stroke-linejoin="round"/><circle cx="{x+5}" cy="{y+16}" r="14" fill="{NIGHT}"/><path d="M{x-w-6},{y} L{x+w+6},{y}" stroke="{NIGHT}" stroke-width="18" stroke-linecap="round"/>'
    e+=f'<path d="M316,174 L360,190 M384,174 Q414,134 452,162" fill="none" stroke="{NIGHT}" stroke-width="17" stroke-linecap="round"/>'
    p=' '.join(f'{364+29*math.cos(math.radians(20+60*k)):.1f},{822+29*math.sin(math.radians(20+60*k)):.1f}' for k in range(6))
    return group(o+e,0,0,1,LEAN,400,500)+f'<polygon points="{p}" fill="{COLD}" stroke="{NIGHT}" stroke-width="14" stroke-linejoin="round"/>'

def blow(col,shade,pale,edge=INK):
    """A curved stroke of pressure with a hard burst at its end."""
    star=lambda k:P([(math.cos(math.radians(a))*r*k,math.sin(math.radians(a))*r*k) for a,r in zip(range(0,360,30),(110,48,84,44,116,48,88,46,108,44,86,50))])
    return flat('M286,150 C110,150 -20,290 10,500 L60,486 C66,360 150,262 286,240 Z',edge,0)+f'<path d="M286,150 C110,150 -20,290 10,500 L60,486 C66,360 150,262 286,240 Z" fill="{col}" stroke="{edge}" stroke-width="26" stroke-linejoin="round"/>'+flat('M230,186 C116,206 40,300 34,424 C70,316 130,248 230,214 Z',pale)+f'<g transform="translate(40,530)"><path d="{star(1)}" fill="{col}" stroke="{edge}" stroke-width="26" stroke-linejoin="round"/>{flat(star(.52),pale)}</g>'

U=.965                                                         # scale of the large figure on the sheet
SKIP=os.path.join(ROOT,'docs/concepts/_skip_idle.png')
def page():
    foot=855                                                   # lowest point of the bolt in figure()
    o='<ellipse cx="372" cy="1003" rx="118" ry="12" fill="#8fb4bd"/>'+group(figure(),20,1000-foot*U,U)
    o+=title('QUALM',60,112,92)+note('The back of the giant\'s mind. Villain, floating psychic. Concept sketch, not a game model.',64,152,27)
    o+=note('The tea has stopped on its way. She is still not sure.',64,1056,22)+note('The bolt under her feet is the one she never screwed in.',64,1088,22)
    u=19.0; q=u/PX; g=676                                      # beside Skip: both at 19 px for one unit
    o+=title('BESIDE SKIP',900,215)+f'<path d="M900,{g+4} L1390,{g+4}" stroke="{INK}" stroke-width="5" stroke-linecap="round"/>'
    o+=picture(SKIP,900,g-16*u*423/428,16*u)+f'<ellipse cx="1206" cy="{g+4}" rx="50" ry="6" fill="#8fb4bd"/>'+group(figure(),1016,g-foot*q-3,q)+note('Skip: 16 units. Qualm: 21.5 units with her shell.',900,g+35)
    b=.40; o+=title('IN BLACK',1440,215)+group(black(figure(with_tea=False)),1376,575-foot*b,b)+group(black(figure(with_tea=False)),1690,575-foot*.0805,.0805)+note('64 px',1722,602,19,'middle')
    k=.205; y=966-foot*k
    o+=title('SECOND THOUGHTS',900,767)
    o+=group(blow(WINE,WINE_S,'#fff6ee')+figure(with_tea=False),914,y,k)+group(blow(COLD,LIN,'#ffffff',NIGHT)+thought(),1100,y,k)+group(figure(with_tea=False),1270,y-14,k)
    o+=f'<path d="M1240,900 L1296,900" stroke="{INK}" stroke-width="5" stroke-dasharray="10 9"/><path d="M1296,888 L1314,900 L1296,912Z" fill="{INK}"/>'
    o+=note('1. She hits.',900,994)+note('2. She leaves. Her thought hits again.',1074,994)
    o+=title('GO BIG: THE SKULL',1440,652,33)+group(figure(2.1,False),1508,1000-foot*.215,.215)
    o+=swatches([(WINE,'Wine'),(IVO,'Ivory'),(LIN,'Lining'),(COLD,'Cold fire'),(NIGHT,'Night'),(HAIR,'Steel'),(TEA,'Tea'),(BRASS,'Brass')],900,1022,78,18)
    return o

if __name__=='__main__':
    if '--work' in sys.argv: sheet(sys.argv[1], group(figure(),0,0,1.25)+group(black(figure(with_tea=False)),900,0,.6)+group(black(figure(with_tea=False)),1000,700,64/790),1500,1125,0)
    else: sheet(sys.argv[1] if len(sys.argv)>1 else os.path.join(ROOT,'docs/concepts/qualm.png'),page())

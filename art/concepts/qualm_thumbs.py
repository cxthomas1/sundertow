"""Three thumbnails for Qualm, in colour and in black at 64 px. python3 art/concepts/qualm_thumbs.py -> out/concepts/qualm_thumbs.png"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
from qualm import figure as question, PORC, PORC_S

def second_face():
    """B. She has turned her back on you, and the back of her head has a face too."""
    A,S,L,LS,H='#14505f','#0a2b3c','#ff7a2e','#b3431d','#2f8290'
    o=[aura('M306,250 Q250,190 286,140 Q280,80 340,66 Q360,10 412,30 Q470,10 490,72 Q546,92 526,150 Q556,200 500,256 Z','M322,240 Q276,190 306,148 Q302,96 352,82 Q372,38 412,52 Q456,38 474,86 Q520,104 504,154 Q526,196 486,244 Z',L,'#ffd9a8')]
    for x,s in ((0,1),(800,-1)):   # hands, palms down, as if they hold strings
        o.append(f'<g transform="translate({x},0) scale({s},1)">'+part('M214,404 L150,440 Q112,446 92,462 L76,496 L88,500 L104,476 L100,520 L112,522 L122,482 L126,528 L138,528 L142,484 L154,518 L164,514 L162,474 L232,452 Z',PORC,PORC_S,(-6,-6) if s>0 else (6,-6),7)+'</g>')
    o.append(part('M392,690 L420,690 L414,744 L398,792 L386,744 Z',PORC,PORC_S,(-8,0),8))
    o.append(part('M400,238 L508,262 Q604,290 628,392 L640,470 L584,500 L566,640 L520,560 L470,742 L420,620 L352,770 L322,580 L262,680 L226,500 L164,470 L176,384 Q200,290 292,262 Z',A,S,(-26,-10),10,
        inside=f'<path d="M352,770 L322,580 L340,330 L366,560Z M470,742 L420,620 L418,340 L456,560Z M584,500 L540,330 L556,560 L570,640Z M262,680 L226,500 L260,340 L270,520Z" fill="{S}"/><path d="M206,350 Q226,304 280,286 L284,300 Q238,316 220,360Z" fill="{H}"/>'))
    o.append(part('M330,262 L400,228 L472,262 L456,300 L400,280 L344,300 Z',L,LS,(-10,-6),8))
    # head in profile to the left, mask on the back of it
    o.append(part('M352,104 L342,150 L322,176 L338,184 L334,204 L346,230 L388,246 L420,240 L420,96 Z',PORC,PORC_S,(-6,0),8))
    o.append(part('M346,120 Q360,58 420,60 Q492,64 494,150 Q492,214 446,252 L392,250 Q372,190 372,140 Z',A,S,(-12,-8),9))
    o.append(part('M396,112 Q440,92 482,116 Q490,170 468,212 L440,240 L412,212 Q390,170 396,112 Z',PORC,PORC_S,(-10,-6),7,over=f'<path d="M404,152 L432,160 Q418,176 404,152Z M448,160 L476,152 Q462,176 448,160Z" fill="{L}" stroke="{INK}" stroke-width="5" stroke-linejoin="round"/><path d="M402,138 L432,148 M448,148 L478,138" stroke="{INK}" stroke-width="7"/><path d="M414,200 Q440,220 466,200" fill="none" stroke="{INK}" stroke-width="6"/><path d="M462,112 L454,134 L464,144" fill="none" stroke="{BRASS}" stroke-width="5"/>'))
    o.append(bolt(400,330,24,20)); return ''.join(o)

def no_chair():
    """C. She has been sitting down for nine thousand years. There is no chair. The back of her head stands open like a fan."""
    A,S,L,LS,H='#2c2f3f','#171528','#f0503c','#8f1f36','#5d6480'
    o=[aura('M388,170 Q344,110 390,70 Q392,10 456,20 Q500,-30 560,14 Q640,10 650,80 Q710,120 670,190 Q690,250 620,270 Z','M404,160 Q366,112 408,82 Q412,30 464,38 Q504,0 552,32 Q622,32 630,90 Q684,126 650,186 Q664,236 610,252 Z',L,'#ffc7b0')]
    for t in (74,46,18,-10):   # fan of skull plates
        o.append(group(part('M478,170 L450,60 Q478,34 510,58 L498,170 Z',PORC,PORC_S,(-10,-4),8,over=f'<path d="M470,82 Q482,74 492,82" fill="none" stroke="{BRASS}" stroke-width="6"/>'),0,0,1,t,488,190))
    # coat falling behind the seat
    o.append(part('M470,470 L590,440 Q640,520 618,620 L590,770 L548,660 L516,730 L480,600 Z',A,S,(-20,-8),10,inside=f'<path d="M560,470 Q590,560 562,680 L590,770 L604,560Z" fill="{S}"/>'))
    # far leg: thigh forward, shin down
    o.append(part('M470,470 L300,476 Q262,486 260,524 L268,650 L246,700 L190,716 Q184,730 200,734 L286,728 L308,650 L316,548 L480,540 Z',A,S,(-12,-10),9,inside=f'<path d="M150,640 L330,640 L330,760 L150,760Z" fill="{PORC}"/><path d="M150,640 L330,640" stroke="{INK}" stroke-width="8"/>'))
    # near leg crossed over
    o.append(part('M560,440 L350,410 Q290,404 262,440 L170,560 L120,566 Q104,574 116,586 L190,614 L226,590 L330,484 L540,540 Z',A,S,(-12,-14),9,inside=f'<path d="M100,530 L196,526 L250,586 L190,640 L90,620Z" fill="{PORC}"/><path d="M192,520 L254,580" stroke="{INK}" stroke-width="8"/>'))
    # torso leaning back
    o.append(part('M446,288 L540,270 Q610,300 612,380 L596,500 Q540,560 470,532 L440,420 Z',A,S,(-22,-10),9,inside=f'<path d="M470,300 L520,420 L500,540 L476,540 L488,424 L446,310Z" fill="{L}"/>'))
    # far arm out along the invisible armrest, tea above it
    o.append(part('M456,330 L372,372 L300,356 L250,362 L240,374 L262,378 L250,392 L286,396 L366,410 L470,390 Z',A,S,(-8,-8),8,inside=f'<path d="M220,330 L318,340 L306,420 L220,420Z" fill="{PORC}"/><path d="M316,340 L306,410" stroke="{INK}" stroke-width="7"/>'))
    # head tipped on to the knuckles
    o.append(group(part('M434,170 L424,206 L430,236 L460,264 Q500,256 516,214 L518,160 Q478,130 434,170 Z',PORC,PORC_S,(-10,-6),7)+part('M430,190 Q430,128 486,124 Q540,128 538,196 L516,236 Q516,184 486,168 Q456,166 430,190 Z','#fff','#c9c8d8',(-10,-6),7)
        +f'<path d="M436,204 L456,206 M474,206 L500,202" stroke="{INK}" stroke-width="10"/><path d="M440,214 L454,214 M476,214 L496,212" stroke="{L}" stroke-width="7"/><path d="M448,244 L474,240" stroke="{INK}" stroke-width="6"/>',0,0,1,14,480,200))
    o.append(part('M590,320 Q660,350 650,420 L600,440 L560,330 L520,290 L524,252 L552,244 L580,262 Z',A,S,(-12,-8),8,inside=f'<path d="M500,230 L600,230 L584,286 L510,300Z" fill="{PORC}"/><path d="M516,302 L590,280" stroke="{INK}" stroke-width="7"/>'))
    o.append(bolt(560,360,22,20)); return ''.join(o)

def small(svg,x,y):  # the same figure 64 px tall
    return group(black(svg),x,y,64/800)
if __name__=='__main__':
    F=[(question(),'A  THE QUESTION','Her outline asks it for her.'),(second_face(),'B  THE FACE BEHIND','The back of her head looks at you.'),(no_chair(),'C  THERE IS NO CHAIR','She sits. She has always sat.')]
    b=''
    for i,(f,t,n) in enumerate(F):
        x=20+i*590; b+=group(f,x+(-10 if i==2 else 10),152,.8)+title(t,x+40,60,34)+note(n,x+40,92,21)
        b+=group(black(f),x+190,850,.2)+small(f,x+400,920-14)+note('64 px',x+432,1010,19,'middle')
    sheet(os.path.join(ROOT,'out/concepts/qualm_thumbs.png'),b,1800,1040,0)

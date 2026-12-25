"""Three thumbnails for High Five: other outline, other head, other pose. python3 art/concepts/high_five_thumbs.py -> out/concepts/high_five_thumbs.png"""
import math, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
COB='#2B4FD0'; COB_S='#1b2b86'; CREAM='#F4EEE0'; CREAM_S='#c6b6cc'; NAVY='#2f3164'; NAVY_S='#1f1c44'; BEAM='#FF4F7B'; PALE='#FFC2CF'
LAMPS=['#ff5fae','#38a8ff','#3ccf6e','#ffc928','#f0372f']
def tr(d,a=0,x=0,y=0,s=1.0,sx=1.0):
    """Turn, scale and move the points of an absolute path, so that the light stays where it is."""
    c,n=math.cos(math.radians(a)),math.sin(math.radians(a))
    def f(m):
        u,v=float(m[1])*s*sx,float(m[2])*s
        return f'{u*c-v*n+x:.1f},{u*n+v*c+y:.1f}'
    return re.sub(r'(-?[\d.]+),(-?[\d.]+)',f,d)
def pg(t,a=0,x=0,y=0,s=1.0,sx=1.0): return tr('M'+' L'.join(t.split())+' Z',a,x,y,s,sx)
def ab(t,lit=(-14,-8),w=9,**k): return part(pg(t),COB,COB_S,lit,w,**k)
def cr(t,lit=(-14,-8),w=9,**k): return part(pg(t),CREAM,CREAM_S,lit,w,**k)
def nv(t,lit=(-10,-6),w=9,**k): return part(pg(t),NAVY,NAVY_S,lit,w,**k)
def finger(x,y,a,L,col,W=15,lit=(-7,-3)):
    d=f'M{-W*.8},0 L{-W},{-L*.45} L{-W*.9},{-L+12} L{-W*.45},{-L} L{W*.45},{-L} L{W*.9},{-L+12} L{W},{-L*.45} L{W*.8},0 Z'
    lamp=f'M{-W*.5},{-L*.55} L{-W*.5},{-L+15} L{-W*.2},{-L+9} L{W*.2},{-L+9} L{W*.5},{-L+15} L{W*.5},{-L*.55} Z'
    return part(tr(d,a,x,y),COB,COB_S,lit,8)+flat(tr(lamp,a,x,y),col,3.5)
def sword(x,y,a,L,W=21):
    b=f'M{-W},-30 L{-W},{-L+18} L{-W*.2},{-L-14} L{W},{-L+34} L{W},-30 Z'; c=f'M{-W*.34},-30 L{-W*.34},{-L+24} L{-W*.1},{-L+12} L{W*.34},{-L+38} L{W*.34},-30 Z'
    return f'<path d="{tr(b,a,x,y)}" fill="{BEAM}" stroke="#8c1747" stroke-width="11" stroke-linejoin="round"/>'+flat(tr(c,a,x,y),'#ffeef0')+part(pg('-36,-36 36,-36 30,-20 -30,-20',a,x,y),COB,COB_S,(-5,-3),7)+part(pg('-9,-20 9,-20 9,46 -9,46',a,x,y),NAVY,NAVY_S,(-4,-2),7)
def ink(d,w): return line(d,INK,w)
def eyes(x,y,s=1.0,g=26):
    o=''
    for k in (-1,1):
        cx=x+k*g/2*s*(1.05 if k<0 else .95)+(k*3)
        o+=flat(pg(f'{-10},{-5} 10,{-5} 8,7 -8,7',k*8,cx,y,s),'#fffdf4',4)+f'<circle cx="{cx+3*s}" cy="{y+1}" r="{4.2*s}" fill="{INK}"/>'
    return o

def one():
    """THE MONUMENT: square, wide, sword planted. The fan stands straight up like a tower helmet."""
    o=[]
    for s,(a) in ((-1,0),(1,0)):
        X=lambda v:400+s*v
        q=lambda t:' '.join(f'{X(float(p.split(",")[0]))},{p.split(",")[1]}' for p in t.split())
        o.append(cr(q('10,520 100,520 118,650 40,650')))
        o.append(ab(q('30,640 132,640 160,800 34,800')))
        o.append(cr(q('44,622 116,622 122,684 82,706 42,684')))
        o.append(ab(q('30,796 160,796 186,832 186,858 26,858')))
    o.append(nv('330,430 470,430 480,520 320,520')); o.append(ab('300,488 500,488 486,550 400,580 314,550'))
    for s in (-1,1):
        q=lambda t:' '.join(f'{400+s*float(p.split(",")[0])},{p.split(",")[1]}' for p in t.split())
        o.append(nv(q('150,350 214,350 220,440 160,440'))); o.append(cr(q('150,430 232,420 214,520 90,560 70,510 140,480')))
    o.append(ab('250,300 550,300 540,390 470,450 330,450 260,390'))
    for s in (-1,1):
        q=lambda t:' '.join(f'{400+s*float(p.split(",")[0])},{p.split(",")[1]}' for p in t.split())
        o.append(ab(q('118,276 140,256 176,258 186,268 220,266 262,292 266,380 214,396 130,370')))
    for i,(x,L) in enumerate(((-48,104),(-24,132),(0,144),(24,132),(48,84))): o.append(finger(400+x,214,0,L,LAMPS[i],12.5))
    o.append(ab('340,206 460,206 468,270 440,306 360,306 332,270')); o.append(cr('356,240 444,240 440,276 420,300 380,300 360,276',(-8,-4),6)); o.append(eyes(400,262,1.1)+ink('M384,290 L416,290',6))
    o.append(sword(400,500,180,350,17))
    o.append(nv('352,478 448,478 452,522 430,536 370,536 348,522',over=line('M376,486 L376,528 M400,486 L400,530 M424,486 L424,528',INK,5)))
    return ''.join(o)

def two():
    """THE CURTAIN CALL: slim and tall, one foot on his own box, sword on the shoulder. The fingers run back over the head like a cockatoo."""
    o=[]
    o.append(sword(270,420,-34,400,14))
    # far (left) arm, fist on the hip
    o.append(nv('500,330 548,344 604,452 560,470')); o.append(ab('556,430 616,446 604,480 500,540 474,506'))
    # standing leg, then the leg on the box
    o.append(cr('340,520 420,520 410,680 340,690')); o.append(ab('330,660 414,660 420,806 316,806')); o.append(cr('340,644 408,644 410,700 372,722 336,700')); o.append(ab('312,800 420,800 446,836 446,858 296,858'))
    o.append(part(pg('500,752 668,752 668,858 500,858'),'#d9a15f','#9a6238',(-20,-10)))
    o.append(cr('400,520 470,510 590,590 566,652 400,590')); o.append(ab('548,590 618,600 612,704 540,704')); o.append(cr('560,564 622,590 622,636 582,652 548,628')); o.append(ab('532,700 612,700 676,730 676,750 524,750'))
    o.append(nv('360,440 450,440 462,510 350,510')); o.append(ab('336,494 474,494 460,548 400,566 346,548'))
    o.append(ab('300,320 500,300 520,370 456,456 356,456 312,390'))
    o.append(ab('478,290 506,280 552,300 566,350 520,372 484,350'))
    # near arm: hand at the collar bone holding the sword
    o.append(nv('250,350 310,360 286,470 230,460')); o.append(cr('216,452 282,470 330,420 300,372 262,404'))
    o.append(ab('226,306 250,286 284,286 296,294 324,300 330,370 270,392 216,370'))
    o.append(nv('258,380 312,372 328,410 300,440 256,432',over=line('M272,384 L272,430 M290,382 L290,434',INK,5)))
    # head in profile-ish, crest along the middle
    for i,(a,L,px,py) in enumerate(((-86,104,372,250),(-62,116,376,234),(-38,120,388,220),(-14,112,404,208),(12,92,424,206))): o.append(finger(px,py,a,L,LAMPS[i],14))
    o.append(ab('366,206 440,196 474,220 478,262 452,304 396,304 362,262')); o.append(cr('404,230 476,224 490,262 486,322 456,334 408,290',(-10,-4),6,over=ink('M446,306 L480,298',6))); o.append(eyes(446,252,1.05))
    return ''.join(o)

def three():
    """THE OPEN HAND: one long line from the sword tip to the raised palm. The head sits in an open hand with a thumb."""
    o=[]
    o.append(sword(168,556,-136,330,16))
    # legs: back leg long and straight, front leg bent
    o.append(cr('330,520 410,530 356,690 276,672')); o.append(ab('262,650 362,676 318,812 200,800')); o.append(cr('284,630 358,650 350,706 306,722 270,694')); o.append(ab('196,794 318,806 322,858 142,858 146,834'))
    o.append(cr('400,530 484,510 574,650 500,690')); o.append(ab('484,664 586,650 606,802 480,806')); o.append(cr('500,622 574,610 590,672 548,706 498,684')); o.append(ab('478,800 604,796 668,834 670,858 472,858'))
    o.append(nv('352,430 452,420 470,506 350,512')); o.append(ab('326,490 484,474 480,532 414,572 340,548'))
    # raised arm
    o.append(nv('570,300 690,330 700,372 570,360')); o.append(ab('656,346 730,372 752,214 676,204'))
    o.append(ab('272,322 520,276 548,356 470,440 344,452 280,400'))
    for i,(a,L,px,py) in enumerate(((-16,66,682,128),(-4,76,704,122),(8,72,728,124),(22,58,748,134))): o.append(part(tr(f'M-11,0 L-12,{-L+10} L-6,{-L} L6,{-L} L12,{-L+10} L11,0 Z',a,px,py),NAVY,NAVY_S,(-5,-3),8))
    o.append(nv('674,176 644,156 622,120 638,108 664,128 686,146')); o.append(nv('668,132 760,130 754,196 736,214 690,214 670,190'))
    o.append(ab('500,250 526,226 560,226 572,236 606,240 632,270 626,350 560,356 506,320'))
    # sword arm
    o.append(nv('186,370 246,380 214,470 156,456')); o.append(cr('136,446 222,440 206,536 146,540')); o.append(ab('176,316 206,294 238,298 248,306 284,310 298,340 288,410 220,428 160,392'))
    o.append(nv('140,526 206,526 212,570 184,590 142,580',over=line('M156,534 L150,576 M174,536 L170,582 M192,536 L190,580',INK,5)))
    for i,(a,L) in enumerate(((-40,128),(-17,144),(5,146),(27,132))): o.append(finger(402,232,a,L,LAMPS[i],15))
    o.append(finger(424,250,72,104,LAMPS[4],15))
    o.append(ab('344,196 396,176 452,186 472,220 466,268 430,302 376,298 344,258')); o.append(cr('372,226 468,216 472,262 448,304 410,308 376,274',(-8,-4),6)); o.append(eyes(426,250,1.2)+ink('M404,286 Q430,294 454,280',6))
    return ''.join(o)

NAMES=(('A  THE MONUMENT',one),('B  THE CURTAIN CALL',two),('C  THE OPEN HAND',three))
if __name__=='__main__':
    b=''
    for i,(n,f) in enumerate(NAMES):
        x=30+i*590; b+=title(n,x+20,64,34)+group(f(),x+(10,0,6)[i],90,.72)+group(black(f()),x+262,868-64*860/790,64/790)+note('64 px',x+350,866,21)
    sheet(sys.argv[1] if len(sys.argv)>1 else os.path.join(ROOT,'out/concepts/high_five_thumbs.png'),b,1800,900,709)

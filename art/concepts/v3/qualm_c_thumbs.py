"""Three black thumbnails for Qualm, direction C. python3 art/concepts/v3/qualm_c_thumbs.py -> out/concepts/v3/work/qualm_c_thumbs.png"""
from qualm_c import *
K=INK
limb=lambda *p: f'<path d="{ribbon(p)}" fill="{K}"/>'
blob=lambda p: f'<path d="{shp(p)}" fill="{K}"/>'
def hand(x,y,a,curl=0,s=1,m=1):
    o=blob([(-26,-18),(20,-26),(40,0),(20,24),(-26,16)])
    for i,l in enumerate((104,120,112,86)):
        b=(i-1.5)*15; p=[(22,(i-1.5)*13,9)]; ang=b
        for j,q in enumerate((.42,.33,.25)): ang+=curl; d=rot2((l*q,0),ang); p.append((p[-1][0]+d[0],p[-1][1]+d[1],(7.5,5.5,1)[j]))
        o+=limb(*p)
    o+=limb((-8,-16,10),(26,-46,8),(54,-54 if curl<20 else -40,1))
    return f'<g transform="translate({x},{y}) rotate({a}) scale({s},{s*m})">{o}</g>'
def disc(cx,cy,a,b,t,r0=.70,half=None):
    """Ring, half = 'back' or 'front'."""
    A=np.linspace(math.pi,2*math.pi,60) if half=='back' else np.linspace(0,math.pi,60)
    P=[(a*math.cos(x),b*math.sin(x)) for x in A]+[(a*r0*math.cos(x),b*r0*math.sin(x)*.86) for x in A[::-1]]
    return f'<g transform="translate({cx},{cy}) rotate({t})"><path d="{poly(P)}" fill="{K}"/></g>'
def moon(x,y,r): return blob([(x-r,y),(x-r*.7,y-r*.7),(x,y-r),(x+r*.35,y-r*.55,'c'),(x+r*.2,y-r*.1,'c'),(x+r*.8,y+r*.1,'c'),(x+r*.55,y+r*.8),(x,y+r),(x-r*.7,y+r*.7)])+blob([(x+r*.6,y-r*.8,'c'),(x+r*1.2,y-r*.3,'c'),(x+r*.6,y-r*.2,'c')])
def comet(x,y,s=1): return limb((x,y,16*s),(x+90*s,y-20*s,12*s),(x+230*s,y-90*s,1))+limb((x,y,14*s),(x+110*s,y+6*s,9*s),(x+260*s,y-10*s,1))
def head(x,y,a): return f'<g transform="translate({x},{y}) rotate({a})">'+blob([(-60,-40),(-30,-98),(40,-104),(88,-50),(70,30),(20,78),(-22,102,'c'),(-46,70),(-62,26,'c'),(-56,0)])+'</g>'
def needle():
    """Crescent body through a tilted disc, one arm over the opponent."""
    o=disc(850,1010,560,118,-13,.72,'back')
    o+=limb((760,400,86),(930,430,80),(1110,560,62),(1240,720,40),(1330,850,22),(1390,930,1))+limb((820,350,60),(1040,360,34),(1240,470,16),(1380,640,1))
    o+=head(740,405,-6)+blob([(690,480,'c'),(735,560),(830,590),(900,520,'c'),(905,650),(985,720,'c'),(935,780),(905,900),(935,1040),(930,1200),(770,1200),(775,1020),(770,900),(715,770),(650,690,'c'),(710,640)])
    for p in ([(870,1100,80),(890,1400,54),(840,1680,26),(730,1880,1)],[(820,1100,60),(790,1380,44),(720,1580,20),(620,1720,1)],[(920,1100,50),(980,1340,40),(980,1540,20),(900,1720,1)],[(930,1060,40),(1090,1240,34),(1240,1230,18),(1390,1080,1)]): o+=limb(*p)
    o+=limb((690,690,40),(560,790,30),(430,800,22),(350,790,17))+hand(330,790,170,-22)+limb((950,720,38),(1040,870,30),(1110,1000,20),(1130,1040,17))+hand(1135,1060,60,12)
    return o+disc(850,1010,560,118,-13,.72,'front')+moon(330,1200,74)+comet(1130,250)
def fist():
    """Bent over, the star in her fist under her chin; the hair itself is the disc."""
    o=disc(840,980,600,190,-24,.80,'back')
    o+=limb((720,430,90),(900,330,96),(1120,380,84),(1300,560,56),(1390,760,34),(1360,960,20))
    o+=head(690,470,-16)+blob([(680,560,'c'),(780,600),(880,520,'c'),(950,640),(1000,760),(960,900),(960,1040),(950,1200),(800,1200),(820,1000),(790,880),(700,760),(670,680)])
    for p in ([(890,1100,80),(920,1400,54),(860,1680,26),(740,1860,1)],[(840,1100,60),(810,1380,44),(730,1580,20),(620,1700,1)],[(940,1100,50),(1040,1340,40),(1060,1540,20),(1000,1740,1)]): o+=limb(*p)
    o+=limb((700,680,40),(640,860,30),(560,720,22),(540,660,17))+hand(538,640,265,40)+limb((980,740,38),(1120,860,30),(1240,820,20),(1280,800,17))+hand(1290,790,-20,-14)
    return o+disc(840,980,600,190,-24,.80,'front')+moon(250,1270,64)
def eclipse():
    """Upright and symmetrical, a bent arc of light stands behind head and shoulders like the light round a black hole."""
    A=np.linspace(math.pi*1.04,math.pi*1.98,50); o=f'<path d="{poly([(840+430*math.cos(a),900+640*math.sin(a)) for a in A]+[(840+398*math.cos(a),900+600*math.sin(a)) for a in A[::-1]])}" fill="{K}"/>'
    o+=disc(840,960,590,96,-9,.72,'back')+limb((790,360,84),(930,460,84),(1010,680,60),(1130,860,30),(1280,900,1))
    o+=head(770,400,-4)+blob([(710,480,'c'),(750,560),(840,580),(910,500,'c'),(920,640),(1000,720,'c'),(940,780),(900,900),(930,1040),(920,1200),(770,1200),(760,1020),(770,900),(720,770),(650,710,'c'),(720,640)])
    for p in ([(850,1100,84),(850,1400,56),(840,1700,24),(830,1900,1)],[(800,1100,60),(740,1380,40),(680,1560,18),(610,1660,1)],[(900,1100,50),(960,1340,40),(990,1540,18),(960,1700,1)]): o+=limb(*p)
    o+=limb((690,720,40),(600,860,30),(530,990,20),(500,1040,17))+hand(490,1060,130,18,1,-1)+limb((960,730,38),(1050,860,30),(1130,980,20),(1150,1030,17))+hand(1160,1050,55,14)
    return o+disc(840,960,590,96,-9,.72,'front')+moon(300,1090,60)+comet(1240,560,.8)
if __name__=='__main__':
    os.makedirs(OUT+'/work',exist_ok=True)
    b=''.join(at(f(),x,20,.42)+title(t,x+230,900,26)+at(f(),x+60,905,.036) for x,f,t in ((-70,needle,'1 THE NEEDLE'),(500,fist,'2 THE FIST'),(1070,eclipse,'3 THE ECLIPSE')))
    render(OUT+'/work/qualm_c_thumbs.png',b,1750,1000,'#cfe7ea')

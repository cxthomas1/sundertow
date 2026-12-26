"""Three black pose thumbnails for SKIP B (A was taken). python3 art/concepts/v3/skip_b_thumbs.py -> out/concepts/v3/work/skip_b_thumbs.png"""
import sys; sys.path.insert(0,'/home/user/sundertow/art/concepts/v2')
from skip_draw import *
from PIL import ImageFont
MT=dict(b=['#1d1230']*4,r=['#c9302a']*4,g=['#8a86a0']*4,w=['#cfe7ea']*4)
U=[(-.04,26,30),(.12,33,34),(.35,30,29),(.62,23,23),(.88,18,18),(1,17,17)];Lo=[(0,17,17),(.12,17,19),(.32,16,24),(.55,13,20),(.85,11,12),(1,11,11)]
AU=[(-.06,22,20),(.1,25,23),(.4,22,20),(.8,18,18),(1,17,17)];AL=[(0,18,18),(.2,19,18),(.5,17,16),(.9,15,15),(1,15,15)]
def man(c,head,ha,neck,sL,sR,hL,hR,kL,aL,kR,aR,eL,wL,eR,wR,coat,boot,shoe,hands=(0,0)):
    b=lambda p,**k:c.part(p,'b',flat=True,w=0,**k)
    for p in coat:b(p)
    for h,k,a in((hL,kL,aL),(hR,kR,aR)):b(limb(h,k,U));b(limb(k,a,Lo))
    b([(sL[0]-10,sL[1]-10,None,False),(neck[0]-22,neck[1]-14,None,False),(neck[0]+22,neck[1]-14,None,False),(sR[0]+10,sR[1]-10,None,False),((sR[0]+hR[0])/2+2,(sR[1]+hR[1])/2,None,False),(hR[0]+28,hR[1]+10,None,False),(hL[0]-26,hL[1]+10,None,False),((sL[0]+hL[0])/2+4,(sL[1]+hL[1])/2,None,False)])
    for s,e,w in((sL,eL,wL),(sR,eR,wR)):b(limb(s,e,AU));b(limb(e,w,AL))
    b(limb(neck,head,[(0,20,20),(1,16,16)]))
    T=M.at(head[0],head[1],ha,.5)
    b('-70,10 -72,-60 -40,-112 20,-130 70,-112 92,-60 88,0 80,50 50,104 14,122 -20,104 -58,60',T=T)
    b('-60,-60! -50,-130 10,-160 80,-150 122,-110 136,-50 124,0 112,40! 104,0 90,-30! 60,-60 0,-90',T=T)
    b('-70,96! -92,150 -60,190 0,200 70,190 100,150 92,92! 60,140 0,150 -40,140',T=T)
    for (e,w),r in zip(((eL,wL),(eR,wR)),hands):
        a=math.degrees(math.atan2(w[1]-e[1],w[0]-e[0]))+r;b('-6,-12 14,-16 36,-14 52,-4 50,10 34,15 8,13 -6,11',T=M.at(*w,a))
    T=M.at(*boot);b('-34,-10 -44,-70 -48,-128! -70,-150! -34,-146! 32,-140! 34,-60 28,-20 60,10 100,26 114,48 110,66! -40,66! -50,50 -78,56! -76,20! -46,10',T=T)
    T=M.at(*shoe);b('-24,-60! 24,-60! 24,-10 60,10 84,24 86,42! -28,42! -26,0',T=T)
out=Image.new('RGBA',(1500,840),hexc('#cfe7ea'))
def mk(i,f):
    c=Canvas(500,780,.82,-20,0,2,mats=MT);f(c);out.alpha_composite(c.rgba(w=0),(500*i,20))
def A(c):
    man(c,(372,106),-6,(352,196),(276,246),(436,226),(300,470),(376,484),(292,668),(306,860),(474,648),(560,820),(178,366),(256,456),(524,352),(604,268),
     ['276,236! 220,330 210,460 150,600 96,716! 190,742 240,700 330,690 420,700 520,716 590,676! 530,560 480,440 446,240!'],(562,832,-8,1),(306,872,0,1,-1),(10,40))
    c.part('640,150! 668,140! 676,176! 650,186!','b',flat=True,w=0);c.cord('300,470 262,520 262,580 300,590 310,530 300,480','r',7,w=0,flat=True)
def B(c):
    man(c,(420,150),2,(400,236),(322,276),(474,270),(330,500),(402,506),(310,690),(300,862),(560,520),(556,690),(240,396),(300,490),(560,390),(590,480),
     ['330,260! 280,360 250,480 170,600 90,690! 180,740 260,700 360,690 430,600 470,420 480,280!'],(556,704,0,1),(300,872,0,1,-1),(10,30))
    c.part('440,772! 720,772! 750,910! 410,910!','g',flat=True,w=0)
def C(c):
    man(c,(388,110),4,(368,200),(292,250),(446,226),(330,470),(404,476),(262,646),(180,800),(440,664),(458,856),(230,380),(190,500),(540,300),(500,196),
     ['290,240! 240,340 200,450 90,560 20,600! 100,680 180,640 260,690 360,640 460,560 460,260!'],(458,850,2,1),(180,806,38,1),(10,-60))
    c.cord('500,170 420,190 340,260 270,420 200,560','r',7,w=0,flat=True)
for i,f in enumerate((A,B,C)):mk(i,f)
d=ImageDraw.Draw(out);f=ImageFont.truetype('/home/user/sundertow/game/assets/fonts/Inter-SemiBold.otf',22)
for i,t in enumerate(('A: weight back, thumb in belt, tosses the key','B: boot up on the loot, arm on the knee','C: walks off with the line over her shoulder')):d.text((24+500*i,802),t,font=f,fill=INK)
out.convert('RGB').save('/home/user/sundertow/out/concepts/v3/work/skip_b_thumbs.png')

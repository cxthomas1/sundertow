"""Three black thumbnails for SKIP, direction C. python3 art/concepts/v3/skip_c_thumbs.py -> out/concepts/v3/work_skip_c/thumbs.png"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from skip_c_draw import *
from PIL import ImageFont
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '../../..'))
MT = dict(b=['#1d1230']*4, r=['#c9302a']*4, g=['#8a86a0']*4, f=['#7fb9ee']*4)
LU = [(-.04,30,30),(.15,37,36),(.45,32,31),(.8,24,23),(1,21,21)]; LL = [(0,21,20),(.15,20,22),(.38,18,26),(.65,14,19),(1,13,13)]
AU = [(-.08,20,20),(.12,27,24),(.5,23,21),(1,20,20)]; AL = [(0,20,20),(.25,21,20),(.7,18,18),(1,17,17)]
def fig(c, J, head, coat=(), hair=0, boot=0, shoe=0, hands=()):
    b = lambda p, **k: c.part(p, 'b', flat=True, w=0, **k)
    for q in coat: b(q)
    for a in 'nf': b(limb(J[a+'H'], J[a+'K'], LU)); b(limb(J[a+'K'], J[a+'A'], LL)); b(limb(J[a+'S'], J[a+'E'], AU)); b(limb(J[a+'E'], J[a+'W'], AL))
    n, f, h, g = J['nS'], J['fS'], J['nH'], J['fH']; m = lambda p, q, t: (p[0]+(q[0]-p[0])*t, p[1]+(q[1]-p[1])*t); w1, w2 = m(n, h, .62), m(f, g, .62)
    b([(n[0]-12, n[1]-18, None, False), (J['neck'][0]-26, J['neck'][1]-22, None, False), (J['neck'][0]+26, J['neck'][1]-24, None, False), (f[0]+12, f[1]-18, None, False), (f[0]-2, m(f, g, .3)[1], None, False), (w2[0]-6, w2[1], None, False), (g[0]+30, g[1]+20, None, False), (h[0]-32, h[1]+20, None, False), (w1[0]+8, w1[1], None, False), (n[0], m(n, h, .3)[1], None, False)])
    T = M.at(*head[:2], head[2], .49); hd = lambda p: b(p, T=T)
    hd('46,110 45,150 53,182 72,209 101,234 130,252 147,259 163,253 176,236 186,214 197,196 203,170 198,143 204,124 201,90 190,60 160,20 110,10 66,40'); b(limb(J['neck'], T([[96, 190]])[0], [(-.3,22,22),(.5,19,19),(1,19,19)]))
    if hair == 0: hd('206,96! 216,60 196,20 206,-10 170,-34 150,-62 112,-58 84,-84 46,-72 20,-90 -20,-70 -34,-36 -78,-34 -86,6 -122,26 -104,62 -124,92 -92,108 -84,140 -46,132 -20,160 16,140 40,170! 60,150 60,100! 120,70')
    if hair == 1: hd('206,90! 200,30 160,-12 100,-24 40,-6 14,40 14,100 30,150! 60,150! 70,90 140,60'); b(limb(T([[24, 30]])[0], T([[-150, 190]])[0], [(0,8,8),(.2,20,18),(.5,18,22),(.8,16,14),(1,2,2)]))
    if hair == 2: hd('210,104! 236,70 214,34 226,-6 180,-20 170,-60 120,-52 84,-86 40,-56 -6,-72 -20,-30 -60,-16 -44,30 -72,66 -40,92 -50,136 -10,140 -6,186 30,176 50,206! 62,150! 70,90 140,60')
    B = M.at(*J['fA'], boot, .47); sr = ang(J['fK'], J['fA']) - 90; S = M.at(*J['fA'], sr, .47)
    b('-46,10 -62,-120 -66,-260 -40,-320! 20,-360! 58,-250 48,-120 50,10', T=S); b('-40,-10! -120,-150! -200,-250! -150,-110! -250,-170! -150,-40! -210,-50! -90,60! 0,30!', T=S)
    b('-60,-20 -92,60 -150,70! -170,130! -110,150! -96,162! -10,162! 20,136 70,140! 90,160! 200,152! 262,110! 190,60 110,14 50,-30', T=B)
    s = J['nA']; b('-24,-60 -26,20 -34,62! 96,62! 98,42 66,22 28,-4 24,-60', T=M.at(*s, shoe, flip=1))
    for w, e, k in hands:
        a = ang(e, w); T2 = M.at(*w, a, .55); b('-14,-26 40,-40 84,-34 98,0 84,36 40,42 -14,26', T=T2)
        if k: b('50,-36 100,-44 150,-42 156,-30 110,-20 60,-10', T=T2)
ang = lambda p, q: math.degrees(math.atan2(q[1]-p[1], q[0]-p[0]))
def main():
    out = Image.new('RGBA', (1650, 860), hexc('#cfe7ea'))
    # A: already gone. Weight on the back leg, coat with one long tail pushed back, somebody's ship key round the finger
    c = Canvas(540, 780, .82, -40, 20, 2, mats=MT)
    J = dict(neck=(376,226), nS=(308,246), fS=(456,224), nH=(350,448), fH=(424,460), nK=(352,652), nA=(338,830), fK=(500,638), fA=(576,802), nE=(222,356), nW=(304,448), fE=(548,330), fW=(612,226))
    fig(c, J, (300,52,-7), coat=['300,410! 262,480 208,580 150,650 92,694! 170,706 206,750! 262,716 318,736! 350,600 360,440!'], hair=0, boot=-14, shoe=150, hands=[((304,448),(222,356),0),((612,226),(548,330),1)])
    c.cord('470,470 540,560 520,640 590,700', 'r', 7, w=0, flat=True); c.part([(676+62*math.cos(t*.4), 126+20*math.sin(t*.4)-t*0, None, False) for t in range(16)], 'g', flat=True, w=0, hole=[[(676+56*math.cos(t*.4), 126+15*math.sin(t*.4), None, False) for t in range(16)]]); c.part('726,120! 744,112! 760,170! 738,178!', 'b', flat=True, w=0)
    out.alpha_composite(c.rgba(w=0), (0, 30))
    # B: boot up on a broken piece of hull, coat over the shoulder, long braid
    c = Canvas(540, 780, .82, -40, 20, 2, mats=MT)
    J = dict(neck=(412,262), nS=(344,276), fS=(488,268), nH=(356,466), fH=(430,476), nK=(336,664), nA=(318,832), fK=(598,470), fA=(600,650), nE=(262,376), nW=(356,300), fE=(560,392), fW=(616,452))
    c.part('500,734! 760,730! 800,890! 470,890!', 'g', flat=True, w=0); fig(c, J, (344,96,4), coat=['330,250! 260,300 210,420 180,560 130,640! 220,620 300,600! 340,480!'], hair=1, boot=0, shoe=150, hands=[((616,452),(560,392),0),((356,300),(262,376),0)])
    out.alpha_composite(c.rgba(w=0), (550, 30))
    # C: hangs off a taut line, one boot braced, coat falls away
    c = Canvas(540, 780, .82, -40, 20, 2, mats=MT)
    J = dict(neck=(330,282), nS=(268,316), fS=(400,262), nH=(364,486), fH=(430,476), nK=(420,672), nA=(330,800), fK=(572,560), fA=(648,720), nE=(168,372), nW=(110,280), fE=(496,200), fW=(560,96))
    c.cord('720,-20 560,100 470,470 648,640', 'r', 7, w=0, flat=True); fig(c, J, (246,112,-16), coat=['300,440! 250,520 180,600 110,640 60,700! 150,700 190,760! 250,730 300,760! 370,600 380,480!'], hair=2, boot=-30, shoe=60, hands=[((560,96),(496,200),0),((110,280),(168,372),0)])
    out.alpha_composite(c.rgba(w=0), (1100, 30))
    d = ImageDraw.Draw(out); f = ImageFont.truetype(ROOT + '/game/assets/fonts/Inter-SemiBold.otf', 24)
    for i, t in enumerate(('A: already gone, key on the finger', 'B: boot up, coat over the shoulder', 'C: hangs off the line')): d.text((40 + 550*i, 826), t, font=f, fill=INK)
    out.convert('RGB').save(ROOT + '/out/concepts/v3/work_skip_c/thumbs.png')
main()

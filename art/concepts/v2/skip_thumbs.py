"""Three pose and design thumbnails for Skip in black. python3 art/concepts/v2/skip_thumbs.py -> out/concepts/v2/skip_thumbs.png"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from skip_draw import *
from PIL import ImageFont
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '../../..'))
MT = dict(b=['#1d1230']*4, lace=['#c9302a']*4, g=['#8a86a0']*4)
LEGU = [(-.04,26,30),(.12,33,34),(.35,31,30),(.62,24,23),(.88,18,18),(1,17,17)]
LEGL = [(0,17,17),(.12,17,19),(.32,16,24),(.55,13,20),(.85,10,12),(1,11,11)]
ARMU = [(-.06,17,17),(.1,21,19),(.4,18,16),(.8,14,14),(1,13,13)]
ARML = [(0,13,13),(.2,15,14),(.5,12,12),(.9,8,8),(1,8,8)]
def man(c, head, ha, neck, shL, shR, hipL, hipR, kL, aL, kR, aR, eL, wL, eR, wR, bootR=0, shoe=0, boot_on='R', hair=0):
    b = lambda pts, **k: c.part(pts, 'b', flat=True, w=0, **k)
    for h, kn, an in ((hipL, kL, aL), (hipR, kR, aR)): b(limb(h, kn, LEGU)); b(limb(kn, an, LEGL))
    for s_, e, wr in ((shL, eL, wL), (shR, eR, wR)): b(limb(s_, e, ARMU)); b(limb(e, wr, ARML))
    m = lambda p, q, t: (p[0]+(q[0]-p[0])*t, p[1]+(q[1]-p[1])*t)
    sm, hm = m(shL, shR, .5), m(hipL, hipR, .5); wa = m(sm, hm, .62)
    b([(shL[0]-14, shL[1]-8, None, False), (sm[0]-20, sm[1]-26, None, False), (sm[0]+20, sm[1]-26, None, False), (shR[0]+14, shR[1]-8, None, False), (shR[0]+4, m(shR, hipR, .5)[1], None, True), (wa[0]+38, wa[1]-10, None, True), (wa[0]+33, wa[1]+6, None, False), (hipR[0]+30, hipR[1]-6, None, False), (hipR[0]+22, hipR[1]+26, None, False), (hipL[0]-22, hipL[1]+26, None, False), (hipL[0]-30, hipL[1]-6, None, False), (wa[0]-33, wa[1]+6, None, False), (wa[0]-38, wa[1]-12, None, True), (shL[0]-4, m(shL, hipL, .5)[1], None, True)])
    b(limb(neck, head, [(0,20,20),(.6,15,15),(1,15,15)]))
    T = M.at(*head, ha, .49); hd = lambda p: b(p, T=T)
    hd('30,-110 86,-60 88,0 80,60 40,112 14,120 -20,100 -62,60 -84,0 -80,-70 -30,-112')
    if hair == 0: hd('-108,60! -96,20 -106,-60 -60,-130 30,-150 110,-140 170,-100 210,-104! 190,-66 150,-52 186,-46! 150,-22 112,-30 136,-8! 80,-30 40,-60 -20,-40 -50,10 -56,70! -80,50')
    if hair == 1: hd('-60,96! -84,60 -108,64! -96,0 -110,-70 -60,-140 40,-160 100,-120 104,-60 124,-10 116,40! 92,10 70,-40 20,-60 -30,-20 -50,40')
    if hair == 2: hd('70,-20! 40,-70 -30,-60 -60,0 -50,60 -90,70! -96,30 -150,40! -120,0 -190,-20! -140,-50 -200,-90! -130,-100 -80,-150 20,-150 80,-110 96,-50')
    for w, e in ((wL, eL), (wR, eR)): a = math.degrees(math.atan2(w[1]-e[1], w[0]-e[0])); b('-6,-10 14,-14 34,-12 46,-4 44,10 30,14 8,12 -6,9', T=M.at(*w, a))
    # the boot (local: ankle at 0,0, sole at y 74) and the flat shoe
    def boot(at, sa, fa):
        b('-36,-6 -38,-110! 34,-114! 32,-40 30,10 -30,10', T=M.at(*at, sa)); T = M.at(*at, fa); b('-40,-10 -44,44! -64,40! -66,62! -46,64! -46,76! 104,76! 112,58 104,30 60,14 34,-14', T=T)
    if boot_on == 'R': boot(aR, *bootR); b('-20,-6 -24,30! 74,30! 74,18 50,8 18,-8', T=M.at(*aL, shoe, flip=-1 if shoe is None else 1))
def main():
    W, H = 1500, 820; out = Image.new('RGBA', (W, H), hexc('#cfe7ea')); 
    # A: holds the boot on its lace like a dog that wants to run
    c = Canvas(500, 760, .82, -60, 10, 2, mats=MT)
    man(c, (392,112), 4, (398,205), (318,240), (470,216), (368,436), (442,448), (352,640), (344,842), (556,616), (628,784), (268,352), (268,462), (536,322), (632,352), bootR=(-24,-20))
    for p in ('664,366 690,540 720,740', '262,500 226,560 236,640 290,650 306,580 280,510', '262,500 250,560 262,622 296,620 296,560 272,505'): c.cord(p, 'lace', 7, w=0, flat=True)
    out.alpha_composite(c.rgba(w=0), (0, 40))
    # B: boot up on a block, arm on the knee
    c = Canvas(500, 760, .82, -60, 10, 2, mats=MT)
    man(c, (470,150), 8, (440,238), (356,262), (510,262), (368,456), (440,462), (350,660), (330,846), (610,500), (596,690), (286,376), (330,476), (596,370), (640,470), bootR=(4,0), hair=1)
    c.part('480,770! 760,770! 790,880! 460,880!', 'g', flat=True, w=0)
    for p in ('650,500 640,560 610,620', '640,500 690,580 720,640 700,700'): c.cord(p, 'lace', 7, w=0, flat=True)
    out.alpha_composite(c.rgba(w=0), (500, 40))
    # C: low slide in, boot first
    c = Canvas(500, 760, .82, -60, 10, 2, mats=MT)
    man(c, (330,240), -10, (356,326), (286,372), (430,336), (380,548), (446,560), (262,640), (250,842), (596,680), (706,790), (200,330), (150,230), (520,430), (610,390), bootR=(-52,-14), hair=2)
    for p in ('640,384 720,520 770,720',): c.cord(p, 'lace', 7, w=0, flat=True)
    out.alpha_composite(c.rgba(w=0), (1000, 40))
    d = ImageDraw.Draw(out); f = ImageFont.truetype(ROOT + '/game/assets/fonts/Inter-SemiBold.otf', 24)
    for i, t in enumerate(('A: keeps the boot on a short lead', 'B: boot up, arm on the knee', 'C: slides in, boot first')): d.text((40 + 500*i, 772), t, font=f, fill=INK)
    out.convert('RGB').save(ROOT + '/out/concepts/v2/skip_thumbs.png')
main()

"""Three black thumbnails for QUALM B, the comet. python3 art/concepts/v3/qualm_b_thumbs.py OUT.png"""
import sys, math
import numpy as np
from PIL import Image, ImageDraw
K = (29, 18, 48); S = 34
def cr(P, n=14):
    P = [np.array(p, float) for p in P]; P = [2*P[0]-P[1]] + P + [2*P[-1]-P[-2]]; o = []
    for a, b, c, d in zip(P, P[1:], P[2:], P[3:]):
        for t in np.linspace(0, 1, n, endpoint=False): o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return np.array(o + [P[-2]])
class T:
    def __init__(s, ox, oy, im): s.d = ImageDraw.Draw(im); s.o = (ox, oy)
    def xy(s, P): return [(s.o[0]+p[0]*S, s.o[1]-p[1]*S) for p in P]
    def rib(s, *P):
        c = cr(P); d = np.gradient(c[:, :2], axis=0); d /= np.linalg.norm(d, axis=1)[:, None]+1e-9; n = np.stack([-d[:, 1], d[:, 0]], 1)*np.maximum(c[:, 2:3], 0); s.d.polygon(s.xy(np.concatenate([c[:, :2]+n, (c[:, :2]-n)[::-1]])), fill=K)
    def pol(s, *P): s.d.polygon(s.xy(P), fill=K)
    def body(s, sh=(0, 0), lean=1.0, legs=True):
        x, y = sh; q = lambda a, b, w: (x+a*lean, y+b, w)
        s.rib(q(-1.45, 13.6, .3), q(-1.55, 13, .78), q(-1.7, 12.3, .62), q(-1.8, 11.9, .3)); s.rib(q(-1.2, 12.3, .42), q(-.8, 11.2, .55)); s.rib(q(-.75, 11.5, .9), q(-.5, 10.6, 1.75), q(-.2, 9.6, 1.35), q(.25, 8.4, .92), q(.5, 7.2, 1.4), q(.6, 6.4, 1.1))
        if legs: s.rib(q(.9, 6.9, .85), q(1.15, 4, .5), q(1.3, 2.6, .42), q(1.35, 1, .22), q(1.0, -.3, .02)); s.rib(q(.1, 6.9, .8), q(-.5, 4.4, .5), q(.1, 2.6, .4), q(.5, 1.6, .2), q(.35, .5, .02))
    def claw(s, x, y, a, k=1):
        for i, (b, l) in enumerate(((50, 1.0), (22, 1.45), (4, 1.55), (-14, 1.4), (-34, 1.1))):
            t = math.radians(a+b); u = t+.5; s.rib((x, y, .16*k), (x+math.cos(t)*l*.55*k, y+math.sin(t)*l*.55*k, .13*k), (x+math.cos(t)*l*.55*k+math.cos(u)*l*.5*k, y+math.sin(t)*l*.55*k+math.sin(u)*l*.5*k, .01))
        s.rib((x-.4*k*math.cos(math.radians(a)), y-.4*k*math.sin(math.radians(a)), .2*k), (x+.3*k*math.cos(math.radians(a)), y+.3*k*math.sin(math.radians(a)), .3*k))
    def moon(s, x, y, r, a=180):
        P = [(1.5, 0), (.5, .75), (-.35, .8), (-.95, .25), (-.7, -.55), (.1, -.62)]; c, d = math.cos(math.radians(a)), math.sin(math.radians(a)); s.pol(*[(x+r*(u*c-v*d), y+r*(u*d+v*c)) for u, v in P])
    def collar(s, x=0, y=0): s.pol((-.6+x, 12+y), (.1+x, 13.2+y), (.4+x, 12.1+y), (1.2+x, 12.8+y), (1.2+x, 11.6+y), (2.3+x, 11.6+y), (1.4+x, 10.2+y), (0+x, 10+y)); s.pol((-1.2+x, 11.4+y), (-3.4+x, 11.9+y), (-2.3+x, 10.9+y), (-2.6+x, 10.1+y), (-1+x, 10+y))
def one(t):   # the sickle: tail sweeps back and under, its point comes round to the opponent
    t.body(); t.collar(); t.rib((-1.7, 13.7, .25), (.4, 14.1, .7), (3.2, 13.4, 1.0), (5.4, 10.6, .95), (6.2, 7, 1.0), (5.4, 3.2, 1.25), (3, .4, 1.2), (-.8, -1.1, .8), (-4.2, -1.0, .35), (-6.4, .1, 0)); t.rib((1.2, 7.6, .5), (3, 5.4, 1.2), (3.6, 2.6, 1.3), (2, 0, .8), (-1.6, -.8, 0)); t.rib((3, 13.6, .3), (5.6, 13.1, .3), (7.4, 11.2, 0))
    t.rib((-1.6, 10.9, .55), (-3.2, 9.0, .42), (-4.6, 9.9, .25)); t.claw(-4.9, 10.1, 160); t.rib((.9, 10.9, .6), (2.4, 8.8, .42), (3.0, 7.2, .25)); t.claw(3.0, 6.9, 235, .9)
    for m in ((-5.6, 13.4, 1.15), (-6.3, 6.2, .8), (7.3, 5.8, .7), (-3.4, 14.9, .5), (-4.4, 3.6, .45), (6.6, 14.4, .9)): t.moon(*m)
def two(t):   # the scythe over the head: tail rises behind her and hooks down
    t.body((0, -1)); t.collar(0, -1); t.rib((.6, 7, .8), (2.6, 3.6, 1.0), (5.4, 3.0, 1.1), (7.2, 6.6, 1.2), (6.6, 11.4, 1.2), (3.2, 15, 1.1), (-1.2, 15.9, .7), (-4.6, 14.4, .3), (-6.2, 12.2, 0)); t.rib((-1.5, 12.7, .3), (1.4, 13, .7), (4, 12.4, .5), (6, 10, 0)); t.rib((1, 6.5, .5), (3.6, 2, .7), (6.6, 1.2, 0))
    t.rib((-1.6, 9.9, .55), (-3.2, 8.0, .42), (-4.6, 8.9, .25)); t.claw(-4.9, 9.1, 160); t.rib((.9, 9.9, .6), (2.4, 7.8, .42), (3.0, 6.2, .25)); t.claw(3.0, 5.9, 235, .9)
    for m in ((-6.3, 5.4, .9), (-3.6, 3.0, .6), (-6.6, 9.6, .5), (8.6, 12, .7)): t.moon(*m)
def three(t):   # the falling comet: one diagonal, tail up and away to the right
    t.body((-2, -2), 1.6, False); t.collar(-2.4, -2); t.rib((-4.2, 11.6, .2), (-2, 12.6, .7), (1, 13.4, .8), (4.6, 15, .4), (7.4, 17, 0)); t.rib((-1.4, 6, 1.3), (.6, 4, 1.5), (3.8, 4.2, 1.5), (6.4, 7, 1.2), (7.8, 11, .6), (8, 14.6, 0)); t.rib((-1.6, 5, 1), (1, 2, 1), (4.6, 1.8, .7), (8, 3.6, 0))
    t.rib((-4, 9.2, .55), (-5, 7.2, .42), (-6.4, 7.7, .25)); t.claw(-6.7, 7.8, 165); t.rib((-1.7, 8.9, .6), (.2, 7.6, .42), (1.4, 8.8, .25)); t.claw(1.6, 9.1, 60, .9)
    for m in ((-6.6, 11.8, 1.0), (-6.6, 3.4, .8), (-3, 1.4, .5), (3, 9.5, .6)): t.moon(*m)
im = Image.new('RGB', (1800, 800), (207, 231, 234))
for i, f in enumerate((one, two, three)): f(T(300+600*i, 660, im))
im2 = im.copy(); d = ImageDraw.Draw(im2)
for i in range(3): s = im.crop((600*i, 0, 600*i+600, 800)); s = s.resize((60, 80), Image.LANCZOS); im2.paste(s, (600*i+8, 8))
im2.save(sys.argv[1])

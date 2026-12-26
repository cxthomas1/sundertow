"""SKIP, direction C, "your own": the star thief. Everything is drawn by code (engine: skip_c_draw.py, our own, from the second round).
python3 art/concepts/v3/skip_c.py            -> out/concepts/v3/skip_c.png and skip_c_figure.png
python3 art/concepts/v3/skip_c.py test head  -> one piece, large, for looking (out/concepts/v3/work_skip_c/)
Units: figure in drawing units, about 850 from sole to crown, ground at y = 900. Head, hands and boot have their own larger local units.
Design: a captain's coat that was never hers. The right tail is long, the left half she cut off so that the boot has room. Inside the coat: the star chart. On the finger: the key of the ship."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from skip_c_draw import *
from PIL import ImageFont
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '../../..')); OUT = ROOT + '/out/concepts/v3'; WORK = OUT + '/work_skip_c'
# material: highlight, lit, shade, deep, (rim)
MATS = {
 'ink': ['#1b1026']*4,
 'skin': ['#e3a374', '#b8724a', '#874934', '#5a2c2e', '#c79aa6'],
 'lip': ['#e39a80', '#99483e', '#743136', '#4c1f28'],
 'hair': ['#8b87d2', '#3d3566', '#282049', '#1a1434', '#7f9ede'],
 'bleach': ['#ffffff', '#c4e6ff', '#7fb0e6', '#4a72b8', '#e6f6ff'],
 'coat': ['#ffeba6', '#fbb92b', '#d07c1f', '#8b4521', '#ffe0a0'],
 'cream': ['#ffffff', '#f6ecdc', '#c6b3c2', '#8f7da0', '#e6f4fb'],
 'line': ['#4a5cae', '#2b3470', '#1d2150', '#141537', '#6f9be0'],
 'trou': ['#9a93b8', '#575072', '#3a3356', '#251d3c', '#86a0d2'],
 'dark': ['#8579a6', '#43395c', '#2d2444', '#1e1633', '#7f8fc0'],
 'graph': ['#b3b4d2', '#524f70', '#34304e', '#201b36', '#8fb0d6'],
 'leath': ['#d99a68', '#87502f', '#5c3129', '#3b1e26', '#b39ab4'],
 'leath2': ['#f0c08c', '#ad6f3e', '#7a4630', '#4c2829', '#c9b0b8'],
 'pearl': ['#ffffff', '#f1eef4', '#b3b1d3', '#7371a3', '#d9f4ff'],
 'glass': ['#ffffff', '#a9dcec', '#5f9fc4', '#33618f', '#e0f8ff'],
 'steel': ['#ffffff', '#c3c8de', '#8286aa', '#4c4a70', '#cfeaf7'],
 'red': ['#ff9f7c', '#e83b2d', '#a5162f', '#6d0e2f', '#ff9fa0'],
 'eye': ['#ffffff', '#fbf4ea', '#c4aebb', '#8d7687'],
 'iris': ['#fff0a0', '#e9a524', '#a05a18', '#4a210f'],
 'fire': ['#ffffff', '#b4e2ff', '#1c8dff', '#1463c9'],
 'glow': ['#ffffff', '#59c1ff', '#1c8dff', '#1463c9'],
 'line_s': ['#5a2a2b']*4, 'line_h': ['#150e29']*4, 'line_y': ['#8a4318']*4, 'line_c': ['#7d6a8c']*4, 'line_b': ['#10123a']*4, 'line_t': ['#1f1735']*4, 'line_p': ['#66639a']*4, 'line_l': ['#3b1e26']*4,
 'map': ['#9fc6ff']*4, 'stubble': ['#5a4a7e', '#4b3a62', '#3a2b4e', '#2a1f3e'],
}
C = dict(t1=.47, t2=-.02, th=2)
def disc(x, y, a, b=None, n=20, rot=0): b = b or a; c, s_ = math.cos(math.radians(rot)), math.sin(math.radians(rot)); return [(x + a*math.cos(t*2*math.pi/n)*c - b*math.sin(t*2*math.pi/n)*s_, y + a*math.cos(t*2*math.pi/n)*s_ + b*math.sin(t*2*math.pi/n)*c, None, False) for t in range(n)]
ang = lambda p, q: math.degrees(math.atan2(q[1]-p[1], q[0]-p[0]))
def sub(q, a, b, dx=0, dy=0, k=1.0):
    """Part of a spine, moved sideways, with its own width: for highlights and shadow bands that follow a form."""
    n = len(q); r = q[int(n*a):max(int(n*a)+3, int(n*b))].copy(); m = len(r); r[:, 0] += dx*r[:, 2]; r[:, 1] += dy*r[:, 2]; r[:, 2] *= k*np.sin(np.linspace(.12, 1, m)*math.pi*.97)**.7; return r

# ------------------------------------------------------------------ head. Local: crown y 0, chin y 260, three-quarter view to the right. World scale .49
def lock(c, T, spine, mat='hair', cast=(2, 6), lines=2, th=.95, fold=0, shape=None):
    """A clump of loose waves: S-shaped band that runs out into a flicked tip. Light by the engine, so that the whole head catches it as one mass."""
    q = curve(spine, n=16); n = len(q); f = c.part(stroke(q), mat, r=q[:, 2].max()*.62, T=T, w=2.3, cast=cast, t1=.56, t2=.20, th=th, soft=2.6)
    for i in range(lines):
        o = (-.24, .20, -.04)[i]; a, b = ((.10, .80), (.22, .97), (.0, .5))[i]; r = q[int(n*a):int(n*b)].copy(); d = np.gradient(r[:, :2], axis=0); l = np.hypot(d[:, 0], d[:, 1]) + 1e-9; r[:, 0] += -d[:, 1]/l*r[:, 2]*o; r[:, 1] += d[:, 0]/l*r[:, 2]*o; r[:, 2] = 1; c.ink(r, 1.6, mat='line_h', T=T, clip=f, taper=(.1, 0), cover=False)
    return f
def head_back(c, T, blow=0):
    # neck side of the skull, cropped short
    c.part('70,40! 24,56 0,100 2,146 14,180 30,206! 60,214 90,190! 110,80!', 'stubble', T=T, r=26, soft=3, w=2.5, t1=.40, t2=-.1, th=2)
    for i, p in enumerate(TAIL): lock(c, T @ M.at(-14, 38, blow*(.8 + .1*i)) @ M.at(14, -38), p)
TAIL = ('-14,36,30 -48,-8,46 -100,-6,50 -146,34,42 -176,86,26 -208,108,11 -228,96,2', '-14,40,30 -58,22,56 -108,44,60 -138,100,48 -148,152,30 -176,186,12 -196,180,2', '-14,44,28 -48,56,48 -84,98,52 -96,150,38 -86,194,22 -104,226,9 -120,224,2', '-6,50,18 -28,84,32 -46,130,30 -40,172,18 -20,192,8 -8,184,2')
WAVE = ('200,46,30 194,-16,50 144,-58,56 80,-64,54 22,-38,44 -20,26,24', '184,54,26 162,-6,50 106,-34,56 46,-26,48 4,4,38 -18,36,20', '160,56,18 122,14,46 70,2,52 26,18,40 -14,42,20', '148,62,10 110,42,30 66,38,38 26,44,28 -12,48,16')
QUIFF = ('176,46,26 210,14,40 224,-24,40 204,-58,27 176,-70,12 158,-60,2', '150,52,18 194,52,34 226,78,31 236,112,21 224,138,10 209,138,2')
def tie(c, T):
    """The knot: a piece of the red line, wound three times."""
    for i in range(3): c.cord(f'{-34+i*11},{8-i*2} {-22+i*11},{34-i*2} {-26+i*11},{66-i*3}', 'red', 11, w=2.0, T=T, cast=(1, 3), t1=.5)
    c.cord('-24,60 -34,84 -28,108 -42,128', 'red', 7, w=2, T=T, cast=(1, 3)); c.cord('-14,60 -12,86 -20,104', 'red', 7, w=2, T=T, cast=(1, 3))
def el(x, y, a, b): return [(x + a*math.cos(t*math.pi/8), y + b*math.sin(t*math.pi/8), None, False) for t in range(16)]
def face(c, T, mood='smirk'):
    f = c.part('48,108 46,150 51,186 66,214 94,238 124,255 145,261 160,255 174,239 184,220 190,204 199,184 203,166 198,148 203,128 202,98 190,60 160,30 110,20 66,50', 'skin', flat=True, w=3, T=T, cast=(3, 10))
    S = lambda p, t=2: c.shade(p, t, clip=f, T=T); F = lambda p, m, t=1, k=None: c.fill(p, m, t, clip=k, T=T); L = lambda p, w=1.8, m='line_s', **k: c.ink(p, w, mat=m, T=T, **k)
    # planes: far side of the face, temple and jaw, hair shadow, sockets
    S('208,150 196,170 189,186 183,206 176,222 172,236 158,250 152,266 200,262 214,220 216,160'); S('40,160! 58,196 80,214 104,234 132,250 146,266! 80,262 40,220')
    S('58,104! 66,150 84,176 92,206 84,214! 60,196 40,160 40,100!'); S('60,40! 84,84 118,70 150,78 180,74 208,100! 212,40 120,0!'); S('60,40! 84,72 118,58 150,64 180,62 208,84! 212,40 120,0!', 3)
    S('138,120 149,132 143,152 132,146 126,132'); S('156,130 163,136 160,150 151,146')
    # eyes: heavy lids, she looks back at us out of the corner
    for e, (ix, iy, rx, ry), up, crease in (('88,148! 97,136 114,131 130,136 141,150! 128,158 110,159 97,155', (110, 145, 13, 14), '143,152,.5 130,137,1.4 114,131,2.2 97,136,2.3 86,147,1.8 74,146,.3', '135,130,.6 114,121,1.1 92,128,.7'),
                                            ('162,152! 167,143 178,138 189,141 195,148! 189,157 178,160 168,158', (174, 146, 10, 13.5), '160,154,.6 167,142.5,1.6 178,137.5,2.2 189,140.5,2.0 201,146,.4', '165,137,.7 178,131.5,1.1 192,134,.7')):
        g = c.part(e, 'eye', flat=True, w=0, T=T); F(el(ix, iy, rx+1.8, ry+1.8), 'ink', 1, g); F(el(ix, iy, rx, ry), 'iris', 1, g); k = c._mask_full(el(ix, iy, rx, ry), T) & g
        F([(ix-rx, iy-ry, None, True), (ix+rx, iy-ry, None, True), (ix+rx, iy-1, None, False), (ix, iy-4, None, False), (ix-rx, iy-1, None, False)], 'iris', 2, k); F(el(ix+rx*.1, iy+ry*.55, rx*.6, ry*.28), 'iris', 0, k)
        F(el(ix, iy+.5, rx*.44, ry*.46), 'ink', 1, g); F(el(ix-rx*.36, iy-ry*.30, rx*.30, ry*.26), 'eye', 0, g)
        q = P(e); c.shade([(a[0], a[1], None, a[3]) for a in q[:5]] + [(a[0], a[1]+5, None, False) for a in q[1:4]][::-1], 2, clip=g, T=T); L(up, 3.2, 'ink', taper=None); L(crease, 1.7)
    L('80,150 73,150', 2.0, 'ink'); L('84,153 78,155', 1.6, 'ink'); L('94,159 108,166 124,164', 1.7); L('170,162 180,164 189,160', 1.5); S('92,160! 108,165 128,162! 122,170 104,171')
    # brows: one goes up, one stays down. A notch in the high one
    F('143,120! 135,103 118,92 96,90 78,98 62,114! 80,107 98,103 116,106 131,116 139,128!', 'hair', 3); F('91,84! 95,84! 91,108! 87,108!', 'skin', 1); F('157,140! 157,130 170,124 188,124 203,130 207,137! 194,134 180,134 168,137 160,145!', 'hair', 3)
    L('104,80 122,81 138,90', 1.5); L('150,118 154,128', 1.6)
    # nose
    S('164,140 167,156 181,180 187,190 180,199 168,197 173,187 165,170 158,152'); S('146,196 156,203 170,203 184,196 178,207 160,210 148,205'); F('168,172 175,182 173,187 166,184', 'skin', 0)
    L('176,162,.5 185,181,1 188.5,189,1.2 183,197,1 174,200,.5', 2.0, 'ink'); L('150,186,.5 144.5,194,1.1 149,202,1.2 158,202,.6', 2.0, 'ink')
    if mood == 'smirk':          # half a grin: the near corner climbs, teeth on that side only
        F('121,203! 140,203 156,206 166,210 175,208 190,213! 176,216 158,215 140,212 127,208!', 'lip', 2); F('124,205! 141,211 158,214 174,215 187,213! 176,221 158,226 141,223 130,215', 'ink', 1); g = c._mask_full(P('124,205! 141,211 158,214 174,215 187,213! 176,221 158,226 141,223 130,215'), T)
        F('127,207! 141,212 158,215.5 172,216.5! 168,220 156,222.5 142,219.5 132,213', 'eye', 0, g); L('145,212 145,219', .9, 'line_c', taper=None, clip=g); L('155,214 155,222', .9, 'line_c', taper=None, clip=g); L('165,215 164,222', .8, 'line_c', taper=None, clip=g)
        F('137,221 157,227 176,221 188,214! 183,227 168,235 151,232 140,226', 'lip', 1); F('154,229 165,230 173,227 165,233', 'lip', 0); L('118,199,.9 125,206,1.5 141,211.5,1 158,214.5,1 174,215.5,.9 189,212.5,1 193,210,.5', 2.3, 'ink', taper=None)
        L('121,188,.4 112,199,1 115,214,.5', 2.0); L('108,180,.3 116,186,.7', 1.6); S('150,238 166,242 178,235 166,247'); F('80,172! 98,168 116,174 110,184 92,186', 'skin', 0)
    else:                        # full grin for the moves
        F('119,200! 140,203 158,204 167,207 176,204 193,205! 190,226 176,243 160,248 143,241 130,224', 'lip', 2); m = '122,203! 142,209 160,210 176,208 191,205! 187,222 174,234 158,236 140,227'; F(m, 'ink', 1); g = c._mask_full(P(m), T); F('124,205! 142,210 160,211 176,209 189,207! 185,216 171,221 154,221 138,217', 'eye', 0, g); F('148,231 162,227 176,228 168,236 156,237', 'red', 3, g)
        F('144,236 160,240 176,234 172,244 158,246', 'lip', 1); L('116,196,1 123,203,1.5 142,209,1 160,210,1 176,208,1 192,204,1 196,200,.5', 2.3, 'ink', taper=None); L('117,186,.4 109,198,1 112,214,.5', 2.0); F('78,170! 96,166 114,172 108,182 90,184', 'skin', 0)
def ear(c, T):
    # cropped side over the ear, hard edge
    g = c.part('58,132 42,124 28,134 28,156 36,178 48,186 58,172', 'skin', flat=True, w=2.4, T=T); c.shade('54,140 42,138 38,152 46,172 54,168 50,156', 2, clip=g, T=T); c.ink('54,138 41,135 35,146 41,164', 1.7, mat='line_s', T=T)
    for x, y in ((31, 134), (27, 146), (29, 158)): c.part(disc(x, y, 5.5, 4.5), 'steel', r=2, w=1.6, T=T, hole=[disc(x, y, 2.2, 1.8)])
    c.part('40,186! 48,186! 52,214! 45,222! 38,214!', 'steel', r=3, w=1.8, T=T)
def side(c, T):
    f = c.part('100,44! 70,56 58,84 60,112 66,134! 58,134 42,124 28,134 24,150! 6,140 0,100 20,56 60,30!', 'stubble', flat=True, w=0, T=T); c.shade('30,70! 10,100 8,150 40,160! 60,120 50,90', 2, clip=f, T=T); c.ink('96,48 72,58 59,84 61,112 67,136', 1.7, mat='line_h', T=T)
    for i in range(7): c.ink(f'{26+i*9},{112-i*7} {20+i*9},{126-i*7}', 1.3, mat='line_h', T=T, clip=f)
def head(c, T, mood='smirk'):
    face(c, T, mood); side(c, T); ear(c, T)
    c.part('150,60! 176,54 206,96! 212,60 200,20 150,10 90,20 80,60!', 'hair', flat=True, w=0, T=T, dk=['0,-40! 260,-40! 260,160! 0,160!'])
    for p in WAVE: lock(c, T, p)
    tie(c, T)
    for p in QUIFF: lock(c, T, p, cast=(-2, 7))
    lock(c, T, '122,40,8 148,34,18 176,52,20 188,80,16 202,100,9 216,96,2', 'bleach', cast=(-3, 6))

# ------------------------------------------------------------------ the left boot. Local: ankle 0,0, sole y 160, toe to the right. World scale .47
# Pearl hull plates over a graphite liner, a channel of plasma between them, the star shard in the heel above the rocket, three vanes that open when it burns.
def gl(c, T, line, w=5, clip=None):
    """A line of light set into the hull: dark groove, blue, white core."""
    c.ink(line, w+3.4, mat='line_p', T=T, clip=clip, taper=None); c.ink(line, w, mat='glow', tone=2, T=T, clip=clip, taper=None); c.ink(line, w*.62, mat='glow', tone=1, T=T, clip=clip, taper=None); c.ink(line, w*.26, mat='glow', tone=0, T=T, clip=clip, taper=None)
def vane(c, T, p, edge, sh, hi):
    f = c.part(p, 'pearl', flat=True, T=T, w=2.4, sh=[sh], hi=[hi]); c.ink(edge, 9, mat='glow', tone=2, T=T, clip=f, taper=None); c.ink(edge, 5, mat='glow', tone=1, T=T, clip=f, taper=None); c.ink(edge, 2, mat='glow', tone=0, T=T, clip=f, taper=None); return f
def vanes(c, T, open_=0.0):
    """Three blades behind the calf. open_ turns them apart around the shard."""
    for a, p, e, s_, h in ((14, '-34,-70! -66,-150 -96,-214 -116,-276! -132,-206 -120,-130 -74,-40!', '-36,-66 -68,-148 -97,-212 -116,-276', '-116,-276! -132,-206 -120,-130 -74,-40! -60,-60! -100,-140!', '-62,-120! -80,-160! -84,-150! -70,-112!'),
                           (0, '-44,-50! -100,-112 -156,-158 -204,-204! -202,-138 -166,-74 -78,-14!', '-46,-48 -102,-110 -158,-156 -204,-204', '-204,-204! -202,-138 -166,-74 -78,-14! -66,-34! -150,-104!', '-88,-84! -118,-114! -120,-104! -94,-74!'),
                           (-12, '-50,-30! -110,-62 -164,-82 -214,-104! -190,-46 -144,-6 -70,10!', '-52,-28 -112,-60 -166,-80 -214,-104', '-214,-104! -190,-46 -144,-6 -70,10! -64,-10! -140,-40!', '-92,-44! -124,-60! -122,-50! -94,-34!')):
        vane(c, T @ M.at(-20, 0) @ M.at(0, 0, a*open_) @ M.at(20, 0), p, e, s_, h)
def shaft(c, T, open_=0.0):
    vanes(c, T, open_)
    f = c.part('-54,30! -62,-60 -70,-150 -80,-262! -20,-276 40,-272 70,-262! 64,-150 56,-70 60,20! 20,40 -30,40', 'graph', r=22, T=T, w=2.6, cast=(3, 6), t1=.5, t2=.1)
    for y in (-40, -22, -4, 14): c.ink(f'-60,{y} -10,{y+8} 60,{y}', 2, T=T, clip=f, taper=None)
    # padded cuff that folds over the plates
    c.part('-88,-246! -92,-268 -86,-288! -20,-300 40,-298 78,-286! 80,-266 74,-248! 20,-262 -40,-260', 'dark', r=12, T=T, w=2.4, cast=(0, 6), t1=.45)
    # calf shell
    f = c.part('-40,-56! -78,-92 -98,-160 -102,-236! -92,-262! -60,-252! -30,-262! -18,-200 -14,-130 -18,-74!', 'pearl', r=20, T=T, w=2.6, cast=(3, 5), th=2, t1=.42, t2=-.1, sh=['-40,-56! -78,-92 -98,-160 -102,-236! -88,-240! -82,-170 -62,-110 -30,-76!'], hi=['-58,-240! -44,-244! -34,-180 -34,-130! -42,-134! -46,-190!'])
    c.ink('-94,-206 -60,-196 -20,-204', 1.7, mat='line_p', T=T, clip=f, taper=None); c.ink('-52,-196 -48,-140 -36,-92', 1.5, mat='line_p', T=T, clip=f)
    gl(c, T, '-76,-222 -56,-216 -38,-222', 4, f)
    # shin blade: one long plate with a point under the knee
    f = c.part('22,-24! 4,-90 0,-180 6,-262 22,-318 38,-356! 58,-316 76,-250 80,-170 70,-90 58,-20! 40,-32!', 'pearl', r=18, T=T, w=2.6, cast=(-3, 5), th=2, t1=.42, t2=-.1, sh=['38,-356! 58,-316 76,-250 80,-170 70,-90 58,-20! 46,-30! 56,-110 62,-190 56,-270!'], dk=['80,-190! 82,-130 60,-10! 56,-26! 66,-100!'], hi=['12,-250! 26,-300! 30,-296! 20,-240 18,-170! 11,-172!', '12,-160! 18,-158! 22,-110! 16,-112!'])
    gl(c, T, '37,-322 40,-250 40,-160 38,-84 40,-50', 5, f); c.ink('38,-350 37,-330', 1.6, mat='line_p', T=T, clip=f, taper=None)
    c.part('37,-276! 50,-250! 40,-216! 28,-248!', 'glow', flat=True, T=T, w=1.8, hi=['37,-268! 42,-250! 38,-232! 33,-248!'], sh=['40,-216! 50,-250! 43,-248!']); c.ink('4,-128 24,-118 36,-122', 1.6, mat='line_p', T=T, clip=f, taper=None); c.ink('44,-122 60,-120 74,-130', 1.6, mat='line_p', T=T, clip=f, taper=None)
def crystal(c, T, x, y, k=1.0, socket=True):
    """The star shard: the one light on her that is not hers."""
    S = T @ M.at(x, y, 8, k)
    if socket: c.part(disc(0, 0, 50, 54), 'graph', r=9, w=2.6, T=S, cast=(3, 5), t1=.5); c.part(disc(0, 0, 41, 45), 'pearl', r=6, w=1.8, T=S, t1=.5); c.part(disc(0, 0, 32, 36), 'ink', flat=True, w=1.2, T=S)
    f = c.part('2,-40! 24,-16! 21,17! 0,42! -23,18! -24,-15!', 'glow', flat=True, w=1.8, T=S); F = lambda p, t: c.fill(p, 'glow', t, clip=f, T=S)
    F('2,-40! 24,-16! 21,17! 0,42! 8,14! 10,-12!', 2); F('0,42! -23,18! -10,14! 8,14!', 2); F('21,17! 0,42! 8,14!', 3); F('-24,-15! 2,-40! -8,-12!', 0); F('-9,-14! 9,-13! 8,14! -10,14!', 0); F('-24,-15! -8,-12! -10,14! -23,18!', 1)
    for l in ('2,-40 -9,-14', '2,-40 9,-13', '-9,-14 9,-13', '-10,14 8,14', '0,42 8,14', '0,42 -10,14', '-9,-14 -10,14', '9,-13 8,14', '24,-16 9,-13', '-24,-15 -9,-14', '-23,18 -10,14', '21,17 8,14'): c.ink(l, .9, mat='fire', tone=2, T=S, taper=None)
def foot(c, T, fire=True):
    # rocket: graphite bell, pearl cowl
    c.part('-86,30! -122,26 -158,12! -172,50 -172,96 -158,132! -122,120 -86,112!', 'graph', r=20, T=T, w=2.6, t1=.46, th=.95); c.ink('-132,22 -142,70 -132,124', 2, taper=None, T=T)
    c.part(disc(-165, 72, 12, 56, rot=0), 'fire' if fire else 'graph', flat=True, T=T, w=2.2, dk=[] if fire else [disc(-165, 72, 12, 56)])
    if fire: c.fill(disc(-164, 74, 6.5, 40), 'fire', 0, T=T)
    # chassis with the arch
    f = c.part('-66,-44 -92,10 -98,96! -86,114 -20,118! 14,104 50,112 84,126! 200,124! 238,104 206,70 158,40 108,12 74,-20 56,-52 0,-64', 'graph', r=20, T=T, w=2.6, cast=(2, 4), t1=.5)
    # sole: heel block and forefoot, light in the gap
    c.part('-104,104! -14,110! -4,162! -104,162! -112,136!', 'graph', r=8, T=T, w=2.6, t1=.5, sh=['-112,138! -4,138! -4,164! -106,164!']); c.part('54,116! 130,126 214,110 244,94! 252,112 232,138 198,162! 86,162! 62,146!', 'graph', r=8, T=T, w=2.6, t1=.5, sh=['58,142! 140,146 230,122! 232,140 196,164! 80,164!'])
    gl(c, T, '-100,122 -12,126', 5); gl(c, T, '68,130 130,138 204,124 236,108', 5)
    # heel cup
    h = c.part('-62,-30! -92,12 -104,66 -106,110! -60,116 -14,112! -18,70 -26,30 -36,-10!', 'pearl', r=16, T=T, w=2.6, cast=(2, 3), th=2, t1=.42, t2=-.1, sh=['-34,-6! -24,40 -14,112! -46,116! -42,60 -46,10!'], hi=['-74,14! -66,2! -72,36 -80,76! -88,76! -86,44!'])
    # plates over the instep, each under the next one up
    P3 = dict(r=14, T=T, w=2.6, th=2, t1=.42, t2=-.1)
    f = c.part('150,40! 190,58 226,82 250,100! 240,118 200,128 142,124! 160,96 160,66', 'pearl', cast=(-1, 3), sh=['142,126! 200,130 244,116! 252,100! 214,106 164,104!'], hi=['168,56! 196,70 216,86 196,80! 176,72!'], **P3)
    gl(c, T, '176,112 206,112 236,104', 3.5, f)
    f = c.part('112,14! 144,30 172,48! 176,80 160,128! 120,124 92,116! 118,84 124,50', 'pearl', cast=(2, 4), sh=['92,118! 122,96 134,60 132,24! 176,48! 176,90 160,130!'][:0] + ['88,116! 124,110 164,112! 160,130! 100,130!', '160,44! 176,50! 178,84 162,120! 156,110 166,80!'], hi=['124,28! 146,40! 154,56! 136,46!'], **P3)
    f = c.part('70,-20! 98,0 128,18! 132,56 108,110! 70,102 40,102! 70,66 80,24', 'pearl', cast=(2, 4), sh=['36,102! 76,90 112,98! 108,112! 50,112!', '118,12! 130,20! 134,58 112,104! 106,92 122,54!'], hi=['82,-4! 104,12! 110,30! 92,16!'], **P3)
    f = c.part('16,-40! 44,-44 66,-30 88,-2! 86,40 56,98! 26,88 -4,96! -14,50 -8,0', 'pearl', cast=(2, 4), sh=['-6,96! 24,76 58,84! 56,100! 20,100!', '74,-20! 90,-2! 88,44 60,92! 56,80 78,40!'], hi=['20,-26! 44,-32! 58,-20! 36,-16 22,-6!'], **P3)
    gl(c, T, '58,-16 62,20 44,66', 4, f); crystal(c, T, -26, 2, .98)
def tongues(c, T, spines, layers=((1.22, 3), (1.0, 2), (.60, 1), (.26, 0))):
    """Drawn fire: bent tapering tongues, flat layers inside each other, no blur."""
    Q = [curve(p, n=14) for p in spines]
    for k, tone in layers:
        for q in Q:
            r = q.copy(); n = len(r); r[:, 2] *= k; m = max(4, int(n*(1.0 if k >= 1 else .55 + .45*k))); r = r[:m].copy(); r[:, 2] *= np.clip((1 - np.linspace(0, 1, m))*4, 0, 1)**.8 if k < 1 else 1; c.fill(stroke(r), 'fire', tone, T=T)
def jet(c, T, k=1.0):
    """The jet out of the heel; k = length. Origin at the mouth of the bell, runs to the left."""
    q = lambda p: ' '.join(','.join((f'{float(v)*(k if i == 0 else 1):.0f}') for i, v in enumerate(t.split(','))) for t in p.split())
    core = q('30,0,84 -60,0,108 -170,6,92 -280,-18,48 -360,4,22 -450,-20,0'); a = [q('-40,-24,50 -110,-60,60 -180,-58,40 -246,-108,16 -262,-150,0'), q('-30,22,54 -130,62,60 -230,54,40 -310,82,16 -372,72,0'), core]
    tongues(c, T, a, ((1.22, 3), (1.0, 2))); tongues(c, T, [q('-40,-22,40 -110,-54,46 -176,-54,26 -226,-90,0'), q('-40,24,48 -130,58,42 -220,54,22 -268,68,0'), core], ((.62, 1),)); tongues(c, T, [core], ((.27, 0),))
def ghost(c, T):
    """The low aura: it comes from the shard and licks back over the vanes."""
    tongues(c, T, ['-60,40,110 -150,-20,100 -220,-104,62 -300,-150,24 -336,-214,0', '-50,-10,120 -130,-140,104 -164,-250,64 -238,-324,22 -244,-392,0', '-20,-60,100 -70,-200,84 -92,-316,50 -146,-392,16 -136,-446,0', '-80,60,90 -190,46,74 -280,-8,40 -346,-22,14 -390,-64,0'], ((1.16, 2), (.62, 1)))
# ------------------------------------------------------------------ body. Rest pose = the hero picture: already gone. Weight on the back leg, thumb in the belt, the key on the finger
J0 = dict(neck=(416, 226), nS=(346, 246), fS=(498, 226), nH=(386, 448), fH=(466, 462), nK=(390, 654), nA=(384, 822), fK=(545, 642), fA=(622, 826), nE=(258, 352), nW=(342, 446), fE=(590, 332), fW=(654, 226))
HEAD = M.at(*J0['neck'], -7) @ M.at(-J0['neck'][0], -J0['neck'][1]) @ M.at(336, 45, 0, .505)
BK, HK = .435, .56          # scale of the boot and of the hands
def stitch(c, line, mat='line_y', n=8, clip=None, T=None, w=1.4, gap=.45):
    """A seam in short stitches."""
    q = curve(line, n=24); L_ = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(q[:, :2], axis=0).T))]); t = np.linspace(0, L_[-1], n+1)
    for i in range(n):
        a, b = t[i], t[i] + (t[1]-t[0])*(1-gap); c.ink([(np.interp(v, L_, q[:, 0]), np.interp(v, L_, q[:, 1]), None, False) for v in (a, (a+b)/2, b)], w, mat=mat, taper=None, clip=clip, T=T)
def tail_back(c):
    """The long right tail seen from inside: the star chart she steers by."""
    f = c.part('340,430! 420,436! 432,520 424,610 402,690 366,752! 324,734 284,752 250,796! 240,744 262,650 292,560 322,480!', 'line', r=26, soft=3, t1=.40, t2=-.1, th=2, folds=[('356,470,.4 334,600 300,740,1', 14, -8), ('396,470,.4 392,600 372,730,1', 14, -8)])
    K = dict(mat='map', clip=f, taper=None)
    c.ink(disc(352, 640, 74, 34, 26, -24) + [disc(352, 640, 74, 34, 26, -24)[0]], 1.2, **K); c.ink(disc(352, 640, 46, 20, 26, -24) + [disc(352, 640, 46, 20, 26, -24)[0]], 1.0, **K); c.ink('300,600 340,560 420,548', 1.0, **K); c.ink('270,770 330,700 420,676', 1.0, **K)
    for x, y, r in ((352, 640, 5), (300, 668, 3.4), (398, 622, 3), (322, 572, 2.6), (380, 700, 3), (300, 730, 2.6), (408, 560, 2.2), (344, 520, 2.2), (284, 700, 2)): c.fill(disc(x, y, r, n=10), 'map', 0, clip=f)
def tail_side(c):
    """Outside of the long tail: her wrist pushes it back, from the waist it swings away from the leg. The front edge rolls over and shows the lining."""
    c.part('334,416! 356,424! 366,476 360,556 334,650 296,722! 276,730! 306,648 334,556 344,480!', 'line', r=7, w=2.2, cast=(6, 7), t1=.45)
    f = c.part('316,400! 340,420! 352,478 340,560 312,650 274,730! 246,716 220,738 206,774! 184,742 146,734 92,752! 142,700 188,630 226,560 264,490 290,432!', 'coat', r=30, soft=3.2, cast=(6, 7), t1=.50, t2=.10, th=.972,
        folds=[('318,430,.3 278,560 206,752,1', 20, -14), ('330,440,.3 320,560 280,706,1', 18, -13), ('306,430,.3 236,560 150,716,.9', 16, -11)])
    c.shade('340,420! 352,478 340,560 312,650 274,730! 262,722! 300,640 324,556 334,480 326,430!', 2, clip=f); stitch(c, '98,744 150,724 188,732 206,760', n=11, clip=f); stitch(c, '210,760 226,728 250,706 274,714', n=9, clip=f)
    c.ink('302,440 246,560 180,662', 1.6, mat='line_y', clip=f, taper=(0, 0)); c.fill('270,486! 277,488 236,592 178,684! 206,620 244,548!', 'coat', 0, clip=f); c.fill('300,520! 306,522 282,612 256,676! 270,612!', 'coat', 0, clip=f)
def bellows(c, clip, rows, mat='line_t'):
    """The flexible joint of a pressure suit: ribs that open on the outside of the knee."""
    for q in rows: c.ink(q, 2.1, mat=mat, clip=clip, taper=None); c.ink([(a[0], a[1]+3.2, None, False) for a in P(q)], 1.5, mat='trou', tone=0, clip=clip, taper=(.2, 0))
def leg_near(c):
    f = c.part('350,418! 338,456 334,504 342,560 353,606 360,640 356,674 358,706 364,740! 392,748 422,738! 426,704 427,674 420,644 424,606 434,560 441,512 440,474! 446,430!', 'trou', r=32, soft=3, cast=(4, 6), t1=.50, t2=.06, th=.965,
        folds=[('440,482,.4 404,480 364,462,.2', 9, -6), ('440,496,.4 408,506 372,508,.2', 8, -5), ('346,560,.2 372,582 400,588,.1', 7, -4), ('424,600,.3 398,596 376,588,.1', 7, -4), ('358,712,.4 390,724 424,712,.4', 9, -6)])
    c.shade('352,612! 390,624 424,610! 428,686! 392,698 354,688!', 2, clip=f); bellows(c, f, [f'350,{622+i*12} 372,{629+i*12} 398,{631+i*11} 430,{622+i*10}' for i in range(6)])
    c.ink('348,440 344,508 353,570 361,612', 3.0, mat='coat', tone=1, clip=f, taper=None); c.ink('350,440 346,508 355,570 363,612', 1.3, mat='line_t', clip=f, taper=None); c.ink('404,480 398,540 396,600', 1.4, mat='line_t', clip=f)
def leg_far(c):
    f = c.part('430,430! 434,474! 450,520 474,568 498,612 516,648 532,692 550,744! 606,722! 594,672 580,630 564,592 545,540 524,490 510,434!', 'trou', r=32, soft=3, cast=(-3, 7), t1=.50, t2=.06, th=.965,
        folds=[('440,474,.4 474,474 510,456,.2', 9, -6), ('444,494,.4 474,502 516,492,.2', 8, -5), ('470,556,.2 492,548 514,530,.1', 7, -4), ('480,574,.3 506,574 530,560,.1', 7, -4)])
    c.shade('494,612! 532,606 568,586! 598,664! 566,684 528,690!', 2, clip=f); bellows(c, f, [f'{494+i*5.4:.0f},{618+i*12} {522+i*5},{614+i*12} {548+i*4.6:.0f},{604+i*12} {576+i*4},{588+i*13}' for i in range(6)])
    c.ink('502,440 517,492 538,546 556,586', 3.0, mat='coat', tone=1, clip=f, taper=None); c.ink('499,440 514,492 535,546 553,588', 1.3, mat='line_t', clip=f, taper=None)
def boot_near(c):
    """The honest boot: an old suit boot. Tall leather shaft, padded shin, thick tread, twenty worlds of dust on the toe. Turned out towards us."""
    s0 = c.part('348,712! 346,748 352,786 358,814 360,840! 378,854 398,852 413,838! 411,812 418,780 428,746 428,708!', 'leath', r=30, soft=2.2, t1=.50, t2=.08, th=.962, folds=[('350,780,.3 376,790 416,776,.4', 8, -5), ('356,810,.3 380,820 414,808,.4', 9, -6), ('356,830,.3 384,838 414,826,.4', 8, -5)])
    f = c.part('360,816! 351,836 335,854 318,868 305,883 302,898! 330,906 372,906 404,897! 412,870 413,818! 384,838', 'leath', r=20, soft=2.2, t1=.50, t2=.08, th=.955, folds=[('354,836,.2 372,850 406,846,.2', 8, -6)])
    c.ink('370,850 362,870 362,904', 1.6, mat='line_l', clip=f, taper=None)
    t = c.part('340,850! 322,865 306,883 302,898! 324,905 352,906! 357,886 352,866!', 'graph', r=13, w=2.2, th=.93, t1=.52); c.fill('316,880! 328,870! 324,881! 334,882! 318,888!', 'leath2', 1, clip=t); c.fill('338,892! 347,888! 344,897! 336,898!', 'leath2', 1, clip=t)
    s_ = c.part('297,893! 330,904 372,904 408,892! 411,908! 372,921 330,921 297,910!', 'dark', r=4, w=2.4, t1=.5, th=.97)
    for x in (312, 328, 344, 360, 376, 392): c.fill(f'{x},{909}! {x+6},{910}! {x+6},{926}! {x},{926}!', 'ink', 1, clip=s_)
    g = c.part('364,720! 400,720! 402,764 394,806! 380,816! 368,806! 360,764!', 'leath2', r=10, w=2.2, clip=s0, t1=.5, th=.955, cast=(2, 4)); c.ink('366,744 382,750 402,744', 1.6, mat='line_l', clip=g, taper=None); c.ink('368,776 382,782 398,776', 1.6, mat='line_l', clip=g, taper=None)
    c.part('346,756! 384,768 427,752! 426,767! 384,783 348,771!', 'dark', r=5, w=2, cast=(0, 4), t1=.48); latch(c, M.at(372, 772, 10, .85), False)
    c.part('355,806! 384,818 414,804! 414,818! 384,833 357,821!', 'dark', r=5, w=2, cast=(0, 4), t1=.48); latch(c, M.at(400, 819, -14, .8), False)
def lock_ring(c):
    """Lock ring of the suit leg: here the old boot can come off too."""
    c.part('345,700! 386,714 430,696! 433,716! 388,734 347,720!', 'steel', r=8, w=2.4, cast=(0, 6), t1=.52, t2=.15, th=.95); c.ink('346,710 387,724 432,706', 2.4, mat='graph', tone=2, taper=None)
    c.part('378,711! 396,710! 397,729! 379,731!', 'graph', r=3, w=1.8, t1=.5)
def latch(c, T, tab=True):
    """Our one closing for every strap: a flat graphite clip, on the important ones a red pull tab."""
    c.part('-15,-10! 13,-11! 17,0! 13,11! -15,10!', 'graph', r=5, w=1.9, T=T, cast=(1, 3), t1=.5, th=.93); c.part('-3,-5! 9,-5! 11,0! 9,5! -3,5!', 'red' if tab else 'steel', r=2, w=1.3, T=T)
def torso(c):
    f = c.part('380,214! 370,262 372,312 380,352 374,392 356,426! 424,440 508,432! 492,400 474,362 480,308 500,246 474,214!', 'cream', r=34, soft=3, **C, folds=[('372,392,.3 414,400 470,386,.2', 8, -5), ('380,366,.3 414,380 478,372,.3', 8, -5), ('392,328,.2 424,336 462,322,.1', 7, -4), ('478,330,.3 456,352 430,360,.1', 7, -4)])
    c.shade('470,214! 500,246 486,302 474,356 490,396 508,432! 480,436! 470,394 454,356 466,300 474,250!', 2, clip=f)
    c.ink('452,246 444,300 440,360 444,430', 2.0, mat='line_c', clip=f, taper=None); c.ink('462,250 455,300 451,360 456,430', 1.5, mat='line_c', clip=f, taper=None); c.ink('376,340 404,352 440,352', 1.6, mat='line_c', clip=f, taper=(0, 0))
    # neck, and the open lock ring of the suit
    c.part('388,166! 388,196 376,216 400,244 424,254 452,242 470,216 456,192 452,164!', 'skin', r=15, t1=.42, th=2); c.shade('380,160! 392,194 418,214 452,206! 470,216! 470,150!', 2); c.shade('392,176! 420,204 456,188! 456,150! 384,150!', 3); c.ink('402,210 406,228 413,242', 1.6, mat='line_s'); c.ink('440,208 434,226 426,244', 1.6, mat='line_s')
    g = c.cord('368,212,1 382,238,1.1 418,256,1.15 454,246,1.1 476,214,1', 'steel', 15, w=2.3, cast=(1, 8), t1=.52, t2=.16, th=.95); c.ink('370,216 384,241 418,259 455,249 476,218', 2.2, mat='graph', tone=2, clip=g, taper=None)
    c.part('410,246! 432,247! 431,265! 409,263!', 'graph', r=3, w=1.8, t1=.5); c.fill('415,252! 427,253! 427,257! 415,256!', 'coat', 0)
def coat_far(c):
    """Left half: cut off above the hip with a knife, so that the boot has room. The lining hangs out in strips."""
    for p in ('492,326! 504,324! 506,362 500,384! 494,366!', '476,336! 488,334! 487,366! 480,374! 474,360!'): c.part(p, 'line', r=4, w=1.9, t1=.45, cast=(-2, 4))
    f = c.part('470,212! 500,214 518,238 514,286 506,322! 500,336! 494,330! 488,346! 481,341! 474,356! 467,350! 456,366! 454,330 464,286 460,246!', 'coat', r=22, cast=(-5, 7), t1=.5, t2=.08, th=.965, folds=[('512,282,.3 488,296 464,292,.2', 9, -6), ('508,312,.3 486,322 462,318,.2', 8, -5)])
    c.ink('464,250 468,290 458,344', 1.4, mat='line_y', clip=f, taper=None); stitch(c, '472,256 475,292 468,330', n=8, clip=f)
def coat_near(c):
    f = c.part('394,206! 358,218 334,238 330,286 340,328 346,360 336,396 322,418! 340,432 358,436! 364,404 384,352 410,302 420,262 410,232!', 'coat', r=26, soft=2.6, cast=(6, 8), t1=.50, t2=.08, th=.962, folds=[('336,304,.3 362,318 396,316,.1', 10, -7), ('342,352,.3 360,360 382,350,.2', 9, -6), ('338,386,.4 354,392 370,384,.2', 9, -6), ('334,262,.2 350,272 362,270,.1', 8, -5)])
    c.ink('410,250 412,288 392,336 372,386 366,436', 1.5, mat='line_y', clip=f, taper=None)
    # the name of the last captain hangs by one end
    c.fill('342,296! 394,306! 392,321! 340,311!', 'coat', 2, clip=f); stitch(c, '342,296 394,306 392,321 340,311 342,296', n=20, clip=f)
    t = c.part('341,294! 354,297! 366,318 384,344! 373,353! 354,332 339,311!', 'cream', r=4, w=1.8, t1=.42, cast=(3, 5)); c.ink('349,306 358,324 374,345', 1.2, mat='line_c', taper=None, clip=t)
    for x, y in ((352, 304), (358, 314), (364, 324), (370, 333)): c.ink(f'{x-3},{y+4} {x+4},{y}', 2.2, taper=None, clip=t)
def collar_back(c): c.part('366,206! 384,176 424,164 466,172 488,196! 484,232 430,246 376,238', 'line', r=10, w=2.4, t1=.4, sh=['366,250! 380,196 430,186 480,206 486,250!'])
def collar(c):
    """Far side stands up behind the jaw, near side lies open and shows the lining."""
    c.part('466,160! 490,176 500,206 492,238 468,266 452,286! 444,258! 462,232 468,200!', 'coat', r=10, cast=(-3, 7), **C); c.part('466,160! 476,188 470,226 444,258! 452,284! 462,266! 456,256 480,230 484,196!', 'line', r=4, w=1.8, t1=.4); stitch(c, '486,182 494,208 486,236 466,260', n=9)
    f = c.part('384,162! 366,180 354,208 356,238 376,268 404,300 416,318! 424,270! 404,240 388,212 388,184!', 'coat', r=13, cast=(5, 8), t1=.5, t2=.05, th=.97); c.part('384,162! 390,186 390,208 406,238 426,268! 418,316! 410,300! 412,272 392,246 374,214 374,186!', 'line', r=4, w=2, t1=.4, cast=(3, 6)); stitch(c, '362,196 360,234 380,264 404,292', n=11, clip=f)
def strap(c):
    """Harness: when the boot pulls, the whole body takes it, not the arm. The folded visor rides on it."""
    f = c.cord('472,258 450,300 420,344 390,386 366,420', 'dark', 17, w=2.2, cast=(3, 5), t1=.46); stitch(c, '466,260 444,302 414,346 384,388', 'line_c', 14, clip=f, w=1.2)
    T = M.at(428, 334, 20); c.part('-34,-9! 0,-16 36,-9! 38,6 22,15! 0,8 -22,14! -36,5!', 'glass', r=7, w=2.3, T=T, cast=(3, 6), t1=.5, t2=.1, th=.96); c.part('-37,-15! 0,-23 39,-15! 38,-6! 0,-14 -36,-6!', 'graph', r=4, w=2, T=T, t1=.5); c.fill('-24,-4! -12,-7! -20,8! -28,7!', 'glass', 0, T=T); c.fill('-8,-7! -3,-8! -10,6! -14,7!', 'glass', 0, T=T)
    latch(c, M.at(404, 366, -54, .85))
def belt(c):
    f = c.part('346,410! 424,431 510,420! 515,447! 430,460 342,438!', 'leath', r=8, w=2.4, cast=(0, 7), t1=.5, th=.965); stitch(c, '350,434 428,453 512,441', 'line_l', 17, clip=f); stitch(c, '350,416 428,437 510,427', 'line_l', 17, clip=f)
    c.part('414,424! 458,422! 464,441! 459,460! 416,462! 410,443!', 'graph', r=6, w=2.4, cast=(2, 4), t1=.5, th=.93); c.ink('437,424 437,461', 2.0, taper=None); c.part('420,434! 431,434! 431,451! 420,451!', 'steel', r=3, w=1.5, t1=.5); c.part('443,433! 453,433! 455,441! 453,450! 443,450!', 'red', r=2, w=1.5)
def loop_near(c): f = c.part('338,522! 390,540 440,522! 440,538! 390,557 340,539!', 'dark', r=5, w=2.2, cast=(0, 5), t1=.46); stitch(c, '342,531 390,548 438,531', 'line_c', 13, clip=f, w=1.2)
def loop_far(c): f = c.part('460,542! 500,536 541,508! 548,522! 506,552 467,558!', 'dark', r=5, w=2.2, cast=(0, 5), t1=.46); stitch(c, '466,550 504,544 543,516', 'line_c', 11, clip=f, w=1.2); latch(c, M.at(500, 544, -18, .85), False)
def risers(c): c.cord('404,454 410,492 414,534', 'dark', 9, w=2, cast=(2, 3)); c.cord('478,456 486,500 498,538', 'dark', 9, w=2, cast=(2, 3))
def holster(c):
    """No gun in this holster: a flat bar that opens doors."""
    c.part('362,486! 372,484! 384,530! 372,534!', 'steel', r=3, w=2, t1=.5, th=.94); c.part('358,478! 376,472! 380,486! 362,492!', 'red', r=4, w=2, t1=.5)
    f = c.part('350,514! 392,522! 394,574 382,604! 366,606! 354,590 346,548!', 'leath2', r=10, w=2.4, cast=(3, 6), t1=.5, th=.962); stitch(c, '354,520 352,548 360,586 369,600 379,598 388,572 387,526', 'line_l', 20, clip=f); c.part('346,530! 394,539! 395,552! 347,544!', 'dark', r=4, w=1.9, t1=.46); latch(c, M.at(372, 541, 10, .8), False)
def pouch(c):
    c.part('466,436! 496,432! 502,470! 494,480! 474,482! 466,472!', 'leath2', r=8, w=2.3, cast=(2, 5), t1=.5); c.part('463,430! 498,426! 502,450! 484,458! 466,454!', 'leath2', r=5, w=2.2, cast=(0, 4), t1=.5, th=.96); c.part('480,448! 488,447! 489,460! 481,461!', 'steel', r=2, w=1.6)
def reel(c, x, y, rot=0, k=1.0):
    """The line lives on a drum at the left hip. Side view: two pearl flanges, the wound line between them."""
    T = M.at(x, y, rot, k); f = c.part('-15,-27! 15,-27! 15,27! -15,27!', 'red', r=16, w=2.2, T=T, cast=(3, 6), t1=.60, t2=.3, th=.96)
    for i in range(5): c.ink(f'{-11+i*5.4},-28 {-7.5+i*5.4},0 {-11+i*5.4},28', 1.3, mat='red', tone=3, T=T, clip=f, taper=None)
    for d in (-17, 17): c.part(disc(d, 0, 7, 33), 'graph', r=4, w=2.2, T=T, t1=.52, th=.94)
    c.part(disc(18, 0, 3, 12), 'steel', r=2, w=1.5, T=T)
def line_(c, pts, w=6.5): c.cord(pts, 'red', w, w=2.1, t1=.52, t2=.1)
def sleeve_far(c):
    f = c.part('484,208 510,207 532,224 556,260 576,292! 592,286 606,262 624,226! 666,244! 660,264 642,294 624,332 610,360 590,368 568,354 548,328 528,298 510,270 494,246', 'coat', r=20, cast=(-2, 9), t1=.50, t2=.08, th=.957, folds=[('580,292,.6 570,322 556,344,.2', 9, -8), ('584,294,.6 592,326 594,362,.2', 10, -9), ('592,290,.4 608,312 624,322,.1', 8, -6), ('546,240,.3 534,268 522,286,.1', 8, -5), ('566,274,.3 552,300 536,312,.1', 8, -6), ('610,262,.3 626,284 642,286,.1', 7, -4)])
    c.ink('500,214 536,254 566,308 588,350', 1.5, mat='line_y', clip=f)
    # captain's rings on the sleeve: nobody gave them to her
    for t in (0, 1, 2):
        x, y = 616-t*9.5, 246+t*17; c.part(f'{x-3+t*.6},{y-5}! {x+19},{y+3} {x+43-t*1.5},{y+13}! {x+39-t*1.5},{y+21}! {x+16},{y+11} {x-7+t*.6},{y+3}!', 'line' if t != 1 else 'line', flat=True, w=1.4, clip=f)
    c.part('622,210! 648,218 674,234! 664,256! 640,244 614,234!', 'line', r=5, w=2.3, cast=(-3, 5), t1=.42); c.ink('620,226 644,235 667,248', 1.2, mat='map', taper=None)
def patch_(c, T):
    """Mission patch: a ringed world and the way out."""
    c.part(disc(0, 0, 19), 'red', flat=True, w=1.8, T=T); g = c.part(disc(0, 0, 15.5), 'line', flat=True, w=1.0, T=T); ring = [(-15*math.cos(t)*.96 + 0, 4.2*math.sin(t) - 5.5*-math.cos(t)*1.0*.9, None, False) for t in np.linspace(0, 2*math.pi, 18)]
    c.ink(ring, 1.7, mat='cream', tone=1, T=T, clip=g, taper=None); c.fill(disc(0, 0, 7.4), 'coat', 0, T=T); c.fill('3,-6.5 7.4,0 3,7 -3,7 3,1', 'coat', 2, T=T); c.ink(ring[1:9], 1.7, mat='cream', tone=1, T=T, clip=g, taper=None); c.fill(disc(-8, -8, 1.5), 'cream', 0, T=T); c.fill(disc(7, 9.5, 1.2), 'cream', 0, T=T)
def sleeve_near(c):
    f = c.part('362,222 340,219 320,235 302,261 286,284 261,314 244,338 237,358 242,379 262,398 286,419 318,454! 352,422! 333,402 312,384 298,369 291,355! 302,337 322,313 340,289 358,263', 'coat', r=20, soft=2.4, cast=(5, 7), t1=.50, t2=.08, th=.955, folds=[('290,353,.6 262,345 238,348,.2', 11, -10), ('290,357,.6 268,367 246,384,.2', 11, -10), ('300,341,.4 278,324 264,316,.1', 9, -7), ('304,375,.4 286,385 266,398,.1', 9, -7), ('322,262,.1 342,280 360,274,.1', 8, -5), ('318,316,.2 302,302 288,292,.1', 8, -5)])
    c.ink('346,232 318,262 290,304 262,340', 1.5, mat='line_y', clip=f); patch_(c, M.at(304, 290, 0, .95))
    for q in ('262,322 278,336 290,348', '250,338 266,348 284,356', '247,356 262,361 282,364'): c.ink(q, 1.7, mat='line_y', clip=f, taper=(0, 0))
    for t in (0, 1): x, y = 306-t*13, 398-t*14; c.part(f'{x+16},{y-14}! {x+3},{y+1} {x-15},{y+18}! {x-9},{y+25}! {x+9},{y+9} {x+23},{y-7}!', 'line', flat=True, w=1.4, clip=f)
    # the cuff is turned back: lining, and the lock ring of the suit glove
    c.part('310,462! 336,442 360,418! 372,434! 350,460 322,480!', 'line', r=6, w=2.3, cast=(4, 5), t1=.42); c.ink('317,472 342,453 366,428', 1.2, mat='map', taper=None)
def pad_near(c):
    p = c.part('368,213! 344,213 322,229 306,253! 318,267! 334,247 356,235 378,235!', 'coat', r=7, w=2.2, cast=(1, 6), t1=.5, th=.95); stitch(c, '314,259 330,239 352,227 374,227', n=10, clip=p); latch(c, M.at(327, 244, -46, .72), False)
# ------------------------------------------------------------------ hands
K_ = dict(w=2.2, soft=1.6, t1=.48, t2=.04, th=2)
def finger(c, T, spine, glove=.42, mat='skin', nail=None):
    q = curve(spine, n=12); f = c.part(stroke(q), mat, r=q[:, 2].max()*.5, T=T, cast=(1, 3), **K_)
    if glove: n = int(len(q)*glove); g = q[:n].copy(); g[:, 2] *= 1.3; c.fill(stroke(g), 'dark', 1, clip=f, T=T); a = q[n-1]; d = q[n-1, :2] - q[n-2, :2]; d = d/np.hypot(*d); h = a[2]*.55; c.ink([(a[0]-d[1]*h, a[1]+d[0]*h, None, False), (a[0]+d[0]*2, a[1]+d[1]*2, None, False), (a[0]+d[1]*h, a[1]-d[0]*h, None, False)], 1.6, taper=None, clip=f, T=T)
    return f
def hand_belt(c, T, front=False):
    """Thumb behind the belt, fingers hang over the hip. Local: wrist 0,0, upright, 2 units = 1 figure unit."""
    if not front: return
    for p in ('22,46,22 20,76,22 14,104,18 11,116,12 10,121,3', '44,46,23 48,82,24 42,116,20 38,130,13 36,136,3', '64,34,24 74,74,25 70,112,21 66,128,14 64,134,3', '82,16,24 98,52,24 98,88,20 95,104,14 93,110,3'): finger(c, T, p, .40)
    f = c.part('-30,8! -8,-32! 34,-38 72,-20 96,8 92,30 74,44 52,54 28,58 6,50!', 'dark', r=17, T=T, cast=(2, 5), **{**K_, 'th': .97}); c.ink('80,10 74,26 80,40', 1.5, T=T, clip=f); c.part('10,-22! 44,-28 74,-10! 66,14 36,22! 8,8!', 'graph', r=6, w=1.6, T=T, t1=.5, clip=f); c.ink('58,20 54,38 60,50', 1.5, T=T, clip=f); c.ink('34,28 32,44 38,56', 1.5, T=T, clip=f)
    finger(c, T, '22,-14,26 44,-38,25 68,-54,22 88,-58,18 98,-55,11 101,-53,3', .42)
    c.part('-38,2! -14,-40! 2,-29! -22,16!', 'steel', r=6, w=2, T=T, t1=.52, th=.95); c.ink('-30,9 -6,-34', 1.8, mat='graph', tone=2, T=T, taper=None)
def hand_key(c, T, key=True):
    """Points to +x, palm to us, thumb on top (-y). First finger up, the ring of the key turns round it."""
    finger(c, T, '46,-34,24 80,-42,24 114,-48,21 142,-54,18 158,-58,15 166,-60,10 169,-61,3', .34)
    c.part('-18,-24! 14,-38 48,-48 70,-40 82,-6 72,34 42,46 12,36 -18,25!', 'dark', r=16, T=T, **{**K_, 'th': .97})
    for p, n in (('30,-22,8 60,-25,24 90,-22,24 100,-8,21 86,2,20 62,2,17 52,2,5', .3), ('32,2,8 62,2,24 94,4,23 100,16,20 84,25,19 62,24,16 54,24,5', .3), ('36,24,8 60,24,21 83,26,20 90,36,17 76,44,16 58,42,13 52,42,4', .3)): finger(c, T, p, n)
    finger(c, T, '-4,-28,32 24,-48,28 50,-48,24 72,-34,21 84,-22,16 88,-18,4', .42)
    c.part('-28,-28! -10,-31! -10,31! -28,29!', 'steel', r=6, w=2, T=T, t1=.52, th=.95); c.ink('-19,-29 -19,29', 1.8, mat='graph', tone=2, T=T, taper=None)
def ship_key(c, a, x, y):
    """The key of somebody's ship: ring, short strap, a slab of dark glass with one line of light. Thin arcs show the turn."""
    for r, q0, q1, w in ((74, -2.9, -.55, 2.6), (62, -2.7, -1.0, 1.8), (84, -2.2, -.75, 1.6)): a.ink([(x + r*math.cos(t), y + r*.62*math.sin(t), None, False) for t in np.linspace(q0, q1, 12)], w, mat='line_p', taper=(0, .8))
    c.cord(f'{x+10},{y-4} {x+30},{y-16} {x+52},{y-22}', 'red', 8, w=2); T = M.at(x+52, y-22, -12, .62)
    c.part('-4,-20! 74,-26! 92,-8! 92,16! 78,28! -4,22!', 'graph', r=8, w=2.3, T=T, t1=.5, th=.95); c.part('8,-10! 58,-14! 62,12! 8,12!', 'ink', flat=True, w=1.4, T=T); c.ink('14,1 54,-1', 8, mat='coat', tone=2, T=T, taper=None); c.ink('14,1 54,-1', 4.5, mat='coat', tone=0, T=T, taper=None); c.part(disc(76, 3, 7), 'steel', r=2, w=1.6, T=T)
    c.part(disc(x, y, 19, 11, rot=-16), 'steel', r=2, w=1.8, hole=[disc(x, y, 14, 6.5, rot=-16)])

def hip(p):
    """The hip pushes out over the standing leg."""
    q = p.copy(); q[:, 0] -= 14*np.exp(-((p[:, 1]-478)/125)**2); return q
def hero(cs=None):
    c, a = cs or (canvas(900, 960, 1, 0, 14, 3), canvas(900, 960, 1, 0, 14, 3)); J = J0; c.G = hip
    Tb = M.at(*J['fA'], -12, BK); Ts = M.at(*J['fA'], ang(J['fK'], J['fA']) - 90, BK); ghost(a, Tb); jet(a, Tb @ M.at(-165, 72, 6, .8), .62)
    tail_back(c); collar_back(c); boot_near(c); leg_far(c); shaft(c, Ts); foot(c, Tb); leg_near(c); lock_ring(c); loop_near(c); loop_far(c); risers(c)
    head_back(c, HEAD); torso(c); strap(c)
    Hn = M.at(*J['nW'], 0, HK); hand_belt(c, Hn); belt(c); pouch(c); holster(c)
    x, y = Ts([[60, -270]])[0]; line_(c, f'520,480 556,520 596,566 622,622 {x:.0f},{y:.0f}'); reel(c, 520, 452, -10)
    coat_far(c); tail_side(c); coat_near(c); head(c, HEAD); collar(c)
    sleeve_far(c); Hf = M.at(*J['fW'], ang(J['fE'], J['fW']), HK); hand_key(c, Hf); x, y = Hf([[112, -48]])[0]; ship_key(c, a, x, y)
    sleeve_near(c); pad_near(c); hand_belt(c, Hn, True)
    c.rimlight(); return c, a
# ------------------------------------------------------------------ the same drawing on other bones
ss = lambda t: np.clip(t, 0, 1)**2*(3 - 2*np.clip(t, 0, 1))
def bone(a, b, a2, b2, wide=1.0):
    """Map that brings bone a-b onto a2-b2: turn, and stretch only along the bone."""
    r, r2 = math.radians(ang(a, b)), math.radians(ang(a2, b2)); k = math.dist(a2, b2)/math.dist(a, b); R = lambda t: np.array([[math.cos(t), -math.sin(t)], [math.sin(t), math.cos(t)]])
    A = R(r2) @ np.diag([k, wide]) @ R(-r); return lambda p: (p[:, :2] - np.array(a)) @ A.T + np.array(a2)
class Pose:
    """Joints in figure units; what is not given stays as in the hero picture. Every part of the drawing follows its bones."""
    def __init__(s, pel, pelrot, chest, head, **k):
        J = dict(J0); pv = np.array([426., 455.]); s.T0 = M.at(*pel, pelrot) @ M.at(*-pv); s.up = s.T0 @ M.at(*pv, chest) @ M.at(*-pv); nk = np.array(J['neck'], float); s.hd = M.at(*nk, head) @ M.at(*-nk); s.b0 = pelrot + chest
        for n in ('nH', 'fH'): J[n] = tuple(s.T0([J[n]])[0])
        for n in ('nS', 'fS', 'neck'): J[n] = tuple(s.up([J[n]])[0])
        J.update(k); s.J = J
    def body(s, p):
        k = ss((455 - p[:, 1])/150)[:, None]; h = ss((226 - p[:, 1])/44)[:, None]; q = p[:, :2]*(1-h) + s.hd(p[:, :2])*h; return np.column_stack([s.T0(q)*(1-k) + s.up(q)*k, p[:, 2:]])
    def chain(s, a, b, c, root, w=26, rw=30, wide=1.0):
        A, B, D = (np.array(J0[n], float) for n in (a, b, c)); f1, f2 = bone(A, B, s.J[a], s.J[b], wide), bone(B, D, s.J[b], s.J[c], wide); u1, u2 = (B-A)/math.dist(A, B), (D-B)/math.dist(B, D); u = (u1+u2)/np.hypot(*(u1+u2))
        def g(p):
            q = p[:, :2]; k = ss(((q-B) @ u)/(2*w) + .5)[:, None]; r = f1(q)*(1-k) + f2(q)*k; h = ss(((q-A) @ u1)/(2*rw) + .5)[:, None]; return np.column_stack([root(q)*(1-h) + r*h, p[:, 2:]])
        return g
    def pad(s, a, b): r = (ang(s.J[a], s.J[b]) - ang(J0[a], J0[b]) + 180) % 360 - 180; return M.at(*s.J[a], s.b0 + (r - s.b0)*.5) @ M.at(-J0[a][0], -J0[a][1])
def hand_grip(c, T):
    """Closed round the line, thumb on top. Points to +x."""
    c.part('-18,-24! 14,-38 48,-48 84,-44 94,-6 80,38 42,46 12,36 -18,25!', 'dark', r=16, T=T, **{**K_, 'th': .97})
    for p in ('30,-40,8 64,-46,25 96,-42,23 106,-28,20 90,-20,18 62,-22,14', '30,-18,8 64,-22,25 102,-18,24 112,-4,21 94,4,18 62,2,14', '32,4,8 64,2,24 98,6,23 106,18,20 88,26,18 62,24,14', '36,26,8 62,25,21 86,28,20 94,38,17 78,46,15 58,44,10'): finger(c, T, p, .3)
    finger(c, T, '-4,-28,32 26,-52,28 54,-58,24 80,-54,20 96,-46,15 100,-44,4', .42); c.part('-28,-28! -10,-31! -10,31! -28,29!', 'steel', r=6, w=2, T=T, t1=.52, th=.95); c.ink('-19,-29 -19,29', 1.8, mat='graph', tone=2, T=T, taper=None)
def hand_open(c, T):
    """Spread, back of the hand to us, thrown up. Points to +x."""
    for p in ('50,28,18 78,42,17 98,52,15 108,56,9 111,57,3', '58,12,20 94,18,19 120,22,16 130,23,10 134,23,3', '60,-6,21 98,-10,20 126,-12,17 137,-13,10 141,-13,3', '54,-24,20 86,-38,19 110,-48,16 119,-52,10 122,-53,3'): finger(c, T, p, .42)
    finger(c, T, '8,-18,24 24,-46,22 42,-68,18 50,-76,11 53,-79,3', .4); f = c.part('-18,-22! 14,-32 46,-38 66,-28 70,-4 64,20 48,38 26,36 6,28 -18,23!', 'dark', r=16, T=T, cast=(1, 4), **{**K_, 'th': .97}); c.part('14,-18! 44,-24! 54,-4 42,20! 14,14!', 'graph', r=6, w=1.6, T=T, t1=.5, clip=f)
    c.part('-28,-26! -10,-29! -10,29! -28,27!', 'steel', r=6, w=2, T=T, t1=.52, th=.95); c.ink('-19,-27 -19,27', 1.8, mat='graph', tone=2, T=T, taper=None)
def boot_side(c, T):
    """The honest boot from the side, toe to the right. Local: ankle 0,0."""
    c.part('-42,-128! -38,-90 -28,-30 -30,8! 26,14 24,-20 34,-80 42,-130!', 'leath', r=26, T=T, soft=2.2, t1=.50, t2=.08, th=.962, folds=[('-28,-24,.3 0,-14 26,-26,.4', 9, -6)])
    c.part('-30,-2! -38,24 -36,58! 40,62 104,58! 106,40 84,26 52,14 26,-6! 0,6', 'leath', r=18, T=T, soft=2.2, t1=.50, t2=.08, th=.955, folds=[('20,0,.2 34,16 36,40,.2', 8, -5)]); t = c.part('66,18! 90,26 106,40 106,58! 60,61! 58,38!', 'graph', r=12, w=2.2, T=T, th=.93, t1=.52); c.fill('88,34! 98,40! 90,42! 96,50! 82,46!', 'leath2', 1, clip=t, T=T)
    s_ = c.part('-42,54! 40,60 110,54! 112,72! 40,78 -42,72!', 'dark', r=4, w=2.4, T=T, t1=.5, th=.97)
    for x in (-26, -8, 10, 28, 46, 64, 82): c.fill(f'{x},68! {x+7},68! {x+7},84! {x},84!', 'ink', 1, clip=s_, T=T)
    c.part('-32,-34! 0,-26 30,-36! 30,-20! 0,-10 -30,-19!', 'dark', r=5, w=2, T=T, cast=(0, 4), t1=.48); latch(c, T @ M.at(4, -20, 0, .85), False)
    c.part('-38,-92! 0,-84 37,-94! 35,-78! 0,-68 -36,-76!', 'dark', r=5, w=2, T=T, cast=(0, 4), t1=.48); c.part('-47,-142! 0,-132 47,-144! 48,-120! 0,-109 -46,-118!', 'steel', r=8, w=2.4, T=T, cast=(0, 6), t1=.52, t2=.15, th=.95); c.ink('-46,-131 0,-121 47,-133', 2.4, mat='graph', tone=2, taper=None, T=T)
def ride(cs=None):
    """The boot takes off, she hangs on to its line and laughs. Everything loose streams behind."""
    c, a = cs or (canvas(1150, 900, 1, 0, 0, 3), canvas(1150, 900, 1, 0, 0, 3))
    p = Pose((480, 470), -16, -14, 18, fK=(690, 520), fA=(866, 602), nK=(596, 612), nA=(462, 708), nE=(180, 262), nW=(96, 168), fE=(556, 268), fW=(676, 304)); J = p.J; br = -34
    Tb = M.at(*J['fA'], br, BK); Ts = M.at(*J['fA'], ang(J['fK'], J['fA']) - 90, BK); ghost(a, Tb); jet(a, Tb @ M.at(-165, 72, 4), 1.25)
    w = p.T0([[332, 425]])[0]; swing = lambda r: (lambda q: np.column_stack([(M.at(*w, r) @ M.at(-332, -425))(q[:, :2]), q[:, 2:]]))
    c.G = swing(30); tail_back(c); c.G = p.body; collar_back(c)
    fl = p.chain('fH', 'fK', 'fA', p.T0); nl = p.chain('nH', 'nK', 'nA', p.T0); c.G = fl; leg_far(c); c.G = None; shaft(c, Ts, 1); foot(c, Tb); c.G = fl; loop_far(c)
    c.G = nl; leg_near(c); loop_near(c); c.G = None; boot_side(c, M.at(*J['nA'], ang(J['nK'], J['nA']) - 90 + 4, .84))
    c.G = p.body; risers(c); head_back(c, HEAD, 34); torso(c); strap(c); belt(c); pouch(c); c.G = nl; holster(c); c.G = p.body; reel(c, 520, 452, -10); coat_far(c); c.G = swing(42); tail_side(c); c.G = p.body; coat_near(c); head(c, HEAD, 'grin'); collar(c)
    Hf = M.at(*J['fW'], ang(J['fE'], J['fW']) + 6, HK); hx, hy = Hf([[80, 2]])[0]; bx, by = Ts([[60, -262]])[0]; rx, ry = p.T0([[522, 480]])[0]; c.G = None
    line_(c, f'{hx:.0f},{hy:.0f} {(hx+bx)/2:.0f},{(hy+by)/2:.0f} {bx:.0f},{by:.0f}')
    c.G = p.chain('fS', 'fE', 'fW', p.up, rw=24, wide=.92); c.close = 9; sleeve_far(c); c.close = 0; c.G = None; hand_grip(c, Hf); line_(c, f'{rx:.0f},{ry:.0f} {rx+44:.0f},{ry-14:.0f} {hx-70:.0f},{hy+86:.0f} {hx-10:.0f},{hy+34:.0f}')
    c.G = p.chain('nS', 'nE', 'nW', p.up, rw=24, wide=.92); c.close = 5; sleeve_near(c); c.close = 0; c.G = p.pad('nS', 'nE'); pad_near(c); c.G = None; hand_open(c, M.at(*J['nW'], ang(J['nE'], J['nW']), HK, sy=-HK))
    c.rimlight(); return c, a
FIG = dict(hero=hero, ride=ride)

# ------------------------------------------------------------------ the sheet
FONT = ROOT + '/game/assets/fonts/'
def canvas(w, h, scale, ox, oy, ss=3, lw=None, rot=0):
    c = Canvas(w, h, scale, ox, oy, ss, lw, MATS); c.close = 0
    if rot: c.base = M.at(ox*ss, oy*ss, rot, scale*ss)
    return c
def two(w, h, k, ox, oy, lw=None, ss_=3, rot=0): return [canvas(w, h, k, ox, oy, ss_, lw, rot) for i in (0, 1)]
def merge(cs, w=6, black=None):
    im = Image.new('RGBA', (cs[0].w, cs[0].h)) if black else cs[1].rgba(w=0); im.alpha_composite(cs[0].rgba(w=w, black=black)); return im
def put(sheet, im, x, y): sheet.paste(im, (int(x), int(y)), im)
def figure():
    """The hero alone on transparent ground, 900 px from the sole to the top of the hair."""
    k = .9625; cs = two(780, 960, k, -40, 16); hero(cs); im = merge(cs); n = np.asarray(cs[0].rgba())[..., 3]; ys = np.where(n.max(1) > 40)[0]; b = im.getbbox(); im = im.crop((b[0], ys[0], b[2], ys[-1]+1)); im.save(OUT + '/skip_c_figure.png'); print('figure', im.size); return im
def make():
    W, H = 1500, 1125; g2 = Image.new('RGB', (W*2, H*2), hexc('#cfe7ea')); d = ImageDraw.Draw(g2); X = lambda *q: [v*2 for v in q]; GY = 1052
    d.rectangle(X(0, 1012, W, H), fill=hexc('#b5d3d8')); d.ellipse(X(196, GY-20, 716, GY+16), fill=hexc('#8fb4bd'))
    fx, fy, fw, fh = 790, 176, 372, 396; d.rectangle(X(fx, fy, fx+fw, fy+fh), fill=INK)
    chips = ['coat', 'line', 'trou', 'cream', 'pearl', 'leath', 'skin', 'red', 'glow']
    for i, m in enumerate(chips):
        x = 790 + i*56; d.rectangle(X(x, 1034, x+48, 1078), fill=INK); d.rectangle(X(x+4, 1038, x+44, 1074), fill=hexc(MATS[m][1])); d.polygon(X(x+44, 1050, x+44, 1074, x+16, 1074), fill=hexc(MATS[m][2]))
    sh = g2.resize((W, H), Image.LANCZOS).convert('RGBA'); d = ImageDraw.Draw(sh); D = lambda k: ImageFont.truetype(FONT + 'SundertowDisplay.ttf', k); S = lambda k: ImageFont.truetype(FONT + 'Inter-SemiBold.otf', k)
    title = lambda t, x, y, k=30: d.text((x, y), t, font=D(k), fill=INK, anchor='ls'); note = lambda t, x, y, k=22, a='ls': d.text((x, y), t, font=S(k), fill=INK, anchor=a)
    title('SKIP C', 48, 96, 74); title('YOUR OWN: THE STAR THIEF', 392, 96, 44)
    im = figure(); put(sh, im, 46, GY - 900)
    # face
    k = 1.74; cs = two(fw-12, fh-12, k, -284*k, -36*k, lw=1.15); c = cs[0]; collar_back(c); head_back(c, HEAD); torso(c); strap(c); coat_far(c); coat_near(c); head(c, HEAD); collar(c); c.rimlight(2.2)
    bg = Image.new('RGBA', (fw-12, fh-12), hexc('#9fd0ea')); g = ImageDraw.Draw(bg); g.polygon([(0, 290), (fw, 90), (fw, fh), (0, fh)], fill=hexc('#7dbbe2')); bg.alpha_composite(c.rgba()); sh.paste(bg, (fx+6, fy+6))
    # black and small
    k = .345; cs = two(290, 330, k, -16, 4, lw=.46); hero(cs); put(sh, merge(cs, 4, INK), 1192, 172)
    s1 = im.resize((round(im.width*64/900), 64), Image.LANCZOS); put(sh, s1, 1214, 508); al = s1.getchannel('A'); gr = s1.convert('L').convert('RGBA'); gr.putalpha(al); put(sh, gr, 1300, 508); note('64 px', 1390, 562, 20)
    # action
    k = .562; cs = two(820, 680, k, 90, 190, lw=.60, rot=-13); ride(cs); q = merge(cs); q = q.crop(q.getbbox()); print('action', q.size); put(sh, q, 1452 - q.width, 620)
    title('FACE', 790, 162); title('IN BLACK', 1200, 162); title('THE BOOT LEAVES, SHE COMES ALONG', 790, 612, 26)
    note('The coat was a captain\'s. So was the ship.', 790, 1108, 21); note('The boot chose her.', 1240, 1108, 21)
    sh.convert('RGB').save(OUT + '/skip_c.png')

# ------------------------------------------------------------------ looking at one piece
def on_paper(im, bg='#cfe7ea'): p = Image.new('RGBA', im.size, hexc(bg)); p.alpha_composite(im); return p.convert('RGB')
def test(what):
    if what == 'head':
        c = canvas(820, 820, 1, 0, 0, 2, lw=2.0); T = M.at(400, 230, -7, 1.6)
        head_back(c, T); c.part('440,560! 450,480 580,490 620,560 630,800! 420,800!', 'skin', flat=True, sh=['400,520! 620,640! 640,460! 400,460!']); head(c, T, sys.argv[3] if len(sys.argv) > 3 else 'smirk'); on_paper(c.rgba()).save(WORK + '/head.png')
    if what == 'boot':
        cs = [canvas(900, 900, 1, 0, 0, 2, lw=2.2) for i in (0, 1)]; c, a = cs; T = M.at(440, 610, -12, 1.5); Ts = M.at(440, 610, -24, 1.5); ghost(a, T); jet(a, T @ M.at(-165, 72, 0, .8), .7)
        shaft(c, Ts); foot(c, T); im = a.rgba(w=0); im.alpha_composite(c.rgba()); on_paper(im).save(WORK + '/boot.png')
    if what in FIG:
        k = 1.0; cs = [canvas(900 if what == 'hero' else 1150, 960, 1, 0, 14, 2) for i in (0, 1)]; c, a = FIG[what](cs); im = a.rgba(w=0); im.alpha_composite(c.rgba()); on_paper(im).save(f'{WORK}/{what}.png'); b = c.rgba(black=INK); on_paper(b).resize((b.width//2, b.height//2), 1).save(f'{WORK}/{what}_black.png')
    if what == 'crops':
        k = 2.4; B = dict(face=(200, 0, 270, 300), hands=(560, 90, 230, 210), belt=(330, 380, 240, 230), chest=(220, 170, 320, 260), boot=(440, 610, 330, 310), near=(270, 600, 190, 320), arm=(200, 200, 230, 320))
        for n in sys.argv[3:]:
            x, y, w, h = B[n]; cs = [canvas(int(w*k), int(h*k), k, -x*k, -y*k, 2) for i in (0, 1)]; hero(cs); im = cs[1].rgba(w=0); im.alpha_composite(cs[0].rgba()); on_paper(im).save(f'{WORK}/crop_{n}.png')
if __name__ == '__main__':
    if len(sys.argv) == 1: make()
    if len(sys.argv) > 2: test(sys.argv[2])

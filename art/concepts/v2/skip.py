"""SKIP, the left boot: second round of concept art. Everything here is drawn by code (engine: skip_draw.py).
python3 art/concepts/v2/skip.py            -> out/concepts/v2/skip.png and skip_figure.png
python3 art/concepts/v2/skip.py test head  -> one piece, large, for looking (out/concepts/v2/work/)
Units: the figure is drawn in sheet pixels, about 840 tall, ground at y = 880. Head, hands and boot have their own larger local units."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from skip_draw import *
from PIL import ImageFont
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '../../..')); OUT = ROOT + '/out/concepts/v2'; WORK = OUT + '/work'
# material: highlight, lit, shade, deep, (rim)
MATS = {
 'ink': ['#1b1026']*4,
 'skin': ['#d99a68', '#ad6a42', '#7f4432', '#562a2c', '#b98a96'],
 'lip': ['#d98a6c', '#8f4336', '#702f2f', '#4c1f28'],
 'hair': ['#ff8d63', '#ea3b2a', '#a8152f', '#6d0e2f', '#e0708a'],
 'yel': ['#fff1ae', '#ffc928', '#e08c17', '#a4561c', '#ffe3a0'],
 'cream': ['#ffffff', '#fbf2de', '#cdbcc6', '#9886a5', '#e6f4fb'],
 'blue': ['#7fa9f2', '#2f5fb8', '#243f93', '#1a2560', '#7fb4ea'],
 'dark': ['#8579ad', '#4b4069', '#332a51', '#231b3b', '#7f8fc0'],
 'iron': ['#a2a3c4', '#535170', '#35324f', '#221d38', '#8fb0d6'],
 'steel': ['#f4f2ff', '#b7b3cf', '#7d789d', '#4c476c', '#bfe0f2'],
 'brass': ['#fff0b4', '#e6a93c', '#ab671f', '#6e3a1b'],
 'red': ['#ff9a78', '#e8392c', '#a5132f', '#6d0e2f'],
 'eye': ['#ffffff', '#fbf4ea', '#c9b2ba', '#8d7687'],
 'iris': ['#ffe07a', '#e39a1e', '#9a5312', '#4a210f'],
 'fire': ['#ffffff', '#b4e2ff', '#1c8dff', '#1463c9'],
 'line_s': ['#5a2a2b']*4, 'line_h': ['#7a0f2c']*4, 'line_y': ['#8f4a17']*4, 'line_c': ['#7d6a8c']*4, 'line_b': ['#141c4c']*4,
}
def lock(c, spine, T, mat='hair', w=2.4, r=None, strands=(), **kw):
    """A lock of hair: a band along a line, width at each point."""
    q = curve(spine, n=14); r = r or q[:, 2].max()*.5; f = c.part(stroke(q), mat, r=r, T=T, w=w, **kw)
    for s in strands: c.ink(s, 1.7, mat='line_h', T=T, clip=f, taper=(0, 0))
    return f

# ------------------------------------------------------------------ head. Local: crown y 0, chin y 257, looks to the right in three-quarter view. World scale .49
def head_back(c, T):
    f = c.part('60,40! 20,60 2,100 0,138 -12,168 -38,184! -8,190 10,180! 6,204 -10,228! 20,220 34,202! 34,224 24,248! 54,230 72,196 88,160! 110,80!', 'hair', T=T, r=20, soft=3, w=2.5, t1=.42, t2=-.2, th=2, sh=['30,90! 22,140 10,180! -10,230! 24,250! 100,200! 110,80!'], dk=['60,120! 44,170 34,204! 24,250! 100,200!'])
    strands(c, T, f, ['34,80 14,130 -4,170 -22,182', '46,100 28,150 10,190', '60,120 48,170 36,212'])
def head(c, T, mood='half'):
    face = '46,110 45,150 53,182 72,209 101,234 130,252 147,257 161,251 174,235 184,216 191,199 199,178 202,162 197,143 202,124 201,96 190,60 160,30 110,20 66,50'
    f = c.part(face, 'skin', flat=True, w=3, T=T, cast=(3, 9))
    S = lambda p, t=2: c.shade(p, t, clip=f, T=T)
    # planes: far side, under the brow, under the cheekbone, hair shadow
    S('206,150 195,172 188,186 185,202 180,214 178,228 170,242 158,254 156,264 190,262 210,230 214,170')
    S('40,96 74,122 100,104 140,112 170,100 206,118 210,60 100,0 30,40')
    S('40,172! 60,190 84,216 108,235 134,248 142,262! 90,250 46,214')
    # eye sockets
    S('136,128 146,140 142,156 134,150 124,136'); S('156,132 162,138 160,152 152,150')
    # near eye
    e1 = '87,147! 98,139 114,136 129,142 139,156! 126,162 108,163 95,157'; e2 = '161,155! 167,145 177,140 189,142 195,148! 189,157 178,161 168,159'
    for e, (ix, iy, rx, ry), up, crease in ((e1, (110, 149, 13.5, 14.5), '140,157,.5 129,143,1.3 114,136,2.0 98,138,2.1 86,146,1.6 75,143,.3', '134,137,.6 114,127,1 94,129,.7'), (e2, (174, 149, 10, 14), '160,156,.6 167,145,1.5 177,139.5,2.0 189,141,1.8 200,146,.4', '166,138,.6 178,133,1 190,134,.6')):
        g = c.part(e, 'eye', flat=True, w=0, T=T)
        el = lambda x, y, a, b: [(x + a*math.cos(t*math.pi/8), y + b*math.sin(t*math.pi/8), None, False) for t in range(16)]
        c.fill(el(ix, iy, rx+1.6, ry+1.6), 'ink', clip=g, T=T); c.fill(el(ix, iy, rx, ry), 'iris', 1, clip=g, T=T)
        c.fill([(ix-rx, iy-ry, None, True), (ix+rx, iy-ry, None, True), (ix+rx, iy-2, None, False), (ix, iy-5, None, False), (ix-rx, iy-2, None, False)], 'iris', 2, clip=c._mask_full(el(ix, iy, rx, ry), T) & g, T=T)
        c.fill(el(ix, iy+.5, rx*.42, ry*.46), 'ink', clip=g, T=T); c.fill(el(ix-rx*.38, iy-ry*.36, rx*.27, ry*.25), 'eye', 0, clip=g, T=T); c.fill(el(ix+rx*.35, iy+ry*.45, rx*.16, ry*.15), 'iris', 0, clip=g, T=T)
        c.shade([(q[0], q[1], None, q[3]) for q in P(e)][:5] + [(q[0], q[1]+5, None, False) for q in P(e)[1:4]][::-1], 2, clip=g, T=T)
        c.ink(up, 3.0, taper=None, T=T); c.ink(crease, 1.6, mat='line_s', T=T)
    c.ink('92,157 106,164.5 124,162.5', 1.6, mat='line_s', T=T); c.ink('170,160 179,162.5 189,158', 1.5, mat='line_s', T=T)
    c.ink('80,145 74,141', 2.0, T=T); c.ink('84,149 78,149', 1.6, T=T)
    # brows
    c.fill('142,126! 138,113 116,98 94,96 70,113! 94,104 114,109 135,127', 'hair', 3, T=T); c.fill('156,134! 158,125 178,120 194,120 206,126! 193,127 179,129 163,137', 'hair', 3, T=T)
    # nose
    S('165,140 168,158 182,184 186,192 178,199 168,196 174,186 166,168 159,150'); S('146,196 156,203 170,203 184,194 178,207 160,210 148,204')
    c.ink('176,166,.5 184,184,1 187,190,1.2 182,198,1 173,200,.5', 2.0, T=T); c.ink('150,187,.5 145,194,1.1 149,201,1.2 158,201,.6', 2.0, T=T); c.fill('172,178 178,186 176,190 170,186', 'skin', 0, T=T)
    # mouth
    if mood == 'grin':
        c.fill('126,205! 146,206 160,203 168,206 176,202 193,200! 190,226 176,244 160,249 144,242 134,226', 'lip', 2, T=T); c.fill('128,208! 146,213 162,213 176,210 191,204! 187,223 174,235 158,236 140,227', 'ink', 1, T=T); c.fill('131,210! 146,214 162,214 176,211 189,207! 186,217 171,222 152,222 138,218', 'eye', 0, T=T); c.fill('150,232 162,228 176,230 168,236 158,237', 'red', 3, T=T)
        c.fill('146,236 160,240 176,236 172,244 158,246', 'lip', 1, T=T); c.fill('156,240 166,241 172,239 164,243', 'lip', 0, T=T); c.ink('122,203,1 128,208,1.3 146,213,1 162,213.5,1 176,210,1 192,203,1 195,199,.6', 2.2, taper=None, T=T); c.ink('120,196 116,205 120,216', 1.7, mat='line_s', T=T)
    else: smirk(c, T, S)
    ear(c, T); hair_front(c, T)
def smirk(c, T, S):
    c.fill('131,212! 148,212 160,209 168,212 175,209 188,214! 174,221 160,222 144,219', 'lip', 2, T=T); c.fill('140,218 160,222 188,214 181,229 167,235 151,230', 'lip', 1, T=T); c.fill('156,226 166,227 174,225 166,230', 'lip', 0, T=T)
    c.ink('126,207,.9 134,214,1.3 146,219,1 160,221.5,1.1 172,220,.9 183,216,1.1 190,212,.6', 2.2, taper=None, T=T); c.ink('124,199 121,206 124,215', 1.6, mat='line_s', T=T); S('154,238 167,241 177,235 167,246')
def strands(c, T, f, ls, w=1.7):
    for q in ls: c.ink(q, w, mat='line_h', T=T, clip=f, taper=(.2, 0), cover=False)
def hair_front(c, T):
    """One wave that breaks forwards over the far side: she stops, the wind does not. Clumps with split tips, cut by herself."""
    H = dict(r=20, soft=3.2, T=T, w=2.5, t1=.42, t2=-.2, th=2)
    c.part('58,140! 62,118 76,102 104,88 150,80 196,92 206,104! 214,50 190,0 130,-20 70,0 40,60', 'hair', flat=True, T=T, w=2, dk=['0,-40! 260,-40! 260,160! 0,160!'])
    f = c.part('50,34! 54,-4 86,-40 138,-60 188,-56 226,-43 258,-50 290,-82! 286,-46 262,-24 236,-16! 276,-10 322,-30! 304,2 262,20 218,28 170,28 110,36!', 'hair', sh=['60,40! 86,6 132,-14 176,-14 150,-4! 200,-10 236,-4 214,2! 262,0 292,-12 322,-30! 304,16 220,50 110,50!'], dk=['100,40! 140,18 190,18 222,22 250,16 280,2 262,40 200,50!'], hi=['80,-20! 104,-40 140,-49 176,-46 150,-41! 158,-38 112,-32! 118,-27 92,-14!', '196,-42! 216,-34 236,-32 214,-29!'], **H)
    strands(c, T, f, ['70,18 104,-24 160,-38 214,-28 256,-36 280,-60', '86,22 128,-8 180,-12 232,2 270,-4 302,-20', '236,-16 212,-20 184,-32'])
    f = c.part('76,30! 116,14 168,16 206,38 238,48 272,44! 252,62 214,62! 236,76 246,100! 212,96 188,78! 190,96 182,114! 160,98 144,76! 140,92 128,112! 114,92 104,66!', 'hair', cast=(2, 9), sh=['80,40! 120,38 150,48 134,46! 164,52 192,66 176,62! 206,72 246,100! 200,120! 120,120! 100,70!', '210,50! 240,55 272,44! 252,66! 214,66!'], dk=['100,70! 120,72 134,84 128,112!', '150,78! 168,84 182,114!'], hi=['104,26! 136,20 166,23 188,32 160,29! 166,34 132,29!'], **H)
    strands(c, T, f, ['92,34 140,26 190,46 222,62', '98,44 140,46 176,66 190,78', '100,54 124,62 142,76', '214,62 200,56 184,44'])
    f = c.part('92,20! 54,16 22,46 10,92 14,132 2,152! 28,148 40,126 46,136! 50,108 60,88 62,112 58,140 64,170! 74,138 80,104 96,72 108,40!', 'hair', cast=(1, 5), sh=['100,30! 78,44 58,72 46,104 50,84! 38,108 40,130 46,140! 70,180! 110,60!', '10,100! 20,126 12,146 0,156!'], dk=['104,50! 84,80 74,120 64,172! 62,120 70,90!'], hi=['60,28! 38,42 26,66 40,52! 38,62 30,84! 48,58 66,38!'], **H)
    strands(c, T, f, ['88,28 48,48 28,88 28,128', '96,34 64,60 48,98 45,130', '98,48 76,78 66,120'])
def ear(c, T):
    g = c.part('58,134 42,128 30,140 32,162 42,184 54,188 60,172', 'skin', flat=True, w=2.4, T=T); c.shade('54,142 42,140 40,156 50,174 56,170 50,158', 2, clip=g, T=T); c.ink('54,140 42,138 37,148 42,164', 1.6, mat='line_s', T=T)
    c.part('42,186! 50,186! 52,212! 47,217! 41,212!', 'brass', r=4, w=2, T=T)

# ------------------------------------------------------------------ the giant's left boot. Local: ankle bolt 0,0, sole y 160, toe to the right. World scale .5
def disc(x, y, a, b=None, n=20, rot=0): b = b or a; c, s_ = math.cos(math.radians(rot)), math.sin(math.radians(rot)); return [(x + a*math.cos(t*2*math.pi/n)*c - b*math.sin(t*2*math.pi/n)*s_, y + a*math.cos(t*2*math.pi/n)*s_ + b*math.sin(t*2*math.pi/n)*c, None, False) for t in range(n)]
def moved(p, dx, dy): return [(q[0]+dx, q[1]+dy, q[2], q[3]) for q in P(p)]
def chip(c, T, p, f, mat='yel'):
    """Enamel broken away down to the dark iron: a light edge on the lower right, dark on the upper left."""
    c.fill(moved(p, 2.6, 2.6), mat, 0, clip=f, T=T); c.fill(p, 'iron', 1, clip=f, T=T); c.fill(moved(p, -2.2, -2.2), 'iron', 1, clip=c._mask_full(p, T) & f, T=T); c.shade([q for q in P(p)], 2, clip=c._mask_full(p, T) & ~c._mask_full(moved(p, 3.4, 3.4), T) & f, T=T)
def bolt(c, T, x, y, r, turn=-28):
    c.part(disc(x, y, r), 'brass', r=r*.5, w=2.4, T=T, t1=.55, t2=.2, th=.93); a, b = math.cos(math.radians(turn)), math.sin(math.radians(turn)); h, k = r*.62, r*.16
    q = lambda u, v: (x + u*a - v*b, y + u*b + v*a, None, True); c.fill([q(-h, -k), q(h, -k), q(h, k), q(-h, k)], 'brass', 3, T=T); c.fill([q(-h, k*.4), q(h, k*.4), q(h, k), q(-h, k)], 'brass', 0, T=T)
def shaft(c, T, lace=True):
    c.part('-60,14! -64,-60 -74,-140 -84,-204! 40,-214! 62,-206! 60,-140 56,-70 64,6! 20,36 -30,36', 'iron', r=20, T=T, w=2.6, cast=(3, 6))
    # tongue, padded, stands up above the cuff
    c.part('22,-30! 20,-120 12,-210 18,-246! 44,-258 74,-250! 78,-210 68,-140 60,-70 70,-14!', 'blue', r=16, T=T, folds=[('16,-226 46,-234 76,-226', 8, -5), ('18,-170 44,-176 74,-172', 7, -4)], w=2.4)
    c.ink('24,-240 46,-248 68,-242', 1.4, mat='line_b', T=T)
    # piston in the line of the heel tendon
    c.part('-76,20! -84,-60! -72,-62! -62,18!', 'iron', r=5, T=T, w=2, lit=['-80,-60! -76,-60! -68,18! -72,20!'], hi=['-79,-50! -77,-50! -71,10! -73,10!'])
    c.part('-94,-44! -106,-150! -80,-154! -68,-48!', 'iron', r=12, T=T, w=2.4, t1=.45, th=.94); c.ink('-97,-66 -84,-64 -71,-68', 2, taper=None, T=T); c.ink('-104,-134 -92,-132 -79,-137', 2, taper=None, T=T)
    # side plate
    f = c.part('-52,-24! -58,-96 -68,-190! -30,-198 20,-200! 28,-120 26,-36! 4,-46 -26,-42', 'yel', r=16, T=T, w=2.6, cast=(3, 4), t1=.46, t2=.05, th=2, hi=['-58,-180! -50,-182! -42,-100 -40,-60! -46,-58! -50,-100!'], sh=['28,-200! 18,-200 16,-120 14,-40 30,-30! 40,-120!'])
    g = c.part('-56,-158! 0,-164! 4,-116! -49,-106!', 'cream', r=5, T=T, w=1.8, t1=.4, clip=f); c.fill('-38,-152! -26,-153! -22,-127! -8,-129! -7,-118! -33,-114!', 'iron', 2, T=T); c.ink('-46,-92 -20,-96 20,-98', 1.6, mat='line_y', T=T, taper=None, clip=f); c.ink('-36,-62 -20,-80,.5', 1.5, mat='line_y', T=T); c.ink('-26,-58 -14,-72,.5', 1.2, mat='line_y', T=T)
    for p in ('-70,-196! -44,-196! -38,-186! -50,-180! -52,-170! -66,-168!', '28,-60! 14,-58! 18,-46! 4,-44! 10,-30! 30,-30!', '16,-134! 8,-130! 14,-122! 24,-122!'): chip(c, T, p, f)
    # cuff
    c.part('-94,-186! -98,-206 -94,-222! -40,-216 20,-218 40,-224! 42,-206 34,-190! -30,-180', 'dark', r=12, T=T, w=2.6, cast=(1, 5), folds=[('-60,-220 -58,-200 -60,-182', 6, -3), ('-20,-218 -18,-200 -20,-180', 6, -3)])
    c.part('-104,-222! -90,-250! -74,-250! -70,-218!', 'red', r=5, T=T, w=2.2)
    for i in range(4):
        y = -56 - i*38; h = 2 + i*2
        c.part(disc(20 - i*2.6, y + 12, 7), 'iron', r=4, T=T, w=1.8); c.cord(f'{18-i*2.6},{y+12} {40-i*2},{y-2} {68+h},{y-10}', 'red', 9, w=2, T=T, cast=(0, 3), t1=.5)
def foot(c, T, fire=True):
    # rocket in the heel
    c.part('-88,84! -116,80 -150,64! -164,96 -162,134 -148,160! -118,150 -88,150!', 'iron', r=22, T=T, w=2.6, t1=.46, th=.95); c.ink('-116,80 -124,114 -118,150', 2.2, taper=None, T=T); c.ink('-134,72 -143,112 -134,154', 1.8, taper=None, T=T)
    c.part(disc(-154, 112, 11, 47, rot=-3), 'fire' if fire else 'iron', flat=True, T=T, w=2.2, sh=[] if fire else [disc(-154, 112, 11, 47)])
    if fire: c.fill(disc(-153, 114, 6, 32), 'fire', 0, T=T)
    # chassis
    c.part('-78,-34 -96,20 -100,110! 206,100! 214,64 196,34 150,14 104,-6 76,-24 62,-46 0,-58', 'iron', r=20, T=T, w=2.6, cast=(2, 4))
    # tongue over the instep
    c.part('40,-50! 70,-44 88,-24 116,-8 148,6! 140,40! 60,30!', 'blue', r=12, T=T, w=2.2)
    # outsole
    c.part('-102,112! 40,116 150,106 212,90! 222,112 212,142 190,162! 48,162! 40,150 8,150! 0,162! -100,162! -108,138', 'iron', r=9, T=T, w=2.6, t1=.52, th=.97, sh=['-110,140! 40,142 150,136 222,120! 212,142 190,162! -100,162!'])
    for x in (-78, -56, -34, -12, 66, 88, 110, 132, 154, 176): c.fill(f'{x},{144 if x < 150 else 138}! {x+8},{144 if x < 150 else 138}! {x+10},164! {x+2},164!', 'ink', 1, T=T)
    c.part('-102,96! 40,102 150,92 210,78! 216,94 150,108 40,118 -104,114!', 'cream', r=5, T=T, w=2, t1=.42)
    # pipe from the piston to the rocket
    c.cord('-84,-40 -104,-10 -120,34 -126,84', 'steel', 11, w=2.2, T=T); c.part('-116,18! -128,22! -124,40! -110,36!', 'iron', r=4, T=T, w=1.8)
    # heel plate, quarter, toe cap
    f = c.part('-100,96! -102,46 -92,6 -74,-14! -50,2 -36,34 -38,98!', 'yel', r=18, T=T, w=2.6, th=2, t1=.44, t2=0, hi=['-92,60! -90,20 -78,0! -72,6! -82,30 -84,70!'], sh=['-60,-2! -46,30 -48,100! -30,100! -30,20!'])
    chip(c, T, '-104,98! -104,72! -92,76! -94,84! -80,88! -76,100!', f)
    f = c.part('-28,98! -22,60 6,44 32,36 60,8 84,-4! 104,8 128,20! 132,60 142,92! 40,104', 'yel', r=16, T=T, w=2.6, cast=(2, 3), th=2, t1=.44, t2=0, hi=['-6,70! 14,56 38,48 66,22! 72,26! 44,56 18,66 2,80!'], sh=['-26,98! 40,88 142,78! 150,100! 40,110!'])
    for p in ('144,94! 130,92! 126,78! 112,84! 104,98! 120,104!', '30,34! 44,24! 48,34! 58,34! 48,46! 36,46!'): chip(c, T, p, f)
    f = c.part('152,92! 140,56 138,22! 168,28 200,44 216,70 212,80! 184,88', 'yel', r=26, T=T, w=2.6, cast=(-1, 3), th=2, t1=.40, t2=-.1, hi=['150,32! 172,38 190,48 176,46! 180,52 158,44!'], sh=['150,96! 176,80 214,64! 230,90!'])
    for p in ('216,70! 206,66! 204,74! 192,74! 190,86! 214,84!', '138,24! 150,30! 146,38! 152,46! 140,52!'): chip(c, T, p, f)
    for i in range(3):
        x, y = 72 + i*24, 10 + i*9; c.part(disc(x-8, y+16, 7), 'iron', r=4, T=T, w=1.8); c.cord(f'{x-8},{y+16} {x+12},{y-2} {x+22},{y-24}', 'red', 9, w=2, T=T, cast=(0, 3), t1=.5)
    c.part(disc(0, 0, 38), 'iron', r=9, T=T, w=2.6, cast=(3, 4)); c.part(disc(0, 0, 29), 'iron', flat=True, w=1.6, T=T, sh=[disc(0, 0, 29)]); bolt(c, T, 0, 0, 23)
def tongues(c, T, spines, layers=((1.22, 3), (1.0, 2), (.60, 1), (.26, 0))):
    """Drawn fire: bent tapering tongues, flat layers inside each other, no blur."""
    Q = [curve(p, n=14) for p in spines]
    for k, tone in layers:
        for q in Q:
            r = q.copy(); n = len(r); t = np.linspace(0, 1, n); r[:, 2] *= k; m = max(4, int(n*(1.0 if k >= 1 else .55 + .45*k))); r = r[:m].copy(); r[:, 2] *= np.clip((1 - np.linspace(0, 1, m))*4, 0, 1)**.8 if k < 1 else 1; c.fill(stroke(r), 'fire', tone, T=T)
def flames(c, T):
    """The jet out of the heel. On its own canvas: it is not part of the outline."""
    core = '-120,112,84 -220,108,112 -330,112,92 -440,84,46 -520,104,20 -600,84,0'
    """The jet out of the heel. On its own canvas: it is not part of the outline."""
    tongues(c, T, ['-190,88,50 -262,46,66 -330,50,44 -396,-6,18 -410,-50,0', '-190,132,56 -290,168,64 -390,158,42 -470,184,16 -530,176,0', core, '-430,20,2 -470,30,24 -520,16,14 -552,-16,0'], ((1.22, 3), (1.0, 2)))
    tongues(c, T, ['-200,84,40 -262,50,50 -330,48,28 -380,10,0', '-200,134,50 -290,164,46 -380,160,24 -430,176,0', core], ((.62, 1),)); tongues(c, T, [core], ((.27, 0),))

def ghost(c, T):
    """The low aura that licks round the boot: a few tongues that lean back."""
    tongues(c, T, ['-60,60,90 -128,0,76 -150,-80,46 -206,-140,16 -226,-190,0', '-40,-60,90 -110,-130,70 -112,-210,44 -160,-276,14 -166,-320,0', '10,-140,90 -8,-230,64 30,-290,36 14,-350,12 34,-392,0', '40,-100,90 96,-190,56 92,-250,32 124,-300,10 122,-336,0', '150,60,110 220,10,60 222,-50,34 256,-96,12 254,-130,0', '180,110,80 260,100,44 300,64,22 342,58,0'], ((1.16, 2), (.62, 1)))

# ------------------------------------------------------------------ hands. Local: wrist at 0,0, about 110 long. World scale .5
def fist_palm(c, T, rope=None):
    """Closed round the lace, seen from the finger side. Points to the right, thumb on top."""
    K = dict(T=T, w=2.2, soft=2, t1=.46, t2=0)
    c.part('-16,-25! 16,-40 50,-50 84,-42 98,0 84,42 44,50 12,38 -16,26!', 'dark', r=16, **K)
    if rope: rope()
    for i, (p, nail) in enumerate((('44,-51 70,-57 96,-50 107,-36 99,-25 70,-26 42,-24 35,-37', '40,-46 50,-48 52,-34 41,-32 37,-39'), ('36,-26 70,-30 103,-27 114,-12 105,1 72,1 38,1 28,-12', '33,-20 45,-22 46,-6 34,-5 30,-12'),
                      ('37,0 70,-1 101,1 110,13 101,25 70,25 41,23 31,11', '35,4 47,3 48,18 37,18 33,11'), ('44,24 68,24 91,25 98,36 89,47 66,48 48,45 40,34', '44,29 54,28 55,41 45,40 42,34'))):
        f = c.part(p, 'skin', r=11, **K); c.fill(nail, 'skin', 0, clip=f, T=T); c.fill('92,-70! 130,-70! 130,60! 88,60! 92,0', 'dark', 1 if i < 2 else 2, clip=f, T=T); c.ink('92,-60 95,0 88,56', 1.4, taper=None, clip=f, T=T)
    f = c.part('0,-28 22,-54 50,-66 78,-60 98,-46 98,-33 84,-31 58,-40 40,-30 22,-8 4,-6', 'skin', r=13, cast=(1, 5), **K); c.fill('-20,-80! 44,-80! 50,-52 46,-30! 20,10! -20,10!', 'dark', 1, clip=f, T=T); c.ink('46,-70 51,-52 45,-32', 1.5, taper=None, clip=f, T=T); c.fill('84,-54 96,-46 95,-38 84,-40 80,-48', 'skin', 0, clip=f, T=T)
    c.shade('-20,-14! 10,-16 28,-30 44,-34! 40,-28! 22,-6 0,0!', 2, clip=f, T=T)
    c.part('-22,-27! -8,-31! -8,31! -22,28!', 'red', r=5, T=T, w=2)
def hand_open(c, T):
    """Spread, palm to us. Points to the right, thumb on top."""
    K = dict(T=T, w=2.2, soft=2, t1=.46, t2=0)
    def finger(x, y, r, l, b=9.5, bend=8):
        F = T @ M.at(x, y, r); f = c.part(f'-10,{-b} {l*.40},{-b*.92} {l*.52},{-b} {l*.80},{-b*.74+bend*.4} {l},{bend} {l*.82},{b*.80+bend*.6} {l*.50},{b} -10,{b}', 'skin', r=b, **{**K, 'T': F}); c.fill(f'-20,-20! {l*.30},-20! {l*.34},0 {l*.30},20! -20,20!', 'dark', 1, clip=f, T=F); c.ink(f'{l*.30},{-b} {l*.34},0 {l*.30},{b}', 1.5, taper=None, clip=f, T=F); c.ink(f'{l*.56},{-b*.6} {l*.59},0', 1.3, mat='line_s', T=F)
    finger(44, 26, 34, 46, 8, -6); finger(56, 10, 14, 58, 9.5, -5); finger(60, -8, -4, 62, 10, 4); finger(54, -24, -22, 56, 9.5, 6)
    pm = c.part('-16,-22! 14,-32 44,-36 62,-30 66,-8 62,14 50,34 30,36 10,30 -16,22!', 'dark', r=15, cast=(1, 4), **K)
    c.shade('60,-30! 66,-8 62,14 50,34 30,36! 44,16 50,-4 48,-22!', 2, T=T, clip=pm); c.ink('52,-24 34,-14 26,6 28,26', 1.6, T=T); c.ink('60,6 48,4 36,-4', 1.4, T=T)
    F = T @ M.at(12, -22, -58); f = c.part('-14,-12 14,-13 32,-10 50,-8 58,2 48,10 28,12 -10,16', 'skin', r=11, **{**K, 'T': F}); c.fill('-20,-20! 24,-20! 28,0 24,24! -20,24!', 'dark', 1, clip=f, T=F); c.ink('24,-14 28,0 24,14', 1.5, taper=None, clip=f, T=F)
    c.part('-25,-25! -11,-29! -11,29! -25,26!', 'red', r=5, T=T, w=2)
def hand_hang(c, T, rope=None):
    """Hangs down, back of the hand to us, holds a coil. Thumb on the right."""
    K = dict(T=T, w=2.2, soft=2, t1=.46, t2=0)
    if rope: rope()
    for p, k in (('-38,58 -24,64 -21,86 -25,102 -36,104 -43,90 -44,74', '-42,84 -32,86 -22,83'), ('-24,66 -7,70 -5,98 -10,115 -23,116 -29,100 -28,82', '-28,94 -17,97 -6,94'), ('-7,70 11,70 14,98 9,118 -5,121 -11,104 -10,84', '-10,98 2,101 13,97'), ('10,66 29,60 34,84 33,106 22,115 11,106 10,86', '11,92 22,94 33,89')):
        f = c.part(p, 'skin', r=9, **K); c.ink(k, 1.5, mat='line_s', T=T, clip=f)
    f = c.part('-22,-14! -31,16 -42,52 -44,68! -34,74 -24,70! -22,80 -8,82 -5,75! -2,84 12,82 13,74! 18,78 30,74 33,64! 32,36 23,-14!', 'dark', r=16, cast=(1, 4), **K)
    c.ink('-30,56 -24,36 -18,20', 1.5, T=T); c.ink('-8,64 -7,42 -5,26', 1.5, T=T); c.ink('12,62 10,42 6,26', 1.5, T=T)
    f = c.part('20,2 36,20 47,44 49,68 43,86 33,84 31,66 26,46 16,32', 'skin', r=10, cast=(-3, 3), **K); c.fill('0,-10! 60,-10! 60,40! 30,50! 0,60!', 'dark', 1, clip=f, T=T); c.ink('24,52 38,46 50,40', 1.5, taper=None, clip=f, T=T); c.fill('38,70 47,68 45,82 38,83', 'skin', 0, clip=f, T=T)
    c.part('-25,-16! 26,-16! 25,-2! -26,-1!', 'red', r=5, T=T, w=2)

# ------------------------------------------------------------------ the hero picture: she keeps the boot on a short lead
def knee(c, x, y, rot, sc=1):
    T = M.at(x, y, rot, sc); c.part('-30,-10! 0,-6 30,-12! 31,8! 0,14 -31,10!', 'dark', r=6, T=T, w=2)
    c.part('-24,-30! 0,-37 23,-31! 28,-4 20,24! 2,35! -18,25! -28,-3', 'blue', r=9, T=T, w=2.6, cast=(2, 4), t1=.5, t2=.1, sh=['4,-37! 26,-32! 32,-2 22,26! 2,36! 8,6!'], lit=['-22,-28! 0,-34 4,-36! 8,4 2,30! -16,22 -25,-3!'], hi=['-19,-25! -4,-30! -2,-26! -16,-20! -20,-6!'])
    c.ink('-24,-3 6,3 27,-4', 1.7, T=T, mat='line_b')
REST = dict(pel=(405, 440), neck=(384, 206), nH=(366, 440), nK=(350, 640), nA=(345, 830), fH=(442, 452), fK=(558, 622), fA=(630, 786), nS=(304, 246), nE=(254, 364), nW=(254, 482), fS=(455, 216), fE=(532, 332), fW=(634, 352))
C = dict(t1=.47, t2=-.02, th=2)
ang = lambda p, q: math.degrees(math.atan2(q[1]-p[1], q[0]-p[0]))
ss = lambda t: np.clip(t, 0, 1)**2*(3 - 2*np.clip(t, 0, 1))
def bone(a, b, a2, b2, wide=1.0):
    """Map that brings bone a-b onto a2-b2: turn, and stretch only along the bone."""
    r, r2 = math.radians(ang(a, b)), math.radians(ang(a2, b2)); k = math.dist(a2, b2)/math.dist(a, b); R = lambda t: np.array([[math.cos(t), -math.sin(t)], [math.sin(t), math.cos(t)]])
    A = R(r2) @ np.diag([k, wide]) @ R(-r); return lambda p: (p[:, :2] - np.array(a)) @ A.T + np.array(a2)
class Pose:
    """Joints in figure units. What is not given stays as in REST. Every part of the drawing follows its bones."""
    def __init__(s, **k):
        s.o = dict(pelrot=0, chest=0, head=0, boot=-18, shoe=0, nhand=4, fhand=6, scale=1, mood='half'); s.o.update(k); J = dict(REST); pv = np.array(REST['pel'], float); s.T0 = M.at(*k.get('pel', REST['pel']), s.o['pelrot']) @ M.at(*-pv)
        s.up = s.T0 @ M.at(*pv, s.o['chest']) @ M.at(*-pv); nk = np.array(REST['neck'], float); s.hd = M.at(*nk, s.o['head']) @ M.at(*-nk)
        for n in ('nH', 'fH'): J[n] = tuple(s.T0([J[n]])[0])
        for n, d in (('nS', 7), ('fS', -6)): J[n] = tuple(s.up([(J[n][0] + d, J[n][1] + 2)])[0])
        for n in J:
            if n in k and n not in ('nH', 'fH', 'nS', 'fS'): J[n] = k[n]
        s.J = J
    def body(s, p):
        """Hips stay, the chest turns over them, the head turns on the neck."""
        k = ss((455 - p[:, 1])/150)[:, None]; h = ss((214 - p[:, 1])/44)[:, None]; q = p[:, :2]*(1-h) + s.hd(p[:, :2])*h; return np.column_stack([s.T0(q)*(1-k) + s.up(q)*k, p[:, 2:]])
    def chain(s, a, b, c, root, w=26, rw=30, wide=1.0):
        A, B, D = (np.array(REST[n], float) for n in (a, b, c)); f1, f2 = bone(A, B, s.J[a], s.J[b], wide), bone(B, D, s.J[b], s.J[c], wide); u1, u2 = (B-A)/math.dist(A, B), (D-B)/math.dist(B, D); u = (u1+u2)/np.hypot(*(u1+u2))
        def g(p):
            q = p[:, :2]; k = ss(((q-B) @ u)/(2*w) + .5)[:, None]; r = f1(q)*(1-k) + f2(q)*k
            if root is not None: h = ss(((q-A) @ u1)/(2*rw) + .5)[:, None]; r = root(q)*(1-h) + r*h
            return np.column_stack([r, p[:, 2:]])
        return g
    near_leg = property(lambda s: s.chain('nH', 'nK', 'nA', s.T0)); far_leg = property(lambda s: s.chain('fH', 'fK', 'fA', s.T0)); near_arm = property(lambda s: s.chain('nS', 'nE', 'nW', s.shoulder(7), rw=24, wide=.9)); far_arm = property(lambda s: s.chain('fS', 'fE', 'fW', s.shoulder(-6), rw=24, wide=.9))
    def shoulder(s, d): return lambda q: s.up(q + np.array([d, 2.]))
    def pad(s, side):
        a, b = REST[side + 'S'], REST[side + 'E']; r = (ang(s.J[side + 'S'], s.J[side + 'E']) - ang(a, b) + 180) % 360 - 180; b0 = s.o['pelrot'] + s.o['chest']; r = b0 + (r - b0)*.5; return M.at(*s.J[side + 'S'], r) @ M.at(-a[0], -a[1])
    def hand(s, side): e, w = s.J[side + 'E'], s.J[side + 'W']; return M.at(*w, s.o[side + 'hand'] + ang(e, w) - ang(REST[side + 'E'], REST[side + 'W']), .5)
    def boot(s, sc=.45): k, a = s.J['fK'], s.J['fA']; r = ang(k, a) - 90; return M.at(*a, r, sc), M.at(*a, s.o['boot'], sc)

def collar_back(c): c.part('342,190! 370,176 412,173 440,182! 446,220 396,236 340,226', 'cream', flat=True, sh=['330,170! 450,170! 450,240! 330,240!'], dk=['350,196 390,184 436,190 440,230 344,230'])
def shoe_front(c, T):
    """The flat shoe, turned out towards us. Local: ankle at 0,0."""
    q = T @ M.at(-345, -830); K = dict(T=q); c.part('328,812 322,832 326,850 364,852 366,830 362,812', 'red', r=8, **K); c.part('324,836! 316,846 298,856 283,866 280,876! 300,886 340,886 368,880! 371,862 368,838! 346,848', 'blue', r=12, **C, **K); c.ink('330,850 318,856 306,866', 1.6, mat='line_b', **K); c.ink('352,850 356,864 354,878', 1.6, mat='line_b', **K)
    c.part('279,870! 300,880 336,881 370,872! 371,885! 340,891 296,891 279,884!', 'cream', r=4, **K)
def shoe_side(c, T):
    """The flat shoe from the side, toe to the right."""
    c.part('-19,-22 -21,4 20,6 19,-22', 'red', r=8, T=T); c.part('-24,2! -27,20 -26,40! 40,44 84,42! 84,30 66,20 40,12 22,-2! 0,8', 'blue', r=12, T=T, **C); c.ink('22,0 30,14 26,40', 1.6, mat='line_b', T=T); c.ink('-14,8 -12,24 -16,40', 1.6, mat='line_b', T=T); c.part('-29,37! 20,42 86,38! 85,52! -28,52!', 'cream', r=4, T=T)
def sock(c, T):
    """Boot off: red sock, cream heel and toe."""
    f = c.part('-20,-70! -20,-20 -26,14 -20,38 6,42 50,42 82,38 90,26 76,14 46,6 24,-12 20,-40 21,-70!', 'red', r=16, T=T, **C, folds=[('-20,-6,.3 0,-2 22,-14,.3', 7, -5), ('24,6 34,22 32,40', 5, -3)]); c.fill('66,0! 100,0! 100,50! 62,50! 58,28', 'cream', 1, clip=f, T=T); c.shade('60,34! 100,30! 100,50! 60,50!', 2, clip=f, T=T); c.fill('-40,10! -14,14 -2,30 -4,50! -40,50!', 'cream', 1, clip=f, T=T); c.ink('66,8 58,28 62,44', 1.6, T=T, taper=None); c.ink('-24,12 -8,20 -4,42', 1.6, T=T, taper=None); c.part('-23,-74! 24,-74! 23,-60! -22,-60!', 'cream', r=4, T=T, w=2)
def near_leg(c):
    leg = c.part('328,390! 316,420 311,456 311,505 317,560 323,604 321,640 316,668 311,704 313,740 321,790 325,826! 345,831 365,826! 367,790 376,742 380,706 376,672 377,640 380,606 390,560 402,510 408,476! 430,392!', 'cream', r=30, soft=3.2, **C,
        folds=[('404,474,.4 372,470 332,452,.3', 9, -5), ('404,482,.4 378,494 350,500,.2', 8, -5), ('326,664,.3 346,672 372,664,.5', 7, -4), ('320,784,.3 342,790 366,780,.5', 6, -3), ('324,820 346,826 366,818', 6, -4)])
    c.fill('300,380! 330,380! 326,440 324,500 330,560 336,600! 300,600!', 'blue', 2, clip=leg); c.ink('331,386 326,440 324,500 330,560 336,604', 1.6, taper=None, clip=leg)
    for i in range(4): c.ink(f'334,{566+i*10} 356,{571+i*10} 392,{562+i*10}', 1.7, mat='line_c', clip=leg)
    c.ink('338,424 356,448 362,474', 2.0, mat='line_c', clip=leg); c.part('319,790! 344,797 368,789! 369,804! 344,811 321,804!', 'blue', r=5, w=2.2, cast=(1, 3)); c.part('330,792! 346,795! 346,810! 331,808!', 'iron', r=3, w=1.8); c.ink('346,668 344,720 346,788', 1.5, mat='line_c')
    knee(c, 350, 640, 2)
def far_leg(c, bare=False):
    """With the boot on, the shaft hides the ankle. bare = the trouser leg ends in a strap over the sock."""
    low = '586,742! 620,724!' if not bare else '580,740 604,796! 644,780! 622,722'
    leg = c.part(f'396,398! 398,440 404,478! 432,522 466,568 500,614 522,642 540,670 560,706 {low} 612,692 602,660 594,628 582,596 556,548 528,498 502,448 482,404!', 'cream', r=30, soft=3.2, cast=(-3, 6), **C,
        folds=[('406,470,.4 440,462 486,440,.3', 9, -5), ('410,486,.4 446,488 486,474,.2', 8, -5), ('440,530,.3 470,520 496,500,.1', 7, -3), ('540,664 566,664 600,644,.5', 7, -4)])
    c.fill('470,400! 500,440 530,494 562,548 590,600! 640,600! 520,400!', 'blue', 1, clip=leg); c.fill('484,400! 512,446 540,498 574,556 596,604! 640,600! 520,400!', 'blue', 2, clip=leg); c.ink('474,402 498,440 528,494 560,548 586,602', 1.6, taper=None, clip=leg)
    for i in range(4): c.ink(f'{474+i*7},{576+i*9} {510+i*7},{562+i*9} {552+i*7},{534+i*9}', 1.7, mat='line_c', clip=leg)
    knee(c, 560, 624, -30)
def torso(c):
    """Shirt, belt, neck, open cropped jacket."""
    c.part('356,214! 346,260 343,304 353,346 343,374 329,398! 400,412 484,404! 468,374 452,346 464,300 472,214!', 'blue', r=36, soft=3, **C, folds=[('346,344,.3 380,356 420,352,.2', 8, -4), ('350,366,.3 390,378 440,372,.2', 7, -4), ('460,340,.3 440,352 416,350,.2', 7, -3)])
    f = c.part('326,382! 400,402 484,396! 490,419! 402,427 319,406!', 'dark', r=7, cast=(0, 6)); c.ink('324,400 402,419 488,411', 1.3, mat='line_c', taper=None, clip=f)
    c.part('404,396! 440,396! 443,430! 407,431!', 'iron', r=6, w=2.4, cast=(2, 3)); c.part('412,404! 433,404! 435,422! 414,423!', 'dark', r=3, w=1.8); c.part('428,407! 452,406! 453,419! 428,420!', 'iron', r=4, w=1.8)
    c.part('340,392! 374,402! 372,442! 356,448 336,438!', 'dark', r=7, cast=(2, 5)); c.part('338,390! 376,400! 375,420! 354,421! 336,412!', 'dark', r=5, w=2.2, t1=.4); c.part('352,412! 360,414! 359,424! 351,422!', 'red', r=2, w=1.6)
    c.part('369,150! 371,188 354,210 374,240 402,246 430,232 422,206 408,188 408,150!', 'skin', r=14, t1=.42); c.ink('380,202 387,216 394,226', 1.5, mat='line_s'); c.ink('406,200 404,214 401,226', 1.5, mat='line_s')
    c.part('364,217! 380,223 400,226 416,222 428,215! 440,270! 356,270!', 'blue', r=8); c.ink('362,229 380,235 402,238 428,231', 1.6, mat='line_b')
    c.part('420,214! 444,206 468,216 478,250 476,300 472,338! 454,346 438,350! 434,310 424,262!', 'yel', r=18, cast=(-5, 7), **C, folds=[('474,262,.3 456,272 440,270,.2', 7, -4)]); c.part('437,334! 456,330 476,321! 475,344! 456,350 439,354!', 'blue', r=5, w=2.2)
    c.part('376,212! 346,214 314,228 301,254 304,296 308,330 302,354! 342,366 386,370! 392,330 390,290 386,250!', 'yel', r=26, soft=2.4, cast=(5, 8), **C, folds=[('302,270,.3 322,284 350,286,.1', 9, -5), ('304,296,.3 330,304 352,300,.1', 8, -4)])
    f = c.part('305,336! 342,350 390,354! 386,374! 340,369 300,358!', 'blue', r=6, w=2.2)
    for i in range(9): c.ink(f'{311+i*8.8},{342+i*1.6} {308+i*8.8},{360+i*1.4}', 1.3, mat='line_b', clip=f, taper=None)
    c.ink('380,250 384,300 385,350', 1.5, mat='line_y', taper=None)
    for i in range(9): c.ink(f'{429.5+i*1.1:.1f},{272+i*8} {435+i*1.0:.1f},{271+i*8}', 1.6, taper=None)
    c.part('318,302! 362,310! 361,318! 317,310!', 'cream', r=2, w=1.8, cast=(0, 3)); c.part('354,308! 362,309! 363,326! 356,328! 352,322!', 'red', r=2, w=1.6)
def collar(c):
    c.part('436,166! 452,186 456,214 444,236 428,262! 414,238! 426,214 434,192!', 'yel', r=9, cast=(-3, 6), **C); c.part('436,166! 434,192 426,214 412,238! 424,272! 430,262! 424,240! 436,216 443,192!', 'cream', r=3, w=2, t1=.4)
    c.part('344,170! 328,192 324,220 338,246 368,274 386,292! 392,250! 374,218 358,196!', 'yel', r=11, cast=(4, 7), **C); c.part('344,170! 358,192 376,214 398,246! 388,304! 380,290! 384,252! 366,222 350,200!', 'cream', r=4, w=2, t1=.4, cast=(3, 5))
    c.ink('334,206 344,236 372,264', 1.5, mat='line_y'); c.ink('447,196 446,220 434,240', 1.5, mat='line_y'); c.part('376,284! 388,288! 387,304! 380,310! 374,302!', 'red', r=2, w=1.8)
def far_arm(c):
    c.part('586,330! 610,335 634,338! 632,366! 606,369 582,366!', 'skin', r=12)
    c.part('440,206 460,203 480,214 500,242 514,262! 522,268 536,290! 546,296 562,314 584,322! 574,364! 548,366 530,358! 520,358 500,342! 494,334 476,304 460,278 446,250', 'yel', r=17, cast=(-2, 9), **C, folds=[('498,340,.4 520,322 540,294,.1', 9, -8), ('520,356,.4 538,336 560,316,.1', 10, -8), ('470,296,.3 492,284 512,262,.1', 8, -6), ('452,250,.2 470,262 496,248,.1', 6, -3)])
    c.part('573,313! 602,322! 593,374! 564,367!', 'cream', r=6, cast=(4, 4)); c.ink('582,318 574,369', 1.3, mat='line_c', taper=None); c.fill('594,320! 602,322! 593,374! 585,372!', 'blue', 1)
def near_arm(c):
    c.part('237,416! 236,444 241,474! 268,476! 277,446 279,418!', 'skin', r=13)
    c.part('322,216 296,221 276,240 262,272 252,298! 248,306 236,336 226,352! 226,362 224,378! 229,386 232,416! 279,420! 284,394 288,376! 292,366 296,346! 304,322 318,286 332,248', 'yel', r=19, cast=(4, 6), **C, folds=[('226,354,.3 252,368 290,350,.2', 10, -9), ('225,378,.3 252,390 286,374,.3', 10, -8), ('250,302,.3 276,312 304,304,.1', 8, -6), ('236,336,.2 262,342 296,330,.1', 7, -5), ('268,262,.1 292,282 318,280,.1', 7, -4)])
    c.part('225,402! 254,411 283,406! 285,430! 254,437 225,427!', 'cream', r=6, cast=(2, 5)); c.ink('227,413 256,422 284,417', 1.3, mat='line_c', taper=None); c.fill('225,421! 254,430 285,424! 285,431! 254,438 225,428!', 'blue', 1)
def far_pad(c):
    pad = c.part('440,204! 462,200! 484,214! 500,240! 494,254! 474,236! 452,232!', 'cream', r=5, w=2.2, cast=(-1, 6), t1=.44); c.ink('446,216 468,220 492,246', 1.4, mat='line_c', clip=pad, taper=None)
def near_pad(c):
    pad = c.part('328,212! 296,217! 272,238! 260,268! 270,280! 292,256! 326,244!', 'cream', r=6, w=2.2, cast=(1, 6), t1=.44); c.ink('266,262 286,240 326,228', 1.4, mat='line_c', clip=pad, taper=None)
def arm(c, p, side): f = side == 'f'; c.G = p.far_arm if f else p.near_arm; (far_arm if f else near_arm)(c); c.G = p.pad(side); (far_pad if f else near_pad)(c); c.G = None
LACE = 6.5
def lace(c, pts, tip=False, w=LACE):
    c.cord(pts, 'red', w, w=2.2)
    if tip: q = curve(pts); r = ang(q[-3], q[-1]) - 90; c.part('-4,-2! 4,-2! 4,14! 0,18! -4,14!', 'brass', r=2, w=1.8, T=M.at(q[-1][0], q[-1][1], r, w/LACE))
def hero(cs=None):
    """She keeps the boot on a short lead: it wants to run, she does not."""
    c, a = cs or (canvas(900, 900, 1, 0, 0, 3), canvas(900, 900, 1, 0, 0, 3))
    p = Pose(pel=(388, 446), pelrot=-3, chest=-12, head=16, nK=(362, 646), nA=(345, 830), fK=(592, 540), fA=(664, 706), nE=(190, 370), nW=(186, 490), fE=(470, 332), fW=(584, 326), boot=-13, fhand=4, nhand=2)
    Ts, Tb = p.boot(); nz = Tb([[-150, 112]])[0]; flames(a, M.at(nz[0], nz[1], -20, .45) @ M.at(150, -112)); ghost(a, Tb); J = p.J; hx, hy = p.hand('f')([[62, 30]])[0]; tx, ty = p.hand('f')([[34, 30]])[0]; nx, ny = J['nW']
    lace(c, f'{tx:.0f},{ty:.0f} {tx-2:.0f},{ty+60:.0f} 574,440 500,470 400,456 310,484 {nx+14:.0f},{ny+40:.0f}')
    c.G = p.body; collar_back(c); c.G = None; shoe_front(c, M.at(*J['nA'])); c.G = p.near_leg; near_leg(c); c.G = p.far_leg; far_leg(c); c.G = None; shaft(c, Ts); foot(c, Tb)
    c.G = p.body; torso(c); T = M.at(325, 46, 0, .49); head_back(c, T); head(c, T); collar(c)
    arm(c, p, 'f'); bx, by = Tb([[104, -12]])[0]; lace(c, f'{hx:.0f},{hy:.0f} {(hx+bx)/2-2:.0f},{(hy+by)/2:.0f} {bx:.0f},{by:.0f}'); c.part(disc(bx, by, 7), 'iron', r=3, w=2); fist_palm(c, p.hand('f'))
    Tn = p.hand('n'); O = Tn @ M.at(0, 0, 0, 2) @ M.at(-254, -482)
    def coil():
        for q in ('262,506 238,520 214,560 216,610 240,634 268,620 282,580 276,530 266,508', '258,508 240,530 226,570 234,604 254,612 272,590 276,550 268,508', '262,508 250,540 246,580 262,592 284,560 284,530 268,508'): c.cord(q, 'red', LACE, w=2.2, T=O)
        c.cord('256,512 226,540 200,580 190,622', 'red', LACE, w=2.2, T=O); c.part('-4,-2! 4,-2! 4,14! 0,18! -4,14!', 'brass', r=2, w=1.8, T=O @ M.at(190, 622, 14))
    arm(c, p, 'n'); hand_hang(c, Tn, coil)
    c.rimlight(); return c, a

def body_up(c, p, mood):
    c.G = p.body; torso(c); T = M.at(325, 46, 0, .49); head_back(c, T); head(c, T, mood); collar(c); c.G = None
def stone(cs=None):
    """Skipping Stone: she rides the boot like a board, one hand on the lace."""
    c, a = cs or (canvas(1000, 900, 1, 0, 0, 3), canvas(1000, 900, 1, 0, 0, 3))
    p = Pose(pel=(420, 520), pelrot=-6, chest=-12, head=14, nK=(420, 716), nA=(262, 744), fK=(600, 604), fA=(640, 782), nE=(206, 316), nW=(110, 238), fE=(560, 420), fW=(664, 396), boot=-6, nhand=0, fhand=12)
    Ts, Tb = p.boot(); flames(a, Tb); ghost(a, Tb); J = p.J
    c.G = p.body; collar_back(c); c.G = p.near_leg; near_leg(c); c.G = None; shoe_side(c, M.at(J['nA'][0], J['nA'][1], 74))
    c.G = p.far_leg; far_leg(c); c.G = None; shaft(c, Ts); foot(c, Tb); body_up(c, p, 'grin')
    hx, hy = p.hand('f')([[62, 34]])[0]; bx, by = Tb([[112, -10]])[0]; arm(c, p, 'f'); lace(c, f'{hx:.0f},{hy:.0f} {(hx+bx)/2+8:.0f},{(hy+by)/2:.0f} {bx:.0f},{by:.0f}'); c.part(disc(bx, by, 7), 'iron', r=3, w=2)
    tx, ty = p.hand('f')([[36, 34]])[0]; lace(c, f'{tx:.0f},{ty:.0f} {tx-20:.0f},{ty+70:.0f} {tx-70:.0f},{ty+80:.0f} {tx-104:.0f},{ty+130:.0f}', True); fist_palm(c, p.hand('f'))
    arm(c, p, 'n'); w = J['nW']; hand_open(c, M.at(*w, ang(J['nE'], w), .5, sy=-.5)); c.rimlight(); return c, a
def rocket(cs=None):
    """Rocket Heel: the heel lifts her in a high arc, she only steers."""
    c, a = cs or (canvas(1000, 1000, 1, 60, 60, 3), canvas(1000, 1000, 1, 60, 60, 3))
    p = Pose(pel=(410, 430), pelrot=-4, chest=-2, head=6, nK=(540, 566), nA=(392, 690), fK=(590, 512), fA=(742, 604), nE=(196, 330), nW=(96, 268), fE=(560, 226), fW=(610, 118), boot=-44, nhand=0, fhand=0)
    Ts, Tb = p.boot(); nz = Tb([[-150, 112]])[0]; flames(a, M.at(nz[0], nz[1], -52, .62) @ M.at(150, -112)); ghost(a, Tb); J = p.J; bx, by = Tb([[104, -16]])[0]
    lace(c, f'{bx:.0f},{by:.0f} {bx+34:.0f},{by-74:.0f} {bx-10:.0f},{by-130:.0f} {bx-62:.0f},{by-120:.0f} {bx-84:.0f},{by-170:.0f} {bx-60:.0f},{by-214:.0f}', True)
    c.G = p.body; collar_back(c); arm(c, p, 'f'); fist_palm(c, p.hand('f')); c.G = p.far_leg; far_leg(c); c.G = None; shaft(c, Ts); foot(c, Tb)
    c.G = p.near_leg; near_leg(c); c.G = None; shoe_side(c, M.at(J['nA'][0], J['nA'][1], 62)); body_up(c, p, 'grin')
    arm(c, p, 'n'); w = J['nW']; hand_open(c, M.at(*w, ang(J['nE'], w), .5, sy=-.5)); c.rimlight(); return c, a
def run(cs=None, anchor=None):
    """Free of the boot: long steps in one shoe and one sock. The lace runs back to where the boot lies."""
    c, a = cs or (canvas(1000, 900, 1, 0, 0, 3), canvas(1000, 900, 1, 0, 0, 3))
    p = Pose(pel=(430, 430), pelrot=10, chest=12, head=-12, fK=(400, 640), fA=(236, 706), nK=(556, 556), nA=(588, 742), nE=(262, 312), nW=(180, 398), fE=(650, 330), fW=(732, 248), nhand=20, fhand=0)
    J = p.J; w = J['nW']
    if anchor: lace(c, f'{w[0]+8:.0f},{w[1]+22:.0f} {w[0]-60:.0f},{w[1]+190:.0f} {(w[0]*.4+anchor[0]*.6):.0f},{anchor[1]+20:.0f} {anchor[0]:.0f},{anchor[1]:.0f}')
    c.G = p.body; collar_back(c); arm(c, p, 'f'); fist_palm(c, p.hand('f'))
    c.G = p.far_leg; far_leg(c, True); c.G = None; sock(c, M.at(J['fA'][0], J['fA'][1], 66))
    c.G = p.near_leg; near_leg(c); c.G = None; shoe_side(c, M.at(J['nA'][0], J['nA'][1], -20)); body_up(c, p, 'grin')
    arm(c, p, 'n'); hand_hang(c, p.hand('n')); c.rimlight(); return c, a
def big(cs=None):
    """Go Big: only the boot grows, 2.5 times, for one kick."""
    c, a = cs or (canvas(1200, 1000, 1, 60, 60, 3), canvas(1200, 1000, 1, 60, 60, 3))
    p = Pose(pel=(372, 450), pelrot=-10, chest=-20, head=22, nK=(352, 648), nA=(345, 830), fK=(576, 420), fA=(752, 366), nE=(178, 356), nW=(96, 286), fE=(420, 330), fW=(500, 260), boot=-104, nhand=0, fhand=0)
    Ts, Tb = p.boot(1.125); ghost(a, Tb); flames(a, Tb); J = p.J
    c.G = p.body; collar_back(c); c.G = None; shoe_front(c, M.at(*J['nA'])); c.G = p.near_leg; near_leg(c); c.G = p.far_leg; far_leg(c); c.G = None; body_up(c, p, 'grin')
    shaft(c, Ts); foot(c, Tb); arm(c, p, 'f'); fist_palm(c, p.hand('f'))
    arm(c, p, 'n'); w = J['nW']; hand_open(c, M.at(*w, ang(J['nE'], w), .5, sy=-.5)); c.rimlight(); return c, a
FIG = dict(hero=hero, rocket=rocket, stone=stone, run=run, big=big)

# ------------------------------------------------------------------ the sheet
FONT = ROOT + '/game/assets/fonts/'
def place(sheet, cs, x, y, w=6, black=None):
    im = Image.new('RGBA', (cs[0].w, cs[0].h)) if black else cs[1].rgba(w=0); im.alpha_composite(cs[0].rgba(w=w, black=black)); sheet.alpha_composite(im, (int(x), int(y))) if x >= 0 and y >= 0 else sheet.paste(im, (int(x), int(y)), im); return im
def two(w, h, k, ox, oy, lw=None, ss_=3): return [canvas(w, h, k, ox, oy, ss_, lw) for i in (0, 1)]
def make():
    W, H = 1800, 1125; big2 = Image.new('RGB', (W*2, H*2), hexc('#cfe7ea')); d = ImageDraw.Draw(big2); ink = INK
    X = lambda *q: [v*2 for v in q]
    d.rectangle(X(0, 1010, W, H), fill=hexc('#b5d3d8')); d.ellipse(X(230, 984, 800, 1022), fill=hexc('#8fb4bd'))
    # platform for the kit panel
    fy = 938; d.polygon(X(900, fy, 1340, fy, 1340, fy+20, 1320, fy+34, 900, fy+34), fill=ink); d.polygon(X(906, fy+6, 1334, fy+6, 1334, fy+18, 1317, fy+29, 906, fy+29), fill=hexc('#e9d8b4')); d.rectangle(X(906, fy+6, 1334, fy+11), fill=hexc('#fbf2de')); d.rectangle(X(906, fy+18, 1330, fy+21), fill=hexc('#e6a93c'))
    # frame of the close-up
    fx0, fy0, fw, fh = 900, 232, 344, 352; d.rectangle(X(fx0, fy0, fx0+fw, fy0+fh), fill=ink)
    chips = [('yel', 'Sun'), ('cream', 'Cream'), ('red', 'Tomato'), ('blue', 'Blue'), ('skin', 'Brown'), ('iron', 'Iron'), ('brass', 'Brass'), ('fire', 'Aura')]
    for i, (m, n) in enumerate(chips):
        x = 900 + i*92; d.rectangle(X(x-3, 1026, x+79, 1087), fill=ink); a_, b_ = (1, 2) if m != 'fire' else (2, 1); d.rectangle(X(x+3, 1032, x+73, 1081), fill=hexc(MATS[m][a_])); d.polygon(X(x+73, 1050, x+73, 1081, x+30, 1081), fill=hexc(MATS[m][b_]))
    sh = big2.resize((W, H), Image.LANCZOS).convert('RGBA'); d = ImageDraw.Draw(sh); D = lambda k: ImageFont.truetype(FONT + 'SundertowDisplay.ttf', k); S = lambda k: ImageFont.truetype(FONT + 'Inter-SemiBold.otf', k)
    title = lambda t, x, y, k=36: d.text((x, y), t, font=D(k), fill=ink, anchor='ls'); note = lambda t, x, y, k=22, a='ls': d.text((x, y), t, font=S(k), fill=ink, anchor=a)
    # hero
    k = .955; cs = two(900, 900, k, 10, 20); hero(cs); place(sh, cs, 62, 134)
    # face
    k = 1.62; cs = two(fw-12, fh-12, k, -266*k, -3*k, lw=1.05); cs[0].G = None; c = cs[0]; T = M.at(325, 46, 0, .49); collar_back(c); torso(c); head_back(c, T); head(c, T); collar(c); c.rimlight(2.2)
    bg = Image.new('RGBA', (fw-12, fh-12), hexc('#9fd0ea')); g = ImageDraw.Draw(bg); g.polygon([(0, 250), (fw, 60), (fw, fh), (0, fh)], fill=hexc('#7dbbe2')); bg.alpha_composite(c.rgba()); sh.paste(bg, (fx0+6, fy0+6))
    # action
    k = .372; cs = two(330, 372, k, -8, 12, lw=.6); rocket(cs); place(sh, cs, 1268, 222)
    # black
    k = .262; cs = two(204, 250, k, -22, 2, lw=.5); hero(cs); place(sh, cs, 1594, 240, w=3, black=INK); q = Image.new('RGBA', (204, 250)); q.alpha_composite(cs[0].rgba(w=3, black=INK)); q = q.crop(q.getbbox()); q = q.resize((round(q.width*64/q.height), 64), Image.LANCZOS); sh.alpha_composite(q, (1640, 512)); note('64 px', 1706, 574, 21)
    # kit
    k = .362; cs = two(460, 300, k, 118, 0, lw=.58); q = M.at(-240, 740, 0, .45); an = tuple(q([[102, -16]])[0]); run(cs, an); shaft(cs[0], q); foot(cs[0], q); ghost(cs[1], q); place(sh, cs, 900, fy - (740 + 162*.45)*k + 1)
    # go big
    k = .325; cs = two(440, 350, k, 0, 14, lw=.58); big(cs); place(sh, cs, 1368, 634)
    title('SKIP', 60, 112, 92); note('The left boot. Hero, acrobat, light weight. Concept drawing, not a game model.', 64, 152, 27)
    title('CLOSE UP', 900, 215); title('ROCKET HEEL', 1284, 215); title('IN BLACK', 1612, 215); title('BOOT OFF: FASTER', 900, 636); title('GO BIG: THE BOOT', 1390, 636)
    note('The lace brings it home.', 900, 1000); note('For one kick: 2.5 times the boot.', 1390, 1000)
    note('The boot wants to run. She decides when.', 64, 1056, 24); note('The right boot is still out there somewhere.', 64, 1090, 24)
    for i, (m, n) in enumerate(chips): note(n, 900 + i*92 + 38, 1110, 21, 'ms')
    sh.convert('RGB').save(OUT + '/skip.png')
def figure():
    """The hero alone, 40 px per game unit: 16 units = 640 px for her standing straight (846 drawing units from sole to crown)."""
    k = 640/846; cs = two(760, 760, k, 20, 30); hero(cs); im = cs[1].rgba(w=0); im.alpha_composite(cs[0].rgba()); b = im.getbbox(); im.crop((b[0]-8, b[1]-8, b[2]+8, b[3]+8)).save(OUT + '/skip_figure.png'); print('figure', im.crop(b).size)

# ------------------------------------------------------------------ looking at one piece
def canvas(w, h, scale, ox, oy, ss=3, lw=None): return Canvas(w, h, scale, ox, oy, ss, lw, MATS)
def on_paper(im, bg='#cfe7ea'): p = Image.new('RGBA', im.size, hexc(bg)); p.alpha_composite(im); return p.convert('RGB')
def test(what):
    os.makedirs(WORK, exist_ok=True)
    if what == 'head':
        c = canvas(760, 760, 1, 0, 0, 3, lw=2.2); T = M.at(150, 170, 0, 1.75)
        head_back(c, T); c.part('150,560! 160,480 300,470 330,560 340,640! 130,640!', 'skin', flat=True); head(c, T); on_paper(c.rgba()).save(WORK + '/head.png')
    if what in FIG:
        c, a = FIG[what](); im = a.rgba(w=0); im.alpha_composite(c.rgba()); on_paper(im).save(f'{WORK}/{what}_paper.png'); b = c.rgba(black=INK); on_paper(b).resize((b.width//2, b.height//2), 1).save(f'{WORK}/{what}_black.png')
    if what == 'crops':
        k = 2.4
        for n, x, y, w, h in (('face', 230, 5, 210, 230), ('hands', 90, 440, 170, 230), ('hand2', 480, 250, 200, 140), ('part', 540, 500, 280, 310), ('waist', 260, 190, 240, 270)):
            if len(sys.argv) > 3 and n not in sys.argv[3:]: continue
            cs = [canvas(int(w*k), int(h*k), k, -x*k, -y*k, 2) for i in (0, 1)]; hero(cs); im = cs[1].rgba(w=0); im.alpha_composite(cs[0].rgba()); on_paper(im).save(f'{WORK}/crop_{n}.png')
    if what == 'boot':
        c = canvas(900, 900, 1, 0, 0, 3, lw=2.2); T = M.at(430, 560, -18, 1.5); Ts = M.at(430, 560, -24.3, 1.5); a = canvas(900, 900, 1, 0, 0, 3, lw=2.2); flames(a, T)
        im = a.rgba(w=0); shaft(c, Ts); foot(c, T); im.alpha_composite(c.rgba()); on_paper(im).save(WORK + '/boot.png')
if __name__ == '__main__':
    if len(sys.argv) == 1: make(); figure()
    if len(sys.argv) > 2 and sys.argv[1] == 'test': test(sys.argv[2])

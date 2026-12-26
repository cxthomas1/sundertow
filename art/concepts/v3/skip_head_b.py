"""SKIP, new head, way B: the quiet girl of the cast. Clean planes, large calm eyes, soft tapered locks in a rhythm of large, small, tiny.
Everything is drawn by our own code. The ink engine and the body come from skip.py and are only called, not changed.
python3 art/concepts/v3/skip_head_b.py             -> out/concepts/v3/skip_head_b.png
python3 art/concepts/v3/skip_head_b.py test X ...  -> pieces to look at, in $SKIP_B_WORK (or a temp folder)
For skip.py: MATS.update(MATS_B); hair_back -> back(c, T, wind); neck after collar() -> neck(c); face + hair_tails + hair_front -> head(c, T, mood, wind); HEAD -> HEAD_B.
Head units: top of the skull y 0, chin y 300, face turned 20 degrees to the right, eyes on you."""
import os, sys, math, tempfile
import numpy as np
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import skip as S

# highlight, lit, shade, deep, back light
MATS_B = {
 'skin': ['#fff4ec', '#fbdbc9', '#e7aea2', '#c07f82', '#f3d6da'],
 'hairb': ['#fffdf2', '#f8eac6', '#e0c69f', '#bf9c7c', '#f3ead8'],
 'hl': ['#7a5a49']*4, 'hl2': ['#b2946c']*4,
 'browb': ['#b8977a', '#a8845f', '#8c6950', '#6f5043'],
 'lash': ['#5a3a40', '#3b2430', '#2a1826', '#1b1026'],
 'sline': ['#b86f6c']*4, 'mline': ['#96545a']*4,
 'lipb': ['#f7d3c8', '#e8aca1', '#d5918b', '#9c5860'],
 'mouth': ['#d98a8c', '#c06c72', '#6e2f42', '#4c1f34'],
 'blush': ['#f9d1c2', '#f9d1c2', '#e5a69c', '#c07f82'],
 'freckb': ['#e0a68c']*4,
 'white': ['#ffffff', '#fdf8f4', '#d9ccd6', '#a898ac'],
 'irisb': ['#dfe9d8', '#a9bfab', '#728f88', '#3d5057'],
}
HEAD_B = None
def mats(c):
    """The canvas learns the colours of this head."""
    c.mats = {**c.mats, **MATS_B}
    for k in MATS_B:
        if k not in c.names: c.names.append(k)

# ------------------------------------------------------------------ locks
def ribbon(sp, n=16):
    q = S.curve(sp, n=n); d = np.gradient(q[:, :2], axis=0); l = np.hypot(*d.T)+1e-9; nx, ny = -d[:, 1]/l, d[:, 0]/l; return q, np.column_stack([nx, ny])
def side(q, n, a): return np.column_stack([q[:, 0] + n[:, 0]*q[:, 2]/2*a, q[:, 1] + n[:, 1]*q[:, 2]/2*a])
def lock(c, T, sp, t0=.3, ts=None, dark=1, sw=.42, cast=(3, 7), w=1.9, tone=1, clip=None):
    """One soft lock. sp = spine 'x,y,width'. t0 = where its lines begin, ts = where its shade begins (above that it melts into the hair).
    dark = side in shade (+1 = right hand when it falls), sw = share of the width in shade. The line is thin on the lit side and full on the dark side."""
    q, n = ribbon(sp); N = len(q); t = np.linspace(0, 1, N); ts = t0+.08 if ts is None else ts; ease = lambda a, l: (lambda r: r*r*(3-2*r))(np.clip((t - a)/l, 0, 1)); i0, i1 = int(t0*N), int(ts*N)
    if cast: c.shade(np.vstack([side(q, n, 1)[i0:], side(q, n, -1)[i0:][::-1]]) + np.array(cast), 2, T=T, clip=clip)
    c.fill(np.vstack([side(q, n, 1), side(q, n, -1)[::-1]]), 'hairb', tone, T=T, clip=clip)
    if sw:
        g = ease(ts, .3)*np.clip((1.0 - t)/.10, .25, 1); a = -dark
        c.fill(np.vstack([side(q, n, a)[i1:], np.column_stack([q[:, 0] + n[:, 0]*q[:, 2]/2*a*(1 - 2*sw*g), q[:, 1] + n[:, 1]*q[:, 2]/2*a*(1 - 2*sw*g)])[i1:][::-1]]), 'hairb', min(3, tone+1), T=T, clip=clip)
    for a in (dark, -dark):
        r = ease(t0 if a == -dark else t0+.10, .34); e = np.column_stack([side(q, n, a), np.maximum(r*(.5 + .5*np.sin(t*math.pi))*(1.0 if a == -dark else .62), .02)])
        c.ink(e[i0:], w, taper=None, mat='hl', T=T, clip=clip)
def strand(c, T, sp, w=6, tone=1):
    """A single fine lock, almost only line."""
    q, n = ribbon(sp); c.ink(np.column_stack([q[:, :2], q[:, 2]]), w*.62, taper=None, mat='hl', T=T); c.fill(S.stroke(np.column_stack([q[:, :2], q[:, 2]*w*.42])), 'hairb', tone, T=T)
def flow(c, T, sp, w=1.5, mat='hl2', clip=None): c.ink(sp, w, taper=(0, 0), mat=mat, T=T, clip=clip, cover=False)

# ------------------------------------------------------------------ face
FACE = '60,96 60,150 63,194 71,222 88,250 113,275 140,292 158,299 171,300 186,295 204,277 221,251 234,223 240.5,200 238,180 240,160 242,132 236,88 212,44 168,18 108,28 70,60'
def face(c, T, mood='calm'):
    op = mood != 'calm'; f = c.part([(x, y + max(0, y-236)/64*(7 if op else 0), w_, k_) for x, y, w_, k_ in S.P(FACE)], 'skin', flat=True, w=2.4, T=T, cast=(2, 14), open=['0,60! 92,60! 88,222! 0,222!'])
    Z = lambda p, t=2: c.shade(p, t, clip=f, T=T)
    # one gentle shadow: the far cheek and under the lower lip; the hair adds its own
    Z('250,150! 239,168 236,186 236,204 230,228 216,254 198,276 180,291 168,296! 180,310! 260,280!')
    BR = {'calm': 0, 'attack': 1, 'hit': 2}[mood]
    c.fill('70,208 88,202.5 108,204.5 120,211 108,218 90,220 74,216', 'blush', 1, clip=f, T=T); c.fill('209,210 218,204 232,203 246,206 240,214 226,217.5 214,215.5', 'blush', 1, clip=f, T=T); c.fill('166,216 172,209 181,207 189,212 190,221 180,225 170,223', 'blush', 1, clip=f, T=T)
    # nose: the shadow under the tip, nothing else
    c.fill('171,226! 177,229.5 184,229 190,223! 188.5,230 181,234 174,231.5!', 'skin', 2, clip=f, T=T); c.ink('172,227.5,.4 176,230.5,1 182,230.5,.5', 1.5, mat='sline', T=T); c.fill('180,214! 184.5,217 185,221.5 181,220!', 'skin', 0, clip=f, T=T)
    for x, y, r in ((103, 207, 1.5), (113, 213, 1.7), (125, 208, 1.4), (212, 209, 1.4)): c.fill(S.disc(x, y, r, r*.85, 8), 'freckb', clip=f, T=T)
    EYES[mood](c, T, f, Z); MOUTH[mood](c, T, f, Z); return f
def eye(c, T, f, shape, iris, lash, crease=None, low=None, pup=1.0, dy=0):
    ix, iy, rx, ry = iris; g = c.part(shape, 'white', flat=True, w=0, T=T)
    c.shade([(ix-60, iy-60, None, True), (ix+60, iy-60, None, True), (ix+60, iy-ry*.40, None, True), (ix, iy-ry*.46, None, False), (ix-60, iy-ry*.40, None, True)], 2, clip=g, T=T)
    c.fill(S.disc(ix, iy, rx+1.5, ry+1.5, 32), 'irisb', 3, clip=g, T=T); d = c._mask_full(S.disc(ix, iy, rx, ry, 32), T) & g
    c.fill(S.disc(ix, iy, rx, ry, 32), 'irisb', 2, clip=g, T=T); c.fill(S.disc(ix, iy+ry*.62, rx*1.02, ry*.78, 28), 'irisb', 1, clip=d, T=T); c.fill(S.disc(ix, iy+ry*.86, rx*.62, ry*.34, 24), 'irisb', 0, clip=d, T=T)
    c.fill(S.disc(ix, iy+dy, rx*.45*pup, ry*.45*pup, 20), 'lash', 3, clip=g, T=T)
    c.fill(S.disc(ix-rx*.40, iy-ry*.34, rx*.30, ry*.24, 16), 'white', 0, clip=g, T=T); c.fill(S.disc(ix+rx*.42, iy+ry*.40, rx*.15, ry*.12, 12), 'white', 0, clip=d, T=T)
    c.fill(lash, 'lash', 2, T=T)
    if crease: c.ink(crease, 1.5, mat='sline', T=T, clip=f)
    if low: c.ink(low, 1.5, mat='sline', T=T, clip=f)
def eyes_calm(c, T, f, Z):
    eye(c, T, f, '98,175! 104,165 115,159.5 128,159.5 141,165.5 151,177! 144,184.5 132,188.5 117,188.5 104,183.5', (122.5, 171.5, 14.5, 18),
        '152.5,178.5! 142,167 128,161.6 115,161.8 105,167.5 100,176 97.5,178! 95,174 87,172.5! 93.5,170 97,165.5! 104,158.5 115,154.5 129,155 143,163!',
        '141,154,.4 129,149,1 115,149,1 102,155,.4', '105,185.5,.3 113,190,1 124,191,.8 134,190,.3')
    eye(c, T, f, '191,177! 197,166 207,160 218,160 227,165.5 232,174! 228,183 219,188 207,188 197,184', (208, 171.5, 12.5, 18),
        '190,178.5! 195,165 206,155.8 219,155 229,161.3 233.5,169! 238,169! 235,173 233,177! 229.5,168.5 219,162.6 208,162.4 198,168!',
        '200,153.5,.4 209,148.5,1 219,148.5,1 228,153.5,.4', '202,188,.3 211,190.5,.9 221,189.5,.3')
    brow(c, T, '86,141! 100,136.5 120,135 140,137.5 151,140.5! 150,145 138,142.5 120,140.5 101,141!'); brow(c, T, '193,140! 205,136 219,134.8 231,137.5 238,142! 230,141 219,140 206,141 194,144.5!')
def brow(c, T, p): c.fill(p, 'browb', 1, T=T)
def mouth_calm(c, T, f, Z):
    c.fill('149,250! 159,245 169,241.5 175,243.4 181,241.4 189,244.6 197,249.4! 188,252.5 175,254 162,253!', 'lipb', 2, clip=f, T=T)
    c.fill('153,252! 164,253.5 175,254 186,252.8 194,250.8! 190,259 183,264.5 173,265.6 162,262.4!', 'lipb', 1, clip=f, T=T); c.fill('165,258! 173,259.6 181,258.2 176,262.4 169,261.6!', 'lipb', 0, clip=f, T=T)
    c.ink('147,247.6,.5 151,250.6,1 162,252.6,1 175,254,1.15 187,252.4,.9 198,249.6,.4', 1.6, taper=None, mat='mline', T=T)
    Z('163,270.5! 173,273 183,269.5! 177,275 168,274.8!')
EYES = dict(calm=eyes_calm); MOUTH = dict(calm=mouth_calm)
def eyes_attack(c, T, f, Z):
    eye(c, T, f, '98,174.5! 105,167.5 116,163.5 129,164.5 142,170 151,178! 143,184.5 131,187.5 117,187 104,183', (124, 172.5, 14, 17),
        '153,180! 142,172 129,166.6 115,166 105.5,170.3 100.5,176.5 97.5,178.5! 94.5,174 87,172! 94,169.4 98,165.4! 105,160.8 115,158.4 129,159 144,166.4!',
        None, '105,185,.3 113,189.3,1 124,190.3,.8 134,189,.3')
    eye(c, T, f, '191,178! 197,170 207,164.5 218,163.5 227,167.5 232,174.5! 228,183 219,187 207,187 197,184', (209, 172.5, 12, 17),
        '189,180! 195,168.4 206,160.4 219,158.4 229.5,163.4 233.5,169.5! 238,169.5! 235,173.5 233,177! 229.5,170.5 219,166 208,166.8 198,171.5!',
        None, '202,187.3,.3 211,189.8,.9 221,188.7,.3')
    brow(c, T, '84,144! 100,140.5 120,142 140,147.5 152,153.5! 150,158 137,152.5 119,147.4 100,145.2!'); brow(c, T, '192,153! 204,146.5 218,141.8 231,140.2 239,142.5! 230,145 219,147 206,151.5 194,157.5!')
def mouth_attack(c, T, f, Z):
    """Open, the upper row of teeth is one clean shape."""
    c.fill('147,246! 159,240.5 169,238.2 175,239.8 181,238 190,240.4 200,245!  198,262 188,274.5 174,278.5 160,274.5 151,262!', 'lipb', 2, clip=f, T=T); c.fill('153,264! 162,271 174,274 187,271 196,263! 190,274 175,279.5 159,274.5!', 'lipb', 1, clip=f, T=T)
    M = '151,247.5! 162,244.6 175,245.6 188,244.2 196.5,246.6! 195,259 186,268.5 174,271.5 162,268.5 154,259'; m = c.fill(M, 'mouth', 2, clip=f, T=T); g = c._mask_full(S.P(M), T) & f
    c.fill('156,264! 166,258.5 178,258 192,262! 186,274! 160,274!', 'mouth', 1, clip=g, T=T); c.fill('146,240! 200,240! 196,251.6! 186,253.2 174,254 162,253.6 153.5,252.4!', 'white', 1, clip=g, T=T)
    q = S.P(M); c.ink([*q, q[0]], 1.5, taper=None, mat='mline', T=T); Z('162,283! 174,286 185,282! 178,288.5 168,288!')
def eyes_hit(c, T, f, Z):
    """Both eyes pressed shut, the inner ends of the brows go up."""
    c.fill('90,163.5! 100,170 113,174.6 128,176 141,174.4 154,169.5! 143,179 128,181.6 112,180 99,174.4!', 'lash', 2, T=T); c.ink('98,175,.9 92,177.5,.2', 2.2, mat='lash', tone=2, taper=None, T=T); c.ink('106,179,.9 101,183.5,.2', 2.2, mat='lash', tone=2, taper=None, T=T)
    c.ink('102,164,.3 116,168.4,1 134,168.6,1 147,165,.3', 1.5, mat='sline', T=T, clip=f); c.ink('112,186,.3 124,188,.9 137,186,.3', 1.5, mat='sline', T=T, clip=f); c.ink('157,166,.3 160,171,1 159,176,.3', 1.5, mat='sline', T=T, clip=f)
    c.fill('188,169.5! 199,174 211,175.6 223,174 236,166.5! 226,178.4 212,181 199,178.6!', 'lash', 2, T=T); c.ink('228,176.5,.9 233,180,.2', 2.2, mat='lash', tone=2, taper=None, T=T)
    c.ink('195,164.5,.3 206,168.2,1 220,167.4,.9 230,163,.3', 1.5, mat='sline', T=T, clip=f); c.ink('203,185.5,.3 212,187,.9 222,185,.3', 1.5, mat='sline', T=T, clip=f)
    brow(c, T, '85,149.5! 100,146 120,143 139,138.5 151,134! 152,138.5 140,143.5 121,147.6 101,149.4!'); brow(c, T, '192,133.5! 204,138.5 218,142.4 230,144.6 239,147.5! 230,148.4 217,147 203,143 192,138!')
def mouth_hit(c, T, f, Z):
    c.fill('157,250! 166,243.8 175,242.8 184,243.4 192,248.6! 191,264 183,272.5 173,273.5 163,270 157,261!', 'lipb', 2, clip=f, T=T); c.fill('158,261! 166,267.5 175,269 185,266 191,259.5! 187,271 175,276 163,271.5!', 'lipb', 1, clip=f, T=T)
    M = '160.5,251.5! 168,247.6 176,247 184,247.8 189,250.8! 188,260 181,266.4 172,267 164,262'; c.fill(M, 'mouth', 2, clip=f, T=T); g = c._mask_full(S.P(M), T) & f
    c.fill('160,262! 170,257.5 181,258 190,262! 184,270! 164,270!', 'mouth', 1, clip=g, T=T); c.fill('156,240! 194,240! 190,251.4! 176,252.4 161,253!', 'white', 1, clip=g, T=T); q = S.P(M); c.ink([*q, q[0]], 1.5, taper=None, mat='mline', T=T); Z('164,278! 174,281 184,277.5! 178,283 168,282.6!')
EYES.update(attack=eyes_attack, hit=eyes_hit); MOUTH.update(attack=mouth_attack, hit=mouth_hit)
def neck(c):
    """The neck that skip.torso() draws, with one soft shadow under the jaw. Call after the collar."""
    m = (c.mat == c.names.index('skin')) & c._mask_full('376,130! 456,130! 456,232! 376,232!'); c.tone[m] = 2; c.fill('380,192! 394,200 410,206 428,206 428,224! 380,226!', 'skin', 1, clip=m)

# ------------------------------------------------------------------ hair
# The parting lies at 150,-14. Everything falls from there: fringe, frame, crown layer, cheek layer, long ends.
CAP = '148,-24 118,-22 88,-11 60,12 36,48 20,96 22,146! 44,180! 70,130! 100,60! 150,10! 200,50! 230,110! 242,160! 251,130 250,92 238,50 214,14 184,-13'
def back(c, T, wind=0):
    """Behind face and neck."""
    W = lambda x, y, k: T @ S.M.at(x, y, wind*k) @ S.M.at(-x, -y)
    c.fill('40,40! 24,120 30,220 38,320! 60,350! 130,330! 222,310! 238,240! 244,100! 200,30!', 'hairb', 3, T=T)
    lock(c, W(210, 200, .4), '206,180,44 212,250,44 212,320,34 226,380,20 250,428,0', t0=.1, tone=2, cast=None)
def head(c, T, mood='calm', wind=0):
    W = lambda x, y, k: T @ S.M.at(x, y, wind*k) @ S.M.at(-x, -y)
    # far side, over the far collar
    lock(c, W(220, 190, .5), '220,160,34 228,226,36 228,284,31 237,332,18 264,368,0', t0=.1, tone=2, sw=.4, cast=(4, 8)); lock(c, W(220, 190, .6), '232,150,30 245,212,35 249,268,27 262,310,14 294,328,0', t0=.1, sw=.42, cast=(4, 8))
    # long ends, near side, in front of the shoulder
    lock(c, W(40, 180, 1), '48,190,44 38,262,44 30,322,39 6,374,27 -34,410,14 -84,420,0', t0=.1, sw=.32); strand(c, W(40, 180, 1), '36,300,.6 10,356,1.2 -34,386,1 -92,384,.1')
    lock(c, W(40, 180, .85), '76,200,40 82,280,38 74,350,32 72,410,18 52,466,0', t0=.1, sw=.5)
    lock(c, W(40, 180, .9), '62,200,44 54,280,44 52,344,37 34,406,22 -4,454,0', t0=.16, sw=.36)
    # layer that starts at the cheek
    lock(c, W(40, 120, .5), '50,100,44 36,176,46 34,240,37 20,288,19 -12,312,0', t0=.3, sw=.32, cast=(4, 16)); lock(c, W(40, 120, .4), '70,110,40 64,186,42 64,246,33 60,296,17 40,334,0', t0=.3, sw=.36, cast=(4, 16))
    f = face(c, T, mood)
    c.fill(CAP, 'hairb', 1, T=T)
    # crown, three lengths
    lock(c, T, '142,-14,14 98,10,38 68,58,44 48,120,42 42,176,30 30,214,15 6,238,0', t0=.42, sw=.34, cast=(4, 16)); lock(c, T, '142,-16,14 100,-2,36 61,32,44 33,88,45 24,140,30 8,174,15 -20,190,0', t0=.42, ts=.46, sw=.26, cast=(4, 14))
    lock(c, T, '156,-16,14 196,2,34 224,40,38 240,90,36 247,134,26 257,168,12 278,186,0', t0=.40, ts=.2, sw=.46, cast=(3, 12))
    lock(c, T, '144,-16,10 112,-10,26 82,8,32 54,40,28 36,76,15 12,96,0', t0=.48, sw=.24, cast=(4, 10))
    # frame
    lock(c, T, '144,-14,16 104,12,42 73,64,46 61,124,40 58,180,32 64,230,21 60,274,10 42,306,0', t0=.2, ts=.36, sw=.34); lock(c, T, '157,-14,16 196,14,38 222,64,38 235,120,28 240,168,19 236,212,10 244,250,0', t0=.2, ts=.16, sw=.46)
    # fringe: two large, two small, one between
    lock(c, T, '146,-14,14 112,14,40 88,66,42 78,120,30 78,162,15 87,192,0', t0=.22, ts=.40, sw=.24, cast=(4, 11)); lock(c, T, '155,-14,14 180,14,42 201,64,42 211,108,28 216,136,13 225,158,0', t0=.16, ts=.30, sw=.42, cast=(4, 11))
    lock(c, T, '148,-14,14 126,20,40 112,72,40 109,116,26 114,144,12 123,162,0', t0=.2, ts=.42, sw=.36, cast=(4, 11)); lock(c, T, '153,-12,12 164,30,24 172,72,18 175,100,9 180,122,0', t0=.26, ts=.2, sw=.5, cast=(4, 11))
    lock(c, T, '150,-12,12 144,30,28 142,78,26 146,114,13 155,142,0', t0=.24, ts=.36, sw=.44, cast=(4, 11))
    # roots, and one broken band of light
    c.shade('150,-23! 138,-15 126,0 119,20! 131,6 139,0! 137,14 137,32! 144,14 149,3! 153,16 157,30! 158,10 158,1! 169,8 180,24! 173,2 162,-14!', 2, T=T)
    for q in ('60,30,0 45,52,8 35,86,0', '94,20,0 76,48,11 67,92,0', '117,22,0 104,46,7 97,76,0', '140,34,0 137,52,5 136,74,0', '182,20,0 196,46,8 204,80,0'): c.fill(S.stroke(S.curve(q, n=12)), 'hairb', 0, T=T)
def outline(c, w, thin=.34, r=2.4, run=10.0):
    """The outer line of skip.py, but it tapers round fine tips: hair ends in a point, not in a knob. r = half width (figure units) below which a shape counts as fine, run = length of the taper."""
    from scipy import ndimage as ndi
    ys, xs = np.where(c.cov); p = int(w*c.lw*2)+4; sl = (slice(max(0, ys.min()-p), ys.max()+p), slice(max(0, xs.min()-p), xs.max()+p)); m = ndi.binary_closing(c.cov[sl], iterations=max(1, int(c.ss*.7))); R = max(2, r*c.sc)
    big = ndi.distance_transform_edt(m) > R; g = np.clip(1 - (ndi.distance_transform_edt(~big) - R)/(run*c.sc), 0, 1) if big.any() else np.zeros(m.shape); H, W = m.shape; o = np.zeros(m.shape, bool)
    for q in np.linspace(0, 1, 7):          # discs of seven sizes, thin at the tips
        n = m & (g >= q)
        if not n.any(): continue
        d, (iy, ix) = ndi.distance_transform_edt(~n, return_indices=True); gy = np.arange(H)[:, None] - iy; gx = np.arange(W)[None, :] - ix; sd = (gx*.62 + gy*.78)/(d+1e-6)
        o |= d - w*c.lw*(.84 + .24*sd + .10*c.noise[sl])*(thin + (1-thin)*q) <= 0
    out = np.zeros_like(c.cov); out[sl] = (ndi.gaussian_filter(o.astype(np.float32), c.ss*.7) > .5) | m; return out

# ------------------------------------------------------------------ pictures
def bust(c, mood='calm', turn=0, wind=0, T=None):
    H = T or HEAD(turn); mats(c); c.outline = lambda w=6: outline(c, w); S.collar_back(c); back(c, H, wind); S.torso(c); S.strap(c); neck(c); S.coat_far(c); S.coat_near(c); S.collar(c); S.visor(c); S.sleeve_far(c); S.sleeve_near(c); S.pad_near(c); head(c, H, mood, wind); return c
def HEAD(turn=0): return S.M.at(416, 200, -4 + turn) @ S.M.at(-416, -200) @ S.M.at(360, 56, 0, .41)
def test(w, out):
    if w in EYES:
        k = 3.0; c = S.canvas(900, 900, k, -270*k, -28*k, 2, 2.2); bust(c, w); im = S.on_paper(c.rgba()); im.save(f'{out}/{w}.png')
        S.on_paper(c.rgba(black=S.INK)).resize((300, 300), 1).save(f'{out}/{w}_black.png')
    if w == 'faces':
        p = Image.new('RGB', (1200, 640), S.hexc('#cfe7ea'))
        for i, (m, turn, wind) in enumerate((('attack', 6, 8), ('hit', -14, -22))): k = 3.0; c = S.canvas(600, 640, k, -318*k, -26*k, 2, 2.0); bust(c, m, turn, wind); p.paste(S.on_paper(c.rgba()), (i*600, 0))
        p.save(f'{out}/faces.png')
if __name__ == '__main__':
    out = os.environ.get('SKIP_B_WORK') or tempfile.mkdtemp()
    if len(sys.argv) > 2 and sys.argv[1] == 'test':
        for w in sys.argv[2:]: test(w, out)

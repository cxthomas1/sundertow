"""SKIP, new head, version A: soft, natural, calm. One calm outer shape of hair, opened by a few cuts; a young face with few lines.
python3 art/concepts/v3/skip_head_a.py                 -> out/concepts/v3/skip_head_a.png (1500 x 900)
python3 art/concepts/v3/skip_head_a.py study rest|attack|hit|side [file]   -> one head large, to look at

For skip.py: hair_back(c, T, wind), face(c, T, mood), hair_tails(c, T, wind), hair_front(c, T, wind) have the same names, order and local units as the functions
there, so install(module) puts this head on every pose. install also adds the colours (MATS_A). Moods: sly (rest), attack, hit.
Own local units of the drawing: skull top y 0, chin y 198, middle of the skull x 0, three-quarter view to the right. FIT maps them to the units of skip.py."""
import os, sys, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path: sys.path.insert(0, HERE)
import skip as S
from skip import M, P, curve, stroke, disc
from PIL import Image, ImageDraw, ImageFont

# highlight, lit, shade, deep, back light
MATS_A = {
 'skin': ['#fff4ea', '#fbdfce', '#eab9ab', '#c98d8a', '#f3d6d6'],
 'blush': ['#fbd7c7', '#f8ccbd', '#f3bfb2', '#e0a49c'],
 'lip': ['#f3c9bd', '#dfa196', '#cb8580', '#8d4d55'],
 'maw': ['#c9727a', '#6d2f40', '#54233a', '#3a1a30'],
 'freck': ['#e6b096']*4,
 'brow': ['#cfae86', '#b99470', '#a07c5e', '#8b6a50'],
 'hair': ['#fffaee', '#f6e7ca', '#e3c9a6', '#c09c80', '#efe4d2'],
 'line_h': ['#c9a683']*4, 'line_d': ['#694843']*4, 'line_s': ['#b9736f']*4,
 'lash': ['#3a2331']*4,
 'eye': ['#ffffff', '#fdf8f4', '#d9cbd3', '#a5909f'],
 'iris': ['#d9e8d2', '#a3bba8', '#6f8f84', '#3c5a58'],
}
Q = 1.267                                              # size: 200 local units = 128 units of the figure (the old skull was 137)
FIT = M.at(139 - 18*Q, 280 - 197*Q, 0, Q) @ M.at(18, 197, 4) @ M.at(-18, -197)

# ------------------------------------------------------------------ face
FACE = '-58,60 -65,92 -63.5,116 -56,140 -41.5,162 -22,181 1,195 16,200.5 28,198.5 40.5,186.5 53,167.5 63,146 68.5,127 69,112 66,99 68.5,84 67,60 40,24 -20,24'
def face(c, T, mood='sly'):
    T = T @ FIT; f = c.part(FACE, 'skin', flat=True, w=2.0, T=T, cast=(2, 8)); sh = lambda p, t=2: c.shade(p, t, clip=f, T=T)
    # light from the upper left: one narrow plane on the far cheek, a soft one below the near jaw, the shadow of the fringe
    sh('72,96! 68,112 67.5,128 61,146 51,166 37,185 26,195 12,199! 30,208! 80,190! 84,100!')
    sh('-70,84! -56,86 -40,90 -22,88 0,92 20,90 44,91 70,88! 70,40! -70,40!')
    sh('-70,96! -58,110 -53,134 -57,152! -80,160!')
    for q, t in ((disc(-34, 134, 20, 9.5, 24, -8), 0), (disc(-36, 134, 13, 6, 24, -8), 1), (disc(56, 132, 12, 9, 24, 10), 0), (disc(58, 132, 8, 6, 24, 10), 1), (disc(20, 137.5, 9.5, 6, 20), 0)): c.fill(q, 'blush', t, clip=f, T=T)
    EYES[mood](c, T, f)
    # nose: the shadow under the tip, two nostrils, one light
    c.fill('10.5,142! 16,145.5 22,146.5 29,142.5! 26,149 20,151 14,148.5!', 'skin', 2, clip=f, T=T)
    c.ink('12,144.2,.5 15,146,1 18,145.4,.4', 1.5, mat='line_s', T=T); c.ink('24,146,.4 27,145.4,1 28.6,142.6,.5', 1.4, mat='line_s', T=T); c.fill('19,133! 22,134 23,138 20.5,139.5 18.6,137!', 'skin', 0, clip=f, T=T)
    for x, y in ((-24, 131), (-15, 135.5), (4, 133), (47, 133)): c.fill(disc(x, y, 1.15, 1.0, 8), 'freck', clip=f, T=T)
    MOUTH[mood](c, T @ M.at(0, 1.6), f); return f
def eye(c, T, f, white, iris, up, crease=None, low=None, lash=(), k=1.0):
    x, y, rx, ry = iris; g = c._mask_full(P(white), T); c.fill(white, 'eye', 1, T=T); d = c._mask_full(disc(x, y+.5, rx-1.3, ry-1.4), T) & g
    c.fill(disc(x, y, rx, ry), 'iris', 3, clip=g, T=T); c.fill(disc(x, y+.5, rx-1.3, ry-1.4), 'iris', 1, clip=g, T=T); box = lambda v, u: [(x-20, y-20, None, True), (x+20, y-20, None, True), (x+20, y+v, None, True), (x, y+u, None, False), (x-20, y+v, None, True)]
    c.fill(box(-ry*.10, -ry*.22), 'iris', 2, clip=d, T=T); c.fill(disc(x+.6, y+ry*.60, rx*.56, ry*.24), 'iris', 0, clip=d, T=T); c.fill(disc(x, y, rx*.38, ry*.38), 'lash', clip=g, T=T)
    z = curve(up).copy(); z[:, 1] += 2.2; z[:, 2] = 5.6; c.shade(stroke(z), 2, clip=g & ~d, T=T)          # the lid lays a soft shadow on the white
    c.fill(disc(x-rx*.36, y-ry*.34, rx*.25, ry*.22), 'eye', 0, clip=g, T=T)
    if crease: z = np.vstack([curve(up)[:, :2], curve(crease)[::-1, :2]]); c.fill(np.column_stack([z, np.ones(len(z))]), 'skin', 2, clip=f, T=T)
    c.ink(up, 3.0*k, mat='lash', taper=None, T=T)
    for q in lash: c.ink(q, 1.7, mat='lash', taper=(1, 0), T=T)
    if low: c.ink(low, 1.2, mat='line_s', T=T)
def eyes_sly(c, T, f):
    """Large, level, quiet: the lid rests on the iris. She looks straight at you."""
    eye(c, T, f, '-4,116! -9.5,108.5 -18,103.8 -29,103 -38,106.5 -44,112.5! -39.5,118.8 -30,122.4 -18,122.4 -9,119.8', (-24.3, 112.2, 10.7, 12.2),
        '-2.5,117.6,.1 -8.5,109.2,.7 -17.5,103.8,1.15 -28.5,102.6,1.4 -38,106,1.35 -45,112.4,.8 -49,114.6,.1', '-7,105,.5 -17,98.6,1 -29,97.6,1 -40,101.4,.5', '-37,120.8,.4 -28,123.2,1 -17,123.2,.3', ['-41,108,1 -46,109.4,.6 -49.5,109.2,.1'])
    eye(c, T, f, '32.5,115.6! 36.5,108.6 44,104 53,104 59.5,107.4 62.5,112.4! 59.5,118.6 52.5,122 44,122 37.5,119.6', (46.3, 112.4, 9.6, 12),
        '31,117.2,.1 35.6,109.2,.7 43.5,104,1.15 53,103.6,1.4 60.4,107.2,1.2 64.6,112,.3', '35.5,105.4,.5 44,99.4,1 54,99,1 62,102.6,.5', '42,122.8,.3 51,123.2,1 58,120.8,.4', ['61.6,108.6,1 65.4,108.6,.1'])
    c.fill('-6,91! -18,87.6 -32,87.2 -46,92! -34,91.4 -20,92 -7,95.2!', 'brow', 1, clip=f, T=T); c.fill('34,94! 45,90.4 56,90 65,94! 56,93.6 46,94.2 35,97.6!', 'brow', 1, clip=f, T=T)
def mouth_sly(c, T, f):
    """Full, relaxed, closed; one corner thinks of a smile."""
    c.fill('0,165.4! 7,162.2 13.5,160 18,161.4 22.6,160 29,162.2 36,166! 28,167.4 18,168.4 9,167.2!', 'lip', 2, clip=f, T=T)
    c.fill('3,166.6! 9,168 18,169 28,168 34,166.8! 30.5,174 24,177.8 17,178.4 9.5,175.8!', 'lip', 1, clip=f, T=T); c.fill('11,170.8! 17,172 23,171 21,174 14,174!', 'lip', 0, clip=f, T=T)
    c.ink('-3.6,163,.5 -.6,165.2,1.1 8,166.9,.8 18,168.4,1.1 28,167.2,.8 35,166.2,1 38,166.4,.3', 1.7, mat='lip', tone=3, taper=None, T=T); c.shade('10,181.5! 18,183 27,181 20,185.5!', 2, clip=f, T=T)
def eyes_attack(c, T, f):
    """Focus: the lids come down level, the brows sink a little."""
    eye(c, T, f, '-4,117! -10,111 -19,107.4 -30,106.4 -39,108.6 -44.5,113! -39.5,119 -30,122.2 -18,122.2 -9,120', (-24, 113.4, 10.4, 11.4),
        '-2.5,118.4,.1 -9,111.4,.8 -18.5,107.2,1.25 -29.5,106,1.5 -39,108,1.35 -46,112.6,.8 -50,114.4,.1', '-6,109,.5 -17,102.6,1 -29,101.2,1 -41,104,.5', '-37,120.8,.4 -28,123,1 -16,122.8,.3', ['-42,109.4,1 -47,110.2,.6 -50.5,109.6,.1'])
    eye(c, T, f, '32.5,116.6! 37,111 44.5,107.2 53,106.8 59.5,109 62.5,113! 59.5,118.8 52.5,121.8 44,121.8 37.5,119.8', (46, 113.4, 9.4, 11.4),
        '31,118,.1 36,111.4,.8 44,107,1.25 53,106.4,1.45 60.4,108.6,1.2 64.8,112.4,.3', '34.5,109,.5 44,102.6,1 54,101.8,1 62,104.4,.5', '42,122.6,.3 51,123,1 58,120.6,.4', ['61.8,109.6,1 65.6,109.2,.1'])
    c.fill('-3.4,102! -16,95 -31,91 -47,92! -34,95 -18,100.4 -5,107!', 'brow', 1, clip=f, T=T); c.fill('32,104! 43,96.6 55,92.4 66,92.6! 56,96.8 45,101.4 34,108!', 'brow', 1, clip=f, T=T)
def mouth_attack(c, T, f):
    """Lips apart, corners level, a short breath out. The upper teeth are one clean shape."""
    m = '3.4,166.4! 10,164.6 18,165.4 26,164.8 32.6,166.8! 34,172 31.4,177.8 26,180.4 18.5,181.2 10.4,180 4.8,176.8 2,171.8'
    c.fill('.4,166! 7,161 13.4,158.6 18,160 22.6,158.6 29,161.2 35.4,166.4! 37,172.6 33.6,180.8 26.6,184.2 18.6,185 9.6,183.8 2.4,179.8 -.8,172!', 'lip', 1, clip=f, T=T); c.fill('.4,166! 7,161 13.4,158.6 18,160 22.6,158.6 29,161.2 35.4,166.4! 26,167 18,167.4 9,167!', 'lip', 2, clip=f, T=T)
    c.fill(m, 'maw', 1, T=T); g = c._mask_full(P(m), T); c.fill(disc(19, 183, 10, 5.4), 'maw', 0, clip=g, T=T); c.fill('-6,158! 42,158! 42,168! 32,170.6 26,171.8 18,172.2 9.6,171.6 4,170.2! -6,168!', 'eye', 1, clip=g, T=T)
    c.ink([*P(m), P(m)[0]], 1.3, mat='lip', tone=3, taper=None, T=T); c.fill('12,182! 18,183.4 25,182.2 19,184.4!', 'lip', 0, T=T); c.shade('10,187.6! 18.5,189.6 27,187.4 20,191.6!', 2, clip=f, T=T)
def eyes_hit(c, T, f):
    """Pressed shut, only that: the lids run down to the nose, one fold above each."""
    c.fill('0,120! -10,108 -26,101 -46,102! -51,112! -34,121 -16,124.6!', 'skin', 2, clip=f, T=T); c.fill('30,121! 38,109 50,102.6 66,103.4! 66,114 54,121.6 42,124.8!', 'skin', 2, clip=f, T=T)
    c.ink('.5,121.4,.3 -7,119.8,1.1 -18,117,1.45 -30,114.6,1.45 -41,112.6,1 -50,109,.2', 3.1, mat='lash', taper=None, T=T); c.ink('29,122.2,.3 36,120.2,1.1 46,116.6,1.45 56,113.6,1.3 66,109.6,.2', 3.1, mat='lash', taper=None, T=T)
    for q in ('-38,113,1 -43,116,.6 -48,116.4,.1', '-29,115,1 -34,119,.5 -38,120.2,.1', '57,113.6,1 62,115.6,.6 65,115.4,.1'): c.ink(q, 1.8, mat='lash', taper=(1, 0), T=T)
    for q in ('-1,115,.4 -10,110.6,1 -20,107.8,.3', '32,115.4,.4 40,110,1 48,107,.3', '-9,124,.4 -16,123.8,1 -22,122,.3', '39,124.2,.4 45,123.4,1 50,121.4,.3'): c.ink(q, 1.4, mat='line_s', T=T)
    c.fill('-4,103! -16,96.8 -31,94 -46,96! -33,98 -18,101.8 -6,108!', 'brow', 1, clip=f, T=T); c.fill('32,104.4! 43,97.8 54,95 65,96.4! 55,99.2 45,102.6 34,108.6!', 'brow', 1, clip=f, T=T)
def mouth_hit(c, T, f):
    m = '8,167.6! 13,165 19,164.6 25,165.4 29.4,168! 29,174 25,178.6 18.6,180 12,178.2 8.4,173.4'
    c.fill('4.6,167! 12,162.4 18,162.8 23,162 30,163.6 33,167.4! 32,176 26,182 18.6,183.6 10.6,181.4 5.6,175!', 'lip', 1, clip=f, T=T); c.fill('4.6,167! 12,162.4 18,162.8 23,162 30,163.6 33,167.4! 26,167 18,166.4 11,167.6!', 'lip', 2, clip=f, T=T)
    c.fill(m, 'maw', 1, T=T); g = c._mask_full(P(m), T); c.fill(disc(19, 182, 8, 6), 'maw', 0, clip=g, T=T); c.fill('4,160! 34,160! 34,167.6! 25,169.4 13,169.6 4,168.4!', 'eye', 1, clip=g, T=T); c.ink([*P(m), P(m)[0]], 1.3, mat='lip', tone=3, taper=None, T=T); c.shade('12,186! 18.5,187.6 25,185.8 19.6,189.4!', 2, clip=f, T=T)
EYES = dict(sly=eyes_sly, attack=eyes_attack, hit=eyes_hit); MOUTH = dict(sly=mouth_sly, attack=mouth_attack, hit=mouth_hit)

# ------------------------------------------------------------------ hair
# A lock is a spine 'x,y,width ...' that runs out to a hair's breadth. A layer = the union of a few locks, so it has one calm outline; the inside is opened by a few cuts.
def layer(c, T, locks, body=(), sh=(), dk=(), hi=(), st=(), cast=None, w=1.9, stw=1.5, side=.34, cut=()):
    sp = [curve(q[0] if isinstance(q, tuple) else q, n=14) for q in locks]; polys = [stroke(q) for q in sp] + [curve(disc(q[0, 0], q[0, 1], q[0, 2]/2), True) for q in sp] + [curve(q, True) for q in body]
    m = np.zeros((c.H, c.W), bool)
    for q in polys: m |= c._mask_full(q, T)
    if not m.any(): return m
    ys, xs = np.where(m.any(1))[0], np.where(m.any(0))[0]; pad = int(w*c.lw*2) + 4 + (int(max(map(abs, cast))*c.sc) + 2 if cast else 0)
    sl = (slice(max(0, ys[0]-pad), ys[-1]+pad), slice(max(0, xs[0]-pad), xs[-1]+pad)); q = S.ndi.gaussian_filter(m[sl].astype(np.float32), .22*T.k*c.sc) > .5; m[:] = False; m[sl] = q
    if cast:
        k = np.roll(q, (int(cast[1]*c.sc), int(cast[0]*c.sc)), (0, 1)) & c.cov[sl] & (c.mat[sl] != 0); c.tone[sl][k] = np.maximum(c.tone[sl][k], 2)
    d, (iy, ix) = S.ndi.distance_transform_edt(~q, return_indices=True); H, W_ = q.shape; gy = np.arange(H)[:, None] - iy; gx = np.arange(W_)[None, :] - ix
    o = (d <= w*c.lw*(.80 + .34*(gx*.62 + gy*.78)/(d+1e-6))) & ~q
    c.mat[sl][o] = c.names.index('line_d'); c.tone[sl][o] = 1; c.cov[sl] |= o | q; c.mat[sl][q] = c.names.index('hair'); c.tone[sl][q] = 1
    for g in c.glass: g[0][sl] &= ~(q | o)
    if side:
        for z in sp:                                     # every lock turns its right, lower side out of the light
            n = len(z); h = z[int(n*.42):].copy(); t = np.linspace(0, 1, len(h)); v = np.gradient(h[:, :2], axis=0); v /= np.hypot(*v.T)[:, None] + 1e-9; nx = np.column_stack([-v[:, 1], v[:, 0]]); nx *= np.where(nx[:, :1]*.8 + nx[:, 1:]*.6 < 0, -1, 1)
            h[:, :2] += nx*h[:, 2:]*(.5 - side*.5*np.minimum(1, t*2.2))[:, None]; h[:, 2] *= side*np.minimum(1, t*2.2); c.shade(stroke(h), 2, clip=m, T=T)
    sh_ = lambda z: stroke(curve(z[1:])) if isinstance(z, str) and z[0] == '~' else z          # '~' = drawn along a line, thick and thin
    for z in sh: c.shade(sh_(z), 2, clip=m, T=T)
    for z in dk: c.shade(sh_(z), 3, clip=m, T=T)
    for z in hi: c.fill(sh_(z), 'hair', 0, clip=m, T=T)
    for z in st: c.ink(z, stw, mat='line_h', T=T, clip=m, taper=(.1, 0), cover=False)
    for z in cut: c.ink(z, 1.9, mat='line_d', T=T, clip=m, taper=(0, .15), cover=False)          # runs into the gap between two locks
    return m
def hair_back(c, T, wind=0):
    T = T @ FIT; layer(c, T, ['-40,60,60 -54,160,50 -48,230,46 -50,300,30', '40,60,60 50,160,46 46,230,44 48,296,28', '0,60,60 0,180,60 0,290,60'], sh=['-200,0! 200,0! 200,400! -200,400!'], dk=['-52,150! 60,150! 56,320! -48,320!'], side=0)
def blow(locks, wind):
    """The wind takes the ends more than the roots."""
    if not wind: return locks
    out = []
    for q in locks: z = curve(q, n=14); t = np.linspace(0, 1, len(z)); a = np.radians(wind)*t; d = z[:, :2] - z[0, :2]; z[:, 0] = z[0, 0] + d[:, 0]*np.cos(a) - d[:, 1]*np.sin(a); z[:, 1] = z[0, 1] + d[:, 0]*np.sin(a) + d[:, 1]*np.cos(a); out.append([(x, y, w, False) for x, y, w in z[::6]] + [(*z[-1], False)])
    return out
NEAR = ['-76,110,16 -77,164,24 -69,212,23 -77,254,17 -104,286,9 -144,290,0', '-74,120,12 -69,176,26 -58,228,24 -62,276,16 -80,310,8 -110,326,0', '-68,130,8 -60,184,17 -47,236,17 -46,284,10 -53,318,5 -68,338,0', '-63,150,5 -49,196,9 -36,242,8 -37,280,4 -31,306,0']
FAR = ['80,110,18 77,160,22 70,208,19 78,250,13 96,276,7 122,284,0', '76,120,18 68,180,20 60,232,16 64,278,9 76,310,0', '72,140,10 59,192,11 51,238,8 52,276,4 45,304,0']
def hair_tails(c, T, wind=0):
    """The length: thin ends that fall over the collar on both sides."""
    T = T @ FIT; k = not wind; layer(c, T, blow(FAR, wind), cast=(-2, 6), side=.52, cut=['73,150 70,196 68,236 70,258']*k); layer(c, T, blow(NEAR, wind if wind > 0 else wind*.5), cast=(3, 6), cut=['-70,150 -68,196 -67,236 -71,266', '-58,170 -53,214 -53,250']*k, hi=['~-77,180,0 -74,206,5 -75,234,0'])
LAY_N = ['-68,44,22 -80,84,26 -87,116,17 -97,139,8 -112,152,0', '-66,60,28 -80,120,28 -80,156,20 -89,186,10 -110,206,0', '-60,70,24 -68,130,24 -65,170,16 -68,202,8 -84,226,0']
LAY_F = ['66,48,18 78,86,22 83,114,15 91,135,7 103,147,0', '66,60,22 76,120,22 75,154,15 82,181,8 98,198,0']
FRINGE = ['-34,6,20 -60,40,28 -70,84,22 -67,122,17 -64,152,10 -72,184,0', '-26,8,20 -44,40,30 -52,74,19 -53,96,9 -60,117,0', '-20,14,10 -36,50,10 -40,78,7 -42,98,3 -46,111,0', '-12,10,24 -22,44,30 -27,74,18 -29,92,8 -36,107,0', '2,12,22 0,46,22 0,74,13 -4,96,6 -11,114,0',
          '6,14,10 12,50,9 14,76,6 13,97,0', '14,12,24 26,42,30 33,72,19 33,90,9 38,105,0', '26,10,22 48,40,26 57,70,15 58,90,7 64,104,0', '34,6,20 62,40,28 77,84,20 76,122,14 77,150,7 88,176,0', '-42,14,16 -70,38,24 -83,72,13 -92,98,0', '44,14,16 69,38,22 80,68,12 88,94,0']
DOME = '-80,56! -84,42 -75,23 -57,4 -31,-9 -4,-13 24,-10 50,1 69,20 78,40 76,54! 50,36 0,28 -50,36'
def hair_front(c, T, wind=0):
    T = T @ FIT; layer(c, T, LAY_F, cast=(-1, 5), side=.5, cut=['73,70 79,110 80,134']); layer(c, T, LAY_N, cast=(2, 5), cut=['-76,70 -84,110 -87,130', '-62,90 -72,140 -72,168'], hi=['~-88,70,0 -90,92,6 -93,112,0'])
    layer(c, T, FRINGE, [DOME], cast=(2, 5), sh=['~-6,-14,16 -34,6,9 -56,32,0', '~-4,-14,16 -18,8,9 -30,32,0', '~0,-14,18 2,10,10 2,36,0', '~4,-14,16 20,8,9 32,30,0', '~8,-14,16 40,4,9 60,28,0'],
         hi=['~-56,16,0 -66,30,5 -73,48,6 -78,70,0', '~-30,20,0 -41,38,7 -49,58,8 -53,84,0', '~-17,30,0 -23,44,5 -26,66,0', '~14,22,0 24,36,5 31,54,7 34,74,0', '~40,18,0 52,36,5 59,56,0'],
         cut=['-12,4 -42,28 -58,60 -61,82', '-24,36 -36,58', '-2,10 -11,36 -14,58', '8,8 14,30 19,54', '18,2 40,28 46,52', '40,18 62,48 66,78'], st=['-16,-4 -58,18 -78,52 -86,96', '20,-6 56,14 76,48 83,90'])

# ------------------------------------------------------------------ side view, looking to the right. Same units and heights, so the sculptor can lay both over each other
SIDE = '-30,30 20,14 48,26 62,46 67,66 67,84 64.4,99 67.6,109 74,123 80.4,134.5 80.6,138.6 76.6,142 70,144.4! 69,150.6 71.6,156.6 72.2,161.4 68.6,166.2! 70.8,170.4 70.4,175.4 65.8,180.6 66.6,187 65,195 57.4,200.6 47,198.6 26,187 6,172 -8,158 -14,140 -30,120'
def head_side(c, T, wind=0):
    """The whole head from the side with a simple collar. T = own local units, not those of skip.py."""
    cl = dict(t1=.47, t2=-.02, th=2)
    layer(c, T, ['-40,60,60 -44,140,56 -46,200,44 -56,250,30', '-10,60,60 -14,140,50 -18,200,40 -20,250,30'], side=0, sh=['-200,0! 200,0! 200,400! -200,400!'], dk=['-30,150! 60,150! 40,300! -40,300!'])
    c.part('-190,420! -176,330 -120,276 -60,262! 40,262! 96,286 130,340 140,420!', 'coat', r=26, T=T, folds=[('-150,400,.3 -120,340 -110,300,.2', 12, -8), ('100,400,.3 84,350 88,310,.2', 11, -8)], **cl)
    c.part('-34,170! -30,230 -40,280! 50,280! 38,230 36,190 40,170!', 'skin', flat=True, T=T, w=2.0, sh=['-60,150! 60,150! 60,206! 30,204 0,214 -20,240 -60,250!'])
    c.part('-52,214! -20,228 20,226 48,212! 54,240 60,270! 20,284 -30,284 -64,268!', 'dark', r=10, T=T, w=2.2, **cl); c.ink('-51,221 -18,235 20,233 49,219', 1.6, mat='graph', tone=0, taper=None, T=T)
    c.part('-66,262! -30,276 20,276 62,262! 66,274! 24,290 -32,290 -70,275!', 'steel', r=5, T=T, w=2.2, **cl)
    c.part('-84,206! -70,214 -58,240 -44,266 -10,290 40,322! 36,350! -30,330 -80,300 -102,262 -100,226!', 'coat', r=13, T=T, w=2.2, cast=(3, 6), **cl); c.part('-84,206! -66,212 -52,238 -38,262 -4,286 40,318! 40,326! -12,298 -50,270 -66,240 -80,216!', 'line', r=4, T=T, w=1.9, **cl)
    f = c.part(SIDE, 'skin', flat=True, w=2.0, T=T, cast=(-3, 10)); sh = lambda p, t=2: c.shade(p, t, clip=f, T=T)
    sh('-30,110! 6,116 4,140 14,164 40,188 60,197! 40,206! -20,180!'); sh('80,60! 80,92! 64,93 50,89 34,92 20,90! 20,40! 70,30!'); sh('68,139.6! 74,141 81,138.4! 78,145 70,146!')
    for q, t in ((disc(43, 134, 14, 9, 24, 6), 0), (disc(42, 134, 9, 5.6, 24, 6), 1), (disc(76, 134, 5, 5, 20), 0)): c.fill(q, 'blush', t, clip=f, T=T)
    # eye: the ball stands back from the bridge
    w_ = '57.4,105.4! 58.6,111 57,117.4 52,121.2 44,121 37,117.4 34,113.6! 42,107 50,104.6!'; g = c._mask_full(P(w_), T); c.fill(w_, 'eye', 1, T=T)
    c.fill(disc(53.2, 112.4, 5.4, 10.6), 'iris', 3, clip=g, T=T); c.fill(disc(53.4, 112.8, 4.3, 9.4), 'iris', 1, clip=g, T=T); c.fill('44,98! 62,98! 62,110.6! 53,109.4 46,110.6!', 'iris', 2, clip=c._mask_full(disc(53.4, 112.8, 4.3, 9.4), T) & g, T=T); c.fill(disc(54.6, 112.2, 2, 4.4), 'lash', clip=g, T=T); c.fill(disc(52, 108.4, 1.5, 2.5), 'eye', 0, clip=g, T=T)
    c.fill('60,105 50,103.2 41,106 32,113! 36,105 46,98.4 56,98.2!', 'skin', 2, clip=f, T=T); c.ink('61.4,106.8,.2 57.6,104.4,1 50,103.4,1.45 41.4,106.6,1.3 34,113,.8 30.4,115.4,.1', 3.0, mat='lash', taper=None, T=T); c.ink('57,104.4,1 62,102.8,.7 65,103.8,.1', 1.7, mat='lash', taper=(1, 0), T=T); c.ink('38,119.4,.4 46,122.2,1 53,121.8,.4', 1.2, mat='line_s', T=T)
    c.fill('63,92.6! 54,88.4 42,88.8 32,94! 43,92.6 54,92.8 62,96.4!', 'brow', 1, clip=f, T=T); c.ink('69.6,140.6,.4 67.6,137.6,1 69,133.6,.5', 1.5, mat='line_s', T=T); c.fill('75,130! 78,133.4 78.4,137 75.4,135.6!', 'skin', 0, clip=f, T=T)
    c.fill('68,151.4! 71.8,157 72.4,161.6 69,166! 62,166.2 57,166.6! 61.6,161.6 66,157!', 'lip', 2, clip=f, T=T); c.fill('69,166! 71.2,170.4 70.6,175.4 66.8,179! 61.6,174.6 58,167.6!', 'lip', 1, clip=f, T=T); c.fill('67,169! 69.4,171.6 67.6,174.2 65,171.4!', 'lip', 0, clip=f, T=T); c.ink('69.6,166.4,.8 63,166.4,1.1 57.6,166.6,1 53.6,164.4,.4', 1.7, mat='lip', tone=3, taper=None, T=T); c.shade('67,181! 63,183.6 58,182.4 63,186.2!', 2, clip=f, T=T)
    for x, y in ((38, 131), (47, 129.6), (52, 135)): c.fill(disc(x, y, 1.15, 1.0, 8), 'freck', clip=f, T=T)
    # hair: the same steps as from the front, the ends of the back leave last
    layer(c, T, blow(['-54,110,34 -60,170,36 -62,216,30 -78,258,20 -108,290,10 -150,296,0', '-38,120,34 -40,176,34 -38,226,28 -48,274,18 -72,310,9 -102,326,0', '-16,130,26 -18,184,24 -12,234,18 -16,280,10 -28,314,5 -44,332,0', '0,140,12 0,190,12 8,236,9 6,274,4 -2,304,0'], wind), cast=(3, 6), cut=['-52,150 -52,200 -58,244', '-28,160 -26,214 -30,256'], hi=['~-68,170,0 -70,200,6 -74,226,0'])
    layer(c, T, ['-66,40,26 -84,84,28 -92,118,18 -104,142,8 -120,152,0', '-50,60,34 -72,120,32 -74,160,22 -86,190,10 -108,208,0', '-30,70,34 -42,130,32 -42,174,20 -48,206,9 -64,228,0', '-6,70,28 -10,130,26 -4,170,16 -6,204,7 -18,226,0'], cast=(2, 5), cut=['-72,74 -80,116 -84,136', '-52,84 -58,140 -58,166', '-24,90 -28,140 -26,170'], hi=['~-84,72,0 -88,94,6 -92,112,0'])
    layer(c, T, ['4,6,20 22,40,34 22,86,30 16,126,20 18,156,11 6,190,0', '16,4,20 40,38,26 42,74,16 38,96,8 30,114,0', '24,4,20 54,36,26 57,70,17 55,90,8 49,106,0', '30,4,18 62,34,20 69,64,14 69,84,7 66,102,0', '-20,6,20 -10,44,34 -8,92,28 -12,130,16 -22,158,0', '-40,14,24 -44,50,38 -46,94,26 -56,124,12 -72,142,0', '-52,24,26 -74,52,24 -86,80,13 -98,102,0'],
          ['-84,58! -86,42 -76,20 -54,0 -26,-11 4,-13 32,-7 54,8 67,30 72,50! 40,50 0,60 -50,60!'], cast=(2, 5), sh=['~-20,-14,16 -40,6,9 -62,30,0', '~-14,-14,16 -20,8,9 -26,34,0', '~-10,-14,18 0,10,10 8,36,0', '~-6,-14,16 18,4,9 40,26,0'], hi=['~-60,24,0 -70,40,6 -78,60,0', '~-30,22,0 -34,42,8 -36,66,0', '~14,22,0 26,44,8 28,70,0', '~44,20,0 54,38,5 58,58,0'],
          cut=['-16,2 8,30 6,70 2,100', '-12,0 24,20 40,44 32,78', '-26,4 -26,40 -30,78', '-34,2 -60,30 -66,62', '20,2 46,22 54,48', '-4,40 -4,64 0,86'], st=['-34,-4 -66,16 -80,50', '10,-6 46,10 64,40'])

def install(mod):
    """Put this head on every drawing of skip.py. The hair falls over the shoulder, so it is drawn once more after the shoulder pad."""
    mod.MATS.update(MATS_A); mod.HARD.update(MATS_A); mod.hair_back, mod.hair_tails, mod.face = hair_back, hair_tails, face
    def front(c, T, wind=0): c.late = (T, wind); hair_front(c, T, wind)
    pad = mod.__dict__.setdefault('_pad_near', mod.pad_near)
    def pad_near(c):
        pad(c); g, c.G = c.G, None; T, wind = c.late; hair_tails(c, T, wind); hair_front(c, T, wind); c.G = g
    mod.hair_front, mod.pad_near = front, pad_near

# ------------------------------------------------------------------ pictures
def study(mood, path, k=2.8, w=800, h=840):
    install(S)
    if mood == 'side': c = S.canvas(600, 620, 1.9, 270, 40, 2, 1.5); head_side(c, M.at(0, 0, -4)); c.rimlight(2.2); S.on_paper(c.rgba(w=6)).save(path); return
    if mood == 'hero': cs = S.two(900, 960, 1, 0, 0, 1.05, 2); S.hero(cs); S.on_paper(S.merge(cs)).save(path); return
    c = S.canvas(w, h, k, -272*k, -36*k, 2, 1.6); S.portrait(c, mood, *dict(sly=(0, 0), attack=(9, 12), hit=(-14, -40))[mood]); S.on_paper(c.rgba(w=6)).save(path)
if __name__ == '__main__':
    if sys.argv[1:2] == ['study']: study(sys.argv[2], sys.argv[3])

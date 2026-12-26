"""HYPERGIANT, arena A: THE EYEWITNESS. The painting of the stage as the match camera sees it, made only with numpy, scipy and PIL.
Run: python3 art/concepts/world/arena_a.py [main|wide|phone|all] [scale]      -> out/world/arena_a.png, arena_a_far.png, arena_a_phone.png, arena_a_grey.png
Units are game units (1 u = 0.1 Godot units), x right, y up, z towards the camera. The camera is the one of game/data/camera.json (fov 20).
Everything far away is painted in "sky units": where it stands in the main picture, seen from the main camera. sky_at() moves it the way a real camera would."""
import os, sys, time
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
OUT = os.path.join(ROOT, 'out/world')
FIG = os.path.join(ROOT, 'out/concepts/v2/approved')
F32 = np.float32
CORE = np.array([-37.0, 65.0])      # the white core, in sky units
HOME = np.array([0.0, 26.0]); HOME_H = 120.0      # main camera: centre and height of the picture in u

def rgb(h): h = h.lstrip('#'); return np.array([int(h[i:i+2], 16) for i in (0, 2, 4)], F32) / 255
def smooth(a, b, x): t = np.clip((x - a) / (b - a + 1e-9), 0, 1); return t * t * (3 - 2 * t)
def mix(img, col, a):
    """Lay a colour over the picture. a = 0..1 per pixel."""
    a = np.asarray(a, F32)[..., None]; img += (np.asarray(col, F32) - img) * a; return img
def add(img, col, a): img += np.asarray(col, F32) * np.asarray(a, F32)[..., None]; return img
def ramp(x, stops):
    """Colour ramp. stops = [(value, '#hex'), ...]"""
    xs = [s[0] for s in stops]; cs = np.array([rgb(s[1]) for s in stops])
    return np.stack([np.interp(x, xs, cs[:, k]) for k in range(3)], -1).astype(F32)

# ---------------------------------------------------------------- noise
_G = np.random.default_rng(1181).random((64, 64, 64)).astype(F32) * 2 - 1      # 1181: the year people saw the star explode whose remnant looks like a dandelion (Pa 30)
def noise(x, y, z=0.0, seed=0):
    x = np.asarray(x, F32) + seed * 7.31; y = np.asarray(y, F32) + seed * 3.17; z = np.broadcast_to(np.asarray(z, F32) + seed * 11.7, x.shape)
    def f(v): i = np.floor(v); t = v - i; return i + t * t * (3 - 2 * t)
    return nd.map_coordinates(_G, [f(x), f(y), f(z)], order=1, mode='grid-wrap').astype(F32)
def fbm(x, y, z=0.0, o=4, seed=0, gain=0.5):
    s = 0; a = 1; n = 0
    for k in range(o): s = s + a * noise(x * 2**k, y * 2**k, np.asarray(z) * 2**k, seed + k); n += a; a *= gain
    return s / n
def ridge(x, y, z=0.0, o=3, seed=0):
    s = 0; a = 1; n = 0
    for k in range(o): s = s + a * (1 - np.abs(noise(x * 2**k, y * 2**k, np.asarray(z) * 2**k, seed + k)) * 2.0); n += a; a *= 0.5
    return s / n

# ---------------------------------------------------------------- camera
class Cam:
    def __init__(s, w, h, cx, cy, high): s.w, s.h, s.c, s.high = w, h, np.array([cx, cy], float), high; s.f = h / (2 * np.tan(np.radians(10))); s.D = high / (2 * np.tan(np.radians(10)))
    def px(s, x, y, z=0.0): k = s.f / (s.D - np.asarray(z, float)); return s.w / 2 + (np.asarray(x) - s.c[0]) * k, s.h / 2 - (np.asarray(y) - s.c[1]) * k
    def sky(s, depth):
        """How a layer at this depth (u behind the fight), painted in sky units, lies on the screen: scale and where the sky point HOME lands."""
        d0 = HOME_H / (2 * np.tan(np.radians(10))); grow = (d0 + depth) / d0; k = s.f / (s.D + depth) * grow
        off = (HOME - s.c) * s.f / (s.D + depth); return k, s.w / 2 + off[0], s.h / 2 - off[1]
    def sky_xy(s, depth, rows=None):
        k, ox, oy = s.sky(depth); X = (np.arange(s.w, dtype=F32) + .5 - ox) / k + HOME[0]; Y = -(np.arange(s.h, dtype=F32) + .5 - oy) / k + HOME[1]
        return np.meshgrid(X, Y)

# ---------------------------------------------------------------- layer 5: the star that burst
FAR = 900.0                              # how far behind the fight it stands
def ring(x, y, c, R, squash, lump, seed):
    """Signed distance (u, about) from the edge of a lumpy shell of gas. Minus is inside."""
    dx = x - c[0]; dy = (y - c[1]) / squash; r = np.sqrt(dx * dx + dy * dy) + 1e-6; ux = dx / r; uy = dy / r
    n = lump * (noise(ux * 1.6, uy * 1.6, 0.3, seed) + 0.5 * noise(ux * 4.3, uy * 4.3, 1.3, seed + 1) + 0.22 * noise(ux * 11, uy * 11, 2.2, seed + 2))
    return r - R * (1 + n), ux, uy

def sky(x, y, px, cam=None, plain=False):
    """The far picture at any sky points. px = one pixel in sky units."""
    cx = x - CORE[0]; cy = y - CORE[1]; r = np.sqrt(cx * cx + cy * cy) + 1e-4; ux = cx / r; uy = cy / r
    img = ramp(y * 0.8 + x * 0.25 + 14 * fbm(x * .012, y * .012, 0, 3, 3), [(-90, '#060a2e'), (-20, '#0b144e'), (40, '#12217a'), (120, '#0b1356')])
    g = fbm(x * .017 + .3 * noise(x * .03, y * .03, 4), y * .021, 2, 5, 9) - (9 if plain else 0); mix(img, rgb('#1a3098'), .55 * smooth(.03, .12, g)); mix(img, rgb('#2747ba'), .5 * smooth(.20, .26, g))
    M = (-2, 53)
    # shells, from the outside in: every front is hard outside and fades inwards
    for R, sq, lump, seed, edge, body, deep, a in ((180, .84, .04, 31, '#6f8cf0', '#1c37a4', 24, .55), (151, .85, .045, 33, '#8f86f6', '#27309f', 26, .8), (126, .86, .045, 35, '#ee86ae', '#2c2b97', 26, .95), (106, .865, .035, 37, '', '', 60, 1.0)):
        d, vx, vy = ring(x, y, M, R, sq, lump, seed); e = smooth(px * .7, -px * .7, d)
        if not edge: break
        if plain and R != 126: continue
        thr = noise(vx * 30, vy * 30, d * .01, seed) * .6 + noise(vx * 64, vy * 64, d * .02, seed + 1) * .4      # threads that run outwards
        mix(img, rgb(body), a * e * (.35 + .65 * np.exp(d / deep))); mix(img, rgb(edge), a * e * np.exp(d / 3.5) * (.45 + .55 * smooth(-.2, .3, noise(vx * 5, vy * 5, 1, seed)))); mix(img, rgb(edge), a * .38 * e * smooth(.12, .3, thr) * np.exp(d / 14) * (0 if plain else 1))
    if cam: stars(img, cam)
    body = ramp(r + 6 * fbm(x * .03, y * .03, 7, 3, 51), [(0, '#fffbea'), (8, '#fff0c4'), (17, '#ffda86'), (30, '#fdbb68'), (47, '#f8a06a'), (68, '#f28e7c'), (94, '#ea8790'), (124, '#dd86a6'), (150, '#c784bd')])
    img += (body - img) * e[..., None]
    # inner shells: only a few steps of lightness, so that the fight stays calm
    for R, seed, c, col in ((44, 41, (-29, 62), '#ffd68c'), (80, 43, (-17, 55), '#ffb898')):
        d1, vx, vy = ring(x, y, c, R, .95, .06, seed); mix(img, rgb(col), .55 * smooth(px, -px, d1) * np.exp(d1 / 8))
    # clumps that break through the last front from the inside: long heads, dark behind, all pointing away from the star
    if not plain:
        f = np.sqrt(noise(vx * 17, vy * 17, r * .014, 81) ** 2 + .004) * 1.7 + .5 * np.sqrt(noise(vx * 41, vy * 41, r * .03, 82) ** 2 + .004) * 1.7; g1 = f + .058 * (d + 8.5) + .25 * noise(vx * 3, vy * 3, .5, 84)
        mix(img, rgb('#cf6a8c'), .55 * smooth(.98, 1.04, g1) * e); mix(img, rgb('#93489a'), .55 * smooth(1.30, 1.38, g1) * e)
    s = noise(ux * 9, uy * 9, .2, 61) * .6 + noise(ux * 23, uy * 23, .7, 62) * .4; add(img, (.09, .075, .06), smooth(.02, .12, s) * e * smooth(12, 50, r) * .5)      # shafts of light
    thr = noise(ux * 40, uy * 40, r * .006, 63) * .6 + noise(ux * 83, uy * 83, r * .012, 64) * .4; mix(img, rgb('#fff0dc'), .75 * smooth(.16, .34, thr + .3 * np.exp(d / 5)) * e * np.exp(d / 10))      # threads in the last front
    mix(img, rgb('#ffe9dc'), .9 * e * np.exp(d / 1.6))
    k = dict(x=x, y=y, r=r, ux=ux, uy=uy, px=px)
    pulsar(img, cx, cy, r, px)
    return img, k

def pulsar(img, cx, cy, r, px):
    """The core: a white point, the thin tilted rings of its wind and two short jets, as round the star in the Crab nebula."""
    mix(img, rgb('#fff6da'), .95 * np.exp(-(r / 8.5) ** 1.4)); t = np.radians(24); a = cx * np.cos(t) + cy * np.sin(t); b = -cx * np.sin(t) + cy * np.cos(t)
    for R, w, al in ((9, .34, .95), (14.5, .26, .8), (22, .2, .6)):
        q = np.hypot(a, b / .30); d = np.abs(q - R) * np.where(q > 1e-3, np.sqrt((a * a + b * b / .30 ** 4)) / np.maximum(q, 1e-3), 1) ** -1 * 1.0
        mix(img, (1, 1, .97), al * smooth(w + px, w * .4, d) * (.35 + .65 * smooth(-R, R * .4, -b * 3 - a * .3 + R * .2)))
    mix(img, (1, 1, .97), .85 * smooth(px, -px, np.abs(a) - .75 * np.clip(1 - np.abs(b) / 27, 0, 1) ** 1.2) * (np.abs(b) < 27))
    mix(img, (1, 1, 1), smooth(2.9 + px, 2.9 - px, r))

def stars(img, cam):
    k, ox, oy = cam.sky(FAR); g = np.random.default_rng(5); n = 2200; X = g.uniform(-260, 260, n); Y = g.uniform(-190, 220, n); s = g.pareto(2.3, n) * .10 + .07; h, w = img.shape[:2]
    for a, b, q, t in zip((X - HOME[0]) * k + ox, oy - (Y - HOME[1]) * k, s, g.random(n)):
        R = min(q, .42) * k; i0 = int(b - R - 2); j0 = int(a - R - 2); i1 = int(b + R + 3); j1 = int(a + R + 3)
        if i0 < 0 or j0 < 0 or i1 > h or j1 > w: continue
        yy, xx = np.mgrid[i0:i1, j0:j1]; m = np.clip(R + .5 - np.hypot(xx + .5 - a, yy + .5 - b), 0, 1) * min(1, .55 + R * .5); c = rgb('#dfe8ff') if t < .75 else rgb('#ffd9b0')
        mix(img[i0:i1, j0:j1], c, m)

# ---------------------------------------------------------------- layer 3 and 4: drifting rock and its long shadows
def rock(img, cam, depth, x, y, size, seed, stretch=(1, 1), turn=0.0, cols=('#ffd9a8', '#f59a7e', '#a34c8c', '#40318f', '#232c80', '#131a58')):
    """A rock cut out of space by planes: every facet is flat and exact. The star stands behind it, so it shows a lit edge and a dark face."""
    k, ox, oy = cam.sky(depth); X = ox + (x - HOME[0]) * k; Y = oy - (y - HOME[1]) * k; A = size * k; R = A * 1.5; h, w = img.shape[:2]
    j0, j1, i0, i1 = max(0, int(X - R)), min(w, int(X + R) + 1), max(0, int(Y - R)), min(h, int(Y + R) + 1)
    if j0 >= j1 or i0 >= i1: return
    q2 = 2 if size * k < 220 else 1; yy, xx = np.meshgrid(i0 + (np.arange((i1 - i0) * q2, dtype=F32) + .5) / q2, j0 + (np.arange((j1 - j0) * q2, dtype=F32) + .5) / q2, indexing='ij'); u = (xx - X) / A; v = -(yy - Y) / A; c, s = np.cos(turn), np.sin(turn); u, v = (u * c + v * s) / stretch[0], (-u * s + v * c) / stretch[1]
    g = np.random.default_rng(seed); shape = u.shape; top = np.full(shape, -9, F32); N = np.zeros(shape + (3,), F32); body = np.zeros(shape, bool); big = size > 5; cover = np.full(shape, -9, F32); J = np.zeros(shape, F32)
    def ball(n, lo, hi): q = g.normal(size=(n, 3)); q /= np.linalg.norm(q, axis=1)[:, None]; return q, g.uniform(lo, hi, n)
    for lobe in range(4 if big else 2):
        o = np.array([0, 0, 0.]) if lobe == 0 else g.normal(size=3) * np.array([.42, .42, .2]); q = 1.0 if lobe == 0 else g.uniform(.45, .72)
        n, hh = ball(70 if big else 22, .86, 1.0); n2, h2 = ball(6, .66, .84); n = np.vstack([n, n2]); hh = np.concatenate([hh, h2]) * q      # many small facets, a few deep cuts
        up = np.full(shape, 9, F32); lo = np.full(shape, -9, F32); who = np.zeros(shape, int); own = g.uniform(-.09, .09, len(n))
        for m, (a, b) in enumerate(zip(n, hh)):
            t = ((b - a[0] * (u - o[0]) - a[1] * (v - o[1])) / (a[2] if abs(a[2]) > 1e-3 else 1e-3)).astype(F32)
            if a[2] > 0: who = np.where(t < up, m, who); up = np.minimum(up, t)
            else: lo = np.maximum(lo, t)
        gap = up - lo; hit = (gap > 0) & (up + o[2] > top); N[hit] = n[who][hit]; J[hit] = own[who][hit]; top = np.where(hit, up + o[2], top); cover = np.maximum(cover, gap)
    a = smooth(0, 2.4 / A, cover); L = np.array([CORE[0] - x, CORE[1] - y]); L = L / np.linalg.norm(L); L = np.array([L[0] * c + L[1] * s, -L[0] * s + L[1] * c, .10]); P = np.stack([u, v, top], -1)
    if big:      # craters: bowls pressed into the facets
        placed = []      # one large bowl and two tiny ones, well apart: two of the same size next to each other read as eyes
        for m in range(60):
            if len(placed) == 3: break
            i, j = g.integers(shape[0]), g.integers(shape[1])
            if cover[i, j] <= .35 or top[i, j] < .3 or any(np.hypot(*(P[i, j, :2] - q)) < .5 for q in placed): continue
            size0 = (.24, .05, .07)[len(placed)]; placed.append(P[i, j, :2])
            Q = (P - P[i, j]) / size0; q = np.linalg.norm(Q, axis=-1); w = (smooth(1.02, .92, q) * 1.25 - smooth(.98, 1.05, q) * smooth(1.28, 1.1, q) * .8)[..., None]; N = N - Q * w; N /= np.linalg.norm(N, axis=-1)[..., None] + 1e-6
    f = N @ L.astype(F32) + J + .012 * fbm(u * 5 + seed, v * 5, top * 2, 3, seed % 50); e = lambda q: smooth(q - .02, q + .02, f); fill = N @ np.array([-L[0] * .7, -L[1] * .7, .35], F32)
    C = np.empty(shape + (3,), F32); C[:] = rgb(cols[5]); mix(C, rgb(cols[4]), smooth(.28, .32, fill)); mix(C, rgb(cols[3]), e(-.06)); mix(C, rgb(cols[2]), e(.22)); mix(C, rgb(cols[1]), e(.45)); mix(C, rgb(cols[0]), e(.72))
    dn = lambda t: t.reshape(i1 - i0, q2, j1 - j0, q2, -1).mean((1, 3)); a3 = dn(a[..., None]); img[i0:i1, j0:j1] = img[i0:i1, j0:j1] * (1 - a3) + dn(C * a[..., None])

def shadow(img, cam, depth, x, y, size, col, strength, long=260.0):
    """The long shadow behind a rock: a wedge of dark gas between the two lines that touch it, seen from the star."""
    k, ox, oy = cam.sky(depth); h, w = img.shape[:2]; P = np.array([x, y], float); d = P - CORE; D = np.linalg.norm(d); d /= D; n = np.array([-d[1], d[0]]); a = np.arcsin(min(.9, size * .82 / D))
    X, Y = cam.sky_xy(depth); rx = X - CORE[0]; ry = Y - CORE[1]; al = rx * d[0] + ry * d[1]; ac = rx * n[0] + ry * n[1]; half = al * np.tan(a) * .96; soft = 1.2 / k + np.clip(al - D, 0, None) * .012
    m = smooth(soft, -soft, np.abs(ac) - half) * smooth(-size * .2, size * .3, al - D) * (1 - smooth(long * .15, long, al - D))
    mix(img, rgb(col), strength * m)

# what drifts where: depth, x, y, size, seed, stretch, turn, strength of its shadow
ROCKS = [
    (620, 66, 80, 3.2, 11, (1.2, .8), .3, .5), (620, -92, 47, 3.4, 12, (1, .8), 1.0, .55), (620, 95, 30, 2.6, 13, (1.2, .8), .5, .45), (620, 112, 66, 5, 14, (1, .8), .2, .5), (620, -112, 78, 4.4, 15, (1, .85), .9, .5),
    (620, 34, -30, 3.0, 16, (1.2, .8), 2, .5), (620, -44, -26, 2.4, 17, (1, .9), .4, .5), (620, 8, -44, 4, 18, (1.3, .8), .2, .5),
    (300, -88, -12, 9.5, 52, (1.15, .85), .5, .8), (300, 76, -27, 6.5, 49, (1.2, .8), 2.6, .75), (300, 138, 34, 10, 43, (1, .8), .7, .7), (300, -140, 24, 12, 42, (1, .8), .2, .7),
    (90, 104, -14, 15, 55, (1.1, .85), .4, .85), (90, -118, -46, 18, 53, (1.2, .85), .1, .85), (90, 52, -66, 12, 44, (1.2, .8), 1.2, .8)]
def drift(img, cam, near, far):
    for r in [q for q in ROCKS if near <= q[0] < far]: shadow(img, cam, *r[:4], '#262a86' if r[0] < 500 else '#74358f', r[7])
    g = np.random.default_rng(77); bits = []
    while len(bits) < 170:
        x, y = g.uniform(-170, 170), g.uniform(-90, 120)
        if abs(x) < 84 and -6 < y < 84: continue
        if g.random() > np.exp(-((y + 20 - .22 * x) / 34) ** 2) + .15: continue
        bits.append((g.uniform(250, 800), x, y, min(2.2, .35 + g.pareto(2.2) * .3), int(g.integers(100, 9999)), (1.2, .75), g.uniform(0, 3)))
    for r in sorted([q[:7] for q in ROCKS if near <= q[0] < far] + [q for q in bits if near <= q[0] < far], key=lambda q: -q[0]): rock(img, cam, *r)

# ---------------------------------------------------------------- layer 2: the arena, real 3D, drawn with a depth buffer
DECK, FACE, GROOVE, HULL, BELLY, TIP, RIM, INNER, LAMP, PLATE, GOLD = range(11)
class Mesh:
    def __init__(s): s.t = []; s.m = []; s.g = []      # triangles, material, group (which piece)
    def quad(s, a, b, c, d, m, g=0): s.t += [(a, b, c), (a, c, d)]; s.m += [m, m]; s.g += [g, g]
    def loft(s, rows, mats, g=0):
        """rows = list of cross-sections with the same number of points; mats = material of each strip between two points."""
        for A, B in zip(rows, rows[1:]):
            for i, m in enumerate(mats): s.quad(A[i], B[i], B[i + 1], A[i + 1], m, g)

def slab(M, x0, x1, y, zf, zb, face, plate, hull, sh, g, tip):
    """One floating wing: line of light, pearl edge, dark gap, pearl plates that swell towards the middle, a line of gold and a graphite keel under it."""
    c = (x0 + x1) / 2; W = (x1 - x0) / 2; rows = []; gap = face * .26
    for t in np.linspace(-1, 1, 161):
        q = abs(t); S = float(smooth(sh[0], sh[1], q)); r = max(1 - q, 0) ** .5; f = zf * (.45 + .55 * (1 - q ** 3)); b = zb * (.32 + .68 * (1 - q ** 2.4)); n = (W - tip) / W
        P = lambda k, yy, z: (c + t * W * k, y + yy, z)
        y1 = -face - gap; y2 = y1 - plate[0] * r ** .3 - plate[1] * S; y3 = y2 - hull[0] * r - hull[1] * S
        rows.append([P(1, 0, b), P(1, 0, f), P(1, -.16 * face, f), P(n, -face, f - .5), P(n * .99, -face, f - 3), P(n * .985, y1, f - 3), P(n * .98, y1, f - 1.0), P(n * .95, y2, f - 1.8 - 1.2 * S), P(n * .95, y2 - .09 * face, f - 1.8 - 1.2 * S), P(n * .90, y3, f * .15 - 1.5), P(n * .90, y3, b * .5), P(1, 0, b)])
    M.loft(rows, [DECK, LAMP, FACE, GROOVE, GROOVE, GROOVE, PLATE, GOLD, HULL, BELLY, BELLY], g)

LENS = (0.0, -31.0, 20.5)      # the great lens under the floor: middle and radius
def mount(M):
    """The arm that holds the lens: a crescent. The right half broke off, its point drifts beside it."""
    lx, ly, R = LENS
    def arc(a0, a1, w0, w1, dx=0, dy=0, g=5, n=70, blunt=(0, 0)):
        rows = []
        for t in np.linspace(0, 1, n):
            a = np.radians(a0 + (a1 - a0) * t); w = np.interp(t, *w0) if isinstance(w0, tuple) else w0 + (w1 - w0) * t; z = 7.5
            p = lambda r, z, sl=0: (lx + dx + r * np.cos(a + sl), ly + dy + r * np.sin(a + sl), z)
            rows.append([p(R - .2, -4), p(R - .2, z - 2.2), p(R + min(1.0, w * .3), z - .2), p(R + min(1.6, w * .4), z), p(R + w * .72, z), p(R + w, z - 2.4), p(R + w * .9, -6)])
        M.loft(rows, [INNER, RIM, LAMP, PLATE, HULL, BELLY], g)
        for r in (rows[0], rows[-1]):
            for i in range(1, len(r) - 1): M.quad(r[0], r[i], r[i + 1], r[i + 1], GROOVE, g)
    arc(90, 262, ([0, .2, .55, 1], [7.5, 8.5, 5.0, .5]), 0)
    arc(90, 9, ([0, .25, 1], [7.5, 8.5, 5.2]), 0)
    arc(-7, -66, ([0, .4, 1], [4.6, 3.6, .4]), 0, 3.4, -2.2, 6)

def arena():
    M = Mesh()
    slab(M, -80, 80, 0, 11, -34, 3.6, (1.3, 5.2), (2.2, 6.0), (.74, .16), 1, 3.6)
    for g, (x0, x1, y) in enumerate(((-60, -22, 27), (22, 60, 27), (-19, 19, 54))): slab(M, x0, x1, y, 6.5, -13, 1.9, (.55, .75), (.7, 1.15), (1.0, .30), 2 + g, 2.4)
    for x, y in ((-41, 27), (41, 27), (0, 54)):      # what they float on: one short line of light
        for a, b, h in ((-6.5, 6.5, .42),): M.quad((x + a, y - 5.0, 3.6), (x + b, y - 5.0, 3.6), (x + b - .8, y - 5.0 - h, 3.6), (x + a + .8, y - 5.0 - h, 3.6), GOLD, 9)
    mount(M); return M

def remains():
    """What else is left of the observatory: pieces of the great ring the lens once sat in, far behind the fight."""
    M = Mesh(); z = -240.0; k = (340.3 - z) / 340.3; R = 113 * k; cx, cy = 0.0, 26 + (22 - 26) * k
    for g, (a0, a1, w0, w1) in enumerate(((-40, -13, 12, 17), (20, 47, 17, 9), (166, 203, 15, 18), (243, 256, 8, 11))):
        rows = []
        for t in np.linspace(0, 1, 60):
            a = np.radians(a0 + (a1 - a0) * t); w = w0 + (w1 - w0) * t; p = lambda r, dz, sl=0: (cx + r * np.cos(a + sl * (1 - 2 * t)), cy + r * np.sin(a + sl * (1 - 2 * t)), z + dz)
            br = lambda k: [.0, .035, -.01, .05, .015, .06, .0, .03][k]
            rows.append([p(R + .6, -7, .03), p(R, 0, br(1)), p(R + .9, 1, br(1)), p(R + w * .42, 1, br(3)), p(R + w * .46, -2, br(3)), p(R + w * .52, -2, br(4)), p(R + w * .56, 0, br(5)), p(R + w, -9, .02), p(R + w * .9, -24, .02)])
        M.loft(rows, [INNER, LAMP, PLATE, GROOVE, GROOVE, GROOVE, HULL, BELLY], 20 + g)
    return M

def raster(cam, M, ss):
    """Depth buffer: which triangle every pixel sees, and where in the world that is."""
    W, H = cam.w * ss, cam.h * ss; T = np.array(M.t, float); w = 1 / (cam.D - T[..., 2]); X = (cam.w / 2 + (T[..., 0] - cam.c[0]) * cam.f * w) * ss; Y = (cam.h / 2 - (T[..., 1] - cam.c[1]) * cam.f * w) * ss
    zb = np.zeros((H, W), F32); idb = np.full((H, W), -1, np.int32); n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); ln = np.linalg.norm(n, axis=1); n = n / np.maximum(ln, 1e-9)[:, None]
    eye = np.array([cam.c[0], cam.c[1], cam.D]) - T[:, 0]; n *= np.where((n * eye).sum(1) < 0, -1, 1)[:, None]
    for i in range(len(T)):
        if ln[i] < 1e-9: continue
        x, y, q = X[i], Y[i], w[i]; j0, j1, i0, i1 = max(0, int(x.min() - .5)), min(W, int(x.max() + 1.5)), max(0, int(y.min() - .5)), min(H, int(y.max() + 1.5))
        if j0 >= j1 or i0 >= i1: continue
        ar = (x[1] - x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (y[1] - y[0])
        if abs(ar) < 1e-6: continue
        px = np.arange(j0, j1) + .5; py = (np.arange(i0, i1) + .5)[:, None]
        b1 = ((px - x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (py - y[0])) / ar; b2 = ((x[1] - x[0]) * (py - y[0]) - (px - x[0]) * (y[1] - y[0])) / ar; b0 = 1 - b1 - b2
        z = b0 * q[0] + b1 * q[1] + b2 * q[2]; Z = zb[i0:i1, j0:j1]; hit = (b0 >= -1e-6) & (b1 >= -1e-6) & (b2 >= -1e-6) & (z > Z)
        Z[hit] = z[hit]; idb[i0:i1, j0:j1][hit] = i
    return zb, idb, n.astype(F32)

def paint_arena(cam, M, ss=2, haze=0.0):
    zb, idb, n = raster(cam, M, ss); on = idb >= 0; H, W = on.shape; m = np.where(on, np.array(M.m)[idb], -1); grp = np.where(on, np.array(M.g)[idb], 0); N = n[idb]
    d = np.where(on, 1 / np.maximum(zb, 1e-9), 1); wz = cam.D - d; wx = ((np.arange(W) + .5) / ss - cam.w / 2)[None] * d / cam.f + cam.c[0]; wy = -((np.arange(H) + .5) / ss - cam.h / 2)[:, None] * d / cam.f + cam.c[1]
    C = np.zeros((H, W, 3), F32); u = ss * cam.f / cam.D      # screen pixels per unit
    toc = np.stack([CORE[0] - wx, CORE[1] + 6 - wy], -1); toc /= np.linalg.norm(toc, axis=-1)[..., None]; f = N[..., 0] * toc[..., 0] * .8 + N[..., 1] * toc[..., 1] * .8 - N[..., 2] * .12
    far = np.clip(np.hypot(wx - CORE[0], wy - CORE[1]) / 150, 0, 1)
    def put(k, c): q = m == k; C[q] = (c[q] if getattr(c, 'ndim', 0) == 3 else c)
    line = lambda a, w: smooth(w, w * .4, np.abs(a))
    # deck: pearl in the light of the star
    c = ramp(far, [(.1, '#ffeccb'), (.45, '#fbd6bd'), (.9, '#efbcb8')]); depth_in = np.clip((8 - wz) / 40, 0, 1); mix(c, rgb('#dd8f92'), .6 * smooth(.30, .8, depth_in)); w = 80 / 3 if ss * cam.f > 0 else 1
    seam = np.where(grp == 1, np.abs(((wx + 40) % 32) - 16), np.abs(np.abs(wx - np.select([grp == 2, grp == 3], [-41, 41], 0)) - 9.5)); mix(c, rgb('#a75d86'), .7 * line(seam, .17)); put(DECK, c)
    # edge: a line of light, then pearl in shade. The last part before a ledge is graphite, so that the end of the floor is easy to see
    end = np.where(grp == 1, 80 - np.abs(wx), 99); put(LAMP, rgb('#fffdf0')); c = np.empty_like(C); c[:] = rgb('#a9a8e6'); mix(c, rgb('#c9c6f6'), smooth(10, -40, wx) * .8); mix(c, rgb('#3b3f8a'), smooth(9.1, 8.9, end)); mix(c, rgb('#3b3a86'), .95 * line(seam, .2)); put(FACE, c)
    put(GROOVE, rgb('#0f1240'))
    c = np.empty_like(C); c[:] = rgb('#8583cc'); mix(c, rgb('#9f9ce0'), smooth(14, -14, wx - 13.3 * np.sign(wx)) * .0 + smooth(30, -60, wx) * .7); mix(c, rgb('#5a56a6'), smooth(-3.5, -9, wy) * (grp == 1) * .8); sh = (wx + wy * 1.1 + 47) % 70; mix(c, rgb('#c9c7fa'), (smooth(0, .3, sh) * smooth(9, 8.7, sh) + smooth(11, 11.3, sh) * smooth(13, 12.7, sh)) * .75 * (grp < 5)); mix(c, rgb('#ffd2ac'), smooth(.55, .6, f)); put(PLATE, c)
    put(GOLD, rgb('#ffc168'))
    c = np.empty_like(C); c[:] = rgb('#2a2c6c'); mix(c, rgb('#383a86'), smooth(20, -60, wx)); mix(c, rgb('#7c3f8c'), smooth(-.55, -.95, N[..., 1]) * .55); mix(c, rgb('#ffb99c'), smooth(.35, .4, f) * (grp < 5)); put(HULL, c)
    c = np.empty_like(C); c[:] = rgb('#1b1e58'); mix(c, rgb('#6c3a8e'), smooth(-.2, -.75, N[..., 1]) * .8); put(BELLY, c)
    c = np.empty_like(C); c[:] = rgb('#171a55'); mix(c, rgb('#ffcf8e'), smooth(.1, .3, f) * (grp < 20)); mix(c, rgb('#e58a5c'), (grp >= 20) * smooth(-.1, .1, f)); put(INNER, c)
    c = np.empty_like(C); c[:] = rgb('#8f8dd8'); mix(c, rgb('#ffe2b4'), smooth(.2, .3, f)); put(RIM, c)
    back = grp >= 20      # pieces far behind: in shade, blue, only the edge towards the star is lit
    for q, col in ((PLATE, '#4a4aa6'), (HULL, '#2b2f80'), (GROOVE, '#141a56'), (LAMP, '#ffd79a'), (BELLY, '#1c2168')): C[back & (m == q)] = rgb(col)
    aa = np.degrees(np.arctan2(wy - 20, wx)); q = back & ((m == PLATE) | (m == HULL)); a = np.zeros_like(wx, F32); a[q] = line(np.abs(((aa + 4.5) % 9) - 4.5), .10)[q]; mix(C, rgb('#1c2168'), a)
    # fine seams on the big hull, few and long; a graduated scale on the arm that holds the lens
    q = (m == PLATE) & (grp == 1); a = np.zeros_like(wx, F32); a[q] = (.9 * line(np.abs(((wx + 0) % 52) - 26), .24))[q]; mix(C, rgb('#2a2a70'), a)
    ang = np.degrees(np.arctan2(wy - LENS[1], wx - LENS[0])); rad = np.hypot(wx - LENS[0], wy - LENS[1]); k = np.abs(((ang + 2.5) % 5) - 2.5) * np.pi / 180 * rad; big = np.abs(((ang + 15) % 30) - 15) < 1
    q = (m == PLATE) & (grp >= 5); a = np.zeros_like(wx, F32); a[q] = (line(k, .16) * (rad - LENS[2] < np.where(big, 4.2, 2.9)) * (rad - LENS[2] > 1.9))[q]; mix(C, rgb('#ffe2a8'), a)
    if haze: C[on] += (rgb('#6a4aa8') - C[on]) * haze
    # hard rim of star light where a piece ends against the sky on the side of the star
    s = max(1, int(round(.20 * u))); lit = on & ~(np.roll(np.roll(on, s, 0), s, 1)); lit &= (N[..., 2] > .01) | (m != INNER); lit &= (m != DECK) & (m != LAMP) & (m != GOLD); mix(C, rgb('#ffd9b0'), nd.gaussian_filter((lit & ((grp < 20) | (m != HULL))).astype(F32), .5))
    A = on.astype(F32); box = lambda a: a.reshape(cam.h, ss, cam.w, ss, -1).mean((1, 3))
    return box(C * A[..., None]), box(A[..., None])[..., 0], box((((m == LAMP) | (m == GOLD)) & on).astype(F32)[..., None])[..., 0]

def lens(img, cam):
    """The great lens. It turns the sky behind it upside down and small: the whole burst hangs in the glass."""
    X, Y = cam.px(LENS[0], LENS[1], 2.0); k = cam.f / (cam.D - 2); R = LENS[2] * k; h, w = img.shape[:2]; j0, j1, i0, i1 = max(0, int(X - R - 2)), min(w, int(X + R + 3)), max(0, int(Y - R - 2)), min(h, int(Y + R + 3))
    if i0 >= i1: return
    yy, xx = np.mgrid[i0:i1, j0:j1].astype(F32); u = (xx + .5 - X) / R; v = -(yy + .5 - Y) / R; q = np.sqrt(u * u + v * v) + 1e-5; small = 150 * (1 + .9 * q ** 3)
    P, _ = sky(CORE[0] + 20 - (u - .10) * small, 24 - (v + .06) * small, 150 / R, None, True)
    st = np.random.default_rng(3)      # a few stars in the dark part of the glass
    for _ in range(26):
        a, b, z = st.uniform(-.95, .95), st.uniform(-.95, .95), st.uniform(.006, .014)
        if .55 < np.hypot(a, b) < .9: mix(P, rgb('#dfe8ff'), .9 * smooth(z + 1 / R, z, np.hypot(u - a, v - b)))
    mix(P, rgb('#1a1f74'), .75 * smooth(.80, 1.0, q)); a = smooth(1, 1 - 2 / R, q)
    side = (-u * .5 + v * .86) / q; mix(P, rgb('#fff3d6'), .95 * smooth(.35, .9, side) * smooth(.905, .915, q) * smooth(.965, .955, q)); mix(P, rgb('#8fb0ff'), .8 * smooth(.45, .95, -side) * smooth(.88, .89, q) * smooth(.955, .945, q))
    # one crack that starts where the arm broke off, thick at the rim, gone before the middle
    cr = np.random.default_rng(12)
    def crack(p, aim, n, th, step):
        for i in range(n):
            nonlocal P; aim2 = aim + cr.uniform(-.55, .55); o = np.array([np.cos(aim2), np.sin(aim2)]) * step * cr.uniform(.6, 1.3); w0, w1 = th * (1 - i / n), th * (1 - (i + 1) / n); t = np.clip(((u - p[0]) * o[0] + (v - p[1]) * o[1]) / (o @ o), 0, 1); w = np.maximum(w0 + (w1 - w0) * t, .3 / R); g = np.hypot(u - p[0] - t * o[0], v - p[1] - t * o[1])
            mix(P, rgb('#3a2c86'), .7 * smooth(w * 1.6 + .8 / R, w * .6, np.hypot(u - p[0] - t * o[0] - w * .9, v - p[1] - t * o[1] + w * .9))); mix(P, (1, 1, 1), .95 * smooth(w + .5 / R, w - .5 / R, g)); p = p + o
            if th > .012 and i in (2, 4, 6): crack(p, aim + (.95 if i % 4 else -.95), 4, w1 * .6, step * .8)
    crack(np.array([.985, .02]), np.radians(196), 10, .016, .105)
    img[i0:i1, j0:j1] += (P - img[i0:i1, j0:j1]) * a[..., None]

# ---------------------------------------------------------------- the four fighters
def figure(img, cam, name, x, y, flip=False, feet=None, middle=None, pale=False):
    """name, where the feet stand. Figures are 40 px per unit of standing height."""
    F = Image.open(f'{FIG}/{name}_figure.png').convert('RGBA'); F = F.transpose(Image.FLIP_LEFT_RIGHT) if flip else F; W, H = F.size; feet = feet if feet is not None else H; middle = middle if middle is not None else W / 2; middle = W - middle if flip else middle
    k = cam.f / cam.D / 40; X, Y = cam.px(x, y); A = np.asarray(F, F32) / 255; A[..., :3] *= A[..., 3:]; B = np.clip(np.stack([np.asarray(Image.fromarray(A[..., n]).resize((max(1, round(W * k)), max(1, round(H * k))), Image.BICUBIC), F32) for n in range(4)], -1), 0, 1); B[..., :3] = np.minimum(B[..., :3], B[..., 3:])
    j = int(round(X - middle * k)); i = int(round(Y - feet * k)); h, w = img.shape[:2]; i0, j0 = max(0, -i), max(0, -j); i1, j1 = min(B.shape[0], h - i), min(B.shape[1], w - j)
    if i1 <= i0 or j1 <= j0: return
    P = img[i + i0:i + i1, j + j0:j + j1]; b = B[i0:i1, j0:j1]
    if pale: w = max(1.0, .16 * cam.f / cam.D); al = np.pad(B[..., 3], 8); q = np.clip(1.2 - (nd.distance_transform_edt(al < .5) - w), 0, 1)[8 + i0:8 + i1, 8 + j0:8 + j1]; P[:] = P + (rgb('#d6e6ff') - P) * (q * .95)[..., None]
    P *= 1 - b[..., 3:]; P += b[..., :3]

def contact(img, cam, x, y, w, z=0.0, a=.55):
    """Shadow on the deck: it falls away from the star, towards us and to the right."""
    h = img.shape[0]; X, Y = cam.px(x, y, z); k = cam.f / cam.D; yy, xx = np.mgrid[0:img.shape[0], 0:img.shape[1]].astype(F32); u = (xx - X) / k; v = (yy - Y) / k; m = smooth(1.15, .85, np.hypot((u - v * 2.2 - w * .25) / w, (v - .05) / .55)); mix(img, rgb('#7a4a8e'), a * m)

FIGHT = [('skip', -41, 27, True, 675, 215), ('high_five', -16, 0, True, 976, 480), ('humph', 36, 47, False, None, None), ('qualm', 45, 1.5, False, 1120, 330)]
def lay(img, cam, M, ss, haze=0.0):
    C, A, G = paint_arena(cam, M, ss, haze); k = cam.f / cam.D; img *= 1 - A[..., None]; img += C
    for w, a in ((.5, .5), (1.8, .35)): g = nd.gaussian_filter(G, w * k); img += (rgb('#ffcf7a') * (1 - img)) * (np.clip(g * a * 2.2, 0, .7) * (1 - haze))[..., None]
def empty(cam, ss=2):
    x, y = cam.sky_xy(FAR); img, _ = sky(x, y, 1 / cam.sky(FAR)[0], cam); drift(img, cam, 260, 9999); lay(img, cam, remains(), 2, .12); drift(img, cam, 0, 260); lens(img, cam); lay(img, cam, arena(), ss); return img
def play(img, cam, people=FIGHT, pale=False):
    img = img.copy()
    for n, x, y, f, feet, mid in people:
        if n in ('skip', 'high_five'): contact(img, cam, x, y, 4.2 if n == 'skip' else 5.6)
        figure(img, cam, n, x, y, f, feet, mid, pale)
    embers(img, cam); return np.clip(img, 0, 1)

def embers(img, cam):
    """Front layer: a few sparks that fly outwards. Never where two fighters usually meet."""
    g = np.random.default_rng(9); n = 0
    while n < 46:
        x, y = g.uniform(-150, 150), g.uniform(-75, 110); z = g.uniform(-30, 60); q = g.uniform(.10, .26)
        if abs(x) < 82 and -8 < y < 76: continue
        n += 1; X, Y = cam.px(x, y, z); k = cam.f / (cam.D - z); d = np.array([x - CORE[0], y - CORE[1]]); d /= np.linalg.norm(d); R = int(6 * q * k + 3); i, j = int(Y), int(X)
        if i - R < 0 or j - R < 0 or i + R >= img.shape[0] or j + R >= img.shape[1]: continue
        yy, xx = np.mgrid[i - R:i + R + 1, j - R:j + R + 1]; u = (xx + .5 - X) / k; v = -(yy + .5 - Y) / k; al = u * d[0] + v * d[1]; ac = np.abs(-u * d[1] + v * d[0]); m = smooth(.5 / k, -.5 / k, np.maximum(al / 5 + ac, -al + ac) - q)
        mix(img[i - R:i + R + 1, j - R:j + R + 1], rgb('#fff0c8'), m * .95)

def save(img, path): Image.fromarray((np.clip(img, 0, 1) * 255 + .5).astype('uint8')).save(path)
if __name__ == '__main__':
    what = sys.argv[1] if len(sys.argv) > 1 else 'all'; sc = float(sys.argv[2]) if len(sys.argv) > 2 else 1.0; S = os.environ.get('SCR', OUT); os.makedirs(S, exist_ok=True); t = time.time()
    for name, w, h, y, high in (('main', 1920, 1080, 26, 120), ('wide', 1280, 720, 15, 170), ('phone', 844, 390, 26, 112)):
        if what not in (name, 'all'): continue
        cam = Cam(int(w * sc), int(h * sc), 0, y, high); e = empty(cam, 3 if name == 'phone' else 2); im = play(e, cam); f = {'main': '', 'wide': '_far', 'phone': '_phone'}[name]
        save(im, f'{S}/arena_a{f}.png'); save(e, f'{S}/arena_a{f}_empty.png'); print(name, round(time.time() - t, 1), 's', flush=True)
        if name == 'main': Image.open(f'{S}/arena_a.png').convert('L').resize((320, 180), Image.LANCZOS).save(f'{S}/arena_a_grey.png')

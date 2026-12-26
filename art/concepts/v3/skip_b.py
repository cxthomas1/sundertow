"""SKIP, direction B: "OUTLAW PILOT". Third round of concept art. Everything is drawn by code: numpy, scipy, PIL.
python3 art/concepts/v3/skip_b.py                 -> out/concepts/v3/skip_b.png and skip_b_figure.png
python3 art/concepts/v3/skip_b.py test head ...   -> pieces, large, for looking (out/concepts/v3/work/skip_b_*.png)
First half: the ink-and-tone engine of the second round (from art/concepts/v2/skip_draw.py) with three additions: fold(), tint(), glow lines.
Second half: the drawing. The figure is drawn in sheet pixels, sole at y = 918. Head, hands and boot have their own larger local units."""
import os, sys
import math, re
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

INK = (27, 16, 38)
L = np.array([-.52, -.62, .59]); L = L / np.linalg.norm(L)
hexc = lambda h: tuple(int(h.lstrip('#')[i:i+2], 16) for i in (0, 2, 4))

# ------------------------------------------------------------------ points and curves
def P(s):
    """'x,y x,y! ...' -> points. '!' = corner. A third number is a width (for lines)."""
    if not isinstance(s, str): return s
    out = []
    for t in s.split():
        c = t.endswith('!'); v = [float(q) for q in t.rstrip('!').split(',')]
        out.append((v[0], v[1], v[2] if len(v) > 2 else None, c))
    return out
def curve(s, closed=False, n=10):
    """Smooth line through the points, chord-length tangents (no overshoot), broken at corners. Returns N x 3 (x, y, w)."""
    p = P(s); m = len(p); X = np.array([q[:2] for q in p], float); W = [q[2] for q in p]; cor = [q[3] for q in p]
    W = np.array([1.0 if w is None else w for w in W])
    if m == 1: return np.array([[X[0][0], X[0][1], W[0]]])
    segs = m if closed else m - 1; out = []
    def vel(i):
        if cor[i] or (not closed and i in (0, m-1)): return None
        a, b, c = X[(i-1) % m], X[i], X[(i+1) % m]; d1, d2 = np.hypot(*(b-a)) + 1e-6, np.hypot(*(c-b)) + 1e-6
        return ((b-a)/d1*d2 + (c-b)/d2*d1)/(d1+d2)
    for i in range(segs):
        j = (i+1) % m; a, b = X[i], X[j]; d = np.hypot(*(b-a)) + 1e-6; va, vb = vel(i), vel(j)
        if va is None and vb is None: ma = mb = b-a
        elif va is None: mb = vb*d; ma = 1.5*(b-a) - .5*mb
        elif vb is None: ma = va*d; mb = 1.5*(b-a) - .5*ma
        else: ma, mb = va*d, vb*d
        k = max(1, min(12, int(d/12))) if (va is None and vb is None) else n        # straight edges get points too, so that they bend with the body
        for q in range(k):
            t = q/k; h = ((2*t**3-3*t*t+1), (t**3-2*t*t+t), (-2*t**3+3*t*t), (t**3-t*t))
            xy = h[0]*a + h[1]*ma + h[2]*b + h[3]*mb; e = t*t*(3-2*t); out.append((xy[0], xy[1], W[i]*(1-e) + W[j]*e))
    if not closed: out.append((X[-1][0], X[-1][1], W[-1]))
    return np.array(out)

class M:
    """Affine map. M.at(x, y, rot, sc, flip): local origin goes to x, y. a @ b = first b, then a."""
    def __init__(s, m): s.m = np.array(m, float)
    @staticmethod
    def at(x=0, y=0, rot=0, sc=1.0, flip=1, sy=None, shear=0):
        c, n = math.cos(math.radians(rot)), math.sin(math.radians(rot)); sy = sc if sy is None else sy
        R = np.array([[c, -n], [n, c]]) @ np.array([[1, shear], [0, 1]]) @ np.diag([sc*flip, sy]); return M(np.column_stack([R, [x, y]]))
    def __matmul__(a, b): A = a.m; B = b.m; return M(np.column_stack([A[:, :2] @ B[:, :2], A[:, :2] @ B[:, 2] + A[:, 2]]))
    def __call__(s, q): q = np.atleast_2d(np.asarray(q, float)); r = q[:, :2] @ s.m[:, :2].T + s.m[:, 2]; return np.column_stack([r, q[:, 2:]]) if q.shape[1] > 2 else r
    @property
    def k(s): return math.sqrt(abs(np.linalg.det(s.m[:, :2])))
    def inv(s): A = np.linalg.inv(s.m[:, :2]); return M(np.column_stack([A, -A @ s.m[:, 2]]))
ID = M.at()

def stroke(c, w=1.0):
    """Tapering line as a polygon. c = N x 3 with widths."""
    c = np.asarray(c); d = np.gradient(c[:, :2], axis=0); l = np.hypot(d[:, 0], d[:, 1]) + 1e-9; nx, ny = -d[:, 1]/l, d[:, 0]/l; h = c[:, 2]*w/2
    return np.vstack([np.column_stack([c[:, 0]+nx*h, c[:, 1]+ny*h]), np.column_stack([c[:, 0]-nx*h, c[:, 1]-ny*h])[::-1]])
def limb(a, b, prof):
    """Outline of a limb from joint a to joint b. prof = [(t, left, right, corner?)] seen when walking from a to b."""
    a, b = np.array(a[:2], float), np.array(b[:2], float); d = b-a; l = np.hypot(*d); u = d/l; n = np.array([u[1], -u[0]])
    A = [tuple(a + u*l*q[0] + n*q[1]) + (None, len(q) > 3 and bool(q[3])) for q in prof]; B = [tuple(a + u*l*q[0] - n*q[2]) + (None, len(q) > 3 and bool(q[3])) for q in prof]
    return A + B[::-1]

# ------------------------------------------------------------------ canvas
class Canvas:
    def __init__(s, w, h, scale=1.0, ox=0, oy=0, ss=3, lw=None, mats=None):
        """scale = output pixels per figure unit; ox, oy = where the figure origin lands (output px). lw = output px per unit of line width."""
        s.w, s.h, s.ss = w, h, ss; s.W, s.H = w*ss, h*ss; s.base = M.at(ox*ss, oy*ss, 0, scale*ss); s.sc = scale*ss; s.lw = (lw if lw else scale)*ss
        s.mat = np.zeros((s.H, s.W), np.uint8); s.tone = np.ones((s.H, s.W), np.uint8); s.cov = np.zeros((s.H, s.W), bool); s.names = ['ink'] + sorted(k for k in mats if k != 'ink'); s.mats = mats
        s.rng = np.random.default_rng(5); g = s.rng.normal(size=(24, 24)); s.noise = ndi.zoom(ndi.gaussian_filter(g, 1.0), (s.H/24, s.W/24), order=1)[:s.H, :s.W]; s.noise = s.noise/np.abs(s.noise).max()
        s.glass = []; s.T = ID; s.G = None          # G = bend of the whole figure (points -> points), for the lean of the body
    def _px(s, pts, closed, T=None): c = curve(pts, closed) if isinstance(pts, (str, list)) else np.asarray(pts, float); q = (T or s.T)(c); return s.base(s.G(q) if s.G else q)
    def _box(s, xy, pad):
        x0, y0 = np.floor(xy.min(0)[:2]).astype(int) - pad; x1, y1 = np.ceil(xy.max(0)[:2]).astype(int) + pad
        return max(0, x0), max(0, y0), min(s.W, x1), min(s.H, y1)
    def _mask(s, xy, box):
        x0, y0, x1, y1 = box; im = Image.new('1', (max(1, x1-x0), max(1, y1-y0))); ImageDraw.Draw(im).polygon([(float(a)-x0, float(b)-y0) for a, b in xy[:, :2]], fill=1); return np.array(im, bool)
    def part(s, pts, mat, r=14, tilt=(0, 0), folds=(), sh=(), dk=(), lit=(), hi=(), w=2.6, cast=None, T=None, t1=.50, t2=.12, th=.965, rim=0, clip=None, open=(), nocast=None, flat=False, soft=1.6, hole=(), deep=True):
        """One solid shape. r = how far it rounds over at the edge (units). tilt = the plane leans (x: + turns to the right, y: + turns down). folds = [(line, width, height)].
        sh, dk, lit, hi = areas set to shade, deep, lit, highlight by hand. cast = (dx, dy) hard shadow on everything below. open = areas without the part's own line."""
        T = T or s.T; k = (s.base @ T).k; lw = s.lw; xy = s._px(pts, True, T); pad = int(w*lw*1.6) + 4 + (int(max(map(abs, cast))*s.sc) + 2 if cast else 0); box = s._box(xy, pad); x0, y0, x1, y1 = box
        if x1 <= x0 or y1 <= y0: return np.zeros((s.H, s.W), bool)
        m = s._mask(xy, box); sl = (slice(y0, y1), slice(x0, x1))
        poly = lambda q, closed=True: s._mask(s._px(q, closed, T), box)
        if s.G is not None: m = ndi.binary_fill_holes(m)          # a sharp bend can fold the edge over itself
        for q in hole: m &= ~poly(q)
        if clip is not None: m &= clip[sl]
        if cast:
            dx, dy = int(cast[0]*s.sc), int(cast[1]*s.sc); c = np.zeros_like(m); H, W = m.shape
            if abs(dx) < W and abs(dy) < H: c[max(0, dy):H+min(0, dy), max(0, dx):W+min(0, dx)] = m[max(0, -dy):H-max(0, dy), max(0, -dx):W-max(0, dx)]
            c &= s.cov[sl] & (s.mat[sl] != 0)
            if nocast is not None: c &= ~nocast[sl]
            s.tone[sl][c] = np.maximum(s.tone[sl][c], 2)
        if w > 0:
            d, (iy, ix) = ndi.distance_transform_edt(~m, return_indices=True); H, W = m.shape; gy = np.arange(H)[:, None] - iy; gx = np.arange(W)[None, :] - ix
            side = (gx*.62 + gy*.78)/(d+1e-6); wid = w*lw*(.86 + .30*side + .16*s.noise[sl]); o = (d <= wid) & ~m
            for q in open: o &= ~poly(q)
            s.mat[sl][o] = 0; s.tone[sl][o] = 1; s.cov[sl] |= o
        tn = np.ones(m.shape, np.uint8)
        if not flat:
            R = max(2.0, r*k); d = np.minimum(ndi.distance_transform_edt(m), R); h = np.sqrt(np.maximum(0, R*R - (R-d)**2))
            for f in folds:
                ln, fw, fh = f[:3]; c = curve(ln); c[:, 2] = fw*c[:, 2]; f_m = s._mask(s._px(stroke(c), True, T), box).astype(np.float32); sg = max(1, fw*k*.38); h = h + ndi.gaussian_filter(f_m, sg)*fh*k
            h = ndi.gaussian_filter(h, max(.8, soft*k)); gy, gx = np.gradient(h); nx, ny = -gx + tilt[0], -gy + tilt[1]; n = np.sqrt(nx*nx + ny*ny + 1); lam = (nx*L[0] + ny*L[1] + L[2])/n
            tn[lam < t1] = 2
            if deep: tn[lam < t2] = 3
            tn[lam > th] = 0
            if rim: rr = (nx*.80 + ny*.10 + .1)/n; tn[(rr > rim) & (tn >= 2)] = 4
        for q in lit: tn[poly(q)] = 1
        for q in sh: a = poly(q); tn[a] = np.maximum(tn[a], 2)
        for q in dk: tn[poly(q)] = 3
        for q in hi: tn[poly(q)] = 0
        s.mat[sl][m] = s.names.index(mat); s.tone[sl][m] = tn[m]; s.cov[sl] |= m
        for q in s.glass: q[0][sl] &= ~ndi.binary_dilation(m, iterations=max(1, int(w*lw)))          # what is drawn later lies in front of the glass
        full = np.zeros((s.H, s.W), bool); full[sl] = m; return full
    def _mask_full(s, pts, T=None):
        return s._mask(s._px(pts, True, T), (0, 0, s.W, s.H))
    def fill(s, pts, mat, tone=1, clip=None, T=None):
        """Flat shape without line."""
        xy = s._px(pts, True, T); box = s._box(xy, 2); x0, y0, x1, y1 = box
        if x1 <= x0 or y1 <= y0: return
        m = s._mask(xy, box); sl = (slice(y0, y1), slice(x0, x1)); m = m & clip[sl] if clip is not None else m; s.mat[sl][m] = s.names.index(mat); s.tone[sl][m] = tone; s.cov[sl] |= m
        for q in s.glass: q[0][sl] &= ~m
    def shade(s, pts, tone=2, clip=None, T=None):
        """Turn an area of what is already drawn into a darker (or lighter) tone."""
        xy = s._px(pts, True, T); box = s._box(xy, 2); x0, y0, x1, y1 = box
        if x1 <= x0 or y1 <= y0: return
        m = s._mask(xy, box); sl = (slice(y0, y1), slice(x0, x1)); m &= s.cov[sl] & (s.mat[sl] != 0)
        if clip is not None: m &= clip[sl]
        s.tone[sl][m] = np.maximum(s.tone[sl][m], tone) if tone >= 2 else tone
    def ink(s, pts, w=2.4, taper=(0, 0), mat='ink', tone=1, clip=None, T=None, cover=True):
        """A drawn line. Widths of the points multiply w. taper = widths at the ends (0 = to a point), None = keep."""
        T = T or s.T; c = s._px(pts, False, T); n = len(c); t = np.linspace(0, 1, n); f = np.ones(n)
        if taper: f *= taper[0] + (1-taper[0])*np.clip(np.sin(np.minimum(t*2.6, 1)*math.pi/2), 0, 1); f *= taper[1] + (1-taper[1])*np.clip(np.sin(np.minimum((1-t)*2.0, 1)*math.pi/2), 0, 1)
        c = c.copy(); c[:, 2] = np.maximum(c[:, 2]*f, .12); xy = stroke(c, w*s.lw); box = s._box(xy, 2); x0, y0, x1, y1 = box
        if x1 <= x0 or y1 <= y0: return
        im = Image.new('1', (x1-x0, y1-y0)); dr = ImageDraw.Draw(im); q = [(float(a)-x0, float(b)-y0) for a, b in xy]; N = len(q)//2
        for i in range(N-1): dr.polygon([q[i], q[i+1], q[-i-2], q[-i-1]], fill=1)
        for i in range(N):
            rr = c[i, 2]*w*s.lw/2
            if rr > 1: dr.ellipse([c[i, 0]-x0-rr, c[i, 1]-y0-rr, c[i, 0]-x0+rr, c[i, 1]-y0+rr], fill=1)
        m = np.array(im, bool); sl = (slice(y0, y1), slice(x0, x1)); m = m & clip[sl] if clip is not None else m
        s.mat[sl][m] = s.names.index(mat); s.tone[sl][m] = tone
        for q in s.glass: q[0][sl] &= ~m
        if cover: s.cov[sl] |= m
    def cord(s, pts, mat, width, w=2.6, cast=None, T=None, taper=None, **kw):
        """A round cord (lace, strap): an inked tube."""
        c = curve(pts, n=16); c = c.copy(); return s.part(stroke(c, width), mat, r=width*.5, w=w, cast=cast, T=T, soft=.6, **kw)
    def fold(s, pts, tone=2, clip=None, T=None, n=12):
        """A drawn fold: a wedge of shade along a line, width at each point. Changes the tone only, never the material."""
        s.shade(stroke(curve(pts, n=n)), tone, clip=clip, T=T)
    def tint(s, pts, col, k=.5, T=None, clip=None, hole=()):
        """See-through coloured glass over what is already drawn."""
        m = s._mask_full(pts, T)
        for q in hole: m &= ~s._mask_full(q, T)
        if clip is not None: m &= clip
        s.glass.append((m, hexc(col), k)); s.cov |= m & (s.mat != 0) & s.cov; return m
    # -------------------------------------------------------------- output
    def outline(s, w=6):
        """Mask of the outer line."""
        ys, xs = np.where(s.cov)
        if not len(ys): return s.cov
        p = int(w*s.lw*2)+4; sl = (slice(max(0, ys.min()-p), ys.max()+p), slice(max(0, xs.min()-p), xs.max()+p)); m = s.cov[sl]; m = ndi.binary_closing(m, iterations=max(1, int(s.ss*.7)))
        d, (iy, ix) = ndi.distance_transform_edt(~m, return_indices=True); H, W = m.shape; gy = np.arange(H)[:, None] - iy; gx = np.arange(W)[None, :] - ix
        side = (gx*.62 + gy*.78)/(d+1e-6); o = ndi.gaussian_filter((d - w*s.lw*(.84 + .24*side + .10*s.noise[sl])).astype(np.float32), s.ss*.9) <= 0; o |= m; out = np.zeros_like(s.cov); out[sl] = o; return out
    def rimlight(s, w=2.6, dx=1.0, dy=.25):
        """Pale back light: a thin edge inside the outline on the side away from the lamp, only where the form is in shade."""
        k = max(1, int(w*s.lw)); c = ndi.binary_closing(s.cov, iterations=2); m = np.zeros_like(c); X, Y = int(k*dx), int(k*dy); m[:s.H-Y, :s.W-X] = c[Y:, X:]; m[:, s.W-X:] = True; m[s.H-Y:] = True
        g = int(.9*s.lw); e = c & ~m; s.tone[e & (s.mat != 0) & (s.tone >= 2)] = 4
    def rgba(s, mats=None, w=6, black=None, line=INK):
        mats = mats or s.mats; o = s.outline(w) if w else s.cov; col = np.zeros((len(s.names), 5, 3), np.uint8); col[0] = line
        for i, n in enumerate(s.names[1:], 1): v = [hexc(c) for c in mats[n]]; v += [v[-1]]*(5-len(v)); col[i] = v[:5]
        rgb = np.empty((s.H, s.W, 3), np.uint8); rgb[:] = black or line; a = o | s.cov
        if not black:
            rgb[s.cov] = col[s.mat[s.cov], s.tone[s.cov]]
            for m, cc, k in s.glass: q = m & s.cov; rgb[q] = (rgb[q]*(1-k) + np.array(cc)*k).astype(np.uint8)
        im = Image.fromarray(np.dstack([rgb, a.astype(np.uint8)*255]), 'RGBA'); pm = np.asarray(im, np.float32).reshape(s.h, s.ss, s.w, s.ss, 4); A = pm[..., 3:]/255; c = (pm[..., :3]*A).sum((1, 3)); al = A.sum((1, 3))
        return Image.fromarray(np.dstack([np.where(al > 0, c/np.maximum(al, 1e-6), np.array(line)), al/s.ss**2*255]).round().astype(np.uint8), 'RGBA')

# ================================================================== SKIP B
from PIL import ImageFont
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../..')); OUT = ROOT + '/out/concepts/v3'; WORK = OUT + '/work'
# material: highlight, lit, shade, deep, (back light)
MATS = {
 'ink': ['#1b1026']*4,
 'skin': ['#d89a68', '#a9683f', '#7c4332', '#54292c', '#c08e90'],
 'lip': ['#d08a70', '#91463a', '#6d2f31', '#4a1e28'],
 'hair': ['#ff9068', '#e8402b', '#a8182f', '#6b0f2f', '#e87a8c'],
 'stub': ['#b8543f', '#93402f', '#6d2a2c', '#4c1c28', '#a8707c'],
 'coat': ['#ffdc7c', '#eeb02a', '#b9721d', '#77401d', '#ffe6ac'],
 'graph': ['#8d90b0', '#50516d', '#36344f', '#241f3a', '#93b6da'],
 'lining': ['#5a5478', '#3d3757', '#2a2440', '#1e1831', '#6c86ac'],
 'trous': ['#9aa2bf', '#626883', '#434560', '#2c2a45', '#9cc0dc'],
 'vest': ['#ffffff', '#f4ebda', '#cbb8be', '#95819c', '#e6f4fb'],
 'suit': ['#ffffff', '#dbe0ea', '#a4a9c6', '#6f709a', '#e2f3fc'],
 'hull': ['#ffffff', '#eff1f7', '#b3b9d8', '#777ba8', '#d6f0ff'],
 'red': ['#ff9c78', '#e23a2b', '#a0152f', '#680e2e', '#ee8894'],
 'amber': ['#fff0b8', '#ffab21', '#d9731a', '#8f4216'],
 'eye': ['#ffffff', '#fbf2e8', '#c8b0b8', '#8a7485'],
 'iris': ['#ffe28a', '#dd9424', '#935014', '#46200f'],
 'fire': ['#ffffff', '#b4e4ff', '#1f8fff', '#1463c9'],
 'line_s': ['#56272a']*4, 'line_h': ['#780f2c']*4, 'line_c': ['#7c4218']*4, 'line_v': ['#806c8c']*4, 'line_g': ['#1f1a33']*4, 'line_p': ['#5f6390']*4,
}
C = dict(t1=.47, t2=-.02, th=2)          # how the light cuts cloth: no automatic highlight, those are drawn by hand
ang = lambda p, q: math.degrees(math.atan2(q[1]-p[1], q[0]-p[0]))
ss = lambda t: np.clip(t, 0, 1)**2*(3 - 2*np.clip(t, 0, 1))
def disc(x, y, a, b=None, n=20, rot=0, t0=0, t1=1): b = b or a; k, s_ = math.cos(math.radians(rot)), math.sin(math.radians(rot)); return [(x + a*math.cos(t*2*math.pi/n)*k - b*math.sin(t*2*math.pi/n)*s_, y + a*math.cos(t*2*math.pi/n)*s_ + b*math.sin(t*2*math.pi/n)*k, None, False) for t in range(n)]

# ------------------------------------------------------------------ head. Local: crown y 0, chin y 257, three-quarter view to the right. World scale .5
SKULL = '54,150! 34,140 18,112 16,74 34,30 72,-2 120,-14 170,0 200,50 200,110! 120,120!'
def strands(c, T, f, ls, w=1.7):
    for q in ls: c.ink(q, w, mat='line_h', T=T, clip=f, taper=(.2, 0), cover=False)
def head_back(c, T):
    """The far fall of the hair, behind the face, and the short back of the skull."""
    f = c.part('176,10! 216,14 234,58 236,104 228,140 208,170! 212,150 206,132! 196,60!', 'hair', T=T, r=14, w=2.5, **C, dk=['190,40! 214,80 222,130 206,180! 190,180!'])
    c.part('60,118! 34,128 26,156 34,182 52,204! 78,210 84,150!', 'stub', T=T, r=16, w=2.5, **C)
def head(c, T, mood='smirk'):
    face = '44,112 45,150 51,182 60,207! 84,233 114,254 138,266! 158,265 172,253 181,232 189,206 198,182 202,163 197,145 202,124 201,96 190,60 160,30 110,20 66,50'
    f = c.part(face, 'skin', flat=True, w=3, T=T, cast=(4, 12))
    S = lambda p, t=2: c.shade(p, t, clip=f, T=T)
    # planes: jaw and hollow of the near cheek, far side of the face, shadow of the hair
    S('40,176! 54,192 72,212 96,231 120,247 132,258 138,272! 100,268 44,226!'); S('56,180! 72,194 86,210 92,224! 74,214 60,202!')
    S('206,148! 198,168 192,186 187,206 179,226 173,244 160,258 166,270! 214,240!'); S('120,60! 144,92 156,112 178,116! 206,124! 214,60! 150,10!')
    S('134,122 146,136 142,154 134,146 126,132'); S('157,130 163,136 160,150 153,146'); S('148,190 158,198 172,196 166,206 156,206')
    # eyes: heavy lids, she looks at you from the corner
    e1 = '84,146! 96,135 114,131 129,137 140,152! 127,161 109,163 94,156'; e2 = '160,152! 166,141 177,135 189,137 196,145! 190,155 178,159.5 167,157'
    big = mood == 'grin'
    for e, (ix, iy, rx, ry), lid, up, crease in ((e1, (114, 147, 14, 16), '78,140! 96,131 114,127 131,133 142,152! 129,142.5 113,139.5 97,142 84,148!', '142,154,.5 130,142.5,1.5 114,138.5,2.3 97,141,2.4 83,147.5,1.8 70,141,.3', '137,134,.5 116,123,1.1 94,125,.9 79,135,.4'),
                                                 (e2, (177.5, 146, 10.5, 15), '158,148! 166,137 177,131 190,133 198,144! 189,143.5 178,142 167,145.5!', '159,153,.6 167,145.5,1.6 177,141.5,2.2 189,142.5,2 200,140,.4', '165,133,.6 178,127,1 191,130,.6')):
        g = c.part(e, 'eye', flat=True, w=0, T=T)
        c.fill(disc(ix, iy, rx+1.6, ry+1.6), 'ink', clip=g, T=T); c.fill(disc(ix, iy, rx, ry), 'iris', 1, clip=g, T=T)
        c.fill([(ix-rx, iy-ry, None, True), (ix+rx, iy-ry, None, True), (ix+rx, iy+1, None, False), (ix, iy-1, None, False), (ix-rx, iy+1, None, False)], 'iris', 2, clip=c._mask_full(disc(ix, iy, rx, ry), T) & g, T=T)
        c.fill(disc(ix, iy+1, rx*.44, ry*.46), 'ink', clip=g, T=T); c.fill(disc(ix-rx*.40, iy-ry*.10, rx*.25, ry*.2), 'eye', 0, clip=g, T=T); c.fill(disc(ix+rx*.35, iy+ry*.5, rx*.18, ry*.14), 'iris', 0, clip=g, T=T)
        c.fill(lid, 'skin', 2, clip=f, T=T)
        c.ink(up, 3.0, taper=None, T=T); c.ink(crease, 1.7, mat='line_s', T=T)
    c.ink('92,157 107,165 126,162.5', 1.5, mat='line_s', T=T); c.ink('169,158 178,160.5 188,156', 1.5, mat='line_s', T=T); 0
    c.ink('80,146 72,144', 2.0, T=T)
    # brows: the near one goes up and has a cut in it, the far one stays down
    c.fill('142,118! 137,100 118,85 97,81! 97,89.5! 115,95 131,113!', 'hair', 3, T=T); c.fill('91,81! 77,86 64,103! 79,96 91,89.5!', 'hair', 3, T=T)
    c.fill('155,131! 158,121 176,118 194,121 205,130! 193,128 178,127 164,134!', 'hair', 3, T=T); 0; c.ink('149,112 150,120 148,126', 1.4, mat='line_s', T=T)
    # nose
    S('163,138 167,158 182,180 187,188 178,196 166,193 172,184 164,168 158,150'); S('144,192 154,199 168,200 184,191 178,204 160,207 148,201')
    c.ink('176,164,.5 184,180,1 188,187,1.2 183,195,1 174,197,.5', 2.0, T=T); c.ink('149,184,.5 144,190,1.1 147,197,1.2 156,198,.6', 2.0, T=T); c.fill('170,172 178,181 177,186 169,181', 'skin', 0, T=T); c.fill('158,140! 163,152 168,163 163,158! 158,150', 'skin', 0, T=T)
    if big: grin(c, T, S)
    else: smirk(c, T, S)
    c.fill('74,166! 86,173 102,177 90,180 79,174', 'skin', 0, clip=f, T=T); c.fill('142,246! 153,249 162,246 156,255 146,254', 'skin', 0, clip=f, T=T)
    ear(c, T); return f
def smirk(c, T, S):
    """Half a smile: the near corner climbs and shows a little tooth, the far one does nothing."""
    c.fill('119,204! 134,209 149,212 158,210 166,213 173,211 182,216! 169,222 156,223 140,220', 'lip', 2, T=T); c.fill('134,218! 156,225 182,216! 176,230 163,236 148,232', 'lip', 1, T=T); c.fill('153,228 163,229 171,226 163,232', 'lip', 0, T=T)
    c.fill('125,208! 138,212 149,216 155,220! 142,220 131,215', 'eye', 1, T=T)
    c.ink('117,201,1.3 126,208,1.2 140,213,1 156,219,1.1 169,219,.9 179,216.5,1.1 185,213,.6', 2.2, taper=None, T=T); c.ink('124,209,.7 134,217,.9 146,221,.8 156,220,.6', 1.7, taper=None, T=T)
    c.ink('115,193 110,202 113,211', 1.8, mat='line_s', T=T); S('150,238 163,242 173,236 162,247')
def grin(c, T, S):
    c.fill('110,196! 132,203 152,205 162,203 169,206 178,202 194,198! 190,220 176,236 160,241 142,235 124,219', 'lip', 2, T=T); c.fill('114,199! 136,207 156,210 176,208 191,201! 186,218 174,229 158,231 140,224', 'ink', 1, T=T); c.fill('117,201! 138,209 157,212 176,210 189,204! 184,214 172,219 154,219 134,214', 'eye', 0, T=T)
    c.fill('144,227 160,231 176,228 172,237 158,240', 'lip', 1, T=T); c.fill('156,233 166,234 172,231 164,236', 'lip', 0, T=T); c.ink('107,193,1.2 114,199,1.4 136,207,1 157,210.5,1 176,208,1 192,201,1.1 197,196,.6', 2.2, taper=None, T=T); c.ink('112,184 103,196 107,212', 2.0, mat='line_s', T=T)
def ear(c, T):
    g = c.part('58,134 43,126 30,136 31,160 41,182 53,187 60,172', 'skin', flat=True, w=2.4, T=T); c.shade('54,140 42,138 39,156 49,173 56,169 50,156', 2, clip=g, T=T); c.ink('54,138 41,135 36,146 41,163', 1.6, mat='line_s', T=T)
    c.part(disc(42, 180, 5, 5), 'hull', r=3, w=1.8, T=T); c.part('27,142! 39,139! 40,146! 28,149!', 'hull', r=3, w=1.7, T=T)
def hair_front(c, T):
    """Undercut on the near side, everything else thrown over to the far side. Cut with a knife, in a hurry."""
    f = c.part('50,140! 40,130 28,122 20,96 24,60 44,26 74,2 110,-4! 118,30 104,58 88,72! 82,96 66,106 62,130!', 'stub', r=30, T=T, w=2.5, **C, sh=['14,60! 40,90 44,120 58,140! 20,150!'])
    c.ink('22,92,.7 44,80,1 68,75,1 94,76,.8', 2.8, mat='skin', T=T, clip=f, cover=False, taper=None); c.ink('24,103,.7 46,91,1 66,87,1 80,87,.8', 2.8, mat='skin', T=T, clip=f, cover=False, taper=None)
    for q in ('36,110 40,104', '48,112 52,106', '40,56 46,50', '56,46 62,40', '64,96 70,92', '56,104 61,99', '34,70 38,64', '70,44 77,38', '50,60 56,55'): c.ink(q, 1.5, mat='line_h', T=T, clip=f, cover=False)
    H = dict(r=20, soft=3.2, T=T, w=2.5, **C)
    # the hand's breadth of hair that falls over the far temple
    g = c.part('96,30! 92,-2 108,-34 148,-54 196,-52 240,-40 268,-46! 256,-24 240,-14! 258,4 280,10! 268,24 252,28! 258,58 252,92 234,118 214,130! 226,108 222,88! 214,116 197,138! 199,110 186,92! 174,80 162,70 158,58! 130,50!', 'hair', cast=(1, 9), **H,
        sh=['300,-60! 256,-34 226,-30 240,-14! 232,0 262,8 290,4! 262,34! 240,30 236,70 226,104 214,140! 280,120! 300,0!', '150,54! 178,62 198,80 210,116! 200,140! 180,96!', '196,-14! 214,14 218,56 210,94! 204,62 192,30!'], dk=['158,60! 178,70 191,88 199,136! 180,106!', '241,30! 242,70 232,104 222,136! 256,100!'],
        hi=['146,-32! 178,-32 204,-14 218,8! 198,-8 174,-20 148,-20!', '160,-10! 186,-2 202,18! 184,6 162,0!'])
    strands(c, T, g, ['112,-14 150,-34 190,-28 218,2 230,44 226,88', '110,4 150,-10 188,2 210,38 215,82', '124,20 156,12 182,28 200,62 205,102', '140,36 164,40 184,62'])
    # the parting lock: rises first, then breaks forwards over the brow
    g = c.part('80,36! 62,20 64,-12 90,-40 130,-52 166,-42! 148,-38 136,-28! 164,-20 184,2 190,36! 180,24 170,20! 173,46 166,70 153,90! 150,66 138,48 116,38! 100,48!', 'hair', cast=(2, 7), **H,
        sh=['82,38! 104,22 136,24 155,40 154,90! 170,60! 174,16! 150,2 120,4 98,18!', '158,-14! 176,4 190,36! 170,20!'], dk=['100,46! 124,32 144,46 152,90! 130,52!'], hi=['82,0! 96,-24 122,-34 142,-32! 120,-24 104,-10 96,8!', '112,-6! 134,-14 154,-4! 136,-3 120,4!'])
    strands(c, T, g, ['86,22 94,-12 124,-32 152,-38', '96,26 116,2 148,0 172,20', '106,32 128,18 150,28 161,60', '76,12 78,-10 96,-30'])
    c.ink('108,36,.6 124,50,1 126,70,.8 118,88,.2', 4.2, mat='hair', tone=2, T=T, taper=None)

# ------------------------------------------------------------------ the left boot: the thruster of a racing ship, made to fit one leg. Local: ankle 0,0, sole y 158, toe to the right. World scale .5
HK = dict(t1=.46, t2=0, th=2)
def latch(c, T, x, y, rot):
    """The quick-release of a seat harness."""
    q = T @ M.at(x, y, rot); c.part('-15,-17! 13,-17! 18,-11! 18,11! 13,17! -15,17!', 'hull', r=4, w=2.2, T=q, cast=(3, 4), **HK); c.part('-6,-7! 9,-7! 9,7! -6,7!', 'graph', r=2, w=1.6, T=q)
def shaft(c, T):
    """Shin and calf. Tilts with the leg."""
    # fin on the calf
    f = c.part('-86,-84! -132,-136 -164,-204 -184,-306! -150,-262 -124,-226 -98,-206!', 'graph', r=8, w=2.6, T=T, **C)
    c.fill('-86,-84! -132,-136 -164,-204 -184,-306! -174,-286! -148,-206 -118,-146 -80,-104!', 'hull', 1, clip=f, T=T); c.ink('-180,-300 -150,-208 -119,-148 -82,-106', 1.7, clip=f, T=T); c.fill('-170,-262! -150,-206! -141,-190! -156,-182! -168,-210!', 'coat', 1, clip=f, T=T)
    # pad: a rolled strip of the old coat, so that it does not chafe
    c.part('-74,-312! -84,-334 -66,-352 -10,-358 44,-352 62,-336 56,-312! 0,-300', 'coat', r=14, w=2.6, T=T, **C); c.fold('-52,-352,2 -46,-334,8 -54,-314,2', T=T); c.fold('-12,-356,2 -4,-334,8 -10,-312,2', T=T); c.fold('28,-352,2 34,-334,8 28,-312,2', T=T); c.fill('-62,-346! -40,-351! -42,-344! -60,-338!', 'coat', 0, T=T); c.fill('-6,-353! 18,-352! 18,-345! -4,-345!', 'coat', 0, T=T)
    # inner sleeve
    c.part('-60,24! -70,-60 -74,-180 -72,-318! 0,-326 52,-316! 60,-220 54,-120 44,-50 52,14! 10,36', 'graph', r=20, w=2.6, T=T, cast=(3, 8), **C)
    for i in range(4): c.ink(f'-30,{-34+i*13} 6,{-24+i*13} 46,{-40+i*13}', 1.6, mat='line_g', T=T)
    # engine pod on the calf
    f = c.part('-36,14! -78,-14 -106,-80 -116,-160 -106,-240 -82,-318! -34,-326! -26,-250 -24,-140 -26,-50!', 'hull', r=26, w=2.6, T=T, cast=(5, 5), sh=['-36,20! -80,-14 -110,-80 -122,-160 -112,-240 -96,-300! -90,-300! -98,-230 -98,-160 -88,-86 -62,-30 -34,-10!'], **HK)
    c.fill('-124,-196! -24,-236! -22,-196! -118,-150!', 'coat', 1, clip=f, T=T); c.fill('-124,-196! -96,-207! -97,-160! -118,-150!', 'coat', 2, clip=f, T=T); c.fill('-120,-138! -22,-184! -22,-172! -116,-124!', 'red', 1, clip=f, T=T); c.fill('-120,-138! -96,-150! -95,-134! -116,-124!', 'red', 2, clip=f, T=T)
    c.ink('-118,-196 -24,-236', 1.6, mat='line_p', taper=None, clip=f, T=T); c.fill('-80,-296! -72,-298! -86,-242! -92,-240!', 'hull', 0, clip=f, T=T)
    c.ink('-104,-92 -66,-108 -26,-112', 1.7, mat='line_p', taper=None, clip=f, T=T); c.ink('-66,-108 -58,-60 -36,-20', 1.5, mat='line_p', taper=None, clip=f, T=T)
    c.part('-78,-300! -44,-306! -42,-284! -74,-276!', 'graph', r=3, w=1.8, T=T); c.fill('-72,-294! -48,-298! -47,-291! -70,-286!', 'fire', 2, T=T); c.fill('-70,-292! -52,-295! -52,-292! -69,-289!', 'fire', 1, T=T)
    # shin shell
    f = c.part('8,-10! -6,-110 -10,-220 0,-330! 30,-344 60,-326! 68,-220 62,-120 50,-46 56,-2! 30,-16', 'hull', r=16, w=2.6, T=T, cast=(-3, 5), sh=['60,-326! 68,-220 62,-120 50,-46 58,0! 40,-10! 34,-60 44,-140 46,-240 40,-338!'], **HK)
    c.ink('40,-338 46,-240 44,-140 34,-60 38,-14', 1.6, mat='line_p', taper=None, clip=f, T=T); c.fill('8,-316! 16,-320! 10,-220 12,-130! 4,-130! 0,-220', 'hull', 0, clip=f, T=T)
    # the plasma line from the shard to the pod
    c.ink('-14,-20 -17,-120 -18,-220 -12,-300', 8, mat='ink', T=T, taper=(.6, .6)); c.ink('-14,-24 -17,-120 -18,-220 -12,-294', 4.6, mat='fire', tone=2, T=T, taper=(.5, .4)); c.ink('-14,-40 -17,-120 -18,-200', 1.9, mat='fire', tone=0, T=T, taper=(.3, .2))
    # harness straps
    for y, h in ((-262, 0), (-78, 0)):
        k = 1 if y < -200 else .86; g = c.part(f'{-80*k:.0f},{y-22}! {-10*k:.0f},{y-8}  {66*k:.0f},{y-24}! {68*k:.0f},{y+4}! {-8*k:.0f},{y+22} {-82*k:.0f},{y+6}!', 'red', r=6, w=2.4, T=T, cast=(2, 7), **HK)
        c.ink(f'{-78*k:.0f},{y-15} {-10*k:.0f},{y} {66*k:.0f},{y-16}', 1.2, mat='line_h', T=T, clip=g, taper=None); c.ink(f'{-78*k:.0f},{y-1} {-10*k:.0f},{y+14} {66*k:.0f},{y-3}', 1.2, mat='line_h', T=T, clip=g, taper=None); latch(c, T, 26*k, y, -8)
    c.part(disc(-88, -322, 13), 'graph', r=4, w=2.2, T=T, hole=[disc(-88, -322, 6)])
def shard(c, T, x, y, rot, k=1.0):
    """The piece of the star: long crystal, white centre."""
    q = T @ M.at(x, y, rot, k); f = c.part('0,-44! 17,-18! 15,20! 1,44! -16,16! -14,-20!', 'fire', flat=True, w=2.2, T=q)
    c.fill('0,-44! 17,-18! 15,20! 1,44! -16,16! -14,-20!', 'fire', 1, T=q); c.fill('17,-18! 15,20! 1,44! 4,10! 6,-14!', 'fire', 2, T=q); c.fill('-14,-20! -16,16! 1,44! -5,12!', 'fire', 2, T=q); c.fill('0,-30! 7,-12! 5,14! 0,30! -7,10! -6,-14!', 'fire', 0, T=q)
def foot(c, T, fire=True):
    """Heel with nozzle and shard, sole, instep, toe."""
    # nozzle
    c.part('-70,40! -112,30! -158,20! -170,60 -168,104 -150,140! -108,134! -70,134!', 'graph', r=20, w=2.6, T=T, **C); c.ink('-112,30 -122,82 -108,134', 2.0, taper=None, T=T); c.ink('-128,27 -139,82 -124,137', 1.5, taper=None, T=T)
    f = c.part('-74,20! -118,14! -164,4! -170,18! -164,44! -120,50! -76,56!', 'hull', r=8, w=2.4, T=T, cast=(1, 7), **HK); c.ink('-118,14 -120,50', 1.5, mat='line_p', taper=None, clip=f, T=T); c.fill('-124,12! -164,4! -170,18! -164,44! -124,49!', 'coat', 1, clip=f, T=T); c.fill('-124,34! -168,28! -164,44! -124,50!', 'coat', 2, clip=f, T=T); c.ink('-123,12 -125,50', 1.6, taper=None, clip=f, T=T)
    c.part(disc(-160, 82, 13, 55, rot=-4), 'ink' if not fire else 'fire', flat=True, w=2.4, T=T)
    if fire: c.fill(disc(-160, 82, 13, 55, rot=-4), 'fire', 2, T=T); c.fill(disc(-159, 83, 9, 44, rot=-4), 'fire', 1, T=T); c.fill(disc(-158, 84, 5, 30, rot=-4), 'fire', 0, T=T)
    # chassis
    c.part('-66,-40 -88,10 -92,116! 190,110! 206,84 192,50 146,20 104,-4 74,-28 58,-52 0,-62', 'graph', r=18, w=2.6, T=T, cast=(2, 5), **C)
    # sole
    c.part('-98,112! 40,118 150,112 210,96! 217,112 210,132 186,148! 60,150! 48,140 14,140! 4,152! -88,152! -102,136', 'graph', r=9, w=2.6, T=T, t1=.52, t2=.1, th=2, sh=['-110,134! 40,137 150,132 222,114! 212,142 190,164! -100,164!'])
    for x in (-64, -34, 84, 114, 144): c.fill(f'{x},{141}! {x+9},{141}! {x+11},156! {x+2},156!', 'ink', 1, T=T)
    # instep: three overlapping lamellae
    for i, p in enumerate(('58,-40! 84,-34 104,-14! 96,60! 58,70! 36,20!', '84,-24! 110,-14 126,4! 118,76! 82,84! 66,36!', '108,-6! 134,4 150,20! 140,90! 106,98! 90,50!')):
        f = c.part(p, 'graph', r=8, w=2.2, T=T, cast=(-2, 4), **C); q = P(p); c.ink([(q[0][0]+3, q[0][1]+7, None, False), (q[1][0], q[1][1]+9, None, False), (q[2][0]-5, q[2][1]+8, None, False)], 2.0, mat='graph', tone=0, T=T, clip=f)
    # heel shell
    f = c.part('-100,114! -108,64 -96,14 -74,-14! -44,-30 -6,-34 30,-20! 52,10 50,60 34,114!', 'hull', r=20, w=2.6, T=T, cast=(4, 4), sh=['-100,118! -108,64 -96,14 -80,-10! -86,20 -92,64 -84,96 40,98! 46,40 40,0! 60,0! 60,120!'], **HK)
    c.ink('-98,86 -40,92 44,88', 1.5, mat='line_p', taper=None, clip=f, T=T); c.fill('-66,-12! -46,-20! -62,4 -70,30! -78,34!', 'hull', 0, clip=f, T=T)
    # toe shell
    f = c.part('118,112! 108,66 118,16! 150,24 184,44 206,72 214,100! 190,110!', 'hull', r=22, w=2.6, T=T, cast=(-3, 4), sh=['112,112! 112,92 160,92 200,76! 214,72! 220,104! 190,116!'], **HK); c.fill('130,30! 152,36 170,46 160,48! 168,56 140,46!', 'hull', 0, clip=f, T=T)
    c.fill('160,10! 178,34! 196,120! 176,120! 162,60!', 'coat', 1, clip=f, T=T); c.fill('172,92! 192,82! 196,120! 176,120!', 'coat', 2, clip=f, T=T); c.ink('166,30 176,64 178,112', 1.5, mat='line_p', taper=None, clip=f, T=T); c.ink('184,42 192,70 196,108', 1.5, mat='line_p', taper=None, clip=f, T=T)
    # light along the sole
    c.ink('-84,106 40,111 150,105 204,91', 7.5, mat='ink', taper=(.5, .5), T=T); c.ink('-76,106.5 40,111 150,105 198,93', 4.0, mat='fire', tone=2, taper=(.4, .3), T=T); c.ink('-50,108 40,111 130,107', 1.7, mat='fire', tone=0, taper=(.2, .2), T=T)
    # the shard in its cradle
    R = -24; c.part(disc(-26, 34, 39, 56, rot=R), 'graph', r=9, w=2.6, T=T, cast=(3, 5), **C); c.part(disc(-26, 34, 28, 45, rot=R), 'ink', flat=True, w=1.6, T=T); c.fill(disc(-26, 34, 28, 45, rot=R), 'fire', 3, T=T); c.fill(disc(-23, 37, 22, 38, rot=R), 'fire', 2, T=T)
    shard(c, T, -26, 34, R, .98)
    q = T @ M.at(-26, 34, R)
    for r_ in (0, 180): c.part('-9,-60! 9,-60! 6,-38! 0,-32! -6,-38!', 'hull', r=3, w=2.0, T=q @ M.at(0, 0, r_), **HK)
def tongues(c, T, spines, layers=((1.22, 3), (1.0, 2), (.60, 1), (.26, 0))):
    """Drawn fire: bent tapering tongues, flat layers inside each other, no blur."""
    Q = [curve(p, n=14) for p in spines]
    for k, tone in layers:
        for q in Q:
            r = q.copy(); n = len(r); m = max(4, int(n*(1.0 if k >= 1 else .55 + .45*k))); r = r[:m].copy(); r[:, 2] *= k; r[:, 2] *= np.clip((1 - np.linspace(0, 1, m))*4, 0, 1)**.8 if k < 1 else 1; c.fill(stroke(r), 'fire', tone, T=T)
def idle_fire(c, T):
    """The engine runs warm: a short flame from the heel, a few tongues round the shard."""
    core = '-140,82,84 -210,84,92 -276,70,62 -330,36,26 -366,-4,0'
    tongues(c, T, ['-150,56,56 -216,40,50 -250,0,28 -254,-44,0', core, '-150,112,56 -230,122,42 -290,116,20 -336,96,0'], ((1.2, 3), (1.0, 2)))
    tongues(c, T, ['-150,60,44 -206,50,34 -236,20,14 -244,-10,0', '-150,108,44 -220,116,28 -270,112,0', core], ((.62, 1),)); tongues(c, T, [core], ((.27, 0),))
def jet(c, T, L=1.0):
    """Full thrust."""
    core = f'-130,82,92 {-220*L:.0f},84,116 {-330*L:.0f},86,96 {-450*L:.0f},70,58 {-560*L:.0f},84,26 {-690*L:.0f},70,0'
    a = [f'-150,40,50 {-240*L:.0f},14,60 {-320*L:.0f},20,40 {-400*L:.0f},-26,16 {-440*L:.0f},-70,0', f'-150,124,56 {-270*L:.0f},146,62 {-380*L:.0f},140,40 {-470*L:.0f},164,16 {-550*L:.0f},160,0']
    tongues(c, T, a + [core, f'{-480*L:.0f},0,2 {-530*L:.0f},8,22 {-590*L:.0f},-4,12 {-640*L:.0f},-30,0'], ((1.2, 3), (1.0, 2))); tongues(c, T, a + [core], ((.60, 1),)); tongues(c, T, [core], ((.27, 0),))
def aura_low(c, Ts, Tb):
    tongues(c, Ts, ['-60,-90,80 -150,-130,56 -160,-230,34 -214,-300,12 -222,-350,0', '-50,-10,80 -140,-20,56 -190,-90,34 -236,-130,12 -262,-190,0'], ((1.16, 2), (.60, 1)))
    tongues(c, Tb, ['120,60,120 212,30,60 224,-30,30 256,-78,0'], ((1.16, 2), (.58, 1)))

# ------------------------------------------------------------------ hands. Local: wrist 0,0, fingers along +x. World scale .5
HD = dict(w=2.2, soft=2, t1=.46, t2=0, th=2)
def thumb_belt(c, T):
    """The thumb that goes behind the belt (the belt is drawn over its tip)."""
    f = c.part('14,-20 26,-48 48,-72 74,-92 92,-92 92,-74 74,-56 62,-34 50,-14!', 'skin', r=11, T=T, **HD); c.ink('54,-62 60,-50', 1.5, mat='line_s', T=T, clip=f)
def hand_belt(c, T):
    """Back of the hand to us, four fingers rest on the hip."""
    for i, (p, k1, k2) in enumerate((('84,30 104,26 128,30 142,40 136,52 116,52 90,48', '112,28 116,40 112,52', None), ('88,12 116,8 146,14 164,26 158,40 134,38 90,34', '122,10 127,24 122,37', '146,14 149,26'), ('90,-10 120,-14 154,-8 172,6 166,21 140,20 92,18', '126,-13 131,3 126,19', '152,-8 156,6'), ('86,-38 114,-40 146,-32 163,-16 157,-1 132,0 90,0', '120,-39 126,-20 120,-1', '144,-32 148,-16'))):
        f = c.part(p, 'skin', r=10, T=T, cast=(0, 4) if i else None, **HD); c.ink(k1, 1.6, mat='line_s', T=T, clip=f, taper=(.2, .2)); 
        if k2: c.ink(k2, 1.2, mat='line_s', T=T, clip=f, taper=(.2, 0))
    f = c.part('-20,-24! 6,-27 30,-34 60,-45 90,-42! 106,-24 107,2 102,28 92,46! 62,44 30,34 6,26 -20,24!', 'skin', r=16, T=T, **HD, sh=['92,-50! 100,-26! 90,-18! 99,-4! 90,4! 97,22! 86,28! 88,50! 112,50! 116,-50!', '-20,8! 20,14 60,28 92,34! 92,50! -20,40!'])
    for q in ('84,-26 60,-22 40,-12', '86,-3 62,0 42,3', '84,18 62,18 42,14'): c.ink(q, 1.4, mat='line_s', T=T, clip=f, taper=(.6, 0))
    c.fill('64,-38! 84,-37! 90,-28 72,-30!', 'skin', 0, clip=f, T=T); c.fill('74,-14! 90,-12 88,-6 74,-8!', 'skin', 0, clip=f, T=T)
def hand_toss(c, T):
    """Palm up, seen from the side of the little finger. It has just let go of the key. Half glove."""
    G = lambda f, x: (c.fill(f'0,-90! {x},-90! {x+6},0 {x},60! 0,60!', 'graph', 1, clip=f, T=T), c.ink(f'{x},-90 {x+6},0 {x},60', 1.5, taper=None, clip=f, T=T))
    f = c.part('22,-10 28,-36 34,-62 44,-84 57,-86 62,-72 58,-46 62,-22 66,-4!', 'skin', r=11, T=T, **HD); c.fill('0,-46! 80,-40! 80,20! 0,20!', 'graph', 1, clip=f, T=T); c.ink('10,-47 40,-41 80,-42', 1.5, taper=None, clip=f, T=T); c.fill('43,-78 53,-80 55,-70 46,-68', 'skin', 0, clip=f, T=T)
    for p, x, n in (('78,-14 104,-22 122,-38 130,-60 142,-64 150,-54 144,-32 126,-10 98,4 78,6', 92, '134,-54 144,-58 146,-48 138,-42'), ('80,-8 112,-12 134,-28 144,-52 156,-56 164,-45 158,-22 138,2 108,14 80,14', 96, '148,-46 158,-50 160,-39 152,-33'), ('80,0 112,0 136,-14 148,-34 160,-36 166,-25 158,-4 138,14 108,24 78,22', 96, '152,-28 161,-30 162,-20 154,-15')):
        f = c.part(p, 'skin', r=10, T=T, cast=(1, 5), **HD); G(f, x); c.fill(n, 'skin', 0, clip=f, T=T)
    f = c.part('-16,-24! 10,-24 34,-14 60,-10 80,-4! 92,8 92,26 78,40 50,44 22,34 4,26 -16,24!', 'graph', r=14, T=T, **HD); c.ink('6,-22 30,-6 60,2 80,4', 1.5, mat='graph', tone=0, clip=f, T=T)
    f = c.part('72,8 98,12 120,2 132,-14 144,-14 149,-2 140,16 120,31 94,38 68,36', 'skin', r=10, T=T, cast=(-1, 4), **HD); G(f, 88); c.fill('136,-7 144,-8 145,1 138,4', 'skin', 0, clip=f, T=T)
    c.part('-26,-27! -10,-29! -10,29! -26,27!', 'coat', r=5, T=T, w=2, **HK)
def key(c, T):
    """The key of somebody else's ship, with the label still on it: a ring like an orbit, a light in the middle, two teeth."""
    c.cord('-38,4 -50,14 -58,6 -70,16', 'red', 3.4, w=1.6, T=T); c.part('-66,8! -98,0! -108,11! -102,28! -70,34!', 'vest', r=2, w=2, T=T, sh=['-102,28! -104,17! -68,23! -70,34!'], **HK); c.ink('-94,10 -75,15', 1.6, mat='line_v', T=T, taper=None); c.ink('-94,18 -81,21', 1.6, mat='line_v', T=T, taper=None)
    f = c.part('14,-6! 64,-6! 68,0! 64,6! 60,6! 60,20! 49,20! 49,6! 42,6! 42,15! 32,15! 32,6! 14,6!', 'hull', r=4, w=2.2, T=T, **HK); c.fill('14,2! 70,2! 70,24! 14,24!', 'hull', 2, clip=f, T=T)
    c.part(disc(-8, 0, 31, 25), 'hull', r=6, w=2.3, T=T, hole=[disc(-8, 0, 20, 15)], cast=(2, 4), **HK)
    c.ink('-29,0 13,0', 5.4, T=T, taper=None); c.ink('-28,0 12,0', 2.2, mat='hull', tone=2, T=T, taper=None); c.part(disc(-8, 0, 9.5), 'amber', r=4, w=1.9, T=T); c.fill(disc(-10, -3, 3.4), 'amber', 0, T=T)
def fist(c, T):
    """Closed, back of the hand up, seen from the thumb side. Along +x, thumb at -y... on top."""
    f = c.part('-16,-25! 16,-38 48,-48 80,-42 96,-22 98,8 86,36 48,42 12,34 -16,26!', 'graph', r=16, T=T, **HD)
    for i, (p, n) in enumerate((('50,-50 76,-52 98,-42 106,-28 98,-18 70,-18 46,-20 40,-36', None), ('42,-20 74,-22 104,-18 113,-5 104,7 74,7 42,6 34,-8', None), ('44,5 74,4 102,8 109,19 100,30 72,30 46,27 38,16', None), ('50,28 72,28 92,30 97,40 88,49 68,50 52,46 46,37', None))):
        f = c.part(p, 'skin', r=11, T=T, **HD); c.fill('88,-60! 120,-60! 120,60! 86,60! 90,0', 'graph', 1 if i < 2 else 2, clip=f, T=T); c.ink('88,-60 92,0 86,60', 1.4, taper=None, clip=f, T=T)
    f = c.part('4,-24 26,-48 52,-60 78,-54 95,-41 94,-29 80,-27 56,-34 40,-24 24,-4 6,-4', 'skin', r=13, T=T, cast=(1, 5), **HD); c.fill('-20,-80! 40,-80! 48,-50 44,-28! 20,10! -20,10!', 'graph', 1, clip=f, T=T); c.ink('42,-68 49,-50 43,-30', 1.5, taper=None, clip=f, T=T); c.fill('80,-48 91,-41 90,-34 80,-36', 'skin', 0, clip=f, T=T)
    c.part('-26,-27! -10,-29! -10,29! -26,27!', 'coat', r=5, T=T, w=2, **HK)
def hand_open(c, T):
    """Spread for balance, palm to us, bare. Thumb on top."""
    def finger(x, y, r, l, b=9.5, bend=8):
        F = T @ M.at(x, y, r); f = c.part(f'-10,{-b} {l*.40},{-b*.92} {l*.52},{-b} {l*.80},{-b*.74+bend*.4} {l},{bend} {l*.82},{b*.80+bend*.6} {l*.50},{b} -10,{b}', 'skin', r=b, T=F, **HD); c.ink(f'{l*.30},{-b*.6} {l*.33},{b*.6}', 1.3, mat='line_s', T=F); c.ink(f'{l*.58},{-b*.6} {l*.61},{b*.4}', 1.3, mat='line_s', T=F)
    finger(46, 28, 36, 48, 8, -6); finger(58, 11, 14, 62, 9.5, -5); finger(62, -8, -5, 67, 10, 4); finger(56, -25, -24, 60, 9.5, 6)
    pm = c.part('-20,-22! 14,-32 44,-36 62,-30 68,-8 64,14 52,34 30,36 10,30 -20,22!', 'skin', r=15, T=T, cast=(1, 4), **HD); c.shade('62,-30! 68,-8 64,14 52,34 30,36! 46,16 52,-4 50,-22!', 2, T=T, clip=pm); c.ink('54,-24 36,-14 27,6 28,26', 1.6, mat='line_s', T=T); c.ink('62,6 49,4 38,-4', 1.4, mat='line_s', T=T)
    F = T @ M.at(12, -22, -58); f = c.part('-14,-12 14,-13 32,-10 50,-8 60,2 50,10 28,12 -10,16', 'skin', r=11, T=F, **HD); c.ink('30,-7 34,6', 1.3, mat='line_s', T=F)

# ------------------------------------------------------------------ the body in the hero pose, in sheet pixels. Her right side is on the left. Weight on that leg, hip pushed out, the boot in front
REST = dict(neck=(352, 202), nS=(268, 240), nE=(178, 368), nW=(262, 454), fS=(442, 230), fE=(522, 352), fW=(602, 272), nH=(300, 470), nK=(290, 668), nA=(294, 856), fH=(378, 482), fK=(474, 650), fA=(562, 822))
def cut(c, pts): return c._mask_full(pts, ID)
def near_leg(c):
    """Flight trousers, worn thin at the knee, tucked into an ordinary boot."""
    f = c.part('270,430! 256,480 254,530 258,586 265,640 264,690 259,728 262,776! 292,784 320,774! 325,730 321,690 320,650 326,600 340,550 352,510! 372,440!', 'trous', r=30, soft=3.2, **C)
    c.fill('240,430! 268,430! 262,490 263,540 267,590 273,640 272,690 267,730 268,780! 240,780!', 'suit', 2, clip=f); c.ink('270,440 263,490 264,540 268,590 274,640 273,690 268,730 269,776', 1.5, mat='line_g', clip=f, taper=None)
    for q, t in (('350,496,2 330,524,11 296,540,8 274,540,1', 2), ('356,520,2 334,548,12 304,566,2', 2), ('268,630,1 290,622,9 324,604,14', 2), ('266,694,1 292,704,10 324,692,14', 2), ('258,744,2 284,752,11 322,738,14', 2), ('324,756,12 296,768,8 270,766,1', 2), ('352,508,14 336,560,10 324,610,8 318,650,3', 3)): c.fold(q, t, clip=f)
    # quilted knee, sewn on
    g = c.part('272,642! 294,634 316,640! 320,668 316,698! 294,706 270,698! 268,670', 'trous', r=10, w=2.0, **C, sh=['302,630! 325,636! 325,704! 296,710! 306,670!'])
    for y in (654, 670, 686): c.ink(f'266,{y} 292,{y-4} 322,{y+1}', 1.5, mat='line_g', clip=g, taper=None)
    c.fill('276,646! 292,641! 292,647! 276,652!', 'trous', 0, clip=g)
    c.ink('330,500 322,540 312,580', 1.6, mat='line_g', clip=f); c.ink('300,712 298,742 302,768', 1.5, mat='line_g', clip=f)
def drop_pouch(c):
    """Rescue flares in a drop pouch on the thigh."""
    c.part('256,590! 292,600 332,590! 331,604! 292,614 257,604!', 'red', r=4, w=2.1, cast=(1, 5), **HK); c.part('276,470! 288,472! 288,540! 276,538!', 'red', r=3, w=2.0, cast=(2, 3), **HK)
    for x, m in ((262, 'hull'), (275, 'coat'), (288, 'hull')): c.part(f'{x},536! {x+11},537! {x+11},566! {x},566!', m, r=5, w=2.0, **HK); c.fill(f'{x},545! {x+11},546! {x+11},550! {x},549!', 'red', 1)
    f = c.part('256,556! 280,561 304,558! 305,604 300,622! 279,628 260,620! 255,590', 'graph', r=8, w=2.4, cast=(4, 6), **C); c.ink('258,576 280,581 304,577', 1.6, mat='line_g', clip=f, taper=None); c.fill('259,560! 278,564! 278,568! 259,564!', 'graph', 0, clip=f); c.part('274,574! 286,575! 286,590! 280,594! 274,589!', 'hull', r=2, w=1.7)
def near_boot(c, T=None):
    """An ordinary boot. Good leather, resoled twice, straps over the instep."""
    K = dict(T=T) if T else {}
    # sole with a real heel
    c.part('288,884! 336,874! 339,914! 330,919 300,921! 290,916!', 'vest', r=5, w=2.4, **HK, **K); c.part('202,892! 220,904 250,908 296,900! 298,912! 256,921 222,918 204,908!', 'vest', r=5, w=2.4, **HK, **K)
    f = c.part('260,758! 292,770 323,758! 324,796 316,832 326,856 335,884! 310,898 284,900 252,906 222,904 202,896! 198,882 210,868 232,856 252,842 262,822 264,792', 'graph', r=18, w=2.6, **C, **K)
    c.shade('304,764! 330,754! 330,800 324,834 340,890! 300,906! 306,870 300,830 308,796!', 2, clip=f, **K)
    for q in ('262,806,1 284,816,8 320,804,10', '258,836,2 280,846,9 318,834,4'): c.fold(q, clip=f, **K)
    c.ink('234,856 244,868 248,886 244,905', 1.8, clip=f, taper=None, **K); c.ink('240,854 250,867 254,886 250,905', 1.2, mat='line_g', clip=f, taper=None, **K); c.fill('216,868! 232,860! 236,866! 222,875! 212,884! 208,880!', 'graph', 0, clip=f, **K); c.fill('267,788! 273,790! 272,818 266,832! 264,820!', 'graph', 0, clip=f, **K)
    c.ink('286,776 284,806 276,836 262,858', 1.5, mat='line_g', clip=f, taper=None, **K); c.ink('316,836 304,858 304,898', 1.6, mat='line_g', clip=f, taper=None, **K)
    c.part('253,756! 292,768 329,754! 330,776! 292,790 254,778!', 'graph', r=7, w=2.4, cast=(1, 6), **C, **K); c.ink('257,773 292,784 328,771', 1.3, mat='graph', tone=0, taper=None, **K)
    for y, s_ in ((800, 0), (846, -7)):
        c.part(f'{259+s_},{y}! {288+s_*.5},{y+10} {323},{y-2}! {324},{y+9}! {288+s_*.5},{y+22} {257+s_},{y+11}!', 'red' if y < 830 else 'red', r=4, w=2.0, cast=(1, 4), **HK, **K); c.part(f'{276+s_*.6},{y+5}! {290+s_*.6},{y+8}! {289+s_*.6},{y+23}! {275+s_*.6},{y+20}!', 'hull', r=2, w=1.7, **K)
def far_leg(c):
    f = c.part('338,440! 346,508! 366,546 392,584 420,628 446,664 458,694 470,730! 538,700! 520,662 502,634 484,598 462,548 442,500 430,440!', 'trous', r=30, soft=3.2, cast=(-4, 8), **C)
    c.fill('428,430! 440,494 460,546 482,596 500,632 518,662 540,700! 560,690! 500,560! 440,430!', 'suit', 1, clip=f); c.fill('440,500 460,546 482,596 500,632 518,662 540,700! 548,696! 526,656 508,626 490,592 468,542 446,494!', 'suit', 2, clip=f); c.ink('428,440 438,494 455,546 477,596 494,634 512,664 532,702', 1.5, mat='line_g', clip=f, taper=None)
    for q, t in (('352,508,2 376,520,13 420,512,8 448,496,1', 2), ('372,548,2 396,552,12 436,536,2', 2), ('416,622,2 446,620,12 492,606,3', 2), ('452,678,2 478,676,12 512,656,4', 2), ('348,510,8 378,560,14 412,616,12 440,660,10 456,700,6', 2), ('400,600,2 424,636,8 446,668,6 456,700,2', 3)): c.fold(q, t, clip=f)
    g = c.part('440,640! 460,622 484,612! 498,634 506,658! 488,676 462,688! 448,664', 'trous', r=10, w=2.0, **C, sh=['440,640! 450,634! 466,662! 482,680! 462,690!'])
    for i in (0, 1, 2): c.ink(f'{444+i*8},{650+i*14} {468+i*8},{636+i*13} {494+i*6},{622+i*14}', 1.5, mat='line_g', clip=g, taper=None)
def torso(c):
    """A padded vest, closed to the throat."""
    c.part('338,140! 340,170 330,206! 356,220 396,204! 386,170 384,140!', 'skin', r=14, t1=.42, sh=['330,130! 390,130! 392,176 372,186 350,176 338,160!'])
    f = c.part('316,204! 320,256 312,308 304,356 298,400 294,446! 350,462 420,460! 426,400 422,350 426,300 436,250 418,204!', 'vest', r=30, soft=3, **C)
    for q in ('322,262 372,276 432,262', '312,316 368,328 430,316', '302,372 360,384 428,374'): c.ink(q, 1.7, mat='line_v', clip=f, taper=(.4, .4))
    for q, t in (('426,300,3 396,312,10 360,316,1', 2), ('428,356,4 392,368,11 350,372,1', 2), ('424,420,4 386,428,12 340,424,1', 2), ('300,420,2 330,436,9 360,440,1', 2), ('432,250,18 420,300,14 424,360,16 422,460,20', 2)): c.fold(q, t, clip=f)
    c.fill('328,270! 352,277! 351,284! 327,277!', 'vest', 0, clip=f); c.fill('318,324! 342,331! 341,338! 317,331!', 'vest', 0, clip=f)
    c.ink('372,218 366,280 350,360 330,452', 5.5, mat='ink', clip=f, taper=None); c.ink('372,218 366,280 350,360 330,452', 2.6, mat='suit', tone=2, clip=f, taper=None)
    c.part('330,190! 352,206 394,186! 400,212! 356,230 324,214!', 'graph', r=7, w=2.4, cast=(1, 6), **C); c.ink('330,202 354,217 397,200', 1.4, mat='graph', tone=0, taper=None); c.part('352,322! 363,324! 361,344! 354,349! 349,342!', 'red', r=2, w=1.8, cast=(1, 3), **HK)
def belts(c, clip=None, k=True):
    """A flat belt for the trousers and, over it, the five-point harness of a pilot's seat."""
    f = c.part('290,430! 350,447 435,445! 437,465! 350,468 287,450!', 'graph', r=6, w=2.2, cast=(1, 5) if k else None, clip=clip, **C); c.ink('290,436 350,453 434,451', 1.3, mat='graph', tone=0, taper=None, clip=f)
    if not k: return
    g = c.part('272,446! 312,468 366,486 436,488! 437,508! 364,507 306,488 268,464!', 'red', r=6, w=2.3, cast=(1, 7), **HK); c.ink('272,452 312,474 366,491 436,493', 1.2, mat='line_h', taper=None, clip=g); c.ink('269,460 308,483 365,502 436,503', 1.2, mat='line_h', taper=None, clip=g)
    T = M.at(354, 494, 12); c.part(disc(0, 0, 19, 18, n=8, rot=22), 'hull', r=5, w=2.4, T=T, cast=(2, 5), **HK); c.part(disc(0, 0, 10), 'graph', r=4, w=1.8, T=T, **C); c.fill('3,-7! -3,-7 -7,-2 -7,3 -3,7 3,7! -1,4 -2,0 -1,-4', 'amber', 1, T=T)
def coil(c, bx, by):
    """The homing line of the boot: hangs on the harness and runs down to the ring on the calf."""
    for q in ('402,502 382,530 376,572 388,600 408,598 420,566 418,524 406,504', '404,502 394,536 392,580 406,612 428,606 438,564 428,522 408,504', '406,502 404,534 408,562 416,574 424,560 422,534 412,506'): c.cord(q, 'red', 6, w=2.1, cast=(-2, 5))
    c.part('394,496! 416,496! 417,512! 393,512!', 'graph', r=4, w=2.0, cast=(1, 4), **C)
    c.cord(f'422,586 430,640 {(422+bx)/2-6:.0f},{by-6:.0f} {bx-18:.0f},{by+22:.0f} {bx:.0f},{by:.0f}', 'red', 6, w=2.1, cast=(-2, 5))

# ------------------------------------------------------------------ the coat
NEAR = '330,204! 300,212 272,226 254,252! 262,300 262,350 254,402 236,456 200,518 150,578 100,624 44,656! 56,680 84,684! 84,706 124,726! 138,712! 150,734 204,740! 232,670 254,594 278,522 302,456! 320,400 328,350 332,300 338,250!'
FAR = '382,204! 412,206 438,214 456,232! 462,280 458,340 452,390 464,450 488,520 520,590 552,650 584,696! 566,704 560,716! 536,712 524,726 496,722! 484,650 464,580 444,510 422,450! 414,400 410,340 404,280 394,240!'
def back(c):
    """The inside of the coat behind the legs. It is split at the back up to the hips: whoever kicks needs room."""
    f = c.part('286,430! 232,520 180,640 150,728! 196,748 244,750 262,730! 270,640 290,540 330,470!', 'lining', r=20, w=2.6, **C)
    for q in ('272,470,4 236,600,16 206,740,26', '290,480,4 262,600,12 246,740,16'): c.fold(q, 3, clip=f)
    c.part('186,724! 230,736 266,722! 262,744! 230,754 180,744!', 'coat', r=4, w=2.0, clip=f, sh=['100,690! 560,690! 560,760! 100,760!'], **HK)
    c.part('390,440! 420,540 456,640 486,722! 510,716! 480,600 440,440!', 'lining', r=20, w=2.6, **C)
def lapel_folds(c, f, side):
    if side == 'n':
        for q, t in (('250,404,3 276,412,10 320,398,3', 2), ('292,452,3 256,520,13 200,610,20 146,730,26', 2), ('300,460,3 282,530,12 250,620,20 212,740,30', 2), ('250,470,2 204,540,10 146,612,12 78,690,22', 2), ('286,480,2 270,540,6 244,620,9 204,740,12', 3), ('276,480,1 226,560,7 170,650,9 128,724,12', 3), ('330,240,16 326,300,14 322,350,12 306,420,10', 2), ('262,352,2 282,360,8 316,348,2', 2)): c.fold(q, t, clip=f)
        c.fill('230,486! 237,490! 206,532 158,586 112,628! 106,622! 152,580 198,528!', 'coat', 0, clip=f); c.fill('270,250! 278,250! 276,300 276,340! 268,336! 268,296!', 'coat', 0, clip=f)
    else:
        for q, t in (('460,236,12 458,300,14 454,350,14 452,400,12', 2), ('458,392,3 440,404,10 414,396,2', 2), ('430,456,3 466,530,12 496,620,16 520,726,20', 2), ('462,440,6 490,520,16 532,600,20 576,694,26', 2), ('466,456,2 494,534,7 536,616,8 566,690,9', 3), ('456,336,2 438,348,8 414,342,2', 2)): c.fold(q, t, clip=f)
def near_coat(c, upper=False, fly=False):
    m = cut(c, '200,190! 420,190! 420,300! 330,464! 296,470! 262,476! 200,480!') if upper else None
    f = c.part(NEAR, 'coat', r=22, w=2.6, cast=(6, 8) if upper else None, nocast=cut(c, NEAR) if upper else None, clip=m, open=['190,440! 312,440! 312,520! 190,520!'] + (['190,372! 268,372! 268,480! 190,480!'] if fly else []) if upper else (), **C); lapel_folds(c, f, 'n')
    # storm flap along the front edge, hem band, repairs
    fl = c.part('330,204! 338,250 332,300 328,350 320,400 302,456! 278,522 256,592 236,664 212,730! 196,731! 220,660 241,588 262,518 286,452! 303,398 311,350 315,300 318,250 312,208!', 'graph', r=5, w=1.8, clip=f, t1=.5, t2=0, th=2)
    c.ink('324,226 326,262 321,310 316,352 308,398 293,454 270,522 248,592 228,664 206,728', 1.2, mat='graph', tone=0, clip=fl, taper=None)
    c.ink('62,654 92,682 134,706 180,722 222,722', 1.6, mat='line_c', clip=f, taper=None); c.ink('70,650 98,676 138,699 182,715 224,715', 1.1, mat='line_c', clip=f, taper=None)
    if not upper:
        q0 = M.at(-10, -6) ; g = c.part('170,606! 206,622! 192,660! 154,646!', 'suit', r=3, w=1.9, clip=f, T=q0, sh=['196,618! 206,622! 192,660! 154,646! 158,638! 186,648!'], **HK)
        for q in ('174,602 170,614', '186,607 182,619', '198,612 194,624', '164,614 174,620', '158,632 168,637', '162,642 157,653', '175,647 170,658', '187,652 183,663', '196,630 208,634', '190,644 202,649'): c.ink(q, 2.4, mat='red', taper=None, T=q0)
    else:
        # the place where somebody else's badge was: cloth that has not faded, and the threads
        B = M.at(9, 3)
        c.fill('273,266! 300,270! 300,290! 285,302! 271,286!', 'coat', 0, clip=f, T=B)
        for q in ('277,263 276,270', '287,265 286,272', '297,266 296,273', '303,278 297,277', '303,288 297,286', '295,298 291,293', '286,306 285,299', '276,296 279,291', '268,285 274,284', '269,275 275,275'): c.ink(q, 1.5, mat='line_c', clip=f, taper=None, T=B)
        c.part('268,318! 304,328! 303,338! 267,328!', 'graph', r=3, w=1.8, clip=f, cast=(0, 3)); c.part('292,325! 303,328! 303,342! 298,346! 292,340!', 'red', r=2, w=1.6, clip=f)
def far_coat(c, upper=False, fly=False):
    m = cut(c, '370,190! 480,190! 480,452! 370,452!') if fly else cut(c, '370,190! 480,190! 480,436! 438,440! 440,512! 370,512!') if upper else None
    f = c.part(FAR if not fly else '382,204! 412,206 438,214 456,232! 462,280 456,330 442,388 428,440 424,470! 414,470! 414,400 410,340 404,280 394,240!', 'coat', r=22, w=2.6, cast=(-6, 8) if upper else None, nocast=cut(c, FAR) if upper else None, clip=m, open=['434,424! 520,424! 520,560! 434,560!', '430,504! 460,504! 460,540! 430,540!'] if upper and not fly else (), **C); lapel_folds(c, f, 'f')
    fl = c.part('382,204! 394,240 404,280 410,340 414,400 422,450! 444,510 466,580 490,650 508,720! 522,722! 504,648 480,576 458,506 436,446! 428,398 424,338 418,276 408,236 398,206!', 'graph', r=5, w=1.8, clip=f, t1=.5, t2=0, th=2, sh=['420,440! 440,440! 530,730! 500,730!'])
    c.ink('392,214 402,240 411,280 417,340 421,398 430,448 452,508 474,578 498,650 516,720', 1.2, mat='graph', tone=0, clip=fl, taper=None)
    c.ink('496,710 530,710 562,700 580,684', 1.6, mat='line_c', clip=f, taper=None); c.ink('494,703 528,703 558,693 574,678', 1.1, mat='line_c', clip=f, taper=None)
def collar_back(c):
    c.part('304,150! 322,138 372,132 412,146! 424,206! 356,236 296,212!', 'lining', r=10, w=2.6, **C, dk=['326,150! 400,146! 410,206! 330,206!'])
def collar(c):
    """The collar stands up. In it sits the visor, folded down under the chin."""
    f = c.part('411,140! 428,164 434,196 424,222! 406,262! 386,232! 398,202 404,172!', 'graph', r=8, w=2.6, cast=(-3, 7), **C); c.ink('415,150 414,174 407,204 397,231 407,252', 1.4, mat='graph', tone=0, clip=f, taper=None); c.fold('432,170,10 432,200,12 414,240,10', clip=f)
    c.part('424,196! 434,198! 424,224! 406,264! 397,246! 412,222!', 'coat', r=5, w=2.0, clip=f, **C)
    f = c.part('305,142! 290,166 283,196 290,226! 316,250 340,268! 346,240! 334,214 318,186!', 'graph', r=9, w=2.6, cast=(5, 7), **C); c.ink('301,154 311,190 325,218 338,243 335,262', 1.4, mat='graph', tone=0, clip=f, taper=None); c.fill('294,170! 301,172! 295,194 296,206! 290,205! 288,192!', 'graph', 0, clip=f)
    c.part('280,204! 294,212 318,232 344,244! 342,272! 314,252 286,230!', 'coat', r=5, w=2.0, clip=f, **C)
VIS = '312,176! 324,193 346,205! 352,212! 360,212! 366,204! 390,192 408,166! 412,188! 400,216 372,234! 360,230! 344,236! 322,226 308,204!'
def visor_down(c):
    """Clear amber glass, darker below, two hard reflections. It swings up over the eyes (see the action pose)."""
    m = c.tint(VIS, '#ff8a00', .60); c.tint('300,214! 330,222 356,228 386,216 420,196! 420,250! 300,250!', '#c24a00', .34, clip=m)
    c.ink([*P(VIS), P(VIS)[0]], 2.2, taper=None); c.ink('315,182 326,197 345,208! 351,215.5! 361,215.5! 368,207! 391,195 407,174', 1.7, mat='amber', tone=0, taper=None)
    c.fill('318,193! 330,203! 324,221! 313,209!', 'vest', 0, clip=m); c.fill('334,206! 339,208.5! 333,226! 328,223!', 'vest', 0, clip=m); c.fill('392,201! 403,186! 404,196! 394,213!', 'amber', 0, clip=m)
    for p in ('304,168! 315,169! 321,186! 317,206! 306,203! 302,186!', '404,160! 414,157! 419,174! 416,192! 406,196! 400,180!'): c.part(p, 'hull', r=4, w=2.2, cast=(1, 3), **HK)
    c.fill('308,176! 312,176! 314,187! 311,197! 308,196! 307,186!', 'graph', 2); c.fill('408,167! 411,166! 413,175! 411,186! 408,187! 406,178!', 'graph', 2)
def far_sleeve(c):
    """The sleeve of a pressure suit, sewn on where the old one was torn out."""
    f = c.part('424,212! 446,206 464,216 482,240 504,276 526,302! 540,300 558,280 578,256! 616,290! 598,314 570,346 546,374 524,388! 500,382 480,354 460,318 440,280 428,250', 'suit', r=20, w=2.6, cast=(-3, 9), **C)
    for q, t in (('440,270,3 462,268,10 492,252,2', 2), ('454,300,2 478,304,10 506,290,2', 2), ('566,342,3 562,322,10 548,300,2', 2), ('594,312,3 586,292,9 570,272,2', 2), ('432,250,12 452,306,12 482,360,12 520,388,8', 2), ('530,384,8 560,358,10 600,308,10', 2), ('520,304,8 510,290,6 500,276,1', 3)): c.fold(q, t, clip=f)
    c.fill('452,214! 460,217! 482,248 496,272! 490,274! 474,250!', 'suit', 0, clip=f); c.fill('560,284! 572,268! 577,271! 565,289!', 'suit', 0, clip=f)
    # armband from the coat, elbow bellows, wrist lock
    c.part('470,300! 502,280! 512,296! 480,318!', 'coat', r=6, w=2.0, clip=f, sh=['470,300! 478,295! 490,312! 480,318!'], **HK)
    g = c.part('520,298! 534,298! 562,356! 546,378! 524,390! 500,382! 492,372!', 'graph', r=10, w=2.2, clip=f, **C)
    for q in ('525,304 502,374', '527,306 516,386', '529,306 534,384', '531,304 551,370'): c.ink(q, 2.0, clip=g, taper=(.3, None) if 0 else (.3, .9))
    for q in ('523,312 506,366', '527,314 522,378', '531,312 542,372'): c.ink(q, 1.4, mat='graph', tone=0, clip=g, taper=(.1, .4))
    c.part('564,262! 578,249! 625,285! 612,301!', 'hull', r=6, w=2.4, cast=(-4, 4), **HK); c.ink('572,256 618,293', 1.6, mat='line_p', taper=None); c.fill('594,270! 600,275! 594,283! 588,278!', 'amber', 1)
def far_cap(c):
    """What is left of the coat's own sleeve, and big red stitches."""
    f = c.part('406,212! 434,210 454,220! 462,233! 453,237! 460,248! 448,249! 450,260! 439,258! 436,269! 428,262! 420,250!', 'coat', r=8, w=2.4, cast=(1, 6), **C); c.fold('470,236,8 452,252,10 436,268,8', clip=f); c.fill('416,216! 434,214 444,219! 434,221 418,222!', 'coat', 0, clip=f)
    for q in ('450,227 467,239', '467,228 451,240', '443,242 460,254', '458,241 445,256', '432,255 447,267', '446,253 433,268'): c.ink(q, 2.8, mat='red', taper=None)
def near_sleeve(c, yoke=True):
    f = c.part('308,216! 286,212 260,222 240,246 222,284 198,322 172,350 158,372! 164,390 184,402! 208,422 234,446 246,458! 280,426! 262,402 242,380 232,364! 246,338 268,302 286,266', 'coat', r=20, w=2.6, cast=(5, 7), **C)
    for q, t in (('240,356,3 214,350,12 176,352,2', 2), ('236,366,8 214,372,12 178,386,2', 2), ('286,268,18 266,308,16 242,344,14 232,368,8', 2), ('182,404,8 214,428,14 250,460,14', 2), ('228,300,2 250,306,9 268,300,2', 2), ('256,396,2 238,410,10 214,420,2', 2), ('246,262,2 270,272,10 290,262,2', 2), ('236,362,7 222,364,6 206,362,1', 3)): c.fold(q, t, clip=f)
    c.fill('256,232! 264,236! 246,258 232,286 218,310! 212,306! 230,274!', 'coat', 0, clip=f); c.fill('188,344! 194,348! 176,366! 170,366!', 'coat', 0, clip=f)
    # turned-back cuff
    g = c.part('230,440! 268,406! 292,428! 254,466!', 'graph', r=7, w=2.4, cast=(2, 7), **C); c.ink('238,447 275,413', 1.4, mat='graph', tone=0, clip=g, taper=None); c.fold('256,466,14 294,428,14', clip=g)
    if yoke: near_yoke(c)
def near_yoke(c):
    g = c.part('312,210! 286,207 258,218 236,246! 230,268! 250,262 274,254 300,258!', 'graph', r=8, w=2.4, cast=(1, 7), **C); c.ink('236,260 256,254 278,247 304,250', 1.4, mat='graph', tone=0, clip=g, taper=None); c.fill('250,232! 262,222! 278,216! 268,226! 256,238!', 'graph', 0, clip=g)
    c.part('262,218! 276,212! 292,246! 278,250!', 'vest', r=3, w=2.0, cast=(2, 4), **HK)

HT = (300, 44, -6, .5); FACE = .72
from scipy.interpolate import PchipInterpolator as Pc
_x = Pc([-200, 0, 110, 230, 330, 470, 680, 918, 1200], [-16, -16, -15, -13, -17, -32, -14, 4, 4]); _t = Pc([-200, 0, 110, 200, 300, 450, 1200], [-.03, -.05, -.07, -.10, -.085, 0, 0]); _h = Pc([-200, 300, 400, 480, 600, 700, 1200], [0, 0, .04, .07, .03, 0, 0])
def waist(p):
    q = np.array(p, float); x, y = q[:, 0], q[:, 1]; q[:, 0] = x - (x - 350)*.17*np.exp(-((y - 392)/62.)**2)*np.clip(1 - np.abs(x - 350)/190., 0, 1); return q
def sway(p):
    """The line of the body: hip out over the back leg, chest back over it, the shoulder on that side low. Waist drawn in."""
    q = waist(p); x, y = np.array(p, float)[:, 0], q[:, 1]; xx = q[:, 0].copy()
    q[:, 0] = xx + _x(y); q[:, 1] = y + (x - 345)*(_t(y) + _h(y)*np.clip(1 - np.abs(x - 345)/260., 0, 1)); return q
def hero(cs=None, k=1.0):
    """She has already stolen the ship. Weight on the back leg, thumb in the belt, the precious boot in front, somebody else's key in the air."""
    c, a = cs or (canvas(780, 960, 1, 20, 10, 3), canvas(780, 960, 1, 20, 10, 3)); c.G = a.G = sway
    Tb = M.at(562, 826, -10, .5); Ts = M.at(562, 826, -26.5, .5); idle_fire(a, Tb); aura_low(a, Ts, Tb); bx, by = Ts([[-88, -322]])[0]
    back(c); near_coat(c); far_coat(c); near_leg(c); near_boot(c); far_leg(c); shaft(c, Ts); foot(c, Tb); drop_pouch(c)
    collar_back(c); torso(c); belts(c); coil(c, bx, by); far_coat(c, True); near_coat(c, True)
    T = M.at(*HT); lw = c.lw; c.lw = lw*FACE; head_back(c, T); head(c, T); c.lw = lw; collar(c); visor_down(c); c.lw = lw*FACE; hair_front(c, T); c.lw = lw
    far_sleeve(c); far_cap(c); hand_toss(c, M.at(604, 270, -14, .52)); key(c, M.at(678, 138, -32, .82))
    Th = M.at(266, 446, 40, .5); thumb_belt(c, Th); belts(c, cut(c, '308,420! 440,420! 440,480! 306,480!'), False); near_sleeve(c); hand_belt(c, Th)
    c.rimlight(); return c, a

# ------------------------------------------------------------------ other poses: the same drawing, bent onto another skeleton
def bone(a, b, a2, b2, wide=1.0):
    """Map that brings bone a-b onto a2-b2: turn, and stretch only along the bone."""
    r, r2 = math.radians(ang(a, b)), math.radians(ang(a2, b2)); k = math.dist(a2, b2)/math.dist(a, b); R = lambda t: np.array([[math.cos(t), -math.sin(t)], [math.sin(t), math.cos(t)]])
    A = R(r2) @ np.diag([k, wide]) @ R(-r); return lambda p: (p[:, :2] - np.array(a)) @ A.T + np.array(a2)
class Pose:
    """pel = place of the hips. pelrot, chest, head = turns added up from below. The other joints are given in place."""
    P0 = np.array([340., 470.])
    def __init__(s, pel, pelrot=0, chest=0, head=0, **k):
        s.T0 = M.at(*pel, pelrot) @ M.at(*-s.P0); s.up = s.T0 @ M.at(*s.P0, chest) @ M.at(*-s.P0); nk = np.array(REST['neck'], float); s.hd = M.at(*nk, head) @ M.at(*-nk); s.J = dict(REST); s.rot = pelrot + chest
        for n in ('nH', 'fH'): s.J[n] = tuple(s.T0([REST[n]])[0])
        for n in ('nS', 'fS'): s.J[n] = tuple(s.up([REST[n]])[0])
        s.J.update(k)
    def body(s, p):
        p = waist(p)
        k = ss((458 - p[:, 1])/150)[:, None]; h = ss((212 - p[:, 1])/44)[:, None]; q = p[:, :2]*(1-h) + s.hd(p[:, :2])*h; return np.column_stack([s.T0(q)*(1-k) + s.up(q)*k, p[:, 2:]])
    def chain(s, a, b, c, root, w=30, rw=30):
        A, B, D = (np.array(REST[n], float) for n in (a, b, c)); f1, f2 = bone(A, B, s.J[a], s.J[b]), bone(B, D, s.J[b], s.J[c]); u1, u2 = (B-A)/math.dist(A, B), (D-B)/math.dist(B, D); u = (u1+u2)/np.hypot(*(u1+u2))
        def g(p):
            q = p[:, :2]; k = ss(((q-B) @ u)/(2*w) + .5)[:, None]; r = f1(q)*(1-k) + f2(q)*k; h = ss(((q-A) @ u1)/(2*rw) + .5)[:, None]; return np.column_stack([root(q)*(1-h) + r*h, p[:, 2:]])
        return g
    def hand(s, side, sc=.5): e, w = s.J[side + 'E'], s.J[side + 'W']; return M.at(*w, ang(e, w), sc)
VIS_UP = '30,124! 64,117 104,114 138,122! 150,130! 158,130! 168,121 206,122! 210,148! 196,168 172,177! 160,163! 148,162! 136,178 104,186 62,176 30,152!'
def visor_up(c, T):
    m = c.tint(VIS_UP, '#ff8a00', .52, T=T); c.tint('20,152! 80,166 140,164 220,150! 220,200! 20,200!', '#c24a00', .30, clip=m, T=T); q = P(VIS_UP)
    c.ink([*q, q[0]], 2.4, taper=None, T=T); c.ink('33,128! 64,121 104,118 137,126! 150,134! 158,134! 168,125 203,126!', 1.8, mat='amber', tone=0, taper=None, T=T)
    c.fill('52,124! 74,122! 58,172! 40,164!', 'vest', 0, clip=m, T=T); c.fill('80,121! 87,121! 71,176! 64,174!', 'vest', 0, clip=m, T=T); c.fill('184,128! 194,128! 184,166! 176,170!', 'vest', 0, clip=m, T=T)
    c.part('20,140! 38,134! 40,158! 34,226! 22,224! 24,160!', 'hull', r=4, w=2.4, T=T, **HK)
def tails(c):
    """The coat behind her: two tails that stream back along the line of flight."""
    f = c.part('470,404! 420,470 330,520 220,560 120,560! 134,590 116,606! 160,622 168,646! 260,640 370,590 450,520 500,452!', 'lining', r=18, w=2.6, **C)
    for q in ('470,450,3 380,540,16 260,590,22 140,600,14', '480,430,3 400,500,10 300,550,12 180,580,8'): c.fold(q, 3, clip=f)
    c.fill('120,560! 134,590! 116,606! 160,622! 168,646! 184,644! 176,614! 134,600! 152,588! 140,560!', 'coat', 2, clip=f)
def near_tail(c):
    f = c.part('452,316! 392,352 300,384 190,388 60,340! 76,376 52,398! 92,424 86,452! 126,462 140,488! 250,506 360,484 440,446 482,420!', 'coat', r=24, w=2.6, cast=(2, 10), **C)
    for q, t in (('430,372,3 330,420,14 200,436,16 70,404,22', 2), ('446,400,3 360,452,12 240,474,18 110,452,16', 2), ('440,360,2 340,396,8 220,406,8 110,380,12', 2), ('440,390,2 350,438,6 230,454,7 100,430,8', 3), ('470,430,16 400,478,14 280,510,16 160,500,14', 2)): c.fold(q, t, clip=f)
    c.fill('392,358! 300,391 190,396 100,366! 104,374! 190,404 302,400 396,366!', 'coat', 0, clip=f)
    fl = c.part('484,418! 440,446 360,484 250,506 140,488! 134,474! 250,488 352,466 430,430 466,404!', 'graph', r=5, w=1.8, clip=f, t1=.5, t2=0, th=2); c.ink('476,412 434,439 356,476 250,497 140,481', 1.2, mat='graph', tone=0, clip=fl, taper=None)
    c.ink('78,344 96,376 72,398 110,422 106,448 144,462 156,488', 1.5, mat='line_c', clip=f, taper=None)
    q0 = M.at(196, 420, 78) @ M.at(-180, -634); c.part('170,606! 206,622! 192,660! 154,646!', 'suit', r=3, w=1.9, clip=f, T=q0, sh=['196,618! 206,622! 192,660! 154,646! 158,638! 186,648!'], **HK)
    for q in ('174,602 170,614', '186,607 182,619', '198,612 194,624', '164,614 174,620', '158,632 168,637', '162,642 157,653', '175,647 170,658', '187,652 183,663', '196,630 208,634', '190,644 202,649'): c.ink(q, 2.4, mat='red', taper=None, T=q0)
def kick(cs=None):
    """Rocket kick: the boot flies, she goes along. Visor up, coat behind."""
    c, a = cs or (canvas(1100, 860, 1, 20, 50, 3), canvas(1100, 860, 1, 20, 50, 3))
    p = Pose((470, 420), -18, -18, 26, nK=(592, 556), nA=(414, 622), fK=(694, 470), fA=(868, 552), nE=(158, 330), nW=(56, 268), fE=(534, 250), fW=(628, 184)); J = p.J
    r = ang(J['fK'], J['fA']) - 90; Ts = M.at(*J['fA'], r, .5); Tb = M.at(*J['fA'], -20, .5); jet(a, Tb @ M.at(-150, 82, 4, 1.12) @ M.at(150, -82), 1.16); aura_low(a, Ts, Tb); bx, by = Ts([[-88, -322]])[0]
    tails(c); near_tail(c)
    fl = p.chain('fH', 'fK', 'fA', p.T0); nl = p.chain('nH', 'nK', 'nA', p.T0, w=44); fa = p.chain('fS', 'fE', 'fW', p.up); na = p.chain('nS', 'nE', 'nW', p.up)
    c.G = p.body; collar_back(c); c.G = fa; far_sleeve(c); c.G = None; fist(c, p.hand('f', .52))
    c.G = fl; far_leg(c); c.G = None; shaft(c, Ts); foot(c, Tb)
    c.G = nl; near_leg(c); drop_pouch(c); c.G = None; near_boot(c, M.at(*J['nA'], ang(J['nK'], J['nA']) - 90, .94, flip=-1, sy=.94) @ M.at(-294, -856))
    c.G = p.body; torso(c); belts(c); far_coat(c, True, True); near_coat(c, True, True); far_cap(c)
    hx, hy = p.body(np.array([[404., 502.]]))[0][:2]; T = M.at(*HT); lw = c.lw; c.lw = lw*FACE; head_back(c, T); head(c, T, 'grin'); visor_up(c, T); c.lw = lw; collar(c); c.lw = lw*FACE; hair_front(c, T); c.lw = lw; c.G = None
    c.cord(f'{hx:.0f},{hy:.0f} {hx+60:.0f},{hy-64:.0f} {bx-70:.0f},{by-76:.0f} {bx-6:.0f},{by-60:.0f} {bx:.0f},{by:.0f}', 'red', 6, w=2.1, cast=(-2, 6))
    w = J['nW']; hand_open(c, M.at(*w, ang(J['nE'], w), .52, sy=-.52)); c.G = na; near_sleeve(c, False); d = ((ang(J['nS'], J['nE']) - ang(REST['nS'], REST['nE']) + 180) % 360 - 180)*.5 + p.rot*.5; c.G = None; T = M.at(J['nS'][0]-10, J['nS'][1]-8, d+17, .94) @ M.at(-REST['nS'][0], -REST['nS'][1]); c.G = lambda q: T(q); near_yoke(c); c.G = None
    c.rimlight(); return c, a
FIG = dict(hero=hero, kick=kick)

# ------------------------------------------------------------------ the sheet
FONT = ROOT + '/game/assets/fonts/'
def picture(f, w, h, k, ox, oy, lw=None, out=6, black=None, ss_=3):
    cs = [canvas(w, h, k, ox, oy, ss_, lw) for i in (0, 1)]; f(cs); im = Image.new('RGBA', (w, h)) if black else cs[1].rgba(w=0); im.alpha_composite(cs[0].rgba(w=out, black=black)); return im
def fit(im, h): im = im.crop(im.getbbox()); return im.resize((round(im.width*h/im.height), h), Image.LANCZOS)
def make():
    W, H = 1500, 1125; ink = INK; big2 = Image.new('RGB', (W*2, H*2), hexc('#cfe7ea')); d = ImageDraw.Draw(big2); X = lambda *q: [v*2 for v in q]
    d.rectangle(X(0, 1020, W, H), fill=hexc('#b5d3d8')); d.ellipse(X(196, 1008, 742, 1052), fill=hexc('#8fb4bd'))
    FR = dict(face=(812, 176, 318, 372), boot=(1150, 176, 310, 372), kick=(812, 612, 454, 344))
    for x, y, w, h in FR.values(): d.polygon(X(x, y, x+w-22, y, x+w, y+22, x+w, y+h, x+22, y+h, x, y+h-22), fill=ink)
    chips = [('coat', 'Mustard'), ('graph', 'Graphite'), ('vest', 'Cream'), ('hull', 'Pearl'), ('hair', 'Tomato'), ('skin', 'Brown'), ('amber', 'Amber'), ('fire', 'Star blue')]
    for i, (m, n) in enumerate(chips):
        x = 815 + i*82; d.rectangle(X(x-3, 1032, x+65, 1078), fill=ink); a_, b_ = (1, 2) if m != 'fire' else (2, 1); d.rectangle(X(x+2, 1037, x+60, 1073), fill=hexc(MATS[m][a_])); d.polygon(X(x+60, 1049, x+60, 1073, x+26, 1073), fill=hexc(MATS[m][b_]))
    sh = big2.resize((W, H), Image.LANCZOS).convert('RGBA')
    def panel(key, im, bg, bg2, cutp):
        x, y, w, h = FR[key]; w2, h2 = w-10, h-10; p = Image.new('RGBA', (w2*2, h2*2), hexc(bg)); g = ImageDraw.Draw(p); g.polygon([(a*w2*2, b*h2*2) for a, b in cutp], fill=hexc(bg2)); p = p.resize((w2, h2), Image.LANCZOS); p.alpha_composite(im)
        m = Image.new('L', (w2*2, h2*2)); ImageDraw.Draw(m).polygon([0, 0, (w2-20)*2, 0, w2*2, 40, w2*2, h2*2, 40, h2*2, 0, (h2-20)*2], fill=255); sh.paste(p, (x+5, y+5), m.resize((w2, h2), Image.LANCZOS))
    # the figure
    k = .985; sh.alpha_composite(picture(hero, 800, 950, k, 12, 12), (22, 128))
    k = 1.70; panel('face', picture(hero, 308, 362, k, -263*k, -2*k, lw=1.55), '#a9d3ea', '#8cc0e2', [(0, .75), (1, .18), (1, 1), (0, 1)])
    k = 1.10; panel('boot', picture(hero, 300, 362, k, -432*k, -646*k, lw=1.12), '#dfe9f4', '#c9d9ee', [(0, 1), (1, .3), (1, 1)])
    k = .425; panel('kick', picture(kick, 444, 334, k, 10, 18, lw=.62, out=5), '#f7e6bd', '#f0d594', [(0, .30), (1, .62), (1, .84), (0, .52)])
    b = fit(picture(hero, 400, 480, .5, 6, 6, lw=.5, out=4, black=INK, ss_=2), 268); sh.alpha_composite(b, (1284, 634))
    s = fit(picture(hero, 280, 340, .34, 4, 4, lw=.42, out=5), 64); g = Image.merge('RGBA', (*[s.convert('LA').getchannel(0)]*3, s.getchannel(3))); sh.alpha_composite(s, (1288, 952)); sh.alpha_composite(g, (1352, 952))
    d = ImageDraw.Draw(sh); D = lambda k: ImageFont.truetype(FONT + 'SundertowDisplay.ttf', k); S = lambda k: ImageFont.truetype(FONT + 'Inter-SemiBold.otf', k)
    title = lambda t, x, y, k=30: d.text((x, y), t, font=D(k), fill=ink, anchor='ls'); note = lambda t, x, y, k=20, a='ls': d.text((x, y), t, font=S(k), fill=ink, anchor=a)
    title('SKIP B: OUTLAW PILOT', 50, 82, 60); note('She has already stolen the ship. Hero, acrobat, light. Concept drawing, not a game model.', 52, 116, 23)
    title('FACE', 812, 164); title('THE LEFT BOOT', 1150, 164); title('ROCKET KICK', 812, 600); title('IN BLACK', 1290, 600); note('64 px', 1424, 1012)
    note('Visor up, coat behind, the boot goes first.', 812, 986)
    note('The coat is not hers. The key is not hers.', 52, 1078, 22); note('The star in the boot chose her.', 52, 1106, 22)
    for i, (m, n) in enumerate(chips): note(n, 815 + i*82 + 31, 1100, 17, 'ms')
    os.makedirs(OUT, exist_ok=True); sh.convert('RGB').save(OUT + '/skip_b.png')
def figure():
    """The figure alone, exactly 900 px tall, on transparent ground."""
    im = picture(hero, 880, 1060, 1.04, 30, 30); b = im.getbbox(); k = 1.04*900/(b[3]-b[1]); im = picture(hero, 880, 1060, k, 30, 30); im = im.crop(im.getbbox()); im = im.resize((round(im.width*900/im.height), 900), Image.LANCZOS) if im.height != 900 else im
    im.save(OUT + '/skip_b_figure.png'); print('figure', im.size)

# ------------------------------------------------------------------ looking at pieces
def canvas(w, h, scale, ox, oy, ss=3, lw=None): return Canvas(w, h, scale, ox, oy, ss, lw, MATS)
def on_paper(im, bg='#cfe7ea'): p = Image.new('RGBA', im.size, hexc(bg)); p.alpha_composite(im); return p.convert('RGB')
def test(what):
    os.makedirs(WORK, exist_ok=True); sv = lambda im, n: on_paper(im).save(f'{WORK}/skip_b_{n}.png')
    if what in ('head', 'grin'):
        c = canvas(720, 720, 1, 0, 0, 3, lw=2.2); T = M.at(140, 190, -6, 1.75)
        c.part('210,560! 215,480 330,480 350,560 360,700! 180,700!', 'skin', flat=True); head_back(c, T); head(c, T, 'smirk' if what == 'head' else 'grin'); hair_front(c, T); sv(c.rgba(), what)
    if what == 'boot':
        a, c = canvas(820, 900, 1, 0, 0, 3, lw=2.0), canvas(820, 900, 1, 0, 0, 3, lw=2.0); T = M.at(440, 590, -12, 1.4); Ts = M.at(440, 590, -26, 1.4); idle_fire(a, T); aura_low(a, Ts, T)
        shaft(c, Ts); foot(c, T); c.rimlight(2); im = a.rgba(w=0); im.alpha_composite(c.rgba()); sv(im, what)
    if what == 'hands':
        c = canvas(1200, 420, 1, 0, 0, 3, lw=2.0); thumb_belt(c, M.at(60, 160, 20, 1.5)); hand_belt(c, M.at(60, 160, 20, 1.5)); hand_toss(c, M.at(400, 240, -10, 1.5)); key(c, M.at(620, 70, -24, 1.3)); fist(c, M.at(740, 200, 0, 1.5)); hand_open(c, M.at(980, 220, -10, 1.5)); sv(c.rgba(), what)
    if what in FIG:
        c, a = FIG[what](); im = a.rgba(w=0); im.alpha_composite(c.rgba()); sv(im, what); b = c.rgba(black=INK); on_paper(b).resize((b.width//3, b.height//3), 1).save(f'{WORK}/skip_b_{what}_black.png')
    if what.startswith('crop'):
        k = 2.2; w = what.split('_')[1]; n, x, y, ww, hh = dict(face=('face', 250, 0, 220, 280), hand=('hand', 150, 360, 260, 260), key=('key', 440, 90, 290, 310), feet=('feet', 200, 640, 460, 290), waist=('waist', 230, 190, 260, 340), leg=('leg', 80, 440, 360, 300))[w]
        cs = [canvas(int(ww*k), int(hh*k), k, -x*k, -y*k, 2) for i in (0, 1)]; hero(cs); im = cs[1].rgba(w=0); im.alpha_composite(cs[0].rgba()); sv(im, what)
if __name__ == '__main__':
    if len(sys.argv) == 1: make(); figure()
    for w in sys.argv[2:]: test(w)

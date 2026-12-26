"""SKIP, "the star thief", final concept. Direction C of the third round with fair skin and a blonde wolf cut. Everything is drawn by our own code: numpy, scipy, PIL.
python3 art/concepts/v3/skip.py                          -> out/concepts/v3/skip.png, skip_figure.png, skip_faces.png (about 30 s)
python3 art/concepts/v3/skip.py sheet|figure|faces|cast  -> only that one (cast = line-up with the others, through options_sheet.py)
python3 art/concepts/v3/skip.py sets                     -> the hero in all four suits, out/concepts/v3/work_skip/sets.png
python3 art/concepts/v3/skip.py test study1 hero kick run gobig faces cropface cropkey cropbelt croparm cropboot ...   -> pieces to look at, same folder
Order: ink-and-tone engine (from skip_b.py and skip_c_draw.py), colours, face, hair (three studies, then THE CUT), boot, body, hands, poses, sheet.
Units: figure units, sole at y 921, top of the hair about y -10. Head, hands and boot have their own larger local units. The words for the sculptor: skip_LOOK.md."""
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
        s.glass = []; s.close = 0; s.edge = 'ink'; s.T = ID; s.G = None          # G = bend of the whole figure (points -> points), for the lean of the body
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
        if x1 - x0 < 3 or y1 - y0 < 3: return np.zeros((s.H, s.W), bool)
        m = s._mask(xy, box); sl = (slice(y0, y1), slice(x0, x1))
        poly = lambda q, closed=True: s._mask(s._px(q, closed, T), box)
        if s.close: n_ = max(1, int(s.close*s.sc)); m = ndi.binary_closing(np.pad(m, n_), iterations=n_)[n_:-n_, n_:-n_]
        if s.G is not None: m = ndi.binary_fill_holes(m)          # a sharp bend can fold the edge over itself
        for q in hole: m &= ~poly(q)
        if clip is not None: m &= clip[sl]
        if not m.any(): return np.zeros((s.H, s.W), bool)          # nothing of it in the frame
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
            s.mat[sl][o] = s.names.index(s.edge); s.tone[sl][o] = 1; s.cov[sl] |= o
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

# ================================================================== SKIP
from PIL import ImageFont
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../..')); OUT = ROOT + '/out/concepts/v3'; WORK = OUT + '/work_skip'
# material: highlight, lit, shade, deep, (back light)
MATS = {
 'ink': ['#1b1026']*4,
 'skin': ['#fff3e6', '#f8d2b6', '#d99a92', '#a5667a', '#efd3dc'],
 'lip': ['#f3b3a2', '#d8877c', '#b05e66', '#7c3a50'],
 'freck': ['#dd9f80']*4,
 'brow': ['#c08a48', '#99632f', '#744527', '#4f2c26'],
 'hair': ['#fffbe2', '#f9e09a', '#cf9750', '#8d5638', '#f3e6c4'],
 'coat': ['#ffd672', '#f0a51e', '#b96a1a', '#77401f', '#ffe0a0'],
 'cream': ['#ffffff', '#f6ecdc', '#c6b3c2', '#8f7da0', '#e6f4fb'],
 'line': ['#4c578f', '#262c58', '#1a1c42', '#13132f', '#5f7fc0'],
 'trou': ['#9a93b8', '#575072', '#3a3356', '#251d3c', '#86a0d2'],
 'dark': ['#8579a6', '#43395c', '#2d2444', '#1e1633', '#7f8fc0'],
 'graph': ['#b3b4d2', '#524f70', '#34304e', '#201b36', '#8fb0d6'],
 'pearl': ['#ffffff', '#f1eef4', '#b3b1d3', '#7371a3', '#d9f4ff'],
 'steel': ['#ffffff', '#c3c8de', '#8286aa', '#4c4a70', '#cfeaf7'],
 'red': ['#ff9f7c', '#e83b2d', '#a5162f', '#6d0e2f', '#ff9fa0'],
 'amber': ['#fff2c0', '#ffb02a', '#dc7a1a', '#94461a'],
 'eye': ['#ffffff', '#fdf6f0', '#cdbccb', '#8a7485'],
 'iris': ['#dff0d0', '#86ab8c', '#4c7466', '#223f40'],
 'fire': ['#ffffff', '#b4e2ff', '#1c8dff', '#1463c9'],
 'glow': ['#ffffff', '#59c1ff', '#1c8dff', '#1463c9'],
 'line_s': ['#8c4650']*4, 'line_h': ['#9a5f30']*4, 'line_d': ['#54291f']*4, 'line_y': ['#8a4318']*4, 'line_c': ['#7d6a8c']*4, 'line_t': ['#1f1735']*4, 'line_p': ['#66639a']*4, 'map': ['#6b7fc4']*4,
}
C = dict(t1=.47, t2=-.02, th=2)          # how the light cuts cloth: no automatic highlight, those are drawn by hand
HK_ = dict(t1=.46, t2=0, th=2)
ang = lambda p, q: math.degrees(math.atan2(q[1]-p[1], q[0]-p[0]))
ss = lambda t: np.clip(t, 0, 1)**2*(3 - 2*np.clip(t, 0, 1))
def disc(x, y, a, b=None, n=20, rot=0): b = b or a; k, s_ = math.cos(math.radians(rot)), math.sin(math.radians(rot)); return [(x + a*math.cos(t*2*math.pi/n)*k - b*math.sin(t*2*math.pi/n)*s_, y + a*math.cos(t*2*math.pi/n)*s_ + b*math.sin(t*2*math.pi/n)*k, None, False) for t in range(n)]
def canvas(w, h, scale, ox, oy, ss=3, lw=None, rot=0):
    c = Canvas(w, h, scale, ox, oy, ss, lw, MATS)
    if rot: c.base = M.at(ox*ss, oy*ss, rot, scale*ss)
    return c
def on_paper(im, bg='#cfe7ea'): p = Image.new('RGBA', im.size, hexc(bg)); p.alpha_composite(im); return p.convert('RGB')

# ------------------------------------------------------------------ face. Local: skull top y 0, chin y 271, three-quarter view to the right. World scale .5
FACE_ = '44,100 44,150 50,184 63,213! 86,237 114,259 139,269! 155,270 169,259 178,239 187,213 197,187 203,166 198,146 203,124 202,94 190,58 160,28 110,18 64,46'
def face(c, T, mood='sly'):
    f = c.part(FACE_, 'skin', flat=True, w=2.6, T=T, cast=(3, 10)); S = lambda p, t=2: c.shade(p, t, clip=f, T=T)
    # planes: under the jaw line, hollow of the near cheek, far side of the face
    S('48,196! 64,212 88,235 114,254 138,263 158,265! 150,284! 90,270! 40,220!')
    S('56,184! 74,192 90,206 100,222! 82,212 64,202!')
    S('208,150! 199,170 192,190 188,212 181,236 172,254 164,264 170,280! 216,240!')
    S('157,128 164,136 161,152 153,148'); S('78,134! 96,122 118,120 138,134 142,146! 128,136 110,131 94,134 82,146!')
    EYES[mood](c, T, f, S)
    # nose: narrow bridge, one plane on the far side, a small wedge below
    S('164,150 170,166 181,178 186.5,185 180,192 172,189 175,181 168,170 161,158'); S('150,196! 158,200.5 170,200 183,192! 178,201 164,205 154,202!')
    c.ink('178,166,.3 184,176,.8 188,184.5,1.1 185,191,1 179,194,.4', 1.6, T=T); c.ink('154,187,.4 149.5,193,1.0 152,199,1.0 159,200,.5', 1.6, mat='line_s', T=T); c.fill('172,171! 179,179 178,184 171,179!', 'skin', 0, T=T)
    # freckles: over the bridge and on the near cheek
    for x, y, r in ((92, 176, 1.9), (101, 182, 1.5), (110, 176, 2.0), (119, 184, 1.7), (128, 177, 1.6), (106, 190, 1.4), (137, 184, 1.4), (158, 168, 1.5), (165, 176, 1.4), (194, 176, 1.3)): c.fill(disc(x, y, r, r*.8, 8), 'freck', clip=f, T=T)
    c.fill('74,164! 84,170 97,172 88,176 78,173!', 'skin', 0, clip=f, T=T); c.fill('142,250! 152,253 160,250 155,258 146,257!', 'skin', 0, clip=f, T=T)
    MOUTH[mood](c, T, f, S); return f
def eye(c, T, f, shape, iris, lid, up, crease, low, look=(0, 0)):
    ix, iy, rx, ry = iris; g = c.part(shape, 'eye', flat=True, w=0, T=T)
    c.shade([(-50, -50, None, True), (300, -50, None, True), (300, iy-ry*.42, None, True), (-50, iy-ry*.42+2, None, True)], 2, clip=g, T=T)
    c.fill(disc(ix, iy, rx+1.7, ry+1.7), 'ink', clip=g, T=T); d = c._mask_full(disc(ix, iy, rx, ry), T) & g; c.fill(disc(ix, iy, rx, ry), 'iris', 1, clip=g, T=T)
    c.fill([(ix-rx, iy-ry, None, True), (ix+rx, iy-ry, None, True), (ix+rx, iy, None, False), (ix, iy-2, None, False), (ix-rx, iy, None, False)], 'iris', 2, clip=d, T=T)
    c.fill(disc(ix+look[0], iy+look[1], rx*.42, ry*.42), 'ink', clip=g, T=T); c.fill(disc(ix-rx*.42, iy-ry*.22, rx*.26, ry*.22), 'eye', 0, clip=g, T=T); c.fill(disc(ix+rx*.34, iy+ry*.52, rx*.26, ry*.15), 'iris', 0, clip=d, T=T)
    if lid: c.fill(lid, 'skin', 2, clip=f, T=T)
    c.ink(up, 3.0, taper=None, T=T)
    if crease: c.ink(crease, 1.6, mat='line_s', T=T)
    if low: c.ink(low, 1.4, mat='line_s', T=T)
def eyes_sly(c, T, f, S):
    """Heavy lids, the lower lid of the near eye pushed up; the near brow climbs, the far one stays down. She looks at you from the corner."""
    eye(c, T, f, '85,150! 97,141 114,138 129,143 141,155! 128,160.5 110,161 95,156.5', (117.5, 149, 13.5, 15.5), '78,142! 96,131 114,128 131,134 143,153! 129,147 113,143.5 97,145.5 84,151!',
        '143,157,.5 131,147,1.3 115,142.5,2.1 98,144.5,2.2 84,151,1.8 69,144.5,.3', '139,138,.4 118,127,1 96,129,1 80,139,.4', '91,157.5,.5 109,163.5,1.4 130,160.5,.6')
    eye(c, T, f, '161,154! 167,146 178,142 189,143.5 196,149! 189,157 178,160.5 167,158.5', (179, 149.5, 10, 14.5), '159,150! 167,138 178,133 190,136 198,146! 189,147.5 178,146 167,149.5!',
        '160,156,.6 167,148.5,1.3 178,145,1.9 189,146,1.7 200,143.5,.4', '166,138,.6 179,131,1 192,135,.6', '169,160 178,162.5 188,158')
    c.fill('143,124! 138,107 120,91 98,85! 76,90 62,106! 80,98 98,95! 118,100 132,116!', 'brow', 2, T=T); c.fill('134,111! 119,95 98,88! 82,92! 98,91.5 117,97!', 'brow', 1, T=T)
    c.fill('155,133! 159,123 176,121 195,125 206,135! 193,131.5 178,130 164,137!', 'brow', 2, T=T); c.ink('150,116 151,123 149,128', 1.3, mat='line_s', T=T)
def mouth_sly(c, T, f, S):
    """Closed lips. The near corner kicks up and shows a sliver of tooth, the far one does nothing."""
    c.fill('128,211.5! 139,215.5 149,217.5 157,215.5! 163,217.5 169,216.5! 174,220 178,225! 169,226 157,226 145,223.5 135,219!', 'lip', 2, T=T)
    c.fill('139,221.5! 151,226 167,226.5 177,225.5! 173,231.5 163,236 151,234!', 'lip', 1, T=T); c.fill('153,230! 160,230.5 167,229.5 161,233!', 'lip', 0, T=T)
    c.fill('127.5,210.5! 137,214.5 147,218.5 150,222! 141,220.5 133,216.5!', 'eye', 1, T=T)
    c.ink('123.5,200.5,.8 126.5,208.5,1.7 136,216.5,1.1 147,221.5,.9 157,223.5,1.2 168,224.3,1 175,225.2,1.1 180,227.5,.5', 1.9, taper=None, T=T); c.ink('128,212,.6 135,218,.7 144,222,.5', 1.2, taper=None, T=T)
    c.ink('119,190,.5 113,199,1.1 116,211,.5', 1.6, mat='line_s', T=T); S('152,241! 162,243.5 171,238 162,247!')
def eyes_attack(c, T, f, S):
    """Both brows down, eyes on the target."""
    S('70,120! 100,122 130,134 146,152! 156,152! 170,136 200,126! 206,140! 180,146 160,158 146,160 120,146 90,140 72,146!')
    eye(c, T, f, '84,147! 98,140 114,139 130,146 142,157! 129,164 111,165.5 95,159', (119, 151, 12, 13.5), '76,140! 98,132 118,134 134,142 144,156! 130,149 114,143 98,144 83,148!', '144,159,.6 131,149.5,1.6 115,143.5,2.3 98,143.5,2.3 83,148,1.8 68,142,.3', None, '94,162,.5 111,168,1.2 130,164,.5')
    eye(c, T, f, '160,157! 168,148 179,143 190,142 197,146! 190,156 179,161.5 167,161', (180.5, 150, 9, 12.5), '158,154! 168,142 184,135 200,138! 198,144 190,145 179,146.5 168,152!', '159,159,.6 167.5,151,1.5 179,146.5,2.0 190,145,1.8 201,140,.4', None, '169,163.5 179,164.5 188,160')
    c.fill('146,141! 134,124 112,109 86,102 66,106! 84,111 106,118 126,131 142,146!', 'brow', 2, T=T); c.fill('134,128! 114,113 88,105 76,106! 90,109 112,118!', 'brow', 1, T=T); c.fill('155,143! 164,128 182,119 200,117 208,122! 192,126 174,134 160,147!', 'brow', 2, T=T)
    for q in ('148,126 151,134 148,142', '154,124 156,132 154,140'): c.ink(q, 1.4, mat='line_s', T=T)
def mouth_attack(c, T, f, S):
    """Teeth on edge, the near corner still higher."""
    m = '117,204! 136,209 154,211 164,210 176,212 186,219! 183,234 170,243 153,243 135,234 122,219'; c.fill('112,200! 134,205 152,207 158,205! 164,207.5 170,206! 182,211 190,219! 187,238 172,248.5 152,248 132,238 118,221', 'lip', 2, T=T); c.fill('132,238! 152,246 172,245 186,232! 180,246 166,252 148,249!', 'lip', 1, T=T)
    c.fill(m, 'ink', 1, T=T); g = c._mask_full(P(m), T); c.fill('112,200! 190,210! 190,221! 176,221.5 156,221 138,217 118,211!', 'eye', 0, clip=g, T=T); c.fill('126,226! 142,235 158,237.5 174,235 188,226! 186,250! 120,250!', 'eye', 1, clip=g, T=T); c.fill('134,231! 152,232 170,231! 160,226 146,225!', 'lip', 2, clip=g, T=T)
    for x in (134, 146, 158, 169, 178): c.ink(f'{x},205 {x+.5},222', .9, mat='line_c', T=T, clip=g, taper=None)
    c.ink([*P(m), P(m)[0]], 1.9, taper=None, T=T); c.ink('110,186,.5 103,199,1.2 108,217,.5', 1.8, mat='line_s', T=T); S('146,254! 160,257 174,251 162,262!')
def eyes_hit(c, T, f, S):
    """The near eye squeezed shut, the far one loses the target."""
    S('76,130! 100,122 130,132 144,152! 130,170 100,170 80,160!')
    c.ink('80,158,.4 96,151,1.6 114,151,2.2 130,154,2.0 143,161,.6', 3.0, taper=None, T=T); c.ink('84,142,.4 100,140,1.2 122,146,1.2 142,158,.5', 1.9, taper=None, T=T); c.ink('90,163 108,161 126,163', 1.4, mat='line_s', T=T); c.ink('82,166 74,170', 1.6, T=T); c.ink('90,169 84,175', 1.5, T=T)
    eye(c, T, f, '160,152! 167,140 178,135 190,138 197,147! 190,158 178,163 167,160', (180, 147, 6.5, 8.5), None, '159,154,.6 167,140.5,1.4 178,135.5,1.9 190,138.5,1.7 199,147,.4', '166,131,.6 179,126,1 192,130,.6', '168,164 178,166 188,162')
    c.fill('144,138! 134,122 114,112 90,110 70,120! 88,120 110,123 128,132 140,144!', 'brow', 2, T=T); c.fill('156,126! 166,113 180,108 196,111 206,121! 192,118 178,117 166,121 159,131!', 'brow', 2, T=T); c.ink('149,126 153,135 149,144', 1.5, mat='line_s', T=T)
def mouth_hit(c, T, f, S):
    m = '128,214! 142,208 158,207 172,211 181,222! 178,240 164,249 146,244 134,231'; c.fill('123,213! 140,203 158,202 176,207 186,222! 182,246 164,255 143,249 129,233', 'lip', 2, T=T); c.fill(m, 'ink', 1, T=T); g = c._mask_full(P(m), T)
    c.fill('120,200! 190,200! 190,220! 170,217 150,215 126,221!', 'eye', 0, clip=g, T=T); c.fill('138,240! 152,231 168,232 178,240! 170,256! 140,256!', 'lip', 1, clip=g, T=T); c.ink([*P(m), P(m)[0]], 1.9, taper=None, T=T); c.ink('122,196 114,207 118,222', 1.7, mat='line_s', T=T)
EYES = dict(sly=eyes_sly, attack=eyes_attack, hit=eyes_hit); MOUTH = dict(sly=mouth_sly, attack=mouth_attack, hit=mouth_hit)
def neck(c, T=None):
    c.part('72,190! 78,250 70,330! 120,350 160,330! 154,280 152,230!', 'skin', r=14, t1=.42, T=T, sh=['40,180! 190,180! 190,262! 168,300 140,312 110,290 76,250 60,214!'], w=2.6)

# ------------------------------------------------------------------ hair: a wolf cut, built from clumps with torn ends. A clump = one shape with several tips
HA = dict(w=2.3, soft=2.4, t1=.50, t2=.02, th=2)
def clump(c, T, d, r=15, cast=None, sh=(), dk=(), hi=(), st=(), w=2.3, stw=1.6):
    """d = outline; sh, dk, hi = shade, root, light by hand; st = drawn strands."""
    c.edge = 'line_d'; f = c.part(d, 'hair', r=r, T=T, cast=cast, sh=sh, dk=dk, **{**HA, 'w': w}); c.edge = 'ink'
    for q in hi: c.fill(q, 'hair', 0, clip=f, T=T)
    for q in st: c.ink(q, stw, mat='line_h', T=T, clip=f, taper=(.2, 0), cover=False)
    return f
def lock(c, T, d, r=9, cast=None, tone=None, w=2.0, hi=.2):
    """One separate lock: spine with widths, thin at the end. hi = width of its light streak."""
    q = curve(d, n=12); c.edge = 'line_d'; f = c.part(stroke(q), 'hair', r=r, T=T, cast=cast, **{**HA, 'w': w}); c.edge = 'ink'; n = len(q)
    if tone: c.shade(stroke(q), tone, T=T, clip=f)
    elif hi: h = q[int(n*.15):int(n*.62)].copy(); d_ = np.gradient(h[:, :2], axis=0); l = np.hypot(*d_.T)+1e-9; o = h[:, 2]*.2; h[:, 0] -= d_[:, 1]/l*o*np.sign(-d_[:, 1]+1e-6)*-1*-1; h[:, 2] *= hi*np.sin(np.linspace(.1, math.pi, len(h))); c.fill(stroke(h), 'hair', 0, clip=f, T=T)
    return f
# study 1: heavy curtain, calm air, ends fall on both sides of the collar
def back1(c, T):
    clump(c, T, '40,20! -30,90 -36,170 -20,240! 20,300 60,290! 90,200! 210,190! 226,120 214,40!', sh=['-60,0! 260,0! 260,320! -60,320!'], dk=['40,150! 240,130! 240,320! 40,320!'])
    lock(c, T, '206,120,34 214,180,32 222,240,22 240,286,0'); lock(c, T, '190,170,26 200,230,22 206,280,12 200,316,0')
def tails1(c, T):
    lock(c, T, '-6,170,46 -20,236,40 -34,290,22 -64,330,0', r=14); lock(c, T, '20,180,44 10,250,36 -2,306,20 -22,348,0', r=14); lock(c, T, '46,190,34 44,254,28 40,306,14 28,344,0', r=12)
def front1(c, T):
    clump(c, T, '70,20! 6,40 -34,84 -46,140 -70,190! -36,180! -38,204 -46,226! -8,200! -6,218 0,238! 24,202! 34,214 44,230! 58,190 54,140 62,90 90,50!', r=22, cast=(3, 8), dk=['60,40! 40,90 44,140 34,190! 64,220! 80,60!'], hi=['-22,96! -4,74 14,66! 0,86 -10,110 -20,140!', '14,92! 24,80! 18,120 10,150!'], st=['50,50 0,90 -24,150 -40,190', '60,60 24,110 6,160 -8,204', '64,80 44,130 32,180 28,206'])
    clump(c, T, '152,0! 150,-34 124,-58 80,-64 30,-50 -16,-16 -44,32 -56,72 -86,96! -54,102! -58,128 -72,150! -34,134! -26,150 -22,170! 2,128! 14,140 22,152! 34,104 66,64 110,34!', r=30, cast=(2, 8), dk=['152,4! 130,-14 104,-6 84,14! 108,4 124,10!'], hi=['-28,34! -8,2 26,-24 60,-36! 34,-10 8,22 -8,56! -14,34!', '4,48! 26,12 60,-10 88,-16! 62,6 38,34 22,66! 18,44!'], st=['140,-20 90,-40 30,-20 -20,40 -48,90', '144,-8 90,-16 36,16 -4,70 -28,120', '146,0 100,6 54,44 20,96 6,126'])
    clump(c, T, '150,0! 158,-34 184,-46 210,-34 230,-4 242,40 246,74 268,92! 242,96! 242,118 250,140! 226,122! 222,140 212,156! 212,116 202,76 180,40!', r=22, cast=(-1, 8), dk=['150,2! 168,-12 184,0! 170,0!'], hi=['180,-30! 200,-20 216,4! 200,-4 188,-14!'], st=['156,-18 190,-20 216,20 230,84', '156,-6 184,4 206,44 218,110'])
    clump(c, T, '152,-6! 122,-12 90,8 66,44 54,90 48,134 26,180! 58,166 68,148! 66,178 52,208! 82,176 90,132 102,92! 112,66 134,34!', r=15, cast=(4, 8), dk=['152,-4! 128,4 108,24! 122,20 134,30!'], hi=['88,26! 74,56 66,92! 76,86 82,58 98,32!'], st=['146,0 104,28 78,84 66,140', '140,14 108,54 90,104 78,164'])
    clump(c, T, '150,-6! 172,-6 192,22 206,62 214,104 232,144! 210,132! 212,154 206,176! 197,142 193,106 178,68 160,36!', r=12, cast=(-2, 7), dk=['150,-4! 168,6 176,26! 164,20!'], hi=['182,18! 196,44 204,72! 192,56!'], st=['154,0 184,40 200,90 206,136'])
# study 2: she faces the wind. Short torn crown, the thin ends in the neck fly back
def back2(c, T):
    clump(c, T, '40,20! -30,90 -30,170 -10,230! 40,280 90,260! 90,200! 210,190! 226,120 214,40!', sh=['-60,0! 260,0! 260,320! -60,320!'], dk=['40,150! 240,130! 240,320! 40,320!'])
    lock(c, T, '200,120,30 206,180,30 196,240,24 180,290,12 156,320,0')
def tails2(c, T):
    lock(c, T, '10,190,40 -20,240,40 -70,280,30 -124,290,16 -168,274,0', r=14); lock(c, T, '24,200,44 6,256,40 -36,308,28 -84,330,14 -124,328,0', r=14); lock(c, T, '46,200,38 38,260,32 14,312,20 -20,346,0', r=12); lock(c, T, '-10,170,26 -44,210,26 -90,236,16 -132,232,0', r=10)
def front2(c, T):
    clump(c, T, '70,20! 0,40 -36,80 -52,130 -92,164! -56,168! -72,196 -104,212! -46,212! -34,226 -30,246! 6,208! 20,222 30,240! 54,196 52,140 62,90 90,50!', r=22, cast=(3, 8), dk=['60,40! 40,90 44,140 34,200! 64,220! 80,60!'], hi=['-28,100! -10,74 8,62! -4,90 -14,116 -34,142!', '10,96! 22,80! 16,124 2,156!'], st=['50,50 0,90 -30,150 -80,204', '60,60 22,110 2,166 -20,214', '64,80 42,130 30,180 22,212'])
    clump(c, T, '152,0! 156,-30 138,-56 104,-78! 104,-62 66,-78 24,-84! 34,-64 -4,-60 -46,-48! -22,-34 -48,2 -90,24! -58,34 -68,70 -100,100! -56,92! -58,122 -72,148! -30,118! -18,134 -14,154! 6,118! 18,130 24,142! 36,100 66,64 110,34!', r=26, cast=(2, 8), dk=['152,4! 130,-14 104,-6 84,14! 108,4 124,10!'], hi=['-34,34! -12,0 24,-28 58,-40! 32,-12 4,20 -14,54! -18,34!', '4,48! 26,12 60,-10 90,-18! 62,6 38,34 20,66! 18,44!', '86,-50! 112,-46 130,-30! 110,-34!'], st=['142,-20 90,-46 30,-24 -20,34 -50,80', '144,-8 90,-16 36,16 -4,70 -28,112', '146,0 100,6 54,44 20,96 6,118', '136,-34 100,-56 60,-62'])
    clump(c, T, '150,0! 156,-34 176,-54 206,-60! 200,-46 222,-30 236,0 244,32 264,46! 246,54 250,84 266,104! 240,104! 238,124 230,142! 222,120! 216,134 210,146! 210,110 200,72 178,38!', r=22, cast=(-1, 8), dk=['150,2! 168,-12 184,0! 170,0!'], hi=['178,-32! 200,-24 216,2! 200,-6 188,-16!'], st=['156,-18 190,-24 216,16 232,74', '156,-6 184,4 206,44 220,104'])
    clump(c, T, '152,-6! 122,-14 88,4 62,40 52,86 44,130 14,170! 50,160 64,144! 60,174 40,202! 78,172 88,130 98,94! 108,66 134,34!', r=15, cast=(4, 8), dk=['152,-4! 128,4 108,24! 122,20 134,30!'], hi=['84,26! 70,56 62,92! 72,86 80,58 96,32!'], st=['146,0 102,28 76,84 62,136', '140,14 106,54 88,104 74,160'])
    clump(c, T, '150,-6! 172,-6 192,22 204,60 208,100 220,140! 204,130! 204,150 196,166! 194,136 190,104 176,66 160,36!', r=12, cast=(-2, 7), dk=['150,-4! 168,6 176,26! 164,20!'], hi=['182,18! 194,44 200,72! 190,56!'], st=['154,0 184,40 196,90 200,132'])
    lock(c, T, '148,4,9 128,28,11 122,58,8 126,84,0', r=5, w=1.8); lock(c, T, '156,6,8 164,34,9 172,58,6 172,80,0', r=5, w=1.8)
# study 3: rough shag, off-centre fringe that hangs into the far brow, ends flick out on both sides
def back3(c, T):
    clump(c, T, '40,20! -30,90 -36,170 -20,240! 20,300 60,290! 90,200! 210,190! 226,120 214,40!', sh=['-60,0! 260,0! 260,320! -60,320!'], dk=['40,150! 240,130! 240,320! 40,320!'])
    lock(c, T, '206,130,36 210,190,34 226,240,26 262,272,12 288,272,0'); lock(c, T, '190,170,30 200,236,26 220,284,14 246,304,0')
def tails3(c, T):
    lock(c, T, '-10,160,44 -24,220,42 -60,262,28 -106,270,12 -132,256,0', r=14); lock(c, T, '14,180,46 0,250,40 -30,304,24 -76,324,0', r=14); lock(c, T, '44,190,40 44,258,34 34,312,18 10,350,0', r=12)
def front3(c, T):
    clump(c, T, '70,20! 0,36 -44,76 -56,126 -104,150! -66,164! -70,186 -96,206! -44,202! -36,220 -40,242! 0,212! 14,228 14,250! 44,206 54,140 62,90 90,50!', r=22, cast=(3, 8), dk=['60,40! 40,90 44,140 30,206! 64,220! 80,60!'], hi=['-30,98! -10,72 10,60! -4,88 -16,112 -40,138!', '10,96! 22,80! 16,124 2,156!'], st=['50,50 0,86 -34,140 -84,196', '60,60 20,110 0,166 -30,218', '64,80 40,130 26,180 12,226'])
    clump(c, T, '176,0! 176,-40 150,-70 100,-84 40,-74 -14,-44 -54,-2 -70,44 -112,54! -74,74! -76,102 -98,126! -52,114! -46,138 -52,162! -14,124! 0,140 4,160! 26,112 60,70 110,34!', r=30, cast=(2, 8), dk=['176,4! 150,-14 120,-8 96,12! 124,4 146,10!'], hi=['-40,34! -18,-6 20,-36 58,-50! 30,-18 0,18 -20,54! -24,34!', '-4,54! 22,12 60,-14 100,-24! 66,6 38,36 14,74! 12,52!'], st=['164,-26 100,-52 30,-34 -30,30 -60,76', '168,-10 100,-22 34,14 -10,70 -40,116', '170,2 110,4 54,44 14,96 -4,130'])
    clump(c, T, '172,0! 176,-34 196,-46 222,-30 240,6 248,44 276,58! 252,70! 254,98 270,118! 240,112! 236,132 224,150! 218,114 208,76 190,40!', r=22, cast=(-1, 8), dk=['172,2! 186,-10 198,4! 188,2!'], hi=['198,-26! 214,-14 226,10! 212,0!'], st=['178,-16 206,-14 228,30 238,88', '178,-4 200,8 216,52 226,112'])
    clump(c, T, '176,-4! 132,-20 88,0 60,40 50,88 40,134 6,166! 46,162 62,142! 58,176 34,206! 76,174 88,130 100,92! 112,96 118,104! 124,74 150,40!', r=15, cast=(4, 8), dk=['176,-2! 144,2 116,20! 134,18 152,30!'], hi=['84,24! 68,56 60,92! 70,86 80,56 98,30!', '118,30! 106,54 102,76! 112,64 128,38!'], st=['168,0 102,24 74,84 58,136', '160,12 110,50 88,104 74,160'])
    clump(c, T, '174,-4! 156,20 144,54 146,92! 156,78 160,68! 160,96 170,118! 178,92 184,76! 194,110 214,150! 214,120 212,80 198,30!', r=12, cast=(-1, 7), dk=['174,-2! 164,14 162,34! 176,22!'], hi=['162,30! 154,54! 164,50 174,28!', '190,34! 200,66! 194,62!'], st=['174,6 164,40 164,72', '180,6 192,50 202,110'])
STUDY = {1: (back1, tails1, front1), 2: (back2, tails2, front2), 3: (back3, tails3, front3)}

# THE CUT. Three tiers: short torn crown, layers that frame cheek and jaw, long thin ends in the neck. Curtain fringe from a parting with dark roots
def hair_back(c, T, wind=0):
    """What lies behind face and neck, and the far ends over the far collar."""
    clump(c, T, '40,20! -20,90 -26,160 -4,214! 30,262 64,280! 92,230! 176,236 206,190! 222,120 214,40!', sh=['-60,0! 260,0! 260,320! -60,320!'], dk=['30,170! 240,120! 240,320! 30,320!'])
    lock(c, T @ M.at(200, 170, wind*.5) @ M.at(-200, -170), '204,118,30 212,180,38 232,230,30 268,256,16 312,250,0', r=11); lock(c, T @ M.at(190, 170, wind*.5) @ M.at(-190, -170), '190,160,28 198,226,28 216,278,17 254,312,0', r=10)
TAILS = ('4,170,34 -14,222,38 -60,256,31 -116,258,17 -168,226,0', '16,186,40 -2,248,42 -50,296,31 -108,310,15 -156,292,0', '36,196,40 26,260,36 -10,318,22 -64,350,0', '50,168,24 58,214,28 54,266,24 44,310,14 24,344,0')
def hair_tails(c, T, wind=0):
    """The four long ends of the neck, near side. They lie on the collar and the wind gets under them."""
    for i, p in enumerate(TAILS): lock(c, T @ M.at(30, 170, wind*(1.0 - .12*i)) @ M.at(-30, -170), p, r=12, hi=.24)
def hair_front(c, T, wind=0):
    # tier 2: cheek and jaw
    clump(c, T, '70,20! 10,40 -20,84 -26,130 -26,160 -38,188 -60,210! -32,208 -16,200! -16,220 -28,248! 2,214! 14,226 16,246! 44,206 54,150 62,94 90,50!', r=20, cast=(3, 8), dk=['66,60! 44,110 38,150 40,184! 30,176! 30,206! 22,196! 14,218! 44,210! 58,160! 90,70!'], hi=['-22,116! -10,92 4,80! -4,108 -14,134 -30,166!', '6,116! 16,98! 10,140 -4,172!'], st=['50,60 4,104 -24,152 -60,196', '60,70 24,118 4,170 -20,216', '64,90 42,136 30,184 18,222'])
    # tier 1: the long part of the crown, over the ear
    clump(c, T, '156,0! 160,-34 138,-62 96,-76 44,-68 -4,-42 -42,0 -56,44 -62,84 -90,140! -54,130 -40,112! -34,136 -46,170! -10,124! 4,136 8,154! 30,108 64,66 112,34!', r=28, cast=(2, 8), hi=['-34,40! -12,2 22,-26 56,-38! 30,-10 4,22 -16,58! -20,38!', '0,56! 24,18 58,-6 90,-14! 62,10 38,38 18,74! 16,50!'], st=['148,-22 96,-44 34,-26 -20,30 -56,86', '150,-8 92,-16 34,18 -4,70 -34,120', '152,2 104,8 56,46 18,98 0,130'], sh=['-74,92! -56,96 -40,94! -12,112! 6,122! 40,90! 20,180! -120,180!'])
    clump(c, T, '156,0! 164,-34 186,-46 210,-34 230,-4 240,34 247,72 264,112! 241,106 232,92! 234,120 219,150! 214,108 204,72 182,38!', r=22, cast=(-1, 8), hi=['186,-30! 204,-18 218,6! 202,-4 192,-14!'], st=['162,-16 192,-20 218,20 230,74', '162,-4 188,6 208,46 220,104'])
    # the short torn layer on top of it
    clump(c, T, '156,-4! 161,-38 150,-66 128,-86 96,-97! 103,-84 100,-76! 80,-87 54,-95 20,-96! 33,-86 36,-74! 12,-73 -16,-67 -42,-50! -24,-46 -10,-41! -30,-20 -48,2 -64,34! -42,22 -24,9! -20,18 -30,38! 0,18! 8,28 4,46! 30,18! 42,26 42,42! 62,10! 76,16 80,28! 98,2 126,-6!', r=18, cast=(2, 7), hi=['4,-22! 30,-48 66,-60! 44,-40 26,-16 14,8! 14,-12!', '48,-20! 74,-44 104,-52! 84,-34 68,-10! 62,-2!'], st=['150,-20 112,-54 66,-62 20,-40 -14,10', '152,-12 106,-32 60,-26 22,8 8,34', '152,-6 112,-14 76,2 66,20'],
        dk=['158,2! 158,-30 146,-54! 138,-46! 140,-36! 124,-40! 132,-28! 108,-24! 126,-18! 104,-6! 128,-6!'])
    clump(c, T, '156,-4! 157,-40 168,-66 186,-83 214,-92! 206,-79 205,-70! 222,-70 242,-62 258,-45! 241,-43 230,-37! 243,-20 252,2 255,32! 243,17 230,6! 226,14 232,32! 212,14! 206,24 204,40! 190,16 172,4!', r=16, cast=(-1, 6), hi=['186,-44! 204,-32 214,-14! 200,-22 190,-30!'], st=['162,-20 184,-44 208,-40 226,-14', '162,-10 186,-18 206,-4 214,16'], dk=['154,2! 160,-30 168,-46! 174,-38! 172,-28! 186,-30! 178,-18! 194,-12! 178,-8! 186,6! 168,2!'])
    # curtain fringe: falls to both sides, longest at the cheekbone, ends turn outwards
    clump(c, T, '158,-6! 126,-12 94,8 70,44 58,88 48,128 20,160! 54,154 64,142! 62,170 44,196! 80,168 90,128 100,90! 112,64 138,34!', r=14, cast=(4, 8), dk=['158,-6! 134,-8 116,4! 130,4! 112,18! 128,14! 118,30! 136,22! 134,36!'], hi=['88,30! 74,58 66,92! 76,86 83,60 98,36!'], st=['146,2 106,28 80,84 66,134', '142,12 110,54 92,104 78,158'])
    clump(c, T, '156,-6! 176,-6 194,20 206,58 212,98 228,132! 208,124! 209,146 200,168! 196,134 191,102 178,66 162,36!', r=11, cast=(-2, 7), dk=['156,-6! 170,-4 180,12! 172,10! 182,28! 172,22! 174,42! 164,30!'], hi=['184,24! 196,48 202,76! 191,58!'], st=['160,2 186,40 199,88 204,134'])
    lock(c, T, '150,2,8 134,26,11 129,54,8 134,78,0', r=5, w=1.8, hi=0); lock(c, T, '162,6,7 168,34,8 174,56,5 173,76,0', r=5, w=1.8, hi=0)

# ------------------------------------------------------------------ the left boot, winged. Local: ankle 0,0, sole y 160, toe to the right. World scale .435
# Pearl hull plates over a graphite liner, light in the seams, the star shard in the heel above the rocket, three vanes that open when it burns.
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
    c.part('-88,-246! -92,-268 -86,-288! -20,-300 40,-298 78,-286! 80,-266 74,-248! 20,-262 -40,-260', 'dark', r=12, T=T, w=2.4, cast=(0, 6), t1=.45); c.ink('-82,-264 -10,-280 72,-266', 1.5, mat='coat', tone=1, T=T, taper=None)
    # calf shell
    f = c.part('-40,-56! -78,-92 -98,-160 -102,-236! -92,-262! -60,-252! -30,-262! -18,-200 -14,-130 -18,-74!', 'pearl', r=20, T=T, w=2.6, cast=(3, 5), th=2, t1=.42, t2=-.1, sh=['-40,-56! -78,-92 -98,-160 -102,-236! -88,-240! -82,-170 -62,-110 -30,-76!'], hi=['-58,-240! -44,-244! -34,-180 -34,-130! -42,-134! -46,-190!'])
    c.ink('-94,-206 -60,-196 -20,-204', 1.7, mat='line_p', T=T, clip=f, taper=None); c.ink('-52,-196 -48,-140 -36,-92', 1.5, mat='line_p', T=T, clip=f)
    gl(c, T, '-76,-222 -56,-216 -38,-222', 4, f)
    # shin blade: one long plate with a point under the knee
    f = c.part('22,-24! 4,-90 0,-180 6,-262 22,-318 38,-356! 58,-316 76,-250 80,-170 70,-90 58,-20! 40,-32!', 'pearl', r=18, T=T, w=2.6, cast=(-3, 5), th=2, t1=.42, t2=-.1, sh=['38,-356! 58,-316 76,-250 80,-170 70,-90 58,-20! 46,-30! 56,-110 62,-190 56,-270!'], dk=['80,-190! 82,-130 60,-10! 56,-26! 66,-100!'], hi=['12,-250! 26,-300! 30,-296! 20,-240 18,-170! 11,-172!', '12,-160! 18,-158! 22,-110! 16,-112!'])
    gl(c, T, '37,-322 40,-250 40,-160 38,-84 40,-50', 5, f); c.ink('38,-350 37,-330', 1.6, mat='line_p', T=T, clip=f, taper=None)
    c.part('37,-276! 50,-250! 40,-216! 28,-248!', 'glow', flat=True, T=T, w=1.8, hi=['37,-268! 42,-250! 38,-232! 33,-248!'], sh=['40,-216! 50,-250! 43,-248!']); c.ink('4,-128 24,-118 36,-122', 1.6, mat='line_p', T=T, clip=f, taper=None); c.ink('44,-122 60,-120 74,-130', 1.6, mat='line_p', T=T, clip=f, taper=None)
def shaft_strap(c, T):
    """Ochre strap across the shaft: a strip of the coat's cut-off half, with a red pull tab."""
    f = c.part('-94,-172! -60,-150 0,-140 50,-150 84,-170! 86,-134! 50,-114 0,-104 -58,-112 -88,-132!', 'coat', r=8, w=2.4, T=T, cast=(0, 9), t1=.46, t2=0, th=2); stitch(c, '-88,-164 -56,-144 0,-134 52,-144 82,-163', n=13, clip=f, T=T); stitch(c, '-84,-140 -56,-120 0,-112 50,-122 82,-142', n=13, clip=f, T=T)
    q = T @ M.at(30, -127, -10, 1.7); c.part('-15,-12! 13,-13! 18,0! 13,13! -15,12!', 'graph', r=5, w=1.9, T=q, cast=(1, 3), t1=.5, th=2); c.part('-4,-6! 9,-6! 12,0! 9,6! -4,6!', 'red', r=2, w=1.3, T=q)
def crystal(c, T, x, y, k=1.0, lit=True):
    """The star shard in its window in the heel: small crystal, white centre, three pearl claws."""
    S = T @ M.at(x, y, 8, k); c.part(disc(0, 0, 66, 69), 'graph', r=9, w=2.6, T=S, cast=(3, 5), t1=.5); c.part(disc(0, 0, 56, 59), 'pearl', r=7, w=1.8, T=S, t1=.5); g = c.part(disc(0, 0, 46, 49), 'glow', flat=True, w=1.8, T=S)
    c.fill(disc(0, 0, 60, 62), 'glow', 3, clip=g, T=S); c.fill('-60,14! 60,-22! 60,-6! -60,30!', 'glow', 2, clip=g, T=S)
    if not lit: c.fill(disc(0, 0, 60, 62), 'graph', 3, clip=g, T=S)
    f = c.part('2,-44! 27,-18! 24,19! 0,46! -26,20! -27,-17!', 'glow', flat=True, w=2.0, T=S); F = lambda p, t: c.fill(p, 'glow', t, clip=f, T=S)
    F('2,-44! 27,-18! 24,19! 0,46! 9,18! 11,-16!', 1); F('0,46! -26,20! -11,18! 9,18!', 1); F('24,19! 0,46! 9,18!', 2); F('27,-18! 24,19! 9,18! 11,-16!', 1); F('-27,-17! -26,20! -11,18! -12,-17!', 1); F('2,-44! -27,-17! -12,-17! 11,-16!', 0); F('-17,-18! 16,-17! 14,20! -16,21!', 0); F('2,-44! 16,-17! -17,-18!', 0)
    for l in ('-17,-18 16,-17', '-16,21 14,20', '0,46 14,20', '0,46 -16,21', '-17,-18 -16,21', '16,-17 14,20'): c.ink(l, .9, mat='fire', tone=2, T=S, taper=None)
    for a in (0, 120, 240): c.part('-8,-68! 8,-68! 6,-50! 0,-43! -6,-50!', 'pearl', r=3, w=1.8, T=S @ M.at(0, 0, a+30), t1=.45)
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
    gl(c, T, '62,-14 68,20 50,72', 4, f); crystal(c, T, -28, 4, .92)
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
def stitch(c, line, mat='line_y', n=8, clip=None, T=None, w=1.4, gap=.45):
    """A seam in short stitches."""
    q = curve(line, n=24); L_ = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(q[:, :2], axis=0).T))]); t = np.linspace(0, L_[-1], n+1)
    for i in range(n):
        a, b = t[i], t[i] + (t[1]-t[0])*(1-gap); c.ink([(np.interp(v, L_, q[:, 0]), np.interp(v, L_, q[:, 1]), None, False) for v in (a, (a+b)/2, b)], w, mat=mat, taper=None, clip=clip, T=T)
def idle_fire(c, Tb, k=1.0):
    """The engine runs warm. Every tongue starts in the mouth of the nozzle, the upper ones are bent up by the hot air."""
    T = Tb @ M.at(-165, 72, 6)
    a = ['24,-16,70 -70,-34,72 -140,-92,46 -176,-178,20 -224,-240,0', '24,20,60 -90,44,58 -180,34,36 -250,64,14 -310,58,0', '20,-26,40 -60,-60,50 -128,-140,30 -146,-220,12 -186,-286,0']; core = '30,0,84 -50,-2,100 -130,-10,80 -200,-34,44 -270,-28,18 -330,-60,0'
    K = T @ M.at(0, 0, 0, k); tongues(c, K, a + [core], ((1.22, 3), (1.0, 2))); tongues(c, K, ['24,-16,56 -66,-32,54 -130,-86,32 -160,-150,0', '24,20,48 -84,42,40 -160,34,22 -214,50,0', core], ((.62, 1),)); tongues(c, K, [core], ((.27, 0),))

# ------------------------------------------------------------------ body. Rest pose = the hero picture. Weight on the back leg, thumb in the belt, the key of the ship on the finger
J0 = dict(neck=(416, 226), nS=(346, 246), fS=(498, 226), nH=(386, 448), fH=(466, 462), nK=(400, 648), nA=(380, 826), fK=(545, 642), fA=(622, 826), nE=(258, 352), nW=(342, 446), fE=(590, 332), fW=(654, 226))
HEAD = M.at(*J0['neck'], -9) @ M.at(-J0['neck'][0], -J0['neck'][1]) @ M.at(366, 46, 0, .505)
BK, HK = .435, .56          # scale of the boot and of the hands
def tail_back(c):
    """The long right tail seen from inside: the star chart she steers by."""
    f = c.part('340,430! 420,436! 432,520 424,610 402,690 366,752! 324,734 284,752 250,796! 240,744 262,650 292,560 322,480!', 'line', r=26, soft=3, t1=.40, t2=-.1, th=2, folds=[('356,470,.4 334,600 300,740,1', 14, -8), ('396,470,.4 392,600 372,730,1', 14, -8)])
    K = dict(mat='map', clip=f, taper=None)
    c.ink(disc(352, 640, 74, 34, 26, -24) + [disc(352, 640, 74, 34, 26, -24)[0]], 1.2, **K); c.ink(disc(352, 640, 46, 20, 26, -24) + [disc(352, 640, 46, 20, 26, -24)[0]], 1.0, **K); c.ink('300,600 340,560 420,548', 1.0, **K); c.ink('270,770 330,700 420,676', 1.0, **K)
    for x, y, r in ((352, 640, 5), (300, 668, 3.4), (398, 622, 3), (322, 572, 2.6), (380, 700, 3), (300, 730, 2.6), (408, 560, 2.2), (344, 520, 2.2), (284, 700, 2)): c.fill(disc(x, y, r, n=10), 'map', 0, clip=f)
def tail_side(c):
    """Outside of the long tail: her wrist pushes it back, from the waist it swings away from the leg. The front edge rolls over and shows the lining."""
    c.part('334,416! 356,424! 366,476 360,556 334,650 296,722! 276,730! 306,648 334,556 344,480!', 'line', r=7, w=2.2, cast=(6, 7), t1=.45)
    f = c.part('316,400! 340,420! 352,478 340,560 312,650 274,730! 246,716 220,738 206,774! 184,742 146,734 92,752! 142,700 188,630 226,560 264,490 290,432!', 'coat', r=30, soft=3.2, cast=(6, 7), t1=.50, t2=.10, th=2,
        folds=[('318,430,.3 278,560 206,752,1', 20, -14), ('330,440,.3 320,560 280,706,1', 18, -13), ('306,430,.3 236,560 150,716,.9', 16, -11)])
    c.shade('340,420! 352,478 340,560 312,650 274,730! 262,722! 300,640 324,556 334,480 326,430!', 2, clip=f); stitch(c, '98,744 150,724 188,732 206,760', n=11, clip=f); stitch(c, '210,760 226,728 250,706 274,714', n=9, clip=f)
    c.ink('302,440 246,560 180,662', 1.6, mat='line_y', clip=f, taper=(0, 0)); c.fill('278,470! 283,472! 262,528 236,582 216,614! 232,570 256,520!', 'coat', 0, clip=f); c.fill('210,626! 214,628! 190,668 160,704! 182,666!', 'coat', 0, clip=f); c.fill('302,520! 306,522! 292,578 276,624! 286,570!', 'coat', 0, clip=f); c.ink('334,452 336,480 326,556 300,646 268,716', 1.5, mat='line_y', clip=f, taper=(0, 0))
def bellows(c, clip, rows, mat='line_t'):
    """The flexible joint of a pressure suit: ribs that open on the outside of the knee."""
    for q in rows: c.ink(q, 2.1, mat=mat, clip=clip, taper=None); c.ink([(a[0], a[1]+3.2, None, False) for a in P(q)], 1.5, mat='trou', tone=0, clip=clip, taper=(.2, 0))
def leg_near(c):
    """The standing leg: knee a little bent and turned out, broad thigh, calf that runs down into a narrow shaft."""
    f = c.part('348,418! 336,456 332,504 340,556 356,602 370,636 369,662 360,692 355,722 360,754! 380,761 401,752! 409,720 423,688 433,656 433,628 438,582 444,530 445,480! 448,430!', 'trou', r=32, soft=3, cast=(4, 6), t1=.50, t2=.06, th=2,
        folds=[('442,482,.4 404,480 362,462,.2', 9, -6), ('442,500,.4 408,510 368,510,.2', 8, -5), ('440,556,.3 408,566 380,560,.1', 7, -4), ('346,574,.2 374,592 404,594,.1', 7, -4), ('352,718,.4 384,726 416,704,.4', 9, -6)])
    c.fill('352,470! 358,470! 356,520 364,566! 356,560! 350,520!', 'trou', 0, clip=f); c.fill('360,700! 366,700! 362,734! 357,730!', 'trou', 0, clip=f)
    bellows(c, f, ['350,598 376,606 408,606 442,594', '354,609 380,617 410,616 440,605', '362,688 384,694 408,692 432,680', '356,700 380,706 406,704 430,692'])
    c.ink('343,440 337,508 346,560 362,606', 6.5, mat='coat', tone=1, clip=f, taper=None); c.ink('347,440 341.5,508 350.5,559 366,606', 1.4, mat='line_t', clip=f, taper=None); c.ink('408,480 404,540 400,592', 1.4, mat='line_t', clip=f)
    g = c.part('378,620! 402,614 430,617! 438,642 436,662! 422,681! 402,686 384,681! 371,664 369,640!', 'coat', r=9, w=2.2, t1=.48, t2=0, th=2, cast=(1, 4), sh=['420,610! 444,610! 440,690! 412,692! 424,650!'])
    for y in (636, 652, 667): c.ink(f'366,{y} 402,{y+5} 440,{y-3}', 1.5, mat='line_y', clip=g, taper=None)
    c.fill('378,627! 398,622! 398,628! 379,633!', 'coat', 0, clip=g)
def leg_far(c):
    f = c.part('430,430! 434,474! 450,520 474,568 498,612 516,648 532,692 550,744! 606,722! 594,672 582,630 566,592 546,540 524,490 510,434!', 'trou', r=32, soft=3, cast=(-3, 7), t1=.50, t2=.06, th=2,
        folds=[('440,474,.4 474,474 510,456,.2', 9, -6), ('444,494,.4 474,502 516,492,.2', 8, -5), ('470,556,.2 492,548 514,530,.1', 7, -4), ('480,574,.3 506,574 530,560,.1', 7, -4)])
    c.fill('470,520! 476,518! 496,560 512,590! 504,590! 486,560!', 'trou', 0, clip=f)
    bellows(c, f, ['486,594 514,590 540,580 566,566', '492,605 520,601 546,591 572,576', '520,664 546,660 572,648 600,632', '525,676 550,671 576,659 602,644'])
    c.ink('506,440 522,492 543,546 560,586', 6.5, mat='coat', tone=1, clip=f, taper=None); c.ink('501,440 517,492 538,546 555,588', 1.4, mat='line_t', clip=f, taper=None)
    g = c.part('500,618! 526,612 550,601 576,585! 588,612 594,634! 574,652 546,664 520,668! 508,644', 'coat', r=11, w=2.2, t1=.48, t2=0, th=2, cast=(-1, 5), sh=['566,580! 584,584! 600,640! 560,664! 516,676! 514,660! 548,650 574,632!'])
    for i in (0, 1, 2): c.ink(f'{504+i*5},{632+i*13} {532+i*5},{627+i*13} {558+i*5},{615+i*13} {586+i*4},{598+i*13}', 1.5, mat='line_y', clip=g, taper=None)
def boot_near(c):
    """The plain boot: slim graphite, one flat heel, two red straps. It must not compete with the other one. Heel to the right, toe to the left."""
    c.part('379,896! 405,892! 407,919! 381,921!', 'dark', r=5, w=2.3, t1=.5, th=2); c.part('294,900! 324,908 354,906 370,898! 369,910! 353,920 318,921 294,913!', 'dark', r=4, w=2.3, t1=.5, th=2)
    s0 = c.part('356,742! 380,753 405,740! 404,776 398,806 401,838! 382,852 359,848! 361,812 356,780', 'graph', r=18, soft=2.2, t1=.50, t2=.08, th=2, folds=[('356,812,.3 378,821 402,809,.4', 7, -5), ('358,828,.3 378,838 402,826,.4', 7, -5)])
    f = c.part('360,828! 350,846 333,862 314,875 301,888 295,903! 324,911 352,909 371,898! 392,899 406,896! 407,872 400,832! 382,848', 'graph', r=16, soft=2.2, t1=.50, t2=.08, th=2, folds=[('354,848,.2 372,860 400,855,.2', 7, -5)])
    t = c.part('330,864! 314,875 301,888 295,903! 312,908 332,910! 343,893 341,872!', 'dark', r=11, w=1.9, th=2, t1=.52, clip=f); c.fill('309,886! 320,877! 326,879! 315,891! 307,895!', 'graph', 0, clip=t)
    c.fill('363,760! 369,762! 368,800! 363,796!', 'graph', 0, clip=s0)
    c.part('353,740! 380,751 407,737! 409,754! 380,769 355,757!', 'steel', r=6, w=2.2, cast=(0, 5), t1=.52, t2=.15, th=2); c.ink('354,749 380,761 408,746', 2.0, mat='graph', tone=2, taper=None)
    c.part('358,804! 382,814 401,803! 401,816! 382,828 359,818!', 'red', r=5, w=2, cast=(0, 4), t1=.48, th=2); latch(c, M.at(373, 818, 10, .66), False)
    c.part('338,856! 349,846! 372,866 403,862! 405,874! 368,880 349,869!', 'red', r=5, w=2, cast=(0, 4), t1=.48, th=2)
def latch(c, T, tab=True):
    """Our one closing for every strap: a flat graphite clip, on the important ones a red pull tab."""
    c.part('-15,-10! 13,-11! 17,0! 13,11! -15,10!', 'graph', r=5, w=1.9, T=T, cast=(1, 3), t1=.5, th=.93); c.part('-3,-5! 9,-5! 11,0! 9,5! -3,5!', 'red' if tab else 'steel', r=2, w=1.3, T=T)
def torso(c):
    """Light flight shirt, closed; over the throat the soft collar of the pressure suit and its lock ring."""
    f = c.part('380,214! 370,262 372,312 380,352 374,392 356,426! 424,440 508,432! 492,400 474,362 480,308 500,246 474,214!', 'cream', r=34, soft=3, **C, folds=[('372,392,.3 414,400 470,386,.2', 8, -5), ('380,366,.3 414,380 478,372,.3', 8, -5), ('392,328,.2 424,336 462,322,.1', 7, -4), ('478,330,.3 456,352 430,360,.1', 7, -4)])
    c.shade('470,214! 500,246 486,302 474,356 490,396 508,432! 480,436! 470,394 454,356 466,300 474,250!', 2, clip=f)
    c.ink('446,300 442,360 446,430', 2.0, mat='line_c', clip=f, taper=None); c.ink('457,300 453,360 458,430', 1.5, mat='line_c', clip=f, taper=None); c.ink('376,344 404,356 438,356', 1.6, mat='line_c', clip=f, taper=(0, 0))
    f = c.part('384,150! 392,184 390,214! 412,226 438,214! 436,190 440,160!', 'skin', r=12, w=2.4, t1=.42, t2=-.2, th=2); c.shade('380,140! 392,182 402,200 420,208 446,204! 450,140!', 2, clip=f); c.shade('436,160! 440,220! 428,222! 430,196!', 2, clip=f); c.ink('404,196 406,208 410,220', 1.5, mat='line_s', clip=f)
    f = c.part('378,192! 392,206 412,211 436,207 452,192! 456,214 462,236! 440,250 412,252 372,238! 376,214', 'dark', r=10, w=2.4, t1=.48, t2=0, th=2, cast=(1, 5)); c.ink('378,200 393,213 412,218 436,214 453,200', 1.5, mat='graph', tone=0, clip=f, taper=None); c.fold('376,226,3 396,232,7 412,234,2', clip=f); c.fold('460,224,4 444,232,8 428,236,2', clip=f)
    g = c.cord('364,226,1 376,242,1.05 412,256,1.12 446,250,1.05 470,230,1', 'steel', 15, w=2.4, cast=(1, 8), t1=.52, t2=.16, th=2); c.ink('366,230 378,245 412,259 446,253 469,234', 2.0, mat='graph', tone=2, clip=g, taper=None); c.ink('366,224 380,238 408,249', 2.2, mat='steel', tone=0, clip=g, taper=(.2, 0))
def coat_far(c):
    """Left half: cut off above the hip with a knife, so that the boot has room. The lining hangs out in strips."""
    for p in ('492,326! 504,324! 506,362 500,384! 494,366!', '476,336! 488,334! 487,366! 480,374! 474,360!'): c.part(p, 'line', r=4, w=1.9, t1=.45, cast=(-2, 4))
    f = c.part('470,212! 500,214 518,238 514,286 506,322! 500,336! 494,330! 488,346! 481,341! 474,356! 467,350! 456,366! 454,330 464,286 460,246!', 'coat', r=22, cast=(-5, 7), t1=.5, t2=.08, th=2, folds=[('512,282,.3 488,296 464,292,.2', 9, -6), ('508,312,.3 486,322 462,318,.2', 8, -5)])
    c.ink('464,250 468,290 458,344', 1.4, mat='line_y', clip=f, taper=None); stitch(c, '472,256 475,292 468,330', n=8, clip=f)
def coat_near(c):
    f = c.part('394,206! 358,218 334,238 330,286 340,328 346,360 336,396 322,418! 340,432 358,436! 364,404 384,352 410,302 420,262 410,232!', 'coat', r=26, soft=2.6, cast=(6, 8), t1=.50, t2=.08, th=2, folds=[('336,304,.3 362,318 396,316,.1', 10, -7), ('342,352,.3 360,360 382,350,.2', 9, -6), ('338,386,.4 354,392 370,384,.2', 9, -6), ('334,262,.2 350,272 362,270,.1', 8, -5)])
    c.ink('410,250 412,288 392,336 372,386 366,436', 1.5, mat='line_y', clip=f, taper=None)
    # the name of the last captain hangs by one end
    c.fill('341,318! 384,328! 382,342! 339,333!', 'coat', 2, clip=f); stitch(c, '341,318 384,328 382,342 339,333 341,318', n=18, clip=f)
    t = c.part('340,318! 352,321! 362,340 378,364! 367,372! 350,354 337,334!', 'cream', r=4, w=1.8, t1=.42, cast=(3, 5)); c.ink('346,329 355,345 370,366', 1.2, mat='line_c', taper=None, clip=t)
    for x, y in ((349, 327), (355, 336), (361, 346), (366, 354)): c.ink(f'{x-3},{y+4} {x+4},{y}', 2.2, taper=None, clip=t)
def collar_back(c): c.part('366,206! 384,176 424,164 466,172 488,196! 484,232 430,246 376,238', 'line', r=10, w=2.4, t1=.4, sh=['366,250! 380,196 430,186 480,206 486,250!'])
def collar(c):
    """Coat collar: the far side stands up behind the jaw, the near side lies open and shows the lining."""
    c.part('458,168! 482,176 498,204 492,238 468,266 452,286! 446,262! 462,236 464,204!', 'coat', r=10, cast=(-3, 7), **C); c.part('458,168! 470,190 468,228 446,260! 452,284! 462,266! 456,258 478,232 480,198!', 'line', r=4, w=1.8, t1=.4); stitch(c, '483,184 491,208 484,236 466,258', n=9)
    f = c.part('376,184! 360,196 350,216 354,242 374,270 402,302 414,320! 422,280! 402,250 384,226 378,204!', 'coat', r=13, cast=(5, 8), t1=.5, t2=.05, th=2); c.part('376,184! 384,204 388,224 404,246 424,276! 416,318! 408,302! 410,282 388,254 370,226 366,200!', 'line', r=4, w=2, t1=.4, cast=(3, 6)); stitch(c, '358,206 358,236 378,264 402,292', n=11, clip=f)
def strap(c):
    """Harness: when the boot pulls, the whole body takes it, not the arm."""
    f = c.cord('474,258 452,300 420,344 390,386 366,420', 'dark', 16, w=2.2, cast=(3, 5), t1=.46); stitch(c, '468,260 446,302 414,346 384,388', 'line_c', 14, clip=f, w=1.2); latch(c, M.at(404, 366, -54, .85))
def visor(c):
    """The visor of the suit helmet, folded down on two arms at the lock ring: a band of amber glass, you see her through it. The graphite brow bar is now the lower edge."""
    for p in ('362,226! 375,224! 380,244! 376,264! 362,262! 356,244!', '457,226! 470,222! 478,238! 476,260! 463,262! 456,246!'): c.part(p, 'graph', r=4, w=2.2, cast=(1, 5), t1=.5, th=2)
    c.ink('368,232 370,248', 3.2, mat='red', taper=None); c.ink('464,230 467,246', 3.2, mat='red', taper=None)
    V = '357,248! 374,262 396,270 419,272 444,268 463,258 477,244! 485,262 483,292! 464,311 422,324 380,315! 360,298 352,270'; q = P(V)
    c.shade('352,262! 380,280 420,286 460,278 488,260! 490,300! 466,324 420,336 378,328 350,306!', 2); m = c.tint(V, '#ff8f14', .66); c.tint('340,284! 380,298 420,304 460,295 492,276! 492,340! 340,340!', '#d8480c', .42, clip=m)
    c.ink([*q, q[0]], 2.4, taper=None); c.ink('360,254! 375,266 396,274 419,276 444,272 463,262 475,251!', 1.8, mat='amber', tone=0, taper=None, clip=m)
    c.fill('370,266! 384,272! 370,304! 361,295!', 'cream', 0, clip=m); c.fill('389,273! 395,275! 382,311! 377,308!', 'cream', 0, clip=m); c.fill('452,272! 470,260! 470,270! 454,284!', 'amber', 0, clip=m)
    b = c.part('355,286! 383,304 422,311 462,299 484,278! 484,294! 464,313 422,326 379,317! 358,302!', 'graph', r=5, w=2.3, t1=.5, th=2); c.ink('361,296 385,311 422,318 461,306 480,290', 1.4, mat='graph', tone=0, clip=b, taper=None)
def belt(c):
    f = c.part('346,410! 424,431 510,420! 515,447! 430,460 342,438!', 'graph', r=8, w=2.4, cast=(0, 7), t1=.5, th=2); c.ink('350,417 428,438 510,427', 1.5, mat='graph', tone=0, clip=f, taper=None); stitch(c, '350,434 428,453 512,441', 'line_t', 17, clip=f)
    c.part('414,424! 458,422! 464,441! 459,460! 416,462! 410,443!', 'dark', r=6, w=2.4, cast=(2, 4), t1=.5, th=2); c.part('421,431! 435,431! 435,454! 421,454!', 'steel', r=3, w=1.7, t1=.5, th=2); c.part('441,431! 452,431! 456,442! 452,453! 441,453!', 'red', r=3, w=1.7, th=2)

def loop_far(c): f = c.part('460,542! 500,536 541,508! 548,522! 506,552 467,558!', 'dark', r=5, w=2.2, cast=(0, 5), t1=.46, th=2); stitch(c, '466,550 504,544 543,516', 'line_c', 11, clip=f, w=1.2); latch(c, M.at(502, 543, -20, 1.0))
def risers(c): c.cord('478,456 486,500 498,538', 'dark', 9, w=2, cast=(2, 3))
def pouch(c):
    """The one pouch: flat graphite, red strap over the flap."""
    c.part('468,434! 497,430! 503,470! 496,481! 474,484! 467,474!', 'graph', r=7, w=2.3, cast=(2, 5), t1=.5, th=2); c.part('465,428! 499,424! 502,448! 484,456! 467,452!', 'dark', r=5, w=2.2, cast=(0, 4), t1=.5, th=2); c.part('478,427! 487,426! 490,462! 481,463!', 'red', r=2, w=1.7, t1=.5, th=2)
def reel(c, x, y, rot=0, k=1.0):
    """The line lives on a drum at the left hip. Side view: two pearl flanges, the wound line between them."""
    T = M.at(x, y, rot, k); f = c.part('-15,-27! 15,-27! 15,27! -15,27!', 'red', r=16, w=2.2, T=T, cast=(3, 6), t1=.60, t2=.3, th=.96)
    for i in range(5): c.ink(f'{-11+i*5.4},-28 {-7.5+i*5.4},0 {-11+i*5.4},28', 1.3, mat='red', tone=3, T=T, clip=f, taper=None)
    for d in (-17, 17): c.part(disc(d, 0, 7, 33), 'graph', r=4, w=2.2, T=T, t1=.52, th=.94)
    c.part(disc(18, 0, 3, 12), 'steel', r=2, w=1.5, T=T)
def line_(c, pts, w=6.5): c.cord(pts, 'red', w, w=2.1, t1=.52, t2=.1)
def forearm_far(c):
    """Bare forearm between the rolled sleeve and the glove."""
    f = c.part('600,264! 610,236 626,214 650,204! 664,243! 656,262 644,290!', 'skin', r=16, w=2.4, t1=.44, t2=-.1, th=2); c.shade('652,226! 670,236! 650,300! 626,292! 640,258!', 2, clip=f); return f
def sleeve_far(c):
    """Rolled up to the middle of the forearm, two captain's rings that nobody gave her."""
    f = c.part('484,208 510,207 532,224 556,260 576,292! 584,286 594,272 602,256! 648,280! 640,304 624,334 610,360 590,368 568,354 548,328 528,298 510,270 494,246', 'coat', r=20, cast=(-2, 9), t1=.50, t2=.08, th=2, folds=[('580,292,.6 570,322 556,344,.2', 9, -8), ('584,294,.6 592,326 594,362,.2', 10, -9), ('592,290,.4 608,312 624,322,.1', 8, -6), ('546,240,.3 534,268 522,286,.1', 8, -5), ('566,274,.3 552,300 536,312,.1', 8, -6)])
    c.ink('500,214 536,254 566,308 588,350', 1.5, mat='line_y', clip=f); c.fill('508,213! 520,215! 544,244 562,274! 554,272! 532,240!', 'coat', 0, clip=f)
    for t in (0, 1): x, y = 588-t*9, 285+t*14; c.part(f'{x-4},{y-6}! {x+22},{y+8} {x+50-t*3},{y+20}! {x+46-t*3},{y+28}! {x+18},{y+16} {x-8},{y+2}!', 'line', flat=True, w=1.5, clip=f)
    # the roll: two turns, the lining shows
    c.part('596,266! 622,274 650,292! 656,280! 628,262 602,254!', 'line', r=5, w=2.2, cast=(-3, 5), t1=.42)
    g = c.part('599,240! 632,248 666,268! 660,286! 628,272 594,262!', 'coat', r=7, w=2.4, cast=(-4, 6), t1=.48, t2=0, th=2); c.fold('602,246,4 612,254,6 606,262,3', clip=g); c.fold('636,254,3 634,264,6 624,268,2', clip=g); stitch(c, '601,244 633,252 663,271', n=9, clip=g)
def forearm_near(c):
    f = c.part('280,404! 306,372! 372,436! 340,470!', 'skin', r=14, w=2.4, t1=.44, t2=-.1, th=2); c.shade('286,420! 344,478! 356,460! 300,408!', 2, clip=f)
def sleeve_near(c):
    f = c.part('362,222 340,219 320,235 302,261 286,284 261,314 244,338 237,358 242,379 262,398 280,412! 318,378! 298,366 291,355! 302,337 322,313 340,289 358,263', 'coat', r=20, soft=2.4, cast=(5, 7), t1=.50, t2=.08, th=2, folds=[('290,353,.6 262,345 238,348,.2', 11, -10), ('290,357,.6 268,367 246,384,.2', 11, -10), ('300,341,.4 278,324 264,316,.1', 9, -7), ('304,375,.4 286,385 266,398,.1', 9, -7), ('322,262,.1 342,280 360,274,.1', 8, -5), ('318,316,.2 302,302 288,292,.1', 8, -5)])
    c.ink('346,232 318,262 290,304 262,340', 1.5, mat='line_y', clip=f); c.fill('318,244! 326,244! 306,272 286,298! 280,296! 300,266!', 'coat', 0, clip=f); c.fill('248,342! 255,344! 250,360! 244,358!', 'coat', 0, clip=f)
    torn_badge(c, M.at(303, 289, 0, 1))
    for q in ('262,322 278,336 290,348', '250,338 266,348 284,356', '247,356 262,361 282,364'): c.ink(q, 1.7, mat='line_y', clip=f, taper=(0, 0))
    # rank rings, then the roll with the lining under it
    x, y = 281, 372; c.part(f'{x+14},{y-14}! {x},{y+3} {x-18},{y+20}! {x-11},{y+27}! {x+7},{y+10} {x+22},{y-7}!', 'line', flat=True, w=1.5, clip=f)
    c.part('276,404! 298,390 318,370! 326,378! 306,400 284,414!', 'line', r=5, w=2.2, cast=(3, 5), t1=.42)
    g = c.part('283,411! 306,398 327,374! 343,388! 324,414 298,430!', 'coat', r=7, w=2.4, cast=(4, 6), t1=.48, t2=0, th=2); c.fold('300,404,3 312,410,6 316,418,2', clip=g); stitch(c, '293,424 318,408 337,384', n=8, clip=g)
def torn_badge(c, T):
    """Somebody's badge was here. She tore it off: a round of cloth that has not faded, needle holes, three cut threads."""
    D = disc(0, 0, 17, 18.5, rot=-30); c.fill(D, 'coat', 2, T=T)
    for i in range(14): a = i*2*math.pi/14 + .2; c.ink([(14.2*math.cos(a+u), 15.6*math.sin(a+u), None, False) for u in (0, .1, .2)], 1.5, mat='line_y', taper=None, T=T)
    for q in ('-9,14 -11,20 -8,25', '10,-13 14,-17 13,-22', '-14,7 -18,12 -16,17'): c.ink(q, 1.7, mat='cream', tone=1, taper=None, T=T)
def pad_near(c):
    p = c.part('368,213! 344,213 322,229 306,253! 318,267! 334,247 356,235 378,235!', 'coat', r=7, w=2.2, cast=(1, 6), t1=.5, th=.95); stitch(c, '314,259 330,239 352,227 374,227', n=10, clip=p); latch(c, M.at(327, 244, -46, .72), False)
# ------------------------------------------------------------------ hands. Local: wrist 0,0, fingers along +x, 1 unit = .56. Half gloves: graphite, fingers bare from the second joint
K_ = dict(w=2.2, soft=1.6, t1=.46, t2=.0, th=2)
def finger(c, T, spine, glove=.42, nail=False, cast=(1, 3)):
    q = curve(spine, n=12); f = c.part(stroke(q), 'skin', r=q[:, 2].max()*.5, T=T, cast=cast, **K_)
    if glove: n = int(len(q)*glove); g = q[:n].copy(); g[:, 2] *= 1.3; c.fill(stroke(g), 'dark', 1, clip=f, T=T); a = q[n-1]; d = q[n-1, :2] - q[n-2, :2]; d = d/np.hypot(*d); h = a[2]*.55; c.ink([(a[0]-d[1]*h, a[1]+d[0]*h, None, False), (a[0]+d[0]*2, a[1]+d[1]*2, None, False), (a[0]+d[1]*h, a[1]-d[0]*h, None, False)], 1.6, taper=None, clip=f, T=T)
    if nail: a = q[-5]; b = q[-10]; d = (a[:2]-b[:2])/np.hypot(*(a[:2]-b[:2])); c.fill([(a[0]+d[0]*u-d[1]*v, a[1]+d[1]*u+d[0]*v, None, False) for u, v in ((-6, -3.5), (1, -3), (3, 0), (1, 3), (-6, 3.5))], 'skin', 0, clip=f, T=T)
    return f
def cuff(c, T): c.part('-24,-30! -6,-33! -6,33! -24,31!', 'dark', r=6, w=2, T=T, t1=.5, th=2); c.part('-14,-31! -6,-32! -6,32! -14,31!', 'red', r=3, w=1.6, T=T, t1=.5, th=2)
def hand_belt(c, T, front=False):
    """The thumb goes behind the belt, the fingers lie relaxed over the hip. front = everything in front of the belt."""
    if not front: finger(c, T, '20,-14,30 52,-42,27 84,-58,23 112,-64,18 122,-62,8', .40); return
    for p in ('62,30,26 92,40,25 114,54,21 124,70,14 124,78,5', '70,16,27 106,22,26 132,36,22 144,54,15 145,62,5', '74,0,27 114,2,26 142,14,22 156,30,15 158,38,5', '68,-18,26 106,-22,25 134,-14,22 152,0,15 155,8,5'): finger(c, T, p, .46)
    f = c.part('-16,-26! 12,-34 46,-40 76,-32! 88,-14 90,8 82,28 66,42! 38,42 10,34 -16,26!', 'dark', r=16, T=T, cast=(2, 5), **K_); c.part('8,-22! 44,-28! 66,-14 64,8! 32,16! 8,8!', 'graph', r=6, w=1.6, T=T, t1=.5, clip=f, th=2); c.fill('16,-16! 42,-21! 42,-15! 17,-10!', 'graph', 0, clip=f, T=T)
    for q in ('88,-10 70,-6', '88,10 70,10', '80,28 64,24'): c.ink(q, 1.4, T=T, clip=f, taper=(.6, 0))
    cuff(c, T)
def hand_key(c, T):
    """Seen from the thumb side, back of the hand up. The first finger points outwards, its tip turned up; the ring of the key hangs on it, clear of the fist."""
    for p in ('58,6,22 80,10,23 89,22,19 80,33,15 64,34,14', '52,22,21 72,28,20 78,37,16 67,44,13 54,42,12'): finger(c, T, p, .34)
    f = c.part('-16,-27! 14,-37 50,-43 80,-36 94,-22! 82,2 70,24 54,38 24,36 -16,27!', 'dark', r=16, T=T, **K_); c.part('10,-27! 44,-34! 68,-28! 60,-19! 30,-15! 10,-13!', 'graph', r=5, w=1.6, T=T, t1=.5, clip=f, th=2); c.fill('18,-23! 42,-28! 42,-23! 18,-18!', 'graph', 0, clip=f, T=T)
    finger(c, T, '64,-20,27 100,-26,25 138,-26,22 166,-34,18 178,-46,13 181,-52,5', .34, cast=(2, 6))
    finger(c, T, '4,6,34 32,12,30 58,8,26 78,-1,20 91,-6,14 95,-7,6', .5, cast=(2, 5)); cuff(c, T)
def ship_key(c, x, y, sway=0, T0=None):
    """The key of somebody's ship. Ring, a finger's breadth of red strap, a short flat card of dark glass: one corner cut off, a step in the lower edge, one line of light along the side. It hangs straight down."""
    T = (T0 or ID) @ M.at(x, y, sway); c.cord('0,20 1,50 0,80', 'red', 6.5, w=1.8, T=T)
    c.part('-5,76! 13,76! 20,84! 20,104! 12,104! 12,112! -5,112!', 'graph', r=5, w=2.3, T=T, t1=.5, th=2, cast=(2, 4)); c.ink('2,83 2,105', 6.4, mat='coat', tone=2, T=T, taper=None); c.ink('2,83 2,105', 3.4, mat='coat', tone=0, T=T, taper=None); c.ink('10,91 16,91', 2, mat='graph', tone=0, T=T, taper=None); c.ink('10,97 16,97', 2, mat='graph', tone=0, T=T, taper=None)
    c.part(disc(0, 6, 9, 17), 'steel', r=2, w=1.8, T=T, hole=[disc(0, 6, 4.5, 12)], th=2)
def fist(c, T):
    """Closed, back of the hand up, thumb across. Points to +x."""
    c.part('-16,-26! 14,-38 48,-48 84,-44 94,-6 80,38 42,46 12,36 -16,26!', 'dark', r=16, T=T, **K_)
    for p in ('32,-40,8 64,-46,25 94,-42,23 104,-28,20 90,-20,18 62,-22,14', '32,-18,8 64,-22,25 100,-18,24 109,-4,21 94,4,18 62,2,14', '32,4,8 64,2,24 97,6,23 104,18,20 88,26,18 62,24,14', '36,26,8 62,25,21 85,28,20 93,38,17 78,46,15 58,44,10'): finger(c, T, p, .34)
    finger(c, T, '-4,-28,32 26,-52,28 54,-58,24 80,-54,20 96,-46,15 100,-44,4', .46); cuff(c, T)
def hand_open(c, T):
    """Spread, back of the hand to us. Points to +x."""
    for p in ('50,28,18 78,42,17 98,52,15 108,56,9 111,57,3', '58,12,20 94,18,19 120,22,16 130,23,10 134,23,3', '60,-6,21 98,-10,20 126,-12,17 137,-13,10 141,-13,3', '54,-24,20 86,-38,19 110,-48,16 119,-52,10 122,-53,3'): finger(c, T, p, .46)
    finger(c, T, '8,-18,24 24,-46,22 42,-68,18 50,-76,11 53,-79,3', .44); f = c.part('-16,-24! 14,-32 46,-38 66,-28 70,-4 64,20 48,38 26,36 6,28 -16,24!', 'dark', r=16, T=T, cast=(1, 4), **K_); c.part('14,-18! 44,-24! 54,-4 42,20! 14,14!', 'graph', r=6, w=1.6, T=T, t1=.5, clip=f, th=2); cuff(c, T)
# ------------------------------------------------------------------ the hero picture
def hip(p):
    """The hip pushes out over the standing leg."""
    q = p.copy(); q[:, 0] -= 14*np.exp(-((p[:, 1]-478)/125)**2); return q
def head_all(c, T, mood='sly', wind=0): face(c, T, mood); hair_tails(c, T, wind); hair_front(c, T)
def hero(cs=None, k=1.0):
    c, a = cs or (canvas(900, 960, 1, 0, 14, 3), canvas(900, 960, 1, 0, 14, 3)); J = J0; c.G = hip
    Tb = M.at(*J['fA'], -12, BK); Ts = M.at(*J['fA'], ang(J['fK'], J['fA']) - 90, BK); idle_fire(a, Tb)
    tail_back(c); collar_back(c); leg_far(c); shaft(c, Ts); foot(c, Tb); shaft_strap(c, Ts); boot_near(c); leg_near(c); loop_far(c); risers(c)
    hair_back(c, HEAD); torso(c); strap(c); Hn = M.at(348, 440, 56, HK); hand_belt(c, Hn); belt(c); pouch(c)
    x, y = Ts([[60, -270]])[0]; line_(c, f'522,482 556,520 596,566 622,622 {x:.0f},{y:.0f}'); eyelet(c, x, y); reel(c, 520, 454, -10)
    coat_far(c); tail_side(c); coat_near(c); collar(c); visor(c); head_all(c, HEAD)
    forearm_far(c); sleeve_far(c); Hf = M.at(656, 224, -16, HK); hand_key(c, Hf); x, y = Hf([[140, -30]])[0]; ship_key(c, x, y)
    forearm_near(c); sleeve_near(c); pad_near(c); hand_belt(c, Hn, True)
    c.rimlight(); return c, a

# ------------------------------------------------------------------ the same drawing on other bones
def eyelet(c, x, y):
    """Clip that holds the red line on the shin blade."""
    T = M.at(x, y+2, -62); c.part('-14,-7! 10,-8! 15,0! 10,8! -14,7!', 'graph', r=4, w=2.0, T=T, t1=.5, th=2, cast=(1, 3)); c.part('-12,-3.4! -2,-3.4! -2,3.4! -12,3.4!', 'red', r=2, w=1.2, T=T, th=2)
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
        J.update(k); s.J = J; s.H = s.up @ s.hd @ HEAD
    def body(s, p):
        k = ss((455 - p[:, 1])/150)[:, None]; h = ss((226 - p[:, 1])/44)[:, None]; q = p[:, :2]*(1-h) + s.hd(p[:, :2])*h; return np.column_stack([s.T0(q)*(1-k) + s.up(q)*k, p[:, 2:]])
    def chain(s, a, b, c, root, w=26, rw=30, wide=1.0):
        A, B, D = (np.array(J0[n], float) for n in (a, b, c)); f1, f2 = bone(A, B, s.J[a], s.J[b], wide), bone(B, D, s.J[b], s.J[c], wide); u1, u2 = (B-A)/math.dist(A, B), (D-B)/math.dist(B, D); u = (u1+u2)/np.hypot(*(u1+u2))
        def g(p):
            q = p[:, :2]; k = ss(((q-B) @ u)/(2*w) + .5)[:, None]; r = f1(q)*(1-k) + f2(q)*k; h = ss(((q-A) @ u1)/(2*rw) + .5)[:, None]; return np.column_stack([root(q)*(1-h) + r*h, p[:, 2:]])
        return g
    def pad(s, a, b): r = (ang(s.J[a], s.J[b]) - ang(J0[a], J0[b]) + 180) % 360 - 180; return M.at(*s.J[a], s.b0 + (r - s.b0)*.5) @ M.at(-J0[a][0], -J0[a][1])
def plain_side(c, T):
    """The plain boot from the side, toe to the right. Local: ankle 0,0."""
    c.part('-34,40! 0,44! 0,68! -34,68!', 'dark', r=4, w=2.3, T=T, t1=.5, th=2); c.part('16,50! 60,58 96,50! 97,62! 70,68 18,66!', 'dark', r=4, w=2.3, T=T, t1=.5, th=2)
    c.part('-34,-104! -32,-70 -25,-26 -28,10! 22,14 21,-20 29,-66 34,-106!', 'graph', r=20, T=T, soft=2.2, t1=.50, t2=.08, th=2, folds=[('-26,-22,.3 0,-12 24,-24,.4', 7, -5)])
    f = c.part('-27,-2! -35,22 -34,48! 0,54 50,58 94,54! 95,38 76,24 48,12 23,-6! 0,4', 'graph', r=16, T=T, soft=2.2, t1=.50, t2=.08, th=2, folds=[('18,0,.2 30,16 32,40,.2', 7, -5)]); c.part('60,16! 82,24 95,38 94,56! 54,59! 52,36!', 'dark', r=11, w=1.9, T=T, th=2, t1=.52, clip=f); c.fill('70,26! 82,32! 78,36! 66,32!', 'graph', 0, clip=f, T=T)
    c.part('-28,-32! 0,-24 26,-34! 26,-20! 0,-10 -27,-18!', 'red', r=5, w=2, T=T, cast=(0, 4), t1=.48, th=2); c.part('-36,18! -4,20 20,10 34,2! 42,12! 22,24 0,32 -36,31!', 'red', r=5, w=2, T=T, cast=(0, 4), t1=.48, th=2)
    c.part('-37,-116! 0,-106 37,-118! 38,-100! 0,-90 -36,-98!', 'steel', r=6, w=2.2, T=T, cast=(0, 5), t1=.52, t2=.15, th=2); c.ink('-36,-107 0,-97 37,-109', 2.0, mat='graph', tone=2, taper=None, T=T)
def soft_foot(c, T):
    """Without the boot: the thin graphite inner shoe with a sole of ochre cloth. In the boot's own units (ankle 0,0)."""
    c.part('-66,-262! -58,-180 -46,-80 -44,0! 40,10 42,-70 58,-170 66,-262! 0,-250', 'dark', r=26, w=2.6, T=T, t1=.5, t2=.08, th=2, folds=[('-46,-40,.3 0,-22 44,-46,.4', 14, -9), ('-52,-110,.3 0,-92 48,-114,.4', 14, -9)])
    f = c.part('-48,-12! -64,30 -60,76! 20,88 130,86 178,82! 184,60 150,38 96,20 42,-14! 0,6', 'dark', r=24, w=2.6, T=T, t1=.5, t2=.08, th=2); c.fill('-70,62! 20,72 120,70 190,56! 190,100! -70,100!', 'coat', 1, clip=f, T=T); c.fill('-70,76! 20,84 120,82 190,72! 190,100! -70,100!', 'coat', 2, clip=f, T=T); c.ink('-66,62 20,72 120,70 184,56', 2, taper=None, clip=f, T=T)
    c.part('-64,-200! 0,-184 62,-202! 58,-168! 0,-150 -60,-166!', 'graph', r=6, w=2.2, T=T, cast=(0, 6), t1=.5, th=2); c.ink('-60,-186 0,-169 60,-187', 3, mat='coat', tone=1, T=T, taper=None)
def acting(cs, p, mood, wind, legs, tail=(30, 42), far='fist', near='open', line=None, hands=(0, 0)):
    """The whole figure on other bones. legs = function that draws the legs. line = way of the red line in figure units, after the reel."""
    c, a = cs; J = p.J; w = p.T0([[332, 425]])[0]; sw = lambda r: (lambda q: np.column_stack([(M.at(*w, r) @ M.at(-332, -425))(q[:, :2]), q[:, 2:]]))
    c.G = sw(tail[0]); tail_back(c); c.G = p.body; collar_back(c); c.G = None
    farw = p.chain('fS', 'fE', 'fW', p.up, rw=24, wide=.92); nearw = p.chain('nS', 'nE', 'nW', p.up, rw=24, wide=.92)
    def far_arm(): c.G = farw; c.close = 7; forearm_far(c); sleeve_far(c); c.close = 0; c.G = None; {'fist': fist, 'open': hand_open}[far](c, M.at(*J['fW'], ang(J['fE'], J['fW']) + hands[1], HK))
    legs(c, a, p); c.G = p.body; risers(c); c.G = None; hair_back(c, p.H, wind); c.G = p.body; torso(c); strap(c); belt(c); pouch(c)
    if line: rx, ry = p.T0([[522, 480]])[0]; c.G = None; line_(c, f'{rx:.0f},{ry:.0f} ' + line); c.G = p.body
    reel(c, 520, 454, -10); coat_far(c); c.G = sw(tail[1]); tail_side(c); c.G = p.body; coat_near(c); collar(c); visor(c); c.G = None; face(c, p.H, mood); hair_tails(c, p.H, wind); hair_front(c, p.H)
    far_arm(); c.G = nearw; c.close = 5; forearm_near(c); sleeve_near(c); c.close = 0; c.G = p.pad('nS', 'nE'); pad_near(c); c.G = None
    {'fist': fist, 'open': hand_open}[near](c, M.at(*J['nW'], ang(J['nE'], J['nW']) + hands[0], HK, sy=-HK)); c.rimlight(); return c, a
def kick(cs=None):
    """Rocket heel: the boot goes first, the rest of her follows."""
    cs = cs or (canvas(1150, 900, 1, 0, 0, 3), canvas(1150, 900, 1, 0, 0, 3)); p = Pose((470, 500), -26, -8, 16, fK=(668, 500), fA=(850, 512), nK=(566, 640), nA=(430, 716), nE=(196, 330), nW=(96, 256), fE=(560, 250), fW=(640, 176)); br = -26
    def legs(c, a, p):
        J = p.J; Tb = M.at(*J['fA'], br, BK); Ts = M.at(*J['fA'], ang(J['fK'], J['fA']) - 90, BK); jet(a, Tb @ M.at(-165, 72, 6), 1.5)
        c.G = p.chain('fH', 'fK', 'fA', p.T0); leg_far(c); loop_far(c); c.G = None; shaft(c, Ts, .8); foot(c, Tb); shaft_strap(c, Ts); c.G = p.chain('nH', 'nK', 'nA', p.T0); leg_near(c); c.G = None; plain_side(c, M.at(*J['nA'], ang(J['nK'], J['nA']) - 90 + 6, .84)); p.b = Ts([[60, -262]])[0]
    J = p.J; bx, by = M.at(*J['fA'], ang(J['fK'], J['fA']) - 90, BK)([[60, -262]])[0]
    r = acting(cs, p, 'attack', 30, legs, (34, 50), line=f'{p.T0([[560, 440]])[0][0]:.0f},{p.T0([[560, 440]])[0][1]-26:.0f} {bx-60:.0f},{by-60:.0f} {bx:.0f},{by:.0f}'); eyelet(cs[0], bx, by); return r
def lone_boot(c, a, x, y, rot=0, k=1.0):
    """The boot where she left it: upright, warm, its shard awake. x, y = ankle."""
    T = M.at(x, y, rot, BK*k); idle_fire(a, T, .8); vanes(c, T, 0); c.part('-84,-270! -30,-300 40,-298 76,-268! 40,-250 -40,-246!', 'dark', r=6, w=2.4, T=T, dk=['-200,-400! 200,-400! 200,0! -200,0!']); shaft(c, T, 0); foot(c, T); shaft_strap(c, T); return T([[60, -262]])[0]
def run(cs=None):
    """Without the boot she is lighter and faster. The line runs out behind her."""
    cs = cs or (canvas(1150, 960, 1, 0, 0, 3), canvas(1150, 960, 1, 0, 0, 3)); p = Pose((560, 440), 14, 10, -20, nK=(722, 560), nA=(786, 716), fK=(570, 640), fA=(424, 742), nE=(396, 316), nW=(330, 440), fE=(748, 370), fW=(858, 300))
    def legs(c, a, p):
        J = p.J; bx, by = lone_boot(c, a, 110, 800, -4); rx, ry = p.T0([[440, 470]])[0]; line_(c, f'{rx:.0f},{ry:.0f} {rx-120:.0f},{ry+110:.0f} {bx+170:.0f},{by-10:.0f} {bx+70:.0f},{by-46:.0f} {bx:.0f},{by:.0f}'); eyelet(c, bx, by)
        c.G = p.chain('fH', 'fK', 'fA', p.T0); leg_far(c); loop_far(c); c.G = None; soft_foot(c, M.at(*J['fA'], ang(J['fK'], J['fA']) - 90 + 6, BK)); c.G = p.chain('nH', 'nK', 'nA', p.T0); leg_near(c); c.G = None; plain_side(c, M.at(*J['nA'], ang(J['nK'], J['nA']) - 90 - 4, .84))
    return acting(cs, p, 'sly', 26, legs, (30, 44), far='fist', near='fist')
# the boot as hard light: the same drawing, other materials
_hl = lambda *q: list(q)
HARD = {**MATS, 'pearl': _hl('#ffffff', '#e4f6ff', '#8ed2ff', '#3c94f7', '#ffffff'), 'graph': _hl('#c4e9ff', '#62b4ff', '#2b80ee', '#1b58c4', '#e0f5ff'), 'dark': _hl('#a8dcff', '#4aa2fb', '#2270e0', '#174db4', '#d0eeff'), 'steel': _hl('#ffffff', '#c8ecff', '#7cc4ff', '#3c94f7', '#ffffff'), 'coat': _hl('#ffffff', '#ffe9a6', '#ffc24a', '#e08a2a', '#ffffff'), 'red': _hl('#ffffff', '#ffb0a0', '#f0604e', '#b83440', '#ffffff'), 'line_p': ['#2f86f0']*4, 'line_y': ['#d08a2a']*4}
GO = 2.5
def gobig(cs=None):
    """Go Big: for one hit the boot is a giant of hard light. cs = figure, flames, hard light."""
    cs = cs or tuple(canvas(1150, 1060, 1, 0, 0, 3) for i in range(3)); c, a, b = cs; p = Pose((400, 420), -20, -6, 14, fK=(560, 520), fA=(690, 640), nK=(452, 604), nA=(316, 690), nE=(140, 250), nW=(60, 150), fE=(500, 190), fW=(590, 126))
    J = p.J; s = ang(J['fK'], J['fA']) - 90; Tb = M.at(*J['fA'], -30, BK*GO); Ts = M.at(*J['fA'], s+8, BK*GO); jet(a, Tb @ M.at(-165, 72, 4), .95)
    shaft(b, Ts, .5); foot(b, Tb); shaft_strap(b, Ts); b.rimlight(3)
    def legs(c, a, p): c.G = p.chain('fH', 'fK', 'fA', p.T0); leg_far(c); loop_far(c); c.G = p.chain('nH', 'nK', 'nA', p.T0); leg_near(c); c.G = None; plain_side(c, M.at(*J['nA'], ang(J['nK'], J['nA']) - 90 + 6, .84))
    acting((c, a), p, 'attack', 30, legs, (34, 50)); return cs
def merge(cs, w=6, black=None):
    im = Image.new('RGBA', (cs[0].w, cs[0].h)) if black else cs[1].rgba(w=0); im.alpha_composite(cs[0].rgba(w=w, black=black))
    if len(cs) > 2 and not black: im.alpha_composite(cs[2].rgba(HARD, w=w*1.9, line=(255, 255, 255)).point(lambda v: v)); im.alpha_composite(cs[2].rgba(HARD, w=w*.9, line=(20, 62, 168)))
    return im
FIG = dict(hero=hero, kick=kick, run=run, gobig=gobig)

# ------------------------------------------------------------------ the sheet
FONT = ROOT + '/game/assets/fonts/'
def two(w, h, k, ox, oy, lw=None, ss_=3, rot=0, n=2): return [canvas(w, h, k, ox, oy, ss_, lw, rot) for i in range(n)]
def tight(im, lim=40): a = np.asarray(im)[..., 3] > lim; ys, xs = np.where(a.any(1))[0], np.where(a.any(0))[0]; return xs[0], ys[0], xs[-1]+1, ys[-1]+1
def portrait(c, mood='sly', turn=0, wind=0):
    """Head and shoulders with the real clothes."""
    n = J0['neck']; H = M.at(*n, turn) @ M.at(-n[0], -n[1]) @ HEAD; collar_back(c); hair_back(c, H, wind); torso(c); strap(c); coat_far(c); coat_near(c); collar(c); visor(c); face(c, H, mood); hair_tails(c, H, wind); hair_front(c, H); sleeve_far(c); sleeve_near(c); pad_near(c); c.rimlight(2.2)
def hero_px(h, lw=None, black=None, ss_=3, w=6):
    """The hero so that hair top to sole is exactly h px (outline included). Returns the picture and the y of top and sole in it."""
    k = h/935; cs = two(int(790*k)+20, int(975*k)+30, k, 10-60*k, 28*k+8, lw, ss_); hero(cs); b = tight(cs[0].rgba(w=w)); k *= h/(b[3]-b[1]); cs = two(int(790*k)+20, int(975*k)+30, k, 10-60*k, 28*k+8, lw, ss_); hero(cs); im = merge(cs, w, black); s = tight(cs[0].rgba(w=w)); a = im.getbbox(); return im.crop((a[0], s[1], a[2], s[3]))
def figure():
    """Transparent, 640 px from the top of the hair to the sole: 40 px per game unit, she is 16 units tall."""
    im = hero_px(640, lw=.80); im.save(OUT + '/skip_figure.png'); print('figure', im.size)
def small(im, h=64):
    s = im.resize((round(im.width*h/im.height), h), Image.LANCZOS); al = s.getchannel('A'); g = s.convert('L').convert('RGBA'); g.putalpha(al); b = Image.new('RGBA', s.size, INK+(255,)); b.putalpha(al); return s, g, b
def bg_panel(w, h, a, b, cutp, extra=()):
    p = Image.new('RGBA', (w*2, h*2), hexc(a)); g = ImageDraw.Draw(p); g.polygon([(x*w*2, y*h*2) for x, y in cutp], fill=hexc(b))
    for q, col in extra: g.polygon([(x*w*2, y*h*2) for x, y in q], fill=hexc(col))
    return p.resize((w, h), Image.LANCZOS)
def faces():
    p = Image.new('RGBA', (900, 400), hexc('#cfe7ea'))
    for i, (m, turn, wind, x0, a, b) in enumerate((('sly', 0, 0, 286, '#a9d3ea', '#8cc0e2'), ('attack', 13, 14, 304, '#f7e6bd', '#f0d594'), ('hit', -15, -46, 266, '#f1cfd4', '#e4b3c0'))):
        k = 1.18; c = canvas(300, 400, k, -x0*k, 34, 3, 1.0); portrait(c, m, turn, wind); q = bg_panel(300, 400, a, b, [(0, .8), (1, .25), (1, 1), (0, 1)]); q.alpha_composite(c.rgba()); p.paste(q, (i*300, 0))
    d = ImageDraw.Draw(p)
    for x in (300, 600): d.rectangle((x-3, 0, x+2, 400), fill=INK)
    p.convert('RGB').save(OUT + '/skip_faces.png')
def make():
    WW, HH = 1800, 1125; g2 = Image.new('RGB', (WW*2, HH*2), hexc('#cfe7ea')); d = ImageDraw.Draw(g2); X = lambda *q: [v*2 for v in q]; GY = 1034
    d.rectangle(X(0, 1010, WW, HH), fill=hexc('#b5d3d8')); d.ellipse(X(196, GY-20, 800, GY+18), fill=hexc('#8fb4bd'))
    FR = dict(face=(1134, 208, 296, 372), big=(1452, 208, 310, 372), off=(898, 648, 404, 336), kick=(1322, 648, 440, 336))
    for x, y, w, h in FR.values(): d.polygon(X(x, y, x+w-22, y, x+w, y+22, x+w, y+h, x+22, y+h, x, y+h-22), fill=INK)
    chips = [('hair', 'Blonde'), ('skin', 'Fair skin'), ('coat', 'Ochre'), ('trou', 'Graphite'), ('line', 'Night'), ('cream', 'Cream'), ('pearl', 'Pearl'), ('red', 'Tomato'), ('amber', 'Amber'), ('fire', 'Star blue')]
    for i, (m, n) in enumerate(chips):
        x = 898 + i*87.4; d.rectangle(X(x, 1026, x+78, 1082), fill=INK); a_, b_ = (1, 2) if m != 'fire' else (2, 1); d.rectangle(X(x+5, 1031, x+73, 1077), fill=hexc(MATS[m][a_])); d.polygon(X(x+73, 1046, x+73, 1077, x+34, 1077), fill=hexc(MATS[m][b_]))
    sh = g2.resize((WW, HH), Image.LANCZOS).convert('RGBA')
    def panel(key, im, bg):
        x, y, w, h = FR[key]; w2, h2 = w-12, h-12; bg.alpha_composite(im); m = Image.new('L', (w2*4, h2*4)); ImageDraw.Draw(m).polygon([0, 0, (w2-19)*4, 0, w2*4, 76, w2*4, h2*4, 76, h2*4, 0, (h2-19)*4], fill=255); sh.paste(bg, (x+6, y+6), m.resize((w2, h2), Image.LANCZOS))
    im = hero_px(850, lw=.92); sh.alpha_composite(im, (118, GY-850)); print('hero', im.size)
    # in black, and small
    b = hero_px(300, lw=.36, black=INK, ss_=3, w=5); sh.alpha_composite(b, (898, 206))
    s = small(hero_px(640, lw=.95))
    for i, q in enumerate(s): sh.alpha_composite(q, (894+i*62, 512))
    # face
    k = 1.13; c = canvas(284, 360, k, -282*k, 32, 3, 1.0); portrait(c); panel('face', c.rgba(), bg_panel(284, 360, '#a9d3ea', '#8cc0e2', [(0, .75), (1, .2), (1, 1), (0, 1)]))
    # go big
    k = .288; cs = two(298, 360, k, 2, 50, .45, 3, n=3); gobig(cs); panel('big', merge(cs, 5), bg_panel(298, 360, '#2a3a86', '#1d2a68', [(0, .55), (1, .15), (1, 1), (0, 1)]))
    # boot off: speed streaks run with her
    st = [([(0, y), (l, y+.004), (0, y+.012)], '#ffffff') for y, l in ((.12, .42), (.22, .30), (.40, .20), (.93, .55), (.97, .38))]
    k = .357; cs = two(392, 324, k, 14, 10, .50, 3); run(cs); panel('off', merge(cs, 5), bg_panel(392, 324, '#d9ecf2', '#bfdde8', [(0, 1), (0, .86), (1, .80), (1, 1)], st))
    k = .394; cs = two(428, 324, k, 20, -12, .52, 3); kick(cs); panel('kick', merge(cs, 5), bg_panel(428, 324, '#f7e6bd', '#f0d594', [(0, .36), (1, .58), (1, .82), (0, .60)]))
    d = ImageDraw.Draw(sh); D = lambda k: ImageFont.truetype(FONT + 'SundertowDisplay.ttf', k); S = lambda k: ImageFont.truetype(FONT + 'Inter-SemiBold.otf', k)
    title = lambda t, x, y, k=30: d.text((x, y), t, font=D(k), fill=INK, anchor='ls'); note = lambda t, x, y, k=22, a='ls': d.text((x, y), t, font=S(k), fill=INK, anchor=a)
    title('SKIP', 62, 112, 88); note('The star thief. Hero, acrobat, light weight. Concept drawing, not a game model.', 64, 152, 26)
    title('IN BLACK', 898, 192); title('FACE', 1134, 192); title('GO BIG: THE BOOT', 1452, 192); title('BOOT OFF: FASTER', 898, 632); title('ROCKET HEEL', 1322, 632); note('64 px', 1072, 572, 20)
    note('The coat was a captain\'s. So was the ship. The boot chose her.', 64, 1082, 22); note('Kick it off and she is faster. The line brings it home.', 64, 1110, 22)
    for i, (m, n) in enumerate(chips): note(n, 898 + i*87.4 + 39, 1108, 19, 'ms')
    sh.convert('RGB').save(OUT + '/skip.png')
def cast_sheet():
    """The line-up with her in it. Uses art/concepts/v3/options_sheet.py as it is; only this run learns where the new figures stand."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import options_sheet as o; ex = lambda n: os.path.exists(f'{OUT}/{n}_figure.png')
    o.OPT['skip']['items'].append(dict(l='', n='', f='skip', crown=0, sole=640, foot=290, face=(0, 0, 1, 1)))
    if ex('high_five') and ex('humph'): o.OK = OUT + '/'
    o.cast('skip', 'qualm_b')
SETS = {
 'moon dust': ({'coat': ['#ffffff', '#dde3ef', '#9ca6c9', '#62689a', '#eaf6ff'], 'line': ['#b0506a', '#7a2540', '#551735', '#3a1029', '#c07a98'], 'cream': ['#9a9fc0', '#4d5274', '#363a5a', '#242644', '#8fb0d6'], 'hair': ['#ffe3c0', '#f0a964', '#b9653e', '#7a3a33', '#f0c8a8'], 'brow': ['#b06a40', '#8a4a2e', '#663426', '#472422'], 'line_h': ['#8c4429']*4, 'line_d': ['#4c211f']*4, 'red': ['#ffd09a', '#ff8a2a', '#c24f1e', '#7e2c20', '#ffc090'], 'line_y': ['#626a96']*4, 'map': ['#d98aa0']*4}, ('#38c8e8', '#1478b8')),
 'nova': ({'coat': ['#c9a8ff', '#8558cf', '#573394', '#371f64', '#b8a0f0'], 'line': ['#ffe48a', '#e8b32e', '#b0741f', '#6f421f', '#ffe6a0'], 'hair': ['#ffffff', '#f3ead6', '#bfa594', '#7d6470', '#f4f0f4'], 'brow': ['#a89080', '#80685c', '#5f4a48', '#42333a'], 'line_h': ['#94786e']*4, 'line_d': ['#46323c']*4, 'red': ['#fff0a0', '#ffc42e', '#c88018', '#80481c', '#ffe6a0'], 'line_y': ['#3d2370']*4, 'map': ['#8a5a1c']*4, 'fire': ['#ffffff', '#ffc8ee', '#f0409c', '#a81f74'], 'glow': ['#ffffff', '#ff9ad8', '#f0409c', '#a81f74']}, ('#ff5aa8', '#b02478')),
 'night shift': ({'coat': ['#8e93b4', '#4b4f6e', '#32354f', '#1f2036', '#8fb0d6'], 'line': ['#ffd672', '#f0a51e', '#b96a1a', '#77401f', '#ffe0a0'], 'trou': ['#ffffff', '#c6cbdd', '#8d93b5', '#5b5f8a', '#e2f0fa'], 'hair': ['#ffe9b0', '#dcb164', '#9a6a3c', '#603a2c', '#e0c8a0'], 'line_h': ['#6f4526']*4, 'line_d': ['#3f2220']*4, 'line_y': ['#171829']*4, 'line_t': ['#4b4f78']*4, 'map': ['#8a4a18']*4, 'red': ['#d8ffd0', '#58d67a', '#208a5a', '#145244', '#b0f0c0'], 'fire': ['#ffffff', '#c4ffd8', '#1fd488', '#0f8a64'], 'glow': ['#ffffff', '#7df5b4', '#1fd488', '#0f8a64']}, ('#ffb020', '#d8480c'))}
def sets():
    """The hero in all four suits, to check them. Goes to the work folder."""
    k = .60; cs = two(490, 640, k, -36, 26, .62, 2); hero(cs); p = Image.new('RGBA', (490*4, 640+90), hexc('#cfe7ea')); g0 = [list(q) for q in cs[0].glass]
    for i, (n, (m, v)) in enumerate([('first suit', ({}, None))] + list(SETS.items())):
        mm = {**MATS, **m}
        if v: cs[0].glass = [(g0[j][0], hexc(v[j]), g0[j][2]) for j in (0, 1)]
        im = cs[1].rgba(mm, w=0); im.alpha_composite(cs[0].rgba(mm)); p.alpha_composite(im, (i*490, 0)); s = small(im.crop(im.getbbox())); p.alpha_composite(s[0], (i*490+120, 650)); p.alpha_composite(s[1], (i*490+220, 650))
    p.convert('RGB').save(WORK + '/sets.png')
def bust(c, T, n=1, mood='sly'):
    b, t, f = STUDY[n] if n in STUDY else (hair_back, hair_tails, hair_front)
    b(c, T); c.part('-60,300! 40,240 80,300 170,290 210,230! 300,300 330,420! -110,420!', 'dark', r=20, T=T, **C); neck(c, T); face(c, T, mood)
    c.part('-10,230! -40,300 -60,420! 60,420! 90,330 50,270!', 'coat', r=12, T=T, **C); c.part('204,230! 180,290 160,420! 300,420! 270,290!', 'coat', r=12, T=T, **C); t(c, T); f(c, T)
def test(what):
    os.makedirs(WORK, exist_ok=True); sv = lambda im, n: on_paper(im).save(f'{WORK}/{n}.png')
    if what.startswith('study'):
        n = int(what[5:]); c = canvas(760, 760, 1, 0, 0, 2, lw=1.75); bust(c, M.at(220, 190, -7, 1.55), n); im = c.rgba(); b = on_paper(c.rgba(black=INK)); p = Image.new('RGB', (1140, 760), hexc('#cfe7ea')); p.paste(on_paper(im), (0, 0)); p.paste(b.resize((380, 380), 1), (760, 0))
        for k, x in ((48, 780), (24, 900), (12, 960)): p.paste(b.resize((k*2, k*2), 1), (x, 400))
        p.paste(on_paper(im).convert('L').resize((260, 260), 1), (870, 490)); p.save(f'{WORK}/study{n}.png')
    if what == 'faces':
        p = Image.new('RGB', (1500, 520), hexc('#cfe7ea'))
        for i, m in enumerate(('sly', 'attack', 'hit')): c = canvas(500, 520, 1, 0, 0, 2, lw=1.4); bust(c, M.at(150, 130, -9, 1.15), 0, m); p.paste(on_paper(c.rgba()), (i*500, 0))
        p.save(f'{WORK}/faces.png')
    if what in FIG:
        cs = [canvas(900 if what == 'hero' else 1150, 1060, 1, 0, 30, 2) for i in range(3 if what == 'gobig' else 2)]; FIG[what](cs); sv(merge(cs), what); b = on_paper(cs[0].rgba(black=INK)); b.resize((b.width//2, b.height//2), 1).save(f'{WORK}/{what}_black.png')
    if what.startswith('crop'):
        k = 2.4; x, y, w, h = dict(face=(280, -25, 290, 310), key=(560, 90, 230, 230), belt=(310, 380, 250, 230), chest=(290, 170, 260, 260), boot=(420, 590, 360, 340), near=(270, 600, 190, 330), arm=(220, 200, 230, 330), tail=(80, 400, 300, 400))[what[4:]]
        cs = [canvas(int(w*k), int(h*k), k, -x*k, -y*k, 2) for i in (0, 1)]; hero(cs); im = cs[1].rgba(w=0); im.alpha_composite(cs[0].rgba()); sv(im, what)
if __name__ == '__main__':
    if len(sys.argv) == 1: make(); figure(); faces()
    elif sys.argv[1] == 'test':
        for w in sys.argv[2:]: test(w)
    else:
        for w in sys.argv[1:]: dict(sheet=make, figure=figure, faces=faces, cast=cast_sheet, sets=sets)[w]()

"""Ink-and-tone engine for the second round of concept art (Skip). Pure code: numpy, scipy, PIL.
A canvas does not store colours but a material and a tone per pixel (0 light, 1 lit, 2 shade, 3 deep). So a part can throw a hard shadow on what lies below it,
and the same drawing can be shown in other colours, in grey or as one black shape. Volume: every shape is inflated from its outline, folds are ridges on that height,
and the light cuts the result into hard tones. The outer line is grown from the whole figure, inner lines from each part, so they always have different weight."""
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
        s.T = ID; s.G = None          # G = bend of the whole figure (points -> points), for the lean of the body
    def _px(s, pts, closed, T=None): c = curve(pts, closed) if isinstance(pts, (str, list)) else np.asarray(pts, float); q = (T or s.T)(c); return s.base(s.G(q) if s.G else q)
    def _box(s, xy, pad):
        x0, y0 = np.floor(xy.min(0)[:2]).astype(int) - pad; x1, y1 = np.ceil(xy.max(0)[:2]).astype(int) + pad
        return max(0, x0), max(0, y0), min(s.W, x1), min(s.H, y1)
    def _mask(s, xy, box):
        x0, y0, x1, y1 = box; im = Image.new('1', (max(1, x1-x0), max(1, y1-y0))); ImageDraw.Draw(im).polygon([(float(a)-x0, float(b)-y0) for a, b in xy[:, :2]], fill=1); return np.array(im, bool)
    def part(s, pts, mat, r=14, tilt=(0, 0), folds=(), sh=(), dk=(), lit=(), hi=(), w=2.6, cast=None, T=None, t1=.50, t2=.12, th=.965, rim=0, clip=None, open=(), flat=False, soft=1.6, hole=(), deep=True):
        """One solid shape. r = how far it rounds over at the edge (units). tilt = the plane leans (x: + turns to the right, y: + turns down). folds = [(line, width, height)].
        sh, dk, lit, hi = areas set to shade, deep, lit, highlight by hand. cast = (dx, dy) hard shadow on everything below. open = areas without the part's own line."""
        T = T or s.T; k = (s.base @ T).k; lw = s.lw; xy = s._px(pts, True, T); pad = int(w*lw*1.6) + 4 + (int(max(map(abs, cast))*s.sc) + 2 if cast else 0); box = s._box(xy, pad); x0, y0, x1, y1 = box
        if x1 - x0 < 3 or y1 - y0 < 3: return np.zeros((s.H, s.W), bool)
        m = s._mask(xy, box); sl = (slice(y0, y1), slice(x0, x1))
        poly = lambda q, closed=True: s._mask(s._px(q, closed, T), box)
        if getattr(s, 'close', 0): n_ = max(1, int(s.close*s.sc)); m = ndi.binary_closing(np.pad(m, n_), iterations=n_)[n_:-n_, n_:-n_]
        if s.G is not None: m = ndi.binary_fill_holes(m)          # a sharp bend can fold the edge over itself
        for q in hole: m &= ~poly(q)
        if clip is not None: m &= clip[sl]
        if not m.any(): return np.zeros((s.H, s.W), bool)          # nothing of it in the frame: the distance below would invent pixels
        if cast:
            dx, dy = int(cast[0]*s.sc), int(cast[1]*s.sc); c = np.zeros_like(m); H, W = m.shape
            if abs(dx) < W and abs(dy) < H: c[max(0, dy):H+min(0, dy), max(0, dx):W+min(0, dx)] = m[max(0, -dy):H-max(0, dy), max(0, -dx):W-max(0, dx)]
            c &= s.cov[sl] & (s.mat[sl] != 0); s.tone[sl][c] = np.maximum(s.tone[sl][c], 2)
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
        full = np.zeros((s.H, s.W), bool); full[sl] = m; return full
    def _mask_full(s, pts, T=None):
        return s._mask(s._px(pts, True, T), (0, 0, s.W, s.H))
    def fill(s, pts, mat, tone=1, clip=None, T=None):
        """Flat shape without line."""
        xy = s._px(pts, True, T); box = s._box(xy, 2); x0, y0, x1, y1 = box
        if x1 <= x0 or y1 <= y0: return
        m = s._mask(xy, box); sl = (slice(y0, y1), slice(x0, x1)); m = m & clip[sl] if clip is not None else m; s.mat[sl][m] = s.names.index(mat); s.tone[sl][m] = tone; s.cov[sl] |= m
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
        if cover: s.cov[sl] |= m
    def cord(s, pts, mat, width, w=2.6, cast=None, T=None, taper=None, **kw):
        """A round cord (lace, strap): an inked tube."""
        c = curve(pts, n=16); c = c.copy(); return s.part(stroke(c, width), mat, r=width*.5, w=w, cast=cast, T=T, soft=.6, **kw)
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
        if not black: rgb[s.cov] = col[s.mat[s.cov], s.tone[s.cov]]
        im = Image.fromarray(np.dstack([rgb, a.astype(np.uint8)*255]), 'RGBA'); pm = np.asarray(im, np.float32).reshape(s.h, s.ss, s.w, s.ss, 4); A = pm[..., 3:]/255; c = (pm[..., :3]*A).sum((1, 3)); al = A.sum((1, 3))
        return Image.fromarray(np.dstack([np.where(al > 0, c/np.maximum(al, 1e-6), np.array(line)), al/s.ss**2*255]).round().astype(np.uint8), 'RGBA')

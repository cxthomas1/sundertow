"""The shared modeller for game models that look like our drawings. How to use it: art/model/README.md. Example: art/model/high_five.py.
Shapes, taken from the concept sheets (art/concepts/v3/hf_render.py and qualm_b_render.py, our own code):
  loft()     rings along an axis            plate()   a curved plate with thickness      extrude()  a cut sheet with a bevel       ball()
  net()      smooth body from a distance function    blade()  a lock of hair, a strip of mantle       hull()  rock and broken glass     sheet()  cloth, two layers
Every shape is made as finely as in the drawing, its normals are taken there, and then rows and columns nobody would miss are left out (TOL).
Marks (band, patch, stripe, seam, channel, field) are cut INTO the triangles. So a colour border is an edge of the mesh and stays sharp at any size, and a line knows how far away it is.
Units: those of the drawing. Bones: local y up to the parent joint, z front, x his left."""
import math
import numpy as np
from scipy.interpolate import PchipInterpolator, CubicSpline

TOL = dict(p=.010, n=6.0)            # what may get lost when rows and columns are left out: distance in units, lean of a normal in degrees
EPS = .006                           # a cut this near to a corner goes through the corner
FAR = 90.0                           # "no line here"
CREASE, LINE, INK = 0, 1, 2          # the three kinds of lines: fold (bright where the light is), coloured line, ink
W0 = 1.7                             # line width 1.0 in the file = 1.7 pixels in the drawing (35 pixels per unit)

# ---------- vectors ----------
V = lambda *a: np.array(a, float)
def nrm(v): v = np.asarray(v, float); return v/np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)
def rot(ax, deg):
    x, y, z = nrm(ax); c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg)); k = 1-c
    return np.array([[c+x*x*k, x*y*k-z*s, x*z*k+y*s], [y*x*k+z*s, c+y*y*k, y*z*k-x*s], [z*x*k-y*s, z*y*k+x*s, c+z*z*k]])
def ypr(yaw=0, pitch=0, roll=0): return rot((0, 1, 0), yaw) @ rot((1, 0, 0), pitch) @ rot((0, 0, 1), roll)
def frame(y, z):
    """Rotation whose local y is y and whose local z is as near to z as possible."""
    y = nrm(y); x = nrm(np.cross(y, z)); return np.stack([x, y, np.cross(x, y)], 1)

# ---------- a part ----------
class Part:
    """v places, n normals for the light, a = [u, v, distance to the four edges of a plate, 2 free numbers for a field], t triangles, g smooth area and m material per triangle, fl = welded edge -> (kind, width)."""
    def __init__(s, name): s.name = name; s.bone = 'root'; s.tag = 'body'; s.v = []; s.n = []; s.a = []; s.t = []; s.g = []; s.m = []; s.n0 = 0; s.ng = 0; s.marks = []; s.fl = {}; s.skin = None; s.ink = 1.0; s.hn = None; s.mirrored = False; s.lines = True
    def add(s, P, N, A, T, mat):
        A = np.asarray(A, float); A = np.concatenate([A, np.full((len(A), 8-A.shape[1]), FAR)], 1) if A.shape[1] < 8 else A
        s.v.append(np.asarray(P, float)); s.n.append(np.asarray(N, float)); s.a.append(A); s.t.append(np.asarray(T, int)+s.n0); s.g.append(np.full(len(T), s.ng)); s.m += [mat]*len(T); s.n0 += len(P); s.ng += 1
    def grid(s, P, uv, e=None, flip=False, mat=None, rows=None, cols=None):
        """P (r, c, 3): one smooth area. e (r, c, 4) = distance to the four edges. rows, cols: which lines stay"""
        r, c = P.shape[:2]; N = grid_normals(P, flip); rows = np.arange(r) if rows is None else np.asarray(rows); cols = np.arange(c) if cols is None else np.asarray(cols); ix = np.ix_(rows, cols)
        e = np.full((r, c, 4), FAR) if e is None else e; R, C = len(rows), len(cols); i = np.arange(R*C).reshape(R, C); a, b, d, f = i[:-1, :-1], i[:-1, 1:], i[1:, :-1], i[1:, 1:]; Q = P[ix]
        # the shorter diagonal of every field
        alt = np.linalg.norm(Q[:-1, 1:]-Q[1:, :-1], axis=-1) < np.linalg.norm(Q[:-1, :-1]-Q[1:, 1:], axis=-1)-1e-9
        t = np.where(alt[..., None, None], np.stack([np.stack([a, b, d], -1), np.stack([b, f, d], -1)], -2), np.stack([np.stack([a, b, f], -1), np.stack([a, f, d], -1)], -2)).reshape(-1, 3)
        s.add(Q.reshape(-1, 3), N[ix].reshape(-1, 3), np.concatenate([uv[ix], e[ix]], -1).reshape(R*C, -1), t[:, ::-1] if flip else t, mat)
    def fan(s, P, flip=False, mat=None, tri=None, a=(0, 0)):
        """A flat face from an outline (round its middle, or given triangles)."""
        P = np.asarray(P, float); n = len(P); t = np.array(ears3(P) if tri is None else tri); t = t[:, ::-1] if flip else t; N = nrm(np.cross(P[t[:, 1]]-P[t[:, 0]], P[t[:, 2]]-P[t[:, 0]]).sum(0)); s.add(P, np.tile(N, (n, 1)), np.tile(np.array(a, float), (n, 1)), t, mat)
    def done(s, mat):
        s.v = np.concatenate(s.v); s.n = np.concatenate(s.n); s.a = np.concatenate(s.a); s.t = np.concatenate(s.t); s.g = np.concatenate(s.g); s.m = np.array([m or mat for m in s.m], object); s.mat = mat
        k = np.linalg.norm(np.cross(s.v[s.t[:, 1]]-s.v[s.t[:, 0]], s.v[s.t[:, 2]]-s.v[s.t[:, 0]]), axis=1) > 1e-9; s.t, s.g, s.m = s.t[k], s.g[k], s.m[k]; return s
    def moved(s, R=None, t=(0, 0, 0), sc=(1, 1, 1)):
        """sc with one negative number mirrors"""
        q = copy(s); sc = np.array(np.broadcast_to(sc, (3,)), float); R = np.eye(3) if R is None else np.asarray(R); q.v = (s.v*sc) @ R.T+np.array(t, float); q.n = nrm(s.n/sc) @ R.T; q.hn = None if s.hn is None else nrm(s.hn/sc) @ R.T
        if np.prod(sc) < 0: q.t = s.t[:, ::-1].copy()
        q.lm = _then(s, R, t, sc) if s.marks else None; return q      # a border keeps its share of the plate: distances to the edge do not grow with sc
def _then(s, R, t, sc):
    """marks are given in the space in which the part was drawn: way back from where it is now"""
    old = getattr(s, 'lm', None); R, t = R.copy(), np.array(t, float); f = lambda p: ((p-t) @ R)/sc
    return f if old is None else (lambda p: old(f(p)))
def copy(s): q = Part(s.name); q.__dict__.update(s.__dict__); q.marks = list(s.marks); q.fl = dict(s.fl); return q
def mirror(s, name=None): q = s.moved(sc=(-1, 1, 1)); q.name = name or s.name; q.mirrored = not s.mirrored; return q
def local(s): f = getattr(s, 'lm', None); return s.v if f is None else f(s.v)
def rename(p, name): p.name = name; return p
def put(p, bone, tag=None): p.bone = bone; p.tag = tag or p.tag; return p
def deco(p, *d): p.marks += list(d); return p
def fix(p):
    """The part as it lies now is the space for the marks that follow."""
    p.lm = None; return p

def grid_normals(P, flip):
    r, c = P.shape[:2]; i = np.arange(r*c).reshape(r, c); a, b, d, f = i[:-1, :-1], i[:-1, 1:], i[1:, :-1], i[1:, 1:]; t = np.concatenate([np.stack([a, b, f], -1).reshape(-1, 3), np.stack([a, f, d], -1).reshape(-1, 3)]); v = P.reshape(-1, 3)
    fn = np.cross(v[t[:, 1]]-v[t[:, 0]], v[t[:, 2]]-v[t[:, 0]]); n = np.zeros_like(v)
    for j in range(3): np.add.at(n, t[:, j], fn)
    return nrm(n).reshape(r, c, 3)*(-1 if flip else 1)
def keep(P, Ns, must, tol=None):
    """Which rows of P (r, c, 3) have to stay. must: rows that stay anyway; Ns: list of (first row, last row, normals) for each run between them"""
    tol = tol or TOL; out = [0]; cn = math.cos(math.radians(tol['n'])); must = sorted(set(must))
    for a, b in zip(must[:-1], must[1:]):
        N = np.concatenate([n for f, l, n in Ns if f <= a and l >= b], 1) if any(f <= a and l >= b for f, l, _ in Ns) else None; f0 = next((f for f, l, _ in Ns if f <= a and l >= b), 0); i = a
        while i < b:
            j = b
            while j > i+1:
                t = ((np.arange(i+1, j)-i)/(j-i))[:, None, None]; x = P[i][None]*(1-t)+P[j][None]*t
                # along the row the points may slide: only what is left over across the line i..j counts
                d = P[i+1:j]-x; ax = nrm(P[j]-P[i])[None]; d = d-ax*(d*ax).sum(-1, keepdims=True); ok = np.linalg.norm(d, axis=-1).max() < tol['p']
                if ok and N is not None: ok = ((nrm(N[i-f0][None]*(1-t)+N[j-f0][None]*t))*N[i+1-f0:j-f0]).sum(-1).min() > cn
                if ok: break
                j -= 1
            out.append(j); i = j
    return out
def _sp(t, P, x): return PchipInterpolator(t, P, axis=0)(x) if len(t) > 2 else P[0] + (P[1]-P[0])*((x-t[0])/(t[1]-t[0])).reshape((-1,) + (1,)*(P.ndim-1))
def _groups(M, sharp):
    sh = sorted(sharp); return [(sh[k], (sh[(k+1) % len(sh)]-sh[k]-1) % M + 1) for k in range(len(sh))] if sh else [(0, M)]
def loft(name, rings, sharp='all', hard=(), sub=4, seg=6, bulge=0.0, caps=(1, 1), mat='cobalt', capmat=None):
    """rings: list of (M,3) corner outlines. sharp: corners that keep an edge ('all' or indices). hard: rings that keep an edge. bulge: number or list per side, how round a side is. uv: u round, v = number of the ring."""
    s = Part(name); R = np.array(rings, float); n, M = R.shape[:2]; sharp = range(M) if sharp == 'all' else sharp; bl = np.broadcast_to(np.asarray(bulge, float), (M,))
    cen = R.mean(1, keepdims=True); nx = np.roll(R, -1, 1); ed = nx-R; ax = nrm(np.gradient(cen[:, 0], axis=0)) if n > 1 else None
    out = nrm(np.cross(ed, ax[:, None, :])); mid = (R+nx)/2-cen; out *= np.sign((out*mid).sum(-1, keepdims=True)+1e-12); L = np.linalg.norm(ed, axis=-1, keepdims=True)
    tt = np.linspace(0, 1, sub+1); S = R[:, :, None]+ed[:, :, None]*tt[None, None, :, None]+(out*L)[:, :, None]*(4*tt*(1-tt))[None, None, :, None]*bl[None, :, None, None]   # n,M,sub+1,3
    dist = np.concatenate([[0], np.cumsum(np.maximum(np.linalg.norm(np.diff(cen[:, 0], axis=0), axis=-1), 1e-4))]); hd = [0]+[h for h in sorted(hard) if 0 < h < n-1]+[n-1]; gr = _groups(M, sharp); runs = []
    for a, b in zip(hd[:-1], hd[1:]):
        x = np.concatenate([np.linspace(dist[k], dist[k+1], seg+1)[(0 if k == a else 1):] for k in range(a, b)]); vv = np.interp(x, dist, np.arange(n)); parts = []
        for c0, ln in gr:
            col = np.concatenate([S[:, (c0+j) % M, (0 if j == 0 else 1):] for j in range(ln)], 1); uu = np.concatenate([(c0+j+tt[(0 if j == 0 else 1):])/M for j in range(ln)]); P = _sp(dist[a:b+1], col[a:b+1], x); parts.append((c0, uu, P, grid_normals(P, False)))
        runs.append((x, vv, parts))
    # columns: the same in all runs, so that rings and caps fit
    kc = []
    for g, (c0, ln) in enumerate(gr): P = np.concatenate([r[2][g][2] for r in runs]); N = np.concatenate([r[2][g][3] for r in runs]); kc.append(keep(P.transpose(1, 0, 2), [(0, P.shape[1]-1, N.transpose(1, 0, 2))], [0, P.shape[1]-1]))
    for x, vv, parts in runs:
        kr = keep(np.concatenate([p[2] for p in parts], 1), [(0, len(x)-1, np.concatenate([p[3] for p in parts], 1))], [0, len(x)-1])
        for g, (c0, uu, P, N) in enumerate(parts): r, c = P.shape[:2]; s.grid(P, np.stack([np.tile(uu, (r, 1)), np.tile(vv[:, None], (1, c))], -1), rows=kr, cols=kc[g])
    for k, on in ((0, caps[0]), (n-1, caps[1])):
        if on: ring = np.concatenate([np.concatenate([S[k, (c0+j) % M, (0 if j == 0 else 1):] for j in range(ln)])[kc[g]][:-1] for g, (c0, ln) in enumerate(gr)]); s.fan(ring, mat=capmat, a=(0, k))
    s.done(mat); _outward(s, cen[:, 0]); return s
def _outward(s, cen):
    """turn every smooth area so that it looks away from the middle line"""
    for g in range(s.ng):
        m = s.g == g
        if not m.any(): continue
        T = s.t[m]; a, b, c = s.v[T[:, 0]], s.v[T[:, 1]], s.v[T[:, 2]]; N = np.cross(b-a, c-a); q = (a+b+c)/3; k = np.argmin(((q[:, None]-cen[None])**2).sum(-1), 1); d = q-cen[k]
        if len(cen) > 1:
            ax = nrm(cen[-1]-cen[0])
            if abs((nrm(N.sum(0))*ax).sum()) > .8 and np.allclose(nrm(N), nrm(N.sum(0)), atol=.02): d = np.tile(q.mean(0)-cen.mean(0), (len(q), 1))
        if (N*d).sum() < 0: s.t[m] = T[:, ::-1]
        u = np.unique(s.t[m]); T = s.t[m]; F = np.cross(s.v[T[:, 1]]-s.v[T[:, 0]], s.v[T[:, 2]]-s.v[T[:, 0]])
        if (s.n[T].sum(1)*F).sum() < 0: s.n[u] *= -1
def ball(name, c, r, mat='night', n=12, m=8):
    r = np.broadcast_to(np.asarray(r, float), (3,)); s = Part(name); u = np.linspace(0, 2*np.pi, n+1); v = np.linspace(-np.pi/2, np.pi/2, m+1); U, W = np.meshgrid(u, v); D = np.stack([np.cos(W)*np.sin(U), np.sin(W), np.cos(W)*np.cos(U)], -1); P = D*r+np.array(c, float); i = np.arange((m+1)*(n+1)).reshape(m+1, n+1); a, b, d, f = i[:-1, :-1], i[:-1, 1:], i[1:, :-1], i[1:, 1:]
    s.add(P.reshape(-1, 3), nrm(D/r).reshape(-1, 3), np.stack([U/(2*np.pi), W], -1).reshape(-1, 2), np.concatenate([np.stack([a, b, f], -1).reshape(-1, 3), np.stack([a, f, d], -1).reshape(-1, 3)]), None); return s.done(mat)
def plate(name, rows, th=.14, sharpc=(), sharpr=(), ku=5, kv=5, mat='cobalt', inner='night', out=(0, 0, 1), away=None, rim=None, back=True):
    """rows (R, C, 3) control points -> curved plate. sharpc / sharpr: creases. out: a direction the outside looks to, or away: a point it looks away from. back=False: no inner side (when nobody can ever see it)."""
    s = Part(name); P = np.array(rows, float)
    def dense(P, sh, k):
        n = len(P); h = [0]+[x for x in sorted(sh) if 0 < x < n-1]+[n-1]; o = []; gi = []
        for a, b in zip(h[:-1], h[1:]): x = np.linspace(a, b, (b-a)*k+1); o.append(_sp(np.arange(a, b+1), P[a:b+1], x)[(0 if a == 0 else 1):]); gi.append(sum(map(len, o))-1)
        return np.concatenate(o), [0]+gi
    D, gr = dense(P, sharpr, kv); D = D.transpose(1, 0, 2); D, gc = dense(D, sharpc, ku); D = D.transpose(1, 0, 2); r, c = D.shape[:2]
    du = np.gradient(D, axis=1); dv = np.gradient(D, axis=0); N = nrm(np.cross(du, dv)); ref = (D-np.array(away, float)) if away is not None else np.broadcast_to(np.array(out, float), D.shape); flip = (N*ref).sum() < 0; N = -N if flip else N
    lu = np.concatenate([np.zeros((r, 1)), np.cumsum(np.linalg.norm(np.diff(D, axis=1), axis=-1), 1)], 1); lv = np.concatenate([np.zeros((1, c)), np.cumsum(np.linalg.norm(np.diff(D, axis=0), axis=-1), 0)], 0)
    e = np.stack([lu, lu[:, -1:]-lu, lv, lv[-1:]-lv], -1); uv = np.stack(np.meshgrid(np.linspace(0, 1, c), np.linspace(0, 1, r)), -1); I = D-N*th; bands = list(zip(gr[:-1], gr[1:])); cols = list(zip(gc[:-1], gc[1:]))
    G = {(a, f): grid_normals(D[a:b+1, f:g+1], flip) for a, b in bands for f, g in cols}
    kr = keep(D, [(a, b, np.concatenate([G[a, f] for f, _ in cols], 1)) for a, b in bands], gr); kc = keep(D.transpose(1, 0, 2), [(f, g, np.concatenate([G[a, f] for a, _ in bands]).transpose(1, 0, 2)) for f, g in cols], gc); kr, kc = np.array(kr), np.array(kc)
    for a, b in bands:
        for f, g in cols: q = np.s_[a:b+1, f:g+1]; s.grid(D[q], uv[q], e[q], flip, rows=kr[(kr >= a) & (kr <= b)]-a, cols=kc[(kc >= f) & (kc <= g)]-f)
    if th > 0:
        if back: s.grid(I, uv, None, not flip, mat=inner, rows=kr, cols=kc)
        for E, F, u, k in ((D[0], I[0], uv[0], kc), (D[-1], I[-1], uv[-1], kc), (D[:, 0], I[:, 0], uv[:, 0], kr), (D[:, -1], I[:, -1], uv[:, -1], kr)):
            Q = np.stack([E, F]); n = np.cross(Q[0, 1:]-Q[0, :-1], Q[1, :-1]-Q[0, :-1]).sum(0); s.grid(Q, np.stack([u, u]), None, (n*(Q.mean((0, 1))-D.mean((0, 1)))).sum() < 0, mat=rim, cols=k)
    return s.done(mat)
def ears(P):
    """triangles of a simple outline in the plane"""
    P = np.asarray(P, float); idx = list(range(len(P))); cr = lambda a, b, c: (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
    if area2(P) < 0: idx.reverse()
    out = []
    while len(idx) > 3:
        for k in range(len(idx)):
            a, b, c = idx[k-1], idx[k], idx[(k+1) % len(idx)]
            if cr(P[a], P[b], P[c]) <= 1e-12: continue
            if any(cr(P[a], P[b], P[j]) >= 0 and cr(P[b], P[c], P[j]) >= 0 and cr(P[c], P[a], P[j]) >= 0 for j in idx if j not in (a, b, c)): continue
            out.append((a, b, c)); idx.pop(k); break
        else: break
    out.append(tuple(idx[:3])); return out
def ears3(P):
    """the same for a flat outline in space, wound the way the outline runs"""
    n = np.cross(P-P.mean(0), np.roll(P, -1, 0)-P.mean(0)).sum(0); n = nrm(n); x = nrm(P[1]-P[0]); x = nrm(x-n*(x@n)); y = np.cross(n, x); return ears(np.stack([P@x, P@y], 1))
def area2(P): P = np.asarray(P, float); Q = np.roll(P, -1, 0); return float((P[:, 0]*Q[:, 1]-Q[:, 0]*P[:, 1]).sum())
def inset(P, d):
    P = np.asarray(P, float); s = 1 if area2(P) > 0 else -1; a, b = nrm(P-np.roll(P, 1, 0)), nrm(np.roll(P, -1, 0)-P); na, nb = np.stack([-a[:, 1], a[:, 0]], 1)*s, np.stack([-b[:, 1], b[:, 0]], 1)*s; m = nrm(na+nb); return P+m*(d/np.maximum((m*na).sum(1), .35))[:, None]
def extrude(name, poly, half, bevel=.1, mat='cobalt', edge=None, core=None, zf=None):
    """A flat piece in the x-y plane, z from -half to half, bevelled on both sides. zf(points) makes it thinner in places."""
    s = Part(name); P = np.asarray(poly, float); P = P if area2(P) > 0 else P[::-1]; Q = inset(P, bevel) if bevel else P; T = ears(Q); f = zf or (lambda q: np.ones(len(q))); n = len(P); lay = lambda q, z: np.concatenate([q, (z*f(q))[:, None]], 1); rim = half*.25 if bevel else half
    s.fan(lay(Q, half), tri=T, mat=core); s.fan(lay(Q, -half), tri=T, flip=True, mat=core)
    for i in range(n):
        q = [i, (i+1) % n]; strip = lambda A, B: s.grid(np.stack([A, B]), np.zeros((2, 2, 2)), None, True, mat=edge)
        if bevel: strip(lay(Q[q], half), lay(P[q], rim)); strip(lay(P[q], rim), lay(P[q], -rim)); strip(lay(P[q], -rim), lay(Q[q], -half))
        else: strip(lay(P[q], half), lay(P[q], -half))
    s.done(mat)
    for g in range(2, s.ng):  # the sides look outwards
        m = s.g == g; T = s.t[m]; e = P[(((g-2)//(3 if bevel else 1))+1) % n]-P[(g-2)//(3 if bevel else 1)]; F = np.cross(s.v[T[:, 1]]-s.v[T[:, 0]], s.v[T[:, 2]]-s.v[T[:, 0]]).sum(0)
        if F[0]*e[1]-F[1]*e[0] < 0: s.t[m] = T[:, ::-1]; F = -F
        u = np.unique(T); s.n[u] = nrm(F)
    return s
# ring outlines, seen from above: x to the side, z to the front; y = height
def oct8(y, w, d, c=.3, cx=0, cz=0, tilt=0, cf=None):
    """a box with cut corners; w, d = half size; c = cut (part of the smaller half); tilt = the ring leans, front higher"""
    k = c*min(w, d); f = k if cf is None else cf*min(w, d); p = [(-w+f, d), (w-f, d), (w, d-f), (w, -d+k), (w-k, -d), (-w+k, -d), (-w, -d+k), (-w, d-f)]; return np.array([(x+cx, y+tilt*z, z+cz) for x, z in p])
def keel(y, w, df, db, sx=.62, sz=.62, bx=.6, cx=0, cz=0, tilt=0, mid=0.0):
    """a body with a ridge in front: ridge, front planes, sides, back"""
    p = [(0, df), (w*sx, df*sz), (w, mid), (w*bx, -db*.85), (0, -db), (-w*bx, -db*.85), (-w, mid), (-w*sx, df*sz)]; return np.array([(x+cx, y+tilt*z, z+cz) for x, z in p])
def round_(y, w, d, n=20, cx=0, cz=0, tilt=0): a = np.linspace(0, 2*np.pi, n, endpoint=False); return np.array([(w*math.sin(t)+cx, y+tilt*d*math.cos(t), d*math.cos(t)+cz) for t in a])

# ---------- soft and broken shapes ----------
def curve(P, n):
    """Even points on a smooth curve through P (any number of columns)."""
    P = np.asarray(P, float); d = np.concatenate([[0], np.cumsum(np.maximum(np.linalg.norm(np.diff(P[:, :3], axis=0), axis=1), 1e-3)**.6)]); f = CubicSpline(d, P[:, :3], bc_type='natural'); g = PchipInterpolator(d, P[:, 3:]) if P.shape[1] > 3 else None
    x = np.linspace(0, d[-1], n*6); q = f(x); l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]); y = np.interp(np.linspace(0, l[-1], n), l, x); return (f(y), g(y)) if g is not None else f(y)
def blade(name, P, face, th=.35, ridge=.5, n=44, mat='hair', tw=0, back=None, sec=None, ku=4):
    """A strip along a curve. P: (x, y, z, half width). face: direction (or directions along the strip) its broad side looks to. th: thickness as a share of the width. ridge: where the ridge lies across (-1..1). One crease on each side: the ridge."""
    C, w = curve(P, n); w = w[:, 0]; T = nrm(np.gradient(C, axis=0)); F = np.asarray(face, float); F = np.tile(F, (n, 1)) if F.ndim == 1 else _sp(np.linspace(0, 1, len(F)), F, np.linspace(0, 1, n)); B = nrm(np.cross(T, F)); N = nrm(np.cross(B, T))
    if tw: a = np.radians(np.linspace(0, tw, n))[:, None]; B, N = B*np.cos(a)+N*np.sin(a), N*np.cos(a)-B*np.sin(a)
    s = Part(name); v = np.linspace(0, 1, n); sec = sec or [(-1, 0), (-.55, .62), (ridge, 1), (.62, .55), (1, 0)]; sec = sorted(sec); x = np.array(sec, float); r = max(range(len(x)), key=lambda i: x[i, 1]); gs = []
    for sg in (1, -1):
        for a, b in ((0, r), (r, len(x)-1)):
            U = np.concatenate([np.linspace(x[i, 0], x[i+1, 0], ku+1)[(0 if i == a else 1):] for i in range(a, b)]); Z = np.interp(U, x[:, 0], x[:, 1]); gs.append((sg, U, C[:, None]+B[:, None]*(w[:, None]*U[None])[..., None]+N[:, None]*(sg*th*w[:, None]*Z[None])[..., None]))
    kr = keep(np.concatenate([g[2] for g in gs], 1), [(0, n-1, np.concatenate([grid_normals(g[2], False) for g in gs], 1))], [0, n-1])
    for sg, U, G in gs: kc = keep(G.transpose(1, 0, 2), [(0, len(U)-1, grid_normals(G, False).transpose(1, 0, 2))], [0, len(U)-1]); e = np.full(G.shape[:2]+(4,), FAR); e[..., 0] = (1-np.abs(U))[None]*w[:, None]; s.grid(G, np.stack([np.tile((U+1)/2, (n, 1)), np.tile(v[:, None], (1, len(U)))], -1), e, sg < 0, mat=back if (sg < 0 and back) else None, rows=kr, cols=kc)
    s.done(mat); _outward(s, C); return s
def hull(name, P, mat='glass', tol=.985):
    """Broken glass and rock: the convex hull of some points. Faces that lie almost in one plane count as one."""
    from scipy.spatial import ConvexHull
    P = np.asarray(P, float); H = ConvexHull(P); T = H.simplices.copy(); N = H.equations[:, :3]; g = np.full(len(T), -1); k = 0
    for i, t in enumerate(T):
        if np.cross(P[t[1]]-P[t[0]], P[t[2]]-P[t[0]]) @ N[i] < 0: T[i] = t[::-1]
    for i in range(len(T)):
        if g[i] < 0:
            st = [i]; g[i] = k
            while st:
                for r in H.neighbors[st.pop()]:
                    if g[r] < 0 and N[r] @ N[i] > tol: g[r] = k; st.append(r)
            k += 1
    s = Part(name)
    for j in range(k): t = T[g == j]; u, ix = np.unique(t, return_inverse=True); s.add(P[u], np.tile(nrm(N[g == j].mean(0)), (len(u), 1)), np.zeros((len(u), 2)), ix.reshape(-1, 3), None)
    return s.done(mat)
def cap(p, a, b, ra, rb): a, b = np.asarray(a, float), np.asarray(b, float); d = b-a; q = p-a; h = np.clip((q @ d)/(d @ d), 0, 1); return np.linalg.norm(q-h[..., None]*d, axis=-1)-(ra+(rb-ra)*h)
def ell(p, c, r, R=None): q = p-np.asarray(c, float); q = q @ R if R is not None else q; r = np.asarray(r, float); k = np.linalg.norm(q/r, axis=-1); m = np.linalg.norm(q/r**2, axis=-1); return k*(k-1)/np.maximum(m, 1e-6)
def smin(a, b, k): h = np.maximum(k-np.abs(a-b), 0)/k; return np.minimum(a, b)-h*h*k*.25
def smax(a, b, k): return -smin(-a, -b, k)
def net(name, f, lo, hi, h=.06, mat='suit', tris=None):
    """Surface nets: the zero surface of f(points (n, 3)) inside a box, as one smooth part with true normals. tris: collapse edges until so many triangles are left (reduce())."""
    lo, hi = np.array(lo, float), np.array(hi, float); n = np.ceil((hi-lo)/h).astype(int)+1; cs = 4; m = (n+cs-2)//cs+1; F = np.full(n, 1e3, np.float32); G = np.stack(np.meshgrid(*[lo[k]+h*cs*(np.arange(m[k]-1)+.5) for k in range(3)], indexing='ij'), -1).reshape(-1, 3); val = f(G); o = np.stack(np.meshgrid(*[np.arange(cs+1)]*3, indexing='ij'), -1).reshape(-1, 3)
    for sel, near in ((val <= -h*cs*1.55, False), (np.abs(val) < h*cs*1.55, True)):
        b = np.stack(np.unravel_index(np.nonzero(sel)[0], m-1), 1); I = (b[:, None]*cs+o[None]).reshape(-1, 3); I = I[(I < n).all(1)]
        if not near: F[I[:, 0], I[:, 1], I[:, 2]] = -1e3; continue
        k = np.unique(I[:, 0]*n[1]*n[2]+I[:, 1]*n[2]+I[:, 2]); I = np.stack(np.unravel_index(k, n), 1); F[I[:, 0], I[:, 1], I[:, 2]] = np.concatenate([f(lo+h*q) for q in np.array_split(I, max(1, len(I)//400000))])
    S = F < 0; c = np.zeros(n-1, np.int8)
    for d in o[(o <= 1).all(1)]: c += S[d[0]:n[0]-1+d[0], d[1]:n[1]-1+d[1], d[2]:n[2]-1+d[2]]
    A = np.stack(np.nonzero((c > 0) & (c < 8)), 1); idx = np.full(n-1, -1, np.int64); idx[A[:, 0], A[:, 1], A[:, 2]] = np.arange(len(A)); P = np.zeros((len(A), 3)); W = np.zeros(len(A)); E = np.eye(3, dtype=int)
    for a in range(3):
        for u in (0, 1):
            for w in (0, 1): b, d = [q for q in range(3) if q != a]; p0 = A+u*E[b]+w*E[d]; p1 = p0+E[a]; f0, f1 = F[tuple(p0.T)], F[tuple(p1.T)]; x = (f0 < 0) != (f1 < 0); t = np.where(x, f0/np.where(x, f0-f1, 1), 0); P[x] += p0[x]+t[x, None]*E[a]; W[x] += 1
    P = lo+h*P/np.maximum(W, 1)[:, None]; grad = lambda P: np.stack([f(P+h*.35*E[k])-f(P-h*.35*E[k]) for k in range(3)], 1)/(h*.7)
    for _ in range(2): g = grad(P); P -= np.clip(f(P), -h, h)[:, None]*g/np.maximum((g*g).sum(1), .2)[:, None]
    T = []
    for a in range(3):
        b, d = (a+1) % 3, (a+2) % 3; s0 = [slice(None)]*3; s1 = [slice(None)]*3; s0[a] = slice(0, -1); s1[a] = slice(1, None); x0, x1 = S[tuple(s0)], S[tuple(s1)]; e = np.stack(np.nonzero(x0 != x1), 1); e = e[(e[:, b] > 0) & (e[:, d] > 0) & (e[:, b] < n[b]-1) & (e[:, d] < n[d]-1)]; pos = x0[tuple(e.T)]
        Q = np.stack([idx[tuple((e-u*E[b]-w*E[d]).T)] for u, w in ((1, 1), (0, 1), (0, 0), (1, 0))], 1); Q = np.where(pos[:, None], Q, Q[:, ::-1]); Q = Q[(Q >= 0).all(1)]; T += [Q[:, [0, 1, 2]], Q[:, [0, 2, 3]]]
    T = np.concatenate(T)
    if tris and len(T) > tris: P, T = reduce(P, T, tris)
    s = Part(name); s.add(P, nrm(grad(P)), np.zeros((len(P), 2)), T, None); return s.done(mat)
def reduce(P, T, want):
    """Edge collapse with error quadrics, own code. For smooth bodies out of net(). -> places, triangles"""
    import heapq
    P = P.copy(); n = len(P); Q = np.zeros((n, 4, 4)); a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]; N = np.cross(b-a, c-a); ar = np.linalg.norm(N, axis=1); N = N/np.maximum(ar, 1e-12)[:, None]; pl = np.concatenate([N, -(N*a).sum(1)[:, None]], 1); K = pl[:, :, None]*pl[:, None, :]*ar[:, None, None]
    for j in range(3): np.add.at(Q, T[:, j], K)
    near = [set() for _ in range(n)]; tri = {i: list(t) for i, t in enumerate(T.tolist())}
    for i, t in tri.items():
        for v in t: near[v].add(i)
    ver = [0]*n; heap = []
    def cost(u, v):
        q = Q[u]+Q[v]; best = None
        for p in (P[u], P[v], (P[u]+P[v])/2): x = np.append(p, 1); e = float(x @ q @ x)+1e-7*float(((P[u]-P[v])**2).sum()); best = (e, tuple(p)) if best is None or e < best[0] else best
        return best
    def push(u, v): e, p = cost(u, v); heapq.heappush(heap, (e, u, v, ver[u], ver[v], p))
    for u, v in {(min(x, y), max(x, y)) for t in tri.values() for x, y in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0]))}: push(u, v)
    left = len(tri)
    while left > want and heap:
        e, u, v, a_, b_, p = heapq.heappop(heap)
        if ver[u] != a_ or ver[v] != b_: continue
        both = near[u] & near[v]; ru = {x for i in near[u] for x in tri[i]}-{u}; rv = {x for i in near[v] for x in tri[i]}-{v}
        if len((ru & rv)) != 2: continue
        p = np.array(p); bad = False
        for w in (u, v):
            for i in near[w]-both:
                t = tri[i]; o = np.cross(P[t[1]]-P[t[0]], P[t[2]]-P[t[0]]); q = [p if x == w else P[x] for x in t]; m = np.cross(q[1]-q[0], q[2]-q[0])
                if (o @ m) < .25*np.linalg.norm(o)*np.linalg.norm(m)+1e-14: bad = True; break
            if bad: break
        if bad: continue
        P[u] = p; Q[u] = Q[u]+Q[v]; ver[u] += 1; ver[v] = -1
        for i in both:
            for x in tri[i]: near[x].discard(i)
            del tri[i]; left -= 1
        for i in list(near[v]): tri[i] = [u if x == v else x for x in tri[i]]; near[u].add(i)
        near[v] = set()
        for x in {x for i in near[u] for x in tri[i]}-{u}: push(min(u, x), max(u, x))
    T = np.array(list(tri.values())); u, ix = np.unique(T, return_inverse=True); return P[u], ix.reshape(-1, 3)
def sheet(name, P, th=.03, mat='cloth', back='lining', edge=.30, emat='cream', tol=None, out=None):
    """Cloth from a grid of points (rows from top to hem, columns across): two layers th apart, closed at the free edges, with a border. The outside looks to the side of the smooth normals (out: turn it if needed)."""
    s = Part(name); r, c = P.shape[:2]; N = grid_normals(P, False); flip = out is not None and (N*np.array(out, float)).sum() < 0; N = -N if flip else N
    lu = np.concatenate([np.zeros((r, 1)), np.cumsum(np.linalg.norm(np.diff(P, axis=1), axis=-1), 1)], 1); lv = np.concatenate([np.zeros((1, c)), np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=-1), 0)], 0); e = np.stack([lu, lu[:, -1:]-lu, lv+(9 if edge else 0), lv[-1:]-lv], -1); u, v = np.meshgrid(np.linspace(0, 1, c), np.linspace(0, 1, r)); uv = np.stack([u, v], -1)
    kr = keep(P, [(0, r-1, N)], [0, r-1], tol); kc = keep(P.transpose(1, 0, 2), [(0, c-1, N.transpose(1, 0, 2))], [0, c-1], tol); A = P+N*th/2; B = P-N*th/2; s.grid(A, uv, e, flip, rows=kr, cols=kc); s.grid(B, uv, e, not flip, mat=back, rows=kr, cols=kc)
    ring = [(0, j) for j in kc]+[(i, c-1) for i in kr[1:]]+[(r-1, j) for j in kc[::-1][1:]]+[(i, 0) for i in kr[::-1][1:]]; ring = np.array(ring); mid = P.mean((0, 1))
    for i, j in zip(ring[:-1], ring[1:]): q = np.stack([[A[tuple(i)], A[tuple(j)]], [B[tuple(i)], B[tuple(j)]]]); x = (q[0, 0]+q[0, 1])/2; n = np.cross(q[0, 1]-q[0, 0], q[1, 0]-q[0, 0]); s.grid(q, np.stack([[uv[tuple(i)], uv[tuple(j)]]]*2), None, n @ (x-mid) < 0, mat=emat)
    s.done(mat); s.edgeline = False
    # direction of the ink hull: along the cloth at the free edge, off the cloth inside
    hn = np.zeros((r, c, 3)); hn[0] -= nrm(P[1]-P[0]); hn[-1] += nrm(P[-1]-P[-2]); hn[:, 0] -= nrm(P[:, 1]-P[:, 0]); hn[:, -1] += nrm(P[:, -1]-P[:, -2]); s.hull_at = (A.reshape(-1, 3), B.reshape(-1, 3), nrm(hn+N*.25*(np.linalg.norm(hn, axis=-1, keepdims=True) > 0)+N*(np.linalg.norm(hn, axis=-1, keepdims=True) == 0)).reshape(-1, 3), nrm(hn-N*.25*(np.linalg.norm(hn, axis=-1, keepdims=True) > 0)-N*(np.linalg.norm(hn, axis=-1, keepdims=True) == 0)).reshape(-1, 3))
    if edge: deco(s, band(edge, emat, line=1.8))
    return s

# ---------- marks: each one is a list of regions (sets of half spaces) and what happens there ----------
def _poly(P, ax):
    """convex pieces of an outline -> list of half space sets"""
    P = np.asarray(P, float); P = P if area2(P) > 0 else P[::-1]; n = len(P); cr = [np.cross(np.append(P[(i+1) % n]-P[i], 0), np.append(P[(i+2) % n]-P[(i+1) % n], 0))[2] for i in range(n)]
    pieces = [P] if min(cr) >= -1e-9 else [P[list(t)] for t in ears(P)]; ax = list(ax); out = []
    for q in pieces:
        hs = []
        for a, b in zip(q, np.roll(q, -1, 0)): d = nrm(b-a); m = np.array([-d[1], d[0]]); hs.append(lambda L, A, m=m, a=a, ax=ax: (L[:, ax]-a) @ m)
        out.append(hs)
    return out
def band(w, mat, line=1.6, lo=None, sides=(0, 1, 2, 3)):
    """a border along the edge of a plate, w wide"""
    return dict(regions=[[lambda L, A, k=k: A[:, 2+k]-w for k in sides]], outside=True, mat=mat, line=line, only=lambda L, A: A[:, 2:6].min(1) < FAR/2)
def patch(P, mat, ax=(0, 1), line=1.8, where=None, ink=False):
    """a filled outline, laid on the part from one side (ax = which local axes the outline uses)"""
    return dict(regions=_poly(P, ax), mat=mat, line=line, where=where, kind=INK if ink else LINE)
def stripe(lo, hi, mat, of=1, line=0, inner=None, where=None, lines=(1, 1)):
    """everything between two values of a number: of = 0, 1 (u, v of the shape) or 'x', 'y', 'z'. inner = stay so far away from the edge of the plate. lines: which of the two borders get a line"""
    g = (lambda L, A: L[:, 'xyz'.index(of)]) if isinstance(of, str) else (lambda L, A: A[:, of]); hs = [lambda L, A: g(L, A)-lo, lambda L, A: hi-g(L, A)]
    if inner: hs += [lambda L, A, k=k: A[:, 2+k]-inner for k in range(4)]
    return dict(regions=[hs], mat=mat, line=line, where=where, lines=lines)
def seam(P, ax=(0, 1), line=1.6, where=None, ink=False): return dict(path=np.asarray(P, float), ax=list(ax), line=line, where=where, kind=INK if ink else LINE)
def channel(P, w, mats, ax=(2, 1), where=None):
    """a groove along a path: mats = [(material, half width as a share of w), ...] from outside to inside"""
    P = np.asarray(P, float); out = []
    for mat, k in mats:
        rg = []
        for a, b in zip(P[:-1], P[1:]): d = nrm(b-a)*w*k; m = np.array([-d[1], d[0]]); rg += _poly([a-m-d*.0, b-m+d, b+m+d, a+m-d*.0], ax)
        out.append(dict(regions=rg, mat=mat, line=0, where=where))
    return out
def field(P, mat, ax=(0, 1), where=None, margin=.08):
    """a four cornered place with its own numbers: the shader draws in it (lamps). P = [start left, start right, end right, end left]; the free numbers are the distance across from the middle line and the distance along, in units. margin: room for the line round it"""
    P = np.asarray(P, float); o = (P[0]+P[1])/2; al = (P[3]+P[2])/2-o; ac = P[1]-P[0]; M = np.stack([nrm(ac), nrm(al)], 1); Mi = np.linalg.inv(M); w, l = np.linalg.norm(ac)/2+margin, np.linalg.norm(al)+margin
    return dict(regions=_poly(np.array([(-w, -margin), (w, -margin), (w, l), (-w, l)]) @ M.T+o, ax), mat=mat, line=0, where=where, uv=lambda L: (L[:, list(ax)]-o) @ Mi.T)

# ---------- cutting ----------
class Cutter:
    """A part as one mesh whose corners are welded across smooth areas: a cut on one side of an edge is there on the other side too, so no gap opens."""
    def __init__(s, p):
        s.p = p; s.V, s.N, s.A, s.T, s.G, s.M = p.v.copy(), p.n.copy(), p.a.copy(), p.t.copy(), p.g.copy(), p.m.copy(); s.L = local(p).copy(); s.fl = dict(p.fl); q = np.round(s.V/2e-5).astype(np.int64); _, s.W = np.unique(q, axis=0, return_inverse=True); s.W = s.W.reshape(-1).astype(np.int64); s.nw = int(s.W.max())+1; s.weldfix()
    def weldfix(s):
        """points that lie on somebody else's edge: split that edge there"""
        for _ in range(3):
            E = s.edges(); lone = [k for k, t in E.items() if len(t) == 1]
            if not lone: return
            wp = np.zeros((s.nw, 3)); wp[s.W] = s.V; ends = np.unique(np.array(lone)); X = wp[ends]; sp = {}
            for a, b in lone:
                A, d = wp[a], wp[b]-wp[a]; l = np.linalg.norm(d)
                if l < 1e-6: continue
                q = X-A; t = (q @ d)/(l*l); m = (t > .002) & (t < .998) & (np.linalg.norm(q-t[:, None]*d, axis=1) < 2e-4)
                if m.any(): i = np.argmin(np.abs(t-.5)+(~m)*9); sp[(a, b)] = (float(t[i]), int(ends[i]))
            if not sp: return
            s.split(sp)
    def edges(s):
        E = {}
        for i, (a, b, c) in enumerate(s.W[s.T].tolist()):
            for x, y in ((a, b), (b, c), (c, a)): E.setdefault((x, y) if x < y else (y, x), []).append(i)
        return E
    def split(s, sp):
        """sp: welded edge -> t (from the smaller number) or (t, weld number). Returns for every new triangle the number of the old one."""
        W = s.W; V, N, A, L, wn = [s.V], [s.N], [s.A], [s.L], [W]; n0 = len(s.V); new = {}; weld = {}; T = s.T.tolist(); out, par = [], []; add = []
        for k, t in sp.items():
            if isinstance(t, tuple): weld[k] = t[1]; sp[k] = t[0]
            else: weld[k] = s.nw; s.nw += 1
            f = s.fl.pop(k, None)
            if f is not None:
                for e in k: a, b = min(e, weld[k]), max(e, weld[k]); s.fl[(a, b)] = f
        def mid(i, j):
            a, b = W[i], W[j]; k = (a, b) if a < b else (b, a)
            if k not in sp: return None
            if a > b: i, j = j, i
            q = (k, i, j)
            if q not in new: new[q] = n0+len(add); add.append((i, j, sp[k], weld[k]))
            return new[q]
        for ti, (a, b, c) in enumerate(T):
            m = [mid(a, b), mid(b, c), mid(c, a)]; k = sum(x is not None for x in m)
            if k == 0: out.append((a, b, c)); par.append(ti); continue
            P = [a, b, c]
            if k == 1: i = next(i for i in range(3) if m[i] is not None); r = [(P[i], m[i], P[i-1]), (m[i], P[(i+1) % 3], P[i-1])]
            elif k == 2: # corner between the two cut edges, and a field with four corners
                i = next(i for i in range(3) if m[i] is not None and m[i-1] is not None); x, y, z = P[i], P[(i+1) % 3], P[i-1]; u, v = m[i], m[i-1]; pu, pv = [s.V[add[q-n0][0]]*(1-add[q-n0][2])+s.V[add[q-n0][1]]*add[q-n0][2] for q in (u, v)]
                r = [(x, u, v)]+([(u, y, v), (y, z, v)] if np.linalg.norm(s.V[y]-pv) < np.linalg.norm(s.V[z]-pu) else [(u, y, z), (u, z, v)])
            else: r = [(a, m[0], m[2]), (m[0], b, m[1]), (m[2], m[1], c), (m[0], m[1], m[2])]
            out += r; par += [ti]*len(r)
        if add:
            i, j, t, w = np.array([a[0] for a in add]), np.array([a[1] for a in add]), np.array([a[2] for a in add])[:, None], np.array([a[3] for a in add]); lerp = lambda X: X[i]*(1-t)+X[j]*t
            s.V, s.N, s.A, s.L, s.W = np.concatenate([s.V, lerp(s.V)]), np.concatenate([s.N, nrm(lerp(s.N))]), np.concatenate([s.A, lerp(s.A)]), np.concatenate([s.L, lerp(s.L)]), np.concatenate([W, w])
        par = np.array(par); s.T = np.array(out); s.G = s.G[par]; s.M = s.M[par]; return par
    def half(s, act, h):
        """cut the triangles act by h = 0. -> act after the cut: only what lies where h > 0"""
        H = h(s.L, s.A); H = np.where(np.abs(H) < EPS, 0, H); T = s.T[act]; sp = {}
        for a, b in ((0, 1), (1, 2), (2, 0)):
            i, j = T[:, a], T[:, b]
            for x, y in zip(i[H[i]*H[j] < 0], j[H[i]*H[j] < 0]): u, v = s.W[x], s.W[y]; (x, y, u, v) = (x, y, u, v) if u < v else (y, x, v, u); sp[(int(u), int(v))] = float(H[x]/(H[x]-H[y]))
        if sp: par = s.split(sp); act = np.nonzero(np.isin(par, act))[0]; H = h(s.L, s.A); H = np.where(np.abs(H) < EPS, 0, H)
        q = H[s.T[act]]; return act[(q.max(1) > 0) & (q.min(1) >= 0)]
    def mark(s, m):
        if isinstance(m, list): [s.mark(x) for x in m]; return
        if 'path' in m: return s.path(m)
        lines = []
        for hs in m['regions']:
            cen = lambda X: X[s.T].mean(1); on = np.ones(len(s.T), bool)
            if m.get('where'): on &= m['where'](cen(s.L))
            if m.get('only'): on &= m['only'](cen(s.L), cen(s.A))
            # only triangles that can touch the region
            for h in hs: on &= (h(s.L, s.A)[s.T] > -1e-9).any(1) if not m.get('outside') else True
            act = np.nonzero(on)[0]; lines.append((hs, m.get('lines')))
            for h in hs: act = s.half(act, h)
        # after all cuts: who is inside
        hit = np.zeros(len(s.T), bool)
        for hs in m['regions']:
            q = np.ones(len(s.T), bool)
            for h in hs: H = h(s.L, s.A)[s.T]; q &= (H.min(1) > -2*EPS) & (H.max(1) > EPS*.5)
            hit |= q
        base = np.ones(len(s.T), bool)
        if m.get('where'): base &= m['where'](s.L[s.T].mean(1))
        if m.get('only'): base &= m['only'](s.L[s.T].mean(1), s.A[s.T].mean(1))
        full = base & hit; reg = base & ~hit if m.get('outside') else full
        if m['line']:
            E = s.edges()
            for e, t in E.items():
                if len(t) == 2 and full[t[0]] != full[t[1]] and s.G[t[0]] == s.G[t[1]] or len(t) == 2 and full[t[0]] != full[t[1]] and s.M[t[0]] == s.M[t[1]]:
                    x = [k for k in s.T[t[0]] if s.W[k] in e]
                    ok = False
                    for hs, ls in lines:
                        for k, h in enumerate(hs):
                            if ls is not None and k < len(ls) and not ls[k]: continue
                            if np.abs(h(s.L[x], s.A[x])).max() < 2*EPS: ok = True; break
                        if ok: break
                    if ok: s.fl[e] = (m.get('kind', LINE), m['line']/W0)
        if m.get('mat'): s.M[reg] = m['mat']
        if m.get('uv') is not None: # this region gets its own corners, with numbers in the free places
            old, inv = np.unique(s.T[reg], return_inverse=True); n0 = len(s.V); A = s.A[old].copy(); A[:, 6:8] = m['uv'](s.L[old]); s.V, s.N, s.L, s.W, s.A = np.concatenate([s.V, s.V[old]]), np.concatenate([s.N, s.N[old]]), np.concatenate([s.L, s.L[old]]), np.concatenate([s.W, s.W[old]]), np.concatenate([s.A, A]); s.T[reg] = inv.reshape(-1, 3)+n0
    def path(s, m):
        ax = m['ax']
        for a, b in zip(m['path'][:-1], m['path'][1:]):
            d = b-a; l = np.linalg.norm(d); d = d/l; q = np.array([-d[1], d[0]]); on = m['where'](s.L[s.T].mean(1)) if m.get('where') else np.ones(len(s.T), bool); al = lambda L, A: (L[:, ax]-a) @ d; ac = lambda L, A: (L[:, ax]-a) @ q
            # the ends: cut across only the triangles that hold the end
            for e in (0.0, l):
                X, Y = al(s.L, s.A)[s.T]-e, ac(s.L, s.A)[s.T]; cr = [X[:, i]*Y[:, (i+1) % 3]-X[:, (i+1) % 3]*Y[:, i] for i in range(3)]; ins = on & ((np.minimum.reduce(cr) > 1e-9) | (np.maximum.reduce(cr) < -1e-9)); act = np.nonzero(ins)[0]
                if len(act): s.half(act, lambda L, A, e=e: al(L, A)-e); on = m['where'](s.L[s.T].mean(1)) if m.get('where') else np.ones(len(s.T), bool)
            X, Y = al(s.L, s.A)[s.T], ac(s.L, s.A)[s.T]; act = np.nonzero(on & (X.max(1) > EPS) & (X.min(1) < l-EPS) & (Y.max(1) > 0) & (Y.min(1) < 0))[0]
            # does the cut meet the piece between the ends?
            ok = []
            for i in act:
                y, x = Y[i], X[i]; xs = [x[j]+(x[(j+1) % 3]-x[j])*y[j]/(y[j]-y[(j+1) % 3]) for j in range(3) if y[j]*y[(j+1) % 3] < 0]+[x[j] for j in range(3) if y[j] == 0]
                if xs and max(xs) > EPS and min(xs) < l-EPS: ok.append(i)
            if ok: s.half(np.array(ok), ac)
            X, Y = al(s.L, s.A), ac(s.L, s.A); on = m['where'](s.L[s.T].mean(1)) if m.get('where') else np.ones(len(s.T), bool)
            for t in s.T[on]:
                for i, j in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])):
                    if abs(Y[i]) < 1.5*EPS and abs(Y[j]) < 1.5*EPS and -EPS < (X[i]+X[j])/2 < l+EPS and abs(X[i]-X[j]) > 1e-4: u, v = int(s.W[i]), int(s.W[j]); s.fl[(min(u, v), max(u, v))] = (m['kind'], m['line']/W0)
    def creases(s):
        """folds between two smooth areas. Width as in the drawing: wider the sharper"""
        for e, t in s.edges().items():
            if len(t) != 2 or s.G[t[0]] == s.G[t[1]] or e in s.fl: continue
            n = [nrm(s.N[[k for k in s.T[i] if s.W[k] in e]].sum(0)) for i in t]; c = [s.V[s.T[i]].mean(0) for i in t]; dt = float(n[0] @ n[1])
            if dt > .955: continue
            up = float((n[1]-n[0]) @ (c[1]-c[0])) > 0; w = min(max(.55+(1-dt)*1.6, 0), 1.35); s.fl[e] = (CREASE if up and dt < .93 else LINE, w)
    def out(s, scale):
        """-> arrays with their own corners for every triangle that carries a line: V, N, D (distance to the three kinds of line, divided by the width), UV, T, M"""
        T, G, M = s.T, s.G, s.M; V, N, A, W = s.V, s.N, s.A, s.W; ks = [(1, 2), (2, 0), (0, 1)]; F = []       # per triangle: kind and width of the edge opposite each corner
        for t in W[T].tolist(): F.append([s.fl.get((min(t[i], t[j]), max(t[i], t[j]))) for i, j in ks])
        out = []; add_v, add_n, add_a = [], [], []; n0 = len(V)
        for i, (t, f) in enumerate(zip(T.tolist(), F)):
            kinds = [x[0] for x in f if x]
            if len(kinds) != len(set(kinds)): # two lines of one kind in one triangle: divide it at the middle of its inner circle, then each piece has one
                P = V[t]; l = np.array([np.linalg.norm(P[1]-P[2]), np.linalg.norm(P[2]-P[0]), np.linalg.norm(P[0]-P[1])]); w = l/l.sum(); c = n0+len(add_v); add_v.append(w @ P); add_n.append(nrm(w @ N[t])); add_a.append(w @ A[t])
                for k, (a, b) in enumerate(ks): out.append(([c, t[a], t[b]], [f[k], None, None], i))
            else: out.append((t, f, i))
        if add_v: V, N, A = np.concatenate([V, add_v]), np.concatenate([N, add_n]), np.concatenate([A, add_a])
        key, rows, tri = {}, [], []; mm = []
        for t, f, i in out:
            P = V[t]; D = np.full((3, 3), FAR)
            for k in range(3):
                if f[k]: a, b = ks[k]; e = P[b]-P[a]; h = np.linalg.norm(np.cross(e, P[k]-P[a]))/max(np.linalg.norm(e), 1e-9); kd, w = f[k]; D[:, kd] = 0; D[k, kd] = h/w
            q = []
            for c in range(3):
                kk = (t[c], M[i], round(D[c, 0], 3), round(D[c, 1], 3), round(D[c, 2], 3))
                if kk not in key: key[kk] = len(rows); rows.append((t[c], D[c]))
                q.append(key[kk])
            tri.append(q); mm.append(M[i])
        ix = np.array([r[0] for r in rows]); D = np.array([r[1] for r in rows]); vm = np.empty(len(rows), object)
        for q, m in zip(tri, mm): vm[q] = m
        return dict(v=V[ix], n=N[ix], d=np.where(D >= FAR, FAR, D), a=A[ix], t=np.array(tri), m=vm)
def cut(p, scale=1.0):
    """all marks of a part -> the arrays for the exporter"""
    c = Cutter(p)
    for m in p.marks: c.mark(m)
    if p.lines: c.creases()
    return c.out(scale)
def shell(p):
    """the welded body of a part for ink, shadow and outline: places, directions in which the line grows, triangles, material per corner"""
    c = Cutter(p); w, first, inv = np.unique(c.W, return_index=True, return_inverse=True); V = c.V[first]; T = inv.reshape(-1)[c.T]; k = (T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2]); T, M = T[k], c.M[k]; N = np.zeros_like(V)
    for j in range(3): # weighted by the angle at the corner
        a, b, d = V[T[:, j]], V[T[:, (j+1) % 3]], V[T[:, (j+2) % 3]]; x, y = nrm(b-a), nrm(d-a); f = nrm(np.cross(b-a, d-a)); np.add.at(N, T[:, j], f*np.arccos(np.clip((x*y).sum(1), -1, 1))[:, None])
    N = nrm(N)
    if hasattr(p, 'hull_at'):
        from scipy.spatial import cKDTree
        A, B, NA, NB = p.hull_at; tr = cKDTree(np.concatenate([A, B])); d, i = tr.query(local_back(p, V)); N = np.concatenate([NA, NB])[i]
    m = np.empty(len(V), object)
    for t, x in zip(T, M): m[t] = x
    return dict(v=V, n=N, t=T, m=m)
def local_back(p, V): return V if getattr(p, 'lm', None) is None else p.lm(V)

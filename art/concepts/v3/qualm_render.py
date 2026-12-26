"""Modeller and ink renderer for QUALM. Grown from hf_render.py (High Five's concept sheet, our own code), so that both are drawn by the same hand. Added here:
net()    a smooth body from a distance function (surface nets), with true normals: skin, cloth on the body, face
blade()  a lock of hair or a strip of mantle along a curve, with a ridge
hull()   broken glass and rock: the convex hull of a few points, every face flat
pen()    a tapering pen stroke on a surface
glow     light of the star shard on everything near it; painted shadows (S.dark); coloured edges for light; ink that runs out in points."""
import ctypes, hashlib, math, os, subprocess
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter
from scipy.spatial import ConvexHull
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
C = r'''
#include <math.h>
void raster(int n,const int*t,const float*p,int W,int H,float*d,int*id,float*b1,float*b2){ /* p: x,y,depth(linear on screen, larger = nearer),1/w */
 for(int k=0;k<n;k++){const float*a=p+4*t[3*k],*b=p+4*t[3*k+1],*c=p+4*t[3*k+2];
  float A=(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0]); if(fabsf(A)<1e-9f)continue; float q=1.f/A;
  int x0=(int)floorf(fminf(a[0],fminf(b[0],c[0]))),x1=(int)ceilf(fmaxf(a[0],fmaxf(b[0],c[0]))),y0=(int)floorf(fminf(a[1],fminf(b[1],c[1]))),y1=(int)ceilf(fmaxf(a[1],fmaxf(b[1],c[1])));
  if(x0<0)x0=0;if(y0<0)y0=0;if(x1>W-1)x1=W-1;if(y1>H-1)y1=H-1;
  for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){float X=x+.5f,Y=y+.5f;
   float v=((X-a[0])*(c[1]-a[1])-(Y-a[1])*(c[0]-a[0]))*q,w=((b[0]-a[0])*(Y-a[1])-(b[1]-a[1])*(X-a[0]))*q,u=1-v-w;
   if(u<-1e-5f||v<-1e-5f||w<-1e-5f)continue; float z=u*a[2]+v*b[2]+w*c[2]; int i=y*W+x;
   if(z>d[i]){d[i]=z; if(id){float s=u*a[3]+v*b[3]+w*c[3]; id[i]=k;b1[i]=v*b[3]/s;b2[i]=w*c[3]/s;}}}}}
'''
def _lib():
    h = hashlib.md5(C.encode()).hexdigest()[:8]; so = os.path.join(ROOT, 'out/concepts/v3/work_qualm', f'r_{h}.so')
    if not os.path.exists(so):
        os.makedirs(os.path.dirname(so), exist_ok=True); subprocess.run(['gcc', '-O3', '-march=native', '-shared', '-fPIC', '-x', 'c', '-', '-o', so, '-lm'], input=C.encode(), check=True)
    return ctypes.CDLL(so)
_L = _lib(); _p = lambda a, t: a.ctypes.data_as(ctypes.POINTER(t)) if a is not None else None
def raster(tri, p, W, H, ids=True):
    d = np.full(H*W, -1e30, np.float32); i = np.full(H*W, -1, np.int32) if ids else None; b1 = np.zeros(H*W, np.float32) if ids else None; b2 = np.zeros(H*W, np.float32) if ids else None
    t = np.ascontiguousarray(tri, np.int32); q = np.ascontiguousarray(p, np.float32)
    _L.raster(len(t), _p(t, ctypes.c_int), _p(q, ctypes.c_float), W, H, _p(d, ctypes.c_float), _p(i, ctypes.c_int), _p(b1, ctypes.c_float), _p(b2, ctypes.c_float)); return d, i, b1, b2

# ---------- vectors ----------
V = lambda *a: np.array(a, float)
def nrm(v): v = np.asarray(v, float); return v/np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)
def rot(ax, deg):
    x, y, z = nrm(ax); c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg)); k = 1-c
    return np.array([[c+x*x*k, x*y*k-z*s, x*z*k+y*s], [y*x*k+z*s, c+y*y*k, y*z*k-x*s], [z*x*k-y*s, z*y*k+x*s, c+z*z*k]])
def ypr(yaw=0, pitch=0, roll=0): return rot((0, 1, 0), yaw) @ rot((1, 0, 0), pitch) @ rot((0, 0, 1), roll)
def frame(y, z):
    """Rotation whose local y is y and whose local z is as near to z as possible."""
    y = nrm(y); x = nrm(np.cross(y, z)); return np.stack([x, y, np.cross(x, y)], 1)
def mat4(R, t, s=1.0): m = np.eye(4); m[:3, :3] = R*s; m[:3, 3] = t; return m

# ---------- meshes ----------
class Part:
    """verts, attributes (u, v, e = distance to the nearest open edge), triangles, group per triangle (a smooth area), front and back material"""
    def __init__(s, name): s.name = name; s.vn = None; s.ink = 1.0; s.recv = True; s.v = []; s.a = []; s.t = []; s.g = []; s.n0 = 0; s.ng = 0; s.decals = []; s.mat = 'cobalt'; s.back = None; s.bone = 'root'; s.gm = {}; s.double = False
    def grid(s, P, uv, e, flip=False, closed=False, mat=None):
        """P (r, c, 3) -> one smooth area"""
        r, c = P.shape[:2]; i = np.arange(r*c).reshape(r, c) + s.n0; a, b, d, f = i[:-1, :-1], i[:-1, 1:], i[1:, :-1], i[1:, 1:]
        t = np.concatenate([np.stack([a, b, f], -1).reshape(-1, 3), np.stack([a, f, d], -1).reshape(-1, 3)]); t = t[:, ::-1] if flip else t
        s.v.append(P.reshape(-1, 3)); s.a.append(np.concatenate([uv.reshape(-1, 2), np.asarray(e, float).reshape(-1, 1)], 1)); s.t.append(t); s.g.append(np.full(len(t), s.ng)); s.n0 += r*c
        if mat: s.gm[s.ng] = mat
        s.ng += 1
    def fan(s, P, flip=False, mat=None, tri=None, a=(0, 0, 0)):
        """A flat face from an outline (a fan round its middle, or given triangles)."""
        n = len(P)
        if tri is None: Q = np.concatenate([P, P.mean(0)[None]]); k = np.arange(n); t = np.stack([k, (k+1) % n, np.full(n, n)], 1)
        else: Q, t = P, np.array(tri)
        t = t[:, ::-1] if flip else t; s.v.append(Q); s.a.append(np.tile(np.array(a, float), (len(Q), 1))); s.t.append(t + s.n0); s.g.append(np.full(len(t), s.ng)); s.n0 += len(Q)
        if mat: s.gm[s.ng] = mat
        s.ng += 1
    def done(s, mat='cobalt', back=None, out=None):
        s.v = np.concatenate(s.v).astype(float); s.a = np.concatenate(s.a); s.t = np.concatenate(s.t); s.g = np.concatenate(s.g); s.mat = mat; s.back = back; return s
    def moved(s, R=None, t=(0, 0, 0), sc=(1, 1, 1)):
        q = copy(s); q.v = s.v*np.array(sc, float); q.v = (q.v @ np.asarray(R).T if R is not None else q.v) + np.array(t, float)
        if np.prod(sc) < 0: q.t = s.t[:, ::-1].copy()
        if s.vn is not None: q.vn = nrm(s.vn/np.array(sc, float)) @ (np.asarray(R).T if R is not None else np.eye(3))
        return q
def copy(s): q = Part(s.name); q.__dict__.update(s.__dict__); q.decals = list(s.decals); q.gm = dict(s.gm); return q
def mirror(s, name=None): q = s.moved(sc=(-1, 1, 1)); q.name = name or s.name; q.mirrored = True; return q
def _sp(t, P, x): return PchipInterpolator(t, P, axis=0)(x) if len(t) > 2 else P[0] + (P[1]-P[0])*((x-t[0])/(t[1]-t[0])).reshape((-1,) + (1,)*(P.ndim-1))
def _chains(M, sharp):
    sh = sorted(sharp); return [(sh[k], (sh[(k+1) % len(sh)]-sh[k]-1) % M + 1) for k in range(len(sh))] if sh else [(0, M)]
def loft(name, rings, sharp='all', hard=(), sub=4, seg=6, bulge=0.0, caps=(1, 1), mat='cobalt', capmat=None):
    """rings: list of (M,3) corner outlines. sharp: corners that keep an edge ('all' or indices). hard: rings that keep an edge. bulge: number or list per side, how round a side is."""
    s = Part(name); R = np.array(rings, float); n, M = R.shape[:2]; sharp = range(M) if sharp == 'all' else sharp; bl = np.broadcast_to(np.asarray(bulge, float), (M,))
    cen = R.mean(1, keepdims=True); nx = np.roll(R, -1, 1); ed = nx-R; ax = nrm(np.gradient(cen[:, 0], axis=0)) if n > 1 else None
    out = nrm(np.cross(ed, ax[:, None, :])); mid = (R+nx)/2-cen; out *= np.sign((out*mid).sum(-1, keepdims=True)+1e-12); L = np.linalg.norm(ed, axis=-1, keepdims=True)
    tt = np.linspace(0, 1, sub+1); S = R[:, :, None]+ed[:, :, None]*tt[None, None, :, None]+(out*L)[:, :, None]*(4*tt*(1-tt))[None, None, :, None]*bl[None, :, None, None]   # n,M,sub+1,3
    dist = np.concatenate([[0], np.cumsum(np.maximum(np.linalg.norm(np.diff(cen[:, 0], axis=0), axis=-1), 1e-4))]); hd = [0]+[h for h in sorted(hard) if 0 < h < n-1]+[n-1]
    for a, b in zip(hd[:-1], hd[1:]):
        x = np.concatenate([np.linspace(dist[k], dist[k+1], seg+1)[(0 if k == a else 1):] for k in range(a, b)]); vv = np.interp(x, dist, np.arange(n)); e = np.minimum(x, dist[-1]-x)
        for c0, ln in _chains(M, sharp):
            col = np.concatenate([S[:, (c0+j) % M, (0 if j == 0 else 1):] for j in range(ln)], 1); uu = np.concatenate([(c0+j+tt[(0 if j == 0 else 1):])/M for j in range(ln)])
            P = _sp(dist[a:b+1], col[a:b+1], x); r, c = P.shape[:2]; s.grid(P, np.stack([np.tile(uu, (r, 1)), np.tile(vv[:, None], (1, c))], -1), np.tile(e[:, None], (1, c)))
    for k, on in ((0, caps[0]), (n-1, caps[1])):
        if on: s.fan(S[k, :, :-1].reshape(-1, 3), mat=capmat, a=(0, k, 0))
    s.done(mat); _outward(s, cen[:, 0], dist); return s
def _outward(s, cen, dist):
    """turn every smooth area so that it looks away from the middle line"""
    for g in range(s.ng):
        m = s.g == g; T = s.t[m]; a, b, c = s.v[T[:, 0]], s.v[T[:, 1]], s.v[T[:, 2]]; N = np.cross(b-a, c-a); q = (a+b+c)/3
        k = np.argmin(((q[:, None]-cen[None])**2).sum(-1), 1); d = q-cen[k]
        if len(cen) > 1:
            ax = nrm(cen[-1]-cen[0]); isc = abs((nrm(N.sum(0))*ax).sum()) > .8 and np.allclose(nrm(N), nrm(N.sum(0)), atol=.02)
            if isc: d = np.tile(q.mean(0)-cen.mean(0), (len(q), 1))
        if (N*d).sum() < 0: s.t[m] = T[:, ::-1]
def ball(name, c, r, mat='night', n=20, m=12):
    r = np.broadcast_to(np.asarray(r, float), (3,)); s = Part(name); u = np.linspace(0, 2*np.pi, n+1); v = np.linspace(-np.pi/2, np.pi/2, m+1); U, W = np.meshgrid(u, v)
    P = np.stack([np.cos(W)*np.sin(U)*r[0], np.sin(W)*r[1], np.cos(W)*np.cos(U)*r[2]], -1)+np.array(c, float); s.grid(P, np.stack([U/(2*np.pi), W], -1), np.ones_like(U)); return s.done(mat)
def plate(name, rows, th=.14, sharpc=(), sharpr=(), ku=5, kv=5, mat='cobalt', inner='night', out=(0, 0, 1), away=None, rim=None):
    """rows (R, C, 3) control points -> curved plate. sharpc / sharpr: creases. out: a direction the outside looks to, or away: a point it looks away from. e = distance to the edge of the plate."""
    s = Part(name); P = np.array(rows, float); R, Cn = P.shape[:2]
    def dense(P, sh, k):
        n = len(P); h = [0]+[x for x in sorted(sh) if 0 < x < n-1]+[n-1]; o = []; gi = []
        for a, b in zip(h[:-1], h[1:]):
            x = np.linspace(a, b, (b-a)*k+1); o.append(_sp(np.arange(a, b+1), P[a:b+1], x)[(0 if a == 0 else 1):]); gi.append(sum(map(len, o))-1)
        return np.concatenate(o), [0]+gi
    D, gr = dense(P, sharpr, kv); D = D.transpose(1, 0, 2); D, gc = dense(D, sharpc, ku); D = D.transpose(1, 0, 2); r, c = D.shape[:2]
    du = np.gradient(D, axis=1); dv = np.gradient(D, axis=0); N = nrm(np.cross(du, dv)); ref = (D-np.array(away, float)) if away is not None else np.broadcast_to(np.array(out, float), D.shape)
    flip = (N*ref).sum() < 0; N = -N if flip else N
    lu = np.concatenate([np.zeros((r, 1)), np.cumsum(np.linalg.norm(np.diff(D, axis=1), axis=-1), 1)], 1); lv = np.concatenate([np.zeros((1, c)), np.cumsum(np.linalg.norm(np.diff(D, axis=0), axis=-1), 0)], 0)
    e = np.minimum(np.minimum(lu, lu[:, -1:]-lu), np.minimum(lv, lv[-1:]-lv)); uv = np.stack(np.meshgrid(np.linspace(0, 1, c), np.linspace(0, 1, r)), -1); I = D-N*th
    for a, b in zip(gr[:-1], gr[1:]):
        for f, g in zip(gc[:-1], gc[1:]): q = np.s_[a:b+1, f:g+1]; s.grid(D[q], uv[q], e[q], flip); 
    if th > 0:
        s.grid(I, uv, e+9, not flip, mat=inner)
        for E, F, u in ((D[0], I[0], uv[0]), (D[-1], I[-1], uv[-1]), (D[:, 0], I[:, 0], uv[:, 0]), (D[:, -1], I[:, -1], uv[:, -1])):
            G = np.stack([E, F]); m = (G[:, :-1]+G[:, 1:]).mean((0, 1))/2; n = np.cross(G[0, 1:]-G[0, :-1], G[1, :-1]-G[0, :-1]).sum(0); s.grid(G, np.stack([u, u]), np.zeros(G.shape[:2]), (n*(G.mean((0, 1))-D.mean((0, 1)))).sum() < 0, mat=rim)
    s.done(mat)
    if th <= 0: s.double = True; s.back = inner
    return s
def ears(P):
    """triangles of a simple outline"""
    P = np.asarray(P, float); idx = list(range(len(P))); cr = lambda a, b, c: (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
    if sum(P[i][0]*P[(i+1) % len(P)][1]-P[(i+1) % len(P)][0]*P[i][1] for i in range(len(P))) < 0: idx.reverse()
    out = []
    while len(idx) > 3:
        for k in range(len(idx)):
            a, b, c = idx[k-1], idx[k], idx[(k+1) % len(idx)]
            if cr(P[a], P[b], P[c]) <= 1e-12: continue
            if any(cr(P[a], P[b], P[j]) >= 0 and cr(P[b], P[c], P[j]) >= 0 and cr(P[c], P[a], P[j]) >= 0 for j in idx if j not in (a, b, c)): continue
            out.append((a, b, c)); idx.pop(k); break
        else: break
    out.append(tuple(idx)); return out
def inset(P, d):
    P = np.asarray(P, float); s = 1 if sum(P[i][0]*P[(i+1) % len(P)][1]-P[(i+1) % len(P)][0]*P[i][1] for i in range(len(P))) > 0 else -1
    a, b = nrm(P-np.roll(P, 1, 0)), nrm(np.roll(P, -1, 0)-P); na, nb = np.stack([-a[:, 1], a[:, 0]], 1)*s, np.stack([-b[:, 1], b[:, 0]], 1)*s; m = nrm(na+nb); return P+m*(d/np.maximum((m*na).sum(1), .35))[:, None]
def extrude(name, poly, half, bevel=.1, mat='cobalt', edge=None, core=None, zf=None):
    """A flat piece in the x-y plane, z from -half to half, bevelled on both sides. zf(x,y) can bend it or make it thinner: returns the half thickness factor."""
    s = Part(name); P = np.asarray(poly, float); Q = inset(P, bevel) if bevel else P; T = ears(Q); f = zf or (lambda q: np.ones(len(q))); c = P.mean(0)
    lay = lambda q, z: np.concatenate([q, (z*f(q))[:, None]], 1); rim = half*.25 if bevel else half
    ang = sum(P[i][0]*P[(i+1) % len(P)][1]-P[(i+1) % len(P)][0]*P[i][1] for i in range(len(P))) > 0
    s.fan(lay(Q, half), tri=T, mat=core); s.fan(lay(Q, -half), tri=T, flip=True, mat=core); n = len(P)
    for i in range(n):
        j = (i+1) % n; q = [i, j]
        def strip(A, B): G = np.stack([A, B]); s.grid(G, np.zeros((2, 2, 2)), np.zeros((2, 2)), not ang, mat=edge)
        if bevel: strip(lay(Q[q], half), lay(P[q], rim)); strip(lay(P[q], rim), lay(P[q], -rim)); strip(lay(P[q], -rim), lay(Q[q], -half))
        else: strip(lay(P[q], half), lay(P[q], -half))
    for g in range(2, s.ng):   # sides look outwards
        k = s.g[g]; pass
    s.done(mat)
    for g in range(2, s.ng):
        m = s.g == g; t = s.t[m]; a, b, d = s.v[t[:, 0]], s.v[t[:, 1]], s.v[t[:, 2]]; N = np.cross(b-a, d-a).sum(0); q = s.v[t].mean((0, 1)); i = ((g-2)//(3 if bevel else 1)); e = P[(i+1) % n]-P[i]; o = np.array([e[1], -e[0]])*(1 if ang else -1)
        if N[0]*o[0]+N[1]*o[1] < 0: s.t[m] = t[:, ::-1]
    return s
# ring outlines, seen from above: x to the side, z to the front; y = height
def oct8(y, w, d, c=.3, cx=0, cz=0, tilt=0, cf=None):
    """a box with cut corners; w, d = half size; c = cut (part of the smaller half); tilt = the ring leans, front higher"""
    k = c*min(w, d); f = k if cf is None else cf*min(w, d); p = [(-w+f, d), (w-f, d), (w, d-f), (w, -d+k), (w-k, -d), (-w+k, -d), (-w, -d+k), (-w, d-f)]; return np.array([(x+cx, y+tilt*z, z+cz) for x, z in p])
def keel(y, w, df, db, sx=.62, sz=.62, bx=.6, cx=0, cz=0, tilt=0, mid=0.0):
    """a body with a ridge in front: ridge, front planes, sides, back"""
    p = [(0, df), (w*sx, df*sz), (w, mid), (w*bx, -db*.85), (0, -db), (-w*bx, -db*.85), (-w, mid), (-w*sx, df*sz)]; return np.array([(x+cx, y+tilt*z, z+cz) for x, z in p])
def round_(y, w, d, n=20, cx=0, cz=0, tilt=0): a = np.linspace(0, 2*np.pi, n, endpoint=False); return np.array([(w*math.sin(t)+cx, y+tilt*d*math.cos(t), d*math.cos(t)+cz) for t in a])

# ---------- marks on the surface ----------
def segd(p, a, b): d = b-a; t = np.clip(((p-a) @ d)/max(d @ d, 1e-9), 0, 1); return np.linalg.norm(p-a-t[:, None]*d, axis=1)
def poly_sd(p, P):
    P = np.asarray(P, float); d = np.full(len(p), 1e9); ins = np.zeros(len(p), bool)
    for i in range(len(P)):
        a, b = P[i], P[(i+1) % len(P)]; d = np.minimum(d, segd(p, a, b)); c = ((a[1] > p[:, 1]) != (b[1] > p[:, 1])); x = (b[0]-a[0])*(p[:, 1]-a[1])/((b[1]-a[1]) or 1e-9)+a[0]; ins ^= c & (p[:, 0] < x)
    return np.where(ins, -d, d)
def band(w, mat, line=1.6, lo=None):
    """a border along the edge of a plate, w wide"""
    def f(S): m = S.e < w; S.set(m if lo is None else m & (S.e > lo), mat); S.line(np.abs(S.e-w), line)
    return f
def patch(P, mat, ax=(0, 1), line=1.8, where=None, ink=False):
    """a filled outline, laid on the part from one side (ax = which local axes the outline uses)"""
    def f(S):
        w = np.ones(len(S.l), bool) if where is None else where(S.l); d = np.where(w, poly_sd(S.l[:, list(ax)], P), 9.0); S.set(d < 0, mat); 
        if line: S.line(np.abs(d), line, ink)
    return f
def seam(P, ax=(0, 1), line=1.6, where=None, ink=False):
    def f(S):
        p = S.l[:, list(ax)]; d = np.full(len(p), 9.0)
        for a, b in zip(P[:-1], P[1:]): d = np.minimum(d, segd(p, np.array(a, float), np.array(b, float)))
        if where is not None: d = np.where(where(S.l), d, 9.0)
        S.line(d, line, ink)
    return f
class Surf: pass

# ---------- the picture ----------
class Mat:
    def __init__(s, lit, shade, deep, hi=None, line=None, th=.30, gloss=0, flat=False, cast=True, rim=None, dth=-.35, own=None, edge=None, glow=1.0, norim=False):
        s.norim = norim
        s.edge = edge; s.glow = glow; s.c = [lit, shade, deep, hi or lit]; s.line = line or deep; s.th = th; s.gloss = gloss; s.flat = flat; s.cast = cast; s.rim = rim; s.dth = dth; s.own = own
hexc = lambda h: [int(h[i:i+2], 16) for i in (1, 3, 5)]
class Cam:
    def __init__(s, eye, at, S, W, H, cx, cy):
        """S = pixels per unit at the distance of 'at'; at lands on pixel cx, cy"""
        s.eye = V(*eye); s.at = V(*at); f = nrm(s.at-s.eye); r = nrm(np.cross(f, (0, 1, 0))); s.R = np.stack([r, np.cross(r, f), f]); s.f = S*np.linalg.norm(s.at-s.eye); s.W, s.H, s.cx, s.cy = W, H, cx, cy
    def view(s, P): return (np.asarray(P, float)-s.eye) @ s.R.T
    def xy(s, P): q = s.view(np.atleast_2d(P)); return np.stack([s.cx+s.f*q[:, 0]/q[:, 2], s.cy-s.f*q[:, 1]/q[:, 2]], 1)
def render(parts, bones, cam, mats, INK='#1d1230', light=(-.52, .70, .50), ss=2, w_out=6.0, w_in=3.4, w_crease=1.7, rimdir=(.80, .10, -.45), rimcol='#a9e6ff', hide=(), solo=None, info=None, glow=(), rimth=.62):
    """parts with .bone; bones name -> 4x4. Returns an RGBA PIL image cam.W x cam.H."""
    W, H = cam.W*ss, cam.H*ss; pk = w_out/6.0; parts = [p for p in parts if p.name not in hide and (solo is None or p.name in solo)]; names = list(mats); mi = {n: i for i, n in enumerate(names)}
    vs, ns, ls, at, tr, pi, gi, mf, mb, sc = [], [], [], [], [], [], [], [], [], []; o = 0; go = 0
    for k, p in enumerate(parts):
        M = bones[p.bone] @ getattr(p, 'M', np.eye(4)); v = p.v @ M[:3, :3].T+M[:3, 3]; t = p.t if np.linalg.det(M[:3, :3]) > 0 else p.t[:, ::-1]
        fn = np.cross(v[t[:, 1]]-v[t[:, 0]], v[t[:, 2]]-v[t[:, 0]]); n = np.zeros_like(v)
        if p.vn is not None: n = p.vn @ np.linalg.inv(M[:3, :3])
        else:
            for j in range(3): np.add.at(n, t[:, j], fn)
        vs.append(v); ns.append(nrm(n)); ls.append(p.v); at.append(p.a); tr.append(t+o); pi.append(np.full(len(t), k)); gi.append((p.g2 if hasattr(p, 'g2') else p.g)+go); m = np.full(p.ng, mi[p.mat]); b = np.full(p.ng, mi[p.back or p.mat])
        for g, x in p.gm.items(): m[g] = b[g] = mi[x]
        mf.append(m[p.g]); mb.append(b[p.g]); sc.append(abs(np.linalg.det(M[:3, :3]))**(1/3)); o += len(v); go += p.ng
    v, n, l, a, t, pi, gi, mf, mb = map(np.concatenate, (vs, ns, ls, at, tr, pi, gi, mf, mb)); sc = np.array(sc)
    q = cam.view(v); z = q[:, 2]; P = np.stack([(cam.cx+cam.f*q[:, 0]/z)*ss, (cam.cy-cam.f*q[:, 1]/z)*ss, 1/z, 1/z], 1); d, tid, b1, b2 = raster(t, P, W, H)
    ix = np.nonzero(tid >= 0)[0]; T = tid[ix]; B = np.stack([1-b1[ix]-b2[ix], b1[ix], b2[ix]], 1)[:, :, None].astype(np.float32)
    at_ = lambda A: (A.astype(np.float32)[t[T]]*B).sum(1)
    X, N, Lc, A = at_(v), nrm(at_(n)).astype(np.float32), at_(l), at_(a); Vd = nrm(cam.eye-X).astype(np.float32); back = (N*Vd).sum(1) < 0
    p3 = P[t[T]]; area = (p3[:, 1, 0]-p3[:, 0, 0])*(p3[:, 2, 1]-p3[:, 0, 1])-(p3[:, 1, 1]-p3[:, 0, 1])*(p3[:, 2, 0]-p3[:, 0, 0]); bf = area > 0; dbl = np.array([p.double for p in parts])[pi[T]]
    N = np.where((bf & dbl)[:, None], -N, N); mat = np.where(bf & dbl, mb[T], mf[T]); pid = pi[T]; gid = gi[T]; dist = 1/d[ix]; upx = dist/(cam.f*ss)
    # marks
    line = np.zeros(len(ix), np.int8); ftone = np.full(len(ix), -1, np.int8)
    for k, p in enumerate(parts):
        if not p.decals: continue
        w = np.nonzero(pid == k)[0]
        if not len(w): continue
        S = Surf(); S.l = Lc[w]*((-1, 1, 1) if getattr(p, 'mirrored', False) else (1, 1, 1)); S.uv = A[w, :2]; S.e = A[w, 2]; S.g = p.g[0]*0+gid[w]; S.N = N[w]; S.m = mat[w].copy(); S.ln = np.zeros(len(w), np.int8); S.ft = np.full(len(w), -1, np.int8); S.px = upx[w]/sc[k]*ss; S.X = X[w]; S.pk = pk; u = upx[w]/sc[k]*ss
        def st(m, x, S=S): S.m[m] = mi[x]; S.ln[m] = 0
        def li(dd, wd, ink=False, S=S, u=u): S.ln[dd < wd*u*.5] = 2 if ink else 1
        def dk(m, t=1, S=S): S.ft[m] = t
        S.set, S.line, S.dark = st, li, dk
        def fo(m, t=0, S=S): S.ft[m] = 10+t   # exactly this tone, whatever the light says
        S.force = fo
        for f in p.decals: f(S)
        mat[w] = S.m; line[w] = S.ln; ftone[w] = S.ft
    # light
    Lk = nrm(light); lu = nrm(np.cross((0, 1, 0), Lk)); lv = np.cross(Lk, lu); LB = np.stack([lu, lv, Lk]); lp = v @ LB.T; lo, hi = lp[:, :2].min(0)-.1, lp[:, :2].max(0)+.1; Q = 3200; ks = Q/(hi-lo).max()
    cast = np.array([mats[names[m]].cast for m in mf]); sm = raster(t[cast], np.stack([(lp[:, 0]-lo[0])*ks, (lp[:, 1]-lo[1])*ks, lp[:, 2], np.ones(len(lp))], 1), Q, Q, False)[0].reshape(Q, Q)
    xs = (X+N*.05) @ LB.T.astype(np.float32); sx = np.clip(((xs[:, 0]-lo[0])*ks).astype(int), 0, Q-1); sy = np.clip(((xs[:, 1]-lo[1])*ks).astype(int), 0, Q-1); sh = (sm[sy, sx] > xs[:, 2]+.10).astype(np.float32)
    full = lambda x, bg=0, dt=np.float32: (lambda f: (f.__setitem__(ix, x), f.reshape(H, W))[1])(np.full(H*W, bg, dt))
    cov = full(1.0); sg = 1.9*ss; sh = (gaussian_filter(full(sh), sg)/np.maximum(gaussian_filter(cov, sg), 1e-3)).reshape(-1)[ix] > .5
    sh &= np.array([p.recv for p in parts])[pid]
    th = np.array([mats[m].th for m in names])[mat]; dth = np.array([mats[m].dth for m in names])[mat]; fl = np.array([mats[m].flat for m in names])[mat]; gl = np.array([mats[m].gloss for m in names])[mat]
    ndl = N @ Lk
    for m_, nm in enumerate(names):
        if mats[nm].own is not None: w = mat == m_; ndl[w] = N[w] @ nrm(mats[nm].own); sh[w] = False
    own = np.array([mats[m].own is not None for m in names])[mat]; fill = N @ nrm((.35, -.15, .75)); lit = (ndl > th) & ~sh; tone = np.where(lit, 0, 1); tone[(~lit) & ((ndl < dth) | (~own & (fill < .12)) | (sh & (ndl < .02)))] = 2
    Rv = 2*(N*Vd).sum(1)[:, None]*N-Vd; az = np.degrees(np.arctan2(Rv[:, 0], Rv[:, 2])); el = np.degrees(np.arcsin(np.clip(Rv[:, 1], -1, 1)))
    win = ((az > -62) & (az < -30) & (el > 22) & (el < 58)) | ((az > -25) & (az < -19) & (el > 22) & (el < 58)); tone[win & lit & (gl == 1)] = 3; tone[win & ~sh & (gl == 2)] = 3
    # glass: a slab of sky light and a thin low one
    gs = (gl == 3); tone[gs] = 2; tone[gs & (el > 14) & (az < 25)] = 1; tone[gs & (el > 30) & (az > -75) & (az < -8)] = 0; tone = np.where((ftone >= 0) & (ftone < 10), np.where((ftone > 0) & (tone == 3), ftone, np.maximum(tone*(tone < 3), ftone)), tone); tone = np.where((tone == 0) & (ftone == 0), 0, tone); tone = np.where(ftone >= 10, ftone-10, tone); tone[fl] = 0
    tab = np.array([[hexc(c) for c in mats[m].c] for m in names], float); lcol = np.array([hexc(mats[m].line) for m in names], float); col = tab[mat, tone]
    gk = np.array([mats[m].glow for m in names])[mat]
    for (gp, gr, gc, th0) in glow:
        dv_ = np.array(gp, np.float32)-X; dl = np.linalg.norm(dv_, axis=1); g = (N*dv_).sum(1)/np.maximum(dl, 1e-4); on1 = ~fl & (gk > 0) & (g > th0+.55*(dl/gr)**2) & (dl < gr) & (tone != 3)
        on2 = on1 & (g > th0+.30+.55*(dl/(gr*.62))**2) & (dl < gr*.62); gcol = np.array(hexc(gc), float); col = np.where(on1[:, None], col*.52+gcol*.48, col); col = np.where(on2[:, None], col*.55+gcol*.45, col)
    rm = (N @ nrm(rimdir) > rimth) & ((N*Vd).sum(1) < .28) & ~fl & (gl != 3) & ~back & ~np.array([mats[m].norim for m in names])[mat]; rm = (gaussian_filter(full(rm), 1.25*ss).reshape(-1)[ix] > .5) & ~fl; rc = np.array([hexc(mats[m].rim or rimcol) for m in names], float)[mat]; col = np.where(rm[:, None], rc*.75+col*.25, col)
    col = np.where((line == 1)[:, None], lcol[mat], col); inkc = np.array(hexc(INK), float); col = np.where((line == 2)[:, None], inkc, col)
    # ink
    Pd, Gd, Zd = full(pid, -1, np.int32), full(gid, -1, np.int32), full(dist, 0); Nd = np.zeros((H*W, 3), np.float32); Nd[ix] = N; Nd = Nd.reshape(H, W, 3); Xd = np.zeros((H*W, 3), np.float32); Xd[ix] = X; Xd = Xd.reshape(H, W, 3); Ld = full(lit | (gs)); Fd = full(fl, 0, bool)
    noin = np.array([p.ink == 0 for p in parts]+[False]); soft = np.array([getattr(p, 'soft', False) for p in parts]+[False]); EW = np.zeros((H, W), np.float32); CW = np.zeros((H, W), np.float32); HW = np.zeros((H, W), np.float32); l2 = nrm((Lk[0], Lk[1]))
    for ax in (0, 1):
        A0 = np.s_[:-1, :] if ax == 0 else np.s_[:, :-1]; A1 = np.s_[1:, :] if ax == 0 else np.s_[:, 1:]; ok = (Pd[A0] >= 0) & (Pd[A1] >= 0); dz = Zd[A1]-Zd[A0]; dif = ok & (Pd[A0] != Pd[A1]); jump = np.abs(dz); occ = ok & (jump > .16); e = (dif | occ) & ~(noin[Pd[A0]] & noin[Pd[A1]]) & ~(soft[Pd[A0]] & soft[Pd[A1]] & (jump < 3.0))
        far1 = dz > 0; side = -(l2[1] if ax == 0 else 0)+(l2[0] if ax == 1 else 0); s1 = np.where(far1, side, -side)   # s1 > 0: the line lies on the light side of the near shape
        w = w_in*(.62+.55*np.clip(jump/.9, 0, 1))*(1-.28*s1); w = np.where(e, w, 0); w[(Fd[A0] | Fd[A1]) & e & (Pd[A0] == Pd[A1])] = 0
        far = np.where(far1, 1, 0)
        t0 = np.where(far1, 0, w); t1 = np.where(far1, w, 0); EW[A0] = np.maximum(EW[A0], t0); EW[A1] = np.maximum(EW[A1], t1)
        dt = (Nd[A0]*Nd[A1]).sum(-1); cr = ok & ~e & (Gd[A0] != Gd[A1]) & (dt < .955); sf = soft[Pd[A0]]; cv = ((Nd[A1]-Nd[A0])*(Xd[A1]-Xd[A0])).sum(-1) > 0; w = w_crease*np.clip(.55+(1-dt)*1.6, 0, 1.35); L_ = (Ld[A0] > 0) | (Ld[A1] > 0)
        CW[A0] = np.maximum(CW[A0], np.where(cr & ~(cv & L_) & ~sf, w, 0)); HW[A0] = np.maximum(HW[A0], np.where(cr & cv & L_ & (dt < .93), w*.85, 0))
    def stroke(Wd):
        if not (Wd > 0).any(): return np.zeros((H, W), bool), None
        D, (iy, jx) = edt(Wd == 0, return_indices=True); return gaussian_filter((D < Wd[iy, jx]*ss*.5+.3).astype(np.float32), .45*ss) > .5, (iy, jx)
    img = np.zeros((H*W, 3)); img[ix] = col; img = img.reshape(H, W, 3); LC = np.zeros((H*W, 3)); LC[ix] = lcol[mat]; LC = LC.reshape(H, W, 3); HC = np.zeros((H*W, 3)); HC[ix] = tab[mat, 3]*.62+tab[mat, 0]*.38; HC = HC.reshape(H, W, 3); on = Pd >= 0
    m, _ = stroke(CW); m &= on & ~Fd; img[m] = LC[m]; m, _ = stroke(HW); m &= on & ~Fd; img[m] = HC[m]; m, ij = stroke(EW); m &= on
    fcol = np.zeros((H*W, 3)); fcol[:] = inkc; ecol = np.array([hexc(mats[m].edge or (mats[m].line if mats[m].flat else INK)) for m in names], float); fcol[ix] = ecol[mat]; fcol = fcol.reshape(H, W, 3)
    if m.any(): img[m] = inkc; mf_ = m & Fd; img[mf_] = fcol[mf_]
    D, (iy, jx) = edt(~on, return_indices=True); yy, xx = np.mgrid[0:H, 0:W]; dy, dx = yy-iy, xx-jx; ln = np.maximum(D, 1e-6); s1 = (dx*l2[0]-dy*l2[1])/ln; cb = gaussian_filter(on.astype(np.float32), 5.0*ss*w_out/6); Wd = w_out*ss*(1-.30*s1)*np.clip((cb[iy, jx]-.06)/.26, .22, 1); near = fcol[iy, jx]; Wd = np.where(Fd[iy, jx], Wd*.7, Wd); ol = (~on) & (gaussian_filter((on | (D < gaussian_filter(Wd, 1.2*ss))).astype(np.float32), .8*ss) > .5); img[~on] = inkc; img[ol] = near[ol]
    alpha = np.where(on | ol, 255, 0); im = Image.fromarray(np.dstack([img, alpha]).clip(0, 255).astype(np.uint8), 'RGBA')
    if info is not None: info.update(pid=Pd, bone=[p.bone for p in parts], on=on|ol)
    return im.resize((cam.W, cam.H), Image.BOX) if ss > 1 else im

# ---------- more shapes ----------
def deco(p, *f): p.decals += list(f); return p
def put(p, bone): p.bone = bone; return p
def cap(p, a, b, ra, rb):
    a, b = np.asarray(a, float), np.asarray(b, float); d = b-a; q = p-a; h = np.clip((q @ d)/(d @ d), 0, 1); return np.linalg.norm(q-h[..., None]*d, axis=-1)-(ra+(rb-ra)*h)
def ell(p, c, r, R=None):
    q = p-np.asarray(c, float); q = q @ R if R is not None else q; r = np.asarray(r, float); k = np.linalg.norm(q/r, axis=-1); m = np.linalg.norm(q/r**2, axis=-1); return k*(k-1)/np.maximum(m, 1e-6)
def smin(a, b, k): h = np.maximum(k-np.abs(a-b), 0)/k; return np.minimum(a, b)-h*h*k*.25
def smax(a, b, k): return -smin(-a, -b, k)
def net(name, f, lo, hi, h=.06, mat='suit', bone='root', blur=0):
    """Surface nets: the zero surface of f(points (n, 3)) inside a box, as one smooth part with true normals."""
    lo, hi = np.array(lo, float), np.array(hi, float); n = np.ceil((hi-lo)/h).astype(int)+1; ax = [lo[k]+h*np.arange(n[k]) for k in range(3)]
    cs = 4; m = (n+cs-2)//cs+1; F = np.full(n, 1e3, np.float32); G = np.stack(np.meshgrid(*[lo[k]+h*cs*(np.arange(m[k]-1)+.5) for k in range(3)], indexing='ij'), -1).reshape(-1, 3)
    near = np.nonzero(np.abs(f(G)) < h*cs*1.55)[0]; bi = np.stack(np.unravel_index(near, m-1), 1); o = np.stack(np.meshgrid(*[np.arange(cs+1)]*3, indexing='ij'), -1).reshape(-1, 3)
    inside = np.nonzero(f(G) <= -h*cs*1.55)[0]; bj = np.stack(np.unravel_index(inside, m-1), 1); I = (bj[:, None]+0)*cs+o[None]; I = I.reshape(-1, 3); I = I[(I < n).all(1)]; F[I[:, 0], I[:, 1], I[:, 2]] = -1e3
    I = (bi[:, None]*cs+o[None]).reshape(-1, 3); I = I[(I < n).all(1)]; k = np.unique(I[:, 0]*n[1]*n[2]+I[:, 1]*n[2]+I[:, 2]); I = np.stack(np.unravel_index(k, n), 1); v = np.concatenate([f(lo+h*q) for q in np.array_split(I, max(1, len(I)//400000))]); F[I[:, 0], I[:, 1], I[:, 2]] = v
    S = F < 0; c = np.zeros(n-1, np.int8)
    for d in o[(o <= 1).all(1)]: c += S[d[0]:n[0]-1+d[0], d[1]:n[1]-1+d[1], d[2]:n[2]-1+d[2]]
    A = np.stack(np.nonzero((c > 0) & (c < 8)), 1); idx = np.full(n-1, -1, np.int64); idx[A[:, 0], A[:, 1], A[:, 2]] = np.arange(len(A)); P = np.zeros((len(A), 3)); W = np.zeros(len(A)); E = np.eye(3, dtype=int)
    for a in range(3):
        for u in (0, 1):
            for w in (0, 1):
                b, d = [q for q in range(3) if q != a]; p0 = A+u*E[b]+w*E[d]; p1 = p0+E[a]; f0, f1 = F[tuple(p0.T)], F[tuple(p1.T)]; x = (f0 < 0) != (f1 < 0); t = np.where(x, f0/np.where(x, f0-f1, 1), 0); P[x] += p0[x]+t[x, None]*E[a]; W[x] += 1
    P = lo+h*P/np.maximum(W, 1)[:, None]
    def grad(P): e = h*.35; return np.stack([f(P+e*E[k])-f(P-e*E[k]) for k in range(3)], 1)/(2*e)
    for _ in range(2): g = grad(P); P -= np.clip(f(P), -h, h)[:, None]*g/np.maximum((g*g).sum(1), .2)[:, None]
    T = []
    for a in range(3):
        b, d = (a+1) % 3, (a+2) % 3; s0 = [slice(None)]*3; s1 = [slice(None)]*3; s0[a] = slice(0, -1); s1[a] = slice(1, None); x0, x1 = S[tuple(s0)], S[tuple(s1)]; e = np.stack(np.nonzero(x0 != x1), 1); e = e[(e[:, b] > 0) & (e[:, d] > 0) & (e[:, b] < n[b]-1) & (e[:, d] < n[d]-1)]; pos = x0[tuple(e.T)]
        q = [idx[tuple((e-u*E[b]-w*E[d]).T)] for u, w in ((1, 1), (0, 1), (0, 0), (1, 0))]; Q = np.stack(q, 1); Q = np.where(pos[:, None], Q, Q[:, ::-1]); Q = Q[(Q >= 0).all(1)]; T += [Q[:, [0, 1, 2]], Q[:, [0, 2, 3]]]
    s = Part(name); s.v = [P]; s.a = [np.zeros((len(P), 3))]; s.t = [np.concatenate(T)]; s.g = [np.zeros(len(s.t[0]), int)]; s.ng = 1; s.done(mat); s.vn = nrm(grad(P)); s.bone = bone; return s
def curve(P, n):
    """Even points on a smooth curve through P (any number of columns)."""
    P = np.asarray(P, float); d = np.concatenate([[0], np.cumsum(np.maximum(np.linalg.norm(np.diff(P[:, :3], axis=0), axis=1), 1e-3)**.6)]); from scipy.interpolate import CubicSpline
    f = CubicSpline(d, P[:, :3], bc_type='natural'); g = PchipInterpolator(d, P[:, 3:]) if P.shape[1] > 3 else None; x = np.linspace(0, d[-1], n*6); q = f(x); l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]); y = np.interp(np.linspace(0, l[-1], n), l, x)
    return (f(y), g(y)) if g is not None else f(y)
def blade(name, P, face, th=.35, ridge=.5, n=44, mat='hair', bone='root', tw=0, back=None, sec=None, ku=4):
    """A strip along a curve. P: (x, y, z, half width). face: direction (or list of directions along the strip) its broad side looks to. th: thickness as a share of the width. ridge: where the ridge lies across (-1..1)
    Attributes: u across 0..1, v along 0..1, e = distance to the edge."""
    C, w = curve(P, n); w = w[:, 0]; T = nrm(np.gradient(C, axis=0)); F = np.asarray(face, float); F = np.tile(F, (n, 1)) if F.ndim == 1 else _sp(np.linspace(0, 1, len(F)), F, np.linspace(0, 1, n)); B = nrm(np.cross(T, F)); N = nrm(np.cross(B, T))
    if tw: a = np.radians(np.linspace(0, tw, n))[:, None]; B, N = B*np.cos(a)+N*np.sin(a), N*np.cos(a)-B*np.sin(a)
    s = Part(name); v = np.linspace(0, 1, n); sec = sec or [(-1, 0), (-.55, .62), (ridge, 1), (.62, .55), (1, 0)]; x = np.array(sec, float)
    for sg in (1, -1):
        for a, b in zip(range(len(x)-1), range(1, len(x))):
            t = np.linspace(0, 1, ku+1); U = x[a, 0]+(x[b, 0]-x[a, 0])*t; Z = x[a, 1]+(x[b, 1]-x[a, 1])*t; G = C[:, None]+B[:, None]*(w[:, None]*U[None])[..., None]+N[:, None]*(sg*th*w[:, None]*Z[None])[..., None]
            s.grid(G, np.stack([np.tile((U+1)/2, (n, 1)), np.tile(v[:, None], (1, ku+1))], -1), np.tile(1-np.abs(U), (n, 1))*w[:, None], sg < 0, mat=back if (sg < 0 and back) else None)
    s.done(mat); s.bone = bone; L = len(x)-1; _outward(s, C, None); r = max(range(len(x)), key=lambda i: x[i, 1])   # one crease on each side: the ridge
    if back: s.gm = {g: back for g in range(L, 2*L)}
    m = np.array([(g % L >= r)+2*(g >= L) for g in range(2*L)]); s.keep = m; s.g2 = m[s.g]; return s
def hull(name, P, mat='glass', bone='root', tol=.985):
    """Broken glass: convex hull, faces that lie almost in one plane count as one."""
    P = np.asarray(P, float); H = ConvexHull(P); T = H.simplices.copy(); N = H.equations[:, :3]; c = P[H.vertices].mean(0)
    for i, t in enumerate(T):
        if np.cross(P[t[1]]-P[t[0]], P[t[2]]-P[t[0]]) @ N[i] < 0: T[i] = t[::-1]
    g = np.full(len(T), -1); k = 0
    for i in range(len(T)):
        if g[i] < 0:
            st = [i]; g[i] = k
            while st:
                q = st.pop()
                for r in H.neighbors[q]:
                    if g[r] < 0 and N[r] @ N[i] > tol: g[r] = k; st.append(r)
            k += 1
    s = Part(name); V_ = P[T].reshape(-1, 3); s.v = [V_]; s.a = [np.zeros((len(V_), 3))]; s.t = [np.arange(len(V_)).reshape(-1, 3)]; s.g = [g]; s.ng = k; s.done(mat); s.vn = np.repeat(np.stack([nrm(N[g == g[i]].mean(0)) for i in range(len(T))]), 3, 0); s.bone = bone; return s
def pen(P, w, ink=True, mat=None, ax=(0, 1), where=None, tip=(0, 0), minpx=1.1, smooth=True, mir=False):
    """A tapering stroke: P points, w widest width in local units; or widths per point."""
    P = np.asarray(P, float); W = np.asarray(w, float) if np.ndim(w) else None
    if smooth and len(P) > 2: x = np.linspace(0, len(P)-1, (len(P)-1)*8+1); W = np.interp(x, np.arange(len(P)), W) if W is not None else None; P = _csp(P, x)
    n = len(P); W = W if W is not None else w*np.maximum(np.sin(np.pi*np.clip(np.linspace(tip[0], 1-tip[1], n), 0, 1)), .02)**.75
    def f(S):
        p = ax(S) if callable(ax) else S.l[:, list(ax)]; p = np.stack([np.abs(p[:, 0]), p[:, 1]], 1) if mir else p; best = np.full(len(p), 9.0)
        lo, hi = P.min(0)-W.max()-.05, P.max(0)+W.max()+.05; m = ((p > lo) & (p < hi)).all(1); m = m if where is None else m & where(S); q = p[m]; b = np.full(len(q), 9.0); mp = minpx*S.px[m]
        for a, c, wa, wc in zip(P[:-1], P[1:], W[:-1], W[1:]): d = c-a; t = np.clip(((q-a) @ d)/max(d @ d, 1e-9), 0, 1); b = np.minimum(b, np.linalg.norm(q-a-t[:, None]*d, axis=1)-np.maximum((wa+(wc-wa)*t), mp*min(1, (wa+wc)/max(W.max(), 1e-6)*1.2))/2)
        best[m] = b; k = best < 0
        if mat: S.set(k, mat)
        else: S.ln[k] = 2 if ink else 1
    return f
def _csp(P, x): from scipy.interpolate import CubicSpline; return CubicSpline(np.arange(len(P)), P, bc_type='natural')(x)
def fill(P, mat=None, dark=None, ax=(0, 1), where=None, mir=False, smooth=0, force=None):
    """A flat painted area; dark = force a tone instead of another material. smooth = rounded outline, points per side (a row with a third value 1 stays a corner)."""
    P = [tuple(q) for q in P]
    if smooth:
        n = len(P); o = []; c = lambda i: len(P[i % n]) > 2; q = np.array([p[:2] for p in P])
        for i in range(n):
            a, b, d, e = q[i-1], q[i], q[(i+1) % n], q[(i+2) % n]; m0 = (d-b)/2 if c(i) else (d-a)/2; m1 = (d-b)/2 if c(i+1) else (e-b)/2
            for t in np.linspace(0, 1, smooth, endpoint=False): t2, t3 = t*t, t*t*t; o.append((2*t3-3*t2+1)*b+(t3-2*t2+t)*m0+(-2*t3+3*t2)*d+(t3-t2)*m1)
        P = np.array(o)
    P = np.array(P, float)[:, :2]
    def f(S):
        p = ax(S) if callable(ax) else S.l[:, list(ax)]; p = np.stack([np.abs(p[:, 0]), p[:, 1]], 1) if mir else p; k = ((p > P.min(0)) & (p < P.max(0))).all(1); k = k if where is None else k & where(S); w = np.nonzero(k)[0]; w = w[poly_sd(p[w], P) < 0]; m = np.zeros(len(p), bool); m[w] = True
        S.set(m, mat) if mat else S.force(m, force) if force is not None else S.dark(m, dark)
    return f
def sheet_(name, P, mat='cloth', back='lining', bone='world'):
    """Cloth from a grid of points (rows from top to hem, columns across). uv: across, along; e = distance to the free edges."""
    s = Part(name); r, c = P.shape[:2]; u, v = np.meshgrid(np.linspace(0, 1, c), np.linspace(0, 1, r)); lu = np.concatenate([np.zeros((r, 1)), np.cumsum(np.linalg.norm(np.diff(P, axis=1), axis=-1), 1)], 1); lv = np.concatenate([np.zeros((1, c)), np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=-1), 0)], 0)
    s.grid(P, np.stack([u, v], -1), np.minimum(np.minimum(lu, lu[:, -1:]-lu), lv[-1:]-lv+.02)); s.done(mat); s.double = True; s.back = back; s.bone = bone; return s

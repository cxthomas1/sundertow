"""ARENA C, THE LONG SHOT. A shard of the star went clean through three moons in one line. The stage floats in front of the first hole.
Run:  python3 art/concepts/world/arena_c.py [scale] [all|near|wide|empty|test] [palette]      scale 2 = final quality (3840 wide inside, 1920 out), 0.5 = a quick look. all writes out/world/arena_c*.png, the others write to $OUTDIR.
Everything is computed here with numpy and PIL: rays through three pierced moons, a small z-buffer for the platforms, flat (cel) tones, ink lines. No picture from outside except our own four figures."""
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as ndi
from scipy.spatial import ConvexHull
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
OUT = os.path.join(ROOT, 'out/world'); FIG = os.path.join(ROOT, 'out/concepts/v2/approved')
F = np.float32
VH = 2*math.tan(math.radians(10))                      # height of the picture at distance 1: the game's lens, 20 degrees
REF = (0.0, 31.0, 118.0)                               # match camera: middle x, y and height of the picture in u
DREF = REF[2]/VH
hx = lambda s: np.array([int(s[i:i+2], 16) for i in (1, 3, 5)], F)/255

# ---------------------------------------------------------------- colours
PAL = {
 'dawn': dict(sky=[(0, '#FFFFFF'), (.045, '#FFFBEA'), (.13, '#FFE9C8'), (.30, '#FFCFA6'), (.52, '#FFB08C'), (.72, '#F58F84'), (.90, '#86458A'), (1.07, '#2E2B6B'), (1.4, '#0E1339')], heat='#E8643A',
              face=['#181D50', '#202763', '#2A3376', '#38448F'], rim='#FFD2B0', wall=[('#1B2358', '#28337A', '#3A4AA0'), ('#072A36', '#093E4A', '#0D5C56'), ('#F2A03A', '#FFBE58', '#FFD88A'), ('#062C38', '#0A4450', '#0F645A'), ('#1D2560', '#2C3A84', '#4356AC')],
              far=['#CFA3B4', '#DDB1B4', '#EBC3B6', '#F7D8BE'], farwall=['#C08BA6', '#FFE3BC'], last=['#EDBFB2', '#F3CBB8', '#F9D8C2', '#FFE6CE'], line='#FFF0B8'),
 'aqua': dict(sky=[(0, '#FFFFFF'), (.045, '#FFFBE8'), (.13, '#DDF7E8'), (.30, '#A9E6E4'), (.52, '#86D3DE'), (.68, '#4FA3CC'), (.86, '#2F5FA8'), (1.05, '#1C2F6E'), (1.4, '#0C1238')], heat='#FF6A3C',
              face=['#170B2C', '#22103C', '#30174E', '#432366'], rim='#C8FFF4', wall=[('#2C1450', '#3F1E68', '#573088'), ('#4A1038', '#6A1846', '#8C2650'), ('#FFA63A', '#FFCB66', '#FFF0C0'), ('#4A1038', '#6A1846', '#8C2650'), ('#2A1650', '#46287C', '#6A48AC')],
              far=['#7DBFD2', '#8ACBD8', '#9CD8DE', '#BCEBE6'], farwall=['#66AECB', '#D6F6E6'], last=['#A9DDE2', '#B8E6E6', '#CBF0EA', '#E0F8F0'], line='#FFF0B8'),
}

# ---------------------------------------------------------------- small tools
def lab_l(rgb):
    c = np.asarray(rgb, F); c = np.where(c <= .04045, c/12.92, ((c+.055)/1.055)**2.4); y = c @ np.array([.2126, .7152, .0722], F)
    return np.where(y > .008856, 116*np.cbrt(y)-16, 903.3*y)
def smooth(a, b, x): t = np.clip((x-a)/(b-a), 0, 1); return t*t*(3-2*t)
def mix(a, b, t): return a + (b-a)*t[..., None]
def ramp(t, stops):
    xs = [s[0] for s in stops]; cs = np.array([hx(s[1]) for s in stops]); return np.stack([np.interp(t, xs, cs[:, i]) for i in range(3)], -1).astype(F)
_T = np.random.default_rng(7).random((256, 256)).astype(F)
def noise(x, y):
    """Soft value noise, 0..1."""
    xi = np.floor(x).astype(np.int32); yi = np.floor(y).astype(np.int32); fx = x-xi; fy = y-yi; fx = fx*fx*(3-2*fx); fy = fy*fy*(3-2*fy)
    a = _T[yi & 255, xi & 255]; b = _T[yi & 255, (xi+1) & 255]; c = _T[(yi+1) & 255, xi & 255]; d = _T[(yi+1) & 255, (xi+1) & 255]
    return (a+(b-a)*fx)*(1-fy) + (c+(d-c)*fx)*fy
def fbm(x, y, o=4): return sum(noise(x*2**i+17*i, y*2**i+31*i)*.5**i for i in range(o))/sum(.5**i for i in range(o))
def cut(u, v, wrap, seed):
    """Cut stone: a height that is flat inside each triangle of a crooked net. Returns the height and its two slopes, which are constant on a face."""
    rnd = lambda i, j: _T[(j*7+seed) & 255, (np.mod(i, wrap)*3+seed*5) & 255]
    j = np.floor(v).astype(np.int32); i = np.floor(u).astype(np.int32); fu = u-i; fv = v-j; up = fu+fv > 1
    a = rnd(i, j); b = rnd(i+1, j); c = rnd(i, j+1); d = rnd(i+1, j+1)
    h = np.where(up, d+(c-d)*(1-fu)+(b-d)*(1-fv), a+(b-a)*fu+(c-a)*fv)
    return h.astype(F), np.where(up, d-c, b-a).astype(F), np.where(up, d-b, c-a).astype(F)

class Cam:
    def __init__(s, x, y, h, W, H):
        s.x, s.y, s.h, s.W, s.H, s.D = x, y, h, W, H, h/VH
        px, py = np.meshgrid(np.arange(W, dtype=F)+.5, np.arange(H, dtype=F)+.5); s.a = (px-W/2)/H; s.b = (H/2-py)/H
    def dirpos(s, a, b, d):
        """A point far away, given by its place in the reference picture (shares of the picture height) and its distance from the reference camera."""
        return np.array([REF[0]+a*VH*d, REF[1]+b*VH*d, DREF-d])
    def see(s, P): d = s.D-P[2]; return np.array([(P[0]-s.x)/(VH*d), (P[1]-s.y)/(VH*d)]), d
    def px(s, P): (a, b), d = s.see(P); return s.W/2+a*s.H, s.H/2-b*s.H

# ---------------------------------------------------------------- the place: everything far away, given as shares of the reference picture
LIGHT = (.312, .232)                                                   # the last light of the star, at the far end of the line
D2R = math.pi/180
MOONS = [   # near to far. near, far: the two mouths, d and d2 their distances, r the radius of the hole at the near mouth. ball, R: middle and radius of the moon. gaps: cracks right through (angle, width). parts: how far each piece has drifted
    dict(d=1000., d2=1370., near=(-.085, -.02), far=(.035, .055), r=.585, ball=(.03, -.13), R=.90, n=23, rough=.075, seed=5, grid=2000, size=2.5, gaps=[(151, .085), (41, .062)],
         layers=[(0, .05, 1.16, .05, 0), (.05, .15, 1.055, .03, 0), (.15, .45, 1.0, .02, 1), (.45, .53, .950, .012, 2), (.53, .85, 1.0, .02, 3), (.85, 1, .97, .02, 4)]),
    dict(d=5200., d2=6000., near=(.226, .160), far=(.258, .184), r=.092, ball=(.192, .099), R=.215, n=11, rough=.13, seed=14, grid=700, size=4.2, gaps=[(118, .10), (-28, .085)],
         layers=[(0, .3, 1.10, .06, 0), (.3, 1, 1.0, .02, 1)]),
    dict(d=15000., d2=16500., near=(.294, .217), far=(.298, .220), r=.026, ball=(.268, .190), R=.068, n=8, rough=.15, seed=23, grid=300, size=4.0, gaps=[], layers=[(0, 1, 1.0, 0, 0)]),
]
def outline(m, scale, jit, li):
    """The outline of the hole in one layer: straight cuts, with the cracks running out of it as crooked slots."""
    g = np.random.default_rng(m['seed']); n = m['n']; ang = (np.arange(n)+g.uniform(-.3, .3, n))*360/n-180; rad = 1+m['rough']*g.uniform(-1, 1, n); g2 = np.random.default_rng(m['seed']+100+li); rad = rad*scale+jit*g2.uniform(-1, 1, n); pts = [(a, [(r*math.cos(a*D2R), r*math.sin(a*D2R))]) for a, r in zip(ang, rad)]
    for k, (ga, w) in enumerate(m['gaps']):
        zz = np.random.default_rng(m['seed']*10+k); r_in = float(np.interp(ga, ang, rad, period=360)); rs = np.array([.99, 1.22, 1.42, 1.75, 2.02, 2.6]) if m['size'] < 3 else np.array([.99, 1.35, 1.9, 2.5, 3.1, 4.0]); lat = np.concatenate([[0], np.cumsum(zz.uniform(.035, .085, 5)*np.where(np.arange(5) % 2 == k % 2, 1, -1))])*(1 if m['size'] < 3 else 1.6)
        u = np.array([math.cos(ga*D2R), math.sin(ga*D2R)]); v = np.array([-u[1], u[0]]); jj = g2.uniform(-.006, .006, (2, 6)); ww = w*np.linspace(1, .62, 6)*scale**.5
        rs[0] = r_in; rs[1] = max(rs[1], r_in+.06); lo = [tuple(u*r+v*(l-q+e)) for r, l, q, e in zip(rs, lat, ww, jj[0])]; hi = [tuple(u*r+v*(l+q+e)) for r, l, q, e in zip(rs, lat, ww, jj[1])]
        lim = math.degrees(math.atan(w/1.0))*1.25+3; pts = [p for p in pts if abs((p[0]-ga+180) % 360-180) > lim]; pts.append((ga, lo+hi[::-1]))
    return np.array([q for _, l in sorted(pts, key=lambda t: t[0]) for q in l], F)
_shape = {}
def shape(m, li):
    """For every place in the cross-section: inside the hole or not, and which cut edge is nearest."""
    key = (m['seed'], li)
    if key in _shape: return _shape[key]
    _, _, sc, jit, _ = m['layers'][li]; P = outline(m, sc, jit, li); Q = np.roll(P, -1, 0); G = m['grid']; to = lambda p: ((p[0]/m['size']+1)*G/2, (p[1]/m['size']+1)*G/2)
    im = Image.new('L', (G, G)); ImageDraw.Draw(im).polygon([to(p) for p in P], fill=1); inside = np.asarray(im).astype(bool)
    ids = Image.new('I', (G, G), 0); d = ImageDraw.Draw(ids)
    for e in range(len(P)): d.line([to(P[e]), to(Q[e])], fill=e+1, width=1)
    ids = np.asarray(ids); idx = ndi.distance_transform_edt(ids == 0, return_distances=False, return_indices=True); near = (ids[idx[0], idx[1]]-1).astype(np.int16)
    t = Q-P; nrm = np.stack([-t[:, 1], t[:, 0]], -1); nrm /= np.linalg.norm(nrm, axis=1, keepdims=True)                                  # walking counter-clockwise, this side is inside
    _shape[key] = (inside, near, P, nrm.astype(F)); return _shape[key]
def inside(m, li, x, y):
    """Signed distance to the nearest cut (> 0 = in the hole), exact at edges and corners."""
    ins, near, P, n = shape(m, li); G = m['grid']; i = np.clip(((x/m['size']+1)*G/2).astype(np.int32), 0, G-1); j = np.clip(((y/m['size']+1)*G/2).astype(np.int32), 0, G-1); e = near[j, i].astype(np.int32); K = len(P)
    pl = lambda e: (x-P[e, 0])*n[e, 0]+(y-P[e, 1])*n[e, 1]; e1 = (e+1) % K; end = (x-P[e, 0])**2+(y-P[e, 1])**2 > (x-P[e1, 0])**2+(y-P[e1, 1])**2; o = np.where(end, e1, (e-1) % K); a, b = np.where(end, e, o), np.where(end, o, e)
    turn = (n[a, 1])*(-n[b, 0])-(-n[a, 0])*(n[b, 1])                     # > 0: the corner points outwards
    de, do = pl(e), pl(o); use = np.where(turn > 0, do < de, do > de); d = np.where(use, do, de); far = np.abs(de) > 6*m['size']/G; return np.where(far, np.where(ins[j, i], np.abs(de), -np.abs(de)), d), np.where(use & ~far, o, e)

def pierced(cam, m, sel):
    """Rays through one moon for the pixels in sel. hit: 0 the face, 1 a wall, 2 a ledge between two layers, 3 through. lay, s, n: layer, depth and flat direction of the cut there."""
    P1 = cam.dirpos(*m['near'], m['d']); P2 = cam.dirpos(*m['far'], m['d2']); d1 = cam.D-P1[2]; d2 = cam.D-P2[2]; r0 = m['r']*VH*m['d']
    B = (P2-P1)[:2]/(d2-d1); A = P1[:2]-(cam.x, cam.y)-B*d1; a = cam.a[sel]; b = cam.b[sel]; vx = (VH*a-B[0])/r0; vy = (VH*b-B[1])/r0; ax, ay = A/r0; at = lambda k: (k*vx-ax, k*vy-ay)
    N = a.size; hit = np.full(N, 3, np.int8); lay = np.zeros(N, np.int8); S = np.zeros(N, F); nn = np.zeros((N, 2), F); edge = np.zeros(N, np.int16); x1, y1 = at(d1); live = np.arange(N)
    for li, (s0, s1, *_r) in enumerate(m['layers']):
        v = lambda k, I: (k*vx[I]-ax, k*vy[I]-ay); q, e = inside(m, li, *v(d1+(d2-d1)*s0, live)); out = q <= 0; I = live[out]; hit[I] = 0 if li == 0 else 2; lay[I] = li; S[I] = s0; edge[I] = e[out]; nn[I, 0] = q[out]; live = live[~out]
        steps = max(1, math.ceil((s1-s0)/.028)); lo = s0
        for t in range(steps):
            hi = s0+(s1-s0)*(t+1)/steps; q, e = inside(m, li, *v(d1+(d2-d1)*hi, live)); w = q <= 0; I = live[w]
            if len(I):
                ka = np.full(len(I), d1+(d2-d1)*lo, F); kb = np.full(len(I), d1+(d2-d1)*hi, F)
                for _ in range(9): km = (ka+kb)/2; qm, _e = inside(m, li, *v(km, I)); o = qm <= 0; kb = np.where(o, km, kb); ka = np.where(o, ka, km)
                _q, em = inside(m, li, *v(kb, I)); hit[I] = 1; lay[I] = li; S[I] = (kb-d1)/(d2-d1); nn[I] = shape(m, li)[3][em]; edge[I] = em
            live = live[~w]; lo = hi
    M = cam.dirpos(*m['ball'], (m['d']+m['d2'])/2); (ca, cb), dc = cam.see(M); R = m['R']*(m['d']+m['d2'])/2/dc; th1 = np.degrees(np.arctan2(y1, x1)); part = np.zeros(N, np.int8)
    for ga, _w in sorted(m['gaps']): part += (th1 > ga)
    part %= max(1, len(m['gaps'])); off = np.array(m.get('parts', [(0, 0)]*4), F)[part]; nx = (a-ca-off[:, 0])/R; ny = (b-cb-off[:, 1])/R
    return dict(hit=hit, lay=lay, s=S, n=nn, edge=edge, x1=x1, y1=y1, th1=th1, r1=np.hypot(x1, y1), nx=nx, ny=ny, rr=np.hypot(nx, ny), R=R, part=part)

def craters(n, seed, big):
    g = np.random.default_rng(seed); out = []
    while len(out) < n:
        v = g.normal(size=3); v /= np.linalg.norm(v); r = big*(.18+.82*g.random()**2.6)
        if v[2] > .12 and all(np.linalg.norm(v-o[0]) > (r+o[1])*.8 for o in out): out.append((v, r))
    return out
MOONS[0]['parts'] = [(0, 0), (.012, .035)]; MOONS[1]['parts'] = [(0, 0), (.012, .016)]

def moon(cam, img, k, pal):
    m = MOONS[k]; sel = np.ones(cam.a.shape, bool) if k == 0 else np.hypot(cam.a-(m['ball'][0]), cam.b-(m['ball'][1])) < m['R']*1.4+.05
    g = pierced(cam, m, sel); px = img[sel]; lx, ly = LIGHT; ball = g['rr'] < 1; hit, lay, s = g['hit'], g['lay'], g['s']; rnd = np.random.default_rng(m['seed']).random(400)
    # --- walls: the layers of the moon, cut flat
    w = (hit == 1) & ball; n = g['n'][w]; q = n @ np.array([.62, .50], F)+.55*s[w]+.22*(rnd[g['edge'][w]]-.5)+.02
    if k == 0:
        W = np.array([[hx(c) for c in row] for row in pal['wall']], F); mat = np.array([l[4] for l in m['layers']]); L = mat[lay[w]]; tone = np.digitize(q, [.16, .62]); col = W[L, tone]; ss = s[w]
        for e in (.27, .70): col = np.where((np.abs(ss-e) < .004)[..., None] & (L != 2)[..., None], col*.74, col)     # thin beds in the rock
        heat = np.where(L == 2, 0, np.maximum(0, 1-np.abs(ss-.49)/.13)); col = mix(col, hx(pal['heat']), .62*(np.digitize(heat, [.30, .52])/2)); px[w] = col
        w = (hit == 2) & ball; L = mat[lay[w]]; d = -g['n'][w][:, 0]; e = g['edge'][w]; tone = np.digitize(rnd[e+40], [.42, .8]); col = W[L, tone]*np.array([.80, .80, .92, .80, .80], F)[L][:, None]; col = np.where((d < .010)[..., None] & (L != 2)[..., None], W[L, 2]*1.12, col); px[w] = col
    else:
        A, B = hx(pal['farwall'][0]), hx(pal['farwall'][1]); px[w] = np.where((q > .35)[..., None], B, A); c = w & (np.abs(s-.52) < .10) & (k == 1); px[c] = hx(pal['wall'][2][1]); w = (hit == 2) & ball; px[w] = (A+B)/2
    # --- the face: night side, lit a little by other moons from the lower left, with the light of the star along the limb
    f = (hit == 0) & ball; nx, ny, rr = g['nx'][f], g['ny'][f], g['rr'][f]; nz = np.sqrt(np.maximum(1-rr*rr, 0)); lipd = -g['n'][f][:, 0]
    N = np.stack([nx, ny, nz], -1); cols = np.array([hx(c) for c in (pal['face'] if k == 0 else pal['far'] if k == 1 else pal['last'])], F)
    q = (N @ np.array([-.55, -.10, .62], F) if k == 0 else .55-.9*(N @ np.array([-.72, -.45, .30], F)))+.16*(fbm(nx*3+5, ny*3+9)-.5); t = np.digitize(q, [.06, .34, .62])
    for c, rc in craters(*[(46, 5, .20), (11, 8, .34), (3, 2, .5)][k]):
        dv = N-c.astype(F); d = np.sqrt((dv*dv).sum(-1))/rc; i = d < 1.12
        if not i.any(): continue
        side = (dv[i, 0]*-.75+dv[i, 1]*-.45)/rc*(1 if k == 0 else -1); di = d[i]; ti = t[i]
        t[i] = np.where(di < 1, np.where((di > .74) & (side < -.30), np.minimum(ti+1, 3), np.maximum(ti-1, 0)), np.where(side > .55, np.minimum(ti+1, 3), ti))
    col = cols[t]
    if k == 0:
        ld = np.array([lx-m['ball'][0], ly-m['ball'][1]], F); ld /= np.linalg.norm(ld); 
        for x, y, rc in ((.735, .285, .125), (.80, -.075, .10), (.675, -.300, .075), (.875, .165, .055), (.700, .080, .040), (.845, -.27, .06), (.60, -.56, .13), (.755, -.45, .045), (.64, .60, .07), (.92, -.02, .035), (-.865, .115, .06), (-.80, -.36, .10), (-.905, -.10, .045), (-.72, -.56, .05)):
            c = np.array([x, y, math.sqrt(max(0, 1-x*x-y*y))], F); dv = N-c; d = np.sqrt((dv*dv).sum(-1))/rc; i = d < 1.16
            if not i.any(): continue
            away = -(dv[i, 0]*ld[0]+dv[i, 1]*ld[1])/rc; di = d[i]; e = np.clip((x*ld[0]+y*ld[1]+.35)/1.2, .12, 1); c0 = col[i]; c0 = np.where((di < 1)[:, None], cols[0]*(.92 if x > 0 else 1.15), c0)
            up = np.maximum(away, 0); c0 = np.where(((di < 1) & (di > 1-.30*up**1.6))[:, None], mix(np.broadcast_to(cols[2]*1.05, c0.shape), hx('#B7708F'), np.full(len(c0), max(0, e-.45)*.95)), c0); c0 = np.where(((di >= 1) & (di < 1.07))[:, None], cols[2]*(1 if x > 0 else 1.2), c0); col[i] = c0
    if k == 0:                                                          # broken ground round the mouth, in straight plates
        r1, th1 = g['r1'][f], g['th1'][f]; x1, y1 = g['x1'][f], g['y1'][f]; h, gu, gv = cut(th1/360*30+r1*1.5, r1*4.2, 30, 90); reach = np.interp(lipd, [0, .5], [1, 0]); lift = (gu*.8+gv)*reach; tt = np.clip(t+np.digitize(lift, [-.20, .26])-1, 0, 3); col = np.where((lipd < .20+.16*h)[..., None], cols[tt]*1.06, col)
    ph = np.arctan2(ny, nx)-math.atan2(ly-m['ball'][1], lx-m['ball'][0]); rimw = ((np.cos(ph)*.5+.5)**2*.014+.0016)*(1 if k == 0 else .9*m['R']/.5); d = (1-rr)*g['R']
    col = np.where((d < rimw)[..., None], hx(pal['rim']) if k == 0 else hx(pal['sky'][1][1]), np.where((d < rimw*2.8)[..., None] & (k == 0), col*.45+.55*hx(pal['sky'][5][1]), col))
    if k == 0: n2 = shape(m, 0)[3][g['edge'][f]]; lit = n2 @ np.array([.62, .50], F) > -.1; col = np.where(((lipd < .0065) & lit)[..., None], hx(pal['rim']), np.where(((lipd < .020) & lit)[..., None], cols[3]*1.25, col))     # the lip of the hole catches the light
    px[f] = col; img[sel] = px; return g

def sky(cam, pal):
    a, b = cam.a, cam.b; dx, dy = a-LIGHT[0], b-LIGHT[1]; t = np.hypot(dx, dy*1.06); wob = fbm(a*2.2+4, b*2.2+8, 3)-.5; th = np.arctan2(dy, dx)
    u = t*(1+.34*wob); st = [.05, .105, .19, .30, .43, .60, .80, 1.0]; q = np.digitize(u, st); mid = np.array([0, .078, .148, .245, .365, .515, .70, .90, 1.2], F)[q]
    img = ramp(.55*u+.45*mid, pal['sky'])                                                                # half soft, half cut in steps, as painted for film
    g = np.random.default_rng(12); im = Image.new('L', (cam.W, cam.H)); d = ImageDraw.Draw(im)
    for _ in range(900):
        x, y, r = g.random()*cam.W, g.random()*cam.H, cam.H*(.0006+.0017*g.random()**5); d.ellipse([x-r, y-r, x+r, y+r], fill=int(110+145*g.random()))
    s = np.asarray(im, F)/255; return mix(img, np.array([1, 1, 1], F), s*(.10+.90*smooth(.6, 1.0, t)))

def shaft(cam, img, pal):
    """The one straight road of light: from the star through all holes to us. Three blades with hard edges, no blur."""
    a, b = cam.a-LIGHT[0], cam.b-LIGHT[1]; r = np.hypot(a, b); th = np.degrees(np.arctan2(b, a)) % 360; k = np.zeros_like(r)
    for mid, w, v in ((206, 13, .10), (212, 5.5, .09), (232, 4.0, .10), (184, 3.2, .08), (190.5, 1.2, .08)): k += v*np.clip((w-np.abs(th-mid))*r*.06*cam.H/540/.3, 0, 1)*smooth(.10, .30, r)*(1-smooth(1.0, 1.55, r))
    return img+(1-img)*k[..., None]*hx('#FFD9A8')
def polys(cam, img, items, k=2):
    """Flat shapes with clean edges: (points in the picture as shares, colour, opacity)."""
    im = Image.fromarray((np.clip(img, 0, 1)*255+.5).astype(np.uint8)).convert('RGBA'); L = Image.new('RGBA', im.size, (0, 0, 0, 0)); d = ImageDraw.Draw(L)
    for pts, c, o in items: d.polygon([(cam.W/2+x*cam.H, cam.H/2-y*cam.H) for x, y in pts], fill=tuple(int(v*255) for v in hx(c))+(int(o*255),))
    return np.asarray(Image.alpha_composite(im, L).convert('RGB'), F)/255
def star(cam, img):
    """What is left of the star: a white point with four long rays."""
    x, y = LIGHT; it = []
    for q, c, o in ((1.0, '#FFE9BE', .75), (.62, '#FFFFFF', 1)):
        pts = []
        for i in range(8): r = [(.082, .0085), (.040, .0085), (.060, .0085), (.040, .0085)][(i//2) % 4][i % 2]*q; w = math.radians(45*i+12); pts.append((x+r*math.cos(w), y+r*math.sin(w)))
        it.append((pts, c, o))
    return polys(cam, img, it)
def ships(cam, img):
    """Traffic through the hole: it says how big the moon is."""
    it = []
    for x, y, r, t, w in ((-.235, .240, .0060, .15, 0), (-.196, .262, .0048, .12, 0), (-.160, .281, .0038, .095, 0), (.085, -.045, .0030, .06, 180), (-.335, -.06, .0048, .10, 28)):
        d, e = math.cos(math.radians(24+w)), math.sin(math.radians(24+w)); P = lambda u, v: (x+u*d-v*e, y+u*e+v*d); it += [([P(0, r*.22), P(-t, 0), P(0, -r*.22)], '#FFFFFF', .5), ([P(r*3, 0), P(0, r*.62), P(-r*1.6, r*.40), P(-r*1.6, -r*.40), P(0, -r*.62)], '#6E5688', 1), ([P(r*3, 0), P(0, r*.62), P(-r*1.6, r*.40), P(-r*1.2, 0)], '#F6EEFF', 1)]
    return polys(cam, img, it)
def windows(cam, img):
    """People live in the wall, where the light still comes by."""
    m = MOONS[0]; P1 = cam.dirpos(*m['near'], m['d']); P2 = cam.dirpos(*m['far'], m['d2']); r0 = m['r']*VH*m['d']; g = np.random.default_rng(4); it = []
    for th, s0, n in ((171, .325, 12), (187, .20, 8), (202, .345, 16), (219, .21, 9), (128, .33, 10), (247, .35, 9), (292, .34, 10)):
        for row in range(3):
            for i in range(n-3*row):
                if g.random() < .30: continue
                t = (th+(i+row*1.2-n/2)*.52)*D2R; C = P1+(P2-P1)*(s0+.024*row); r = .985; X = np.array([C[0]+r*r0*math.cos(t), C[1]+r*r0*math.sin(t), C[2]]); (a, b), _ = cam.see(X); h = .00085; it.append(([(a-h, b-h*1.7), (a+h, b-h*1.7), (a+h, b+h*1.7), (a-h, b+h*1.7)], '#FFE7A6', .55+.45*g.random()))
    return polys(cam, img, it)
def rock(cam, img, at, r, seed, turn=0):
    """A piece of the moon: a convex lump with flat faces, lit from behind."""
    g = np.random.default_rng(seed); v = g.normal(size=(22, 3)); v /= np.linalg.norm(v, axis=1, keepdims=True); v *= g.uniform(.72, 1.0, (22, 1))*np.array([1.25, .85, .9]); c, q = math.cos(turn), math.sin(turn); v = v @ np.array([[c, q, 0], [-q, c, 0], [0, 0, 1]]); H = ConvexHull(v); it = []
    P = np.array(at, float); L = np.array([.66, .52, -.30]); L /= np.linalg.norm(L)
    for f, eq in zip(H.simplices, H.equations):
        if eq[2] <= 0: continue
        k = eq[:3] @ L; col = ['#12163F', '#1E2560', '#35407F', '#8C6790', '#DDA093'][int(np.digitize(k, [-.25, .10, .42, .66]))]; it.append(([cam.see(P+v[i]*r)[0] for i in f], col, 1))
    return polys(cam, img, it)
ROCKS = [((-140, 76, -160), 6.8, 1), ((-151, 60, -200), 2.6, 3), ((141, 92, -200), 5.0, 4), ((-119, -27, -90), 5.6, 6), ((123, -24, -110), 7.4, 8), ((111, -39, -160), 2.6, 9), ((-181, 18, -190), 5.0, 12), ((-166, 112, -330), 6.0, 14), ((166, -60, -140), 6.0, 17), ((-158, -56, -120), 4.0, 16)]

# ---------------------------------------------------------------- figures
WHO = {'skip': 17.0, 'humph': 14.0, 'high_five': 19.0, 'qualm': 19.0}
_fig = {}
def figure(name):
    if name in _fig: return _fig[name]
    im = Image.open(f'{FIG}/{name}_figure.png').convert('RGBA'); a = np.asarray(im, F)/255
    if name == 'qualm':                                        # stand-in: the old theme's screw goes, red becomes near black, the light turns cold
        a = a[:1094].copy(); r, g, b = a[..., 0], a[..., 1], a[..., 2]; red = np.clip((r-np.maximum(g, b))*4-.15, 0, 1)*(r-g > .1)*(g < .3); L = a[..., :3].max(-1); a[..., :3] = mix(a[..., :3], np.array([.17, .18, .30], F), red)*np.where(red > .3, (.55+L), 1)[..., None].clip(0, 1.2); a = np.clip(a, 0, 1)
    if name == 'skip': a = a[8:675]
    _fig[name] = Image.fromarray((a*255).astype(np.uint8)); return _fig[name]
def put(cam, img, name, x, y, flip=False, turn=0, halo=True):
    im = figure(name); u = cam.H/cam.h; k = u/40; w, h = max(1, round(im.width*k)), max(1, round(im.height*k)); im = im.resize((w, h), Image.LANCZOS)
    if flip: im = im.transpose(Image.FLIP_LEFT_RIGHT)
    if turn: im = im.rotate(turn, Image.BICUBIC, expand=True)
    pad = 12; big = Image.new('RGBA', (im.width+2*pad, im.height+2*pad)); big.paste(im, (pad, pad)); A = np.asarray(big, F)/255; px, py = cam.px((x, y, 0)); x0 = round(px-big.width/2); y0 = round(py-big.height+pad)
    al = A[..., 3]; rgb = A[..., :3]
    if halo: o = np.clip(ndi.gaussian_filter(ndi.maximum_filter(al, size=2*max(1, round(cam.H/560))+1), .6)*1.15, 0, 1); k2 = al+o*(1-al); rgb = (rgb*al[..., None]+np.array([.93, .97, 1.], F)*(o*(1-al))[..., None])/np.maximum(k2, 1e-4)[..., None]; al = k2
    X0, Y0, X1, Y1 = max(x0, 0), max(y0, 0), min(x0+big.width, cam.W), min(y0+big.height, cam.H)
    if X1 <= X0 or Y1 <= Y0: return
    sl = (slice(Y0-y0, Y1-y0), slice(X0-x0, X1-x0)); img[Y0:Y1, X0:X1] = mix(img[Y0:Y1, X0:X1], rgb[sl], al[sl])

# ---------------------------------------------------------------- platforms: one real mesh, seen through the same lens
MAT = dict(deck=0, pearl=1, dark=2, line=3, blue=4, gem=5)
STONE = {0: ('#7F86BE', '#969CD0', '#ABB0DE'), 1: ('#7F82B8', '#BFC3E6', '#F3F2FF'), 2: ('#191A3A', '#2A2C58', '#474B86'), 3: ('#FFE9A6', '#FFF6D2', '#FFFFFF'), 4: ('#131B5C', '#22318E', '#3E57CC'), 5: ('#FFA63C', '#FFD777', '#FFF9E0')}
class Mesh:
    def __init__(s): s.v = []; s.m = []
    def quad(s, a, b, c, d, m): s.tri(a, b, c, m); s.tri(a, c, d, m)
    def tri(s, a, b, c, m): s.v.append((a, b, c)); s.m.append(MAT[m])
    def loft(s, rows, mats, close=True):
        """rows: outlines (lists of points) one behind the other, mats: one name per strip between two outline points."""
        for A, B in zip(rows, rows[1:]):
            for i, m in enumerate(mats): s.quad(A[i], B[i], B[i+1], A[i+1], m)
    def add(s, o, dx=0, dy=0, flip=False):
        for t, m in zip(o.v, o.m): t = [((-p[0] if flip else p[0])+dx, p[1]+dy, p[2]) for p in t]; s.v.append(tuple(t[::-1] if flip else t)); s.m.append(m)
def hull(half, tip, stations, lip=1.5):
    """A flat ship's hull. stations: x, half depth, depth of the belly, how far the belly draws in."""
    rows = []; M = Mesh()
    for x, z, b, k in stations:
        f = [(x, 0, -z), (x, 0, -z*.80), (x, 0, z*.80), (x, 0, z), (x, -.30, z), (x, -1.15, z), (x, -1.15-min(.35, b*.1), z+.35*(z > 2)), (x, -1.5-.34*b, z*.97), (x, -1.5-.66*b, z*(1-.42*k)), (x, -1.5-b, z*(1-.80*k)), (x, -1.5-b, -z*(1-.80*k)), (x, -1.5-.34*b, -z), (x, 0, -z)]; rows.append(f)
    M.loft(rows, ['deck', 'deck', 'deck', 'pearl', 'line', 'dark', 'pearl', 'pearl', 'dark', 'dark', 'dark', 'dark']); return M
def rod(points, radii, m, sides=4, turn=0.0, squash=1.0):
    """A long cut stone or an arm: rings of corners along a path in the picture plane."""
    M = Mesh(); P = [np.array(p, float) for p in points]; rings = []
    for i, (p, r) in enumerate(zip(P, radii)):
        t = P[min(i+1, len(P)-1)]-P[max(i-1, 0)]; t /= np.linalg.norm(t); n = np.array([-t[1], t[0], 0]); rings.append([tuple(p+r*(math.cos(a)*n+squash*math.sin(a)*np.array([0, 0, 1]))) for a in (turn+np.arange(sides+1)*2*math.pi/sides)])
    M.loft(rings, [m]*sides); return M
def build():
    M = Mesh(); R = [(0, 14, 5.0, .5), (7, 14, 5.0, .5), (11, 14, 9.0, .6), (17, 14, 13.5, .75), (25, 14, 13.0, .8), (40, 14, 9.6, .8), (58, 13, 6.2, .75), (68, 9.5, 4.2, .7), (76, 4.0, 2.4, .5), (80, .5, 1.0, .2)]
    H = hull(80, 0, R); M.add(H); M.add(H, flip=True)
    arm = rod([(15.5, -11, 5), (13.8, -17.0, 6), (10.0, -22.0, 5.4), (5.2, -25.4, 4)], [3.1, 2.3, 1.5, .3], 'pearl', 4, .5, .8); M.add(arm); M.add(arm, flip=True)
    M.add(rod([(0.2, -4.4, 0), (0, -9.0, 0), (.4, -15.5, 0), (-.5, -28.0, 0)], [.6, 3.5, 4.1, .05], 'gem', 7, .20)); M.add(rod([(3.2, -5, -2), (5.0, -9.5, -2), (6.2, -13, -2), (8.0, -18.5, -2)], [.6, 1.9, 1.8, .05], 'gem', 5, .5)); M.add(rod([(-3.0, -5, 1), (-4.6, -9.0, 1), (-5.6, -12, 1), (-7.6, -16.5, 1)], [.6, 1.6, 1.6, .05], 'gem', 5, .1))
    S = Mesh(); h = hull(19, 0, [(0, 9, 4.6, .8), (4, 9, 4.3, .8), (11, 9, 2.4, .6), (15.5, 6, 1.6, .5), (19, .5, .7, .2)]); S.add(h); S.add(h, flip=True); S.add(rod([(0, -5.6, 0), (0, -7.2, 0), (0, -10.6, 0)], [1.0, 1.5, .05], 'gem', 5, .3))
    for x, y in ((-41, 27), (41, 27), (0, 54)): M.add(S, x, y)
    return np.array(M.v, np.float64), np.array(M.m)
_mesh = None
def raster(cam, V, mats):
    """A plain z-buffer. Per pixel: depth, material, face, place in the world."""
    d = cam.D-V[..., 2]; X = cam.W/2+(V[..., 0]-cam.x)/(VH*d)*cam.H; Y = cam.H/2-(V[..., 1]-cam.y)/(VH*d)*cam.H; iz = 1/d; Z = np.zeros((cam.H, cam.W), F); face = np.full((cam.H, cam.W), -1, np.int32)
    ar = (X[:, 1]-X[:, 0])*(Y[:, 2]-Y[:, 0])-(X[:, 2]-X[:, 0])*(Y[:, 1]-Y[:, 0])
    for t in np.nonzero(np.abs(ar) > 1e-6)[0]:
        x, y = X[t], Y[t]; x0, x1 = max(int(x.min()), 0), min(int(x.max())+2, cam.W); y0, y1 = max(int(y.min()), 0), min(int(y.max())+2, cam.H)
        if x0 >= x1 or y0 >= y1: continue
        gx = np.arange(x0, x1)+.5; gy = (np.arange(y0, y1)+.5)[:, None]; w1 = ((gx-x[0])*(y[2]-y[0])-(x[2]-x[0])*(gy-y[0]))/ar[t]; w2 = ((x[1]-x[0])*(gy-y[0])-(gx-x[0])*(y[1]-y[0]))/ar[t]; w0 = 1-w1-w2
        z = w0*iz[t, 0]+w1*iz[t, 1]+w2*iz[t, 2]; ok = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6) & (z > Z[y0:y1, x0:x1]); Z[y0:y1, x0:x1][ok] = z[ok]; face[y0:y1, x0:x1][ok] = t
    return Z, face
def stage(cam, img, pal):
    global _mesh
    if _mesh is None: _mesh = build()
    V, mats = _mesh; Z, face = raster(cam, V, mats); on = face >= 0; n = np.cross(V[:, 1]-V[:, 0], V[:, 2]-V[:, 0]); n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9); ctr = V.mean(1); toward = np.array([cam.x, cam.y, cam.D])-ctr; n *= np.where((n*toward).sum(1) < 0, -1, 1)[:, None]
    f = face[on]; N = n[f]; m = mats[f]; dep = 1/Z[on]; P = np.stack([cam.x+cam.a[on]*VH*dep, cam.y+cam.b[on]*VH*dep, cam.D-dep], -1); C = np.array([[hx(c) for c in STONE[i]] for i in range(6)], F)
    L = np.array([.42, .72, .36]); L /= np.linalg.norm(L); q = N @ L; tone = np.where(q > .42, 2, np.where(q > -.12, 1, 0)); tone = np.where(m == 5, np.digitize(N @ np.array([.75, .35, .4]), [-.1, .5]), np.where(m == 3, 1, tone)); col = C[m, tone]
    ax = np.abs(P[:, 0]); main = P[:, 1] < 1; seam = np.zeros(len(f), bool); w = .16
    for x in (30, 52): seam |= main & (np.abs(ax-x-.35*(P[:, 1]+2)) < w)
    stripe = main & (m == 1) & (np.abs(ax-61-.6*(P[:, 1]+2)) < 1.6) & (P[:, 1] < -1.2); col = np.where(stripe[:, None], C[4, tone], col); col = np.where((seam & (m != 3) & (m != 0))[:, None], col*.55, col)
    em = np.zeros(len(f), bool)                                          # our mark on the hull: three moons on one line
    for ox, r in ((0, 1.35), (3.3, .95), (5.7, .62)): rr = np.hypot(P[:, 0]-37-ox, P[:, 1]+3.55-ox*.10); em |= np.abs(rr-r) < .17
    lx_ = P[:, 0]-37; em |= (np.abs(P[:, 1]+3.55-lx_*.10) < .11) & (lx_ > -3.4) & (lx_ < 8.6); col = np.where((em & main & (m == 1))[:, None], C[4, 1], col)
    g = np.hypot(P[:, 0], (P[:, 1]+15)*.95); glow = np.digitize(np.where(main & (m != 5) & (m != 3) & (P[:, 1] < -1.5), 1-g/30, 0), [.10, .42]); face_c = (N @ np.array([0., 0, 0])); inward = -(N[:, 0]*P[:, 0]+N[:, 1]*(P[:, 1]+15))/np.maximum(g, 1); glow = np.where((inward > .12) & ((m != 1) | (P[:, 1] < -12)), glow, 0); col = np.where((glow > 0)[:, None], np.where((m == 1)[:, None], mix(col, hx('#FFB866'), .30+.22*(glow-1)), mix(col, hx('#C4552F'), .28+.25*(glow-1))), col)
    for cx, cy in ((-41, 27), (41, 27), (0, 54)):
        g = np.hypot(P[:, 0]-cx, (P[:, 1]-cy+7)); k = (g < 6.5) & (m == 2) & (P[:, 1] > 5); col = np.where(k[:, None], mix(col, hx('#C4552F'), .45*np.ones(len(f))), col)
    out = img.copy(); full = np.zeros_like(img); full[on] = col
    # ink: where direction, material or depth breaks
    nm = np.zeros(img.shape, F); nm[on] = N; mt = np.full(face.shape, -1); mt[on] = m; dp = np.zeros(face.shape, F); dp[on] = dep; e = np.zeros(face.shape, bool)
    for ax_ in (0, 1):
        A = [slice(None)]*2; B = [slice(None)]*2; A[ax_] = slice(1, None); B[ax_] = slice(None, -1); A, B = tuple(A), tuple(B); both = on[A] & on[B]
        e[A] |= both & (((nm[A]*nm[B]).sum(-1) < .955) | (mt[A] != mt[B]) | (np.abs(dp[A]-dp[B]) > 2.5))
    line = mt == 3; e &= ~line; e &= mt != 0; gem = mt == 5; k = cam.H/1080; w1 = max(1, round(1.2*k)); e = ndi.binary_dilation(e, iterations=max(1, w1//2)) & on & ~line & (mt != 0)
    ink = hx('#1A0F24'); full[e & ~gem] = full[e & ~gem]*.25+ink*.75; full[e & gem] = full[e & gem]*.45+hx('#E0762A')*.55
    solid = ndi.binary_dilation(on, iterations=max(1, round(1.9*k))); out[solid] = ink; out[on] = full[on]
    # only energy glows: the lines you can stand on and the splinters
    E = np.where((line | gem)[..., None], full, 0); r = 7*k; sm = ndi.zoom(E[::4, ::4], (1, 1, 1), order=0); sm = np.stack([ndi.gaussian_filter(sm[..., i], r/4*1.6) for i in range(3)], -1); big = np.asarray(Image.fromarray((np.clip(sm, 0, 1)*255).astype(np.uint8)).resize((cam.W, cam.H), Image.BILINEAR), F)/255; return out+(1-out)*big*.55

CAST = {'near': [('high_five', -52, 0, True, 0), ('skip', -8, 17, False, 8), ('humph', 42, 27, False, 0), ('qualm', 62, 4, False, 0)],
        'wide': [('high_five', -16, 0, True, 0), ('skip', -112, 20, False, -14), ('humph', 106, 52, False, 0), ('qualm', 40, 27, False, 0)]}
VIEW = {'near': REF, 'wide': (0.0, 26.0, 170.0)}

def save(img, path, size=None):
    im = Image.fromarray((np.clip(img, 0, 1)*255+.5).astype(np.uint8)); im = im.resize(size, Image.LANCZOS) if size else im; os.makedirs(os.path.dirname(path), exist_ok=True); im.save(path); return im
def paint(view, W, H, pname, people=True):
    pal = PAL[pname]; cam = Cam(*VIEW[view], W, H); img = sky(cam, pal)
    moon(cam, img, 2, pal); moon(cam, img, 1, pal); img = star(cam, img); img = ships(cam, img); moon(cam, img, 0, pal); img = windows(cam, img)
    for at, r, sd in ROCKS: img = rock(cam, img, at, r, sd, sd*.7)
    img = shaft(cam, img, pal)
    try: img = stage(cam, img, pal)
    except NameError:
        im = Image.fromarray((np.clip(img, 0, 1)*255).astype(np.uint8)); d = ImageDraw.Draw(im)
        for x0, x1, y in ((-80, 80, 0), (-60, -22, 27), (22, 60, 27), (-19, 19, 54)):
            p, q = cam.px((x0, y, 0)), cam.px((x1, y-(9 if y == 0 else 3), 0)); d.rectangle([*p, *q], fill='#D9DDF2'); d.rectangle([*p, q[0], p[1]+cam.H*.006], fill=pal['line'])
        img = np.asarray(im, F)/255
    if people:
        for n, x, y, *_r in CAST[view]:                                   # a flat shadow under whoever stands on something
            if (y == 0 and abs(x) < 80) or y == 27: w = WHO[n]*.42; img = polys(cam, img, [([cam.see((x+w*math.cos(t), y+.02, w*.40*math.sin(t)))[0] for t in np.linspace(0, 2*math.pi, 40)], '#1A0F3A', .42)])
        for c in CAST[view]: put(cam, img, *c)
    return img
def check(cam, img):
    """How much of the picture behind the fight lies in the band of lightness where fighters sink in (L* 45 to 65)?"""
    X = cam.x+cam.a*cam.h; Y = cam.y+cam.b*cam.h; z = (np.abs(X) < 120) & (Y > 0) & (Y < 110); L = lab_l(img[z]); return dict(dark=round(float((L <= 42).mean()), 3), middle=round(float(((L > 45) & (L < 65)).mean()), 3), light=round(float((L >= 70).mean()), 3), light_mean=round(float(L[L >= 70].mean()), 1), dark_mean=round(float(L[L <= 42].mean()), 1))
def grey(path_in, size): im = Image.open(path_in).convert('RGB').resize(size, Image.LANCZOS); a = np.asarray(im, F)/255; L = lab_l(a)/100; return Image.fromarray((np.clip(L, 0, 1)*255).astype(np.uint8)).convert('RGB')
def tests():
    """One sheet: grey at 320 x 180 (also twice as large, unsoftened) and a phone, 844 x 390, in colour and grey, camera far back."""
    n, w, p = (f'{OUT}/arena_c{x}.png' for x in ('', '_far', '_phone')); S = Image.new('RGB', (1728, 1100), '#10122A')
    for i, f in enumerate((n, w)): g = grey(f, (320, 180)); g.save(f'{OUT}/arena_c_grey{["", "_far"][i]}.png'); S.paste(g.resize((854, 480), Image.NEAREST), (10+i*854, 10)); S.paste(g, (10+i*854, 500))
    S.paste(Image.open(p), (10, 700)); S.paste(grey(p, (844, 390)), (864, 700)); S.save(f'{OUT}/arena_c_test.png')
if __name__ == '__main__':
    A = sys.argv[1:]; sc = float(A[0]) if A else 2.0; what = A[1] if len(A) > 1 else 'all'; pn = A[2] if len(A) > 2 else 'dawn'; W, H = int(1920*sc), int(1080*sc); tmp = os.environ.get('OUTDIR', OUT)
    if what == 'test': tests()
    elif what == 'all':
        save(paint('near', W, H, pn), f'{OUT}/arena_c.png', (1920, 1080)); print('near', flush=True); save(paint('wide', W, H, pn), f'{OUT}/arena_c_far.png', (1920, 1080)); print('far', flush=True)
        save(paint('wide', 844*2, 390*2, pn), f'{OUT}/arena_c_phone.png', (844, 390)); tests(); print('tests', flush=True)
    elif what == 'empty': save(paint('near', W, H, pn, False), f'{tmp}/arena_c_empty.png', (min(W, 1920), min(H, 1080)))
    else: save(paint(what, W, H, pn), f'{tmp}/arena_c_{what}_{pn}.png', (min(W, 1920), min(H, 1080)))

"""QUALM, direction B: THE COMET. Concept sheet, version 3.
python3 art/concepts/v3/qualm_b.py            -> out/concepts/v3/qualm_b.png and qualm_b_figure.png
python3 art/concepts/v3/qualm_b.py work OUT.png pose [px per unit] [x0 y0 x1 y1 in units]   a look at one pose
Units: she would stand 14 high (6.8 heads). Body space: +z front, +y up, +x HER LEFT. She looks to the left of the picture, so her left side is on our side.
A solid figure on a skeleton: body and face from distance functions, hair and mantle as blades along curves, meteorite glass and moon as broken hulls."""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import qualm_b_render as R
from qualm_b_render import V, nrm, ypr, frame, mat4, Mat, Cam, Part, net, blade, hull, pen, deco, put, fill, cap, ell, smin, smax, curve, patch, seam, segd, poly_sd, extrude, sheet_, ROOT
from PIL import Image
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
OUT = os.path.join(ROOT, 'out/concepts/v3'); WORK = OUT+'/work_qualm_b'; os.makedirs(WORK, exist_ok=True)
INK = '#1a0f24'; ICE = '#9FE4FF'; PALE = '#DDF7FF'; DEEPICE = '#2B6FB8'
MATS = dict(
    skin=Mat('#CEDCEC', '#6E86B6', '#2E4278', '#F3F9FF', '#2f3f74', th=.12, dth=-.45, glow=1), lip=Mat('#6A72A8', '#3E4680', '#2B2F62', '#B9C6EE', '#22244e', th=.1), brow=Mat('#1b1f45', '#1b1f45', '#1b1f45', flat=True),
    eye=Mat('#FFFFFF', '#FFFFFF', '#FFFFFF', flat=True, line='#1a0f24'), eye2=Mat(ICE, ICE, ICE, flat=True), eyesh=Mat('#8FC6EA', '#8FC6EA', '#8FC6EA', flat=True), lip2=Mat('#3B4279', '#2A3063', '#1C2048', '#6d78b4', '#1a1c42', th=.1), lidsh=Mat('#2c3570', '#2c3570', '#2c3570', flat=True), ink=Mat(INK, INK, INK, flat=True),
    suit=Mat('#384068', '#23284B', '#151932', '#6B78AE', '#101226', th=.26, dth=-.30), edge=Mat('#6F8AD0', '#4d63a6', '#33457c', th=.1), cloth=Mat('#262D56', '#171B3B', '#0D1026', '#46568F', '#4d63a6', th=.22, dth=-.60), lining=Mat('#2F6FC0', '#1E4690', '#142A62', '#8CCBF6', '#0f2456', th=.10, own=(-.5, .55, .65)),
    glass=Mat('#46568F', '#1F2650', '#0D1029', '#BFE6FF', '#7fa3e6', th=.30, gloss=1), glass2=Mat('#2F3A6C', '#181C40', '#0B0D26', '#8FC4FF', '#5a78c0', th=.3, gloss=1),
    hairhi=Mat('#7FB6EE', '#4A6FC0', '#263A7C', '#D8F2FF', '#263A7C', th=.1),
    hair=Mat('#2C3880', '#1A1F52', '#101336', '#7FB2F2', '#0c0e29', th=.22, dth=-.25, rim='#4F74CC', glow=0), moon=Mat('#D3DAE8', '#8B96B8', '#4A527E', '#F4F8FF', '#4b527e', th=.60, dth=.05), core=Mat('#4A5788', '#283060', '#161A3C', '#A8D6FF', '#6f8fd6', th=.12, dth=-.1),
    ice=Mat(ICE, ICE, ICE, flat=True, line='#1F5CA6', cast=False), ice2=Mat(PALE, PALE, PALE, flat=True, line='#1F5CA6', cast=False), ice3=Mat('#FFFFFF', '#FFFFFF', '#FFFFFF', flat=True, line='#1F5CA6', cast=False), iced=Mat(DEEPICE, DEEPICE, DEEPICE, flat=True, line='#163C7C', cast=False),
    star=Mat('#FFFFFF', '#BDEBFF', '#6CC0F5', '#FFFFFF', '#2B6FB8', th=.62, dth=.10, own=(-.45, .30, .84), edge='#1F5CA6', cast=False, glow=0),
    icem=Mat('#5FB2EE', '#5FB2EE', '#5FB2EE', flat=True, line='#1F5CA6', cast=False), claw=Mat('#3A4680', '#1C2150', '#0E1030', '#BFE6FF', '#7fa3e6', th=.2, gloss=1),
    suitd=Mat('#1C2040', '#151932', '#0f1228', flat=False, th=.26), clothd=Mat('#0D1026', '#0D1026', '#0D1026', flat=True),
    pearl=Mat('#F2F1F6', '#B3B4CF', '#757AA6', '#FFFFFF', '#6d719c', th=.2))

# ==================== skeleton ====================
REST = dict(pelvis=(0, 7.25, 0), waist=(0, 7.95, 0), chest=(0, 8.75, 0), neck=(0, 11.25, -.14), head=(0, 12.98, .16), sh=(1.42, 10.92, -.10), hip=(.68, 7.02, 0))
LU, LF, LT, LS = 2.72, 2.42, 3.42, 3.30
def ik(a, c, l1, l2, hint):
    a, c = V(*a), V(*c); d = c-a; L = np.linalg.norm(d); m = min(L, (l1+l2)*.9985)
    if L > m+1e-6: print(f'  ik: {L:.2f} wanted, {l1+l2:.2f} possible'); c = a+d/L*m
    u = d/L; k = (l1*l1-l2*l2+m*m)/(2*m); h = math.sqrt(max(l1*l1-k*k, 0)); v = V(*hint); v = nrm(v-u*(v @ u)); return a+u*k+v*h, c, v
def skeleton(root=(0, 0, 0), yaw=-46, tilt=0, pel=(0, 0, 0), waist=(0, 0, 0), chest=(0, 0, 0), neck=(0, 0, 0), head=(0, 0, 0), headw=None, handL=None, handR=None, footL=None, footR=None, elbL=(.6, -.4, -1), elbR=(-.6, -.4, -1), kneeL=(.2, 0, 1), kneeR=(-.2, 0, 1), lift=(0, 0), **_):
    """Turns in degrees (yaw, pitch, roll) in the body; head turn is measured against the root, so it stays on the opponent. hand = (wrist, direction of the fingers, direction of the back of the hand), foot = (ankle, direction of the toes)."""
    B = {}; Q = R.rot((0, 0, 1), tilt) @ ypr(yaw); o = V(*root); W = lambda p: o+Q @ V(*p); r = REST; d = lambda a, b: V(*r[b])-V(*r[a])
    Rp = Q @ ypr(*pel); op = W(r['pelvis']); B['root'] = mat4(Q, o); B['pelvis'] = mat4(Rp, op); Rw = Rp @ ypr(*waist); ow = op+Rp @ d('pelvis', 'waist'); B['waist'] = mat4(Rw, ow)
    Rc = Rw @ ypr(*chest); oc = ow+Rw @ d('waist', 'chest'); B['chest'] = mat4(Rc, oc); Rn = Rc @ ypr(*neck); on = oc+Rc @ d('chest', 'neck'); B['neck'] = mat4(Rn, on); Rh = Q @ ypr(*head) if headw is None else ypr(*headw); oh = on+Rn @ d('neck', 'head'); B['head'] = mat4(Rh, oh)
    for s, k, h, e, f, kn, li in ((1, 'L', handL, elbL, footL, kneeL, lift[0]), (-1, 'R', handR, elbR, footR, kneeR, lift[1])):
        sh = oc+Rc @ (V(s*r['sh'][0], r['sh'][1]+li, r['sh'][2])-V(*r['chest'])); h = h or ((s*2.1, 6.1, .3), (0, -1, 0), (s, 0, 0)); el, w, hv = ik(sh, W(h[0]), LU, LF, Q @ V(*e)); B['ua'+k] = mat4(frame(sh-el, -hv), sh); B['fa'+k] = mat4(frame(el-w, -hv), el)
        B['ha'+k] = mat4(Q @ frame(-V(*h[1]), V(*h[2])), w, 1.13); B['pad'+k] = mat4(Rc @ R.rot((0, 0, 1), s*li*14), sh)
        hj = op+Rp @ (V(s*r['hip'][0], r['hip'][1], 0)-V(*r['pelvis'])); f = f or ((s*.62, .75, 0), (0, -.35, 1)); kj, an, kv = ik(hj, W(f[0]), LT, LS, Q @ V(*kn)); B['th'+k] = mat4(frame(hj-kj, kv), hj); B['sn'+k] = mat4(frame(kj-an, kv), kj); B['ft'+k] = mat4(frame(-(Q @ V(*f[1])), kv), an)
    return B
def loc(B, b, p): return (p-B[b][:3, 3]) @ B[b][:3, :3]
def at(B, b, p): return B[b][:3, :3] @ V(*p)+B[b][:3, 3]

# ==================== the body, one smooth form in the pose ====================
def torso_f(B):
    """Chest, waist and hips; local coordinates are rest coordinates minus the pivot."""
    rc, rp, rw = V(*REST['chest']), V(*REST['pelvis']), V(*REST['waist'])
    def f(p):
        c = loc(B, 'chest', p)+rc; ab = lambda q: np.stack([np.abs(q[:, 0]), q[:, 1], q[:, 2]], 1); a = ab(c)
        d = ell(c, (0, 9.72, -.06), (1.08, 1.42, .78)); d = smin(d, cap(a, (0, 10.78, -.10), (1.12, 10.86, -.12), .50, .40), .45); d = smin(d, cap(a, (.10, 11.45, -.20), (1.10, 11.05, -.18), .34, .24), .30)
        d = smin(d, ell(a, (.47, 9.98, .46), (.46, .50, .44)), .28); d = smin(d, ell(a, (.62, 9.7, -.42), (.56, .95, .36)), .3)
        w = loc(B, 'waist', p)+rw; d = smin(d, ell(w, (0, 8.25, -.02), (.80, 1.00, .56)), .55)
        q = loc(B, 'pelvis', p)+rp; b = ab(q); h = ell(q, (0, 7.32, -.04), (1.22, .82, .74)); h = smin(h, ell(b, (.50, 6.98, -.40), (.60, .66, .50)), .3); h = smin(h, ell(b, (.80, 6.95, .02), (.52, .72, .54)), .3); return smin(d, h, .50)
    return f
def neck_f(B):
    n = B['neck'][:3, 3]; h0 = at(B, 'head', (0, -.55, -.30)); Rn = B['neck'][:3, :3]; a = n+Rn @ V(0, -.25, 0)
    def f(p):
        d = cap(p, a, h0, .47, .40)
        for s in (-1, 1): d = smin(d, cap(p, at(B, 'chest', (s*.14, 2.36, .42)), at(B, 'head', (s*.48, -.42, -.42)), .10, .13), .16)
        return d
    return f
def leg_f(B, k):
    s = 1 if k == 'L' else -1; T, S = B['th'+k], B['sn'+k]
    def f(p):
        t = loc(B, 'th'+k, p); d = cap(t, (0, .1, 0), (0, -LT, .02), .66, .42); d = smin(d, ell(t, (s*.12, -1.0, .06), (.62, 1.5, .64)), .3); d = smin(d, ell(t, (-s*.06, -2.55, .16), (.42, .75, .40)), .25)
        c = loc(B, 'sn'+k, p); e = cap(c, (0, 0, .02), (0, -LS, 0), .38, .235); e = smin(e, ell(c, (s*.02, -.95, -.20), (.42, .98, .40)), .28); e = smin(e, ell(c, (0, -.02, .20), (.30, .34, .24)), .15); return smin(d, e, .22)
    return f
def arm_f(B, k):
    s = 1 if k == 'L' else -1
    def f(p):
        u = loc(B, 'ua'+k, p); d = cap(u, (0, 0, 0), (0, -LU, 0), .42, .27); d = smin(d, ell(u, (s*.02, -.30, 0), (.46, .62, .46)), .2); d = smin(d, ell(u, (0, -1.35, .10), (.33, .80, .33)), .2)
        w = loc(B, 'fa'+k, p); e = cap(w, (0, 0, 0), (0, -LF, 0), .28, .18); e = smin(e, ell(w, (s*.03, -.62, .02), (.33, .74, .31)), .2); return smin(d, e, .16)
    return f
def box_of(B, keys, pad): P = np.array([B[k][:3, 3] if isinstance(k, str) else k for k in keys]); return P.min(0)-pad, P.max(0)+pad

# ==================== the head: local origin between the eyes at the middle of the skull, 2.06 high ====================
def head_f(p):
    a = np.stack([np.sqrt(p[:, 0]**2+.0009), p[:, 1], p[:, 2]], 1); x, y, z = a.T
    d = ell(p, (0, .26, -.14), (.72, .77, .90)); d = smin(d, ell(p, (0, .12, .16), (.61, .64, .67)), .25)                    # skull, forehead
    d = smin(d, ell(p, (0, -.34, .20), (.51, .58, .60)), .22)                                                              # face
    d = smin(d, cap(a, (.50, -.34, -.12), (.42, -.60, .08), .13, .115), .18); d = smin(d, cap(a, (.42, -.60, .08), (.06, -.965, .60), .11, .085), .18)   # jaw
    d = smin(d, ell(p, (0, -.68, .52), (.27, .34, .265)), .14); d = smin(d, ell(p, (0, -.945, .655), (.105, .095, .10)), .10)   # teeth and chin
    d = smin(d, ell(a, (.405, -.225, .50), (.18, .085, .20), ypr(38, 0, 0)), .15)                                           # cheekbone
    d = smin(d, cap(a, (.09, .17, .81), (.50, .225, .585), .070, .055), .11)                                                # brow
    d = smax(d, -ell(a, (.27, .0, .95), (.235, .125, .225), ypr(20, 0, 0)), .08)                                            # socket
    d = smin(d, ell(a, (.265, -.015, .575), (.20, .125, .150), ypr(14, 0, 0)), .04)                                         # the ball under the lids
    n = cap(p, (0, .10, .785), (0, -.305, .965), .046, .066); n = smin(n, ell(p, (0, -.335, .965), (.074, .066, .080)), .05); n = smin(n, ell(a, (.080, -.362, .87), (.048, .044, .068)), .045); d = smin(d, n, .085)   # nose
    d = smax(d, -ell(p, (0, -.432, .955), (.13, .030, .09)), .03)
    d = smin(d, ell(a, (.055, -.585, .805), (.12, .034, .050), ypr(24, 0, -8)), .04); d = smin(d, ell(p, (0, -.672, .790), (.125, .043, .052)), .05); d = smax(d, -cap(a, (0, -.626, .868), (.175, -.620, .765), .010, .007), .02); return d
front = lambda S: S.l[:, 2] > .25
EYE = [(.112, -.066, 1), (.185, -.008), (.285, .034), (.440, .076, 1), (.375, -.012), (.285, -.050), (.185, -.068)]
def face_paint(lid=0., brow=0., mouth=0., look=(0., 0.)):
    """lid: how far the upper lid is closed. brow: lower and steeper."""
    q = lambda x, y: (x, y-lid*max(0, y+.05)*8); E = [(q(*e[:2]) if i in (1, 2) else e[:2])+tuple(e[2:]) for i, e in enumerate(EYE)]; up = [e[:2] for e in E[:4]]
    def iris(S):
        for sg in (1, -1):
            c = V(sg*.268-.012+look[0], .006+look[1]); d = np.hypot(S.l[:, 0]-c[0], (S.l[:, 1]-c[1])); m = front(S) & (S.l[:, 0]*sg > 0) & (S.m == S.eye); S.set(m & (d < .050), 'eye2'); S.set(m & (d < .031), 'eye')
    def note(S): S.eye = R_index('eye')
    return [
        fill([(0, -.16), (.055, -.20), (.085, -.27, 1), (.13, -.17), (.26, -.150), (.345, -.33, 1), (.43, -.16), (.60, -.135), (.95, -.30, 1), (.95, 1.3, 1), (0, 1.3, 1)], dark=1, mir=True, smooth=6),   # upper face in shadow
        fill([(0, .47, 1), (.16, .56), (.34, .50), (.50, .20), (.545, -.05, 1), (.60, .05, 1), (.66, -.42, 1), (.95, -.30, 1), (.95, 1.3, 1), (0, 1.3, 1)], dark=2, mir=True, smooth=6),
        fill([(.40, -.46), (.56, -.30), (.60, -.42), (.30, -.74, 1)], dark=1, mir=True, smooth=6),                                                                             # hollow cheek
        fill([(.055, .12), (.085, -.02), (.11, -.095), (.22, -.105), (.37, -.075), (.47, .02), (.60, .16, 1), (.42, .20), (.20, .155)], dark=2, mir=True, smooth=6, where=front),  # the eye lies in the dark
        fill(E, 'eye', mir=True, smooth=8, where=front), note, iris,
        fill([(.112, -.062, 1), *[(x, y) for x, y in up[1:3]], (.440, .076, 1), (.29, .010), (.19, -.030)], 'eyesh', mir=True, smooth=6, where=lambda S: front(S) & np.isin(S.m, [R_index('eye'), R_index('eye2')])),
        pen([(.092, -.084), *up[1:3], (.445, .082), (.54, .138)], [.012, .030, .042, .040, .002], mir=True, where=front),                                                                       # upper lid
        pen([(.135, -.062), (.20, -.066), (.29, -.052), (.38, -.012), (.43, .055)], [.004, .010, .014, .012, .006], mir=True, where=front),                                                      # lower lid
        pen([(.180, .052), (.26, .094), (.36, .118), (.47, .136)], [.002, .010, .012, .003], mir=True, where=front),                                                                               # fold of the lid
        fill([(.052, .034-brow*.03, 1), (.070, .112-brow*.03), (.26, .215), (.43, .278), (.63, .232, 1), (.43, .236), (.26, .162), (.115, .056-brow*.03)], 'brow', mir=True, smooth=8, where=front),
        pen([(.022, .035), (.032, .10), (.020, .16)], .012, mir=True, where=front), 
        fill([(-.172, -.618, 1), (-.055, -.570), (0, -.585), (.055, -.570), (.172, -.618, 1), (.07, -.622), (0, -.628), (-.07, -.622)], 'lip2', smooth=6, where=front),
        fill([(-.150, -.632, 1), (0, -.636), (.150, -.632, 1), (.075, -.700), (0, -.712), (-.075, -.700)], 'lip', smooth=6, where=front),
        pen([(-.200, -.640-mouth), (-.165, -.622), (-.07, -.624), (0, -.632), (.07, -.624), (.165, -.622), (.205, -.645-mouth)], [.004, .014, .015, .020, .015, .014, .004], where=front),
        pen([(-.05, -.742), (0, -.750), (.05, -.742)], .012, where=front, ink=False),
        pen([(.040, -.392), (.068, -.402), (.100, -.385), (.118, -.350)], [.004, .022, .016, .003], mir=True, where=front),
    ]
R_index = lambda n: list(MATS).index(n)
def head_parts(**k):
    return [put(deco(net('head', head_f, (-1, -1.25, -1.35), (1, 1.2, 1.25), h=.028, mat='skin'), *face_paint(**k)), 'head')]

# ==================== the comet: hair and mantle run together into one sickle ====================
SICKLE = [(-1.0, 14.35, -.6), (1.0, 15.0, -1.3), (3.4, 14.25, -1.9), (5.35, 11.9, -2.3), (6.25, 8.5, -2.4), (5.95, 4.9, -2.1), (4.35, 1.75, -2.0), (1.5, -.35, -1.5), (-2.0, -1.15, -.2), (-5.0, -.65, .9), (-6.9, .75, 1.5)]
class Sweep:
    """The middle line of the tail. pt(t, f, z): t along (0 = crown, 1 = point), f across (-1 outer edge .. 1 inner edge, the side of the body), z = depth."""
    def __init__(s, P=SICKLE, W=((0, .35), (.12, .75), (.28, 1.0), (.45, 1.15), (.62, 1.45), (.76, 1.30), (.88, .75), (1, 0))): s.C = curve(P, 200); s.x = np.linspace(0, 1, 200); T = nrm(np.gradient(s.C, axis=0)); s.N = nrm(np.stack([T[:, 1], -T[:, 0], 0*T[:, 0]], 1)); s.W = np.array(W).T
    def pt(s, t, f=0, z=0): i = lambda A: np.array([np.interp(t, s.x, A[:, k]) for k in range(3)]); return i(s.C)+i(s.N)*f*np.interp(t, *s.W)+V(0, 0, z)
    def w(s, t): return np.interp(t, *s.W)
def light(T0, T1, start=.42, K=4, seed=0, full=.86, side=0, grow=.34):
    """Light of a comet: streaks that begin as points in the dark and grow together towards the point of the tail. T0, T1 = where this strip lies on the whole tail."""
    r = np.random.default_rng(seed); st = [((k+.5+r.uniform(-.22, .22))/K, start+r.uniform(0, .20), r.uniform(.8, 1.3)) for k in range(K)]
    def f(S):
        u, v = S.uv.T; T = T0+(T1-T0)*v; h = np.zeros(len(u)); q = np.zeros(len(u))
        for uc, ts, g in st:
            a = np.clip((T-ts)/grow, 0, 1); w = (.62/K)*g*a**.75; d = 1-np.abs(u-uc-.03*np.sin(T*18+seed))/np.maximum(w, 1e-4); d[a <= 0] = -9; m = d > h; h = np.maximum(h, np.where(d > 0, d, 0)); q = np.where(m, np.minimum(a, 1), q)
        a = np.clip((T-full)/.10, 0, 1); base = a > .5+.45*np.sin(u*K*6.3+seed); S.set(base | ((S.e < .085) & (T > start+.12)), 'iced'); S.set(h > 0, 'iced'); S.set((h > .26) & (q > .16), 'ice'); S.set((h > .60) & (q > .42), 'ice2'); S.set((h > .80) & (q > .75), 'ice3')
    return f
def strands(K=5, seed=0, v1=1.0):
    """Quiet lines that follow the hair."""
    r = np.random.default_rng(seed+77); st = [(r.uniform(.1, .9), r.uniform(0, .6)*v1, r.uniform(.15, .4)*v1, r.integers(0, 3)) for _ in range(K)]
    def f(S):
        u, v = S.uv.T
        for uc, a, l, kd in st: x = (v-a)/l; m = (x > 0) & (x < 1); d = np.abs(u-uc)*S.w; S.line(np.where(m, d/np.maximum(np.sqrt(np.clip(4*x*(1-x), 0, 1)), .15), 9), 1.5 if kd else 2.2)
    return f
def gloss(v0, v1, K=4, seed=0, mat='hairhi'):
    """A broken band of cold shine across a lock."""
    r = np.random.default_rng(seed+5); st = [((k+.5)/K+r.uniform(-.08, .08), r.uniform(-.3, .3), r.uniform(.5, 1), r.uniform(.05, .11)) for k in range(K)]
    def f(S):
        u, v = S.uv.T
        for uc, o, l, w in st: c = (v0+v1)/2+o*(v1-v0); x = (v-c)/((v1-v0)*.5*l); m = np.abs(x) < 1; S.set(m & (np.abs(u-uc) < w*(1-np.abs(x)**1.6)), mat)
    return f
def lock(name, P, face, seed=0, tail=None, th=.34, ridge=.35, sh=None, n=46, mat='hair', K=5, bone='world', **k):
    p = blade(name, P, face, th=th, ridge=ridge, n=n, mat=mat, bone=bone, **k); w = max(q[3] for q in P)*2; p.recv = False; p.soft = True; deco(p, lambda S: setattr(S, 'w', w), strands(K, seed), *([gloss(*sh, seed=seed)] if sh else []), *([light(*tail[:2], seed=seed, **(tail[2] if len(tail) > 2 else {}))] if tail else [])); return p
def scalp_f(p):
    x, y, z = np.abs(p[:, 0]), p[:, 1], p[:, 2]; d = head_f(p)-.045-.05*np.clip(y, 0, 1); line = np.where(z > .14, y-(.70-.10*np.exp(-(x/.10)**2)+.10*np.clip((x-.12)/.25, 0, 1)-1.15*np.clip(x-.47, 0, 1)**1.0*2.2), 1); return smax(d, -line*.6, .04)
def hair_parts(B, sw):
    """Roots on the skull, then out into the sweep."""
    o = [put(net('scalp', scalp_f, (-1, -.8, -1.4), (1, 1.3, 1.2), h=.035, mat='hair'), 'head')]; h = lambda x, y, z, w: (*at(B, 'head', (x, y, z)), w); s = lambda t, f, z, w: (*sw.pt(t, f, z), w)
    side, up = (-.2, .35, 1), (-.3, .8, .6)
    # behind: the far side of the head and the long outer locks
    o.append(lock('h_far', [h(-.42, .80, .30, .10), h(-.60, .95, -.35, .30), h(-.40, 1.05, -1.1, .42), s(.13, -.55, -.7, .50), s(.24, -.85, -.6, .42), s(.34, -1.25, -.4, .22), s(.42, -1.9, -.2, 0)], up, 1, (0, .42, dict(start=.27, K=3, full=.5, grow=.16)), sh=(.22, .36)))
    o.append(lock('h_out', [h(-.10, .92, -.2, .15), h(-.15, 1.16, -.95, .45), s(.12, -.10, -.4, .62), s(.24, -.35, -.2, .66), s(.38, -.42, 0, .62), s(.52, -.45, 0, .60), s(.66, -.45, 0, .60), s(.80, -.42, 0, .42), s(.93, -.3, 0, .16), s(1, 0, 0, 0)], up, 2, (0, 1), n=80, sh=(.10, .19), K=9))
    o.append(lock('h_in', [h(.35, .40, -.95, .15), h(.40, .45, -1.35, .42), s(.17, .75, -.1, .50), s(.27, .55, .3, .58), s(.40, .40, .5, .56), s(.54, .38, .5, .58), s(.68, .40, .5, .55), s(.82, .4, .5, .34), s(.95, .3, .4, 0)], side, 3, (0, .95), n=80, sh=(.17, .26), K=8))
    o.append(lock('h_low', [h(.45, -.05, -.75, .12), h(.45, -.25, -1.25, .32), s(.19, 1.48, .1, .42), s(.28, 1.36, .2, .36), s(.37, 1.35, .3, .20), s(.45, 1.5, .3, 0)], side, 4, (0, .45, dict(start=.28, K=3, full=.5, grow=.16)), sh=(.22, .36)))
    # over the skull, from the hairline back: the near side
    o.append(lock('h_top', [h(-.04, .70, .76, .02), h(.02, .93, .55, .22), h(.05, 1.14, -.05, .38), h(.02, 1.12, -.75, .46), s(.10, .15, 0, .52), s(.20, .10, .1, .46), s(.30, -.05, .2, .34), s(.40, -.35, .3, 0)], up, 5, (0, .40, dict(start=.27, K=3, full=.5, grow=.14)), sh=(.10, .24), K=7))
    o.append(lock('h_mid', [h(.22, .80, .66, .02), h(.42, .90, .30, .20), h(.60, .86, -.30, .32), h(.55, .80, -1.0, .42), s(.13, .70, .2, .46), s(.22, .55, .3, .40), s(.31, .40, .4, .22), s(.38, .65, .4, 0)], side, 6, (0, .38, dict(start=.25, K=3, full=.5, grow=.14)), sh=(.16, .30), K=7))
    o.append(lock('h_side', [h(.52, .50, .46, .02), h(.64, .42, .24, .14), h(.76, .32, -.22, .25), h(.66, .28, -.95, .36), s(.15, 1.35, .3, .36), s(.22, 1.35, .4, .26), s(.30, 1.65, .5, 0)], side, 7, (0, .30, dict(start=.20, K=3, full=.4, grow=.12)), sh=(.20, .36), K=6))
    o.append(lock('h_tem', [h(.34, .73, .64, .02), h(.50, .70, .46, .15), h(.665, .62, .08, .25), h(.72, .56, -.50, .30), h(.55, .50, -1.15, .32), s(.16, 1.05, .35, .34), s(.24, 1.0, .5, .24), s(.33, 1.0, .5, 0)], side, 17, (0, .33, dict(start=.22, K=3, full=.45, grow=.12)), sh=(.24, .38), K=5))
    # one lock on each side falls in front of the ear and hooks towards the opponent
    o.append(lock('h_hookL', [h(.52, .46, .40, .02), h(.70, .16, .22, .11), h(.755, -.25, .10, .14), h(.76, -.70, .10, .12), h(.70, -1.10, .28, .07), h(.52, -1.36, .62, 0)], (.8, 0, .6), 8, None, sh=(.25, .40), K=3)); o.append(lock('h_hookR', [h(-.50, .50, .46, .02), h(-.665, .22, .30, .09), h(-.70, -.20, .26, .11), h(-.66, -.65, .42, .08), h(-.55, -1.02, .80, 0)], (-.8, 0, .6), 9, None, K=2))
    return o

# ==================== broken things: meteorite glass, moon, the star shard ====================
def clip(P, planes, n=6000, seed=0):
    """Corner points of a convex body cut by half spaces a.x <= b. None if nothing is left."""
    P = np.asarray(P, float); E = ConvexHull(P).equations; Hs = np.concatenate([E, np.array([[*nrm(a), -b/np.linalg.norm(a)] for a, b in planes]).reshape(-1, 4)]); r = linprog((0, 0, 0, -1), A_ub=np.column_stack([Hs[:, :3], np.ones(len(Hs))]), b_ub=-Hs[:, 3], bounds=[(None, None)]*3+[(0, None)])   # the middle of the largest ball that fits
    if r.status or r.x[3] < .008: return None
    return HalfspaceIntersection(Hs, r.x[:3]).intersections
def broken(name, P, cuts, gap=.07, mat='glass', core='ice', bone='root', shrink=.90, slip=.05, seed=0, drop=()):
    """A convex body that broke along clean faces: every piece moved a little, cold light between them. cuts = (point, normal)."""
    P = np.asarray(P, float); r = np.random.default_rng(seed); c = P.mean(0); o = []
    for k in range(2**len(cuts)):
        if k in drop: continue
        pl = [((1 if k >> i & 1 else -1)*nrm(n), (1 if k >> i & 1 else -1)*(nrm(n) @ V(*p))-gap/2) for i, (p, n) in enumerate(cuts)]; q = clip(P, pl, seed=k)
        if q is None: continue
        d = nrm(q.mean(0)-c)*slip*r.uniform(.2, 1.2); q = q+d; p = hull(f'{name}{k}', q, mat, bone); o.append(p)
    if core: q = hull(name+'core', c+(P-c)*shrink, core, bone); q.ink = 0; o.append(q)
    return o
def crystal(name, a, b, r, sides=6, mat='glass', bone='root', seed=0, fat=.32, flat=.6, up=(0, 0, 1), butt=.55, bend=0.):
    """A splinter: blunt broken end at a, point at b, widest at the share fat. flat = thickness against width; up = where the broad side looks. bend moves the point sideways (hook)."""
    a, b = V(*a), V(*b); F = frame(b-a, up); L = np.linalg.norm(b-a); g = np.random.default_rng(seed); P = []
    for y, k in ((0, butt), (fat, 1.0), (fat+.30, .66)):
        for i in range(sides): t = 2*np.pi*(i+g.uniform(-.22, .22))/sides; q = k*r*g.uniform(.88, 1.10); P.append(a+F @ V(q*math.cos(t)+bend*L*y*y*.6, y*L+g.uniform(-.05, .05)*L*(y > 0)+(g.uniform(-.09, .09)*L if y == 0 else 0), q*flat*math.sin(t)))
    P.append(b+F @ V(bend*L, 0, 0)); return hull(name, P, mat, bone)
def tiles(*m):
    """Every flat face gets one of the materials in turn: a crystal that shines by itself."""
    def f(S):
        for g in np.unique(S.g): S.set(S.g == g, m[int(g) % len(m)])
    return f
def starshard(bone, a, b, r):
    """The shard she took: a crystal driven in up to the middle, still in the torn setting it was broken out of."""
    a, b = V(*a), V(*b); F = frame(a-b, (.3, 0, 1)); L = np.linalg.norm(a-b); W = lambda x, y, z: b+F @ V(x, y, z); g = np.random.default_rng(12); P = []
    for y, k, n in ((0, .30, 5), (.30*L, .82, 6), (.56*L, 1.0, 6), (.80*L, .80, 6)): P += [W(r*k*g.uniform(.9, 1.1)*math.cos(t), y+g.uniform(-.05, .05)*L*(y > 0), .85*r*k*g.uniform(.9, 1.1)*math.sin(t)) for t in np.linspace(0, 2*np.pi, n+1)[:-1]+.3]
    P += [W(-.30*r, 1.0*L, .1*r), W(-.05*r, .97*L, -.25*r)]; o = [hull('star', P, 'star', bone, tol=.975)]
    for i, (p0, p1, w) in enumerate((((.75, .50, .35), (1.55, .86, .1), .30), ((-.70, .42, .2), (-1.45, .70, .5), .24))): o.append(crystal(f'star{i}', W(p0[0]*r-.3*r*np.sign(p0[0]), (p0[1]-.12)*L, p0[2]*r), W(p1[0]*r, p1[1]*L, p1[2]*r), w*r*1.25, 5, 'star', bone, 30+i, fat=.35, flat=.8, butt=.7))
    # what is left of the setting it was torn out of: prongs in pearl white, made for somebody else; one snapped off
    for i, (t, y0, y1, w) in enumerate(((38, .70, .33, .19), (98, .54, .37, .20), (160, .74, .34, .19), (-28, .66, .36, .17))): t = math.radians(t); d = V(math.cos(t), 0, math.sin(t)); o.append(crystal(f'set{i}', W(*(d*r*1.34+V(0, y0*L, 0))), W(*(d*r*1.02+V(0, y1*L-.12, 0))), w, 5, 'pearl', bone, 40+i, fat=.42, flat=.5, up=F @ d, butt=.72, bend=0))
    return o
def facets_light():
    """A small crystal that shines by itself: one tone for each flat face."""
    def f(S): n = S.N @ nrm((-.45, .35, .80)); S.set(n > -2, 'icem'); S.set(n > .15, 'ice'); S.set(n > .70, 'ice2'); S.set(n > .92, 'ice3')
    return f
def moonpiece(name, bone, kind, seed=0):
    """A splinter of a real moon: crust of the sphere outside with craters, dark broken faces inside, a crack with cold light. Local: the point looks to -x, the crust up and to the front."""
    k = MOONK[kind]; Rm = k['R']; c = V(*k['c']); n = [nrm(V(*q[:3])) for q in k['cut']]; d = [q[3] for q in k['cut']]; cr = [(nrm(V(*q[:3]))*Rm, q[3]) for q in k['holes']]
    def sph(p):
        q = p-c; e = np.linalg.norm(q, axis=1)-Rm
        for h, r in cr: l = np.linalg.norm(q-h, axis=1); e = np.maximum(e, -(np.linalg.norm(q-h*(1+.42*r/Rm), axis=1)-r*1.02)); e = e-.06*np.exp(-((l-r*1.02)/(.22*r))**2)
        return e
    tri = lambda x: np.abs((x % 1)-.5)*4-1; w = [nrm(np.cross(m, (.3, .5, .8))) for m in n]; x2 = [np.cross(m, a) for m, a in zip(n, w)]
    cu = lambda p: np.max([p @ m-e+.085*Rm*.4*(tri(p @ a*.62+i*.37+seed*.21)+.5*tri(p @ b_*.9+i*.61)) for i, (m, e, a, b_) in enumerate(zip(n, d, w, x2))], 0); gn, gd = nrm(V(*k['crack'][:3])), k['crack'][3]; gw = nrm(np.cross(gn, (.3, .2, 1)))
    gp = lambda p: np.abs(p @ gn-gd+.055*tri(p @ gw*.95+.3*seed)+.035*tri(p @ gw*2.3)); f = lambda p: np.maximum(sph(p), cu(p)); lo, hi = np.array(k['box'], float).reshape(2, 3); p = net(name, f, lo, hi, h=.05, mat='moon', bone=bone)
    def paint(S):
        a, b, g = sph(S.l), cu(S.l), gp(S.l); inn = b > a; S.set(inn, 'core'); wd = .022+.034*np.clip(1-np.abs(S.l @ gw-.3)/1.5, 0, 1); m = g < wd; S.set(g < wd+.028, 'iced'); S.set(m, 'ice'); S.set(g < wd-.03, 'ice3'); S.line(np.where(g < wd+.03, 9, np.abs(a-b)), 2.0, True); m = g < wd+.03
        for h, r in cr: S.line(np.where(inn | m, 9, np.abs(np.linalg.norm(S.l-c-h, axis=1)-r*.98)), 1.5)
    return [deco(p, paint)]
MOONK = dict(   # sphere, half spaces that broke it, crack, craters (direction from the middle, radius)
    a=dict(R=2.5, c=(.55, -1.75, -.55), cut=[(-.10, -1, .28, .28), (.12, -.75, -.9, .62), (1, .10, .15, 1.35), (.9, -.8, .3, 1.30), (-.45, -.7, .5, .92)], crack=(1, .25, .1, .38), holes=[(-.34, .70, .66, .34), (.22, .60, .80, .27), (.02, .98, .30, .20), (-.60, .62, .44, .15), (-.05, .46, .88, .13), (.42, .86, .40, .15), (-.22, .92, .40, .10)], box=(-2.3, -1.2, -1.6, 2.0, 1.2, 2.2)),
    b=dict(R=1.9, c=(.45, -1.20, -.35), cut=[(-.15, -1, .15, .22), (.1, -.7, -.9, .55), (1, -.15, .2, 1.02), (.8, .9, .1, 1.18)], crack=(1, -.35, .2, .20), holes=[(-.16, .66, .74, .30), (-.58, .62, .55, .17), (.34, .82, .50, .17), (.12, .46, .88, .11), (-.10, .95, .32, .12)], box=(-1.9, -.9, -1.3, 1.5, 1.0, 1.7)),
    c=dict(R=1.45, c=(.30, -.95, -.25), cut=[(-.10, -1, .1, .14), (.1, -.7, -.9, .42), (1, .2, .2, .72)], crack=(1, .3, .2, .10), holes=[(-.15, .75, .70, .19), (.28, .80, .55, .11)], box=(-1.5, -.7, -1.0, 1.1, .8, 1.3)))
# ==================== hands: bare, cold, five long fingers that end in glass ====================
FL = [(.44, .33, .26), (.49, .37, .28), (.45, .34, .27), (.35, .26, .23)]; FR = [.098, .102, .096, .084]; FX = [.245, .085, -.080, -.235]; TL = (.42, .38, .30)
HAND = dict(back=([(16, 26, 18), (20, 28, 20), (26, 30, 20), (32, 34, 22)], [14, 5, -6, -16], ((18, 50), 18, 16)), reach=([(8, 26, 22), (2, 24, 20), (4, 26, 22), (12, 30, 24)], [20, 7, -8, -26], ((20, 66), 18, 18)),    # (curl of three joints per finger, spread per finger, thumb: (forward, out), bend, bend)
    closing=([(44, 40, 30), (30, 38, 28), (16, 34, 26), (2, 30, 24)], [16, 5, -8, -20], ((22, 58), 22, 26)),
    down=([(10, 20, 14), (16, 24, 16), (24, 28, 18), (32, 32, 20)], [10, 3, -5, -15], ((24, 64), 16, 18)),
    spread=([(2, 16, 14), (-4, 14, 12), (0, 16, 14), (8, 20, 16)], [18, 6, -8, -24], ((12, 62), 14, 12)),
    point=([(0, 8, 8), (30, 48, 34), (44, 56, 40), (54, 58, 40)], [8, 2, -2, -8], ((34, 34), 30, 26)))
def rx(a): return ypr(0, a, 0)
def rz(a): return ypr(0, 0, a)
def hand_parts(k, pose, bone):
    s = 1 if k == 'L' else -1; cu, sp, th = HAND[pose]; o = []
    def palm(p):
        q = p*V(s, 1, 1); d = ell(q, (0, -.42, 0), (.33, .46, .135)); d = smin(d, cap(q, (0, .15, 0), (0, -.15, 0), .175, .19), .16); d = smin(d, ell(q, (.20, -.30, .08), (.14, .28, .13)), .1)
        for x in FX: d = smin(d, cap(q, (x*.62, -.25, -.03), (x, -.76, 0), .075, .098), .06)
        return d
    p = net('palm'+k, palm, (-.6, -1.05, -.4), (.6, .4, .4), h=.032, mat='skin', bone=bone); deco(p, *[pen([(s*x*.80, -.45), (s*x*1.0, -.72)], .016, where=lambda S: S.l[:, 2] < -.02, ink=False) for x in FX]); o.append(p)
    def finger(n, base, R0, Ls, rs, bends, side=0):
        J = [V(*base)]; Rs = []; M = R0
        for j, l in enumerate(Ls): M = M @ rx(-bends[j]) if not side else M @ rx(-bends[j]*.5) @ rz(-s*bends[j]*.9*(j > 0)); Rs.append(M); J.append(J[-1]+M @ V(0, -l, 0))
        def f(p): d = cap(p, J[0], J[1], rs*1.05, rs*.92); d = smin(d, cap(p, J[1], J[2], rs*.96, rs*.84), .02); d = smin(d, cap(p, J[2], J[2]+(J[3]-J[2])*.75, rs*.86, rs*.70), .02); return smin(d, ell(p, J[1], (rs*1.06,)*3), .03)
        q = np.array(J); a = net('f'+n+k, f, q.min(0)-.16, q.max(0)+.16, h=.026, mat='skin', bone=bone); o.append(a); M = Rs[-1]; t = J[2]+(J[3]-J[2])*.30; P = []
        for y, r in ((0, 1.10), (.26, 1.16)): P += [t+M @ V(rs*r*math.cos(g), -y-.06*math.sin(g), rs*r*math.sin(g)) for g in np.linspace(0, 2*np.pi, 7)[:-1]]
        P.append(t+M @ V(0, -.86-.10*(n == '1'), .13)); o.append(hull('c'+n+k, P, 'claw', bone))
    for i in range(4): finger(str(i), (s*FX[i], -.78+.04*(i in (0, 3)), 0), rz(s*sp[i]), FL[i], FR[i], cu[i])
    finger('t', (s*.22, -.20, .09), rz(s*th[0][1]) @ rx(-th[0][0]), TL, .108, (0, th[1], th[2]), 1); return o
def rings(P, name, mat, bone, **k): return hull(name, [q for r in P for q in r], mat, bone, **k)
def bracer(k, bone):
    """Forearm in meteorite glass: a six-sided sleeve, broken in four, that runs out in a point over the back of the hand."""
    s = 1 if k == 'L' else -1; g = np.random.default_rng(3 if s > 0 else 8); P = []
    for y, r, c in ((-.42, .46, -.02), (-.95, .47, -.02), (-1.7, .37, 0), (-2.25, .32, 0)): P += [(s*r*g.uniform(.92, 1.08)*math.sin(t), y+g.uniform(-.10, .10)+.10*math.cos(t), c+r*g.uniform(.92, 1.08)*math.cos(t)) for t in np.linspace(0, 2*np.pi, 7)[:-1]+.25]
    P += [(s*.05, -.02, -.52), (s*.10, -2.95, -.30)]
    return broken('br'+k, P, [((0, -1.05, 0), (.35*s, 1, .5)), ((0, -1.75, 0), (-.5*s, 1, -.35)), ((.02, 0, 0), (1, .22, -.7*s))], gap=.075, bone=bone, slip=.05, seed=2 if s > 0 else 5)
def pauldron(k, bone):
    s = 1 if k == 'L' else -1; m = lambda P: [(s*x, y, z) for x, y, z in P]
    P = m([(-.66, .40, .42), (-.70, .50, -.50), (-.10, .72, -.10), (.38, .68, .34), (.42, .62, -.46), (.98, .38, .30), (.92, .0, .56), (.92, .05, -.48), (.58, -.66, .52), (.56, -.60, -.48), (.02, -.18, .74), (.05, -.12, -.72), (.74, -1.05, .22), (-.30, .10, .66)])
    o = broken('pd'+k, P, [((.30, .2, 0), (.85, .10, -.55)), ((.2, -.05, 0), (.25, 1, .28)), ((-.12, .3, 0), (1, -.2, .5))], gap=.085, bone=bone, slip=.07, seed=1 if s > 0 else 4, shrink=.88)
    if s < 0: o += [crystal('sp1'+k, m([(.35, .30, .10)])[0], m([(1.30, 1.45, 1.25)])[0], .34, 5, 'glass', bone, 3, fat=.22, flat=.6, bend=-.10), crystal('sp2'+k, m([(.60, -.10, .20)])[0], m([(1.62, .62, 1.10)])[0], .28, 5, 'glass2', bone, 6, fat=.22, flat=.6, bend=-.06)]
    else: o += [crystal('sp1'+k, m([(.62, -.10, -.30)])[0], m([(.95, -1.35, .45)])[0], .34, 5, 'glass2', bone, 9, fat=.26, flat=.5, up=(1, 0, .3), bend=.06)]
    return o
def collar(bone):
    """Broken slabs round the back of the neck; each one a little higher towards the middle, all of them lean forward."""
    o = []; y0 = 2.02
    for i, (a, h, w, l) in enumerate(((-118, .95, .40, .16), (-150, 1.42, .46, .10), (178, 1.72, .50, .06), (146, 1.50, .48, .10), (112, 1.02, .44, .16), (74, .52, .42, .20), (-76, .50, .40, .20))):
        t = math.radians(a); d = V(math.sin(t), 0, math.cos(t)); b = V(0, y0+.26*(abs(a) < 90)*0, -.12)+d*V(.80, 0, .62); e = b+V(0, h, 0)+d*(.42 if abs(a) > 100 else .34)*h*.75+V(0, 0, .16*h); o.append(crystal(f'co{i}', b-V(0, .35, 0), e, w, 6, ('glass', 'glass2')[i % 2], bone, 20+i, fat=.34, flat=.34, up=d, butt=.9, bend=.10*(-1)**i))
    P = [(1.18, 2.42, -.36), (1.20, 2.02, .40), (1.10, 1.72, -.60), (-1.14, 2.40, -.34), (-1.16, 2.00, .40), (-1.10, 1.72, -.60), (.44, 2.86, .30), (.52, 2.92, -.46), (-.42, 2.86, .32), (-.50, 2.92, -.46), (.10, 2.62, .56), (.62, 1.50, .96), (-.60, 1.46, .95), (.06, 1.02, .98), (.5, 2.1, .84), (-.45, 2.1, .84), (.6, 1.5, -.84), (-.6, 1.5, -.84)]; c = (1.12, 2.30, .1)
    return o+broken('gor', P, [(c, (.62, 1, .1)), (c, (.22, 1, -.25)), ((-.38, 2, 0), (1, .16, .22))], gap=.085, bone=bone, slip=.05, seed=6, shrink=.87)
def boot(k):
    """Shin in glass, foot like the point of a spear."""
    s = 1 if k == 'L' else -1; o = []
    def f(p): d = cap(p, (0, .12, -.02), (0, -.55, .10), .25, .27); d = smin(d, cap(p, (0, -.55, .10), (0, -1.35, .16), .26, .15), .15); return smin(d, cap(p, (0, .10, -.18), (0, -.22, -.24), .17, .13), .12)
    o.append(net('foot'+k, f, (-.6, -1.8, -.7), (.6, .6, .6), h=.045, mat='suit', bone='ft'+k)); P = []
    for y, w, z0, z1 in ((-.42, .30, -.20, .40), (-.95, .27, -.10, .38)): P += [(w, y, .02), (-w, y, .02), (w*.5, y-.08, z1), (-w*.5, y-.08, z1), (w*.5, y+.1, z0), (-w*.5, y+.1, z0)]
    o += broken('toe'+k, P+[(0, -2.15, .20), (0, .02, .46)], [((0, -.92, 0), (.2*s, 1, .6))], gap=.06, bone='ft'+k, seed=3, slip=.04); P = []
    for y, w, z in ((-.35, .40, .40), (-1.3, .40, .44), (-2.3, .30, .34)): P += [(w, y, .0), (-w, y, .0), (w*.45, y-.05, z), (-w*.55, y+.05, z)]
    return o+broken('gr'+k, P+[(0, .46, .62), (.34, -.05, .50), (-.34, -.05, .50), (.05*s, -3.15, .30)], [((0, -1.0, 0), (.5*s, 1, .3)), ((0, -1.8, 0), (-.4*s, 1, -.2))], gap=.07, bone='sn'+k, seed=5, slip=.05)
def gear(B, hands=('down', 'closing')):
    o = collar('chest')
    for k in 'LR': o += pauldron(k, 'pad'+k)+bracer(k, 'fa'+k)+hand_parts(k, hands[k == 'R'], 'ha'+k)+boot(k)
    o += starshard('padL', (.30, 2.10, -.42), (-.10, -.15, .24), .40)
    for p in o:
        if p.name[:4] in ('palm', 'f0Lx') or (p.name[0] in 'fc' and p.name[1] in '0123t'): p.recv = False
    return o
def inb(B, bone, *fs):
    """Marks written in the space of one bone, for a part that lives in the world."""
    def f(S):
        k = S.l; S.l = loc(B, bone, k)
        for g in fs: g(S)
        S.l = k
    return f
def stars(n=40, seed=0, area=(0, 1, 0, 1), mat='ice2', r=.030, asp=1.):
    """Small hard stars in the dark of the cloth: dots and a few with four points. asp = length of the strip / width."""
    g = np.random.default_rng(seed); q = [(g.uniform(*area[:2]), g.uniform(*area[2:]), k) for k in ([.8, .6, .45]+[.16]*n)[:n]]
    def f(S):
        for x, y, k in q:
            a, b = np.abs(S.uv[:, 0]-x), np.abs(S.uv[:, 1]-y)*asp; S.set((np.sqrt(a)+np.sqrt(b) < np.sqrt(r*k*4)) if k > .3 else (np.hypot(a, b) < r*k*1.6), mat)
    return f
def skirt(name, B, sw, a0, a1, way, flip=False, folds=4, amp=.30, T=(.45, 1.0), seed=0, n=64, m=60, start=.50, K=7, full=.9, grow=.30):
    """Mantle from the belt into the tail. a0..a1: where it starts round the hips (degrees, 0 = front, + = her left). way(u) -> list of world points after the hip."""
    P = np.zeros((m, n, 3)); us = np.linspace(0, 1, n)
    for j, u in enumerate(us):
        a = math.radians(a0+(a1-a0)*u); s_, c_ = math.sin(a), math.cos(a); top = [at(B, 'pelvis', (.98*s_, .72, .70*c_)), at(B, 'pelvis', (1.26*s_, .28, .92*c_))]; P[:, j] = curve(np.array(top+[V(*q) for q in way(u)]), m)
    v = np.linspace(0, 1, m)[:, None]; N = nrm(np.cross(np.gradient(P, axis=1), np.gradient(P, axis=0))); ph = 2*np.pi*folds*(us+.04*np.sin(6*us+seed))+seed; g = np.clip(v*1.9, 0, 1)**1.2*np.clip((1-v)*3.2, 0, 1); P = P+N*((np.sin(ph)+.3*np.sin(2*ph+.8))[None]*amp*g)[..., None]
    p = sheet_(name, P if flip else P[:, ::-1]); p.recv = False; p.soft = True; return deco(p, stars(0 if flip else 11, seed, (.12, .88, .30, .66), asp=2.6, r=.030), light(*T, start=start, K=K, seed=seed+3, full=full, grow=grow), lambda S: S.line(np.abs(S.e-.10), 1.4))
def dress(B, sw, nearw=None, farw=None):
    t = torso_f(B); rp = V(*REST['pelvis']); rc = V(*REST['chest']); o = []
    def bod(p):
        q = loc(B, 'waist', p)+V(*REST['waist']); c = loc(B, 'chest', p)+rc; d = t(p)-.08; return smax(smax(d, c[:, 1]-10.35-.25*c[:, 0], .03), 7.95-q[:, 1], .03)
    lo, hi = box_of(B, ['pelvis', 'waist', 'chest', 'neck'], 1.7); b = net('bodice', bod, lo, hi, h=.055, mat='cloth', bone='world'); b.recv = False; w = lambda S: S.l[:, 2] > 0
    fold = lambda P, wd=.035: pen(P, wd, ink=False, where=w, mat='clothd'); deco(b, inb(B, 'chest', pen([(.10, 1.30), (.03, .60), (-.02, -.20), (-.06, -.85)], [.03]*4, where=w, mat='edge'), pen([(.16, 1.30), (.09, .60), (.04, -.20), (.0, -.85)], [.045]*4, where=w)),
        inb(B, 'waist', fold([(.80, .10), (.35, .34), (-.05, .42)]), fold([(.84, .38), (.50, .66), (.18, .78)]), fold([(-.80, .05), (-.45, .20), (-.22, .20)]))); o.append(b)
    def belt(p): q = loc(B, 'waist', p)+V(*REST['waist']); return smax(np.abs(t(p)-.10)-.05, np.abs(q[:, 1]-7.98+.16*q[:, 2])-.20, .03)
    o.append(deco(net('belt', belt, lo, hi, h=.05, mat='suit', bone='world'), inb(B, 'waist', lambda S: S.line(np.abs(np.abs(S.l[:, 1]-.03+.16*S.l[:, 2])-.12), 1.4))))
    o += broken('clasp', [(-.42, .10, .70), (.40, .16, .66), (.05, .40, .72), (-.05, -.62, .80), (-.22, -.20, .92), (.22, -.12, .90), (.02, .14, .96), (-.3, .1, .5), (.3, .1, .5), (0, -.4, .6)], [((0, 0, 0), (1, .45, 0))], gap=.05, bone='waist', slip=.03)
    s = lambda t, f, z=0: tuple(sw.pt(t, f, z)); L = lambda a, b, u: tuple(np.array(a)*(1-u)+np.array(b)*u)
    def ring(k, a, y, r, dz=0): a = math.radians(a); return tuple(at(B, 'th'+k, (r*math.sin(a), y, r*math.cos(a)))+V(0, 0, dz))
    A = lambda a, b, u: a+(b-a)*u
    near = lambda u: [ring('L', A(34, 200, u), -.42, 1.02), ring('L', A(52, 200, u), -1.45, 1.0)]+(nearw(u, s, L, ring) if nearw else [L(ring('L', 74, -2.7, 1.15), (3.7, 5.0, -1.6), u), L((2.5, 2.7, .1), s(.57, .75, .4), u), L(s(.68, 1.25, .5), s(.66, .50, .4), u), L(s(.78, 1.0, .5), s(.77, .25, .4), u), L(s(.885, .85, .4), s(.885, .0, .4), u), s(.985, .2, .4)])
    def far(u):
        r = [ring('R', A(40, -170, u), -.45, 1.02), ring('R', A(52, -170, u), -1.5, 1.0), ring('R', A(80, -170, u), -2.85, .84, .12)]; k = max(0, 1-u/.22); k = k*k*(3-2*k); e = [at(B, 'thL', (.16, -.42, 1.03)), at(B, 'thL', (-.42, -1.5, .98)), at(B, 'thR', (.62, -2.8, .82))]
        return [L(x, y, k) for x, y in zip(r, e)]+(farw(u, s, L, ring) if farw else [L((-2.5, 2.95, 1.9), (-2.2, 2.2, -.7), u), L((-4.3, 2.35, 1.5), (-4.1, 1.6, .5), u), (-6.1, 3.05, 1.3)])
    o.append(skirt('m_near', B, sw, 46, 200, near, folds=4.5, amp=.24, T=(.38, 1.0), seed=1, start=.60, K=8)); o.append(skirt('m_far', B, sw, 62, -165, far, True, folds=3.0, amp=.20, T=(.25, 1.0), seed=5, start=.58, K=6, full=.92, grow=.3)); return o
MOONS = [('a', (-5.7, 12.9, 1.2), 1.12, (10, 26, 18), 1), ('b', (-6.2, 5.7, 2.4), 1.15, (-12, 16, -10), 2), ('b', (6.7, 14.1, -2.5), 1.2, (6, 22, 10), 3), ('c', (-3.0, 15.1, -1), .72, (0, 24, 22), 4), ('c', (-7.1, 9.2, 2), .62, (12, 20, 2), 5), ('c', (8.1, 3.1, -1), .9, (20, 10, -16), 6), ('c', (-4.6, 3.9, 2), .5, (0, 10, -14), 7), ('c', (8.0, 10.3, -2), .55, (0, 24, 6), 8)]
def moons(B, M=None):
    o = []
    for i, (kd, pos, sc, t, seed) in enumerate(M or MOONS): b = f'moon{i}'; B[b] = mat4(ypr(*t), pos, sc); o += moonpiece(f'mn{i}', b, kd, seed)
    return o
def flamepart(name, b, d, l, w, bend, z, mat, hook=.30):
    """One tongue of the shard's fire as a flat piece in the picture plane: root b, direction d, length, half width, S-curve, pointed."""
    d = nrm(V(*d, 0))[:2]; n = V(-d[1], d[0]); t = np.linspace(0, 1, 15); q = lambda t, o: V(*b[:2])+np.outer(t, d)*l+np.outer(o+bend*l*(np.sin(t*np.pi)*.5-hook*t*t), n); W = w*np.interp(t, [0, .22, .55, .82, 1], [.75, 1, .62, .26, 0]); P = np.concatenate([q(t, W), q(t[::-1][1:], -W[::-1][1:])]); p = Part(name); p.fan(np.concatenate([P, np.full((len(P), 1), z)], 1), tri=R.ears(P)); p.done(mat); p.double = True; p.back = mat; p.bone = 'world'; p.ink = 1; p.recv = False; return p
def aura(B, wind=(.80, 1), k=.80):
    """The shard burns. Its flame does not lean to the opponent like everything else of her: it pulls away, to where the star was."""
    M = B['padL']; c = at(B, 'padL', (.22, 1.45, -.2)); ax = nrm(M[:3, :3] @ V(.18, 1, -.25)); w = nrm(V(*wind, 0)); o = []; z = c[2]-1.0; sd = nrm(V(ax[1], -ax[0], 0))
    for i, (x, y, l, wd, bd) in enumerate(((-.62, -.05, 1.25, .26, .22), (-.28, .25, 2.05, .34, -.16), (.10, .35, 2.75, .40, .14), (.50, .10, 1.95, .34, -.20), (.80, -.25, 1.15, .24, .18))):
        b = c+sd*x+ax*y; d = (w*.75+ax*.35+sd*x*.35)[:2]
        for j, (kl, kw, m) in enumerate(((1, 1, 'iced'), (.72, .64, 'ice'), (.45, .34, 'ice2'))): o.append(flamepart(f'au{i}{j}', b, d, l*kl*k, wd*kw*k, bd, z+.06*j+.012*i, m))
    return o
def chips(sw, n=13, seed=3, lo=.40, hi=.93):
    """Ice and glass that break off the outer edge of the tail and fly with it."""
    g = np.random.default_rng(seed); o = []
    for i in range(n):
        t = lo+(hi-lo)*(i+g.uniform(.1, .9))/n; f = -1.0-(g.uniform(.22, .75)*(1 if i % 3 else 1.5))/max(sw.w(t), .5); p = sw.pt(t, f, g.uniform(-.3, .5)); q = sw.pt(min(1, t+.03), f*.99, 0); d = nrm(q-sw.pt(t, f, 0)); l = g.choice([.22, .32, .55, .85], p=[.35, .3, .22, .13]); m = ('glass', 'icem', 'ice', 'glass2')[i % 4]; c = crystal(f'chip{i}', p-d*l*.5, p+d*l*.7, l*.26, 5, m, 'world', seed+i, fat=.35, flat=.6)
        if m in ('ice', 'icem'): deco(c, facets_light())
        o.append(c)
    return o
POSES = dict(
    rest=dict(yaw=-46),
    idle=dict(root=(.3, .3, 0), yaw=-46, tilt=4, pel=(6, 10, 3), waist=(-3, 9, -3), chest=(-4, 10, -3), neck=(0, 15, 0), head=(6, 15, 5), lift=(.02, .06),
        handR=((-2.35, 8.35, 4.35), (.05, .42, 1), (.55, 1, -.35)), elbR=(-1, -1, -.1), handL=((3.15, 7.05, -1.0), (-.05, -.62, 1), (-1, -.62, -.30)), elbL=(.8, .1, -1), footL=((.55, 1.45, -1.05), (0, -1, .30)), footR=((-.30, 2.45, -.7), (0, -1, .20)), kneeL=(.15, 0, 1), kneeR=(-.1, 0, 1)),
)
def body_parts(B):
    o = []; h = .07
    o.append(net('torso', torso_f(B), *box_of(B, ['pelvis', 'waist', 'chest', 'neck', 'padL', 'padR', 'hj' if 0 else 'pelvis'], 1.9), h=h, mat='suit')); o.append(net('neck', neck_f(B), *box_of(B, ['neck', 'head'], .8), h=.05, mat='suit'))
    for k in 'LR': o.append(net('leg'+k, leg_f(B, k), *box_of(B, ['th'+k, 'sn'+k, 'ft'+k], .9), h=h, mat='suit')); o.append(net('arm'+k, arm_f(B, k), *box_of(B, ['ua'+k, 'fa'+k, 'ha'+k], .6), h=.05, mat='suit'))
    for k in 'LR':
        p = [q for q in o if q.name == 'arm'+k][0]; F = lambda S: S.l[:, 2] > -.05; deco(p, inb(B, 'ua'+k, *[pen(P, .05, ink=False, mat='suitd') for P in ([(-.36, -2.30), (-.10, -2.12), (.20, -2.18)], [(-.34, -2.02), (-.12, -1.86), (.10, -1.88)], [(.34, -.92), (.12, -.78), (-.10, -.80)])]))
        q = [q for q in o if q.name == 'leg'+k][0]; deco(q, inb(B, 'th'+k, *[pen(P, .055, ink=False, mat='suitd', where=F) for P in ([(-.46, -3.05), (-.16, -2.92), (.16, -2.98)], [(.44, -2.72), (.20, -2.60), (-.02, -2.62)], [(.50, -1.05), (.20, -1.30), (-.12, -1.42)])]))
    for p in o: p.bone = 'world'
    B['world'] = np.eye(4); return o
def LIGHTS(B): return dict(glow=[(tuple(at(B, 'padL', (.18, .85, -.05))), 2.7, '#9CC4FF', .46)])
STRIKE = [(-4.9, 10.3, .2), (-3.0, 11.1, -.8), (-.2, 11.6, -1.6), (2.8, 12.0, -2.0), (5.8, 12.9, -2.2), (8.6, 14.6, -2.2), (11.0, 17.2, -2.0)]
POSES['strike'] = dict(root=(7, 3, 0), yaw=-52, tilt=66, pel=(0, 4, 0), waist=(-6, -6, -2), chest=(-8, -8, -4), neck=(0, -14, 0), headw=(-44, 9, 14), lift=(.0, .22), hands=('back', 'reach'), wind=(1, .55),
    handR=((-1.5, 13.6, 3.6), (-.1, .9, .75), (0, -.55, 1)), elbR=(-1, -.3, -.2), handL=((3.4, 8.2, -2.2), (.5, -.7, -.5), (-.4, .3, -1)), elbL=(.7, .2, -1), footL=((.70, .75, -1.0), (0, -1, -.15)), footR=((-.55, 2.3, -1.6), (0, -1, -.35)), kneeL=(.15, 0, 1), kneeR=(-.2, 0, 1),
    sw=(STRIKE, ((0, .35), (.12, .8), (.3, 1.1), (.5, 1.25), (.7, 1.1), (.88, .6), (1, 0))),
    nearw=lambda u, s, L, ring: [L((3.4, 6.0, 1.3), (3.0, 8.0, -1.4), u), L((5.4, 6.9, .9), (5.0, 9.6, -1.2), u), L((7.4, 9.0, .3), s(.76, .55, .5), u), L((9.2, 12.0, -.6), s(.90, .2, .4), u), s(.985, .9, .4)],
    farw=lambda u, s, L, ring: [L((3.7, 2.7, .6), (3.6, 4.6, -1.0), u), L((6.0, 2.0, .4), (6.2, 4.0, -.8), u), L((8.6, 2.6, .2), (8.6, 3.9, -.4), u), (11.6, 5.0, 0)],
    mo=[('a', (-10.3, 4.3, 1.5), 1.5, (10, 34, 22), 1), ('b', (-8.6, 9.7, 0), .95, (-6, 24, 18), 2), ('c', (-6.2, 1.6, 2), .85, (0, 20, 16), 4), ('c', (-6.4, 13.4, -2), .8, (10, 24, 26), 5), ('c', (.4, 2.2, 2.6), .62, (6, 20, 14), 6)])
POSES['face'] = dict(POSES['idle'], head=(20, 13, 4))
def cam(k, box, eye=(0, 5.0, 46), look=(0, 7.4, 0)):
    x0, y0, x1, y1 = box; return Cam((eye[0], eye[1], eye[2]), look, k, int((x1-x0)*k), int((y1-y0)*k), -x0*k+look[0]*k, y1*k-look[1]*k)
def on(im, bg=(207, 231, 234)): b = Image.new('RGBA', im.size, tuple(bg)+(255,)); b.alpha_composite(im); return b.convert('RGB')
def figure(B, sw=None, hands=('down', 'closing'), nearw=None, farw=None, mo=None, wind=(.80, 1), **_): sw = Sweep(*sw) if sw else Sweep(); return body_parts(B)+head_parts()+hair_parts(B, sw)+gear(B, hands)+dress(B, sw, nearw, farw)+moons(B, mo)+aura(B, wind)+chips(sw)
def shot(name, k, box, ss=2, lw=None, drop=(), B=None):
    """A pose at k pixels per unit as RGBA, and its camera. lw = weight of the pen against the hero picture."""
    P = POSES[name]; B = skeleton(**P); ps = [p for p in figure(B, **P) if not p.name.startswith(tuple(drop) or ('?',))]; c = cam(k, box); f = lw or max(.42, k/60); im = R.render(ps, B, c, MATS, INK=INK, ss=ss, w_out=5.6*f, w_in=3.1*f, w_crease=1.6*f, **LIGHTS(B)); return im, c, B
# ==================== the sheet ====================
def trim(im): b = im.split()[3].point(lambda v: 255 if v > 8 else 0).getbbox(); return im.crop(b), b
def halo(im, r=3, c=(140, 190, 240)):
    """Thin pale line outside the ink, for dark grounds (style guide, space behind the fight)."""
    from PIL import ImageFilter
    p = int(r*3); q = Image.new('RGBA', (im.width+2*p, im.height+2*p), c+(0,)); q.paste(im, (p, p)); m = q.split()[3].filter(ImageFilter.GaussianBlur(r*.7)).point(lambda v: 255 if v > 22 else 0).filter(ImageFilter.GaussianBlur(.7)); b = Image.new('RGBA', q.size, c+(0,)); b.putalpha(m); b.alpha_composite(q); return b, p
def black(im, c=(29, 18, 48)): b = Image.new('RGBA', im.size, c+(0,)); b.putalpha(im.split()[3].point(lambda v: 255 if v > 90 else 0) if False else im.split()[3]); return b
def grey(im): g = im.convert('LA').convert('RGBA'); g.putalpha(im.split()[3]); return g
def sheet():
    sys.path.insert(0, os.path.join(ROOT, 'art/concepts')); import kit; W, H = 1500, 1125; NIGHT, SKY, LIGHT_ = '#141A3E', '#1E2A60', '#cfe7ea'; T = lambda n: f'{WORK}/s_{n}.png'
    txt = lambda t, x, y, sz, c, f='I', a='start': f'<text x="{x}" y="{y}" style="font-family:{f};fill:{c}" font-size="{sz}" text-anchor="{a}">{t}</text>'
    img = lambda im, n, x, y, h=None: (im.save(T(n)), kit.picture(T(n), x, y, h or im.height))[1]
    K = 52; box = (-8.3, -2.3, 9.0, 16.4); im, c, B = shot('idle', K, box, ss=3); im.save(T('hero')); hx, hy = 6, 122
    o = f'<rect width="{W}" height="{H}" fill="{NIGHT}"/>'; r = np.random.default_rng(5); P = lambda x, y: (hx+c.cx+(x)*K, hy+c.cy-(y-7.4)*K)
    cx, cy = P(1.6, 7.6); o += f'<circle cx="{cx}" cy="{cy}" r="372" fill="{SKY}"/>'
    for i in range(46): x, y = r.uniform(10, 880), r.uniform(20, 1110); q = r.choice([1.2, 1.7, 2.6], p=[.5, .35, .15]); o += f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{q}" fill="#8FB4EA" opacity=".75"/>'
    for x, y, rx, ry, t, d in ((.6, 11.4, 7.7, 2.9, -6, '300 26 90 40 420 60'), (.7, 5.2, 8.0, 2.5, 8, '260 40 380 24 60 70')): u, v = P(x, y); o += f'<ellipse cx="{u}" cy="{v}" rx="{rx*K}" ry="{ry*K}" transform="rotate({t} {u} {v})" fill="none" stroke="#5F93DE" stroke-width="2.4" opacity=".7" stroke-dasharray="{d}"/>'
    h, p = halo(im); o += img(h, 'hero_h', hx-p, hy-p)
    o += txt('QUALM', 48, 92, 84, '#FFFFFF', 'D')+txt('B: THE COMET', 52, 128, 27, '#9FE4FF', 'D')+txt('No shard chose her. She broke one out', 392, 58, 23, '#DDF3FF')+txt('of somebody else and drove it into', 392, 88, 23, '#DDF3FF')+txt('her own shoulder.', 392, 118, 23, '#DDF3FF')
    X, PW = 905, 555
    def panel(y, h, bg, inner, title): return txt(title, X, y-13, 27, '#FFFFFF', 'D')+f'<clipPath id="p{y}"><rect x="{X}" y="{y}" width="{PW}" height="{h}"/></clipPath><rect x="{X}" y="{y}" width="{PW}" height="{h}" fill="{bg}"/><g clip-path="url(#p{y})">{inner}</g><rect x="{X}" y="{y}" width="{PW}" height="{h}" fill="none" stroke="#8CBEF0" stroke-width="4"/>'
    kf = 121; f, *_ = shot('face', kf, (-4.30, 10.72, -4.30+PW/kf, 10.72+345/kf), ss=3, lw=.95, drop=('mn', 'chip')); h, p = halo(f, 3); f1 = img(h.crop((p, p, p+f.width, p+f.height)), 'face', X, 52)
    o += panel(52, 345, '#22306C', f'<path d="M{X},{397} L{X+PW},{150} L{X+PW},{397}Z" fill="#1A2454"/>'+f1, 'THE LOOK')
    ks = 21.9; bs = (-13.6, .1, -13.6+PW/ks, .1+375/ks); st, cs, Bs = shot('strike', ks, bs, ss=4, lw=.50); pt = lambda x, y: (X+cs.cx+(x)*ks, 446+cs.cy-(y-7.4)*ks)
    B2 = {}; P2 = POSES['strike']['mo'][0]; b = 'm'; B2['m'] = mat4(ypr(*P2[3]), V(*P2[1])+V(1.9, 3.1, -4), P2[2]*.94); mo = R.render(moonpiece('m', 'm', 'a', 1), B2, cam(ks, bs), MATS, INK=INK, ss=3, w_out=2.6, w_in=1.4); g = np.asarray(mo.convert('L'), float)[..., None]/255; eg = Image.fromarray((np.array((74, 158, 226))*(1-g)+np.array((226, 248, 255))*g).astype(np.uint8)).convert('RGBA'); eg.putalpha(mo.split()[3]); eh, p = halo(eg, 2.4, (43, 111, 184))
    trail = ''.join(f'<path d="M{pt(x0, y0)[0]:.0f},{pt(x0, y0)[1]:.0f} L{pt(x1, y1)[0]:.0f},{pt(x1, y1)[1]:.0f}" stroke="#ffffff" stroke-width="{w}" stroke-linecap="round"/>' for x0, y0, x1, y1, w in ((-13, 1.2, 3, 9.6, 5), (-11.6, .4, 9, 11.2, 3), (-13.4, 3.9, -2, 9.9, 3)))
    o += panel(446, 375, LIGHT_, '<g opacity=".55">'+trail+'</g>'+img(eh, 'echo', X-p, 446-p)+img(st, 'strike', X, 446), 'IT LANDS TWICE')+txt('First the blow. Then its light arrives.', X+PW-14, 446+361, 21, INK, a='end')
    y = 870; full, bb = trim(shot('idle', 30, box, ss=2, lw=.55, drop=('au', 'chip'))[0]); bl = black(full).resize((int(full.width*204/full.height), 204), Image.LANCZOS); big, _ = trim(im); s64 = big.resize((round(big.width*64/big.height), 64), Image.LANCZOS)
    inner = f'<rect x="{X+320}" y="{y}" width="240" height="235" fill="{NIGHT}"/>'+img(bl, 'black', X+22, y+15)
    for i, (z, n) in enumerate(((s64, 'c'), (grey(s64), 'g'))):
        inner += img(z, '64'+n, X+238, y+34+92*i); hh, p = halo(z, 1.1); inner += img(hh, '64h'+n, X+352+98*i-p, y+74-p); g2 = black(s64)
    inner += img(black(s64), '64b', X+448, y+34) if False else ''
    inner += txt('64 px: colour, grey', X+437, y+196, 20, '#DDF3FF', a='middle')
    o += panel(y, 235, LIGHT_, inner, 'IN BLACK'); kit.sheet(f'{OUT}/qualm_b.png', o, W, H, None, NIGHT)
def figure_png():
    k = 60.; im, *_ = shot('idle', 30, (-9, -3, 10, 17.5), ss=1); h = trim(im)[0].height; k = 30*900/h; im, *_ = shot('idle', k, (-9, -3, 10, 17.5), ss=3); im, _ = trim(im); im = im if im.height == 900 else im.resize((round(im.width*900/im.height), 900), Image.LANCZOS); im.save(f'{OUT}/qualm_b_figure.png'); print(im.size)
if __name__ == '__main__' and len(sys.argv) == 1: sheet(); figure_png()
if __name__ == '__main__' and len(sys.argv) > 1 and sys.argv[1] == 'sheet': sheet()
if __name__ == '__main__' and len(sys.argv) > 1 and sys.argv[1] == 'work':
    out, name = sys.argv[2:4]; k = float(sys.argv[4]) if len(sys.argv) > 4 else 40; bx = [float(x) for x in sys.argv[5:9]] or [-8, -2, 8, 16]; im = shot(name, k, bx)[0]; im.save(out[:-4]+'_a.png'); on(im).save(out); print(im.size)

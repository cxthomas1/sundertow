"""QUALM, light of a dead star. Final concept drawing of direction B, THE COMET (chosen by the client on 26 December 2026).
python3 art/concepts/v3/qualm.py                      everything: qualm_figure.png, qualm_figure_dark.png, qualm_faces.png, qualm.png (about 4 minutes)
python3 art/concepts/v3/qualm.py figure|faces|sheet   one of them (sheet uses the pictures of the parts in work_qualm when they are there: add 'fresh' to draw them again)
python3 art/concepts/v3/qualm.py work OUT.png pose [px per unit] [x0 y0 x1 y1] [names of parts to leave out ...]    a look at one pose
Here one unit = 1.173 game units (UG). Floor y = 0, crown y = 16.2 (19 u), toes y = 1.2 (1.4 u of air under her).
Body space: +z front, +y up, +x HER LEFT. She looks to the left of the picture, so her left side is on our side.
A solid figure on a skeleton, seen by our own ink renderer (qualm_render.py): body, face and moon from distance functions, hair and mantle as blades along curves, meteorite glass as broken hulls."""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import qualm_render as R
from qualm_render import V, nrm, ypr, frame, mat4, Mat, Cam, Part, net, blade, hull, pen, deco, put, fill, cap, ell, smin, smax, curve, segd, sheet_, ROOT
from PIL import Image, ImageFilter
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
OUT = os.path.join(ROOT, 'out/concepts/v3'); WORK = OUT+'/work_qualm'; os.makedirs(WORK, exist_ok=True)
UG = 1.173; INK = '#1a0f24'
# the light of a dead star: white, ice, steel, slate. Nearly no colour of its own, so that it stays apart from cobalt (High Five) and from blue fire (Skip)
WHITE, ICE, STEEL, SLATE, ROOTC = '#FFFFFF', '#DCE8F8', '#A3B7DE', '#4C5C96', '#1A1B45'
flat = lambda c, line=SLATE, **k: Mat(c, c, c, flat=True, line=line, cast=False, **k)
N = dict(glow=0, norim=True)
MATS = dict(
    skin=Mat('#BCC8DA', '#5F6F98', '#29345C', '#E9F1FF', '#232d55', th=.10, dth=-.5, **N), hand=Mat('#BCC8DA', '#66769F', '#303B66', '#E9F1FF', '#232d55', th=.16, dth=-.42, **N),
    lip=Mat('#5E6A9A', '#434D7E', '#2A3260', '#A9B9E6', '#14163a', **N), lip2=Mat('#3C4574', '#2D355F', '#1f2549', '#6d78b4', '#14163a', **N), brow=flat('#12122c'), eye=flat('#FFFFFF', INK), mouth=flat('#0f0c22'), tooth=flat('#C9D6EC'),
    suit=Mat('#2A2E4C', '#171930', '#0D0E1E', '#5A679C', '#0b0c1c', th=.28, dth=-.30), suitd=Mat('#171930', '#101223', '#0D0E1E', th=.28), cloth=Mat('#1D2040', '#11132A', '#0A0B1A', '#46568F', '#39457c', th=.24, dth=-.55), clothd=flat('#0A0B1A'), edge=Mat('#6F82BC', '#465792', '#2c3a6c', th=.1),
    glass=Mat('#414D78', '#1B2042', '#0B0D20', '#D3E4FF', '#7F93C8', th=.30, gloss=1), glass2=Mat('#2B3357', '#151832', '#0A0B1E', '#A9C2EC', '#5b6ca3', th=.3, gloss=1), claw=Mat('#39457A', '#191D42', '#0C0E26', '#D3E4FF', '#7F93C8', th=.2, gloss=1),
    hair=Mat('#22254F', '#131433', '#0A0A1E', '#8A9BC9', '#090a1f', th=.24, dth=-.25, rim='#4A5C9C', glow=0), hairhi=Mat('#8A9BC9', '#4A5689', '#262F60', '#DCE8F8', '#262F60', th=.1, norim=True),
    h1=Mat('#4C5C96', '#333E75', '#20264F', '#A3B7DE', '#1c2148', th=.2, dth=-.5, norim=True), h2=Mat('#A3B7DE', '#6D81B8', '#4C5C96', '#FFFFFF', '#46558c', th=.2, dth=-.6, norim=True), h3=Mat('#DCE8F8', '#A3B7DE', '#7E93C6', '#FFFFFF', '#6D81B8', th=.2, dth=-.7, norim=True), h4=Mat('#FFFFFF', '#CBDAF1', '#A3B7DE', '#FFFFFF', '#8ea3cf', th=.12, dth=-.8, norim=True),
    lining=Mat('#39457A', '#262F60', '#181C42', '#A3B7DE', '#10132e', th=.10, dth=-.4, norim=True), ice=flat(ICE), ice2=flat('#EEF5FF'), ice3=flat(WHITE), iced=flat(SLATE, '#262F60'), icem=flat(STEEL),
    star=Mat('#FFFFFF', '#C9DAF4', '#8FA6D6', '#FFFFFF', '#5f73ab', th=.58, dth=.05, own=(-.45, .30, .84), edge='#3b4a80', cast=False, glow=0),
    moon=Mat('#DDE1EA', '#9099B4', '#4F5780', '#FFFFFF', '#59618a', th=.34, dth=-.22, rim='#C3D2EE', glow=0), rim=Mat('#C2C8D8', '#7D86A6', '#454D76', '#FFFFFF', '#3f466c', th=.12, dth=-.35), rock=Mat('#5F688E', '#343A60', '#1A1E3E', '#C3D2EE', '#1a1c3a', th=.18, dth=-.25), rock2=Mat('#414872', '#23284B', '#121532', '#A3B7DE', '#12142c', th=.18, dth=-.2),
    pearl=Mat('#F2F1F6', '#AEB1CC', '#6d739e', '#FFFFFF', '#6d719c', th=.2))
FLAT = ('star', 'ice', 'ice2', 'ice3', 'icem', 'iced')

# ==================== skeleton ====================
REST = dict(pelvis=(0, 7.25, 0), waist=(0, 7.98, 0), chest=(0, 8.80, 0), neck=(0, 11.30, -.14), head=(0, 13.13, .12), sh=(1.36, 10.95, -.10), hip=(.66, 7.02, 0))
LU, LF, LT, LS, HEADS = 2.78, 2.38, 3.50, 3.36, 1.0      # measured on a real woman of 7.1 heads (one unit = 11 cm)
def ik(a, c, l1, l2, hint):
    a, c = V(*a), V(*c); d = c-a; L = np.linalg.norm(d); m = min(L, (l1+l2)*.9985)
    if L > m+1e-6: print(f'  ik: {L:.2f} wanted, {l1+l2:.2f} possible'); c = a+d/L*m
    u = d/L; k = (l1*l1-l2*l2+m*m)/(2*m); h = math.sqrt(max(l1*l1-k*k, 0)); v = V(*hint); v = nrm(v-u*(v @ u)); return a+u*k+v*h, c, v
def skeleton(root=(0, 0, 0), yaw=-46, tilt=0, pel=(0, 0, 0), waist=(0, 0, 0), chest=(0, 0, 0), neck=(0, 0, 0), headw=(-44, 8, 3), handL=None, handR=None, footL=None, footR=None, elbL=(.6, -.4, -1), elbR=(-.6, -.4, -1), kneeL=(.2, 0, 1), kneeR=(-.2, 0, 1), lift=(0, 0), **_):
    """Turns in degrees (yaw, pitch, roll) in the body; the head turn is measured in the world, so it stays on the opponent. hand = (wrist, direction of the fingers, direction the palm looks to), foot = (ankle, direction of the toes)."""
    B = {}; Q = R.rot((0, 0, 1), tilt) @ ypr(yaw); o = V(*root); W = lambda p: o+Q @ V(*p); r = REST; d = lambda a, b: V(*r[b])-V(*r[a])
    Rp = Q @ ypr(*pel); op = W(r['pelvis']); B['root'] = mat4(Q, o); B['pelvis'] = mat4(Rp, op); Rw = Rp @ ypr(*waist); ow = op+Rp @ d('pelvis', 'waist'); B['waist'] = mat4(Rw, ow)
    Rc = Rw @ ypr(*chest); oc = ow+Rw @ d('waist', 'chest'); B['chest'] = mat4(Rc, oc); Rn = Rc @ ypr(*neck); on = oc+Rc @ d('chest', 'neck'); B['neck'] = mat4(Rn, on); B['head'] = mat4(ypr(*headw), on+Rn @ d('neck', 'head'), HEADS)
    for s, k, h, e, f, kn, li in ((1, 'L', handL, elbL, footL, kneeL, lift[0]), (-1, 'R', handR, elbR, footR, kneeR, lift[1])):
        sh = oc+Rc @ (V(s*r['sh'][0], r['sh'][1]+li, r['sh'][2])-V(*r['chest'])); h = h or ((s*2.1, 6.1, .3), (0, -1, 0), (s, 0, 0)); el, w, hv = ik(sh, W(h[0]), LU, LF, Q @ V(*e)); B['ua'+k] = mat4(frame(sh-el, -hv), sh); B['fa'+k] = mat4(frame(el-w, -hv), el)
        B['ha'+k] = mat4(Q @ frame(-V(*h[1]), V(*h[2])), w, 1.02); B['pad'+k] = mat4(Rc @ R.rot((0, 0, 1), s*li*14), sh)
        hj = op+Rp @ (V(s*r['hip'][0], r['hip'][1], 0)-V(*r['pelvis'])); f = f or ((s*.5, .5, 0), (0, -1, .2)); kj, an, kv = ik(hj, W(f[0]), LT, LS, Q @ V(*kn)); B['th'+k] = mat4(frame(hj-kj, kv), hj); B['sn'+k] = mat4(frame(kj-an, kv), kj); B['ft'+k] = mat4(frame(-(Q @ V(*f[1])), kv), an)
    B['world'] = np.eye(4); return B
def loc(B, b, p): M = B[b]; s = np.linalg.norm(M[:3, 0]); return (p-M[:3, 3]) @ M[:3, :3]/s**2
def at(B, b, p): return B[b][:3, :3] @ V(*p)+B[b][:3, 3]
def box_of(B, keys, pad): P = np.array([B[k][:3, 3] if isinstance(k, str) else k for k in keys]); return P.min(0)-pad, P.max(0)+pad

# ==================== the body, one smooth form in the pose: tall, narrow, long in the leg ====================
def torso_f(B):
    rc, rp, rw = V(*REST['chest']), V(*REST['pelvis']), V(*REST['waist'])
    def f(p):
        c = loc(B, 'chest', p)+rc; ab = lambda q: np.stack([np.abs(q[:, 0]), q[:, 1], q[:, 2]], 1); a = ab(c)
        d = ell(c, (0, 9.76, -.06), (.98, 1.46, .72)); d = smin(d, cap(a, (0, 10.82, -.10), (1.04, 10.90, -.12), .46, .36), .45); d = smin(d, cap(a, (.10, 11.50, -.20), (1.00, 11.10, -.18), .30, .22), .30)
        d = smin(d, ell(a, (.43, 9.98, .42), (.42, .48, .40)), .30); d = smin(d, ell(a, (.56, 9.7, -.40), (.52, .95, .34)), .3)
        w = loc(B, 'waist', p)+rw; d = smin(d, ell(w, (0, 8.28, -.02), (.78, 1.05, .54)), .50)
        q = loc(B, 'pelvis', p)+rp; b = ab(q); h = ell(q, (0, 7.36, -.04), (1.16, .84, .70)); h = smin(h, ell(b, (.46, 6.98, -.36), (.56, .66, .48)), .3); h = smin(h, ell(b, (.80, 6.88, .0), (.50, .78, .52)), .3); return smin(d, h, .50)
    return f
def neck_f(B):
    n = B['neck'][:3, 3]; h0 = at(B, 'head', (0, -.55, -.30)); a = n+B['neck'][:3, :3] @ V(0, -.25, 0)
    def f(p):
        d = cap(p, a, h0, .40, .31)
        for s in (-1, 1): d = smin(d, cap(p, at(B, 'chest', (s*.14, 2.40, .40)), at(B, 'head', (s*.40, -.38, -.42)), .09, .11), .16)
        return d
    return f
def leg_f(B, k):
    s = 1 if k == 'L' else -1; T, S = 'th'+k, 'sn'+k
    def f(p):
        t = loc(B, T, p); d = cap(t, (0, .1, 0), (0, -LT, .02), .60, .36); d = smin(d, ell(t, (s*.08, -1.0, .08), (.58, 1.7, .60)), .3); d = smin(d, ell(t, (-s*.05, -2.65, .13), (.37, .75, .36)), .25)
        c = loc(B, S, p); e = cap(c, (0, 0, .02), (0, -LS, 0), .32, .19); e = smin(e, ell(c, (s*.03, -.90, -.18), (.37, 1.0, .36)), .28); e = smin(e, ell(c, (0, -.02, .17), (.25, .30, .22)), .13); return smin(d, e, .22)
    return f
def arm_f(B, k):
    s = 1 if k == 'L' else -1
    def f(p):
        u = loc(B, 'ua'+k, p); d = cap(u, (0, 0, 0), (0, -LU, 0), .36, .23); d = smin(d, ell(u, (s*.02, -.30, 0), (.40, .62, .40)), .2); d = smin(d, ell(u, (0, -1.35, .08), (.28, .80, .28)), .2)
        w = loc(B, 'fa'+k, p); e = cap(w, (0, 0, 0), (0, -LF, 0), .245, .155); e = smin(e, ell(w, (s*.03, -.60, .02), (.29, .74, .28)), .2); e = smin(e, ell(w, (0, .02, -.14), (.16, .20, .14)), .12); return smin(d, e, .16)
    return f
def inb(B, bone, *fs):
    """Marks written in the space of one bone, for a part that lives in the world."""
    def f(S):
        k = S.l; S.l = loc(B, bone, k)
        for g in fs: g(S)
        S.l = k
    return f
def body_parts(B):
    o = []; h = .07; ln = lambda P, w=.05, **k: pen(P, w, ink=False, mat='suitd', **k)
    o.append(net('torso', torso_f(B), *box_of(B, ['pelvis', 'waist', 'chest', 'neck', 'padL', 'padR'], 1.9), h=h, mat='suit')); o.append(net('neck', neck_f(B), *box_of(B, ['neck', 'head'], .8), h=.05, mat='suit'))
    for k in 'LR':
        l = net('leg'+k, leg_f(B, k), *box_of(B, ['th'+k, 'sn'+k, 'ft'+k], .9), h=h, mat='suit'); a = net('arm'+k, arm_f(B, k), *box_of(B, ['ua'+k, 'fa'+k, 'ha'+k], .6), h=.05, mat='suit'); F = lambda S: S.l[:, 2] > -.05
        deco(a, inb(B, 'ua'+k, ln([(-.32, -2.36), (-.10, -2.16), (.18, -2.24)]), ln([(.30, -.92), (.10, -.78), (-.10, -.80)]))); deco(l, inb(B, 'th'+k, ln([(-.40, -3.10), (-.12, -2.98), (.14, -3.04)], .055, where=F), ln([(.44, -1.05), (.18, -1.30), (-.10, -1.42)], .055, where=F))); o += [l, a]
    for p in o: p.bone = 'world'
    return o

# ==================== the head: local origin between the eyes, chin -.98, crown 1.04 ====================
CH = 1.075      # below the eyes the face is this much shorter than it was first drawn: a natural length, no long chin
def head_f(p):
    p = np.stack([p[:, 0], np.where(p[:, 1] < 0, p[:, 1]*CH, p[:, 1]), p[:, 2]], 1)
    a = np.stack([np.sqrt(p[:, 0]**2+.0006), p[:, 1], p[:, 2]], 1)
    d = ell(p, (0, .30, -.18), (.62, .74, .86)); d = smin(d, ell(p, (0, .20, .12), (.535, .62, .61)), .22); d = smin(d, ell(p, (0, -.26, .18), (.425, .62, .535)), .20)      # skull, forehead, face
    d = smin(d, cap(a, (.43, -.30, -.14), (.350, -.58, .05), .080, .070), .16); d = smin(d, cap(a, (.350, -.58, .05), (.03, -.985, .590), .070, .052), .15)                      # a long fine jaw
    d = smin(d, ell(p, (0, -.69, .47), (.19, .34, .255)), .12); d = smin(d, ell(p, (0, -.980, .615), (.074, .078, .085)), .12); d = smin(d, ell(a, (.345, -.180, .41), (.150, .065, .185), ypr(40, 0, 0)), .16)   # teeth, chin, high cheekbone
    d = smin(d, cap(a, (.08, .165, .755), (.46, .235, .53), .055, .045), .10); d = smax(d, -ell(a, (.255, .01, .905), (.215, .120, .215), ypr(20, 0, 0)), .07); d = smin(d, ell(a, (.255, -.005, .525), (.185, .115, .150), ypr(14, 0, 0)), .04)   # brow, socket, eye
    n = cap(p, (0, .14, .712), (0, -.285, .925), .032, .040); n = smin(n, cap(p, (0, .05, .66), (0, -.285, .82), .050, .080), .06); n = smin(n, ell(p, (0, -.305, .925), (.046, .045, .062)), .05); n = smin(n, ell(a, (.060, -.338, .850), (.036, .036, .066)), .04); d = smin(d, n, .06)   # narrow nose
    d = smax(d, -ell(p, (0, -.425, .96), (.09, .034, .09)), .03); d = smin(d, ell(a, (.048, -.606, .775), (.108, .040, .052), ypr(24, 0, -8)), .04); d = smin(d, ell(p, (0, -.702, .762), (.110, .052, .056)), .05); return smax(d, -cap(a, (0, -.655, .84), (.155, -.650, .735), .009, .006), .02)
front = lambda S: S.l[:, 2] > .22
def view(yaw):
    """The face as a flat drawing seen from yaw degrees to her left: the big shadow is drawn there, in the angle we nearly always see."""
    r = V(math.cos(math.radians(yaw)), 0, -math.sin(math.radians(yaw))); return lambda S: np.stack([S.l @ r, S.l[:, 1]], 1)
EYE = [(.100, -.062, 1), (.170, .020), (.285, .064), (.430, .082, 1), (.385, -.008), (.285, -.056), (.178, -.074)]
def face_paint(lid=0., brow=0., mouth='calm', wide=0.):
    """A calm, severe, clean face; the rule of the client for every character: nothing extreme. lid: how far the upper lid has come down (0..1). wide: a little more open. brow: a little lower. mouth: calm, set or parted. Attack and hit are small changes of the same face."""
    P = view(46); q = lambda x, y: (x, y-(lid*.075-wide*.045)*(1-abs(x-.24)/.25)); E = [(q(*e[:2]) if i in (1, 2) else e[:2])+tuple(e[2:]) for i, e in enumerate(EYE)]; up = [e[:2] for e in E[:4]]; b = brow*.03
    def shorter(S): S.l = np.stack([S.l[:, 0], np.where(S.l[:, 1] < 0, S.l[:, 1]*CH, S.l[:, 1]), S.l[:, 2]], 1)
    o = [shorter, lambda S: S.force(np.ones(len(S.l), bool), 0),
        # one shadow, one edge: from the hair across the eyes, round the cheekbone and down to the chin
        fill([(-1.2, -.11, 1), (-.68, -.125), (-.605, -.06), (-.555, .06), (-.525, -.05), (-.455, -.155), (-.30, -.200), (-.135, -.165), (-.125, -.30), (-.215, -.47), (-.315, -.65), (-.345, -.82), (-.325, -.98), (-.34, -1.3, 1), (1.5, -1.3, 1), (1.5, 1.5, 1), (-1.2, 1.5, 1)], force=1, ax=P, smooth=8),
        fill([(-1.2, .46, 1), (-.62, .51), (-.30, .44), (-.02, .26), (.10, .02), (.115, -.30), (.10, -.80, 1), (1.5, -.8, 1), (1.5, 1.5, 1), (-1.2, 1.5, 1)], force=2, ax=P, smooth=8),      # the shadow of the hair itself
        fill([(.066, .105), (.088, .0), (.100, -.066), (.20, .02), (.33, .05), (.50, .112), (.54, .150), (.42, .200), (.22, .160)], force=2, mir=True, smooth=6, where=front),
        fill([(.034, -.255, 1), (.052, -.300), (.098, -.348, 1), (.070, -.385), (.0, -.366), (-.040, -.348, 1), (.0, -.338), (.030, -.328)], force=1, smooth=5, where=front),
        fill(E, 'eye', mir=True, smooth=8, where=front),
        pen([(.086, -.074), *up[1:3], (.434, .088), (.530, .136)], [.008, .022, .034, .034, .002], mir=True, where=front), pen([(.115, -.066), (.18, -.082), (.29, -.065), (.39, -.012), (.430, .066)], [.003, .007, .010, .010, .006], mir=True, where=front),
        pen([(.185, .092), (.27, .128), (.37, .142), (.46, .146)], [.002, .007, .008, .002], mir=True, where=front),
        fill([(.060, .100-b, 1), (.074, .140-b), (.24, .222-b*.4), (.40, .272), (.58, .236, 1), (.40, .246), (.24, .194-b*.4), (.112, .122-b)], 'brow', mir=True, smooth=8, where=front),
        pen([(.024, -.384), (.046, -.392), (.072, -.380), (.084, -.352)], [.003, .013, .011, .002], mir=True, where=front)]
    c = -.008 if mouth == 'set' else 0
    if mouth == 'parted':       # one short breath
        o += [fill([(-.145, -.640, 1), (-.048, -.584), (0, -.602), (.048, -.584), (.145, -.640, 1), (.06, -.650), (0, -.654), (-.06, -.650)], 'lip2', smooth=6, where=front), fill([(-.125, -.655, 1), (0, -.688), (.125, -.655, 1), (.078, -.752), (0, -.770), (-.078, -.752)], 'lip', smooth=6, where=front),
            fill([(-.140, -.641, 1), (-.06, -.645), (0, -.650), (.06, -.645), (.140, -.641, 1), (.070, -.682), (0, -.692), (-.070, -.682)], 'mouth', smooth=6, where=front)]
    else:
        o += [fill([(-.152, -.648+c, 1), (-.050, -.590), (0, -.608), (.050, -.590), (.152, -.648+c, 1), (.06, -.653), (0, -.658), (-.06, -.653)], 'lip2', smooth=6, where=front), fill([(-.128, -.662+c, 1), (0, -.665), (.128, -.662+c, 1), (.078, -.734), (0, -.750), (-.078, -.734)], 'lip', smooth=6, where=front),
            fill([(-.10, -.686, 1), (-.055, -.680), (-.015, -.688, 1), (-.055, -.701)], 'hairhi', smooth=5, where=front), pen([(-.168, -.655+c), (-.14, -.649+c), (-.06, -.653), (0, -.661), (.06, -.653), (.14, -.649+c), (.168, -.655+c)], [.003, .010, .011, .015, .011, .010, .003], where=front)]
    return o+[pen([(-.040, -.796), (0, -.803), (.040, -.796)], .010, where=front, ink=False)]
def ear_f(p):
    q = p*V(1, 1, 1)-V(.560, -.02, -.16); d = ell(q, (0, 0, 0), (.070, .235, .135), ypr(20, 0, 0) @ rot3(12)); return smax(d, -ell(q, (.075, .03, .01), (.055, .150, .075), ypr(20, 0, 0) @ rot3(12)), .02)
rot3 = lambda a: R.rot((1, 0, 0), a)
def head_parts(**k): return [put(deco(net('ear', ear_f, (.35, -.4, -.5), (.8, .4, .2), h=.018, mat='skin'), lambda S: S.force(np.linalg.norm((S.l-V(.63, .0, -.15))/V(.07, .16, .08), axis=1) < 1, 2), lambda S: S.force(np.linalg.norm((S.l-V(.63, .0, -.15))/V(.07, .16, .08), axis=1) >= 1, 1)), 'head'), put(deco(net('head', head_f, (-1, -1.25, -1.35), (1, 1.2, 1.25), h=.028, mat='skin'), *face_paint(**k)), 'head')]

# ==================== the comet: hair and mantle run together into one sickle ====================
SICKLE = [(-1.0, 15.35, -.6), (.75, 15.55, -1.3), (2.85, 15.20, -1.8), (4.75, 13.75, -2.2), (5.75, 11.2, -2.3), (5.6, 8.2, -2.1), (4.3, 5.2, -1.9), (2.0, 3.5, -1.6), (-.75, 3.10, -.8), (-3.4, 3.7, .5), (-5.5, 5.1, 1.3)]
WIDTH = ((0, .35), (.10, .72), (.26, .92), (.45, 1.02), (.62, 1.12), (.76, 1.0), (.88, .62), (1, 0))
class Sweep:
    """The middle line of the tail. pt(t, f, z): t along (0 = crown, 1 = point), f across (-1 outer edge .. 1 inner edge, the side of the body), z = depth."""
    def __init__(s, P=SICKLE, W=WIDTH): s.C = curve(P, 200); s.x = np.linspace(0, 1, 200); T = nrm(np.gradient(s.C, axis=0)); s.N = nrm(np.stack([T[:, 1], -T[:, 0], 0*T[:, 0]], 1)); s.W = np.array(W).T
    def pt(s, t, f=0, z=0): i = lambda A: np.array([np.interp(t, s.x, A[:, k]) for k in range(3)]); return i(s.C)+i(s.N)*f*np.interp(t, *s.W)+V(0, 0, z)
    def w(s, t): return np.interp(t, *s.W)
STEPS = (.40, .53, .66, .79)
def ramp(T0, T1, K=2, seed=0, lead=.15, steps=STEPS, bias=0.):
    """From nearly black at the root to ice white at the point, in four hard steps. The lighter tone always starts as a needle inside the darker one. K needles across the band."""
    r = np.random.default_rng(seed+400); c = np.concatenate([[0], np.cumsum(r.uniform(.7, 1.3, K))]); c /= c[-1]; ld = lead*r.uniform(.65, 1.35, K); pk = r.uniform(.35, .65, K)
    def f(S):
        u, v = S.uv.T; T = T0+(T1-T0)*v+bias; k = np.clip(np.searchsorted(c, u, 'right')-1, 0, K-1); x = (u-c[k])/(c[k+1]-c[k]); d = np.where(x < pk[k], x/pk[k], (1-x)/(1-pk[k])); q = T+ld[k]*(d-.35)
        for t, m in zip(steps, ('h1', 'h2', 'h3', 'h4')): S.set(q > t, m)
    return f
def strands(K=2, seed=0, v1=1.0, w=1.6):
    """A few quiet lines that follow the hair."""
    r = np.random.default_rng(seed+77); st = [((k+r.uniform(.25, .75))/K, r.uniform(.02, .35)*v1, r.uniform(.35, .60)*v1) for k in range(K)]
    def f(S):
        u, v = S.uv.T
        for uc, a, l in st: x = (v-a)/l; m = (x > 0) & (x < 1); d = np.abs(u-uc)*S.w; S.line(np.where(m, d/np.maximum(np.sqrt(np.clip(4*x*(1-x), 0, 1)), .15), 9), w)
    return f
def shine(v0, v1, K=2, seed=0, mat='hairhi'):
    """A broken band of cold shine across a lock: long hard needles."""
    r = np.random.default_rng(seed+5); st = [((k+.5)/K+r.uniform(-.08, .08), r.uniform(-.3, .3), r.uniform(.6, 1), r.uniform(.07, .13)) for k in range(K)]
    def f(S):
        u, v = S.uv.T
        for uc, o, l, w in st: c = (v0+v1)/2+o*(v1-v0); x = (v-c)/((v1-v0)*.5*l); m = np.abs(x) < 1; S.set(m & (np.abs(u-uc) < w*(1-np.abs(x)**1.4)), mat)
    return f
def bandlight(K=2, seed=0, amp=.34, L=(-.52, .70, .50)):
    """Light on a band, drawn like hair: one clear tone for each side of the ridge, and where the tones meet they run into each other in needles, not in patches."""
    r = np.random.default_rng(seed+900); ph = r.uniform(0, 1, 4)
    def f(S):
        u, v = S.uv.T; nl = S.N @ nrm(L); t = np.zeros(len(u), int); bn = np.linspace(0, 1, 19)
        for g in np.unique(S.g):
            m = S.g == g; k = np.clip((v[m]*18).astype(int), 0, 17); c = np.bincount(k, minlength=18); a = np.bincount(k, nl[m], 18)/np.maximum(c, 1); ok = c > 0; x = (bn[:-1]+bn[1:])/2; a = np.interp(x, x[ok], a[ok]); a = np.convolve(np.pad(a, 2, 'edge'), [.1, .2, .4, .2, .1], 'valid')
            q = np.interp(v[m], x, a)+amp*(np.abs(((u[m]*K*2+ph[0]) % 1)-.5)*2-.5); t[m] = np.where(q > .26, 0, np.where(q > -.42, 1, 2))
        for i in range(3): S.force(t == i, i)
    return f
def lock(name, P, face, seed=0, tail=None, th=.34, ridge=.30, sh=None, n=46, K=2, bone='world', kn=2, **k):
    p = blade(name, P, face, th=th, ridge=ridge, n=n, mat='hair', bone=bone, **k); w = max(q[3] for q in P)*2; p.recv = False; p.soft = True; return deco(p, bandlight(2, seed), lambda S: setattr(S, 'w', w), strands(K, seed, .62), *([shine(*sh, seed=seed)] if sh else []), *([ramp(*tail[:2], kn, seed, **(tail[2] if len(tail) > 2 else {}))] if tail else []), lambda S: S.line(np.where((S.uv[:, 1] < .985) & (S.uv[:, 1] > .07), S.e, 9), 5.0*S.pk))
def scalp_f(p):
    x, y, z = np.abs(p[:, 0]), p[:, 1], p[:, 2]; d = head_f(p)-.022-.075*np.clip(y-.15, 0, 1); line = np.where(z > .10, y-(.66-.12*np.exp(-(x/.12)**2)+.06*np.clip((x-.10)/.2, 0, 1)-1.9*np.clip(x-.40, 0, 1)), 1); return smax(d, -line*.6, .04)
def hair_parts(B, sw):
    """Seven broad bands: roots at the hairline, back over the skull, then out into the sweep. Five go all the way or nearly, two end in the open as points."""
    h = lambda x, y, z, w: (*at(B, 'head', (x, y, z)), w); s = lambda t, f, z, w: (*sw.pt(t, f, z), w*sw.w(t)); side, up = (-.2, .35, 1), (-.3, .75, .65); o = [put(net('scalp', scalp_f, (-1, -.8, -1.4), (1, 1.3, 1.2), h=.03, mat='hair'), 'head')]
    o.append(lock('h_far', [h(-.30, .70, .54, .03), h(-.48, .92, .0, .26), h(-.36, .94, -.80, .36), s(.13, -.62, -.6, .55), s(.23, -.84, -.5, .44), s(.31, -1.04, -.4, .27), s(.385, -1.40, -.3, 0)], up, 1, (.18, .86), sh=(.20, .34), K=1))
    o.append(lock('h_out', [h(-.06, .72, .60, .03), h(-.02, 1.04, .05, .26), h(-.02, .98, -.70, .38), s(.12, -.36, -.3, .60), s(.24, -.52, -.2, .50), s(.40, -.56, 0, .46), s(.56, -.56, 0, .46), s(.72, -.54, 0, .46), s(.86, -.46, 0, .46), s(1, 0, 0, 0)], up, 2, (-.03, 1), n=90, sh=(.08, .17), kn=2, K=3))
    o.append(lock('h_midb', [h(.20, .75, .56, .03), h(.36, .97, .08, .24), h(.34, .88, -.72, .34), s(.15, .10, .0, .50), s(.26, .02, .1, .46), s(.40, .0, .2, .42), s(.56, .0, .2, .42), s(.72, .0, .2, .42), s(.86, .05, .2, .40), s(.965, .15, .1, 0)], side, 3, (-.03, .97), n=90, sh=(.10, .20), kn=2, K=3))
    o.append(lock('h_low', [h(.52, .02, -.35, .06), h(.52, -.08, -.92, .29), s(.17, 1.28, .0, .46), s(.27, .72, .1, .46), s(.40, .60, .1, .44), s(.56, .60, .1, .42), s(.70, .60, .1, .40), s(.82, .60, .1, .30), s(.92, .55, .1, 0)], side, 4, (.02, .93), n=80, sh=(.16, .25), kn=2, K=3))
    o.append(lock('h_tem', [h(.42, .70, .55, .04), h(.58, .72, .06, .24), h(.58, .58, -.66, .33), s(.145, .82, .3, .46), s(.23, .66, .4, .38), s(.32, .52, .5, .24), s(.42, .35, .5, 0)], side, 5, (.02, .60), sh=(.20, .34), K=2))
    o.append(lock('h_side', [h(.53, .50, .42, .04), h(.655, .40, .0, .20), h(.64, .24, -.70, .31), s(.15, 1.12, .3, .40), s(.205, 1.08, .4, .32), s(.255, 1.14, .5, .19), s(.31, 1.38, .5, 0)], side, 6, (.16, .84), sh=(.18, .32), K=1))
    # one narrow lock on each side falls in front of the ear and hooks towards the opponent
    o.append(lock('h_hookL', [h(.50, .46, .42, .02), h(.595, .16, .24, .085), h(.615, -.25, .10, .105), h(.60, -.70, .04, .095), h(.56, -1.12, .06, .065), h(.47, -1.55, .28, 0)], (.8, 0, .6), 8, None, sh=(.25, .42), K=1)); 0 and o.append(lock('h_hookR', [h(-.44, .50, .50, .02), h(-.545, .22, .36, .07), h(-.56, -.20, .30, .09), h(-.52, -.65, .44, .07), h(-.44, -1.02, .80, 0)], (-.8, 0, .6), 9, None, K=1))
    return o

# ==================== meteorite glass ====================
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
def bracer(k, bone):
    """Forearm in meteorite glass: a six-sided sleeve, broken in four, that runs out in a point over the back of the hand."""
    s = 1 if k == 'L' else -1; g = np.random.default_rng(3 if s > 0 else 8); P = []
    for y, r, c in ((-.42, .39, -.02), (-.95, .40, -.02), (-1.7, .32, 0), (-2.28, .27, 0)): P += [(s*r*g.uniform(.92, 1.08)*math.sin(t), y+g.uniform(-.10, .10)+.10*math.cos(t), c+r*g.uniform(.92, 1.08)*math.cos(t)) for t in np.linspace(0, 2*np.pi, 7)[:-1]+.25]
    P += [(s*.05, .10, -.56), (s*.08, -2.90, -.26)]
    return broken('br'+k, P, [((0, -1.05, 0), (.35*s, 1, .5)), ((0, -1.75, 0), (-.5*s, 1, -.35)), ((.02, 0, 0), (1, .22, -.7*s))], gap=.07, bone=bone, slip=.05, seed=2 if s > 0 else 5)
def pauldron(k, bone):
    s = 1 if k == 'L' else -1; m = lambda P: [(s*x*.92, y*.92, z*.92) for x, y, z in P]
    P = m([(-.66, .40, .42), (-.70, .50, -.50), (-.10, .72, -.10), (.38, .68, .34), (.42, .62, -.46), (.98, .38, .30), (.92, .0, .56), (.92, .05, -.48), (.58, -.66, .52), (.56, -.60, -.48), (.02, -.18, .74), (.05, -.12, -.72), (.74, -1.05, .22), (-.30, .10, .66)])
    o = broken('pd'+k, P, [((.30, .2, 0), (.85, .10, -.55)), ((.2, -.05, 0), (.25, 1, .28)), ((-.12, .3, 0), (1, -.2, .5))], gap=.08, bone=bone, slip=.07, seed=1 if s > 0 else 4, shrink=.88)
    if s < 0: o += [crystal('sp1'+k, m([(.35, .30, .10)])[0], m([(1.22, 1.00, 1.36)])[0], .30, 5, 'glass', bone, 3, fat=.22, flat=.6, bend=-.10), crystal('sp2'+k, m([(.60, -.10, .20)])[0], m([(1.45, .32, 1.10)])[0], .25, 5, 'glass2', bone, 6, fat=.22, flat=.6, bend=-.06)]
    else: o += [crystal('sp1'+k, m([(.62, -.10, -.30)])[0], m([(.95, -1.35, .45)])[0], .30, 5, 'glass2', bone, 9, fat=.26, flat=.5, up=(1, 0, .3), bend=.06)]
    return o
def collar(bone):
    """Broken slabs round the back of the neck, and a breastplate in four pieces."""
    o = []; y0 = 2.06
    for i, (a, h, w, l) in enumerate(((-118, .80, .36, .16), (-150, 1.15, .42, .10), (178, 1.30, .46, .06), (146, 1.15, .44, .10), (112, .80, .40, .16), (74, .48, .38, .20), (-76, .46, .36, .20))):
        t = math.radians(a); d = V(math.sin(t), 0, math.cos(t)); b = V(0, y0, -.12)+d*V(.72, 0, .56); e = b+V(0, h, 0)+d*(.42 if abs(a) > 100 else .34)*h*.75+V(0, 0, .16*h); o.append(crystal(f'co{i}', b-V(0, .35, 0), e, w, 6, ('glass', 'glass2')[i % 2], bone, 20+i, fat=.34, flat=.34, up=d, butt=.9, bend=.10*(-1)**i))
    P = [(1.08, 2.42, -.36), (1.10, 2.02, .36), (1.00, 1.72, -.56), (-1.04, 2.40, -.34), (-1.06, 2.00, .36), (-1.00, 1.72, -.56), (.40, 2.84, .28), (.48, 2.90, -.44), (-.38, 2.84, .30), (-.46, 2.90, -.44), (.10, 2.62, .52), (.56, 1.50, .90), (-.54, 1.46, .89), (.05, .92, .92), (.45, 2.1, .78), (-.40, 2.1, .78), (.54, 1.5, -.78), (-.54, 1.5, -.78)]; c = (1.02, 2.30, .1)
    g = broken('gor', P, [(c, (.62, 1, .1)), (c, (.22, 1, -.25)), ((-.38, 2, 0), (1, .16, .22))], gap=.08, bone=bone, slip=.05, seed=6, shrink=.87); w = lambda S: S.l[:, 2] > .3
    for p in g[:-1]: deco(p, *[pen(q, .045, where=w, smooth=False) for q in ([(.36, 1.86), (.62, 2.18), (.60, 2.36), (.84, 2.60)], [(.36, 1.86), (.02, 2.16), (-.04, 2.40), (-.30, 2.62)], [(.36, 1.86), (.10, 1.56), (.16, 1.30), (.02, 1.02)], [(.36, 1.86), (.72, 1.78), (.88, 1.62)])])   # it was torn out: dead cracks, no light in them
    return o+g
def setting(bone, c=(.36, 1.86, .84), nd=(.40, .22, .90), r=.33):
    """The empty setting on her breast. It belonged to somebody else: four pearl-white prongs round a hole, bent open, one snapped off. The shard that was in it burns in the moon now."""
    F = frame(nd, (0, 1, 0)); F = np.stack([F[:, 0], F[:, 2], F[:, 1]], 1); c = V(*c); W = lambda x, y, z: c+F @ V(x, y, z); o = []; ring = lambda k, z, n=7, a=.2: [W(k*r*math.cos(t), k*r*math.sin(t), z) for t in np.linspace(0, 2*np.pi, n+1)[:-1]+a]
    o.append(hull('set_plate', ring(1.35, -.16)+ring(1.16, .10), 'pearl', bone)); q = hull('set_hole', ring(.84, .05)+ring(.84, .115), 'mouth', bone); q.ink = .5; o.append(q)
    for i, (a, l, sp) in enumerate(((48, .52, .62), (140, .56, .78), (228, .20, .10), (318, .50, .70))): t = math.radians(a); d = V(math.cos(t), math.sin(t)); o.append(crystal(f'set{i}', W(*(d*r*1.02), .02), W(*(d*r*(1.10+sp)), l), .105, 5, 'pearl', bone, 40+i, fat=.30, flat=.7, butt=.95))
    return o
def boot(k):
    """Shin in glass, foot like the point of a spear."""
    s = 1 if k == 'L' else -1; o = []
    def f(p): d = cap(p, (0, .12, -.02), (0, -.55, .08), .20, .21); d = smin(d, cap(p, (0, -.55, .08), (0, -1.30, .12), .20, .12), .15); return smin(d, cap(p, (0, .10, -.14), (0, -.22, -.19), .14, .10), .12)
    o.append(net('foot'+k, f, (-.6, -1.8, -.7), (.6, .6, .6), h=.045, mat='suit', bone='ft'+k)); P = []
    for y, w, z0, z1 in ((-.42, .24, -.17, .32), (-.95, .215, -.09, .30)): P += [(w, y, .02), (-w, y, .02), (w*.5, y-.08, z1), (-w*.5, y-.08, z1), (w*.5, y+.1, z0), (-w*.5, y+.1, z0)]
    o += broken('toe'+k, P+[(0, -2.05, .14), (0, .02, .38)], [((0, -.92, 0), (.2*s, 1, .6))], gap=.055, bone='ft'+k, seed=3, slip=.03); P = []
    for y, w, z in ((-.35, .33, .33), (-1.3, .33, .36), (-2.3, .245, .28)): P += [(w, y, .0), (-w, y, .0), (w*.45, y-.05, z), (-w*.55, y+.05, z)]
    return o+broken('gr'+k, P+[(0, .52, .50), (.28, -.05, .42), (-.28, -.05, .42), (.04*s, -3.20, .24)], [((0, -1.0, 0), (.5*s, 1, .3)), ((0, -1.8, 0), (-.4*s, 1, -.2))], gap=.065, bone='sn'+k, seed=5, slip=.04)

# ==================== hands: bare, cold, five long fingers that end in glass ====================
FL = [(.44, .29, .23), (.48, .32, .24), (.45, .30, .23), (.35, .23, .20)]; FR = [.082, .086, .082, .071]; FX = [.225, .077, -.075, -.215]; TL = (.40, .34, .25)      # a hand of real size, long fingers; the claws come on top
HAND = dict(    # (curl of three joints per finger, spread per finger, thumb: (forward, out), bend, bend)
    closing=([(22, 34, 26), (14, 30, 24), (16, 34, 26), (26, 38, 30)], [20, 6, -9, -25], ((20, 60), 18, 24)),
    reach=([(8, 18, 16), (2, 18, 16), (6, 22, 18), (14, 28, 22)], [22, 6, -11, -30], ((14, 60), 16, 16)),
    down=([(10, 20, 14), (16, 24, 16), (24, 28, 18), (32, 32, 20)], [12, 4, -5, -16], ((24, 60), 16, 18)),
    open=([(4, 12, 12), (-2, 10, 10), (2, 12, 12), (10, 18, 16)], [20, 7, -8, -25], ((10, 62), 12, 10)),
    point=([(-4, 6, 6), (4, 10, 10), (56, 62, 44), (62, 64, 44)], [5, -2, -2, -6], ((36, 30), 32, 28)),
    limp=([(20, 24, 16), (28, 28, 18), (34, 30, 20), (40, 32, 22)], [10, 3, -4, -12], ((26, 46), 18, 18)))
def rx(a): return ypr(0, a, 0)
def rz(a): return ypr(0, 0, a)
def hand_parts(k, pose, bone):
    s = 1 if k == 'L' else -1; cu, sp, th = HAND[pose]; o = []
    def palm(p):
        q = p*V(s, 1, 1); d = ell(q, (0, -.42, 0), (.30, .46, .125)); d = smin(d, cap(q, (0, .15, 0), (0, -.15, 0), .150, .165), .16); d = smin(d, ell(q, (.19, -.30, .08), (.13, .28, .12)), .1)
        for x in FX: d = smin(d, cap(q, (x*.62, -.25, -.03), (x, -.76, 0), .070, .088), .06)
        return d
    p = net('palm'+k, palm, (-.6, -1.05, -.4), (.6, .4, .4), h=.032, mat='hand', bone=bone); deco(p, *[pen([(s*x*.80, -.45), (s*x*1.0, -.72)], .016, where=lambda S: S.l[:, 2] < -.02, ink=False) for x in FX]); o.append(p)
    def finger(n, base, R0, Ls, rs, bends, side=0):
        J = [V(*base)]; Rs = []; M = R0
        for j, l in enumerate(Ls): M = M @ rx(-bends[j]) if not side else M @ rx(-bends[j]*.5) @ rz(-s*bends[j]*.9*(j > 0)); Rs.append(M); J.append(J[-1]+M @ V(0, -l, 0))
        def f(p): d = cap(p, J[0], J[1], rs*1.05, rs*.90); d = smin(d, cap(p, J[1], J[2], rs*.94, rs*.82), .02); d = smin(d, cap(p, J[2], J[2]+(J[3]-J[2])*.75, rs*.84, rs*.66), .02); return smin(d, ell(p, J[1], (rs*1.06,)*3), .03)
        q = np.array(J); a = net('f'+n+k, f, q.min(0)-.16, q.max(0)+.16, h=.026, mat='hand', bone=bone); o.append(a); M = Rs[-1]; t = J[2]+(J[3]-J[2])*.30; P = []
        for y, r in ((0, 1.10), (.26, 1.14)): P += [t+M @ V(rs*r*math.cos(g), -y-.06*math.sin(g), rs*r*math.sin(g)) for g in np.linspace(0, 2*np.pi, 7)[:-1]]
        P.append(t+M @ V(0, -.84-.08*(n == '1'), .13)); o.append(hull('c'+n+k, P, 'claw', bone))
    for i in range(4): finger(str(i), (s*FX[i], -.78+.04*(i in (0, 3)), 0), rz(s*sp[i]), FL[i], FR[i], cu[i])
    finger('t', (s*.21, -.20, .09), rz(s*th[0][1]) @ rx(-th[0][0]), TL, .098, (0, th[1], th[2]), 1); return o
def gear(B, hands=('down', 'closing')):
    o = collar('chest')+setting('chest')
    for k in 'LR': o += pauldron(k, 'pad'+k)+bracer(k, 'fa'+k)+hand_parts(k, hands[k == 'R'], 'ha'+k)+boot(k)
    for p in o:
        if p.name[:4] == 'palm' or (p.name[0] in 'fc' and p.name[1] in '0123t'): p.recv = False
    return o

# ==================== the mantle: bodice, belt, split skirt that runs over into the tail ====================
def stars(n=9, seed=0, area=(0, 1, 0, 1), mat='ice', r=.030, asp=1.):
    """A few small hard stars in the dark of the cloth. asp = length of the strip / width."""
    g = np.random.default_rng(seed); q = [(g.uniform(*area[:2]), g.uniform(*area[2:]), k) for k in ([.7, .5]+[.16]*n)[:n]]
    def f(S):
        for x, y, k in q:
            a, b = np.abs(S.uv[:, 0]-x), np.abs(S.uv[:, 1]-y)*asp; S.set((np.sqrt(a)+np.sqrt(b) < np.sqrt(r*k*4)) if k > .3 else (np.hypot(a, b) < r*k*1.6), mat)
    return f
def skirt(name, B, a0, a1, way, flip=False, folds=2, amp=.24, T=(.30, 1.0), seed=0, n=72, m=64, K=3, steps=STEPS, st=0, lead=.15):
    """From the belt into the tail. a0..a1: where it starts round the hips (degrees, 0 = front, + = her left). way(u) -> list of world points after the hip. Few broad folds."""
    P = np.zeros((m, n, 3)); us = np.linspace(0, 1, n)
    for j, u in enumerate(us): a = math.radians(a0+(a1-a0)*u); s_, c_ = math.sin(a), math.cos(a); P[:, j] = curve(np.array([at(B, 'pelvis', (.86*s_, .72, .62*c_)), at(B, 'pelvis', (1.10*s_, .28, .82*c_))]+[V(*q) for q in way(u)]), m)
    v = np.linspace(0, 1, m)[:, None]; Nn = nrm(np.cross(np.gradient(P, axis=1), np.gradient(P, axis=0))); ph = 2*np.pi*folds*us+seed; g = np.clip(v*1.9, 0, 1)**1.2*np.clip((1-v)*3.2, 0, 1); P = P+Nn*(np.sin(ph)[None]*amp*g)[..., None]
    p = sheet_(name, P if flip else P[:, ::-1]); p.recv = False; p.soft = True; return deco(p, *([stars(st, seed, (.12, .88, .28, .60), asp=2.6)] if st else []), ramp(*T, K, seed+3, steps=steps, lead=lead), lambda S: S.line(np.abs(S.e-.10), 1.4))
def L_(a, b, u): return tuple(np.array(a, float)*(1-u)+np.array(b, float)*u)
def dress(B, sw, nearw=None, farw=None):
    t = torso_f(B); rc = V(*REST['chest']); o = []
    def bod(p):
        q = loc(B, 'waist', p)+V(*REST['waist']); c = loc(B, 'chest', p)+rc; d = t(p)-.07; return smax(smax(d, c[:, 1]-10.40-.25*c[:, 0], .03), 7.95-q[:, 1], .03)
    lo, hi = box_of(B, ['pelvis', 'waist', 'chest', 'neck'], 1.7); b = net('bodice', bod, lo, hi, h=.055, mat='cloth', bone='world'); b.recv = False; w = lambda S: S.l[:, 2] > 0
    fold = lambda P, wd=.032: pen(P, wd, ink=False, where=w, mat='clothd'); deco(b, inb(B, 'chest', pen([(.10, 1.30), (.03, .60), (-.02, -.20), (-.06, -.85)], [.028]*4, where=w, mat='edge'), pen([(.155, 1.30), (.085, .60), (.035, -.20), (-.005, -.85)], [.045]*4, where=w)),
        inb(B, 'waist', fold([(.70, .10), (.30, .34), (-.05, .42)]), fold([(.72, .38), (.44, .66), (.16, .78)]), fold([(-.70, .05), (-.40, .20), (-.20, .20)]))); o.append(b)
    def belt(p): q = loc(B, 'waist', p)+V(*REST['waist']); return smax(np.abs(t(p)-.09)-.045, np.abs(q[:, 1]-8.0+.16*q[:, 2])-.17, .03)
    o.append(deco(net('belt', belt, lo, hi, h=.05, mat='suit', bone='world'), inb(B, 'waist', lambda S: S.line(np.abs(np.abs(S.l[:, 1]-.02+.16*S.l[:, 2])-.10), 1.4))))
    o += broken('clasp', [(-.34, .10, .60), (.32, .15, .57), (.05, .36, .62), (-.05, -.60, .70), (-.18, -.20, .80), (.18, -.12, .78), (.02, .12, .84), (-.25, .1, .42), (.25, .1, .42), (0, -.4, .52)], [((0, 0, 0), (1, .45, 0))], gap=.05, bone='waist', slip=.03)
    s = lambda t, f, z=0: tuple(sw.pt(t, f, z)); A = lambda a, b, u: a+(b-a)*u
    def ring(k, a, y, r, dz=0): a = math.radians(a); return tuple(at(B, 'th'+k, (r*math.sin(a), y, r*math.cos(a)))+V(0, 0, dz))
    near = lambda u: [ring('L', A(34, 200, u), -.42, .88), ring('L', A(50, 200, u), -1.45, .90)]+nearw(u, s, L_, ring)
    def far(u):
        r = [ring('R', A(40, -170, u), -.45, .88), ring('R', A(52, -170, u), -1.5, .90), ring('R', A(80, -170, u), -2.85, .74, .12)]; k = max(0, 1-u/.22); k = k*k*(3-2*k); e = [at(B, 'thL', (.14, -.42, .90)), at(B, 'thL', (-.36, -1.5, .86)), at(B, 'thR', (.54, -2.8, .72))]
        return [L_(x, y, k) for x, y in zip(r, e)]+farw(u, s, L_, ring)
    o.append(skirt('m_near', B, 46, 200, near, folds=2.2, amp=.20, T=(.24, 1.0), seed=1, K=3, st=6)); o.append(skirt('m_far', B, 62, -165, far, True, folds=1.6, amp=.18, T=(.12, 1.0), seed=5, K=2, steps=(.55, .66, .76, .86))); return o

# ==================== the three objects ====================
def tongue(name, P, z, mat, bone='world', n=40, ink=1):
    """A flat tapered piece in the picture plane: (x, y, half width) along its middle. For the light of tails and flames."""
    P = np.asarray(P, float); C, w = curve(np.column_stack([P[:, :2], 0*P[:, 0], P[:, 2]]), n); w = np.maximum(w[:, 0], 0); T = nrm(np.gradient(C, axis=0)); Nn = np.stack([-T[:, 1], T[:, 0]], 1); a, b = C[:, :2]+Nn*w[:, None], C[:, :2]-Nn*w[:, None]
    p = Part(name); p.grid(np.stack([np.column_stack([a, np.full(n, z)]), np.column_stack([b, np.full(n, z)])], 1), np.zeros((n, 2, 2)), np.ones((n, 2))); p.done(mat); p.double = True; p.back = mat; p.bone = bone; p.ink = ink; p.recv = False; return p
def tail2(name, P, z, bone, k=(1, .70, .42), l=(1, .86, .66), mats=('icem', 'ice', 'ice3'), ink=1):
    """One tail of the comet in three hard steps of light."""
    P = np.asarray(P, float); C, w = curve(np.column_stack([P[:, :2], 0*P[:, 0], P[:, 2]]), 40); o = []
    for j, (kw, kl, m) in enumerate(zip(k, l, mats)):
        q = int(39*kl)+1; f = np.clip((1-np.arange(q)/(q-1))*3.0, 0, 1)**.7 if kl < 1 else np.ones(q); o.append(tongue(f'{name}{j}', np.column_stack([C[:q, :2], w[:q, 0]*kw*f])[::3 if q > 12 else 1], z+.05*j, m, bone, ink=ink if j == 0 else 0))
    return o
MR, MA, MC = 2.45, nrm(V(.90, .26, .34)), V(-.72, -.40, -.55)     # radius of the moon it came from, the middle line of the piece, the middle of the old moon
MU = nrm(V(0, 0, 1)-MA*MA[2]); MV = np.cross(MA, MU); MV = MV*np.sign(MV[1])
EDGE = ((-180, 48), (-140, 50), (-112, 52), (-90, 68), (-78, 58), (-55, 46), (-38, 50), (-20, 38), (4, 42), (22, 36), (40, 48), (58, 56), (76, 70), (90, 88), (106, 66), (140, 52), (180, 48))     # how far the old crust still reaches round the middle line: a long horn above, a short one below
FACES = [((-.52, .04, .85), .98), ((-.36, -.46, .80), .96), ((-.42, .50, .75), 1.04), ((-.66, -.74, .10), .74), ((-.50, .86, .10), .98), ((-.97, .22, .10), .86), ((-.86, -.42, .28), .78), ((-.30, -.93, .20), 1.15), ((-.30, .1, -.95), .7)]    # the broken inside: long flat faces that run together in one point
CRATERS = [(.30, .16, .40), (.10, -.36, .28), (.56, -.10, .21), (-.02, .56, .26), (.44, .52, .17), (.36, -.56, .15), (-.22, .10, .24), (.18, .92, .16), (.62, .22, .10), (.12, .28, .09), (-.10, -.12, .11), (.02, 1.45, .15), (.30, 1.20, .09)]
def moon_parts(name, bone, half=None, shard=True, lit=True):
    """The large piece of the broken moon. Its back is old crust with craters, its horns and its broken faces look to the opponent (-x). On the break: the thick pale crust, then dark rock in layers, and in the middle the stolen star shard with its light in the cracks. half = 'u' or 'd': one half for the down heavy."""
    n = [nrm(V(*q)) for q, _ in FACES]; d = [q for _, q in FACES]; cr = [(nrm(MA+u*MU+v*MV)*MR, r) for u, v, r in CRATERS]; tri = lambda x: np.abs((x % 1)-.5)*4-1; TH = .44; EA, ET = np.array(EDGE, float).T
    def sph(q):
        e = np.linalg.norm(q, axis=1)-MR
        for h, r in cr: l = np.linalg.norm(q-h, axis=1); e = np.maximum(e, -(np.linalg.norm(q-h*(1+1.15*r/MR), axis=1)-r*1.53)); e = e-.05*np.exp(-((l-r*1.05)/(.16*r))**2)
        return e
    def reach(q):
        """angle left to the edge of the crust, in radians"""
        r = np.maximum(np.linalg.norm(q, axis=1), 1e-6); th = np.degrees(np.arccos(np.clip(q @ MA/r, -1, 1))); al = np.degrees(np.arctan2(q @ MV, q @ MU)); return np.radians(np.interp(al, EA, ET)+3.6*tri(al/33+.15)+1.7*tri(al/14.5+.3)-th)
    cuts = lambda q: np.stack([q @ m-e for m, e in zip(n, d)], 1)
    F = n[0]; G0 = nrm(np.cross(np.cross(F, V(1, 0, 0)), F)); G0 = G0*np.sign(G0[0]); Yv = np.cross(F, G0); Yv = Yv*np.sign(Yv[1]); C0 = V(.42, .06, 0); C0 = C0+F*(d[0]-C0 @ F)      # the big front face: along it, across it, and where the shard sits
    part_ = lambda q: q @ MV+.10+.10*tri(q @ MA*.75+.1)+.05*tri(q @ MA*1.75+.3)       # the line where it can part
    def f(p):
        q = p-MC; r = np.linalg.norm(q, axis=1); a = reach(q); shell = np.maximum(-a*r*.75, (MR-TH*np.clip(a/.40, .12, 1))-r); inner = np.maximum(cuts(q).max(1), r-(MR-TH*.6)); e = np.maximum(np.minimum(shell, inner), sph(q))
        if shard: e = np.maximum(e, -ell(q, C0+F*.06, (.36, .30, .52), np.stack([Yv, F, G0], 1)))
        if half: e = np.maximum(e, part_(q)*(-1 if half == 'u' else 1)+.03)
        return e
    p = net(name, f, (-2.2, -2.7, -2.7), (2.2, 2.6, 2.4), h=.042, mat='moon', bone=bone)
    rays = [[(0, 0), (.40, .14), (.62, -.04), (1.0, .14), (1.4, .04)], [(0, 0), (-.40, -.10), (-.66, .06), (-1.0, -.02)], [(0, 0), (.10, .46), (.38, .62), (.40, 1.0), (.66, 1.4)], [(0, 0), (.20, -.42), (.50, -.58), (.52, -.92), (.8, -1.2)], [(0, 0), (-.26, .34), (-.52, .36)], [(0, 0), (-.22, -.36), (-.46, -.40)]]
    def paint(S):
        q = S.l-MC; c = cuts(q); r = np.linalg.norm(q, axis=1); lay = MR-r; inn = sph(q) < -.03; srt = np.sort(c, 1); a = np.stack([(q-C0) @ G0, (q-C0) @ Yv], 1); y = q @ Yv; rockf = inn & (c.max(1) > -.05)
        wob = .05*tri(y*.9)+.03*tri(y*2.3+.3); S.set(inn, 'rim'); S.set(inn & (lay > TH*.92), 'rock'); S.set(inn & (lay > TH+.22+wob) & (lay < TH+.40+wob), 'rock2'); S.set(inn & (lay > TH+.82-wob) & (lay < TH+1.12-wob*.5), 'rock2')
        S.line(np.where(rockf & (lay > TH*.95), srt[:, -1]-srt[:, -2], 9), 1.8, True)
        for l0, k in ((.22, 1), (.40, 1), (.82, -1), (1.12, -.5)): S.line(np.where(inn, np.abs(lay-TH-l0-k*wob), 9), 1.4)
        for h, rr in cr: S.line(np.where(inn, 9, np.abs(np.linalg.norm(q-h, axis=1)-rr)), 1.6)
        ok = rockf & (np.abs((q-C0) @ F) < .5) & (S.N @ F > .3); best = np.full(len(q), 9.0)
        for k, P in enumerate(rays):
            P = np.array(P); L0 = 0; tot = np.linalg.norm(np.diff(P, axis=0), axis=1).sum()
            for u0, u1 in zip(P[:-1], P[1:]): l = np.linalg.norm(u1-u0); tt = np.clip(((a-u0) @ (u1-u0))/l**2, 0, 1); best = np.minimum(best, np.linalg.norm(a-u0-tt[:, None]*(u1-u0), axis=1)-(.090 if k < 2 else .070)*(1-.85*(L0+tt*l)/tot)); L0 += l
        best = np.where(ok, best, 9); g = np.where(inn, 9, np.abs(part_(q))+(.02 if half else 0))
        if lit: S.set(best < .045, 'iced'); S.set(best < 0, 'ice'); S.set(best < -.028, 'ice3'); S.set(g < .056, 'iced'); S.set(g < .032, 'ice'); S.set(g < .012, 'ice3')
        w = np.degrees(np.arctan2(a[:, 1], a[:, 0])); hs = np.hypot(a[:, 0], a[:, 1])/(.44+.13*tri(w/72+.2)+.07*tri(w/31)); S.set(ok & (hs < 1.22), 'iced' if lit else 'rock2'); S.set(ok & (hs < .92) & lit, 'icem'); S.set(np.linalg.norm(np.stack([(q-C0) @ G0/.53, (q-C0) @ Yv/.31, (q-C0-F*.02) @ F/.47], 1), axis=1) < 1, 'ice' if lit else 'rock2')
    deco(p, paint); o = [p]
    if shard: o += star_parts(name, bone, MC+C0-F*.16, nrm(F*.58-G0*.66+Yv*.46), Yv, .92)
    return o
def star_parts(name, bone, c, axis, up, s=1.0):
    """The stolen star shard: a six-sided crystal with a white heart and three splinters round its foot."""
    A = nrm(axis); U = nrm(np.cross(A, up)); W = np.cross(U, A); Q = lambda a, b, h: c+(A*h+U*a+W*b)*s; g = np.random.default_rng(12)
    P = [Q(.27*k*math.cos(t), .32*k*math.sin(t), h) for k, h in ((.8, -.25), (1.0, .42), (.80, .80)) for t in np.linspace(0, 2*np.pi, 7)[:-1]+.35*g.uniform(.7, 1.3)]+[Q(-.10, .06, 1.30)]; o = [hull(name+'star', P, 'star', bone, tol=.98)]
    for i, (x, y, h, l, w) in enumerate(((.30, .16, -.2, .78, .15), (-.12, -.36, -.2, .60, .13))): o.append(crystal(f'{name}st{i}', Q(x*.7, y*.7, h), Q(x*1.35, y*1.35, l), w*s, 5, 'star', bone, 30+i, fat=.55, flat=.8, butt=.8))
    return o
def comet_parts(name, bone, tails=True):
    """The quick object: a nucleus with flat faces, blunt side to the opponent (-x), and two separate tails: broad dust, thin straight gas."""
    P = [(-.98, .10, .05), (-.86, -.34, .28), (-.80, .42, .22), (-.42, .66, -.10), (-.36, -.62, .05), (-.30, .34, .60), (-.24, -.26, .64), (.28, .54, .26), (.36, -.46, .34), (.72, .20, .10), (.66, -.16, -.10), (.10, .10, -.6), (-.6, -.1, -.5)]
    n = hull(name, [(x*.92, y*.92, z*.92) for x, y, z in P], 'glass', bone, tol=.97); deco(n, pen([(-.90, -.02), (-.52, .12), (-.40, -.10), (.02, .06), (.22, -.12), (.60, .02)], [.02, .055, .05, .05, .04, .01], mat='ice2', where=lambda S: S.l[:, 2] > -.1, smooth=False), pen([(-.40, -.10), (-.34, -.42)], [.045, .01], mat='ice', where=lambda S: S.l[:, 2] > -.1, smooth=False), pen([(.02, .06), (.08, .44)], [.045, .01], mat='ice', where=lambda S: S.l[:, 2] > -.1, smooth=False)); o = [n]
    if tails: o += tail2(name+'d', [(-1.20, .0, .36), (-.95, .02, .66), (-.40, .08, .88), (.45, .30, .74), (1.5, .72, .50), (2.7, 1.26, .26), (3.75, 2.0, 0)], -.95, bone)+tail2(name+'g', [(.1, -.42, .36), (.9, -.52, .30), (2.0, -.66, .17), (3.2, -.80, 0)], -.90, bone, l=(1, .84, .60))
    return o
def small_parts(name, bone):
    """The small shard: a clear double-pointed splinter that never strikes. Upright, slim, bright: the only one of the three without rock."""
    g = np.random.default_rng(4); P = [(0, 1.42, 0), (.03, -1.18, .02)]
    for y, r in ((.62, .27), (.18, .40), (-.30, .34)): P += [(r*math.cos(t)*g.uniform(.9, 1.1), y+g.uniform(-.09, .09), .72*r*math.sin(t)) for t in np.linspace(0, 2*np.pi, 6)[:-1]+.4]
    a = hull(name, P, 'star', bone, tol=.98); b = crystal(name+'b', (.20, -.62, .10), (.50, .18, .20), .13, 5, 'glass', bone, 7, fat=.35, flat=.7); return [a, b]
def aura_parts(bone, k=1.0, c=(-.10, -.36), z=.10):
    """The stolen shard burns: flat cold tongues in two layers that creep out of the break towards the opponent. k = how strong (rest 1, blow 1.5)."""
    o = []
    for i, (a, l, w, b) in enumerate(((201, 1.70, .18, -.08), (182, 2.15, .24, .10), (163, 2.40, .26, -.10), (147, 1.95, .20, .10))):
        a = math.radians(a); d = V(math.cos(a), math.sin(a)); n = V(-d[1], d[0]); P = [(*(V(*c)+d*l*(.5+.5*k)*t+n*b*l*math.sin(t*5.2)*t), w*h) for t, h in ((0, .5), (.3, .9), (.55, 1), (.78, .55), (1, 0))]
        for j, (kl, kw, m) in enumerate(((1, 1, 'icem'), (.80, .50, 'ice2'))): P2 = [(c[0]+(x-c[0])*kl, c[1]+(y-c[1])*kl, w_*kw) for x, y, w_ in P]; o.append(tongue(f'au{i}{j}', P2, z+.05*j+.01*i, m, bone, ink=1-j))
    return o
DUST = ((.56, .30, .17), (.60, .62, .10), (.735, .24, .26), (.765, .52, .13), (.93, .34, .16), (.955, .60, .09))
def dust(sw):
    """Fine dust and ice off the outer edge of the tail: (where along it, how far off, size). Small, close, never a hit."""
    o = []
    for i, (t, off, l) in enumerate(DUST): p = sw.pt(t, -1.0-off/max(sw.w(t), .4), 0); d = nrm(sw.pt(min(1, t+.03), -1, 0)-sw.pt(t, -1, 0)); o.append(crystal(f'dust{i}', p-d*l*.6, p+d*l, l*.30, 5, ('glass', 'h3', 'glass2')[i % 3], 'world', 3+i, fat=.35, flat=.6))
    return o
# where the three hang at rest: (position, size, turn)
REST3 = dict(moon=((-6.0, 14.3, .4), 1.05, (8, 4, 12)), comet=((-5.2, 7.2, 1.6), .90, (0, 0, 6)), small=((7.45, 8.9, -1.2), 1.0, (12, 0, -8)))
def three(B, pos=None, drop=(), burn=1.0):
    o = []; pos = dict(REST3, **(pos or {}))
    for b, f in (('moon', moon_parts), ('comet', comet_parts), ('small', small_parts)):
        if b in drop or not pos.get(b): continue
        p, s, t = pos[b]; B[b] = mat4(ypr(*t), p, s); o += f(b, b)+(aura_parts(b, burn) if b == 'moon' and burn else [])
    return o

# ==================== poses ====================
POSES = dict(
    idle=dict(root=(1.35, 2.55, 0), yaw=-46, tilt=6, pel=(4, 5, 2), waist=(-3, 10, -2), chest=(-3, 12, -3), neck=(0, 12, 0), headw=(-44, 9, 4), lift=(.02, .06), hands=('down', 'reach'),
        handR=((-2.05, 7.35, 4.10), (-.46, .34, .80), (.80, .26, .42)), elbR=(-1, -1, -.1), handL=((2.45, 6.60, -.72), (-.02, -.90, .42), (-1, -.5, -.30)), elbL=(.55, 0, -1), footL=((.55, .48, -1.15), (.02, -1, -.06)), footR=((-.42, .98, -1.0), (-.02, -1, -.02)), kneeL=(.15, 0, 1), kneeR=(-.1, 0, 1),
        nearw=lambda u, s, L, ring: [L((1.6, 6.7, .6), (2.95, 7.3, -1.4), u), L((2.5, 5.2, -.2), s(.62, 1.10, .3), u), L(s(.70, 1.05, .5), s(.70, .35, .4), u), L(s(.80, .90, .5), s(.80, .20, .4), u), L(s(.90, .75, .4), s(.90, .0, .4), u), s(.985, .2, .4)],
        farw=lambda u, s, L, ring: [L((-1.2, 6.1, 1.6), (-.7, 5.6, -.3), u), L((-2.3, 5.75, 1.4), (-2.05, 5.15, .6), u), (-3.7, 6.35, 1.3)]))
SWP = [(-1.0, 15.35, -.6), (1.0, 15.5, -1.3), (3.4, 14.9, -1.8), (5.7, 13.3, -2.2), (7.1, 11.0, -2.3), (7.6, 8.2, -2.1), (6.8, 5.0, -1.9), (4.8, 3.1, -1.6), (2.2, 2.6, -.9), (-.4, 3.1, 0), (-2.4, 4.2, .6)]
POSES['point'] = dict(root=(1.35, 2.55, 0), yaw=-60, tilt=7, pel=(6, 6, 0), waist=(4, 8, 0), chest=(6, 8, 0), neck=(-6, 12, 0), headw=(-58, 6, 2), lift=(0, .10), hands=('limp', 'point'), sw=(SWP, WIDTH),
    handR=((-1.0, 10.9, 4.95), (0, .02, 1), (.35, -.9, 0)), elbR=(-1, -.6, 0), handL=((.35, 7.6, -1.15), (-1, .1, -.2), (.1, .1, -1)), elbL=(1, -.1, -.5), footL=((.45, .55, -1.3), (.02, -1, -.12)), footR=((-.42, 1.05, -1.1), (-.02, -1, -.06)), kneeL=(.15, 0, 1), kneeR=(-.1, 0, 1),
    nearw=lambda u, s, L, ring: [L((2.0, 6.7, .6), (3.4, 7.2, -1.4), u), L((3.2, 5.0, -.2), s(.62, 1.02, .3), u), L(s(.70, 1.05, .5), s(.70, .35, .4), u), L(s(.80, .90, .5), s(.80, .20, .4), u), L(s(.90, .75, .4), s(.90, .0, .4), u), s(.985, .2, .4)],
    farw=lambda u, s, L, ring: [L((-.7, 6.1, 1.6), (-.2, 5.6, -.3), u), L((-1.7, 5.6, 1.4), (-1.4, 5.0, .6), u), (-3.2, 5.9, 1.3)],
    objs=dict(moon=((2.6, 19.6, -3), 1.0, (8, 4, 12)), comet=((-9.0, 13.2, 1.2), 1.0, (0, 0, 2)), small=None))
SWD = [(-4.6, 11.5, -.4), (-2.6, 12.4, -1.0), (-.2, 12.7, -1.6), (2.4, 12.7, -2.0), (5.0, 13.1, -2.2), (7.4, 14.2, -2.2), (9.4, 16.0, -2.0), (10.6, 18.4, -1.8), (10.6, 20.8, -1.6)]
POSES['dive'] = dict(root=(6.4, 3.4, 0), yaw=-58, tilt=61, pel=(0, 2, 0), waist=(-2, -4, 0), chest=(4, -4, -2), neck=(-4, -16, 0), headw=(-56, 12, 10), lift=(0, .18), hands=('limp', 'point'), sw=(SWD, ((0, .35), (.10, .72), (.28, .92), (.5, 1.05), (.7, .98), (.86, .62), (1, 0))),
    handR=((-1.0, 14.2, 3.55), (0, .82, .58), (.35, -.5, .75)), elbR=(-1, -.3, -.2), handL=((.55, 7.4, -1.10), (-1, .15, -.2), (.1, .1, -1)), elbL=(1, -.1, -.5), footL=((.50, .50, -1.0), (.02, -1, -.10)), footR=((-.42, 1.15, -1.3), (-.02, -1, -.10)), kneeL=(.15, 0, 1), kneeR=(-.1, 0, 1),
    nearw=lambda u, s, L, ring: [L((3.6, 7.9, .9), (2.6, 9.6, -1.2), u), L((5.8, 8.6, .5), (4.6, 10.8, -1.2), u), L((7.8, 10.6, .3), (6.6, 12.6, -1.0), u), L(s(.70, 1.35, .4), s(.62, .6, .3), u), L(s(.86, 1.1, .4), s(.82, .3, .3), u), s(.96, 1.2, .4)],
    farw=lambda u, s, L, ring: [L((3.3, 4.6, .8), (3.0, 6.0, -.8), u), L((5.4, 4.0, .4), (5.4, 5.6, -.8), u), L((7.8, 4.6, .2), (7.6, 5.8, -.4), u), (10.4, 7.4, 0)],
    objs=dict(moon=None, comet=((-11.5, 7.2, 1.2), 1.15, (0, 0, 24)), small=((1.6, 16.9, -1), .8, (12, 0, 40))))
POSES['big'] = dict(root=(1.2, 2.55, 0), yaw=-52, tilt=1, pel=(8, 2, 2), waist=(6, -4, 0), chest=(8, -4, 0), neck=(-8, 10, 0), headw=(-52, 2, 0), lift=(0, .16), hands=('open', 'open'), sw=(SWP, WIDTH),
    handR=((-2.3, 11.6, 4.35), (-.35, .30, .9), (.30, -.55, .8)), elbR=(-1, -.8, 0), handL=((3.9, 8.7, -2.2), (.75, -.55, -.35), (.2, -.8, .5)), elbL=(.5, -.6, -1), footL=((.45, .55, -1.2), (.02, -1, -.12)), footR=((-.42, 1.05, -1.0), (-.02, -1, -.06)), kneeL=(.15, 0, 1), kneeR=(-.1, 0, 1),
    nearw=POSES['point']['nearw'], farw=POSES['point']['farw'], objs=dict(moon=((-13.3, 8.6, 0), 2.62, (6, 2, -4)), comet=((3.2, 20.2, -2), .85, (0, 0, 6)), small=((10.6, 13.5, -1.2), .95, (12, 0, -8))))
def cam(k, box, eye=(0, 6.0, 52), look=(0, 9.0, 0)): x0, y0, x1, y1 = box; return Cam(eye, look, k, int((x1-x0)*k), int((y1-y0)*k), -x0*k+look[0]*k, y1*k-look[1]*k)
def figure(B, sw=None, hands=('down', 'closing'), nearw=None, farw=None, objs=None, face=None, nodust=False, **_):
    sw = Sweep(*sw) if sw else Sweep(); return body_parts(B)+head_parts(**(face or {}))+hair_parts(B, sw)+gear(B, hands)+dress(B, sw, nearw, farw)+three(B, objs)+([] if nodust else dust(sw))
def shot(name, k, box, ss=2, lw=None, drop=(), pose=None, only=None):
    """A pose at k pixels per unit as RGBA, its camera and its skeleton. lw = weight of the pen."""
    P = dict(POSES[name], **(pose or {})); B = skeleton(**P); ps = [p for p in figure(B, **P) if not p.name.startswith(tuple(drop) or ('?',)) and (not only or p.name.startswith(only))]; c = cam(k, box); f = lw or max(.42, k/47)
    return R.render(ps, B, c, MATS, INK=INK, ss=ss, w_out=6.0*f, w_in=3.0*f, w_crease=1.5*f, rimcol='#93A8DA'), c, B
ARMOUR = ('h_', 'co', 'gor', 'set', 'pd', 'sp1', 'sp2', 'br', 'toe', 'gr', 'm_near', 'm_far', 'clasp', 'belt', 'moon', 'au', 'comet', 'small', 'dust')
def on(im, bg=(207, 231, 234)): b = Image.new('RGBA', im.size, tuple(bg)+(255,)); b.alpha_composite(im); return b.convert('RGB')
FACES3 = (('AT REST', dict(headw=(-44, 7, 3)), dict(lid=.18)),
    ('STRIKING', dict(headw=(-46, 13, 5), neck=(0, 16, 0)), dict(lid=.0, wide=.25, brow=.8, mouth='set')),
    ('HIT', dict(headw=(-34, -6, -14), neck=(0, -6, 0), chest=(-3, 2, 6)), dict(lid=.62, brow=.7, mouth='parted')))
def face_shot(i, W, H, k, dx=0., dy=0., ss=3, lw=None):
    """One expression in a picture W x H; dx, dy in units: what the middle looks at, measured from the head."""
    _, p, f = FACES3[i]; P = dict(POSES['idle'], **p); B = skeleton(**P); h = B['head'][:3, 3]; bx = (h[0]+dx-W/2/k, h[1]+dy-H/2/k, h[0]+dx+W/2/k+.01, h[1]+dy+H/2/k+.01); return shot('idle', k, bx, ss=ss, lw=lw or .95, drop=('moon', 'au', 'comet', 'small', 'dust'), pose=dict(p, face=f))[0].crop((0, 0, W, H))
BOX = (-8.6, -.2, 8.6, 19.0)
POSES['foe'] = dict(root=(0, 1.6, 0), yaw=62, tilt=20, pel=(0, -8, 0), waist=(0, 12, 0), chest=(0, 14, 0), neck=(0, 10, 0), headw=(60, 20, 0), handL=((1.9, 10.6, 3.4), (0, .2, 1), (0, -1, 0)), handR=((-1.9, 11.6, 3.0), (0, .4, 1), (0, -1, 0)), footL=((.7, 1.2, 1.9), (0, -.4, 1)), footR=((-.6, .9, .4), (0, -.6, 1)))

# ==================== pictures out of the figure ====================
INKC, PAPER, FLOOR, SPACE = (26, 15, 36), (207, 231, 234), (181, 211, 216), (18, 22, 52)
def trim(im): b = im.split()[3].point(lambda v: 255 if v > 8 else 0).getbbox(); return im.crop(b), b
def halo(im, r=3.0, c=(158, 184, 232)):
    """Thin pale line outside the ink, for dark grounds (style guide, space behind the fight). Hard edge."""
    p = int(r*3)+2; q = Image.new('RGBA', (im.width+2*p, im.height+2*p), c+(0,)); q.paste(im, (p, p)); a = np.asarray(q.split()[3]).astype(float)/255; d = R.edt(a < .5)-a*(a < .5); m = Image.fromarray((np.clip(r+.5-d, 0, 1)*255).astype(np.uint8)); b = Image.new('RGBA', q.size, c+(0,)); b.putalpha(m); b.alpha_composite(q); return b, p
def black(im, c=INKC): b = Image.new('RGBA', im.size, c+(0,)); b.putalpha(im.split()[3]); return b
def grey(im): g = im.convert('LA').convert('RGBA'); g.putalpha(im.split()[3]); return g
def small64(im): t = trim(im)[0]; return t.resize((round(t.width*64/t.height), 64), Image.LANCZOS)
def figure_files():
    k = 40*UG; im, c, B = shot('idle', k, BOX, ss=3, lw=1.0); im.save(OUT+'/qualm_figure.png'); h, p = halo(im, 2.6); h = h.crop((p, p, p+im.width, p+im.height)); b = Image.new('RGBA', im.size, SPACE+(255,)); b.alpha_composite(h); b.convert('RGB').save(OUT+'/qualm_figure_dark.png'); h.save(WORK+'/figure_halo.png')
    t, bb = trim(shot('idle', k, BOX, ss=1, lw=1.0, drop=('moon', 'au', 'comet', 'small', 'dust'))[0]); hd = c.xy(at(B, 'head', (0, 1.08, 0)))[0]; print(f'figure {im.size}, she with tail {t.size} px = {t.width/40:.1f} x {t.height/40:.1f} u; head centre {B["head"][0, 3]*UG:.1f} u from the middle, crown {(im.height+BOX[1]*k-hd[1])/40:.1f} u'); return im
from PIL import ImageDraw, ImageFont
class Page:
    """A page in final pixels, drawn twice as large."""
    def __init__(s, w, h, bg=PAPER, q=2): s.q = q; s.im = Image.new('RGBA', (w*q, h*q), bg+(255,)); s.d = ImageDraw.Draw(s.im)
    def font(s, f, sz): return ImageFont.truetype(os.path.join(ROOT, 'game/assets/fonts', dict(D='SundertowDisplay.ttf', I='Inter-SemiBold.otf')[f]), round(sz*s.q))
    def text(s, t, x, y, sz=20, c=INKC, f='I', a='l'): s.d.text((x*s.q, y*s.q), t, font=s.font(f, sz), fill=c, anchor=a+'s')
    def title(s, t, x, y, sz=29): s.text(t, x, y, sz, f='D')
    def poly(s, P, c): s.d.polygon([(x*s.q, y*s.q) for x, y in P], fill=c)
    def line(s, P, c, w): s.d.line([(x*s.q, y*s.q) for x, y in P], fill=c, width=round(w*s.q), joint='curve')
    def rect(s, x, y, w, h, c=None, o=None, ow=0): s.d.rectangle([x*s.q, y*s.q, (x+w)*s.q-1, (y+h)*s.q-1], fill=c, outline=o, width=round(ow*s.q))
    def oval(s, x, y, rx, ry, c): s.d.ellipse([(x-rx)*s.q, (y-ry)*s.q, (x+rx)*s.q, (y+ry)*s.q], fill=c)
    def put(s, im, x, y): s.im.alpha_composite(im, (round(x*s.q), round(y*s.q)))     # im already in page pixels times q
    def done(s): return s.im.convert('RGB').resize((s.im.width//s.q, s.im.height//s.q), Image.LANCZOS)
def panel(pg, x, y, w, h, bg, draw):
    """A framed picture. draw(sub page) paints it."""
    sp = Page(w, h, bg, pg.q); draw(sp); pg.put(sp.im, x, y); pg.rect(x-2, y-2, w+4, h+4, None, INKC, 5)
_fresh = 'fresh' in sys.argv
def part_pic(n, f):
    p = f'{WORK}/p_{n}.png'
    if (_fresh and f) or not os.path.exists(p): f().save(p)
    return Image.open(p).convert('RGBA')
def hexrgb(h): return tuple(R.hexc(h))
def sickle_stroke(pg, cx, cy, r, cut=.38, r2=.90, a=0, core=INKC, w=.045):
    """The stroke of the moon: near-black core, hard cold edge, one thin white line. Points to the opponent. The filled part is the part that hurts."""
    def cres(R1, R2, off): t = np.linspace(-math.pi, math.pi, 361); o = np.stack([np.cos(t)*R1, np.sin(t)*R1], 1); ok = np.hypot(o[:, 0]+off, o[:, 1]) > R2; o = o[ok]; e = np.arctan2(o[[0, -1], 1], o[[0, -1], 0]+off); u = np.linspace(e[1], e[0], 160); i = np.stack([np.cos(u)*R2-off, np.sin(u)*R2], 1); P = np.concatenate([o, i]); c, s = math.cos(a), math.sin(a); return P @ np.array([[c, s], [-s, c]])+V(cx, cy)
    pg.poly(cres(r, r*r2, r*cut), hexrgb(STEEL)); pg.poly(cres(r*(1-w), r*(r2+w*.5), r*(cut-w*.2)), core); q = cres(r*.90, r*.885, r*.075); pg.poly(q, (255, 255, 255))
def needle(pg, x0, x1, y, hh, core=INKC):
    """The stroke of the comet: blunt head at x0, point at x1."""
    def sh(k): t = np.linspace(math.pi/2, 3*math.pi/2, 40); s = 1 if x1 > x0 else -1; r = hh*k; cx = x0+s*hh; head = [(cx+s*math.cos(a)*r*1.0, y-math.sin(a)*r) for a in t]; return head+[(cx+s*(abs(x1-cx)*.45), y+r*.62), (x1-s*(1-k)*hh*4, y), (cx+s*(abs(x1-cx)*.45), y-r*.62)]
    pg.poly(sh(1), hexrgb(STEEL)); pg.poly(sh(.84), core); pg.line([(x0+(x1-x0)*.10, y-hh*.42), (x0+(x1-x0)*.62, y-hh*.20)], (255, 255, 255), 2)
def ring(pg, x, y, r, col, dash=None, w=4):
    if dash: 
        for k in range(dash): t = np.linspace(k/dash, (k+.58)/dash, 9)*2*math.pi; pg.line([(x+r*math.cos(a), y+r*math.sin(a)) for a in t], col, w)
    else: t = np.linspace(0, 2*math.pi, 120); pg.line([(x+r*math.cos(a), y+r*math.sin(a)) for a in t], col, w)
def image_of(fig, col=(255, 90, 78), q=2):
    """The late light: a flat see-through outline of her, in the colour of the player."""
    a = np.asarray(fig.split()[3]).astype(float)/255; on = a > .5; d = R.edt(on); al = np.where(on, np.where(d < 2.2*q, 1.0, .20), 0); im = np.zeros((*a.shape, 4), np.uint8); im[..., :3] = col; im[..., 3] = (al*255).astype(np.uint8); return Image.fromarray(im, 'RGBA')
NOOBJ = ('moon', 'au', 'comet', 'small')
def faces():
    pg = Page(900, 400, FLOOR)
    for i, (n, *_ ) in enumerate(FACES3):
        def dr(sp, i=i): sp.poly([(0, 344), (0, 250), (284, 90), (284, 344)], (74, 86, 134)); sp.put(part_pic(f'face{i}', lambda: face_shot(i, 568, 688, 246, .16, -.14, ss=2, lw=1.7)), 0, 0)
        panel(pg, 8+300*i, 8, 284, 344, (98, 112, 160), dr); pg.text(n, 150+300*i, 385, 22, f='D', a='m')
    pg.done().save(OUT+'/qualm_faces.png')
def sheet():
    q = 2; W, H = 1800, 1125; pg = Page(W, H); pg.rect(0, 1010, W, H-1010, FLOOR); k = 53; hero = part_pic('hero', lambda: shot('idle', k*q, BOX, ss=2, lw=2.0)[0]); hx, hy = 12, 60
    pg.oval(535, 1046, 250, 15, (143, 178, 187)); pg.put(hero, hx, hy)
    pg.text('QUALM', 62, 112, 84, f='D'); pg.text('Light of a dead star. Villain, floating psychic.', 65, 146, 21.5); pg.text('Concept drawing, not a game model.', 65, 173, 21.5)
    pg.text('No shard chose her. She tore one out of somebody else.', 65, 1077, 21); pg.text('The empty setting is on her breast, the light burns in her moon.', 65, 1104, 21)
    X = 905; A = lambda im, w: im.resize((round(w*q), round(im.height*w*q/im.width)), Image.LANCZOS)
    # in black, 64 px
    pg.title('IN BLACK', X, 70); t = trim(hero)[0]; pg.put(black(A(t, 200)), X-4, 92)
    for i, z in enumerate((small64(hero), grey(small64(hero)))): pg.put(z.resize((z.width*q, z.height*q), Image.NEAREST) if 0 else A(t if i == 0 else grey(t), z.width), X+8+92*i, 326)
    pg.text('64 px', X+92, 415, 19, a='m')
    # face
    def fa(sp): sp.poly([(0, 330), (0, 236), (290, 70), (290, 330)], (74, 86, 134)); sp.put(part_pic('face', lambda: face_shot(0, 580, 660, 262, .13, -.13, ss=2, lw=1.8)), 0, 0)
    pg.title('FACE', X+207, 70); panel(pg, X+207, 86, 290, 330, (98, 112, 160), fa)
    # three objects
    def ob(sp):
        for n, x, y, z in (('moon', 6, -8, 27), ('comet', 0, 132, 25), ('small', 38, 226, 27)): im = part_pic('o_'+n, lambda: object_pic(n, 27*q*1.0)); im = trim(im)[0]; sp.put(im, 74-im.width/2/q, {'moon': 76, 'comet': 186, 'small': 278}[n]-im.height/2/q)
        for y, h, l in ((50, 'THE MOON', ('Every heavy blow.', 'Grows in GO BIG.')), (166, 'THE COMET', ('Every quick blow,', 'and it falls.')), (256, 'SMALL SHARD', ('Never hits. Carries', 'the late light.'))):
            sp.text(h, 150, y, 21, f='D')
            for j, m in enumerate(l): sp.text(m, 150, y+25+23*j, 18.5)
    pg.title('ONE OBJECT, ONE JOB', X+514, 70, 26); panel(pg, X+514, 86, 346, 330, (222, 238, 241), ob)
    # go big
    y2, h2 = 470, 238; kb = 14.0; bx = (-19.6, .2, -19.6+420/kb+.02, .2+h2/kb+.02)
    def gb(sp): sp.poly([(0, h2), (0, 150), (420, 20), (420, h2)], (160, 178, 208)); P = lambda x, y: ((x-bx[0])*kb, h2-(y-bx[1])*kb); cx, cy = P(-13.1, 8.7); sickle_stroke(sp, cx, cy, 8.15*kb, .30, .80); sp.put(part_pic('big', lambda: shot('big', kb*q, bx, ss=3, lw=.98)[0]), 0, 0)
    pg.title('GO BIG: THE MOON', X, 454); panel(pg, X, y2, 420, h2, (184, 200, 224), gb)
    kd = 14.6; bd = (-15.0, 3.0, -15.0+422/kd+.02, 3.0+h2/kd+.02)
    def dv(sp):
        P = lambda x, y: ((x-bd[0])*kd, h2-(y-bd[1])*kd)
        for x0, y0, x1, y1, w in ((-8.0, 4.0, 13, 13.6, 3), (-6.0, 8.6, 9, 15.6, 5), (-2.0, 3.6, 14, 10.9, 4), (-12, 10.0, 3, 17.0, 3)): sp.line([P(x0, y0), P(x1, y1)], (58, 68, 118), w)
        h, p = halo(part_pic('dive', lambda: shot('dive', kd*q, bd, ss=3, lw=1.0)[0]), 2.4); sp.put(h.crop((p, p, h.width-p, h.height-p)), 0, 0)
    pg.title('SHE POINTS. IT HITS.', X+438, 454); panel(pg, X+438, y2, 422, h2, (30, 36, 78), dv)
    # late light: game units, she stands at 0 and looks to the left, her light stands at -38 and looks back at her
    y3, h3 = 762, 214; g = 8.5; x0 = -43.6; gy = h3-26; P = lambda x, y: ((x-x0)*g, gy-y*g); kl = g*UG; bl = (-14.0, -.0, 10.5, 19.0); pose = part_pic('point', lambda: shot('point', kl*q, bl, ss=4, lw=.80, drop=NOOBJ)[0]); foe = part_pic('foe', foe_pic); CORAL = (255, 90, 78)
    def base(sp): sp.rect(0, gy, 430, 40, FLOOR); sp.line([(0, gy), (430, gy)], (240, 249, 250), 3)
    def her(sp, im, x, flip=False): w = im.width/q; ox = -bl[0]*kl; im = im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im; u, v = P(x, 0); sp.put(im, u-(w-ox if flip else ox), v-19.0*kl)
    lamp = trim(part_pic('o_small', None))[0]; lamp = lamp.resize((round(lamp.width*.33), round(lamp.height*.33)), Image.LANCZOS)
    def light(sp, on): im = image_of(pose); her(sp, im, -38, True); u, v = P(-38, 11.6); sp.put(lamp, u-lamp.width/2/q+1, v-lamp.height/2/q)
    def l1(sp):
        base(sp); light(sp, False); u, v = P(-25, 10); ring(sp, u, v, 8*g, CORAL, 15, 4); f = foe; u, v = P(-17.5, 0); a, b = P(-20.4, 10.2), P(-3.6, 10.2); needle(sp, a[0], b[0], a[1], 3.4*g); sp.put(f, u-f.width/2/q, v-f.height/q-2*g); her(sp, pose, 0); c = A(trim(part_pic('o_comet', None))[0], 40); a = P(-21.6, 10.4); sp.put(c, a[0], a[1]-c.height/2/q)
    def l2(sp):
        base(sp); u, v = P(-25, 10); sp.oval(u, v, 8*g+2, 8*g+2, hexrgb(STEEL)); sp.oval(u, v, 8*g-3, 8*g-3, INKC); t = np.linspace(-2.5, -.9, 30); sp.line([(u+math.cos(a)*7.0*g, v+math.sin(a)*7.0*g) for a in t], (255, 255, 255), 2.5); light(sp, True); f = foe.rotate(-38, expand=True, resample=Image.BICUBIC); sp.put(f, u-f.width/2/q+4, v-f.height/2/q)
        for x, y, r in ((-6, 13, 1.6), (-2.5, 8.4, 2.2), (-1, 16, 1.4), (1.5, 11.4, 1.6), (-4.4, 5, 1.4), (3, 6.2, 1.8)): a = P(x, y); sp.poly([(a[0]-r*2.4, a[1]+r*.6), (a[0], a[1]-r), (a[0]+r*2.4, a[1]-r*.6), (a[0], a[1]+r)], hexrgb(SLATE))
    pg.title('LATE LIGHT', X, 746); pg.text('Dashed: not yet. Filled: it hurts exactly here.', X+860, 745, 19.5, a='r'); panel(pg, X, y3, 420, h3, (222, 238, 241), l1); panel(pg, X+438, y3, 422, h3, (222, 238, 241), l2)
    pg.text('1. She strikes. Her light waits behind you.', X+10, y3+h3-7, 17.5); pg.text('2. She is gone. Her light strikes again.', X+448, y3+h3-7, 17.5)
    cols = (('#22254F', 'Root'), ('#4C5C96', 'Slate'), ('#A3B7DE', 'Steel'), ('#DCE8F8', 'Ice'), ('#FFFFFF', 'Light'), ('#171930', 'Suit'), ('#414D78', 'Glass'), ('#BCC8DA', 'Skin'), ('#5F6F98', 'Skin dark'), ('#DDE1EA', 'Crust'))
    for i, (c, n) in enumerate(cols): x = X+i*87.0; pg.rect(x, 1024, 74, 46, hexrgb(c), INKC, 5); pg.text(n, x+37, 1096, 17.5, a='m')
    pg.done().save(OUT+'/qualm.png')
def object_pic(n, k):
    f = dict(moon=moon_parts, comet=comet_parts, small=small_parts)[n]; s, t = dict((a, (REST3[a][1], REST3[a][2])) for a in REST3)[n]; B = {n: mat4(ypr(*t), (0, 0, 0), s), 'world': np.eye(4)}; c = cam(k, (-4, -3.4, 5, 3.4), eye=(0, 0, 52), look=(0, 0, 0)); return R.render(f(n, n)+(aura_parts(n) if n == 'moon' else []), B, c, MATS, INK=INK, ss=3, w_out=5.4, w_in=2.6, w_crease=1.4, rimcol='#93A8DA')
def foe_pic():
    P = POSES['foe']; B = skeleton(**P); ps = body_parts(B)+head_parts()+sum((boot(k)+hand_parts(k, 'open', 'ha'+k) for k in 'LR'), []); im = trim(R.render(ps, B, cam(8.5*UG*2*.86, (-9, -2, 9, 18)), MATS, INK=INK, ss=3, w_out=4, w_in=0, w_crease=0))[0]; a = np.asarray(im.split()[3]).astype(float)/255; d = R.edt(a > .5); o = np.zeros((*a.shape, 4), np.uint8); o[..., :3] = np.where((d > 4.2)[..., None], (150, 144, 172), INKC); o[..., 3] = (a*255).astype(np.uint8); return Image.fromarray(o, 'RGBA')
if __name__ == '__main__':
    a = sys.argv[1:]
    a = [x for x in a if x != 'fresh']
    if a and a[0] == 'f': on(face_shot(int(a[2]), 300, 360, 128, .15, -.1), (90, 104, 150)).save(a[1])
    if not a or a[0] == 'figure': figure_files()
    if not a or a[0] == 'faces': faces()
    if not a or a[0] == 'sheet': sheet()
    if a and a[0] == 'bare': on(shot(a[2], 47, tuple(map(float, a[3:7])) if len(a) > 6 else BOX, drop=ARMOUR)[0]).save(a[1])      # is there a real person under it?
    if a and a[0] == 'work': bx = tuple(map(float, a[4:8])) if len(a) > 7 else BOX; on(shot(a[2], float(a[3]) if len(a) > 3 else 47, bx, drop=a[8:])[0]).save(a[1])

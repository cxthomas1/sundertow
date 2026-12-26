"""SKIP, a new head for the approved body: soft face, blonde wolf cut that lies close to the skull. Built in three dimensions with the modeller of qualm_b_render.py
(net() for skull and scalp, locks as strips along curves, eyes, brows and mouth as marks on the skin), then written into the ink-and-tone canvas of skip.py, so that pen, light and colours are the same as on the body.
python3 art/concepts/v3/skip_head_c.py                 -> out/concepts/v3/skip_head_c.png
python3 art/concepts/v3/skip_head_c.py test front ...  -> pieces to look at (folder in TMP)
For skip.py:  import skip_head_c as H3;  MATS.update(H3.MATS)  before the first canvas;  h = H3.Head(mood='calm');  h.back(c, T)  where hair_back() stands,  h.front(c, T)  where head_all() stands.
T = H3.place(HEAD joint) puts the head on the neck. Head units: chin y -1, skull top y +1, +z = where she looks, +x = her left. Locks come out of locks(): name -> middle line with widths, one bone chain each."""
import math, os, sys, types
import numpy as np
from scipy import ndimage as ndi
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import qualm_b_render as R
from qualm_b_render import ell, cap, smin, smax, nrm, V, pen, fill, ypr
TMP = '/tmp/claude-0/s/105515422491/scratchpad/skip_head_c'

# ------------------------------------------------------------------ colours: highlight, lit, shade, deep, back light
MATS = {
 'hskin': ['#fff1e6', '#fbdcc8', '#e6ab9f', '#bf7f83', '#f3d6de'],
 'hblush': ['#fbdcc8', '#f9cfbd', '#e2a299', '#b9777d', '#f3d6de'],
 'hfreck': ['#e2a68c']*5,
 'hbrow': ['#c7a578', '#c3a077', '#a5805f', '#8a6654', '#c7a578'],
 'hlid': ['#eebfae', '#eebfae', '#cf928b', '#a96c74', '#eebfae'],
 'hlash': ['#3a2030']*5,
 'hwhite': ['#ffffff', '#fffaf5', '#dccfd6', '#b9a5b4', '#fffaf5'],
 'hiris': ['#cfe2c8', '#93b3a0', '#5f8a7e', '#3f6460', '#93b3a0'],
 'hpupil': ['#1f2a34']*5,
 'hlipu': ['#d99a90', '#cf8c86', '#b27074', '#8f5563', '#cf8c86'],
 'hlipl': ['#f0b9ab', '#e2a298', '#c4817f', '#9c5f68', '#e2a298'],
 'hmouth': ['#8a4552', '#7a3947', '#7a3947', '#5b2838', '#7a3947'],
 'hteeth': ['#ffffff', '#fffaf3', '#e3d6dc', '#c3b2c0', '#fffaf3'],
 'hhair': ['#fffbec', '#f7e9c8', '#dcc09c', '#b1927f', '#f6efdc'],
 'hsl': ['#a8605f']*5,            # line on skin, light
 'hsd': ['#6b3340']*5,            # line on skin, dark
 'hhl': ['#8f6a55']*5,            # contour of a lock over other hair
 'hhd': ['#5b3d40']*5,            # contour of a lock over skin and cloth
 'hhs': ['#c5a27f']*5,            # single strand
}
KIND = {k: ('hair' if k in ('hhair', 'hhs', 'hhl', 'hhd') else 'skin') for k in MATS}
TH = dict(hhair=(.34, -.30), hskin=(.16, -.62), hblush=(.16, -.62))

# ------------------------------------------------------------------ the skull and the face
def head_f(p):
    a = np.stack([np.sqrt(p[:, 0]**2+.0009), p[:, 1], p[:, 2]], 1)
    d = ell(p, (0, .22, -.13), (.735, .78, .87)); d = smin(d, ell(p, (0, .12, .10), (.665, .68, .675)), .25)           # skull, forehead
    t = np.clip((-.12-p[:, 1])/.88, 0, 1); k = 1-.46*t**1.55; q = np.stack([p[:, 0]/k, p[:, 1], p[:, 2]-.34*t**1.3], 1); d = smin(d, ell(q, (0, -.27, .14), (.625, .715, .585)), .16)   # face: one soft oval, narrow at the chin
    d = smin(d, ell(a, (.29, -.32, .37), (.27, .25, .29)), .20)                                                        # soft cheek
    d = smin(d, cap(a, (.40, -.38, -.14), (.27, -.68, .08), .13, .12), .24)                                            # corner of the jaw, only a hint
    d = smin(d, ell(p, (0, -.60, .54), (.23, .26, .235)), .16); d = smin(d, ell(p, (0, -.850, .520), (.17, .145, .15)), .24)   # mouth, small round chin
    d = smax(d, -ell(a, (.33, -.10, .98), (.26, .16, .27), ypr(20, 0, 0)), .16)                                        # soft hollow for the eye
    d = smin(d, ell(a, (.31, -.135, .455), (.24, .175, .215), ypr(16, 0, 0)), .06)                                     # the ball under the lids
    n = cap(p, (0, -.05, .690), (0, -.375, .800), .030, .046); n = smin(n, ell(p, (0, -.400, .815), (.058, .050, .062)), .04); n = smin(n, ell(a, (.058, -.425, .755), (.036, .032, .050)), .035); d = smin(d, n, .075)
    d = smin(d, ell(a, (.050, -.588, .715), (.10, .032, .056), ypr(22, 0, -7)), .04); d = smin(d, ell(p, (0, -.660, .705), (.105, .042, .056)), .05)   # lips
    return d
def grad(f, p, e=.01): E = np.eye(3)*e; return nrm(np.stack([f(p+E[k])-f(p-E[k]) for k in range(3)], 1))
def hug(P, h):
    """Move points so that they lie h above the skull."""
    P = np.atleast_2d(np.asarray(P, float)).copy(); h = np.broadcast_to(h, (len(P),))
    for _ in range(6): P -= (head_f(P)-h)[:, None]*grad(head_f, P)*.9
    return P
def skin_normal(v, vn):
    """Light on the skin follows a calm egg, not every bump: one clean edge of shade, as drawn by hand."""
    e = nrm((v-V(0, .05, -.10))/np.array([.66, 1.35, .80])**2); return nrm(e*.92+vn*.08)

front = lambda S: S.l[:, 2] > .20
# eye, drawn for her left side and mirrored: inner corner, over the lid, outer corner, below
EYE = [(.160, -.180, 1), (.205, -.112), (.300, -.068), (.408, -.076), (.497, -.138, 1), (.455, -.202), (.355, -.230), (.245, -.223)]
def face_paint(mood='calm', look=(0., 0.)):
    fr = front; o = []; q = lambda f: o.append(f)
    # rose on cheeks and nose
    q(fill([(.27, -.335), (.38, -.310), (.50, -.315), (.575, -.35), (.52, -.395), (.40, -.415), (.30, -.390)], 'hblush', mir=True, smooth=8, where=fr))
    lid = dict(calm=0., attack=.02, hit=1.)[mood]
    if mood != 'hit':
        E = [(x, y-lid*(y > -.1)) + tuple(r) for x, y, *r in EYE]; up = [e[:2] for e in E[:5]]
        q(fill(E, 'hwhite', mir=True, smooth=8, where=fr))
        def iris(S):
            w = S.m == NAMES.index('hwhite')
            for sg in (1, -1):
                c = V(sg*.330+look[0], -.140+look[1]); x, y = S.l[:, 0]-c[0], S.l[:, 1]-c[1]; d = np.hypot(x/.098, y/.108); m = w & fr(S) & (S.l[:, 0]*sg > 0)
                S.set(m & (d < 1.10), 'hlash'); S.set(m & (d < .96), 'hiris'); i = m & (d < .96); S.dark(i, 0); S.dark(i & (y > .022-.5*x*x/.1), 1); S.dark(i & (((x-.012)/.075)**2+((y+.070)/.034)**2 < 1), 3); S.set(m & (np.hypot(x/.043, y/.048) < 1), 'hpupil')
                S.set(m & (((x+.040)/.030)**2+((y-.042)/.030)**2 < 1), 'hteeth'); k = m & (((x+.040)/.030)**2+((y-.042)/.030)**2 < 1); S.dark(k, 3)
        q(iris)
        q(fill([(.160, -.178, 1), up[1], up[2], up[3], (.497, -.138, 1), (.41, -.106), (.30, -.096), (.210, -.138)], dark=1, mir=True, smooth=8, where=lambda S: fr(S) & (S.m == NAMES.index('hwhite'))))
        q(pen([(.150, -.193), (.203, -.115), (.300, -.064), (.410, -.070), (.507, -.134), (.545, -.146)], [.004, .022, .034, .040, .034, .003], mat='hlash', mir=True, where=fr))
        q(pen([(.300, -.244), (.375, -.243), (.455, -.213), (.495, -.158)], [.002, .009, .012, .006], mat='hsl', mir=True, where=fr))
        q(pen([(.210, -.040), (.300, .000), (.410, -.002), (.505, -.055)], [.002, .012, .012, .002], mat='hsl', mir=True, where=fr))
    else:
        q(pen([(.165, -.120), (.250, -.155), (.350, -.165), (.450, -.140), (.545, -.090)], [.006, .030, .042, .040, .004], mat='hlash', mir=True, where=fr))
        q(pen([(.200, -.060), (.290, -.085), (.390, -.080)], [.002, .012, .002], mat='hsl', mir=True, where=fr))
    b = dict(calm=0, attack=-.045, hit=-.03)[mood]
    q(fill([(.120, .085+b*1.5, 1), (.130, .135+b*1.5), (.300, .175+b*.6), (.440, .172), (.585, .105, 1), (.440, .130), (.300, .126+b*.6), (.200, .108+b)], 'hbrow', mir=True, smooth=8, where=fr))
    # nose: the shadow of the tip, two breaths of a nostril
    q(fill([(-.052, -.448, 1), (0, -.432), (.060, -.436), (.098, -.415, 1), (.075, -.462), (.020, -.482)], dark=1, smooth=8, where=fr))
    q(pen([(.030, -.452), (.055, -.460), (.080, -.446)], [.003, .015, .003], mat='hsd', mir=True, where=fr))
    if mood == 'calm':
        q(fill([(-.165, -.622, 1), (-.055, -.578), (0, -.590), (.055, -.578), (.170, -.614, 1), (.07, -.628), (0, -.634), (-.07, -.628)], 'hlipu', smooth=8, where=fr))
        q(fill([(-.150, -.632, 1), (0, -.638), (.155, -.626, 1), (.085, -.694), (0, -.710), (-.085, -.698)], 'hlipl', smooth=8, where=fr))
        q(fill([(-.055, -.664), (0, -.656), (.02, -.668), (-.02, -.680)], dark=3, smooth=6, where=lambda S: fr(S) & (S.m == NAMES.index('hlipl'))))
        q(pen([(-.188, -.622), (-.150, -.630), (-.06, -.628), (0, -.638), (.06, -.628), (.155, -.620), (.200, -.600)], [.003, .012, .011, .016, .011, .013, .003], mat='hsd', where=fr))
        q(pen([(-.06, -.745), (0, -.752), (.05, -.745)], [.002, .013, .002], mat='hsl', where=fr))
    else:
        hit = mood == 'hit'; w, t, b_ = (.105, -.575, -.735) if hit else (.170, -.568, -.735)
        q(fill([(-w-.022, -.612, 1), (-w*.4, t+.022), (0, t+.012), (w*.4, t+.022), (w+.022, -.606, 1), (w*.72, b_-.012), (0, b_-.036), (-w*.72, b_-.012)], 'hlipl', smooth=8, where=fr))
        M = [(-w, -.612, 1), (-w*.4, t), (w*.4, t), (w, -.606, 1), (w*.62, b_+.018), (0, b_), (-w*.62, b_+.018)]
        q(fill(M, 'hmouth', smooth=8, where=fr)); inm = lambda S: fr(S) & (S.m == NAMES.index('hmouth'))
        if not hit: q(fill([(-w, -.50, 1), (w, -.50, 1), (w, -.612, 1), (0, -.640), (-w, -.618, 1)], 'hteeth', smooth=6, where=inm))
        q(fill([(-w*.6, b_-.05), (0, b_+.055), (w*.6, b_-.05)], 'hlipu', smooth=8, where=inm))
        q(pen([(-w-.022, -.616), (-w*.4, t+.004), (0, t-.004), (w*.4, t+.004), (w+.022, -.608)], [.006, .014, .012, .014, .006], mat='hsd', where=fr))
    for x, y, r in ((-.275, -.335, .0085), (-.375, -.352, .0075), (.300, -.338, .008), (-.075, -.330, .007)): q(lambda S, x=x, y=y, r=r: S.set(fr(S) & (np.hypot(S.l[:, 0]-x, S.l[:, 1]-y) < r*1.25), 'hfreck'))
    return o

NAMES = ['none']+list(MATS); HAIR = ('hhair', 'hhl', 'hhs', 'hhd')
# ------------------------------------------------------------------ hair
def scalp_f(p):
    """The calm mass on the skull, open in front of the face."""
    x, y, z = np.abs(p[:, 0]), p[:, 1], p[:, 2]; h = .035+.055*np.clip(y+.2, 0, 1); d = head_f(p)-h
    line = np.where(z > -.05, y-(.66-1.5*np.clip(x-.40, 0, 1)*1.6-.05*(x < 0)), 1); return smax(d, -line*.6, .04)
def tuft(name, P, tips, th=.24, n=44, face=None, layer='front', own=.35, pt=3.6, wave=(0, 1, 0)):
    """One lock that opens into several ends. P: (x, y, z, half width) down the middle. tips: (a, b, length, drift, lift): share of the width at the root (-1..1), where it ends (0..1 of the length), how far it wanders sideways and outwards."""
    C, w = R.curve(P, n); w = w[:, 0]; T = nrm(np.gradient(C, axis=0)); ax = np.stack([0*C[:, 0], np.clip(C[:, 1], -.5, .45), np.full(n, -.12)], 1)
    F = nrm(C-ax) if face is None else (lambda F: np.tile(F, (n, 1)) if F.ndim == 1 else R._sp(np.linspace(0, 1, len(F)), F, np.linspace(0, 1, n)))(np.asarray(face, float))
    B = nrm(np.cross(T, F)); N = nrm(np.cross(B, T)); N *= np.sign((N*F).sum(1))[:, None]; s = R.Part(name); vn = []; t0 = np.linspace(0, 1, n); I = lambda A, x: np.stack([np.interp(x, t0, A[:, k]) for k in range(3)], 1)
    for i, tip in enumerate(tips):
        a, b, l, dr, lf = (*tip, 0, 0)[:5]; x = np.linspace(0, l, n); r = x/l; q = np.linspace(-1, 1, 9); W = np.interp(x, t0, w); c, bb, nn = I(C, x), nrm(I(B, x)), nrm(I(N, x))
        tp = (1-r**pt)**.92*(1-.18*r); hw = (b-a)/2*1.10*W*tp; mid = (a+b)/2*W*(1-.18*r)+dr*r**2.2+wave[0]*np.sin(2*np.pi*(wave[1]*x+wave[2]+.13*i))*np.clip(x*2-.4, 0, 1); o = mid[:, None]+hw[:, None]*q[None]; U = np.clip(o/np.maximum(W, 1e-4)[:, None], -1.2, 1.2); bl = np.clip((r-.20)/.6, 0, 1); bl = (bl*bl*(3-2*bl))[:, None]
        z = -th*W[:, None]*U**2*(1-bl*.5)+own*hw[:, None]*(1-q[None]**2)*bl+.006*i*np.minimum(1, r*4)[:, None]+(lf*r**2)[:, None]
        G = c[:, None]+bb[:, None]*o[..., None]+nn[:, None]*z[..., None]; an = np.radians(66)*(np.clip(U, -1, 1)*(1-bl)+q[None]*bl); vn.append((bb[:, None]*np.sin(an)[..., None]+nn[:, None]*np.cos(an)[..., None]).reshape(-1, 3))
        s.grid(G, np.stack([(U+1)/2, np.tile(x[:, None], (1, 9))], -1), np.tile(hw[:, None], (1, 9)))
    s.done('hhair'); s.vn = np.concatenate(vn); s.double = True; s.layer = layer; s.wid = w.max()*2; s.soft = True; return s
def roots(depth=.10, K=4, seed=0):
    """A little darker at the roots: long thin wedges."""
    r = np.random.default_rng(seed); ph = r.uniform(0, 1); am = r.uniform(.5, 1, K+2)
    def f(S):
        u, v = S.uv.T; t = u*K+ph; i = np.clip(t.astype(int), 0, K+1); tri = 1-np.abs((t % 1)*2-1); S.dark(v < depth*(.35+am[i]*tri), 1)
    return f
def shine(v0, v1, K=3, seed=0, w=.10):
    r = np.random.default_rng(seed+5); st = [((k+.5)/K+r.uniform(-.1, .1), r.uniform(-.25, .25), r.uniform(.6, 1), r.uniform(.6, 1)*w) for k in range(K)]
    def f(S):
        u, v = S.uv.T
        for uc, o, l, ww in st: c = (v0+v1)/2+o*(v1-v0); x = (v-c)/((v1-v0)*.5*l); m = np.abs(x) < 1; S.dark(m & (np.abs(u-uc) < ww*(1-np.abs(x)**1.7)), 3)
    return f
def strand(uc, v0, v1, w=.012, sway=0.):
    def f(S):
        u, v = S.uv.T; x = (v-v0)/(v1-v0); m = (x > 0) & (x < 1); d = np.abs(u-uc-sway*x*x)*S.wid; S.set(m & (d < np.maximum(w*np.sqrt(np.clip(4*x*(1-x), 0, 1)), .8*S.px)*.5), 'hhs')
    return f
def deco(p, *f): p.decals = [*p.decals, *f]; return p
def sk(x, y, z, w, h=.07): q = hug([(x, y, z)], h)[0]; return (*q, w)          # a point of a lock on the skull
def blow(P, a, y0=-.35):
    """Wind from her left: the lower a lock hangs, the further it is carried to her right, and a little up."""
    P = np.array(P, float); t = np.clip(y0-P[:, 1], 0, None); P[:, 0] -= a*t**1.35; P[:, 1] += a*.42*t**1.7; return P
def mir_(P): return [(-x, *r) for x, *r in P]
def locks(wind=.22, mood='calm'):
    """near = her right (-x), far = her left (+x). Roots on the crown, parting a little to her left."""
    o = []; add = lambda *a, d=(), **k: o.append(deco(tuft(*a, **k), *d)); W = lambda P, k=1.: blow(P, wind*k)
    # --- wispy fringe: two pieces over the brows, two that open to the sides and end on the cheekbone
    add('fringe_1', [sk(-.02, .95, .10, .06, .05), sk(-.07, .80, .45, .17, .11), sk(-.14, .45, .70, .23, .12), sk(-.21, .18, .74, .22, .10), sk(-.31, -.01, .69, .13, .08)], [(-1, -.42, .84, -.03), (-.42, .20, 1.0, -.03), (.20, .62, .90, .01), (.62, 1, .97, .02)], pt=5, wave=(.012, 1, .2), d=[roots(.15, 3, 1), shine(.38, .56, 2, 1)])
    add('fringe_2', [sk(.08, .95, .10, .06, .05), sk(.12, .80, .45, .16, .11), sk(.17, .45, .70, .21, .12), sk(.17, .18, .74, .20, .10), sk(.10, .02, .74, .11, .08)], [(-1, -.55, .92, -.02), (-.55, .10, .86, .0), (.10, .60, 1.0, .01), (.60, 1, .80, .03)], pt=5, wave=(.012, 1, .6), d=[roots(.15, 3, 2), shine(.38, .56, 2, 2)])
    add('fringe_n', [sk(-.08, .95, .06, .06, .05), sk(-.30, .78, .38, .20, .12), sk(-.47, .42, .52, .26, .13), (-.62, .04, .52, .23), (-.63, -.24, .52, .16), (-.55, -.47, .56, .05)], [(-1, -.30, 1.0, -.02), (-.30, .35, .90, .0), (.35, 1, .78, .0)], pt=4.5, wave=(.015, 1, .1), d=[roots(.13, 3, 3), shine(.30, .46, 2, 3)])
    add('fringe_f', [sk(.14, .95, .06, .06, .05), sk(.32, .78, .38, .19, .12), sk(.48, .42, .52, .24, .13), (.62, .04, .52, .21), (.635, -.22, .52, .14), (.57, -.44, .55, .05)], [(-1, -.35, .78, .0), (-.35, .30, .90, .0), (.30, 1, 1.0, .02)], pt=4.5, wave=(.015, 1, .4), d=[roots(.13, 3, 4), shine(.30, .46, 2, 4)])
    # --- long pieces that frame cheek and jaw
    add('jaw_n', W([sk(-.14, .95, -.02, .06, .05), sk(-.48, .72, .18, .23, .12), sk(-.69, .25, .20, .26, .13), (-.81, -.16, .24, .24), (-.71, -.54, .36, .20), (-.64, -.86, .44, .15), (-.72, -1.14, .45, .09), (-.90, -1.32, .43, .03)], .5), [(-1, -.30, .84, -.02), (-.30, .40, 1.0, .0), (.40, 1, .90, .03)], wave=(.02, 1, .3), d=[roots(.12, 4, 5), shine(.20, .33, 2, 5), strand(.62, .4, .75)])
    add('jaw_f', W([sk(.18, .95, -.02, .06, .05), sk(.50, .72, .18, .23, .12), sk(.69, .25, .20, .25, .13), (.79, -.16, .24, .22), (.71, -.54, .34, .18), (.65, -.84, .42, .13), (.72, -1.10, .43, .08), (.86, -1.24, .42, .03)], .3), [(-1, -.35, .88, -.01), (-.35, .35, 1.0, .0), (.35, 1, .84, .04)], wave=(.02, 1, .6), d=[roots(.12, 4, 6), shine(.20, .33, 2, 6), strand(.40, .4, .75)])
    # --- first layer over the ears, ends flick away from the cheek
    add('side_n', [sk(-.14, .97, -.16, .08, .05), sk(-.54, .74, -.10, .31, .12), sk(-.75, .28, -.12, .36, .13), (-.88, -.10, -.08, .31), (-.86, -.42, -.02, .24), (-.95, -.66, .02, .14), (-1.13, -.80, .03, .03)], [(-1, -.40, .84, -.05), (-.40, .20, 1.0, .0, .02), (.20, .66, .91, .02), (.66, 1, .80, .02)], wave=(.015, 1, .1), d=[roots(.12, 4, 7), shine(.26, .42, 3, 7), strand(.55, .45, .8)])
    add('side_f', [sk(.18, .97, -.16, .08, .05), sk(.56, .74, -.10, .31, .12), sk(.75, .28, -.12, .36, .13), (.87, -.10, -.08, .30), (.85, -.42, -.02, .23), (.93, -.64, .02, .13), (1.10, -.78, .03, .03)], [(-1, -.55, .80, -.02), (-.55, .10, .92, .0), (.10, .60, 1.0, .0, .02), (.60, 1, .86, .05)], wave=(.015, 1, .5), d=[roots(.12, 4, 8), shine(.26, .42, 3, 8), strand(.45, .45, .8)])
    # --- back: upper layer
    add('crown_n', [sk(-.06, .99, -.30, .10, .05), sk(-.36, .82, -.58, .36, .12), sk(-.46, .28, -.80, .46, .13), (-.52, -.24, -.82, .38), (-.54, -.56, -.76, .28), (-.64, -.82, -.74, .15), (-.82, -.98, -.74, .03)], [(-1, -.45, .88, -.05), (-.45, .15, 1.0), (.15, .62, .90, .03), (.62, 1, .82, .05)], wave=(.015, 1, .1), d=[roots(.10, 4, 9), shine(.28, .42, 3, 9)])
    add('crown_f', [sk(.10, .99, -.30, .10, .05), sk(.38, .82, -.58, .36, .12), sk(.46, .28, -.80, .46, .13), (.52, -.24, -.82, .38), (.54, -.56, -.76, .28), (.64, -.80, -.74, .15), (.80, -.96, -.74, .03)], [(-1, -.55, .84, -.05), (-.55, .05, .93), (.05, .60, 1.0, .02), (.60, 1, .86, .05)], wave=(.015, 1, .5), d=[roots(.10, 4, 10), shine(.28, .42, 3, 10)])
    # --- second layer, down to the collar, and the long ends that fall in front of the shoulders
    add('mid_n', W([sk(-.62, .20, -.42, .20, .04), (-.80, -.30, -.34, .26), (-.72, -.76, -.20, .22), (-.76, -1.12, -.08, .15), (-.98, -1.38, .0, .03)], .9), [(-1, -.25, .86, -.03), (-.25, .40, 1.0), (.40, 1, .88, .04)], wave=(.02, 1, .2), d=[strand(.5, .3, .8)])
    add('mid_f', W([sk(.62, .20, -.42, .20, .04), (.79, -.30, -.34, .25), (.72, -.74, -.20, .21), (.76, -1.08, -.08, .14), (.94, -1.30, .0, .03)], .3), [(-1, -.35, .90, -.03), (-.35, .30, 1.0), (.30, 1, .84, .04)], wave=(.02, 1, .6), d=[strand(.5, .3, .8)])
    add('long_n', W([sk(-.60, .05, -.36, .14, .03), (-.68, -.55, -.26, .20), (-.60, -1.05, .02, .20), (-.68, -1.50, .30, .16), (-.86, -1.88, .42, .09), (-1.06, -2.08, .44, .02)], .5), [(-1, -.30, .88, -.03), (-.30, .35, 1.0, .0), (.35, 1, .93, .06)], wave=(.03, 1.2, .1), d=[strand(.4, .3, .8), strand(.65, .45, .85)])
    add('long_f', W([sk(.60, .05, -.36, .14, .03), (.66, -.55, -.26, .18), (.60, -1.05, .02, .17), (.66, -1.46, .28, .13), (.80, -1.78, .38, .07), (.94, -1.94, .40, .02)], .2), [(-1, -.20, .90, -.03), (-.20, .45, 1.0, .0), (.45, 1, .86, .04)], wave=(.03, 1.2, .5), d=[strand(.5, .3, .8)])
    # --- long thin ends in the neck, behind the body
    for i, (x0, z0, x1, x2, x3, x4, y4, w, z4) in enumerate(((-.48, -.62, -.60, -.54, -.62, -.90, -2.24, .26, -.35), (-.16, -.90, -.22, -.18, -.24, -.38, -2.40, .28, -.60), (.18, -.90, .24, .20, .26, .40, -2.34, .28, -.60), (.50, -.62, .60, .54, .62, .88, -2.18, .26, -.35))):
        z = lambda t: z0+(z4-z0)*t; add(f'neck_{i+1}', W([sk(x0, .10, z0, .14, .03), (x1, -.45, z(.1)-.04, w), (x2, -1.00, z(.35), w), (x3, -1.55, z(.7), w*.78), ((x3+x4)/2, -1.92, z(.9), w*.5), (x4, y4, z4, w*.12)], .8), [(-1, -.40, .86, -.05), (-.40, .20, 1.0, .0), (.20, .65, .90, .02), (.65, 1, .95, .05)], layer='back', wave=(.03, 1.2, .3*i), d=[strand(.45, .35, .8)])
    # --- a few single hairs
    one = [(-1, 1, 1, 0)]
    add('hair_1', W([(-.72, -.40, .10, .02), (-.84, -.80, .14, .022), (-1.00, -1.16, .16, .02), (-1.22, -1.36, .16, .006)], 1.2), one, th=.1, pt=2.5)
    add('hair_2', W([(-.62, -.90, .20, .02), (-.80, -1.36, .28, .024), (-1.04, -1.72, .32, .02), (-1.30, -1.88, .32, .006)], 1.0), one, th=.1, pt=2.5)
    add('hair_3', [sk(-.30, .55, .62, .015, .16), (-.44, .10, .70, .020), (-.44, -.26, .66, .017), (-.38, -.50, .66, .005)], one, th=.1, pt=2.5)
    return o

# ------------------------------------------------------------------ the picture: buffers of material and tone in the canvas of skip.py
class Head:
    def __init__(s, mood='calm', yaw=20., pitch=2., wind=.22, look=None, only=None):
        s.mood, s.yaw, s.pitch = mood, yaw, pitch; k = V(-.055*min(1, max(-1, yaw/26)), .0) if look is None else look; s.key = None
        f = R.net('face', head_f, (-1, -1.25, -1.3), (1, 1.2, 1.15), h=.026, mat='hskin'); f.vn = skin_normal(f.v, f.vn); f.decals = face_paint(mood, k); f.layer = 'front'; f.soft = False
        m = R.net('scalp', scalp_f, (-1, -.9, -1.4), (1, 1.4, 1.2), h=.035, mat='hhair'); m.layer = 'front'; m.wid = 1; m.soft = True
        s.parts = [f]+([] if only == 'face' else [m]+locks(wind, mood))
    def shoot(s, W, H, aff, lw):
        """aff = 2 x 3, head plane (x right, y down) -> pixels. lw = pixels per unit of pen width."""
        k = math.sqrt(abs(np.linalg.det(aff[:, :2]))); Rv = ypr(s.yaw, 0, 0); Rv = R.rot((1, 0, 0), s.pitch) @ Rv; D = 13.; vs, ns, ls, at, tr, pi, mt = [], [], [], [], [], [], []; o = 0
        for i, p in enumerate(s.parts):
            vs.append(p.v @ Rv.T); ns.append(p.vn @ Rv.T); ls.append(p.v); at.append(p.a); tr.append(p.t+o); pi.append(np.full(len(p.t), i)); o += len(p.v)
        v, n, l, a, t, pi = map(np.concatenate, (vs, ns, ls, at, tr, pi)); w = 1/(D-v[:, 2]); q = np.stack([v[:, 0]*w*D, -v[:, 1]*w*D], 1) @ aff[:, :2].T+aff[:, 2]
        d, tid, b1, b2 = R.raster(t, np.stack([q[:, 0], q[:, 1], w, w], 1), W, H); ix = np.nonzero(tid >= 0)[0]; T = tid[ix]; Bc = np.stack([1-b1[ix]-b2[ix], b1[ix], b2[ix]], 1)[:, :, None].astype(np.float32); at_ = lambda A: (A.astype(np.float32)[t[T]]*Bc).sum(1)
        X, N, Lc, A = at_(v), nrm(at_(n)).astype(np.float32), at_(l), at_(a); pid = pi[T]; dist = 1/d[ix]; Vd = nrm(V(0, 0, D)-X).astype(np.float32); inner = (N*Vd).sum(1) < 0; P3 = v[t[T]]; gn = nrm(np.cross(P3[:, 1]-P3[:, 0], P3[:, 2]-P3[:, 0])); hairp = np.array([p.mat == 'hhair' for p in s.parts])
        # marks
        mat = np.array([NAMES.index(p.mat) for p in s.parts])[pid]; ft = np.full(len(ix), -1, np.int8)
        for i, p in enumerate(s.parts):
            if not p.decals: continue
            j = np.nonzero(pid == i)[0]
            if not len(j): continue
            S = R.Surf(); S.l = Lc[j]; S.uv = A[j, :2]; S.e = A[j, 2]; S.m = mat[j].copy(); S.ft = np.full(len(j), -1, np.int8); S.px = np.full(len(j), 1/k); S.wid = getattr(p, 'wid', 1)
            def st(m, x, S=S): S.m[m] = NAMES.index(x); S.ft[m] = -1
            def dk(m, tn, S=S): S.ft[m] = tn
            S.set, S.dark = st, dk
            for f in p.decals: f(S)
            mat[j] = S.m; ft[j] = S.ft
        # light: fixed in the picture, from the upper left, as on the body
        rl = aff[:, :2]/k; lt = np.array([*(rl.T @ V(-.52, -.62)), .59]); lt[1] *= -1; lt = nrm(lt); ndl = N @ lt; ndl[inner] = -.1; th = np.array([TH.get(x, (.16, -9))[0] for x in NAMES])[mat]; dth = np.array([TH.get(x, (.16, -9))[1] for x in NAMES])[mat]
        full = lambda x, bg=0, dt=np.float32: (lambda f: (f.__setitem__(ix, x), f.reshape(H, W))[1])(np.full(H*W, bg, dt)); cov = full(1.); smo = lambda m, sg: (ndi.gaussian_filter(full(m.astype(np.float32)), sg)/np.maximum(ndi.gaussian_filter(cov, sg), 1e-3)).reshape(-1)[ix] > .5
        sl_ = np.minimum(np.abs(gn[:, :2]).sum(1)/np.maximum(np.abs(gn[:, 2]), .02), 6)/k
        # hard shadow of one lock on what lies behind it: the shape itself, moved away from the lamp
        Zd = full(dist, 1e6); Pd = full(pid, -1, np.int32); off = rl @ V(.045, .085)*k; off_ = np.hypot(*off); dx, dy = int(round(off[0])), int(round(off[1])); Zs = np.full((H, W), 1e6, np.float32); Zs[max(0, dy):H+min(0, dy), max(0, dx):W+min(0, dx)] = Zd[max(0, -dy):H-max(0, dy), max(0, -dx):W-max(0, dx)]
        Ps = np.full((H, W), -1, np.int32); Ps[max(0, dy):H+min(0, dy), max(0, dx):W+min(0, dx)] = Pd[max(0, -dy):H-max(0, dy), max(0, -dx):W-max(0, dx)]; oth = Ps.reshape(-1)[ix] != pid
        jump = (Zd-Zs).reshape(-1)[ix]; onskin = ~hairp[pid]; sh = np.where(onskin, np.where(oth, jump > .02, jump > .16), jump-1.6*off_*sl_ > .085) & (jump < 3)
        px = lw*.5; lit = smo((ndl > th) & ~sh, px*1.3); deep = smo((ndl < dth) | (sh & (ndl < .10) & hairp[pid]), px*1.3); tone = np.where(lit, 0, np.where(deep, 2, 1)).astype(np.int8)
        hm = mat == NAMES.index('hhair'); f3 = (ft == 3) & hm; tone = np.where((ft >= 0) & ~f3, np.where(ft == 3, 3, np.maximum(tone, ft)), tone); tone[f3 & (tone == 0)] = 3; fx = np.isin(mat, [NAMES.index(x) for x in ('hteeth',)]) & (ft == 3); tone[fx] = 3
        # lines: only where one form stands clear of the next; they begin as nothing and grow
        Sd = full(sl_, 0); EW = np.zeros((H, W), np.float32); MW = np.zeros((H, W), np.int16); hp = np.append(hairp, False); hv = ndi.gaussian_filter((hp[Pd] & (Pd >= 0)).astype(np.float32), 5*lw); l2 = lt[:2]
        for axx in (0, 1):
            A0 = np.s_[:-1, :] if axx == 0 else np.s_[:, :-1]; A1 = np.s_[1:, :] if axx == 0 else np.s_[:, 1:]; ok = (Pd[A0] >= 0) & (Pd[A1] >= 0); dz = Zd[A1]-Zd[A0]; j = np.maximum(0, np.abs(dz)-2.2*np.minimum(Sd[A0], Sd[A1])); far1 = dz > 0; near = np.where(far1, Pd[A0], Pd[A1]); farp = np.where(far1, Pd[A1], Pd[A0])
            dif = ok & ((Pd[A0] != Pd[A1]) | (j > .05)); hn, hf = hp[near], hp[farp]; w = np.where(hn & hf, 1.75*np.clip((j-.035)/.16, 0, 1)**.7, np.where(hn, 2.1*np.clip(.55+j/.2, 0, 1), 2.0*np.clip(j/.12, .3, 1))); w = np.where(dif, w, 0)
            sd = -(-l2[1] if axx == 0 else 0)+(l2[0] if axx == 1 else 0); s1 = np.where(far1, -sd, sd) if axx == 1 else np.where(far1, -(-l2[1]), -l2[1]); w = w*(1-.22*np.clip(-s1 if axx == 1 else s1*0, -1, 1))
            c_ = np.where(hn & hf, 1, np.where(hn, 3, 2))
            for Q, m in ((A0, ~far1), (A1, far1)): ww = np.where(m, w, 0); up = ww > EW[Q]; EW[Q] = np.where(up, ww, EW[Q]); MW[Q] = np.where(up, c_, MW[Q])
        ink = np.zeros((H, W), np.int8)
        for c_ in (1, 2, 3):
            Wd = np.where(MW == c_, EW, 0)
            if not (Wd > .05).any(): continue
            Dd, (iy, jx) = ndi.distance_transform_edt(Wd <= .05, return_indices=True); m = ndi.gaussian_filter((Dd < Wd[iy, jx]*lw*.5+.2).astype(np.float32), .28*lw) > .5; ink[m & (Pd >= 0)] = c_
        mm = full(mat, 0, np.int16); tt = full(tone, 0, np.int8); tt = np.array([1, 2, 3, 0], np.uint8)[tt]; mm[ink == 1] = NAMES.index('hhl'); mm[ink == 2] = NAMES.index('hsd'); mm[ink == 3] = NAMES.index('hhd'); lay = np.array([p.layer == 'back' for p in s.parts]+[False])[Pd]
        return dict(mat=mm, tone=tt, cov=Pd >= 0, back=lay & (Pd >= 0), pid=Pd)
    def buf(s, c, T):
        A = (c.base @ T).m; key = (c.W, c.H, c.lw, A.tobytes())
        if s.key != key: s.key = key; s.b = s.shoot(c.W, c.H, A, c.lw)
        return s.b
    def stamp(s, c, m, b, w, cast):
        ys, xs = np.where(m)
        if not len(ys): return
        p = int(max(w*c.lw*1.6, 14*c.sc))+6; sl = (slice(max(0, ys.min()-p), ys.max()+p), slice(max(0, xs.min()-p), xs.max()+p)); q = m[sl]
        if cast:
            dx, dy = int(cast[0]*c.sc), int(cast[1]*c.sc); k = ndi.shift(q.astype(np.uint8), (dy, dx), order=0) > 0; k &= c.cov[sl] & (c.mat[sl] != 0) & ~q; c.tone[sl][k] = np.maximum(c.tone[sl][k], 2)
        if w:
            D, (iy, ix) = ndi.distance_transform_edt(~q, return_indices=True); th = ndi.gaussian_filter(q.astype(np.float32), 3.2*c.lw); wd = w*c.lw*np.clip((th[iy, ix]-.10)/.30, .25, 1); o = (ndi.gaussian_filter((D < wd).astype(np.float32), .3*c.lw) > .5) & ~q
            o &= c.cov[sl] & ~np.isin(c.mat[sl], [c.names.index(n) for n in HAIR]); c.mat[sl][o] = 0; c.tone[sl][o] = 1
        idx = np.array([0]+[c.names.index(n) for n in NAMES[1:]]); c.mat[sl][q] = idx[b['mat'][sl][q]]; c.tone[sl][q] = b['tone'][sl][q]; c.cov[sl] |= q
        for g in c.glass: g[0][sl] &= ~ndi.binary_dilation(q, iterations=max(1, int(w*c.lw)))
    def back(s, c, T):
        """The long ends behind neck and coat."""
        b = s.buf(c, T); s.stamp(c, b['back'], b, 0, None); soft_outline(c)
    def whole(s, c, T):
        """Head alone, from any side."""
        b = s.buf(c, T); s.stamp(c, b['cov'], b, 0, None); soft_outline(c)
    def front(s, c, T):
        b = s.buf(c, T); s.stamp(c, b['cov'] & ~b['back'], b, 2.6, (3, 9)); soft_outline(c)
def soft_outline(c):
    """The outer line of the figure keeps its weight, but it runs out where a lock of hair runs out."""
    if getattr(c, 'softened', 0): return
    c.softened = 1
    def outline(s, w=6):
        ys, xs = np.where(s.cov)
        if not len(ys): return s.cov
        p = int(w*s.lw*2)+4; sl = (slice(max(0, ys.min()-p), ys.max()+p), slice(max(0, xs.min()-p), xs.max()+p)); m = ndi.binary_closing(s.cov[sl], iterations=max(1, int(s.ss*.7))); hair = np.isin(s.mat[sl], [s.names.index(n) for n in HAIR])
        d, (iy, ix) = ndi.distance_transform_edt(~m, return_indices=True); H, W = m.shape; gy = np.arange(H)[:, None]-iy; gx = np.arange(W)[None, :]-ix; side = (gx*.62+gy*.78)/(d+1e-6)
        th = ndi.gaussian_filter(m.astype(np.float32), 5*s.lw); f = np.where(hair[iy, ix], np.clip((th[iy, ix]-.12)/.28, .28, 1)*.86, 1); f = ndi.gaussian_filter(f, 1.5*s.lw)
        o = ndi.gaussian_filter((d-w*s.lw*f*(.84+.24*side+.10*s.noise[sl])).astype(np.float32), s.ss*.9) <= 0; o |= m; out = np.zeros_like(s.cov); out[sl] = o; return out
    c.outline = types.MethodType(outline, c)

def place(S, roll=-4, size=64., dx=4, dy=0):
    """The head on the neck of the approved figure. size = figure units per head unit (skull to chin = 2)."""
    n = S.J0['neck']; return S.M.at(n[0]+dx, n[1]-1.62*size+dy, roll, size)

# ------------------------------------------------------------------ pictures
def skip_():
    import skip as S; S.MATS.update(MATS); return S
def bust(S, c, h, T, turn=0):
    """Head and shoulders in the real clothes of the sheet."""
    S.collar_back(c); h.back(c, T); S.torso(c); S.strap(c); S.coat_far(c); S.coat_near(c); S.collar(c); S.visor(c); h.front(c, T); S.sleeve_far(c); S.sleeve_near(c); S.pad_near(c); c.rimlight(2.2)
def test(what, ss=2):
    S = skip_(); os.makedirs(TMP, exist_ok=True)
    if what.startswith('face'):          # the bare skull from three sides
        from PIL import Image
        p = Image.new('RGB', (1500, 560), (207, 231, 234))
        for i, (y, r) in enumerate(((20, -4), (0, 0), (90, 0))): c = S.canvas(500, 560, 1, 0, 0, ss, 1.7); Head(yaw=y, only='face', pitch=2).front(c, S.M.at(240, 280, r, 210)); p.paste(S.on_paper(c.rgba()), (i*500, 0))
        p.save(f'{TMP}/{what}.png')
    if what in ('front', 'attack', 'hit'):
        c = S.canvas(800, 900, 3.2, -412*3.2+400, 150, ss, 2.0); bust(S, c, Head(mood=what if what != 'front' else 'calm'), place(S)); S.on_paper(c.rgba()).save(f'{TMP}/{what}.png')
    if what == 'round':
        from PIL import Image
        p = Image.new('RGB', (1600, 640), (207, 231, 234))
        for i, y in enumerate((0, 90, 150, -60)): c = S.canvas(400, 640, 1, 0, 0, ss, 1.4); h = Head(yaw=y); T = S.M.at(200, 220, 0, 150); h.whole(c, T); p.paste(S.on_paper(c.rgba()), (i*400, 0))
        p.save(f'{TMP}/round.png')
if __name__ == '__main__':
    if len(sys.argv) > 2 and sys.argv[1] == 'test':
        for w in sys.argv[2:]: test(w)

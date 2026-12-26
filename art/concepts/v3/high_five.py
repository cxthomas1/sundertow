"""Concept sheet 3: High Five in the space theme. python3 art/concepts/v3/high_five.py [sheet|figure] -> out/concepts/v3/high_five*.png ; hero, arm, crest, crops, poses, look, turn = working pictures (out/concepts/v3/work_hf or $HF_TMP)
The approved robot of version 2; new are the right forearm with the star shard, the lamps on the crest, the joints and the aura. Modelled once (hf_render.py), posed on a skeleton and inked by our own renderer.
Bones: local y runs up to the parent joint, z is the front, x is his left. 1 unit here = 0.787 game units, so that the crest tip is at 20."""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from hf_render import *
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter
OUT = os.path.join(ROOT, 'out/concepts/v3'); SCR = os.environ.get('HF_TMP') or os.path.join(OUT, 'work_hf')
INK = '#1d1230'
LAMPS = ['#ff4a3d', '#ffbe2e', '#3fd07a', '#37b4ff', '#ff86c8']       # throw, special, heavy, air, quick
MATS = dict(
    cobalt=Mat('#2F55DE', '#1D329C', '#131F63', '#9DB4FF', '#101848', gloss=1), sky=Mat('#7E9BF7', '#4A61C8', '#2A3A8C', '#E3EAFF', '#1d2a70', gloss=1),
    night=Mat('#3D4384', '#272859', '#1B193F', '#6C73B6', '#100d26', th=.34), nplate=Mat('#30346E', '#1F1F4C', '#141230', '#7C86CF', '#0e0b22', gloss=1),
    cream=Mat('#F6F0E4', '#C6BBCF', '#8D82A8', '#FFFFFF', '#5b4f78', gloss=0), pearl=Mat('#F6F0E4', '#C6BBCF', '#8D82A8', '#FFFFFF', '#5b4f78', gloss=2, th=.25), steel=Mat('#C3C8E4', '#7E82AE', '#474873', '#FFFFFF', '#2a2850', gloss=1), gap=Mat('#1B1734', '#151129', '#110d22', '#2d2850', '#0b0818'),
    hl=Mat('#FFFAF6', '#FFC9D5', '#FF9DB4', '#FFFFFF', '#E0447A', gloss=1, th=.25, rim='#FFFFFF'), hl2=Mat('#FFB9CA', '#FF7F9F', '#F0557F', '#FFFFFF', '#B52A60', gloss=1, rim='#FFFFFF'), hl3=Mat('#FF7496', '#E8436F', '#C42B65', '#FFC3D0', '#8C1747', rim='#FFFFFF'),
    cry1=Mat(*('#FF7D9E',)*3, line='#8C1747', flat=True, cast=False), cry2=Mat(*('#FFA3BA',)*3, line='#8C1747', flat=True, cast=False), cry3=Mat(*('#E63E6C',)*3, line='#8C1747', flat=True, cast=False),
    graph=Mat('#5D5876', '#393350', '#211A36', '#A7A2C2', '#150f26'),
    coral=Mat('#FF4F7B', '#C42B65', '#84194B', '#FFC3D0', '#5e1038', gloss=0), cloth=Mat('#263A9E', '#1A2468', '#121640', '#4b63c8', '#0d1030', th=.22), lining=Mat('#F7587F', '#C93566', '#8A1F50', '#FFB3C4', '#5e1038', th=.36, dth=-.02, own=(-.75, .12, .65)),
    glass=Mat('#5871D6', '#28307A', '#120F30', '#FFFFFF', '#0a0820', gloss=3), eye=Mat('#FFF6DC', '#FFF6DC', '#FFF6DC', line=INK, flat=True, cast=False), glow=Mat('#FF7D98', '#FF7D98', '#FF7D98', line=INK, flat=True, cast=False),
    off=Mat('#23234f', '#1b1a40', '#131130', '#4a4f8e', '#0d0a20'), beam=Mat('#FF4F7B', '#FF4F7B', '#FF4F7B', line='#8C1747', flat=True, cast=False), beam2=Mat('#FFB3C4', '#FFB3C4', '#FFB3C4', line='#8C1747', flat=True, cast=False), beam3=Mat('#FFFDF6', '#FFFDF6', '#FFFDF6', line='#8C1747', flat=True, cast=False),
    **{f'lamp{i}': Mat(c, c, c, line='#120d28', flat=True, cast=False) for i, c in enumerate(LAMPS)}, white=Mat('#FFFFFF', '#FFFFFF', '#FFFFFF', flat=True, cast=False))

# ---------- skeleton ----------
L_TH, L_SH, L_UA, L_FA, ANK = 5.05, 5.0, 3.55, 3.35, 1.35
def ik(a, b, l1, l2, pole):
    d = b-a; D = min(np.linalg.norm(d), l1+l2-.02); u = nrm(d); c = (l1*l1+D*D-l2*l2)/(2*l1*D); s = math.sqrt(max(0, 1-c*c)); p = np.array(pole, float); p = nrm(p-u*(p@u)); m = a+u*l1*c+p*l1*s; return m, m+nrm(a+u*D-m)*l2
def bones(P):
    """P: a pose. Places in the space of the character (z = where the hips look), then turned by yaw."""
    B = {}; g = lambda k, d: P.get(k, d); hip = V(*g('pelvis', (0, ANK+L_TH+L_SH-.1, 0))); Rp = ypr(*g('hips', (0, 0, 0))); B['pelvis'] = mat4(Rp, hip)
    Rc = ypr(*g('chest', (0, 0, 0))); mid = nrm(Rp[:, 1]+Rc[:, 1]); w0 = hip+Rp @ V(0, 1.15, 0); c0 = w0+mid*1.35; Rw = frame(mid, nrm(Rp[:, 2]+Rc[:, 2])); B['waist'] = mat4(Rw, w0); B['chest'] = mat4(Rc, c0)
    Rh = ypr(*g('head', (0, 0, 0))); n0 = c0+Rc @ V(0, 4.55, -.1); h0 = n0+nrm(Rc[:, 1]+Rh[:, 1])*.85+Rh @ V(0, 0, .12); B['head'] = mat4(Rh, h0, 1.07); B['neck'] = mat4(frame(h0-n0, nrm(Rc[:, 2]+Rh[:, 2])), n0)
    for s, x in (('L', 1), ('R', -1)):
        a = c0+Rc @ (V(x*2.72, 3.75, -.15)+V(*g('shrug'+s, (0, 0, 0)))*V(x, 1, 1)); t = V(*P['hand'+s]); pole = V(*P['elbow'+s]); e, w = ik(a, t, L_UA, L_FA, pole); B['ua'+s] = mat4(frame(a-e, -nrm(pole)), a)
        z = rot(e-w, g('twist'+s, 0)) @ (-nrm(pole)); B['fa'+s] = mat4(frame(e-w, z), e); B['el'+s] = mat4(frame(nrm(a-e)+nrm(e-w), -nrm(pole)), e)
        q = B['ua'+s][:3, :3]; k = g('pfollow'+s, .45); y = nrm(Rc[:, 1]*(1-k)+q[:, 1]*k); B['pa'+s] = mat4(frame(y, Rc[:, 2]), a)
        fd, td = g('palm'+s, None) or (nrm(w-e), B['fa'+s][:3, 2]); z = nrm(V(*td)); y = nrm(-V(*fd)+z*(V(*fd) @ z)); B['ha'+s] = mat4(np.stack([np.cross(y, z), y, z], 1), w, 1.15 if s == 'R' else 1.08)
        j = hip+Rp @ V(x*1.10, 0, 0); f = V(*P['foot'+s]); yaw, pitch = P['toe'+s][:2]; Rf = ypr(yaw, pitch, (P['toe'+s]+(0,))[2]); pole = V(*g('knee'+s, tuple(Rf[:, 2]+V(0, 0, .3)))); k, f = ik(j, f, L_TH, L_SH, pole)
        B['th'+s] = mat4(frame(j-k, pole), j); B['sh'+s] = mat4(frame(k-f, pole), k); B['kn'+s] = mat4(frame(nrm(j-k)+nrm(k-f), pole), k); B['fo'+s] = mat4(Rf, f)
        q = B['th'+s][:3, :3]; y = nrm(Rp[:, 1]*.45+q[:, 1]*.55); B['ta'+s] = mat4(frame(y, nrm(Rp[:, 2]*.6+q[:, 2]*.4)), j)
    Y = mat4(ypr(g('yaw', 0)), (0, 0, 0)); B = {k: Y @ m for k, m in B.items()}; B['root'] = Y
    B['fbR'] = B['faR']; B['fbL'] = B['faL']; big = g('big', 1)
    if big != 1:
        for k in ('faR', 'haR'):
            m = B[k].copy(); o = B['elR'][:3, 3]; m[:3, 3] = o+(m[:3, 3]-o)*big; m[:3, :3] *= big; B[k] = m
    return B

# ---------- body ----------
F = lambda x: V(*x)
def sym(rows):
    """rows given from the middle to his left -> full rows from his right to his left"""
    return [[(-x, y, z) for x, y, z in r[:0:-1]]+list(r) for r in rows]
def put(p, bone): p.bone = bone; return p
def deco(p, *d): p.decals += list(d); return p
def head(lit=5, eyes='set'):
    o = []
    o.append(put(loft('shell', [keel(.12, .60, .62, .55), keel(.7, .90, .92, 1.0), keel(1.4, 1.06, 1.12, 1.28), keel(2.05, 1.09, 1.18, 1.38), keel(2.55, .92, .98, 1.22), keel(2.92, .45, .45, .62)], mat='cobalt', seg=6, bulge=.05, sharp=[0, 2, 4, 6]), 'head'))
    g = plate('visor', sym([[(0, 2.05, 1.40), (.60, 2.05, 1.14), (1.02, 2.0, .5)], [(0, 1.35, 1.50), (.64, 1.38, 1.20), (1.06, 1.4, .5)], [(0, .70, 1.40), (.52, .72, 1.12), (.88, .75, .5)], [(0, .08, 1.10), (.26, .1, .9), (.42, .12, .5)]]), th=.05, sharpc=[2], mat='glass', inner='glass')
    E = {'set': ([(.10, 1.17), (.30, 1.30), (.98, 1.60), (1.02, 1.44), (.40, 1.10), (.14, 1.04)],), 'low': ([(.10, 1.27), (.30, 1.30), (.98, 1.44), (1.0, 1.30), (.40, 1.14), (.14, 1.12)],), 'wide': ([(.12, 1.50), (.34, 1.56), (.98, 1.36), (1.0, 1.02), (.46, .90), (.16, 1.10)],)}[eyes][0]
    for s in (1, -1): q = [(s*x, y) for x, y in E]; deco(g, patch(inset(q, -.07), 'glow', line=0), patch(q, 'eye', line=0))
    o.append(put(g, 'head'))
    o.append(put(deco(plate('brow', sym([[(0, 3.00, .70), (.40, 2.90, .55), (.84, 2.66, -.1)], [(0, 2.40, 1.42), (.60, 2.44, 1.10), (1.12, 2.42, .10)], [(0, 1.42, 1.66), (.70, 1.80, 1.26), (1.24, 2.02, .12)]]), th=.13, sharpc=[2], sharpr=[1], mat='cobalt', rim='sky'), seam([(-.95, 2.28), (-.30, 2.10), (-.16, 2.7)], where=lambda l: l[:, 2] > 0), seam([(.95, 2.28), (.30, 2.10), (.16, 2.7)], where=lambda l: l[:, 2] > 0)), 'head'))
    ch = plate('cheekL', [[(1.22, 1.72, -.55), (1.25, 1.66, .05), (1.17, 1.56, .60)], [(1.16, 1.0, -.5), (1.18, .95, .2), (.98, .92, .98)], [(.86, .30, -.3), (.90, .28, .45), (.62, .36, 1.22)], [(.30, -.16, .0), (.30, -.20, .6), (.0, -.10, 1.36)]], th=.15, sharpc=[1], mat='cobalt', rim='cream', away=(0, .8, 0))
    deco(ch, seam([(-.1, 1.02), (.98, .62)], ax=(2, 1)), patch([(.20, .62), (.72, .46), (.70, .36), (.20, .50)], 'off', ax=(2, 1)), patch([(.22, .40), (.70, .26), (.68, .17), (.22, .29)], 'off', ax=(2, 1))); o += [put(ch, 'head'), put(mirror(ch, 'cheekR'), 'head')]
    hub = extrude('hubL', [(.40, -.10), (.26, .30), (-.20, .42), (-1.02, .66), (-.62, .10), (-.42, -.34), (.10, -.42)], .16, .10, mat='nplate', core='nplate', edge='sky').moved(rot((0, 1, 0), -90), (1.20, 1.80, -.08)); hub.name = 'hubL'
    deco(hub, patch([(.20, 1.70), (.08, 1.96), (-.20, 1.96), (-.32, 1.70), (-.18, 1.56), (.08, 1.56)], 'coral', ax=(2, 1), where=lambda l: l[:, 0] > 1.3, ink=True)); o += [put(hub, 'head'), put(mirror(hub, 'hubR'), 'head')]
    # the crest: one blade that rises from the brow like a plume, five lamps in one line along it
    top = [(-1.80, 1.50), (-1.46, 2.62), (-.62, 3.62), (1.75, 4.70), (3.95, 5.82)]
    low = [(2.75, 4.36), (1.90, 3.42), (1.40, 3.02), (1.25, 2.1), (0, 2.2), (-1.35, 1.65)]
    cr = extrude('crest', top+low, .25, .19, mat='nplate', core='nplate', edge='cream', zf=lambda q: np.interp(q[:, 0], [-1.8, -.6, 1.5, 4.2], [.62, 1, .85, .35])).moved(rot((0, 1, 0), 90)); cr.name = 'crest'
    T = np.array(top[2:]); t = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(T, axis=0), axis=1))]); at = lambda x: PchipInterpolator(t, T, axis=0)(x); dn = lambda x: nrm((lambda d: V(d[1], -d[0]))(at(x+.02)-at(x)))   # a point on the upper edge, and the way in
    pt = lambda x, d, sh=0: tuple((at(x+sh)+dn(x+sh)*d)*(-1, 1)); X = np.array([.26, .80, 1.34, 1.87, 2.38]); LL = .57
    for i in range(5):   # dark: a short slot. Lit: a bar three times as long. Both start at the same line under the upper edge.
        c, w, L = X[i], .165, LL; bar = lambda k0, k1, g=0: [pt(c-w+g, .27+L*k0, .12*k0), pt(c+w-g, .27+L*k0, .12*k0), pt(c+w-g, .27+L*k1, .12*k1), pt(c-w+g, .27+L*k1, .12*k1)]
        if i < lit: deco(cr, patch(bar(0, 1), f'lamp{i}', ax=(2, 1), line=2.0, ink=True), patch(bar(.18, .62, .108), 'white', ax=(2, 1), line=0))
        else: deco(cr, patch(bar(0, 1/3), 'gap', ax=(2, 1), line=2.0, ink=True))
    o.append(put(cr, 'head'))
    for k in range(3): o.append(put(loft(f'neck{k}', [oct8(-.17+k*.34, .72-.03*k, .74-.03*k, .6), oct8(-.03+k*.34, .82-.03*k, .84-.03*k, .6), oct8(.05+k*.34, .82-.03*k, .84-.03*k, .6), oct8(.17+k*.34, .72-.03*k, .74-.03*k, .6)], hard=[1, 2], mat='night'), 'neck'))
    return o
def gapring(y, w):
    """a dark gap round a limb"""
    return lambda S: (S.set(np.abs(S.l[:, 1]-y) < w, 'gap'))
def piston(name, a, b, r, r2, k, bone, m='graph'):
    """cylinder from a to the share k of the way to b, then a bright rod"""
    a, b = V(*a), V(*b); L = np.linalg.norm(b-a); R = frame(a-b, (0, 0, 1)); q = lambda y, w: oct8(y, w, w, .6); o = [loft(name+'c', [q(0, r*.8), q(-.06, r), q(-L*k+.16, r), q(-L*k+.16, r*1.18), q(-L*k, r*1.18), q(-L*k-.02, r*.7)], hard=[1, 2, 3, 4], mat=m), loft(name+'r', [q(-L*k, r2), q(-L, r2)], mat='steel'), loft(name+'e', [q(-L+.12, r*.95), q(-L-.12, r*.95)], mat=m)]
    out = []
    for p in o: n = p.name; p = p.moved(R, a); p.name = n; out.append(put(p, bone))
    return out
def torso():
    o = [put(loft('ribs', [keel(-.35, 1.32, .95, .9), keel(1.4, 1.95, 1.2, 1.2), keel(3.3, 2.35, 1.2, 1.35), keel(4.4, 1.5, .85, 1.0), keel(4.9, .7, .6, .7)], mat='night'), 'chest')]
    bp = plate('breast', sym([[(0, 4.00, 1.42), (1.22, 4.55, 1.12), (2.10, 4.55, .45)], [(0, 3.15, 2.05), (1.52, 3.55, 1.68), (2.52, 3.55, .50)], [(0, 1.95, 2.28), (1.42, 2.45, 1.86), (2.44, 2.65, .50)], [(0, .92, 1.98), (1.10, 1.55, 1.58), (2.10, 1.95, .50)]]), th=.16, sharpc=[1, 2, 3], sharpr=[1], mat='cobalt', rim='sky')
    deco(bp, band(.17, 'cream', lo=.0), seam([(-2.3, 3.0), (-1.5, 2.15), (-1.28, 1.7)], where=lambda l: l[:, 2] > .4), seam([(2.3, 3.0), (1.5, 2.15), (1.28, 1.7)], where=lambda l: l[:, 2] > .4)); o.append(put(bp, 'chest'))
    deco(bp, patch([(1.52, 4.62), (2.30, 4.62), (-1.05, .9), (-1.75, 1.2)], 'cream', where=lambda l: l[:, 2] > .3), patch([(1.80, 4.62), (2.02, 4.62), (-1.28, .9), (-1.52, 1.05)], 'coral', where=lambda l: l[:, 2] > .3, line=1.2), band(.17, 'cream', lo=.0))
    for s in (-1,): deco(bp, patch([(s*.40, 3.62), (s*1.32, 3.98), (s*1.22, 3.78), (s*.44, 3.44)], 'off'))
    cl = extrude('clasp', [(-.42, .0), (-.20, .40), (.24, .34), (.44, -.04), (.18, -.40), (-.24, -.34)], .14, .10, mat='coral', core='coral', edge='cream').moved(frame((0, .8, .5), (.35, -.2, 1)), (1.42, 4.35, 1.30)); cl.name = 'clasp'; o.append(put(cl, 'chest'))
    pk = plate('placard', sym([[(0, 1.75, 1.78), (.95, 1.85, 1.50), (1.95, 2.1, .48)], [(0, .70, 1.74), (.92, .95, 1.42), (1.82, 1.2, .48)], [(0, -.42, 1.36), (.72, -.02, 1.12), (1.48, .25, .46)]]), th=.13, sharpc=[1, 2, 3], mat='nplate', rim='night'); deco(pk, band(.11, 'sky')); o.append(put(pk, 'chest'))
    bk = plate('back', sym([[(0, 4.5, -1.1), (1.2, 4.6, -1.05), (2.15, 4.5, -.35)], [(0, 3.3, -1.75), (1.5, 3.5, -1.6), (2.5, 3.4, -.40)], [(0, 1.7, -1.55), (1.3, 1.8, -1.42), (2.15, 1.9, -.40)], [(0, .3, -1.1), (.9, .4, -1.0), (1.55, .5, -.38)]]), th=.15, sharpc=[1, 2, 3], mat='cobalt', out=(0, 0, -1)); deco(bk, band(.15, 'cream')); o.append(put(bk, 'chest'))
    a = np.radians([12, 42, 75, 110, 145, 180, 215, 250, 285, 318, 348]); h = [.05, .42, .80, 1.05, 1.15, 1.18, 1.15, 1.05, .80, .42, .05]
    co = plate('collar', [[(1.42*math.sin(t), 4.98+.62*k-.75*max(0, math.cos(t)), 1.32*math.cos(t)-.08) for t, k in zip(a, h)], [(1.36*math.sin(t), 4.62-.42*max(0, math.cos(t)), 1.32*math.cos(t)-.08) for t in a], [(1.75*math.sin(t), 4.32-.42*max(0, math.cos(t)), 1.48*math.cos(t)-.1) for t in a]], th=.12, sharpr=[1], mat='cobalt', rim='cream', away=(0, 4.4, 0)); deco(co, band(.16, 'cream')); o.append(put(co, 'chest'))
    # waist: three overlapping hoops over the suit
    o.append(put(loft('belly', [keel(-.2, 1.20, .86, .8), keel(1.5, 1.20, .86, .8)], mat='night'), 'waist'))
    for s in (1, -1): o += piston(f'pwaist{s}', (s*1.06, 2.05, .80), (s*1.20, -.25, .86), .14, .075, .50, 'waist')
    for k in range(3): y = .98-.44*k; o.append(put(loft(f'hoop{k}', [keel(y+.36, 1.16+.03*k, .92+.03*k, .84), keel(y, 1.30+.03*k, 1.05+.03*k, .92), keel(y-.07, 1.27+.03*k, 1.02+.03*k, .9)], hard=[1], mat='nplate', sharp=[0, 1, 2, 3, 5, 6, 7]), 'waist'))
    # hips, belt, buckle
    o.append(put(loft('hipblock', [keel(1.05, 1.32, .98, .9), keel(.3, 1.75, 1.02, 1.1), keel(-.5, 1.55, .92, 1.15), keel(-1.15, .55, .62, .7)], mat='night'), 'pelvis'))
    bl = loft('belt', [keel(.62, 1.70, 1.22, 1.16), keel(.68, 1.76, 1.28, 1.2), keel(1.12, 1.60, 1.20, 1.1), keel(1.18, 1.54, 1.14, 1.05)], hard=[1, 2], mat='cream', capmat='night'); deco(bl, seam([(-1.7, .90), (1.7, .90)], line=1.4)); o.append(put(bl, 'pelvis'))
    bu = extrude('buckle', [(-.78, .92), (-.52, 1.30), (.52, 1.30), (.78, .92), (.40, .42), (0, .22), (-.40, .42)], .16, .10, mat='cobalt', core='cobalt', edge='sky').moved(t=(0, 0, 1.36)); bu.name = 'buckle'; deco(bu, patch([(-.42, 1.0), (.42, 1.0), (.34, .80), (-.34, .80)], 'coral')); o.append(put(bu, 'pelvis'))
    return o
def hipplates():
    """on the bones taL / taR (hip joint, half following the leg)"""
    f = plate('tasset', [[(-.78, 1.0, 1.10), (-.10, 1.02, 1.26), (.66, 1.0, 1.00)], [(-.86, .1, 1.36), (-.06, .0, 1.62), (.86, .1, 1.24)], [(-.66, -.85, 1.46), (.02, -1.0, 1.70), (.76, -.75, 1.36)], [(-.12, -1.52, 1.50), (.10, -1.72, 1.60), (.36, -1.42, 1.48)]], th=.14, sharpc=[1], mat='cobalt', rim='sky'); deco(f, band(.14, 'cream'))
    h = plate('hipside', [[(.88, 1.10, .62), (1.02, 1.12, -.05), (.88, 1.10, -.80)], [(1.20, .25, .74), (1.42, .15, -.10), (1.18, .2, -1.0)], [(1.24, -.85, .48), (1.52, -1.15, -.35), (1.26, -1.1, -1.25)], [(1.24, -1.75, -.25), (1.40, -2.35, -.85), (1.26, -2.2, -1.30)]], th=.14, sharpc=[1], sharpr=[1], mat='cobalt', rim='sky', away=(0, -.3, 0)); deco(h, band(.14, 'cream'))
    b = plate('hipback', [[(-.7, .9, -1.05), (.2, .95, -1.15), (.95, .9, -.8)], [(-.8, -.4, -1.35), (.2, -.5, -1.5), (1.1, -.4, -1.1)], [(-.4, -1.7, -1.3), (.2, -2.1, -1.4), (.7, -1.6, -1.15)]], th=.12, sharpc=[1], mat='cobalt', out=(0, 0, -1)); deco(b, band(.13, 'cream')); return [put(x, 'ta') for x in (f, h, b)]
def leg():
    o = [put(loft('thigh', [oct8(.35, .88, .92, .6, cx=.06), oct8(-1.1, .98, 1.04, .6, cx=.05), oct8(-2.9, .84, .92, .6), oct8(-4.7, .60, .68, .6)], mat='night', bulge=.06, sharp=[0, 2, 4, 6]), 'th')]
    A = lambda y, r, dz=0, s=(-40, -4, 40, 84, 124): [(r*math.sin(math.radians(t)), y, r*1.10*math.cos(math.radians(t))+dz) for t in s]; J = lambda R, d: [(x, y+k, z) for (x, y, z), k in zip(R, d)]
    deco(o[0], *[gapring(y, .075) for y in (-.55, -4.05, -4.45)], seam([(.0, -.6), (.0, -4.05)], ax=(0, 1), line=1.5, where=lambda l: l[:, 2] > 0), seam([(-.2, -.6), (-.2, -4.05)], ax=(2, 1), line=1.5)); o += piston('pthigh', (-.98, -.85, .34), (-.70, -4.25, .34), .20, .105, .56, 'th')
    c = plate('cuisse', [J(A(-1.15, 1.16), (-.30, .0, .10, .2, .2)), A(-2.6, 1.18), J(A(-3.75, .92), (.45, .0, -.35, -.1, .35))], th=.15, sharpc=[1, 2, 3], mat='cobalt', rim='sky', away=(0, -2.5, 0)); deco(c, band(.13, 'cream')); o.append(put(c, 'th'))
    o.append(put(ball('kneeball', (0, 0, -.05), (.62, .68, .70), 'night'), 'kn'))
    k = plate('poleyn', [[(-.40, 1.10, .62), (0, 1.48, .84), (.40, 1.10, .62)], [(-.84, .20, .34), (0, .16, 1.30), (.92, .20, .34)], [(-.40, -.78, .62), (0, -1.02, .92), (.40, -.78, .62)]], th=.14, sharpc=[1], sharpr=[1], ku=1, kv=1, mat='cobalt', rim='sky'); o.append(put(k, 'kn'))
    k = plate('kneecap', [[(-.22, .72, 1.08), (0, .98, 1.14), (.22, .72, 1.08)], [(-.46, .16, .98), (0, .12, 1.54), (.46, .16, .98)], [(-.20, -.42, 1.10), (0, -.62, 1.20), (.20, -.42, 1.10)]], th=.14, sharpc=[1], sharpr=[1], ku=1, kv=1, mat='cream', rim='cream'); o.append(put(k, 'kn'))
    w = extrude('kneewing', [(.55, -.40), (-.10, -.60), (-1.15, -.10), (-.55, .20), (-.20, .62), (.45, .50), (.72, .05)], .09, .07, mat='cobalt', edge='sky').moved(rot((0, 1, 0), -90), (.84, .10, .10)); w.name = 'kneewing'; o.append(put(w, 'kn'))
    g = loft('greave', [keel(-.40, .62, .80, .62, tilt=.25), keel(-.90, .86, 1.04, .92, tilt=.18), keel(-1.70, .98, 1.02, 1.22), keel(-3.0, .70, .80, .80), keel(-4.02, .52, .66, .56), keel(-4.06, .52, .66, .56), keel(-4.60, .70, .92, .80, tilt=-.10)], hard=[1, 5], mat='cobalt', sharp=[0, 1, 2, 4, 6, 7], bulge=.02)
    deco(g, seam([(-1.05, -1.35), (-.25, -2.2), (.05, -3.9)], ax=(2, 1)), lambda S: (S.set((S.uv[:, 1] > 5.05) & (S.uv[:, 1] < 5.42), 'cream'), S.line(np.abs(S.uv[:, 1]-5.42)*.55, 1.6))); o.append(put(g, 'sh'))
    w = extrude('calffin', [(-.35, -.95), (.25, -1.25), (.55, -2.30), (.05, -2.75), (-.50, -2.05), (-1.25, -1.05), (-.75, -1.15)], .08, .06, mat='cobalt', edge='sky').moved(rot((0, 1, 0), -90) @ rot((0, 1, 0), 8), (.88, .15, -.35)); w.name = 'calffin'; o.append(put(w, 'sh'))
    o.append(put(ball('ankle', (0, .08, -.05), (.46, .5, .5), 'night'), 'fo'))
    # the shoe: four plates that overlap to a point, a separate heel, a thin sole
    ring = lambda z, w, h, s: np.array([(-w*.90, s, z), (w*.90, s, z), (w, s+(h-s)*.22, z), (w*.80, s+(h-s)*.66, z), (w*.10, h+.03, z), (-w*.10, h+.03, z), (-w*.80, s+(h-s)*.66, z), (-w, s+(h-s)*.22, z)])
    zz, W, Hh, So = [-1.0, -.70, -.1, .5, 1.1, 1.7, 2.3, 2.75], [.40, .56, .64, .70, .78, .74, .56, .30], [.02, .40, .58, .30, -.12, -.46, -.74, -.90], [-1.0, -1.0, -.98, -1.08, -1.20, -1.22, -1.22, -1.20]; sh = [0, 1, 3, 4, 5, 6]
    f = lambda z, k=1.0: ring(z, float(np.interp(z, zz, W))*k, float(np.interp(z, zz, Hh))+(k-1)*.6, float(np.interp(z, zz, So)))
    o.append(put(loft('counter', [f(-1.0), f(-.70), f(-.1), f(.35)], mat='cobalt', sharp=sh), 'fo'))
    for k, (a, b) in enumerate([(1.50, 2.75), (.88, 1.66), (.26, 1.04)]):
        r = [f(a, 1.04), f((a+b)/2, 1.07), f(b, 1.12 if k else 1.0)]; q = loft(f'lame{k}', r, mat='cobalt', sharp=sh); o.append(put(q, 'fo'))
        if k == 0: deco(q, lambda S: (S.set(S.l[:, 2] > 2.02, 'cream'), S.line(np.abs(S.l[:, 2]-2.02), 1.8)))
    mal = extrude('malleol', [(-.55, .50), (.42, .56), (.66, .02), (.20, -.62), (-.40, -.70), (-.98, -.18)], .10, .08, mat='cobalt', edge='sky').moved(rot((0, 1, 0), 90) @ rot((0, 1, 0), 0), (.66, .02, .0)); mal.name = 'malleol'; o.append(put(mal, 'fo'))
    so = lambda z, w, t=-1.02, b=-1.35: np.array([(-w, b, z), (w, b, z), (w*1.04, t, z), (-w*1.04, t, z)]); o.append(put(loft('sole', [so(-1.08, .38, -.94), so(-.80, .58, -.92), so(-.15, .66, -.92), so(.0, .66, -.92, -1.22), so(.45, .68, -.98, -1.22), so(.60, .76, -1.0), so(1.15, .84), so(1.75, .81), so(2.35, .62), so(2.88, .36, -1.08)], hard=[2, 3, 4, 5], mat='nplate'), 'fo')); return o
def pauldron(right=False):
    """on paL: three plates over the shoulder; the upper one lifts its outer corner like a wing. The right one, the side of the sword, is larger and carries the coral stripe."""
    S = [(-1.10, .72, .92), (.10, 1.50, 1.24), (1.74, 1.98, 1.30), (2.02, .62, 1.20), (1.86, .08, 1.12)]; rows = []
    for i, (x, y, d) in enumerate(S): k = (.30, .30, .34, .10, .08)[i]; f = (.86, .80, .66, .90, .92)[i]; g = (.80, .74, .62, .34, .30)[i]; rows.append([(x*f, y-g-k, d*1.02), (x*.95, y-k*.6, d*.60), (x, y, 0), (x*.95, y-k*.6, -d*.60), (x*f, y-g-k, -d*1.02)])
    t = plate('cop', rows, th=.18, sharpc=[1, 2, 3], sharpr=[2], mat='cobalt', rim='sky', away=(0, -.6, 0)); deco(t, band(.17, 'cream')); o = [t]
    if right: deco(t, lambda S: (S.set((S.uv[:, 1] > .60) & (S.uv[:, 1] < .74) & (S.e > .17), 'coral'), S.line(np.abs(S.uv[:, 1]-.60)*3, 1.6), S.line(np.abs(S.uv[:, 1]-.74)*3, 1.6)))
    for k, (x0, y0, x1, y1, d) in enumerate([(1.55, .40, 1.66, -.72, 1.10), (1.36, -.45, 1.40, -1.52, 1.00)]):
        rows = [[(x*.02, y+.16, d*1.0), (x*.86, y-.02, d*.66), (x, y-.16*j, 0), (x*.86, y-.02, -d*.66), (x*.02, y+.16, -d*1.0)] for j, (x, y) in enumerate([(x0, y0), ((x0+x1)/2+.04, (y0+y1)/2), (x1, y1)])]
        q = plate(f'lamep{k}', rows, th=.13, sharpc=[1, 2, 3], mat=['nplate', 'cobalt'][k], rim='sky', away=(0, -.6, 0)); deco(q, band(.12, 'cream' if k else 'sky')); o.append(q)
    if right: o = [x.moved(sc=(1.12, 1.12, 1.12)) for x in o]
    return [put(x, 'pa') for x in o]
def arm(left=True):
    o = [put(ball('shoulder', (0, 0, 0), .86, 'night'), 'ua'), put(loft('biceps', [oct8(-.2, .78, .84, .6), oct8(-1.3, .84, .92, .6, cz=.05), oct8(-3.3, .58, .62, .6)], mat='night', bulge=.06, sharp=[0, 2, 4, 6]), 'ua')]; deco(o[1], gapring(-3.0, .07), gapring(-1.36, .06))
    s = loft('sleeve', [oct8(-1.50, .92, .98, .7), oct8(-1.62, .96, 1.03, .7), oct8(-3.02, .72, .77, .7), oct8(-3.12, .68, .73, .7)], hard=[1, 2], mat='cobalt'); o.append(put(s, 'ua')); o.append(put(ball('elbow', (0, 0, 0), .60, 'night'), 'el'))
    c = plate('couter', [[(-.50, .72, -.42), (0, .92, -.66), (.50, .72, -.42)], [(-.74, .02, -.28), (0, .0, -1.12), (.74, .02, -.28)], [(-.44, -.62, -.46), (0, -.80, -.70), (.44, -.62, -.46)]], th=.12, sharpc=[1], sharpr=[1], ku=1, kv=1, mat='cream' if left else 'cobalt', out=(0, 0, -1)); o.append(put(c, 'el'))
    if left:
        o.append(put(loft('wrist', [oct8(-.2, .5, .5, .6), oct8(-3.3, .40, .42, .6)], mat='night'), 'fa'))
        g = loft('vambrace', [keel(-.42, .60, .66, .62), keel(-.75, .74, .80, .80), keel(-1.35, .78, .82, .84), keel(-2.55, .55, .60, .62), keel(-2.62, .55, .60, .62), keel(-3.02, .66, .72, .72)], hard=[1, 4], mat='cobalt', bulge=.03, sharp=[0, 1, 2, 4, 6, 7]); deco(g, patch([(-.9, -2.60), (.9, -2.60), (.9, -2.78), (-.9, -2.78)], 'cream', where=lambda l: l[:, 1] < -2.6), seam([(-.45, -.8), (-.12, -1.6), (-.12, -2.6)], ax=(2, 1))); o.append(put(g, 'fa'))
    return o
def lightseam(P, w=.066, ax=(2, 1), where=None):
    """a thin channel between two plates with coral light in it: ink on both sides, light in the middle"""
    def f(S):
        p = S.l[:, list(ax)]; d = np.full(len(p), 9.0)
        for a, b in zip(P[:-1], P[1:]): d = np.minimum(d, segd(p, np.array(a, float), np.array(b, float)))
        if where is not None: d = np.where(where(S.l), d, 9.0)
        S.set(d < w, 'gap'); S.set(d < w*.55, 'beam')
    return f
def shard(c=(0, -1.22), w=.45, l=.80):
    """The star shard as marks on the outer plate, so it is truly flush: dark bed, coral edge, six cut faces, white heart. c = (z, y) of the middle, w and l = half width and half length."""
    H = lambda k, kl=None: [(c[0]+x*w*k, c[1]+y*l*(kl or k)) for x, y in ((0, 1), (1, .34), (1, -.40), (0, -1), (-1, -.40), (-1, .34))]
    ex = lambda q: q[:, 0] > 0; o = [patch(H(1.22, 1.13), 'gap', ax=(2, 1), where=ex, line=0), patch(H(1), 'beam', ax=(2, 1), where=ex, line=0)]; A, B = H(.78, .84), H(.38, .56)
    for i, m in enumerate(('cry1', 'cry2', 'cry3', 'cry2', 'cry1', 'beam2')): j = (i+1) % 6; o.append(patch([A[i], A[j], B[j], B[i]], m, ax=(2, 1), where=ex, line=0))
    return o+[patch(B, 'beam3', ax=(2, 1), where=ex, line=0)]
def shardarm():
    """The right forearm: an older, nobler machine. Few large pearl plates round a graphite spine, coral light in the joints between them, the star shard flush in the outer plate. Built like a left arm, then mirrored. Outside = +x here."""
    P = lambda t, y, r, k=1.0: (r*math.cos(math.radians(t)), y, r*k*math.sin(math.radians(t))); o = []
    s = loft('socket', [oct8(.62, .60, .60, .6), oct8(.44, .82, .82, .6), oct8(.18, .86, .86, .6), oct8(.12, .76, .76, .6), oct8(.02, .76, .76, .6), oct8(-.04, .88, .88, .6), oct8(-.30, .86, .86, .6)], hard=[1, 2, 3, 4, 5], mat='graph'); deco(s, lambda S: S.set((S.uv[:, 1] > 2.9) & (S.uv[:, 1] < 4.1), 'gap')); o.append(s)
    sp = loft('spine', [oct8(-.2, .70, .70, .5), oct8(-1.4, .74, .74, .5), oct8(-2.50, .60, .60, .5), oct8(-2.52, .70, .70, .5), oct8(-2.62, .70, .70, .5), oct8(-2.66, .60, .60, .5), oct8(-3.0, .55, .55, .5)], hard=[2, 3, 4, 5], mat='gap'); deco(sp, lambda S: S.set((S.uv[:, 1] > 2.9) & (S.uv[:, 1] < 4.1), 'beam')); o.append(sp)
    T = (-84, -58, -33, 33, 50, 60); Y = [(-.34, -.16, .10, .10, -.10, -.20), (-.70,)*6, (-1.45,)*6, (-2.30, -2.36, -2.44, -2.44, -2.36, -2.30)]; R = [(.96, 1.00, 1.06, 1.06, 1.00, .98), (1.06, 1.08, 1.15, 1.15, 1.08, 1.06), (1.00, 1.01, 1.08, 1.08, 1.01, 1.00), (.80, .80, .86, .86, .80, .80)]
    a = plate('shell', [[P(t, y, r) for t, y, r in zip(T, ys, rs)] for ys, rs in zip(Y, R)], th=.15, sharpc=[2, 3], mat='pearl', inner='gap', rim='pearl', away=(0, -1.2, 0)); ex = lambda l: l[:, 0] > 0
    deco(a, lightseam([(0, -1.22), (0, -2.6)], where=ex), lightseam([(0, -1.22), (-.62, -.52), (-.95, -.30)], where=ex), lightseam([(0, -1.22), (.62, -.52), (.95, -.30)], where=ex), *shard()); o.append(a)
    T2 = (102, 135, 180, 225, 258); b = plate('shell2', [[P(t, y, r) for t in T2] for y, r in ((-.24, .96), (-.70, 1.06), (-1.45, 1.0), (-2.32, .80))], th=.15, sharpc=[1, 3], mat='pearl', inner='gap', rim='pearl', away=(0, -1.2, 0)); deco(b, seam([(-1.4, -1.86), (1.4, -1.86)], ax=(2, 1), line=1.5), lightseam([(0, -.1), (0, -1.86)], where=lambda l: l[:, 0] < 0)); o.append(b)
    for t in (81, -93):
        q = lambda y, r, w: oct8(y, w, w, .6, *P(t, 0, r)[::2]); o.append(loft(f'cyl{t}', [q(-.20, .84, .17), q(-1.35, .92, .17), q(-1.40, .92, .13)], hard=[1], mat='graph')); o.append(loft(f'rod{t}', [q(-1.35, .92, .085), q(-2.6, .76, .085)], mat='steel'))
    F = lambda y, r: np.array([P(t, y, r)*np.array((1, 1, 1.0)) for t in (-82, -33, 33, 82, 125, 180, 235)]); c = loft('cuff', [F(-2.62, .86), F(-2.68, .95), F(-2.98, .97), F(-3.10, .84)], hard=[1, 2], sub=3, bulge=[.06, 0, .06, .06, .06, .06, .06], mat='pearl', capmat='gap'); deco(c, seam([(-1.1, -2.90), (1.1, -2.90)], ax=(2, 1), line=1.5)); o.append(c)
    for k in range(2): y = -3.10-.17*k; o.append(loft(f'wristR{k}', [oct8(y, .48, .50, .6), oct8(y-.05, .56, .58, .6), oct8(y-.11, .56, .58, .6), oct8(y-.16, .48, .50, .6)], hard=[1, 2], mat='graph'))
    return [put(o[0], 'fb')]+[put(x, 'fa') for x in o[1:]]

# ---------- hands: palm looks to -x, thumb side +z, fingers down ----------
FIN = [(.44, .64, .44, .36), (.15, .70, .48, .38), (-.15, .66, .45, .36), (-.43, .52, .36, .31)]
def hand(curl, thumb=((25, 40, 0), 25, 30), giant=False, spread=(6, 2, -3, -8), name='h'):
    """curl: per finger three bends. thumb: (forward, across the palm, twist), bend 2, bend 3"""
    m, j, pl = ('pearl', 'graph', 'pearl') if giant else ('night', 'night', 'cobalt'); k = 1.10 if giant else 1.0; o = []
    pr = lambda y, d, t, cx=0, cz=0: oct8(y, t, d, .5, cx, cz)
    o.append(loft(name+'palm', [pr(.12, .40, .27), pr(-.30, .52, .30, .0, .02), pr(-.90, .60, .29, .02), pr(-1.18, .60, .22, .03)], mat=m, bulge=.05, sharp=[0, 1, 2, 3, 4, 5, 6, 7]))
    o.append(plate(name+'backp', [[(.24, -.02, .30), (.36, .02, 0), (.24, -.02, -.30)], [(.30, -.50, .52), (.42, -.50, 0), (.30, -.50, -.50)], [(.26, -1.12, .56), (.40, -1.20, 0), (.26, -1.10, -.55)]], th=.09, sharpc=[1], mat=pl, inner=j, out=(1, 0, 0), rim='sky' if not giant else 'graph'))
    for i, (z, *ln) in enumerate(FIN):
        R = rot((1, 0, 0), spread[i]); p = V(.02, -1.12, z); a = 0
        for q, l in enumerate(ln):
            a += curl[i][q]; D = R @ rot((0, 0, 1), -a); w = (.158, .148, .132)[q]*(.92 if i == 3 else 1); e = (.148, .132, .098)[q]*(.92 if i == 3 else 1); g = .05
            s = loft(f'{name}f{i}{q}', [oct8(-g, w*.92, w*.92, .5), oct8(-g-.08, w*1.08, w*1.06, .5), oct8(-l*.55, w*.98, w*.98, .5), oct8(-l+g*.6, e*1.05, e*1.05, .5)], mat=m if giant or q else pl, hard=[1], sub=1, seg=3).moved(D, p); s.name = f'{name}f{i}{q}'; o.append(s)
            o.append(ball(f'{name}k{i}{q}', p, w*1.02, j, 10, 6)); p = p+D @ V(0, -l, 0)
    (fw, ac, tw), b2, b3 = thumb; D = rot((1, 0, 0), -fw) @ rot((0, 0, 1), -ac) @ rot((0, 1, 0), tw); p = V(-.06, -.28, .42)
    for q, l in enumerate((.62, .50, .40)):
        if q: D = D @ rot((0, 0, 1), -(b2, b3)[q-1])
        w = (.21, .175, .15)[q]; e = (.18, .15, .11)[q]; s = loft(f'{name}t{q}', [oct8(0, w, w, .5), oct8(-.10, w*1.05, w*1.05, .5), oct8(-l*.6, w*.95, w*.95, .5), oct8(-l+.03, e, e, .5)], mat=m if giant or q != 1 else pl, hard=[1], sub=1, seg=3).moved(D, p); s.name = f'{name}t{q}'; o.append(s); o.append(ball(f'{name}tk{q}', p, w*.98, j, 10, 6)); p = p+D @ V(0, -l, 0)
    return o
FIST = [(80, 92, 66), (82, 92, 66), (84, 92, 66), (86, 92, 66)]; TFIST = ((36, 34, -60), 52, 42); TGRIP = ((14, 46, -18), 40, 42); GRIP = [(66, 78, 62), (70, 80, 62), (74, 80, 62), (78, 82, 62)]; OPEN = [(12, 14, 10), (8, 12, 8), (12, 16, 10), (18, 22, 14)]
def sword(L=5.6, on=True):
    """in the right hand (already mirrored: palm looks to +x). The blade runs along +z, its edge looks to -y (away from the wrist)."""
    c = V(.52, -1.12, 0); o = []; yz = np.array([[0, 0, 1], [1, 0, 0], [0, 1, 0]], float)      # (a, b, c) -> x = c, y = a, z = b
    g = loft('grip', [oct8(-.95, .17, .21, .6), oct8(-.4, .20, .24, .6), oct8(.2, .19, .23, .6), oct8(.86, .19, .23, .6)], mat='night').moved(rot((1, 0, 0), 90), c); g.name = 'grip'; deco(g, *[seam([(-1.45, z), (-.7, z+.12)], ax=(1, 2), line=1.5) for z in np.arange(-.8, .9, .22)]); o.append(g)
    ex = lambda n, P, h, b, **k: (lambda q: (setattr(q, 'name', n), q)[1])(extrude(n, P, h, b, **k).moved(yz, c))
    o.append(ex('pommel', [(-.26, -.95), (.26, -.95), (.34, -1.22), (.12, -1.62), (-.20, -1.50), (-.34, -1.18)], .22, .10, mat='cobalt', edge='sky'))
    o.append(ex('guard', [(-1.62, 1.62), (-1.20, 1.10), (-.42, .82), (.42, .82), (.95, .98), (1.22, 1.30), (.70, 1.24), (.46, 1.34), (.40, 1.95), (.16, 2.10), (-.22, 2.10), (-.52, 1.95), (-.62, 1.38), (-1.05, 1.42)], .24, .12, mat='cobalt', edge='sky'))
    o.append(ex('emitter', [(-.40, 1.02), (.30, 1.02), (.26, 1.72), (-.34, 1.72)], .29, .06, mat='nplate', edge='cream'))
    if on:
        z0 = 1.95; bl = [(-.46, z0), (.30, z0), (.32, z0+L*.86), (-.42, z0+L), (-.50, z0+L*.93)]; b = ex('blade', bl, .10, .09, mat='beam'); y, z = c[1], c[2]
        sh = lambda P: [(a+y, q+z) for a, q in P]; deco(b, patch(sh([(-.30, z0-1), (.18, z0-1), (.20, z0+L*.84), (-.33, z0+L*.945)]), 'beam2', ax=(1, 2), line=0), patch(sh([(-.19, z0-1), (.06, z0-1), (.08, z0+L*.80), (-.22, z0+L*.89)]), 'beam3', ax=(1, 2), line=0)); o.append(b)
    return [put(x, 'haR') for x in o]
def cape(top, sweep, L, folds=5, amp=.55, spread=2.6, seed=0., curl=.8, back=(0, .4, -1), n=61, m=30, bone='chest', edge=.30, fan=None):
    """Half-cape. top: points in chest space, from the clasp over the left shoulder to the middle of the back. sweep: list of directions the cloth runs in, from top to hem."""
    T = np.array(top, float); u = np.linspace(0, 1, n); lt = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(T, axis=0), axis=1))]); t = _spl(lt/lt[-1], T, u); D = nrm(np.array(sweep, float)); v = np.linspace(0, 1, m); d = nrm(_spl(np.linspace(0, 1, len(D)), D, v)); run = np.concatenate([[np.zeros(3)], np.cumsum(d[1:]*L/(m-1), 0)])
    side = nrm(T[-1]-T[0]); fan = side if fan is None else nrm(fan); P = np.zeros((m, n, 3)); bk = nrm(back); ph = 2*np.pi*folds*(u+.05*np.sin(5*u+seed))+seed; wv = np.sin(ph)+.28*np.sin(2*ph+1.1); wx = np.cos(ph)
    for i, q in enumerate(v):
        g = q**.8; ln = 1+.10*np.sin(3.1*u+seed); P[i] = t+run[i]*ln[:, None]+fan*((u-.5)*spread*g)[:, None]+bk*(wv*amp*g*(1+.25*np.sin(3*q+u*4)))[:, None]+side*(wx*amp*.35*g)[:, None]+np.array((0, 1, 0))*(curl*g*g*np.sin(2.4*u+seed)*.4)[:, None]
    p = plate('cape', P[::1, ::1], th=0, ku=1, kv=1, mat='cloth', inner='lining', out=back); deco(p, band(edge, 'cream', line=1.8, lo=-1)); return put(p, bone)
def _spl(t, P, x): return PchipInterpolator(t, P, axis=0)(x)

def figure(P):
    """all parts of one picture"""
    o = head(P.get('lit', 5), P.get('eyes', 'set'))+torso(); L = hipplates()+leg()+pauldron()+arm(True); R = hipplates()+leg()+pauldron(True)+arm(False)+shardarm()
    hl = [put(x, 'ha') for x in hand(P.get('curlL', FIST), P.get('thumbL', TFIST), name='l')]; hr = [put(x, 'ha') for x in hand(P.get('curlR', GRIP), P.get('thumbR', TGRIP), giant=True, name='r')]
    for x in L+hl: x.bone += 'L'; x.name += '_L'; o.append(x)
    for x in R+hr: q = mirror(x, x.name+'_R'); q.bone = x.bone+'R'; o.append(q)
    if P.get('sword', True): o += sword(P.get('blade', 5.6))
    if P.get('cape'): o.append(cape(**P['cape']))
    if P.get('only'): o = [p for p in o if p.bone in P['only']]
    return o
CTOP = [(.95, 4.62, 1.35), (1.9, 4.85, .85), (2.5, 4.75, -.3), (1.8, 4.7, -1.45), (.4, 4.65, -1.95), (-1.3, 4.5, -1.95)]
CAPE0 = dict(top=CTOP, sweep=[(0, -1, -.2), (0, -1, -.1), (0, -1, 0)], L=9.5)
STAND = dict(handR=(-4.6, 10.6, 1.0), elbowR=(-.5, 0, -1), handL=(4.5, 10.9, .8), elbowL=(.5, 0, -1), footR=(-1.75, ANK, 0), toeR=(-14, 0), footL=(1.75, ANK, 0), toeL=(14, 0), palmR=((-.1, -1, .1), (-.2, .15, 1)))
POSES = dict(
    promise=dict(yaw=24, hips=(-6, 0, 4), chest=(-10, -4, -5), head=(18, 4, 2), pelvis=(-.35, 11.0, 0), footR=(-1.55, ANK, -.3), toeR=(-30, 0), footL=(2.35, ANK, 1.4), toeL=(26, 0), kneeL=(.45, 0, 1),
        handR=(-7.7, 17.9, 3.0), elbowR=(-.2, -1, -.35), palmR=((-.75, -.1, .65), (-.10, 1, .02)), handL=(4.35, 11.3, .4), elbowL=(1, .1, -.8), palmL=((-.55, -.75, .2), (.1, -.5, .9)), blade=5.8,
        cape=dict(top=CTOP, sweep=[(.35, -1, -.5), (.75, -.75, -.5), (1.0, -.35, -.4), (1.0, -.25, -.3)], L=9.5, spread=3.5)),
    low=dict(yaw=24, hips=(-12, 2, 6), chest=(2, 0, -3), head=(24, 6, -5), pelvis=(.35, 10.95, 0), footR=(-3.55, ANK, .2), toeR=(-46, 0), footL=(2.05, ANK, 1.2), toeL=(24, 0), kneeR=(-.45, 0, 1), kneeL=(.35, 0, 1),
        handR=(-7.15, 12.2, -.6), elbowR=(-.5, .5, -.6), twistR=42, palmR=((-.50, -.75, .15), (-.72, -.60, .36)), handL=(4.95, 12.5, 1.0), elbowL=(1, .1, -.7), palmL=((-.05, -.95, .25), (-.35, .2, .9)), blade=5.8,
        cape=dict(top=CTOP, sweep=[(.20, -1, -.5), (.45, -1, -.4), (.85, -.80, -.3), (1.0, -.42, -.2), (1, -.62, -.1)], L=12.5, spread=6.0, folds=4.6, amp=1.05, curl=2.2, back=(-.15, .55, -1))),
    guard=dict(yaw=58, hips=(-12, 4, 0), chest=(-22, 8, 3), head=(4, -2, 0), pelvis=(0, 9.7, 0), footR=(-1.6, ANK, 3.6), toeR=(-4, 0), footL=(1.8, ANK, -3.6), toeL=(38, 0), kneeL=(.6, 0, 1), kneeR=(-.1, 0, 1),
        handR=(-2.4, 15.8, 6.2), elbowR=(-1, -.7, -.2), palmR=((.15, -.35, .9), (.1, .62, .78)), handL=(5.2, 14.2, -2.2), elbowL=(.4, .2, -1), blade=5.8,
        cape=dict(top=CTOP, sweep=[(.1, -.9, -.8), (.1, -.35, -1), (.1, .05, -1), (.1, -.1, -1)], L=10, spread=3.4)))
MORE = dict(
    dash=dict(yaw=-60, hips=(-6, 12, 0), chest=(26, 22, 6), head=(2, 8, 0), pelvis=(0, 7.6, 0), footR=(-1.5, ANK, 5.8), toeR=(4, 0), footL=(1.5, ANK+.55, -7.2), toeL=(30, 34), kneeL=(.5, -.5, 1), kneeR=(-.1, .2, 1),
        handR=(-1.5, 14.2, 12), elbowR=(-.9, -.6, 0), twistR=-30, palmR=((-.1, -.80, .4), (.02, .02, 1)), handL=(5.6, 11.6, -4.0), elbowL=(.8, .5, -.6), palmL=((.25, -.3, -1), (.6, .5, .1)), blade=11.4,
        cape=dict(top=CTOP, sweep=[(.35, -.3, -1), (.25, .12, -1), (.1, .22, -1), (.1, -.05, -1), (.1, .12, -1)], L=14, spread=7.5, folds=2.4, amp=.70, curl=.6, back=(1, -.35, .1), fan=(-.1, 1, .15))),
    big=dict(yaw=14, hips=(-10, 4, 4), chest=(-14, 8, 8), head=(-20, 8, 4), pelvis=(.9, 9.7, 0), footR=(-3.4, ANK, 1.8), toeR=(-52, 0), footL=(3.6, ANK, -.8), toeL=(30, 0), kneeL=(.5, 0, 1), kneeR=(-.6, 0, 1),
        handR=(-8.2, 10.9, 4.9), elbowR=(-.6, .3, -1), twistR=34, palmR=((-.72, -.50, .50), (-.20, .93, .22)), handL=(5.6, 12.6, -.6), elbowL=(.8, .2, -.8), palmL=((.2, -.9, .1), (-.3, .2, .9)), blade=3.4, big=2.5,
        cape=dict(top=CTOP, sweep=[(.35, -1, -.6), (.75, -.8, -.5), (1.0, -.45, -.4), (1.0, -.2, -.3), (1, -.4, -.2)], L=10.5, spread=5.0, folds=4.2, amp=.95, curl=2.0, back=(-.15, .55, -1))),
    face=dict(yaw=0, chest=(16, 0, 4), head=(27, 7, 3), handR=(-7.4, 12.4, -.6), elbowR=(-.5, .5, -.6), handL=(4.95, 12.5, 1.0), elbowL=(1, .1, -.7), footR=(-1.7, ANK, 0), toeR=(-14, 0), footL=(1.7, ANK, 0), toeL=(14, 0)),
    side=dict(yaw=90, handR=(-4.0, 13, 1), elbowR=(-.5, .5, -.6), handL=(4.0, 13, 1.0), elbowL=(1, .1, -.7), footR=(-1.7, ANK, 0), toeR=(0, 0), footL=(1.7, ANK, 0), toeL=(0, 0), palmR=((0, -1, 0), (0, 0, 1)), twistR=0))
def cam(W, H, S, yaw=0, ey=6, at=(0, 11, 0), D=42, cx=None, cy=None): a = math.radians(yaw); return Cam((at[0]+D*math.sin(a), ey, at[2]+D*math.cos(a)), at, S, W, H, W/2 if cx is None else cx, H/2 if cy is None else cy)
def shot(P, c, ss=2, **k): return render(figure(P), bones(P), c, MATS, INK, ss=ss, **k)
def on(im, bg='#cfe7ea'): b = Image.new('RGBA', im.size, bg); b.alpha_composite(im); return b.convert('RGB')
def black(im): b = Image.new('RGBA', im.size, INK); b.putalpha(im.getchannel('A')); return b
def thumbs(out):
    """the three poses in black; the middle one was taken"""
    w = Image.new('RGB', (1800, 760), '#cfe7ea')
    for i, k in enumerate(POSES): w.paste(on(black(shot(POSES[k], cam(600, 760, 23, 0, ey=4, at=((-2, 13.5, 0), (-1.5, 12, 0), (3, 12, 0))[i], D=36, cy=400), ss=2, w_out=4))), (600*i, 0))
    w.save(out)
CORAL, PALE = '#FF4F7B', '#FFC0CD'
def flames(size, at, S, ln, T, ss=3, r=.92, blob=(.34, .10)):
    """Two flat layers of drawn flames that all start in one point. at = pixel, S = px per unit, ln = the way they run on the picture (y down), T = (angle to ln, length, half width) per tongue."""
    from PIL import ImageDraw
    ims = []; at = V(*at)*ss; base = math.atan2(ln[1], ln[0])
    for lay, (lk, wk) in enumerate(((1.0, 1.0), (.70, .66))):
        im = Image.new('L', (size[0]*ss, size[1]*ss), 0); d = ImageDraw.Draw(im); k = (r+blob[lay])*S*ss
        if r: d.ellipse((at[0]-k, at[1]-k, at[0]+k, at[1]+k), fill=255)
        for a, l, w in T:
            t = base+math.radians(a); dr = V(math.cos(t), math.sin(t)); pr = V(-dr[1], dr[0])*(1 if a > 0 else -1); l = l*S*ss; w = w*wk*S*ss; v = np.linspace(0, 1, 26)[:, None]; u = v*lk
            ce = at+dr*l*u+pr*(np.sin(u*np.pi)*l*.05)-pr*(u**3*l*.15); tg = nrm(np.gradient(ce, axis=0)); nn = np.stack([-tg[:, 1], tg[:, 0]], 1); wd = w*(1-v)**1.02*(1+.25*np.sin(v*3.2)); d.polygon([tuple(x) for x in np.concatenate([ce+nn*wd, (ce-nn*wd)[::-1]])], fill=255)
        m = np.asarray(im, np.float32); m = gaussian_filter(m, ss*S*.05) > 128; ims.append(Image.fromarray((m*255).astype(np.uint8)))
    o = Image.new('RGBA', size, (0, 0, 0, 0))
    for m, c_ in zip(ims, (CORAL, PALE)): o.alpha_composite(Image.merge('RGBA', [Image.new('L', size, v) for v in hexc(c_)]+[m.resize(size, Image.BOX)]))
    return o
CORE = (-1.0, -1.22, 0)
def aura(size, c, B, S, power=1.0, lean=(-.62, 1.0), big=1.0, T=None):
    """The aura of the star shard: every tongue starts in the core on the outer plate and runs with lean (y up)."""
    q = (B['faR'] @ np.array([*CORE, 1.0]))[:3]; at = c.xy(q)[0]; T = T or [(-70, 4.9, 1.15), (-34, 5.4, 1.25), (1, 6.9, 1.45), (33, 5.2, 1.15), (64, 3.2, .85)]
    return flames(size, at, S*big, nrm(V(lean[0], -lean[1])), [(a, l*power, w) for a, l, w in T])
INKL = '#A81F55'; LIGHT = dict(pearl='hl', graph='hl2', steel='hl', gap='hl3', cobalt='hl2', sky='hl', night='hl3', nplate='hl2', cream='hl')
def light(p):
    """the same part in hard light: white and coral faces, coral ink"""
    p.mat = LIGHT.get(p.mat, p.mat); p.gm = {g: LIGHT.get(m, m) for g, m in p.gm.items()}; p.decals = [(lambda S, f=f: (lambda st: (setattr(S, 'set', lambda m, x: st(m, LIGHT.get(x, x))), f(S), setattr(S, 'set', st)))(S.set)) for f in p.decals]; return p
def shot2(P, c, S, ss=2, power=1.0, lean=(-.62, 1.0), T=None, ground=None, **k):
    """the figure with the aura of the shard behind it. A grown arm is hard light and is drawn on top. ground: colour of a dark picture behind him, then he gets a thin pale outer line."""
    B = bones(P); big = P.get('big', 1); F = figure(P); up = ('faR', 'haR') if big > 1 else (); im = render([p for p in F if p.bone not in up], B, c, MATS, INK, ss=ss, **k); o = Image.new('RGBA', im.size, (0, 0, 0, 0))
    if ground: al = np.asarray(im.getchannel('A')) > 128; h = im.copy(); h.paste(ground, (0, 0, *im.size)); h.putalpha(Image.fromarray(np.uint8(np.clip(2.6-edt(~al), 0, 1)*255))); im, h = h, im; im.alpha_composite(h)
    o.alpha_composite(aura((c.W, c.H), c, B, S, power, lean, big=big, T=T)); o.alpha_composite(im)
    if up: o.alpha_composite(render([light(p) for p in F if p.bone in up], B, c, MATS, INKL, ss=ss, **k))
    return o
HERO = dict(S=35, W=900, H=930)
def hero_im(S=35, W=900, H=930, ss=3, aur=True): return shot2(POSES['low'], cam(W, H, S, 0, ey=4.5, at=(-1.6, 11.5, 0), D=36, cx=W*.5, cy=H*.5), S, ss=ss)
def b64(im, x, y, w=None):
    import base64, io; b = io.BytesIO(); im.save(b, 'PNG'); w = w or im.width; return f'<image href="data:image/png;base64,{base64.b64encode(b.getvalue()).decode()}" x="{x}" y="{y}" width="{w}" height="{w*im.height/im.width:.1f}"/>'
def panel(im, x, y, bg, wedge, under='', over=''):
    """a framed picture: flat ground, one lighter wedge, the figure"""
    w, h = im.size; i = f'p{int(x)}{int(y)}'; f = f'M{x},{y} h{w} v{h} h{-w} Z'
    return f'<clipPath id="{i}"><path d="{f}"/></clipPath><g clip-path="url(#{i})"><path d="{f}" fill="{bg}"/>{wedge}{under}{b64(im, x, y)}{over}</g><path d="{f}" fill="none" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>'
def stars(x, y, w, h, n, seed, col='#ffffff'):
    r = np.random.default_rng(seed); g = ''
    for i in range(n): a, b, q = x+w*r.random(), y+h*r.random(), (1.6, 2.2, 3.6)[int(r.random()**2.5*3)]; g += f'<path d="M{a:.1f},{b-q*1.5:.1f} L{a+q:.1f},{b:.1f} L{a:.1f},{b+q*1.5:.1f} L{a-q:.1f},{b:.1f}Z" fill="{col}" opacity="{.95 if q > 2 else .6}"/>'
    return g
def sheet_all(out):
    import kit; q = MORE; b = ''; g = kit.title; n = kit.note
    h = hero_im(**HERO); hx, hy = -14, 118
    b += g('HIGH FIVE', 64, 112, 92)+n('Five pilots, one blade. Hero machine with a beam sword. Concept sheet 3, not a game model.', 65, 148, 21)
    b += '<path d="M150,1020 Q470,985 800,1012 Q800,1046 470,1050 Q160,1048 150,1020 Z" fill="#8fb3bd"/>'+b64(h, hx, hy)
    # face
    x, y = 900, 212; f = shot(q['face'], cam(320, 372, 65, 0, ey=17, at=(-.1, 20.75, 0), D=30), ss=3, w_out=6, w_in=3.8, w_crease=2)
    b += g('THE LOOK', x-2, 196, 30)+panel(f, x, y, '#93b7d6', f'<path d="M{x},{y+372} L{x+320},{y+60} V{y+372} Z" fill="#a9c9e2"/>')
    # go big
    x = 1244; f = shot2(q['big'], cam(312, 372, 12.6, 0, ey=5, at=(-4.9, 13.4, 0), D=36), 12.6, ss=4, power=.62, lean=(-.15, 1), ground='#cfe0ff', w_out=4, w_in=2.3, w_crease=1.3)
    b += g('GO BIG: THE ARM', x-2, 196, 30)+panel(f, x, y, '#1b1d52', f'<path d="M{x},{y+300} Q{x+170},{y+210} {x+312},{y+236} V{y+372} H{x} Z" fill="#262a6e"/><path d="M{x},{y+300} Q{x+170},{y+210} {x+312},{y+236}" fill="none" stroke="#6f8fe8" stroke-width="3"/>'+stars(x, y, 312, 210, 26, 5))
    # black, small
    x = 1580; k = black(shot(POSES['low'], cam(900, 930, 35, 0, ey=4.5, at=(-1.6, 11.5, 0), D=36, cx=450, cy=465), ss=2)); bx = k.getbbox(); k = k.crop(bx); b += g('IN BLACK', x-2, 196, 30)+b64(k.resize((184, round(184*k.height/k.width)), Image.LANCZOS), x, y)
    c = h.crop(h.getbbox()); c = c.resize((round(c.width*64/c.height), 64), Image.LANCZOS); gr = c.convert('LA').convert('RGBA'); b += b64(c, x, 522)+b64(gr, x+66, 522)+n('64 px', x+132, 560, 19)
    for i, (e, t) in enumerate((('low', 'calm'), ('set', 'set'), ('wide', 'hit'))):
        m = shot(dict(q['face'], eyes=e, only=('head', 'neck'), head=((12, 4, 0), (12, 8, 0), (20, 14, 9))[i]), cam(56, 62, 16, 0, ey=17, at=(.1, 20.55, 0), D=30), ss=5, w_out=3, w_in=1.8, w_crease=1); b += panel(m, x+2+i*62, 424, '#a9c9e2', '').replace('stroke-width="6"', 'stroke-width="4"')+n(t, x+30+i*62, 506, 17, 'middle')
    # the rule
    x, y = 900, 634; b += g('FIVE LAMPS, LONG BLADE', x-2, y, 30)
    sl = lambda u, v, w, l: f'M{u+l*.30:.1f},{v} h{w} l{-l*.30:.1f},{l} h{-w} Z'
    for i, (c, t) in enumerate(zip(LAMPS, ('THROW', 'SPECIAL', 'HEAVY', 'AIR', 'QUICK'))):
        u = x+4+i*80; v = y+14; b += f'<path d="{sl(u+8, v, 14, 14)}" fill="#1b1734" stroke="{INK}" stroke-width="5" stroke-linejoin="round"/><path d="{sl(u+33, v, 14, 42)}" fill="{c}" stroke="{INK}" stroke-width="5" stroke-linejoin="round"/><path d="{sl(u+40, v+8, 5, 18)}" fill="#fff"/>'+n(t, u+34, v+66, 16, 'middle')
    for r, (l, bl) in enumerate(((2, 5.8), (5, 11.4))):
        hd = shot(dict(q['side'], only=('head',), lit=l, head=(0, 0, 0), chest=(0, 0, 0)), cam(150, 124, 17.5, 0, ey=20, at=(-1.9, 22.0, 0), D=36), ss=4, w_out=4, w_in=2.2, w_crease=1.2); sw = shot(dict(q['side'], only=('haR',), blade=bl), cam(300, 124, 14.6, 0, ey=13, at=(5.6, 12.4, 0), D=36, cx=112), ss=4, w_out=4, w_in=2.2, w_crease=1.2); yy = y+92+r*112; b += b64(hd, x-14, yy)+b64(sw, x+122, yy+2)
    b += n('Every kind of attack lights its own lamp.', x, y+346, 21)+n('All five: the next swing is twice as long.', x, y+374, 21)
    # second pose
    x, y = 1330, 652; W, H = 430, 330; f = shot2(q['dash'], cam(W, H, 11.8, 0, ey=6, at=(-7.3, 11.2, 0), D=74), 11.8, ss=4, power=.9, lean=(1, .75), w_out=4, w_in=2.2, w_crease=1.2)
    st = ''.join(f'<path d="M{x+232+i*6},{y+74+i*9} L{x+W+10},{y+52+i*12} v6 Z" fill="{c}"/>' for i, c in enumerate(LAMPS[::-1]))
    sky = f'<circle cx="{x+118}" cy="{y+236}" r="150" fill="#d6e6ee"/><path d="M{x+118},{y+86} A150,150 0 0 1 {x+118},{y+386} A210,210 0 0 0 {x+118},{y+86}" fill="#b4cfde"/><ellipse cx="{x+118}" cy="{y+230}" rx="262" ry="46" fill="none" stroke="#e8f3f6" stroke-width="9" transform="rotate(-14 {x+118} {y+230})"/><ellipse cx="{x+118}" cy="{y+230}" rx="292" ry="56" fill="none" stroke="#e8f3f6" stroke-width="3" transform="rotate(-14 {x+118} {y+230})"/><path d="M{x},{y+290} h{W} v60 h{-W} Z" fill="#a9c6d2"/><path d="M{x},{y+288} h{W} v5 h{-W} Z" fill="#f2fafb"/>'
    b += g('SWORD HAND', x-2, 634, 30)+panel(f, x, y, '#c4dbe6', sky, under=st)
    b += kit.swatches([('#2F55DE', 'Cobalt'), ('#30346E', 'Night'), ('#263A9E', 'Mantle'), ('#F6F0E4', 'Pearl'), ('#5D5876', 'Graphite'), ('#FF4F7B', 'Coral')], 900, 1030, 70, 22)
    b += ''.join(f'<path d="{sl(1500+i*52, 1027, 18, 60)}" fill="{c}" stroke="{INK}" stroke-width="6" stroke-linejoin="round"/>' for i, c in enumerate(LAMPS))+n('The five lamps', 1500+122, 1116, 21, 'middle')
    b += n('The right forearm is older than the rest of him. The shard chose it.', 64, 1082, 21)+n('The visor never opens. The light behind it does the talking.', 64, 1108, 21)
    kit.sheet(out, b, floor=985)
def hero(out, S=36, W=900, H=1000, **k): im = shot2(POSES['low'], cam(W, H, S, 0, ey=4.5, at=(-1.6, 11.5, 0), D=36, cy=H*.53), S, ss=3, **k); on(im).save(out); return im
def crops(P, L, out, c0=None):
    """enlarged looks at places given in units: (x, y, z, scale)"""
    w = Image.new('RGB', (1000*min(2, len(L)), 900*((len(L)+1)//2)))
    for i, (x, y, z, S) in enumerate(L): im = shot(P, Cam((-1.6+0, 4.5, 36), (x, y, z), S, 1000, 900, 500, 450), ss=2, w_out=7, w_in=4.4, w_crease=2.4); w.paste(on(im), (1000*(i % 2), 900*(i//2)))
    w.save(out)
def turn(out):
    w = Image.new('RGB', (2000, 1000), '#cfe7ea')
    for i, y in enumerate((0, -35, -90, 180)): im = shot(dict(STAND, blade=4.5, cape=CAPE0 if i > 1 else None), cam(500, 1000, 40, y), ss=2); w.paste(on(im), (500*i, 0))
    w.save(out)
if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True); os.makedirs(SCR, exist_ok=True); a = sys.argv[1] if len(sys.argv) > 1 else 'sheet'
    if a == 'thumbs': thumbs(os.path.join(OUT, 'high_five_thumbs.png'))
    if a == 'hero': hero(os.path.join(SCR, 'hf_hero.png'))
    if a == 'crops': crops(POSES['low'], [(-.6, 20.5, 1, 130), (-6.5, 12.5, 1, 130), (3.6, 11.5, 1, 115), (.5, 5.5, 1, 80)], os.path.join(SCR, 'hf_crops.png'))
    if a == 'poses':
        w = Image.new('RGB', (1900, 1500), '#cfe7ea'); q = MORE
        w.paste(on(shot2(q['dash'], cam(1100, 750, 24, 0, ey=5, at=(-2.5, 9, 0), D=36), 24, ss=2, power=1.3, lean=(1, .35), w_out=5, w_in=3)), (0, 0)); w.paste(on(shot2(q['big'], cam(800, 750, 24, 0, ey=5, at=(-3, 11, 0), D=36), 24, ss=2, power=1.1, w_out=5, w_in=3)), (1100, 0))
        w.paste(on(shot(q['face'], cam(800, 750, 118, 0, ey=17, at=(.3, 20.4, 0), D=30), ss=2, w_out=7, w_in=4.4, w_crease=2.4)), (0, 750)); w.paste(on(shot(dict(q['side'], only=('head',), lit=2), cam(500, 750, 60, 0, ey=20, at=(0, 21.5, 0), D=36), ss=2)), (800, 750)); w.paste(on(shot(dict(q['side'], only=('haR', 'faR'), blade=5.8), cam(600, 750, 40, 0, ey=13, at=(6, 13, 0), D=36), ss=2)), (1300, 750))
        w.save(os.path.join(SCR, 'hf_poses.png'))
    if a == 'sheet': sheet_all(os.path.join(OUT, 'high_five.png'))
    if a == 'figure': im = shot2(POSES['low'], cam(1080, 1080, 40, 0, ey=4.5, at=(-1.6, 11.5, 0), D=36), 40, ss=3); im.crop((82, 80, 988, 1056)).save(os.path.join(OUT, 'high_five_figure.png'))
    if a == 'cast':
        w = Image.new('RGB', (1500, 700), '#cfe7ea'); x = 30
        for k in ('skip', 'humph', 'high_five', 'qualm'):
            f = os.path.join(OUT, k+'_figure.png')
            if not os.path.exists(f): continue
            i = Image.open(f).convert('RGBA'); i = i.crop(i.getbbox()); j = i.resize((round(i.width*.55), round(i.height*.55)), Image.LANCZOS); w.paste(j, (x, 560-j.height), j); t = i.resize((round(i.width*64/i.height), 64), Image.LANCZOS); w.paste(t, (x, 600), t); t = t.convert('LA').convert('RGBA'); w.paste(t, (x+100, 600), t); x += j.width+20
        w.save(os.path.join(SCR, 'hf_cast.png'))
    if a == 'look':
        w = Image.new('RGB', (1900, 1000)); P = POSES['low']
        w.paste(on(shot(P, Cam((-1.6, 4.5, 36), (3.6, 15, 1), 105, 900, 1000, 450, 500), ss=2, w_out=7, w_in=4.4, w_crease=2.4)), (0, 0)); w.paste(on(shot(P, Cam((-1.6, 4.5, 36), (-1.2, 2.2, 1), 105, 1000, 500, 500, 250), ss=2, w_out=7, w_in=4.4, w_crease=2.4)), (900, 0)); w.paste(on(shot(MORE['dash'], cam(1000, 500, 26, 0, ey=5, at=(3.3, 14, 0), D=36), ss=2, w_out=5, w_in=3)), (900, 500)); w.save(os.path.join(SCR, 'hf_look.png'))
    if a == 'arm':   # the changed forearm, close
        P = POSES['low']; f = lambda P, c, S: on(shot2(P, c, S, ss=2, w_out=7, w_in=4.4, w_crease=2.4)); w = Image.new('RGB', (1900, 950)); w.paste(f(P, Cam((-1.6, 4.5, 36), (-6.3, 12.9, 1), 105, 1000, 950, 500, 475), 105), (0, 0)); w.paste(f(MORE['dash'], Cam((-7.3, 6, 36), (-9, 13.6, 4), 90, 900, 475, 450, 238), 90), (1000, 0)); w.paste(f(MORE['big'], Cam((-4.9, 5, 36), (-6, 13, 3), 34, 900, 475, 450, 238), 34), (1000, 475)); w.save(os.path.join(SCR, 'hf_arm.png'))
    if a == 'crest':
        w = Image.new('RGB', (1800, 700))
        for i, l in enumerate((5, 2)): w.paste(on(shot(dict(MORE['side'], only=('head',), lit=l, head=(0, 0, 0), chest=(0, 0, 0)), cam(600, 700, 85, 0, ey=20, at=(-1.9, 22.2, 0), D=36), ss=2, w_out=6, w_in=4, w_crease=2)), (600*i, 0))
        w.paste(on(shot(dict(POSES['low'], only=('head', 'neck')), cam(600, 700, 85, 0, ey=4.5, at=(-1.2, 22.2, 0), D=36), ss=2, w_out=6, w_in=4, w_crease=2)), (1200, 0)); w.save(os.path.join(SCR, 'hf_crest.png'))
    if a == 'turn': turn(os.path.join(SCR, 'hf_turn.png'))

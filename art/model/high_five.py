"""HIGH FIVE as a game model. The body is the one of the approved drawing (art/concepts/v3/high_five.py), measure for measure, built with the shared modeller.
python3 art/model/build.py high_five     writes game/data/fighters/high_five/model.json and model.bin
Bones: local y up to the parent joint, z front, x his left. 1 unit = 0.0787 game units: the tip of the crest is at 2.0. near = his right side, the shard arm."""
import math
import numpy as np
from modeller import *

ID, SCALE = 'high_five', .0787
LAMPS = ['#ff4a3d', '#ffbe2e', '#3fd07a', '#37b4ff', '#ff86c8']       # throw, special, heavy, air, quick
# lit, shade, deep, light, line; th / dth = where the light ends and the deep shade begins; gloss 1 plate (window), 2 pearl (window also in the shade), 3 glass; flat = light of its own
M = lambda lit, shade, deep, hi=None, line=None, **k: dict(dict(c=[lit, shade, deep, hi or lit, line or deep], th=.30, dth=-.35, gloss=0, flat=0, own=0), **k)
MATS = dict(
    cobalt=M('#2F55DE', '#1D329C', '#131F63', '#9DB4FF', '#101848', gloss=1), sky=M('#7E9BF7', '#4A61C8', '#2A3A8C', '#E3EAFF', '#1d2a70', gloss=1),
    night=M('#3D4384', '#272859', '#1B193F', '#6C73B6', '#100d26', th=.34), nplate=M('#30346E', '#1F1F4C', '#141230', '#7C86CF', '#0e0b22', gloss=1),
    cream=M('#F6F0E4', '#C6BBCF', '#8D82A8', '#FFFFFF', '#5b4f78'), pearl=M('#F6F0E4', '#C6BBCF', '#8D82A8', '#FFFFFF', '#5b4f78', gloss=2, th=.25), steel=M('#C3C8E4', '#7E82AE', '#474873', '#FFFFFF', '#2a2850', gloss=1), gap=M('#1B1734', '#151129', '#110d22', '#2d2850', '#0b0818'),
    graph=M('#5D5876', '#393350', '#211A36', '#A7A2C2', '#150f26'), coral=M('#FF4F7B', '#C42B65', '#84194B', '#FFC3D0', '#5e1038'), cloth=M('#263A9E', '#1A2468', '#121640', '#4b63c8', '#0d1030', th=.22), lining=M('#F7587F', '#C93566', '#8A1F50', '#FFB3C4', '#5e1038', th=.36, dth=-.02, own=1),
    glass=M('#5871D6', '#28307A', '#120F30', '#FFFFFF', '#0a0820', gloss=3), off=M('#23234f', '#1b1a40', '#131130', '#4a4f8e', '#0d0a20'),
    # light of its own: one tone, the second colour is the ink round it
    cry1=M(*['#FF7D9E']*3, line='#8C1747', flat=1), cry2=M(*['#FFA3BA']*3, line='#8C1747', flat=1), cry3=M(*['#E63E6C']*3, line='#8C1747', flat=1), beam=M(*['#FF4F7B']*3, line='#8C1747', flat=1), beam2=M(*['#FFB3C4']*3, line='#8C1747', flat=1), beam3=M(*['#FFFDF6']*3, line='#8C1747', flat=1),
    eye=M(*['#FFF6DC']*3, line='#1d1230', flat=1), glow=M(*['#FF7D98']*3, line='#1d1230', flat=1),
    **{f'lamp{i}': M(c, '#1B1734', '#30346E', '#FFFFFF', '#120d28', flat=2) for i, c in enumerate(LAMPS)})     # lamp: lit, dark slot, plate round it, core
ARM = ['pearl', 'graph', 'steel', 'gap', 'cobalt', 'sky', 'night', 'nplate', 'cream']        # the same materials again for everything that turns into hard light when he goes big
MATS.update({m+'_a': MATS[m] for m in ARM})
HARD = dict(hl=M('#FFFAF6', '#FFC9D5', '#FF9DB4', '#FFFFFF', '#E0447A', gloss=1, th=.25), hl2=M('#FFB9CA', '#FF7F9F', '#F0557F', '#FFFFFF', '#B52A60', gloss=1), hl3=M('#FF7496', '#E8436F', '#C42B65', '#FFC3D0', '#8C1747'))
HARD_OF = dict(pearl='hl', graph='hl2', steel='hl', gap='hl3', cobalt='hl2', sky='hl', night='hl3', nplate='hl2', cream='hl'); HARD_INK = '#A81F55'

# ---------- skeleton ----------
L_TH, L_SH, L_UA, L_FA, ANK = 5.05, 5.0, 3.55, 3.35, 1.35; HS = dict(n=1.15, f=1.08); HEAD = 1.07
FIN = [(.44, .64, .44, .36), (.15, .70, .48, .38), (-.15, .66, .45, .36), (-.43, .52, .36, .31)]; THUMB = (.62, .50, .40)
SWORD = V(.52, -1.12, 0); GUARD = 1.95; BLADE = 5.8          # middle of the hilt in the hand (mirrored side), start and length of the blade
def bones():
    hip = ANK+L_TH+L_SH; ch = hip+2.5; o = []
    b = lambda name, parent, pos, **k: o.append(dict(name=name, parent=parent, pos=list(pos), **k))
    b('pelvis', None, (0, hip, 0)); b('chest', 'pelvis', (0, ch, 0), via=dict(at=[0, 1.15, 0], up=1.35, tip=[0, 0, 0])); b('head', 'chest', (0, ch+5.40, .02), via=dict(at=[0, 4.55, -.1], up=.85, tip=[0, 0, .12]))
    b('waist', 'pelvis', (0, hip+1.15, 0), mix=dict(a='pelvis', b='chest', y=.5, z=.5)); b('neck', 'chest', (0, ch+4.55, -.1), mix=dict(a='chest', b='head', y=.5, z=.5))
    for s, x in (('n', -1), ('f', 1)):
        sh = V(x*2.72, ch+3.75, -.15); el = sh-V(0, L_UA, 0); wr = el-V(0, L_FA, 0); hj = V(x*1.10, hip, 0)
        b('uarm_'+s, 'chest', sh); b('farm_'+s, 'uarm_'+s, el); b('hand_'+s, 'farm_'+s, wr, **(dict(holds='blade') if s == 'n' else {}))
        b('thigh_'+s, 'pelvis', hj); b('shin_'+s, 'thigh_'+s, hj-V(0, L_TH, 0)); b('foot_'+s, 'shin_'+s, hj-V(0, L_TH+L_SH, 0))
        b('shoulder_'+s, 'chest', sh, mix=dict(a='chest', b='uarm_'+s, y=.45, z=0)); b('elbow_'+s, 'farm_'+s, el, mix=dict(a='uarm_'+s, b='farm_'+s, y=.5, z=.5)); b('knee_'+s, 'shin_'+s, hj-V(0, L_TH, 0), mix=dict(a='thigh_'+s, b='shin_'+s, y=.5, z=.5))
        b('hip_'+s, 'pelvis', hj, mix=dict(a='pelvis', b='thigh_'+s, y=.55, z=.4)); b('roll_'+s, 'farm_'+s, el, twist=.5)
        if s == 'n': b('ring_n', 'farm_n', el, twist=.5, steady=True)
        k = HS[s]
        for i, (z, *ln) in enumerate(FIN):
            p = wr+V(x*.02, -1.12, z)*k; par = 'hand_'+s
            for q, l in enumerate(ln): n = f'f{i}{q}_{s}'; b(n, par, p, finger=[s, i, q]); p = p-V(0, l*k, 0); par = n
        p = wr+V(-x*.06, -.28, .42)*k; par = 'hand_'+s
        for q, l in enumerate(THUMB): n = f't{q}_{s}'; b(n, par, p, finger=[s, 4, q]); p = p-V(0, l*k, 0); par = n
        if s == 'n': g = wr+(SWORD+V(0, 0, GUARD))*k; b('blade', 'hand_n', g); b('blade_tip', 'blade', g+V(0, 0, BLADE*k), slide=[0, 0, 1])
    b('crest', 'head', V(0, ch+5.40, .02)+V(0, 2.4, 1.0)*HEAD); return o

# ---------- hands: per finger three bends; thumb: (forward, across the palm, twist), bend 2, bend 3; spread of the fingers ----------
HANDS = dict(
    fist=([(80, 92, 66), (82, 92, 66), (84, 92, 66), (86, 92, 66)], ((36, 34, -60), 52, 42), (6, 2, -3, -8)),
    grip=([(66, 78, 62), (70, 80, 62), (74, 80, 62), (78, 82, 62)], ((14, 46, -18), 40, 42), (6, 2, -3, -8)),
    open=([(12, 14, 10), (8, 12, 8), (12, 16, 10), (18, 22, 14)], ((48, 6, -20), 12, 10), (16, 5, -7, -19)),
    flat=([(-4, 3, 2), (-5, 3, 2), (-4, 3, 2), (-2, 4, 3)], ((16, 20, -30), 14, 12), (3, 1, -1, -3)),
    point=([(2, 5, 4), (78, 92, 66), (82, 92, 66), (86, 92, 66)], ((30, 38, -56), 48, 40), (4, 2, -3, -8)),
    relaxed=([(24, 30, 18), (32, 36, 22), (40, 42, 26), (48, 46, 28)], ((26, 22, -30), 22, 18), (7, 2, -3, -9)))
def hands():
    """shape -> 15 rotations (3x3, near side) of the joints, each seen from the bone before it. The far side is the mirror image."""
    out = {}
    for k, (curl, ((fw, ac, tw), b2, b3), sp) in HANDS.items():
        R = []
        for i in range(4): R += [rot((1, 0, 0), sp[i]) @ rot((0, 0, 1), -curl[i][0]), rot((0, 0, 1), -curl[i][1]), rot((0, 0, 1), -curl[i][2])]
        R += [rot((1, 0, 0), -fw) @ rot((0, 0, 1), -ac) @ rot((0, 1, 0), tw), rot((0, 0, 1), -b2), rot((0, 0, 1), -b3)]
        X = np.diag([-1., 1, 1]); out[k] = [[round(float(v), 5) for v in (X @ r @ X).T.reshape(-1)] for r in R]     # columns, as Godot reads them
    return out

# ---------- body: from the drawing ----------
def sym(rows):
    """rows given from the middle to his left -> full rows from his right to his left"""
    return [[(-x, y, z) for x, y, z in r[:0:-1]]+list(r) for r in rows]
def head():
    o = []; front = lambda l: l[:, 2] > 0
    o.append(put(loft('shell', [keel(.12, .60, .62, .55), keel(.7, .90, .92, 1.0), keel(1.4, 1.06, 1.12, 1.28), keel(2.05, 1.09, 1.18, 1.38), keel(2.55, .92, .98, 1.22), keel(2.92, .45, .45, .62)], mat='cobalt', seg=6, bulge=.05, sharp=[0, 2, 4, 6]), 'head'))
    g = plate('visor', sym([[(0, 2.05, 1.40), (.60, 2.05, 1.14), (1.02, 2.0, .5)], [(0, 1.35, 1.50), (.64, 1.38, 1.20), (1.06, 1.4, .5)], [(0, .70, 1.40), (.52, .72, 1.12), (.88, .75, .5)], [(0, .08, 1.10), (.26, .1, .9), (.42, .12, .5)]]), th=.05, sharpc=[2], mat='glass', inner='glass')
    # the eyes are drawn by the shader (FACE), so that they can change: this is the glass they shine through. The free numbers are x and y of the head
    g.a[:, 6:8] = g.v[:, :2]; g.m[g.g < 2] = 'visor'; o.append(put(g, 'head', 'face'))
    o.append(put(deco(plate('brow', sym([[(0, 3.00, .70), (.40, 2.90, .55), (.84, 2.66, -.1)], [(0, 2.40, 1.42), (.60, 2.44, 1.10), (1.12, 2.42, .10)], [(0, 1.42, 1.66), (.70, 1.80, 1.26), (1.24, 2.02, .12)]]), th=.13, sharpc=[2], sharpr=[1], mat='cobalt', rim='sky'), seam([(-.95, 2.28), (-.30, 2.10), (-.16, 2.7)], where=front), seam([(.95, 2.28), (.30, 2.10), (.16, 2.7)], where=front)), 'head'))
    ch = plate('cheekL', [[(1.22, 1.72, -.55), (1.25, 1.66, .05), (1.17, 1.56, .60)], [(1.16, 1.0, -.5), (1.18, .95, .2), (.98, .92, .98)], [(.86, .30, -.3), (.90, .28, .45), (.62, .36, 1.22)], [(.30, -.16, .0), (.30, -.20, .6), (.0, -.10, 1.36)]], th=.15, sharpc=[1], mat='cobalt', rim='cream', away=(0, .8, 0))
    deco(ch, seam([(-.1, 1.02), (.98, .62)], ax=(2, 1)), patch([(.20, .62), (.72, .46), (.70, .36), (.20, .50)], 'off', ax=(2, 1)), patch([(.22, .40), (.70, .26), (.68, .17), (.22, .29)], 'off', ax=(2, 1))); o += [put(ch, 'head'), put(mirror(ch, 'cheekR'), 'head')]
    hub = rename(extrude('hubL', [(.40, -.10), (.26, .30), (-.20, .42), (-1.02, .66), (-.62, .10), (-.42, -.34), (.10, -.42)], .16, .10, mat='nplate', core='nplate', edge='sky').moved(rot((0, 1, 0), -90), (1.20, 1.80, -.08)), 'hubL')
    deco(hub, patch([(.20, 1.70), (.08, 1.96), (-.20, 1.96), (-.32, 1.70), (-.18, 1.56), (.08, 1.56)], 'coral', ax=(2, 1), where=lambda l: l[:, 0] > 1.3, ink=True)); o += [put(hub, 'head'), put(mirror(hub, 'hubR'), 'head')]
    # the crest: one blade that rises from the brow like a plume, five lamps in one line along it
    top = [(-1.80, 1.50), (-1.46, 2.62), (-.62, 3.62), (1.75, 4.70), (3.95, 5.82)]; low = [(2.75, 4.36), (1.90, 3.42), (1.40, 3.02), (1.25, 2.1), (0, 2.2), (-1.35, 1.65)]
    cr = rename(extrude('crest', top+low, .25, .19, mat='nplate', core='nplate', edge='cream', zf=lambda q: np.interp(q[:, 0], [-1.8, -.6, 1.5, 4.2], [.62, 1, .85, .35])).moved(rot((0, 1, 0), 90)), 'crest'); T = np.array(top[2:])
    t = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(T, axis=0), axis=1))]); at = lambda x: PchipInterpolator(t, T, axis=0)(x); dn = lambda x: nrm((lambda d: V(d[1], -d[0]))(at(x+.02)-at(x))); pt = lambda x, d, sh=0: tuple((at(x+sh)+dn(x+sh)*d)*(-1, 1))
    for i, c in enumerate((.26, .80, 1.34, 1.87, 2.38)): w, L = .165, .57; deco(cr, field([pt(c-w, .27), pt(c+w, .27), pt(c+w, .27+L, .12), pt(c-w, .27+L, .12)], f'lamp{i}', ax=(2, 1), margin=.072))
    o.append(put(cr, 'crest', 'lamps'))
    o = [x.moved(sc=(HEAD,)*3) for x in o]; o[-1] = o[-1].moved(t=-V(0, 2.4, 1.0)*HEAD)
    for k in range(3): o.append(put(loft(f'neck{k}', [oct8(-.17+k*.34, .72-.03*k, .74-.03*k, .6), oct8(-.03+k*.34, .82-.03*k, .84-.03*k, .6), oct8(.05+k*.34, .82-.03*k, .84-.03*k, .6), oct8(.17+k*.34, .72-.03*k, .74-.03*k, .6)], hard=[1, 2], mat='night'), 'neck'))
    return o
def gapring(y, w): return stripe(y-w, y+w, 'gap', of='y')
def piston(name, a, b, r, r2, k, bone, m='graph'):
    """cylinder from a to the share k of the way to b, then a bright rod"""
    a, b = V(*a), V(*b); L = np.linalg.norm(b-a); R = frame(a-b, (0, 0, 1)); q = lambda y, w: oct8(y, w, w, .6); o = [loft(name+'c', [q(0, r*.8), q(-.06, r), q(-L*k+.16, r), q(-L*k+.16, r*1.18), q(-L*k, r*1.18), q(-L*k-.02, r*.7)], hard=[1, 2, 3, 4], mat=m), loft(name+'r', [q(-L*k, r2), q(-L, r2)], mat='steel'), loft(name+'e', [q(-L+.12, r*.95), q(-L-.12, r*.95)], mat=m)]
    return [put(rename(p.moved(R, a), p.name), bone) for p in o]
def bend(p, other, y0, y1):
    """dark joint part: its end between the local heights y0 and y1 goes over to another bone"""
    p.skin = (other, y0, y1); return p
def torso():
    o = [put(loft('ribs', [keel(-.35, 1.32, .95, .9), keel(1.4, 1.95, 1.2, 1.2), keel(3.3, 2.35, 1.2, 1.35), keel(4.4, 1.5, .85, 1.0), keel(4.9, .7, .6, .7)], mat='night'), 'chest')]; front = lambda l: l[:, 2] > .3
    bp = plate('breast', sym([[(0, 4.00, 1.42), (1.22, 4.55, 1.12), (2.10, 4.55, .45)], [(0, 3.15, 2.05), (1.52, 3.55, 1.68), (2.52, 3.55, .50)], [(0, 1.95, 2.28), (1.42, 2.45, 1.86), (2.44, 2.65, .50)], [(0, .92, 1.98), (1.10, 1.55, 1.58), (2.10, 1.95, .50)]]), th=.16, sharpc=[1, 2, 3], sharpr=[1], mat='cobalt', rim='sky')
    deco(bp, seam([(-2.3, 3.0), (-1.5, 2.15), (-1.28, 1.7)], where=lambda l: l[:, 2] > .4), patch([(1.52, 4.62), (2.30, 4.62), (-1.05, .9), (-1.75, 1.2)], 'cream', where=front), patch([(1.80, 4.62), (2.02, 4.62), (-1.28, .9), (-1.52, 1.05)], 'coral', where=front, line=1.2), band(.17, 'cream'), patch([(-.40, 3.62), (-1.32, 3.98), (-1.22, 3.78), (-.44, 3.44)], 'off', where=front)); o.append(put(bp, 'chest'))
    o.append(put(rename(extrude('clasp', [(-.42, .0), (-.20, .40), (.24, .34), (.44, -.04), (.18, -.40), (-.24, -.34)], .14, .10, mat='coral', core='coral', edge='cream').moved(frame((0, .8, .5), (.35, -.2, 1)), (1.42, 4.35, 1.30)), 'clasp'), 'chest'))
    o.append(put(deco(plate('placard', sym([[(0, 1.75, 1.78), (.95, 1.85, 1.50), (1.95, 2.1, .48)], [(0, .70, 1.74), (.92, .95, 1.42), (1.82, 1.2, .48)], [(0, -.42, 1.36), (.72, -.02, 1.12), (1.48, .25, .46)]]), th=.13, sharpc=[1, 2, 3], mat='nplate', rim='night'), band(.11, 'sky')), 'chest'))
    o.append(put(deco(plate('back', sym([[(0, 4.5, -1.1), (1.2, 4.6, -1.05), (2.15, 4.5, -.35)], [(0, 3.3, -1.75), (1.5, 3.5, -1.6), (2.5, 3.4, -.40)], [(0, 1.7, -1.55), (1.3, 1.8, -1.42), (2.15, 1.9, -.40)], [(0, .3, -1.1), (.9, .4, -1.0), (1.55, .5, -.38)]]), th=.15, sharpc=[1, 2, 3], mat='cobalt', out=(0, 0, -1)), band(.15, 'cream')), 'chest'))
    a = np.radians([12, 42, 75, 110, 145, 180, 215, 250, 285, 318, 348]); h = [.05, .42, .80, 1.05, 1.15, 1.18, 1.15, 1.05, .80, .42, .05]
    o.append(put(deco(plate('collar', [[(1.42*math.sin(t), 4.98+.62*k-.75*max(0, math.cos(t)), 1.32*math.cos(t)-.08) for t, k in zip(a, h)], [(1.36*math.sin(t), 4.62-.42*max(0, math.cos(t)), 1.32*math.cos(t)-.08) for t in a], [(1.75*math.sin(t), 4.32-.42*max(0, math.cos(t)), 1.48*math.cos(t)-.1) for t in a]], th=.12, sharpr=[1], mat='cobalt', rim='cream', away=(0, 4.4, 0)), band(.16, 'cream')), 'chest'))
    # waist: three overlapping hoops over the suit
    o.append(bend(put(loft('belly', [keel(-.2, 1.20, .86, .8), keel(1.5, 1.20, .86, .8)], mat='night'), 'waist'), 'chest', .9, 1.5))
    for s in (1, -1): o += piston(f'pwaist{s}', (s*1.06, 2.05, .80), (s*1.20, -.25, .86), .14, .075, .50, 'waist')
    for k in range(3): y = .98-.44*k; o.append(put(loft(f'hoop{k}', [keel(y+.36, 1.16+.03*k, .92+.03*k, .84), keel(y, 1.30+.03*k, 1.05+.03*k, .92), keel(y-.07, 1.27+.03*k, 1.02+.03*k, .9)], hard=[1], mat='nplate', sharp=[0, 1, 2, 3, 5, 6, 7]), 'waist'))
    # hips, belt, buckle
    o.append(put(loft('hipblock', [keel(1.05, 1.32, .98, .9), keel(.3, 1.75, 1.02, 1.1), keel(-.5, 1.55, .92, 1.15), keel(-1.15, .55, .62, .7)], mat='night'), 'pelvis'))
    o.append(put(deco(loft('belt', [keel(.62, 1.70, 1.22, 1.16), keel(.68, 1.76, 1.28, 1.2), keel(1.12, 1.60, 1.20, 1.1), keel(1.18, 1.54, 1.14, 1.05)], hard=[1, 2], mat='cream', capmat='night'), seam([(-1.7, .90), (1.7, .90)], line=1.4)), 'pelvis'))
    bu = extrude('buckle', [(-.78, .92), (-.52, 1.30), (.52, 1.30), (.78, .92), (.40, .42), (0, .22), (-.40, .42)], .16, .10, mat='cobalt', core='cobalt', edge='sky').moved(t=(0, 0, 1.36)); o.append(put(deco(bu, patch([(-.42, 1.0), (.42, 1.0), (.34, .80), (-.34, .80)], 'coral', where=lambda l: l[:, 2] > 1.4)), 'pelvis'))
    return o
def hipplates():
    """on the bones hip_n / hip_f: hip joint, half following the leg"""
    f = deco(plate('tasset', [[(-.78, 1.0, 1.10), (-.10, 1.02, 1.26), (.66, 1.0, 1.00)], [(-.86, .1, 1.36), (-.06, .0, 1.62), (.86, .1, 1.24)], [(-.66, -.85, 1.46), (.02, -1.0, 1.70), (.76, -.75, 1.36)], [(-.12, -1.52, 1.50), (.10, -1.72, 1.60), (.36, -1.42, 1.48)]], th=.14, sharpc=[1], mat='cobalt', rim='sky'), band(.14, 'cream'))
    h = deco(plate('hipside', [[(.88, 1.10, .62), (1.02, 1.12, -.05), (.88, 1.10, -.80)], [(1.20, .25, .74), (1.42, .15, -.10), (1.18, .2, -1.0)], [(1.24, -.85, .48), (1.52, -1.15, -.35), (1.26, -1.1, -1.25)], [(1.24, -1.75, -.25), (1.40, -2.35, -.85), (1.26, -2.2, -1.30)]], th=.14, sharpc=[1], sharpr=[1], mat='cobalt', rim='sky', away=(0, -.3, 0)), band(.14, 'cream'))
    b = deco(plate('hipback', [[(-.7, .9, -1.05), (.2, .95, -1.15), (.95, .9, -.8)], [(-.8, -.4, -1.35), (.2, -.5, -1.5), (1.1, -.4, -1.1)], [(-.4, -1.7, -1.3), (.2, -2.1, -1.4), (.7, -1.6, -1.15)]], th=.12, sharpc=[1], mat='cobalt', out=(0, 0, -1)), band(.13, 'cream')); return [put(x, 'hip') for x in (f, h, b)]
def leg():
    th = loft('thigh', [oct8(.35, .88, .92, .6, cx=.06), oct8(-1.1, .98, 1.04, .6, cx=.05), oct8(-2.9, .84, .92, .6), oct8(-4.7, .60, .68, .6)], mat='night', bulge=.06, sharp=[0, 2, 4, 6]); front = lambda l: l[:, 2] > 0
    deco(th, *[gapring(y, .075) for y in (-.55, -4.05, -4.45)], seam([(.0, -.6), (.0, -4.05)], ax=(0, 1), line=1.5, where=front), seam([(-.2, -.6), (-.2, -4.05)], ax=(2, 1), line=1.5)); o = [put(th, 'thigh')]+piston('pthigh', (-.98, -.85, .34), (-.70, -4.25, .34), .20, .105, .56, 'thigh')
    A = lambda y, r, dz=0, s=(-40, -4, 40, 84, 124): [(r*math.sin(math.radians(t)), y, r*1.10*math.cos(math.radians(t))+dz) for t in s]; J = lambda R, d: [(x, y+k, z) for (x, y, z), k in zip(R, d)]
    o.append(put(deco(plate('cuisse', [J(A(-1.15, 1.16), (-.30, .0, .10, .2, .2)), A(-2.6, 1.18), J(A(-3.75, .92), (.45, .0, -.35, -.1, .35))], th=.15, sharpc=[1, 2, 3], mat='cobalt', rim='sky', away=(0, -2.5, 0)), band(.13, 'cream')), 'thigh'))
    o.append(put(ball('kneeball', (0, 0, -.05), (.62, .68, .70), 'night'), 'knee'))
    o.append(put(plate('poleyn', [[(-.40, 1.10, .62), (0, 1.48, .84), (.40, 1.10, .62)], [(-.84, .20, .34), (0, .16, 1.30), (.92, .20, .34)], [(-.40, -.78, .62), (0, -1.02, .92), (.40, -.78, .62)]], th=.14, sharpc=[1], sharpr=[1], ku=1, kv=1, mat='cobalt', rim='sky'), 'knee'))
    o.append(put(plate('kneecap', [[(-.22, .72, 1.08), (0, .98, 1.14), (.22, .72, 1.08)], [(-.46, .16, .98), (0, .12, 1.54), (.46, .16, .98)], [(-.20, -.42, 1.10), (0, -.62, 1.20), (.20, -.42, 1.10)]], th=.14, sharpc=[1], sharpr=[1], ku=1, kv=1, mat='cream', rim='cream'), 'knee'))
    o.append(put(rename(extrude('kneewing', [(.55, -.40), (-.10, -.60), (-1.15, -.10), (-.55, .20), (-.20, .62), (.45, .50), (.72, .05)], .09, .07, mat='cobalt', edge='sky').moved(rot((0, 1, 0), -90), (.84, .10, .10)), 'kneewing'), 'knee'))
    g = loft('greave', [keel(-.40, .62, .80, .62, tilt=.25), keel(-.90, .86, 1.04, .92, tilt=.18), keel(-1.70, .98, 1.02, 1.22), keel(-3.0, .70, .80, .80), keel(-4.02, .52, .66, .56), keel(-4.06, .52, .66, .56), keel(-4.60, .70, .92, .80, tilt=-.10)], hard=[1, 5], mat='cobalt', sharp=[0, 1, 2, 4, 6, 7], bulge=.02)
    o.append(put(deco(g, seam([(-1.05, -1.35), (-.25, -2.2), (.05, -3.9)], ax=(2, 1)), stripe(5.05, 5.42, 'cream', line=1.6, lines=(0, 1))), 'shin'))
    o.append(put(rename(extrude('calffin', [(-.35, -.95), (.25, -1.25), (.55, -2.30), (.05, -2.75), (-.50, -2.05), (-1.25, -1.05), (-.75, -1.15)], .08, .06, mat='cobalt', edge='sky').moved(rot((0, 1, 0), -82), (.88, .15, -.35)), 'calffin'), 'shin'))
    o.append(put(ball('ankle', (0, .08, -.05), (.46, .5, .5), 'night'), 'foot'))
    # the shoe: four plates that overlap to a point, a separate heel, a thin sole
    ring = lambda z, w, h, s: np.array([(-w*.90, s, z), (w*.90, s, z), (w, s+(h-s)*.22, z), (w*.80, s+(h-s)*.66, z), (w*.10, h+.03, z), (-w*.10, h+.03, z), (-w*.80, s+(h-s)*.66, z), (-w, s+(h-s)*.22, z)])
    zz, W, Hh, So = [-1.0, -.70, -.1, .5, 1.1, 1.7, 2.3, 2.75], [.40, .56, .64, .70, .78, .74, .56, .30], [.02, .40, .58, .30, -.12, -.46, -.74, -.90], [-1.0, -1.0, -.98, -1.08, -1.20, -1.22, -1.22, -1.20]; sh = [0, 1, 3, 4, 5, 6]
    f = lambda z, k=1.0: ring(z, float(np.interp(z, zz, W))*k, float(np.interp(z, zz, Hh))+(k-1)*.6, float(np.interp(z, zz, So))); o.append(put(loft('counter', [f(-1.0), f(-.70), f(-.1), f(.35)], mat='cobalt', sharp=sh), 'foot'))
    for k, (a, b) in enumerate([(1.50, 2.75), (.88, 1.66), (.26, 1.04)]):
        q = loft(f'lame{k}', [f(a, 1.04), f((a+b)/2, 1.07), f(b, 1.12 if k else 1.0)], mat='cobalt', sharp=sh); o.append(put(deco(q, stripe(2.02, 9, 'cream', of='z', line=1.8, lines=(1, 0))) if k == 0 else q, 'foot'))
    o.append(put(rename(extrude('malleol', [(-.55, .50), (.42, .56), (.66, .02), (.20, -.62), (-.40, -.70), (-.98, -.18)], .10, .08, mat='cobalt', edge='sky').moved(rot((0, 1, 0), 90), (.66, .02, .0)), 'malleol'), 'foot'))
    so = lambda z, w, t=-1.02, b=-1.35: np.array([(-w, b, z), (w, b, z), (w*1.04, t, z), (-w*1.04, t, z)]); o.append(put(loft('sole', [so(-1.08, .38, -.94), so(-.80, .58, -.92), so(-.15, .66, -.92), so(.0, .66, -.92, -1.22), so(.45, .68, -.98, -1.22), so(.60, .76, -1.0), so(1.15, .84), so(1.75, .81), so(2.35, .62), so(2.88, .36, -1.08)], hard=[2, 3, 4, 5], mat='nplate'), 'foot')); return o
def pauldron(right=False):
    """on shoulder_n / shoulder_f: three plates over the shoulder; the upper one lifts its outer corner like a wing. The right one, the side of the sword, is larger and carries the coral field."""
    S = [(-1.10, .72, .92), (.10, 1.50, 1.24), (1.74, 1.98, 1.30), (2.02, .62, 1.20), (1.86, .08, 1.12)]; rows = []
    for i, (x, y, d) in enumerate(S): k = (.30, .30, .34, .10, .08)[i]; f = (.86, .80, .66, .90, .92)[i]; g = (.80, .74, .62, .34, .30)[i]; rows.append([(x*f, y-g-k, d*1.02), (x*.95, y-k*.6, d*.60), (x, y, 0), (x*.95, y-k*.6, -d*.60), (x*f, y-g-k, -d*1.02)])
    t = plate('cop', rows, th=.18, sharpc=[1, 2, 3], sharpr=[2], mat='cobalt', rim='sky', away=(0, -.6, 0)); deco(t, band(.17, 'cream'), *([stripe(.60, .74, 'coral', inner=.17, line=1.6)] if right else [])); o = [t]
    for k, (x0, y0, x1, y1, d) in enumerate([(1.55, .40, 1.66, -.72, 1.10), (1.36, -.45, 1.40, -1.52, 1.00)]):
        rows = [[(x*.02, y+.16, d*1.0), (x*.86, y-.02, d*.66), (x, y-.16*j, 0), (x*.86, y-.02, -d*.66), (x*.02, y+.16, -d*1.0)] for j, (x, y) in enumerate([(x0, y0), ((x0+x1)/2+.04, (y0+y1)/2), (x1, y1)])]
        o.append(deco(plate(f'lamep{k}', rows, th=.13, sharpc=[1, 2, 3], mat=['nplate', 'cobalt'][k], rim='sky', away=(0, -.6, 0)), band(.12, 'cream' if k else 'sky')))
    return [put(x.moved(sc=(1.12,)*3) if right else x, 'shoulder') for x in o]
def arm(left=True):
    bi = loft('biceps', [oct8(-.2, .78, .84, .6), oct8(-1.3, .84, .92, .6, cz=.05), oct8(-3.3, .58, .62, .6)], mat='night', bulge=.06, sharp=[0, 2, 4, 6]); o = [put(ball('shoulder', (0, 0, 0), .86, 'night'), 'uarm'), put(deco(bi, gapring(-3.0, .07), gapring(-1.36, .06)), 'uarm')]
    o.append(put(loft('sleeve', [oct8(-1.50, .92, .98, .7), oct8(-1.62, .96, 1.03, .7), oct8(-3.02, .72, .77, .7), oct8(-3.12, .68, .73, .7)], hard=[1, 2], mat='cobalt'), 'uarm')); o.append(put(ball('elbow', (0, 0, 0), .60, 'night'), 'elbow'))
    o.append(put(plate('couter', [[(-.50, .72, -.42), (0, .92, -.66), (.50, .72, -.42)], [(-.74, .02, -.28), (0, .0, -1.12), (.74, .02, -.28)], [(-.44, -.62, -.46), (0, -.80, -.70), (.44, -.62, -.46)]], th=.12, sharpc=[1], sharpr=[1], ku=1, kv=1, mat='cream' if left else 'cobalt', out=(0, 0, -1)), 'elbow'))
    if left:
        o.append(put(loft('wrist', [oct8(-.2, .5, .5, .6), oct8(-3.3, .40, .42, .6)], mat='night'), 'roll'))
        g = loft('vambrace', [keel(-.42, .60, .66, .62), keel(-.75, .74, .80, .80), keel(-1.35, .78, .82, .84), keel(-2.55, .55, .60, .62), keel(-2.62, .55, .60, .62), keel(-3.02, .66, .72, .72)], hard=[1, 4], mat='cobalt', bulge=.03, sharp=[0, 1, 2, 4, 6, 7]); o.append(put(deco(g, stripe(-2.78, -2.60, 'cream', of='y', line=1.8), seam([(-.45, -.8), (-.12, -1.6), (-.12, -2.6)], ax=(2, 1))), 'roll'))
    return o
def shard(c=(0, -1.22), w=.45, l=.80):
    """The star shard as marks on the outer plate, so it is truly flush: dark bed, coral edge, six cut faces, white heart. c = (z, y) of the middle, w and l = half width and half length."""
    H = lambda k, kl=None: [(c[0]+x*w*k, c[1]+y*l*(kl or k)) for x, y in ((0, 1), (1, .34), (1, -.40), (0, -1), (-1, -.40), (-1, .34))]; ex = lambda q: q[:, 0] > 0; A, B = H(.78, .84), H(.38, .56)
    o = [patch(H(1.22, 1.13), 'gap', ax=(2, 1), where=ex, line=0), patch(H(1), 'beam', ax=(2, 1), where=ex, line=0)]
    for i, m in enumerate(('cry1', 'cry2', 'cry3', 'cry2', 'cry1', 'beam2')): j = (i+1) % 6; o.append(patch([A[i], A[j], B[j], B[i]], m, ax=(2, 1), where=ex, line=0))
    return o+[patch(B, 'beam3', ax=(2, 1), where=ex, line=0)]
def shardarm():
    """The right forearm: an older, nobler machine. Few large pearl plates round a graphite spine, coral light in the joints between them, the star shard flush in the outer plate. Outside = +x here, then it is mirrored."""
    P = lambda t, y, r, k=1.0: (r*math.cos(math.radians(t)), y, r*k*math.sin(math.radians(t))); ex = lambda l: l[:, 0] > 0; G = [('gap', 1), ('beam', .55)]
    s = deco(loft('socket', [oct8(.62, .60, .60, .6), oct8(.44, .82, .82, .6), oct8(.18, .86, .86, .6), oct8(.12, .76, .76, .6), oct8(.02, .76, .76, .6), oct8(-.04, .88, .88, .6), oct8(-.30, .86, .86, .6)], hard=[1, 2, 3, 4, 5], mat='graph'), stripe(2.9, 4.1, 'gap'))
    sp = deco(loft('spine', [oct8(-.2, .70, .70, .5), oct8(-1.4, .74, .74, .5), oct8(-2.50, .60, .60, .5), oct8(-2.52, .70, .70, .5), oct8(-2.62, .70, .70, .5), oct8(-2.66, .60, .60, .5), oct8(-3.0, .55, .55, .5)], hard=[2, 3, 4, 5], mat='gap'), stripe(2.9, 4.1, 'beam'))
    T = (-84, -58, -33, 33, 50, 60); Y = [(-.34, -.16, .10, .10, -.10, -.20), (-.70,)*6, (-1.45,)*6, (-2.30, -2.36, -2.44, -2.44, -2.36, -2.30)]; R = [(.96, 1.00, 1.06, 1.06, 1.00, .98), (1.06, 1.08, 1.15, 1.15, 1.08, 1.06), (1.00, 1.01, 1.08, 1.08, 1.01, 1.00), (.80, .80, .86, .86, .80, .80)]
    a = plate('outer', [[P(t, y, r) for t, y, r in zip(T, ys, rs)] for ys, rs in zip(Y, R)], th=.15, sharpc=[2, 3], mat='pearl', inner='gap', rim='pearl', away=(0, -1.2, 0)); deco(a, *channel([(0, -1.22), (0, -2.6)], .066, G, where=ex), *channel([(0, -1.22), (-.62, -.52), (-.95, -.30)], .066, G, where=ex), *channel([(0, -1.22), (.62, -.52), (.95, -.30)], .066, G, where=ex), *shard())
    T2 = (102, 135, 180, 225, 258); b = plate('inner', [[P(t, y, r) for t in T2] for y, r in ((-.24, .96), (-.70, 1.06), (-1.45, 1.0), (-2.32, .80))], th=.15, sharpc=[1, 3], mat='pearl', inner='gap', rim='pearl', away=(0, -1.2, 0)); deco(b, seam([(-1.4, -1.86), (1.4, -1.86)], ax=(2, 1), line=1.5), *channel([(0, -.1), (0, -1.86)], .066, G, where=lambda l: l[:, 0] < 0)); o = [put(s, 'ring'), sp, put(a, 'roll', 'shard'), b]
    for t in (81, -93): q = lambda y, r, w: oct8(y, w, w, .6, *P(t, 0, r)[::2]); o.append(loft(f'cyl{t}', [q(-.20, .84, .17), q(-1.35, .92, .17), q(-1.40, .92, .13)], hard=[1], mat='graph')); o.append(loft(f'rod{t}', [q(-1.35, .92, .085), q(-2.6, .76, .085)], mat='steel'))
    F = lambda y, r: np.array([P(t, y, r) for t in (-82, -33, 33, 82, 125, 180, 235)]); o.append(deco(loft('cuff', [F(-2.62, .86), F(-2.68, .95), F(-2.98, .97), F(-3.10, .84)], hard=[1, 2], sub=3, bulge=[.06, 0, .06, .06, .06, .06, .06], mat='pearl', capmat='gap'), seam([(-1.1, -2.90), (1.1, -2.90)], ax=(2, 1), line=1.5)))
    for k in range(2): y = -3.10-.17*k; o.append(loft(f'wristR{k}', [oct8(y, .48, .50, .6), oct8(y-.05, .56, .58, .6), oct8(y-.11, .56, .58, .6), oct8(y-.16, .48, .50, .6)], hard=[1, 2], mat='graph'))
    return [x if x.bone != 'root' else put(x, 'roll') for x in o]
def hand(giant=False):
    """palm looks to -x, thumb side +z, fingers straight down: every joint lies in its own bone, the shapes of the hand are turns of the bones (HANDS)"""
    m, j, pl = ('pearl', 'graph', 'pearl') if giant else ('night', 'night', 'cobalt'); pr = lambda y, d, t, cx=0, cz=0: oct8(y, t, d, .5, cx, cz); k = HS['n' if giant else 'f']; o = []; add = lambda p, b: o.append(put(p.moved(sc=(k,)*3), b, 'hand'))
    add(loft('palm', [pr(.12, .40, .27), pr(-.30, .52, .30, .0, .02), pr(-.90, .60, .29, .02), pr(-1.18, .60, .22, .03)], mat=m, bulge=.05), 'hand')
    add(plate('backp', [[(.24, -.02, .30), (.36, .02, 0), (.24, -.02, -.30)], [(.30, -.50, .52), (.42, -.50, 0), (.30, -.50, -.50)], [(.26, -1.12, .56), (.40, -1.20, 0), (.26, -1.10, -.55)]], th=.09, sharpc=[1], mat=pl, inner=j, out=(1, 0, 0), rim='sky' if not giant else 'graph'), 'hand')
    for i, (z, *ln) in enumerate(FIN):
        for q, l in enumerate(ln):
            w = (.158, .148, .132)[q]*(.92 if i == 3 else 1); e = (.148, .132, .098)[q]*(.92 if i == 3 else 1); g = .05
            add(loft(f'f{i}{q}', [oct8(-g, w*.92, w*.92, .5), oct8(-g-.08, w*1.08, w*1.06, .5), oct8(-l*.55, w*.98, w*.98, .5), oct8(-l+g*.6, e*1.05, e*1.05, .5)], mat=m if giant or q else pl, hard=[1], sub=1, seg=1), f'f{i}{q}'); add(ball(f'k{i}{q}', (0, 0, 0), w*1.02, j, 8, 4), f'f{i}{q}')
    for q, l in enumerate(THUMB):
        w = (.21, .175, .15)[q]; e = (.18, .15, .11)[q]; add(loft(f't{q}', [oct8(0, w, w, .5), oct8(-.10, w*1.05, w*1.05, .5), oct8(-l*.6, w*.95, w*.95, .5), oct8(-l+.03, e, e, .5)], mat=m if giant or q != 1 else pl, hard=[1], sub=1, seg=1), f't{q}'); add(ball(f'tk{q}', (0, 0, 0), w*.98, j, 8, 4), f't{q}')
    return o
def sword(L=BLADE):
    """in the right hand (already on his side: the palm looks to +x). The blade runs along +z, its edge looks to -y (away from the wrist). The tip hangs on its own bone: pushed out along the blade it makes the long blade."""
    yz = np.array([[0, 0, 1], [1, 0, 0], [0, 1, 0]], float); k = HS['n']; c = -V(0, 0, GUARD); o = []; add = lambda p, tag='sword': o.append(put(p.moved(sc=(k,)*3), 'blade', tag)); ex = lambda n, P, h, b, **q: rename(extrude(n, P, h, b, **q).moved(yz, c), n)
    g = rename(loft('grip', [oct8(-.95, .17, .21, .6), oct8(-.4, .20, .24, .6), oct8(.2, .19, .23, .6), oct8(.86, .19, .23, .6)], mat='night').moved(rot((1, 0, 0), 90), c), 'grip'); add(deco(g, *[seam([(-.33, z-GUARD), (.42, z+.12-GUARD)], ax=(1, 2), line=1.5) for z in np.arange(-.8, .9, .22)]))
    add(ex('pommel', [(-.26, -.95), (.26, -.95), (.34, -1.22), (.12, -1.62), (-.20, -1.50), (-.34, -1.18)], .22, .10, mat='cobalt', edge='sky'))
    add(ex('guard', [(-1.62, 1.62), (-1.20, 1.10), (-.42, .82), (.42, .82), (.95, .98), (1.22, 1.30), (.70, 1.24), (.46, 1.34), (.40, 1.95), (.16, 2.10), (-.22, 2.10), (-.52, 1.95), (-.62, 1.38), (-1.05, 1.42)], .24, .12, mat='cobalt', edge='sky')); add(ex('emitter', [(-.40, 1.02), (.30, 1.02), (.26, 1.72), (-.34, 1.72)], .29, .06, mat='nplate', edge='cream'))
    z0 = GUARD; b = ex('blade', [(-.46, z0), (.30, z0), (.32, z0+L*.86), (-.42, z0+L), (-.50, z0+L*.93)], .10, .09, mat='beam'); sh = lambda P: [(a, q-GUARD) for a, q in P]; sd = lambda l: np.abs(l[:, 0]) > .05
    deco(b, patch(sh([(-.30, z0-1), (.18, z0-1), (.20, z0+L*.84), (-.33, z0+L*.945)]), 'beam2', ax=(1, 2), line=0, where=sd), patch(sh([(-.19, z0-1), (.06, z0-1), (.08, z0+L*.80), (-.22, z0+L*.89)]), 'beam3', ax=(1, 2), line=0, where=sd)); add(b, 'blade'); o[-1].slide = ('blade_tip', L*.5*k); o[-1].ink = .7; return o

# ---------- the mantle: the cloth of the drawing, hung on three chains ----------
CTOP = [(.95, 4.62, 1.35), (1.9, 4.85, .85), (2.5, 4.75, -.3), (1.8, 4.7, -1.45), (.4, 4.65, -1.95), (-1.3, 4.5, -1.95)]; CAPE = dict(top=CTOP, sweep=[(.20, -1, -.5), (.45, -1, -.4), (.85, -.80, -.3), (1.0, -.42, -.2), (1, -.62, -.1)], L=12.5, spread=6.0, folds=4.6, amp=1.05, curl=2.2, back=(-.15, .55, -1)); COLS, JOINTS = (.10, .50, .90), 5
def cape_grid(top, sweep, L, folds=5, amp=.55, spread=2.6, seed=0., curl=.8, back=(0, .4, -1), n=61, m=30):
    """top: points in chest space, from the clasp over the left shoulder to the middle of the back. sweep: directions the cloth runs in, from top to hem."""
    sp = lambda t, P, x: PchipInterpolator(t, P, axis=0)(x); T = np.array(top, float); u = np.linspace(0, 1, n); lt = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(T, axis=0), axis=1))]); t = sp(lt/lt[-1], T, u); D = nrm(np.array(sweep, float)); v = np.linspace(0, 1, m); d = nrm(sp(np.linspace(0, 1, len(D)), D, v)); run = np.concatenate([[np.zeros(3)], np.cumsum(d[1:]*L/(m-1), 0)])
    side = nrm(T[-1]-T[0]); P = np.zeros((m, n, 3)); bk = nrm(back); ph = 2*np.pi*folds*(u+.05*np.sin(5*u+seed))+seed; wv = np.sin(ph)+.28*np.sin(2*ph+1.1); wx = np.cos(ph)
    for i, q in enumerate(v): g = q**.8; ln = 1+.10*np.sin(3.1*u+seed); P[i] = t+run[i]*ln[:, None]+side*((u-.5)*spread*g)[:, None]+bk*(wv*amp*g*(1+.25*np.sin(3*q+u*4)))[:, None]+side*(wx*amp*.35*g)[:, None]+np.array((0, 1, 0))*(curl*g*g*np.sin(2.4*u+seed)*.4)[:, None]
    return P
def cape():
    P = cape_grid(**CAPE); return [put(sheet('cape', P, th=.05, mat='cloth', back='lining', edge=.30, emat='cream', tol=dict(p=.03, n=11), out=CAPE['back']), 'chest', 'mantle')]
def cape_bones():
    """-> bones and chains, and the weights of a point with the cloth numbers u, v"""
    P = cape_grid(**CAPE); m, n = P.shape[:2]; bones, chains = [], {}; u = np.linspace(0, 1, n); base = np.array([0, ANK+L_TH+L_SH+2.5, 0])
    for c, uc in enumerate(COLS):
        w = np.maximum(0, 1-np.abs(u-uc)/.14); w /= w.sum(); line = (P*w[None, :, None]).sum(1); k = [round(j/JOINTS*(m-1)) for j in range(JOINTS+1)]; q = line[k]; names = []
        for j in range(JOINTS): nm = f'mantle{c}{j}'; names.append(nm); bones.append(dict(name=nm, parent='chest' if j == 0 else names[-2], pos=list(base+q[j]), chain=f'mantle{c}', index=j))
        d = np.diff(q, axis=0); L = np.linalg.norm(d, axis=1); chains[f'mantle{c}'] = dict(bones=names, len=float(L.mean()), lens=L.tolist(), shape=nrm(d).tolist(), cloth=True, stiff=.10, drag=.12, gravity=.5, rest=[-.35, -.93, .10, 0])
    return bones, chains
def cape_weights(uv):
    u, v = uv[:, 0], uv[:, 1]; n = len(u); B = [['']*4 for _ in range(n)]; W = np.zeros((n, 4)); C = np.array(COLS)
    for i in range(n):
        x = np.clip(np.interp(u[i], C, np.arange(3)), 0, 2); c = min(int(x), 1); fc = x-c; s = v[i]*JOINTS-.5; j = int(np.clip(math.floor(s), 0, JOINTS-2)); fj = float(np.clip(s-j, 0, 1)); w = {(c, j): (1-fc)*(1-fj), (c+1, j): fc*(1-fj), (c, j+1): (1-fc)*fj, (c+1, j+1): fc*fj}
        pin = max(0, 1-v[i]*JOINTS/.6); q = [(f'mantle{a}{b}', k*(1-pin)) for (a, b), k in w.items() if k > 1e-4]+([('chest', pin)] if pin > 1e-4 else []); q = sorted(q, key=lambda e: -e[1])[:4]; t = sum(e[1] for e in q)
        for k, (b, z) in enumerate(q): B[i][k] = b; W[i, k] = z/t
    return B, W

def parts():
    o = head()+torso()+cape()+sword(); L = hipplates()+leg()+pauldron()+arm(True)+hand(); R = hipplates()+leg()+pauldron(True)+arm(False)+shardarm()+hand(True)
    for x in L: x.bone += '_f'; x.name += '_f'; o.append(x)
    for x in R: q = mirror(x, x.name+'_n'); q.bone = x.bone+'_n'; o.append(q)
    for x in o: # everything that grows and turns into light has materials of its own
        if x.bone.split('_')[0] in ('roll', 'hand', 'blade') and x.bone.endswith('_n') or x.bone == 'blade' or x.bone.endswith('_n') and x.bone[0] in 'ft' and x.bone[1].isdigit():
            f = lambda m: m+'_a' if m in ARM else m; x.m = np.array([f(m) for m in x.m], object); x.mat = f(x.mat)
            def re(m): return [re(q) for q in m] if isinstance(m, list) else dict(m, mat=f(m['mat'])) if m.get('mat') else m
            x.marks = [re(m) for m in x.marks]
    return o

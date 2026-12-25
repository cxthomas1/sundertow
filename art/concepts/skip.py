"""Concept sheet: Skip, the left boot. Drawn, not photographed: every shape goes through part() of kit.py.
python3 art/concepts/skip.py            the sheet -> docs/concepts/skip.png, four colours, standing picture, hair test, small sizes -> docs/concepts/_skip_*.png
python3 art/concepts/skip.py hero       only one figure, large -> out/concepts/skip_<name>.png (hero stone rocket kick run big idle; add "under" to lay the game pose over the hero)
"""
import math, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
from kit import _id
def part(d, fill, shade, off=(-20, -14), w=9, inside='', over=''):
    """part() of the kit with a cleaner edge: the ink lies on top of the two tones and grows a little towards the shadow side, so the shade tone also shows in small shapes."""
    i = _id(); g = f'fill="none" stroke="{INK}" stroke-linejoin="round"'
    return (f'<clipPath id="{i}"><path d="{d}"/></clipPath><path d="{d}" fill="{shade}" stroke="{INK}" stroke-width="{w*1.65:.1f}" stroke-linejoin="round" transform="translate({w*.12:.1f},{w*.12:.1f})"/><path d="{d}" fill="{shade}"/>'
            f'<g clip-path="url(#{i})"><path d="{d}" fill="{fill}" transform="translate({off[0]:.1f},{off[1]:.1f})"/>{inside}</g><path d="{d}" {g} stroke-width="{w*.55:.1f}"/>{over}')
PICS = os.path.join(ROOT, 'docs/concepts'); TMP = os.path.join(ROOT, 'out/concepts')

# ------------------------------------------------------------------ colours: (lit, shade)
PAL = {
 'Sunny':      dict(Y=('#FFC928','#df8a16'), W=('#FBF2DE','#c3b3c4'), R=('#E8392C','#a5132f'), B=('#2F5FB8','#263c93'), S=('#a05f3c','#6e3a2d'), D=('#3a3357','#28213f'), HI='#ff8f6b', YH='#fff0b0', A='#1C8DFF', AP='#a9d8ff'),
 'Rust Belt':  dict(Y=('#d9552c','#a71922'), W=('#FBF2DE','#c3b3c4'), R=('#33b7c4','#10819b'), B=('#4b3a66','#2a254f'), S=('#a05f3c','#6e3a2d'), D=('#3a3357','#28213f'), HI='#a6e6e4', YH='#f6b08e', A='#ff8a1c', AP='#ffd9a0'),
 'Deep Space': dict(Y=('#3b4fd0','#3a1c9a'), W=('#e6ecff','#adadc6'), R=('#ffd24a','#ca8d1b'), B=('#7a2f8f','#4d117b'), S=('#a05f3c','#6e3a2d'), D=('#3a3357','#28213f'), HI='#fff3bd', YH='#9db4ff', A='#b04dff', AP='#e2c2ff'),
 'Mint':       dict(Y=('#5fd6a4','#139680'), W=('#FBF2DE','#c3b3c4'), R=('#ff6f91','#c03d7d'), B=('#2d5f7a','#1a3d5d'), S=('#a05f3c','#6e3a2d'), D=('#3a3357','#28213f'), HI='#ffc3cf', YH='#d3fbe2', A='#ff4f8f', AP='#ffc6dc'),
}
C = dict(PAL['Sunny'])

# ------------------------------------------------------------------ small helpers. Shapes are turned as numbers, not as groups, so the light always comes from the upper left.
class T:
    """x, y = where the local origin goes; rot in degrees; flip = -1 mirrors left and right (before turning)."""
    def __init__(s, x=0, y=0, rot=0, sc=1.0, flip=1, sy=None, up=None):
        c, n = math.cos(math.radians(rot)), math.sin(math.radians(rot)); sy = sc if sy is None else sy
        s.m = (c*sc*flip, n*sc*flip, -n*sy, c*sy, x, y); s.sc = sc
        if up: a, b, e, f, g, h = s.m; A, B, E, F, G, H = up.m; s.m = (A*a+E*b, B*a+F*b, A*e+E*f, B*e+F*f, A*g+E*h+G, B*g+F*h+H); s.sc *= up.sc
    def p(s, x, y): a, b, c, d, e, f = s.m; return a*x + c*y + e, b*x + d*y + f
    def __call__(s, d):
        o, num = [], []
        for t in re.findall(r'[A-Za-z]|-?\d*\.?\d+', d):
            if t.isalpha(): o.append(t)
            else:
                num.append(float(t))
                if len(num) == 2: o.append('%.1f,%.1f' % s.p(*num)); num = []
        return ' '.join(o)
I0 = T()
def spline(pts, n=9):
    P = [pts[0]] + list(pts) + [pts[-1]]; out = []
    for i in range(1, len(P) - 2):
        a, b, c, d = P[i-1:i+3]
        for k in range(n):
            t = k/n; out.append(tuple(.5*(2*b[j] + (c[j]-a[j])*t + (2*a[j]-5*b[j]+4*c[j]-d[j])*t*t + (3*b[j]-a[j]-3*c[j]+d[j])*t**3) for j in range(len(b))))
    return out + [tuple(pts[-1])]
def ribbon(pts, n=9, tip=0):
    """pts = (x, y, width). A tapering band along a smooth line. tip > 0 rounds the end."""
    s = spline(pts, n); L, R = [], []
    for i, (x, y, w) in enumerate(s):
        q, r = s[max(0, i-1)], s[min(len(s)-1, i+1)]; dx, dy = r[0]-q[0], r[1]-q[1]; l = math.hypot(dx, dy) or 1; w = max(w, 0)
        L.append((x - dy/l*w/2, y + dx/l*w/2)); R.append((x + dy/l*w/2, y - dx/l*w/2))
        if i == len(s)-1 and tip:
            ux, uy = dx/l, dy/l; L.append((x - uy*w*.28 + ux*w*tip, y + ux*w*.28 + uy*w*tip)); R.append((x + uy*w*.28 + ux*w*tip, y - ux*w*.28 + uy*w*tip))
    ok = lambda q: all((q[0]-x)**2 + (q[1]-y)**2 > max(0, w/2 - .5)**2 for x, y, w in s[1:-1])          # in a tight bend the inner edge would cross itself
    return 'M' + ' L'.join('%.1f,%.1f' % p for p in [q for i, q in enumerate(L) if i < 2*n or ok(q)] + [q for i, q in enumerate(R) if i < 2*n or ok(q)][::-1]) + 'Z'
def pp(t, d, mat, off=(-10, -8), w=9, inside='', over=''): f, s = C[mat] if isinstance(mat, str) else mat; return part(t(d), f, s, off, w, inside, over)
def fl(t, d, col, w=0): return flat(t(d), col, w)
def ln(t, d, col=INK, w=5): return line(t(d), col, w)
def oval(x, y, rx, ry=None):
    ry = rx if ry is None else ry; k = .5523; return f'M{x-rx},{y} C{x-rx},{y-ry*k} {x-rx*k},{y-ry} {x},{y-ry} C{x+rx*k},{y-ry} {x+rx},{y-ry*k} {x+rx},{y} C{x+rx},{y+ry*k} {x+rx*k},{y+ry} {x},{y+ry} C{x-rx*k},{y+ry} {x-rx},{y+ry*k} {x-rx},{y}Z'
def rb(t, pts, mat, k=8, w=9, tip=0, n=6, raw=False):
    """A ribbon as a part: the shade lies along its lower side only, never across its ends."""
    P = [t.p(x, y) + (q*t.sc,) for x, y, q in pts]; f = math.atan2(P[-1][1]-P[0][1], P[-1][0]-P[0][0]); nx, ny = -math.sin(f), math.cos(f)
    if nx*-.75 + ny*-1 < 0: nx, ny = -nx, -ny
    m = C[mat] if isinstance(mat, str) else mat; q = ribbon(P, n, tip), *m, (nx*k*t.sc, ny*k*t.sc), w; return q if raw else part(*q)
def ang(a, b): return math.degrees(math.atan2(b[1]-a[1], b[0]-a[0]))
def mix(a, b, t): return tuple(a[i] + (b[i]-a[i])*t for i in range(2))

# ------------------------------------------------------------------ the pieces
def bow(t, w=6):
    """The same bow on the boot and in her hair: two hard loops, two ends, one knot. Local origin = knot."""
    o = [line(t(e), C['R'][0], 9*t.sc, w*.8) for e in ('M-4,4 Q-22,24 -16,46', 'M6,4 Q20,18 34,28')]
    for d in ('M-2,-2 Q-24,-34 -50,-28 Q-52,-4 -38,8 Q-18,12 -2,4Z', 'M2,-2 Q20,-36 46,-34 Q52,-12 40,2 Q20,10 2,4Z'):
        o.append(pp(t, d, ('#ff5b45' if C['R'][0] == '#E8392C' else C['R'][0], C['R'][1]), (-6, -5), w))
    o.append(ln(t, 'M-14,-4 Q-26,-12 -36,-12 M14,-6 Q24,-16 34,-18', C['R'][1], 4*t.sc))
    o.append(pp(t, 'M-9,-9 L8,-10 L11,8 L-8,10Z', 'R', (-4, -3), w*.8)); return ''.join(o)

def whip(t, pts):
    """The long hooked lock, tied with the spare lace. pts in the head's own frame: two bands of hair, the under one shorter, so the end is a barb and not a paintbrush."""
    P = [t.p(x, y) + (w*t.sc,) for x, y, w in pts]; s = spline(P, 8); n = len(s); d = ribbon(P, 8)
    band = lambda off, w0, a, b: ribbon([(x + nx*w*off, y + ny*w*off, w*w0*math.sin(math.pi*(i-a*n)/((b-a)*n))) for i, (x, y, w) in enumerate(s) if a*n <= i <= b*n for nx, ny in [_nrm(s, i)]], 2)
    return part(d, *C['R'], (-6*t.sc, -9*t.sc), 9, inside=flat(band(.22, .2, .1, .62), C['HI']) + line(_mid(s, -.12, .16, .8), C['R'][1], 5*t.sc))
def _nrm(s, i):
    q, r = s[max(0, i-1)], s[min(len(s)-1, i+1)]; dx, dy = r[0]-q[0], r[1]-q[1]; l = math.hypot(dx, dy) or 1; return -dy/l, dx/l
def _mid(s, off, a, b): n = len(s); return 'M' + ' L'.join('%.1f,%.1f' % (s[i][0] + _nrm(s, i)[0]*s[i][2]*off, s[i][1] + _nrm(s, i)[1]*s[i][2]*off) for i in range(int(a*n), int(b*n)))
def lit(k='R'): return '#ff6148' if C['R'][0] == '#E8392C' else C['HI']

TAIL = [(-66,-100,28), (-106,-122,50), (-162,-112,64), (-214,-74,62), (-262,-66,50), (-294,-98,28), (-290,-142,0)]
def head(t, mood='grin', hair='whip', look=0, tail=None, brow=0):
    """Three-quarter head, facing right. Local: chin (20, 94), top of the hair y -122, eyes around y 0."""
    back, o = [], []
    tail = tail or TAIL
    if hair == 'whip':
        back.append(whip(t, tail))
        back.append(pp(t, 'M-40,-60 L-96,-56 Q-108,-24 -98,8 L-122,34 L-90,32 L-98,62 L-60,44 L-40,20Z', 'R', (-12, -8)))      # back of the head and two hard tips in the neck
    else:
        back.append(pp(t, 'M10,-118 Q-60,-132 -104,-102 L-204,-116 Q-160,-80 -120,-56 L-172,-32 Q-142,-12 -108,-10 L-128,40 Q-96,42 -72,24 L-30,10Z', 'R', (-14, -10)))
    # face
    face = 'M-60,-40 L-56,-94 L46,-94 Q62,-66 61,-30 L58,-10 Q59,2 66,14 Q67,30 61,44 L46,74 Q34,93 20,94 L4,91 L-36,70 Q-56,52 -60,20Z'
    o.append(pp(t, face, 'S', (-13, -7)))
    # mouth
    if mood == 'grin':
        m = 'M-22,40 Q16,54 54,32 Q57,60 34,76 Q18,84 2,77 Q-16,66 -22,40Z'
        o.append(pp(t, m, ('#6b1027', '#6b1027'), (0, 0), 4.5, inside=fl(t, oval(22, 84, 24, 16), '#ff7466') + fl(t, 'M-26,32 L60,22 L60,42 Q22,63 -17,53Z', '#fffdf4') + ln(t, 'M-17,54 Q22,64 58,43', INK, 4)))
        o.append(ln(t, 'M-29,34 Q-25,42 -17,43', INK, 5))
    elif mood == 'shout':
        m = 'M-12,42 Q18,48 50,34 Q56,66 34,81 Q16,87 2,77 Q-12,64 -12,42Z'
        o.append(pp(t, m, ('#6b1027', '#6b1027'), (0, 0), 4.5, inside=fl(t, oval(22, 87, 24, 17), '#ff7466') + fl(t, 'M-20,34 L60,24 L56,42 Q20,58 -10,52Z', '#fffdf4') + ln(t, 'M-10,52 Q20,58 56,42', INK, 4)))
    else:
        o.append(ln(t, 'M-10,56 Q20,68 48,46', INK, 6)); o.append(ln(t, 'M-17,50 L-7,60', INK, 5))
    # nose: a small wedge
    o.append(fl(t, 'M22,35 L34,23 L45,28 Q42,37 28,38Z', C['S'][1])); o.append(ln(t, 'M32,9 L45,28 Q43,36 32,37', INK, 4.5))
    # eyes: two whole ones, flat lids, the lower lid pushed up by the grin
    lx = look
    for e, ir, rx, lid in (('M-42,4 L-34,-20 Q-14,-30 10,-22 L17,2 Q12,17 -10,18 Q-32,18 -42,4Z', (-5, -3), 15.5, 'M-49,2 L-37,-22 Q-14,-33 12,-25 L21,-4'),
                           ('M31,0 L34,-20 Q44,-28 54,-21 L57,-2 Q54,14 45,15 Q35,13 31,0Z', (46.5, -4), 9.5, 'M28,-8 L32,-23 Q44,-32 57,-24 L60,-10')):
        o.append(pp(t, e, ('#fffdf4', '#fffdf4'), (0, 0), 3, inside=fl(t, oval(ir[0]+lx, ir[1], rx, 17), C['B'][0]) + fl(t, oval(ir[0]+lx+1, ir[1]+1, rx*.56, 10), INK) + fl(t, oval(ir[0]+lx-rx*.4, ir[1]-8, rx*.34, 4.8), '#ffffff')))
        o.append(ln(t, lid, INK, 8.5))
    o.append(ln(t, 'M-46,0 L-57,-6 M-42,-12 L-52,-20', INK, 5))
    # brows: thick, tomato, the near one up, skin all round them
    o.append(pp(t, f'M-45,{-46-brow} L-23,{-67-brow} L15,-57 L18,-44 L-20,{-52-brow} L-38,{-35-brow}Z', 'R', (-1, -4), 3.5))
    o.append(pp(t, 'M30,-42 L53,-52 L57,-43 L33,-32Z', 'R', (-1, -4), 3.5))
    # hair on top: pulled back hard, one loose lock at the far temple, one in front of the ear
    if hair == 'whip':
        h = 'M61,-66 L54,-84 Q42,-94 24,-93 L8,-83 L5,-95 Q-32,-95 -50,-66 L-51,-20 L-57,24 L-66,-8 L-84,-8 Q-108,-40 -96,-76 L-108,-94 L-78,-100 L-82,-118 Q-52,-130 -12,-131 Q24,-132 45,-115 Q60,-101 62,-80Z'
        back.append(fl(t, h, INK, 9))
        o.append(pp(t, h, 'R', (-9, -7), 5.5, inside=fl(t, 'M-56,-108 Q-12,-125 34,-112 L28,-103 Q-10,-112 -46,-98Z', C['HI']) + ln(t, 'M-70,-98 Q-34,-108 0,-96 M-76,-90 Q-56,-90 -48,-68 M-82,-82 Q-82,-48 -66,-14', C['R'][1], 5)))
    else:
        o.append(pp(t, 'M66,-52 L58,-68 L46,-78 L34,-52 L16,-80 L0,-52 L-20,-78 Q-40,-72 -48,-52 L-48,18 L-62,-10 L-84,-8 Q-106,-42 -90,-82 Q-50,-126 8,-124 Q60,-110 72,-74Z', 'R', (-9, -7), inside=fl(t, 'M-70,-92 Q-24,-122 28,-111 L22,-99 Q-18,-106 -58,-80Z', C['HI'])))
    # ear
    o.append(pp(t, 'M-54,-8 Q-72,-22 -85,-8 Q-91,12 -77,28 Q-66,36 -56,24Z', 'S', (-5, -3), 7)); o.append(ln(t, 'M-62,0 Q-74,-5 -76,6 Q-72,13 -66,16', C['S'][1], 5))
    if hair == 'whip': o.append(fl(t, 'M-58,-114 L-72,-84 L-96,-96 L-80,-126Z', lit(), 5)); o.append(ln(t, 'M-68,-120 L-85,-90', INK, 5)); o.append(bow(T(-79, -106, -30, 1.0, up=t)))
    return ''.join(back), ''.join(o)

def hand_open(t):
    """Her right hand from the back, fingers up, thumb on the left. Fingerless glove, one flat strap. Local origin = wrist."""
    o = []
    for f in ([(-20,-50,20), (-30,-80,19), (-45,-108,13)], [(-3,-54,21), (-7,-92,20), (-15,-130,13)], [(15,-54,20), (20,-90,19), (20,-125,13)], [(32,-44,18), (46,-72,17), (57,-98,11)]):
        o.append(rb(t, f, 'S', 6, 5.5, .5))
    o.append(rb(t, [(-14,-20,26), (-42,-36,23), (-62,-50,19), (-77,-68,12)], 'S', 6, 5.5, .5))
    o.append(pp(t, 'M-22,2 L-30,-14 L-55,-30 L-43,-51 L-32,-45 L-38,-65 L-17,-71 L-14,-62 L-16,-76 L7,-77 L7,-62 L8,-74 L29,-71 L28,-56 L34,-66 L51,-55 L38,-26 L22,2Z', 'W', (-7, -6), 5.5))
    o.append(ln(t, 'M-14,-63 L-11,-50 M7,-64 L7,-51 M28,-58 L24,-47', INK, 5))
    o.append(pp(t, 'M-24,1 L24,1 L27,-17 L-28,-17Z', 'R', (-1, -7), 6)); return ''.join(o)

def hand_fist(t):
    """Left fist from the palm side, arm up: four fingers folded over, the thumb (from the left) across them."""
    o = []
    for x, h in ((-27,-92), (-8,-99), (11,-96), (29,-86)):
        o.append(pp(t, f'M{x-10},{h+10} L{x-6},{h} L{x+6},{h} L{x+10},{h+10} L{x+10},-40 L{x-10},-40Z', 'S', (-5, -1), 5)); o.append(ln(t, f'M{x-6},{h+27} L{x+6},{h+27}', C['S'][1], 4.5))
    o.append(pp(t, 'M-22,2 L-34,-22 L-39,-46 L-22,-46 L-4,-50 L38,-50 L36,-22 L22,2Z', 'W', (-8, -6), 5.5))
    o.append(rb(t, [(-30,-22,27), (-35,-42,27), (-18,-57,25), (13,-58,19)], 'S', 6, 5, .5, 8)); o.append(ln(t, 'M7,-63 L17,-62', C['S'][1], 4.5))
    o.append(pp(t, 'M-22,2 L-34,-20 L-42,-38 L-18,-33 L-6,-26 L22,2Z', 'W', (-7, -6), 5)); o.append(fl(t, 'M-24,-4 L-30,-18 L-14,-22 L16,-4Z', C['W'][0]))
    o.append(pp(t, 'M-24,1 L24,1 L27,-17 L-28,-17Z', 'R', (-1, -7), 6)); return ''.join(o)

def hand_fist_back(t):
    """Right fist from the back of the hand: glove, four knuckles, the thumb tucked in front."""
    o = [rb(t, [(-26,-18,24), (-42,-40,24), (-36,-66,18)], 'S', 6, 5.5, .5)]
    for x, h in ((-25,-86), (-7,-94), (12,-92), (30,-82)): o.append(pp(t, f'M{x-10},{h+12} L{x-6},{h} L{x+6},{h} L{x+10},{h+12} L{x+10},-40 L{x-10},-40Z', 'S', (-5, -1), 5))
    o.append(pp(t, 'M-22,2 L-36,-26 L-37,-70 L38,-66 L37,-26 L22,2Z', 'W', (-9, -7), 5.5)); o.append(ln(t, 'M-16,-68 L-14,-54 M3,-68 L3,-52 M22,-67 L20,-53', C['W'][1], 5))
    o.append(pp(t, 'M-24,1 L24,1 L27,-17 L-28,-17Z', 'R', (-1, -7), 6)); return ''.join(o)

def arm(sh, el, wr, w=1.0, hand=None, turn=0, hs=1.0, patch=True):
    """Sleeve to just past the elbow, blue rib, bare forearm, hand. Joints in figure space."""
    f = ang(el, wr); o = [rb(I0, [mix(el, wr, .05)+(40*w,), mix(el, wr, .5)+(41*w,), wr+(30*w,)], 'S', 10, 9)]
    o.append(rb(I0, [mix(el, wr, .0)+(52*w,), mix(el, wr, .38)+(49*w,)], 'B', 10, 8, 0, 3))
    P = [mix(sh, el, -.2)+(34*w,), mix(sh, el, -.12)+(52*w,), mix(sh, el, .08)+(64*w,), mix(sh, el, .5)+(66*w,), mix(sh, el, .9)+(57*w,), mix(el, wr, .13)+(55*w,)]
    o.append(rb(I0, P, 'Y', 14, 9))
    if hand: o.append(hand(T(*wr, f + 90 + turn, hs)))
    return ''.join(o)

def boot(t, w=9, sock=True):
    """High-top from the inner side, toe to the right. Local origin = back lower corner of the sole, sole length 214."""
    o = []
    if sock is None: o.append(fl(t, 'M2,-158 Q50,-196 100,-162Z', INK, w))                                                    # nobody in it
    if sock: o.append(pp(t, 'M14,-150 L12,-190 L96,-196 L94,-150Z', 'R', (-8, -5), w))
    o.append(pp(t, 'M-2,-62 L-34,-74 L-44,-44 L-6,-30Z', 'D', (-5, -5), w, inside=fl(t, 'M-24,-90 L-12,-90 L-22,-20 L-34,-20Z', C['W'][1])))                     # heel rocket
    o.append(pp(t, 'M6,-140 L0,-164 Q50,-180 102,-168 L98,-140Z', 'W', (-8, -5), w))                                                                         # padded collar
    o.append(pp(t, 'M8,-144 Q52,-154 98,-146 L112,-104 Q134,-88 160,-82 Q204,-74 212,-40 L212,-28 L-2,-28 Q-8,-60 6,-90Z', 'Y', (-14, -10), w,
                inside=fl(t, 'M92,-57 L131,-51 L130,-42 L90,-47Z', C['YH']) + ln(t, 'M58,-28 Q62,-56 92,-70', C['Y'][1], 5)))
    o.append(pp(t, 'M150,-86 Q208,-78 214,-40 L214,-26 L142,-26 Q132,-60 150,-86Z', 'W', (-9, -7), 6))                                                       # toe cap
    for a in ('M106,-108 L78,-96', 'M121,-94 L94,-78', 'M139,-85 L114,-66'): o.append(line(t(a), C['R'][0], 9*t.sc, 4.5))
    o.append(pp(t, 'M-8,-34 L214,-34 L226,-14 L214,4 L-2,4 L-14,-10Z', 'D', (-6, -9), w, over=ln(t, 'M40,-8 L40,2 M84,-8 L84,2 M128,-8 L128,2 M172,-8 L172,2', INK, 6)))
    x, y = t.p(34, -76); o.append(bolt(x, y, 21*t.sc, 20)); o.append(ln(t, 'M8,-116 Q50,-124 92,-124', INK, 20*t.sc) + ln(t, 'M8,-116 Q50,-124 92,-124', C['R'][0], 10*t.sc)); o.append(bow(T(98, -126, 28, .92, up=t))); return ''.join(o)

def slipper(t, w=9):
    """Flat blue slipper from the side, toe to the right. Local origin = back lower corner of the sole, length 150."""
    o = [pp(t, 'M10,-34 L8,-92 L60,-92 L62,-34Z', 'R', (-8, -5), w)]
    o.append(pp(t, 'M0,-8 Q-6,-38 6,-58 Q36,-40 66,-54 Q84,-38 112,-34 Q148,-28 150,-8Z', 'B', (-12, -8), w))
    o.append(pp(t, 'M-6,-14 L150,-14 L156,-2 L148,6 L0,6 L-8,-2Z', 'W', (-6, -6), w)); return ''.join(o)

def sockfoot(t, w=9):
    """The foot without the boot: a red sock with a hole. Local origin = heel on the floor, ankle at (40,-120)."""
    return pp(t, 'M14,-130 L14,-78 Q-6,-44 2,-10 Q8,0 30,-1 L66,-7 L108,1 L148,1 Q164,-2 160,-20 Q146,-40 112,-50 Q78,-66 70,-92 L70,-130Z', 'R', (-11, -8), w, inside=ln(t, 'M10,-104 L74,-104 M10,-116 L74,-116', C['R'][1], 5),
              over=pp(t, 'M132,-34 Q140,-46 156,-38 Q176,-28 174,-10 Q170,2 152,2 Q138,-10 132,-34Z', 'S', (-4, -4), w*.62) + ln(t, 'M160,-24 Q168,-20 168,-12', C['W'][0], 5))

def bigsole(t, w=9):
    """The boot at Go Big size, sole first. Toe up, local origin = heel, about 520 long."""
    o = [pp(t, 'M-120,-14 L-176,26 L-206,-20 L-160,-60Z', 'D', (-8, -8), w)]
    o.append(pp(t, 'M-60,20 L-130,-6 Q-184,-34 -196,-76 L-262,-92 L-244,-226 L-156,-238 Q-124,-330 -76,-460 L40,-500 L60,-20Z', 'Y', (-22, -16), w, inside=fl(t, 'M-238,-190 L-226,-216 L-170,-220 L-180,-196Z', C['YH'])))
    o.append(pp(t, 'M-280,-86 L-260,-238 L-226,-234 L-246,-78Z', 'W', (-8, -5), w))
    o.append(pp(t, 'M-98,-368 Q-86,-470 -20,-520 L60,-500 L40,-360Z', 'W', (-12, -10), w))
    for a in ('M-124,-296 L-70,-272', 'M-110,-340 L-60,-318'): o.append(line(t(a), C['R'][0], 17*t.sc, w*.6))
    sole = 'M10,24 Q-74,18 -84,-70 Q-88,-150 -66,-230 Q-104,-330 -86,-420 Q-58,-528 38,-532 Q134,-530 142,-420 Q150,-320 112,-232 Q126,-150 112,-60 Q96,24 10,24Z'
    o.append(pp(t, sole, (C['D'][0], C['D'][1]), (-14, -12), w*1.3, inside=''.join(ln(t, f'M-120,{y+34} L18,{y-14} L170,{y+34}', '#5d5580', 17) for y in (-450,-390,-330)) + ''.join(ln(t, f'M-120,{y+24} L14,{y-14} L170,{y+24}', '#5d5580', 17) for y in (-120,-66,-12))
                + ln(t, 'M-90,-232 L140,-232', INK, 7) + ln(t, 'M-90,-176 L140,-176', INK, 7)))
    x, y = t.p(-146, -128); o.append(bolt(x, y, 40*t.sc, 20)); o.append(bow(T(-162, -248, -30, 1.7, up=t), 5)); return ''.join(o)

def torso(t):
    """Neck, jacket and collar in the hero's own coordinates (hem centre 386,350)."""
    o = [pp(t, 'M318,216 L322,170 L380,176 L388,232 L352,240Z', 'S', (-24, -4)), pp(t, 'M326,352 L440,320 L446,350 L332,384Z', 'B', (-3, -9), 8)]
    o.append(pp(t, 'M272,262 Q290,226 330,214 L356,238 L388,208 L406,216 Q430,262 442,330 L330,364 Q300,322 272,262Z', 'Y', (-22, -10), 9, inside=fl(t, 'M262,262 L300,276 Q330,320 366,356 L320,384Z', C['B'][0]) + ln(t, 'M299,274 Q330,320 368,359', INK, 6) + ln(t, 'M364,238 Q398,280 412,342', INK, 6)))
    o.append(pp(t, 'M322,220 L314,196 L330,188 Q340,216 366,232 L356,252Z', 'Y', (-6, -5), 8)); o.append(pp(t, 'M366,236 L378,196 L392,190 L396,214 L378,244Z', 'Y', (-6, -5), 8)); return ''.join(o)
def merge(a, b, over=''):
    """Two parts as one shape: one ink line round both, none between them."""
    s = ''.join(flat(q[0], q[2], q[4]*.98) for q in (a, b))
    for d, f, sh, off, w in (a, b): i = _id(); s += f'<clipPath id="{i}"><path d="{d}"/></clipPath><g clip-path="url(#{i})"><path d="{d}" fill="{sh}"/><path d="{d}" fill="{f}" transform="translate({off[0]:.1f},{off[1]:.1f})"/></g>'
    return s + over
def leg(hip, knee, ank, w=1.0, hips=None):
    P = [mix(hip, knee, -.14)+(70*w,), hip+(104*w,), mix(hip, knee, .35)+(108*w,), mix(hip, knee, .66)+(95*w,), mix(hip, knee, .94)+(83*w,), mix(knee, ank, .1)+(80*w,), mix(knee, ank, .55)+(76*w,), ank+(64*w,)]
    a, b = ang(hip, knee), ang(knee, ank); T0 = T(*knee, (a + b)/2 - 90)
    q = rb(I0, P, 'W', 18, 9, 0, 5, hips is not None)
    return (merge(hips, q, flat(oval(hip[0], hip[1]-3, 47, 45), C['W'][0])) if hips else q) + ln(T0, 'M-22,-12 Q-6,-4 4,-10 M-26,6 Q-8,14 8,6', C['W'][1], 6)
def at(ank, rot, sc, ax, ay):
    """Transform that puts the ankle point (ax, ay) of a shoe on the end of the leg."""
    t = T(0, 0, rot, sc); x, y = t.p(ax, ay); return T(ank[0] - x, ank[1] - y, rot, sc)
def fig(hem, rot, far, near, foot, slip, hd, armN, armF, mood='grin', tail=None, extra='', mid='', under=''):
    """A whole figure from joints. hem = middle of the jacket hem, rot = lean. far / near = (knee, ankle); foot = (drawing function, turn, size) for the boot or the sock; slip = turn of the slipper; hd = T of the head; armN / armF = (elbow, wrist, hand, turn)."""
    b = T(-386, -350, up=T(*hem, rot + 16)); f, fr, fs = foot; ax, ay = {'boot': (52,-176), 'sockfoot': (42,-116)}.get(f.__name__, (-250,-156))
    hb, hf = head(hd, mood, 'whip', 0, tail); hn = b.p(376, 424)
    hips = b('M330,362 L442,332 Q456,372 452,412 Q440,462 396,474 Q340,470 322,424Z'), *C['W'], (-14, -6), 9
    return ''.join([under, hb, arm(b.p(392,232), *armF[:2], .92, armF[2], armF[3], .92), leg(b.p(414,412), *far), f(at(far[1], fr, fs, ax, ay)), mid, slipper(at(near[1], slip, .93, 34, -80)),
                    leg(hn, *near, 1.0, hips), torso(b), arm(b.p(286,260), *armN[:2], 1.0, armN[2], armN[3], 1.0), hf, extra])

def lace_line(pts, w=11):
    s = spline(pts, 10); d = 'M' + ' L'.join('%.1f,%.1f' % p[:2] for p in s); a, b = s[-3], s[-1]; l = math.hypot(b[0]-a[0], b[1]-a[1]); u = ((b[0]-a[0])/l, (b[1]-a[1])/l)
    return line(d, C['R'][0], w, 7) + line(f'M{b[0]:.1f},{b[1]:.1f} L{b[0]+u[0]*18:.1f},{b[1]+u[1]*18:.1f}', C['W'][0], w*.8, 6)

# ------------------------------------------------------------------ the figures (box about 800 wide)
def hero(hair='whip'):
    o = []
    o.append(aura('M600,640 Q556,690 474,676 Q516,726 568,718 Q520,770 416,756 Q470,806 560,782 Q550,812 512,830 Q606,834 654,766 Q664,790 652,816 Q712,776 716,690 Q712,650 708,596 L680,600Z',
                  'M610,660 Q576,704 532,702 Q572,728 614,718 Q578,760 512,768 Q584,782 634,740 Q640,760 635,776 Q684,740 690,680 L680,620Z', C['A'], C['AP']))
    hb, hf = head(T(292, 102, 6, 1.0), 'grin', hair); o.append(hb)
    o.append(arm((392,230), (456,142), (500,70), .92, hand_fist, 2, .92))
    # kicking leg (her left, the far hip), boot towards us
    o.append(lace_line([(556,606), (510,646), (452,628), (404,640), (388,690), (352,728)]))
    o.append(part('M400,352 L462,386 L522,414 Q552,428 566,456 L570,484 L512,574 L498,580 L436,540 L352,470Z', *C['W'], (-8, -24), 9, over=line('M520,432 Q506,452 508,474 M536,440 Q526,452 526,464', C['W'][1], 6)))
    o.append(boot(T(640, 692, -53, 1.08), 9, False))
    # trailing leg (her right, the near hip) and slipper
    o.append(slipper(T(150, 634, 80, .98)))
    o.append(part('M334,366 L436,336 L452,384 Q444,450 402,504 L336,596 L252,676 L204,632 L264,552 Q316,474 322,430Z', *C['W'], (-16, -12), 9, over=line('M282,560 Q300,572 304,590 M296,544 Q312,552 318,564', C['W'][1], 6)))
    o.append(torso(I0)); o.append(arm((286,260), (176,284), (94,338), 1.0, hand_open, 4, 1.0))
    o.append(flat('M288,240 L290.5,233.4 L298,233.8 L304,229.4 L315.5,222.8 L318,228 L330,240 L330,254 L318.8,254 Q315,266 308.6,272 L300,258Z', C['Y'][0])); o.append(hf)
    return ''.join(o)
def idle():
    """Standing guard, for the size comparison on every sheet. Floor y 862, top of the hair y 85 = 16 units. Narrow on purpose, so that it fits beside the others."""
    t = [(-66,-100,28), (-104,-114,46), (-144,-88,56), (-166,-34,57), (-172,24,47), (-150,70,27), (-108,78,0)]
    return fig((300,440), -3, ((408,612), (424,690)), ((262,624), (190,768)), (boot, 0, .96), 8, T(306, 212, 3), ((200,466), (308,496), hand_fist_back, -36), ((430,424), (500,336), hand_fist, 0), 'smile', t,
               under=aura('M400,852 Q310,856 258,826 Q314,818 330,790 Q280,772 260,706 Q318,748 352,738 Q330,684 354,624 Q376,690 430,704 L430,850Z', 'M400,846 Q330,846 298,832 Q344,822 362,794 Q320,776 302,752 Q346,772 378,758 Q362,722 364,690 Q384,724 430,736 L430,846Z', C['A'], C['AP']),
               mid=lace_line([(382,770), (356,808), (316,842), (268,852), (240,846)]))
def stone():
    """Skipping Stone: she rides the boot over the ground like a flat stone over water."""
    t = [(-66,-100,28), (-110,-116,50), (-168,-98,62), (-222,-62,60), (-272,-66,48), (-300,-106,26), (-286,-152,0)]
    ring = ''.join(line(oval(x, 866, r, r*.16), c, 8) for x, r, c in ((450, 150, '#ffffff'), (170, 100, '#ffffff'), (-30, 62, '#ffffff')))
    return fig((330,420), -12, ((470,570), (400,660)), ((492,470), (596,572)), (boot, -7, .98), 12, T(306, 186, -2), ((140,290), (60,236), hand_open, 0), ((490,330), (578,268), hand_open, 8), 'shout', t,
               under=ring + aura('M440,840 Q330,868 196,846 Q262,838 286,816 Q180,816 76,758 Q190,772 262,748 Q206,730 168,676 Q250,716 322,706 Q300,680 298,650 Q352,700 430,700Z', 'M440,824 Q360,846 270,838 Q318,824 334,802 Q250,802 176,776 Q260,782 322,758 Q290,744 268,722 Q330,742 430,728Z', C['A'], C['AP']),
               extra=lace_line([(374,738), (326,716), (272,742), (218,716), (162,724)]))
def rocket():
    """Rocket Heel: the heel lifts her up in a high arc."""
    t = [(-66,-100,28), (-112,-104,50), (-160,-66,62), (-186,-4,60), (-226,42,46), (-272,44,24), (-300,14,0)]
    return fig((372,392), 16, ((316,560), (232,684)), ((536,446), (526,578)), (boot, -42, .98), 44, T(436, 148, 8), ((232,356), (150,426), hand_open, 6), ((552,206), (600,112), hand_fist, 0), 'shout', t,
               under=aura('M290,820 Q240,860 166,856 Q204,888 252,886 Q194,950 98,960 Q170,990 252,960 Q230,1020 170,1060 Q280,1040 320,960 Q334,1000 320,1044 Q394,970 386,850 L370,770Z', 'M296,842 Q266,872 222,876 Q252,898 286,894 Q252,944 198,960 Q260,964 306,926 Q306,970 282,1006 Q340,964 356,890 L360,790Z', C['A'], C['AP']),
               mid=lace_line([(196,742), (150,752), (136,800), (88,822), (72,872)]))
def kick():
    """The boot has just left: red sock with a hole, no fire."""
    t = [(-66,-100,28), (-112,-108,50), (-166,-76,62), (-206,-24,60), (-250,2,46), (-292,-18,24), (-304,-62,0)]
    return fig((300,430), -20, ((452,452), (572,396)), ((306,620), (254,768)), (sockfoot, -84, .95), 0, T(256, 206, -6), ((126,470), (44,410), hand_open, 10), ((440,290), (520,232), hand_fist, 0), 'grin', t)
def run():
    """Free of the boot: long steps, the lace in her fist."""
    t = [(-66,-100,28), (-112,-112,50), (-170,-88,62), (-226,-60,58), (-278,-72,46), (-306,-112,24), (-288,-156,0)]
    return fig((318,430), 22, ((486,528), (530,690)), ((300,616), (152,676)), (sockfoot, -12, .95), 66, T(440, 210, 4), ((226,408), (112,392), hand_fist_back, -8), ((548,416), (640,352), hand_fist, 0), 'grin', t)
def big():
    """Go Big: the sole comes at us. Everything else stays her own size."""
    t = [(-66,-100,28), (-112,-108,50), (-166,-76,62), (-206,-24,60), (-250,2,46), (-292,-18,24), (-304,-62,0)]
    return fig((250,470), -26, ((380,480), (440,452)), ((300,650), (236,790)), (bigsole, 12, 1.0), 0, T(190, 250, -10), ((84,520), (10,470), hand_open, 10), ((360,290), (400,200), hand_fist, 0), 'shout', t,
               under=aura('M640,680 Q610,840 400,800 Q480,784 506,740 Q400,750 330,690 L470,330 Q430,240 460,130 Q492,210 560,214 Q520,110 590,10 Q606,110 680,130 Q690,60 760,20 Q750,90 800,150 L820,400Z', 'M630,680 Q600,802 500,794 Q550,760 566,710 L520,340 Q484,280 484,220 Q520,266 590,262 Q564,170 590,100 Q620,164 700,180 Q720,130 744,96 Q746,140 780,180 L800,400Z', C['A'], C['AP']))
FIG = dict(hero=hero, idle=idle, stone=stone, rocket=rocket, kick=kick, run=run, big=big)

def show(name, under=False):
    svg = FIG[name](); u = picture(os.path.join(TMP, 'old/_skip_hero.png'), 0, 0, 765).replace('<image', '<image opacity=".45"') if under else ''
    os.makedirs(TMP, exist_ok=True); sheet(os.path.join(TMP, f'skip_{name}.png'), group(svg + u, 80, 60), 960, 960, None)

# ------------------------------------------------------------------ the sheets
def make(out):
    sw = [(C[k][0], n) for k, n in (('Y','Sun'), ('W','Cream'), ('R','Tomato'), ('B','Blue'), ('S','Brown'), ('D','Sole'))] + [(BRASS, 'Brass'), (C['A'], 'Aura')]
    fl_y = 936; k = .305
    stage = f'<path d="M900,{fl_y} L1426,{fl_y} L1426,{fl_y+20} L1404,{fl_y+36} L900,{fl_y+36}Z" fill="#e9d8b4" stroke="{INK}" stroke-width="7" stroke-linejoin="round"/><path d="M904,{fl_y+15} L1422,{fl_y+15}" stroke="{BRASS}" stroke-width="6"/>'
    kx, rx, by = 926, 1186, fl_y - 862*k                                  # where the kick and the run stand
    b = boot(T(0, 0, 0, .98), 9, None)
    free = group(aura('M30,-10 Q-70,-6 -118,-40 Q-66,-44 -50,-66 Q-104,-86 -122,-146 Q-70,-108 -30,-116 Q-46,-164 -28,-212 Q0,-164 60,-160Z', 'M30,-14 Q-40,-14 -76,-32 Q-34,-44 -22,-70 Q-60,-88 -78,-112 Q-40,-96 -6,-102 Q-18,-132 -14,-158 Q8,-128 60,-120Z', C['A'], C['AP']) + b, 1106, fl_y - 5*k, k)
    arc = f'<path d="M1140,768 Q1170,790 1157,846" fill="none" stroke="{INK}" stroke-width="5" stroke-dasharray="11 9"/><path d="M1146,844 L1154,866 L1168,848Z" fill="{INK}"/>'
    rope = line(f'M1144,902 Q1188,934 1203,866 Q1211,826 {rx+66*k:.0f},{by+420*k:.0f} L{rx+62*k:.0f},{by+352*k:.0f} q -3,-12 -14,-9', C['R'][0], 4, 2.4)
    body = ('<ellipse cx="430" cy="1002" rx="250" ry="17" fill="#8fb4bd"/>' + group(hero(), 80, 246, .92)
        + title('SKIP', 60, 112, 92) + note('The left boot. Hero, acrobat, light weight. Concept sketch, not a game model.', 64, 152, 27)
        + title('IN MOTION', 900, 215) + group(stone(), 936, 262, .355) + note('Skipping Stone', 1054, 606, 21, 'middle') + group(rocket(), 1204, 240, .325) + note('Rocket Heel', 1320, 606, 21, 'middle')
        + title('IN BLACK', 1470, 215) + group(black(hero()), 1484, 264, .355)
        + title('KICKS THE BOOT OFF', 900, 664) + stage + group(kick(), kx, by, k) + free + arc + rope + group(run(), rx, by, k) + note('Faster without it. The lace brings it home.', 900, 1001)
        + title('GO BIG: THE BOOT', 1450, 664) + group(big(), 1482, 702, .33)
        + swatches(sw, 900, 1022) + note('One boot, one slipper. The other boot is still out there.', 64, 1056) + note('The spare lace holds her hair.', 64, 1088))
    sheet(out, body)
def alone(svg, out, w, h):
    """One figure on a clear ground (cut from a flat key colour, so no browser setting is needed)."""
    import numpy as np
    from PIL import Image
    im = []
    for bg in ('#000000', '#ffffff'):
        sheet(os.path.join(TMP, '_a.png'), svg, w, h, None, bg); im.append(np.asarray(Image.open(os.path.join(TMP, '_a.png')).convert('RGB')).astype(float)/255)
    a = np.clip(1 - (im[1] - im[0]).max(axis=2), 0, 1); c = im[0]/np.maximum(a, 1e-3)[..., None]
    Image.fromarray((np.dstack([np.clip(c, 0, 1), a])*255 + .5).astype('uint8'), 'RGBA').save(out)
def extras():
    k = 409/818                                                          # same frame as _skip_idle.png from the game: 428 px high, feet at 423, top at 14
    alone(group(idle(), -46, 423 - 867*k, k), os.path.join(PICS, '_skip_idle_drawn.png'), 256, 428)
    b = title('SKIP: FOUR COLOURS', 60, 92, 56)
    for i, n in enumerate(PAL):
        C.update(PAL[n]); x = 60 + i*430
        b += f'<ellipse cx="{x+190}" cy="790" rx="190" ry="14" fill="#8fb4bd"/>' + group(idle(), x - 40, 140, .76) + title(n.upper(), x, 880, 34) + swatches([(C['Y'][0], ''), (C['W'][0], ''), (C['R'][0], ''), (C['B'][0], ''), (C['A'], '')], x, 902, 56, 10)
    C.update(PAL['Sunny']); sheet(os.path.join(PICS, '_skip_colours.png'), b, 1800, 1000, 790)
    small()
def small():
    """Small sizes: each figure so that a standing Skip is 128 or 64 px tall, in colour and in black. Second row: the two ideas for the hair."""
    b = title('SMALL SIZES', 40, 56, 34); f = [hero(), stone(), rocket(), kick(), run(), big(), idle()]
    for j, px in enumerate((128, 64)):
        for i, g in enumerate(f): b += group(g, 50 + i*(185 if j == 0 else 92), 84 + j*180, px/782) + group(black(g), (50 + i*96 + 690) if j else 50 + i*185, 84 + (180 if j else 330), px/782)
    b += title('HAIR: TWO WAYS', 40, 640, 34)
    for i, (h, t) in enumerate((('whip', 'A. Tied with the spare lace (used on the sheet)'), ('spikes', 'B. Loose, three hard spikes, no lock past the brow'))):
        x = 40 + i*680; v = hero(h); b += group(v, x + 60, 700, .42) + group(black(v), x + 420, 700, 128/782) + group(black(v), x + 580, 700, 64/782) + group(v, x + 430, 880, 64/782) + note(t, x, 1080, 22)
    sheet(os.path.join(PICS, '_skip_thumbs.png'), b, 1400, 1110, None)
def contact(names, out, k=.62):
    sheet(out, ''.join(group(FIG[n](), 60 + (i % 3)*600, 70 + (i//3)*640, k) for i, n in enumerate(names)), 1800, 1300, None)
if __name__ == '__main__':
    if len(sys.argv) == 1: make(os.path.join(PICS, 'skip.png')); extras(); sys.exit()
    a = sys.argv[1:]
    if a[:1] == ['contact']: contact(['idle','stone','rocket','kick','run','big'], os.path.join(TMP, 'skip_contact.png')); sys.exit()
    show(a[0] if a else 'hero', 'under' in a)

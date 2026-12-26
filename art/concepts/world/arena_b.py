"""Arena B, above the rings: a landing deck glides over the ring of a giant planet while a star rises behind it. Painted by code, 1920 x 1080, as the match camera sees it.
python3 art/concepts/world/arena_b.py        -> out/world/arena_b.png, arena_b_far.png (camera far back), arena_b_grey.png (320 x 180). 30 s of work, more when the machine is busy. Add: fast = coarse sky, keep = reuse the last sky.
python3 art/concepts/world/arena_b.py phone  -> out/world/arena_b_phone.png (844 x 390)
World units as in the game: 1 u = 0.1 Godot units, x right, y up, z towards us, floor at y 0. The deck is projected with the game's own lens (20 degrees)."""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import arena_b_sky as sky
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))); OUT = ROOT+'/out/world'; FIG = ROOT+'/out/concepts/v2/approved'
W, H, S = 1920, 1080, 3                                                       # W may be set wider for a phone: the middle stays in place
INK = '#1a1440'; PEARL = '#f7f3f6'; PEARL2 = '#ded8ea'; PEARL3 = '#a9a3cf'; DEEP = '#6a64a8'; GRAPH = '#2b2a55'; GRAPH2 = '#1d1b40'; GRAPH3 = '#454480'; LINE = '#f2ffff'; HALO = '#6fe0ff'; WARM = '#ffe9c8'; ICE = '#bdeaff'

class Cam:
    def __init__(s, high, cx, cy): s.vh, s.cx, s.cy = high, cx, cy; s.d = high/(2*np.tan(np.radians(10)))
    def __call__(s, x, y, z=0): k = s.d/(s.d-z)*H/s.vh; return W/2+(x-s.cx)*k, 540-(y-s.cy)*k
    def size(s, z=0): return s.d/(s.d-z)*H/s.vh
class Far:
    """The same deck, very far away: placed by hand on the screen."""
    def __init__(s, x, y, k, tilt=0.0): s.x, s.y, s.k, s.t = x, y, k, tilt
    def __call__(s, x, y, z=0): return s.x+(x+z*.25)*s.k, s.y-(y+z*-.16+x*s.t)*s.k
    def size(s, z=0): return s.k

class Layer:
    def __init__(s): s.im = Image.new('RGBA', (W*S, H*S), (0, 0, 0, 0)); s.d = ImageDraw.Draw(s.im)
    def poly(s, pts, fill, ink=0):
        q = [(x*S, y*S) for x, y in pts]; s.d.polygon(q, fill=fill)
        if ink: s.line(pts+[pts[0]], INK, ink)
    def line(s, pts, col, w, cap=True):
        """A stroke as one clean shape: PIL's own thick lines have steps in them."""
        q = np.array(pts, float)*S; h = max(.5, w*S/2); keep = np.r_[True, np.hypot(*np.diff(q, axis=0).T) > 1e-6]; q = q[keep]
        if len(q) < 2: return
        t = np.diff(q, axis=0); t /= np.hypot(*t.T)[:, None]; n = np.stack([-t[:, 1], t[:, 0]], 1); m = np.vstack([n[:1], n[:-1]+n[1:], n[-1:]]); l = np.hypot(*m.T)[:, None]; m = m/np.maximum(l, .3); m[1:-1] *= np.where(l[1:-1] > 1.4, 2/np.maximum(l[1:-1], 1), 1)
        s.d.polygon([tuple(p) for p in np.vstack([q+m*h, (q-m*h)[::-1]])], fill=col)
        if cap and h > 1.2:
            for x, y in [q[0], q[-1]]+list(q[1:-1][l[1:-1, 0] < 1.8]): s.d.ellipse((x-h, y-h, x+h, y+h), fill=col)
    def small(s): return s.im.convert('RGBa').resize((W, H), Image.BOX).convert('RGBA')
    def over(s, other): s.im.alpha_composite(other.im)

def glow(shape, radius, gain=1.0):
    """Soft light round a drawn line. Small picture, blurred: cheap."""
    a = shape.resize((W//2, H//2), Image.BOX); a = a.convert('RGBa').filter(ImageFilter.GaussianBlur(radius/2)).convert('RGBA'); r, g, b, al = a.split(); al = al.point(lambda v: min(255, int(v*gain))); return Image.merge('RGBA', (r, g, b, al)).resize((W, H), Image.BILINEAR)

def sym(half): return half+[(-x, y, z) for x, y, z in reversed(half)]
def put(L, c, pts, fill, ink=0): L.poly([c(*p) for p in pts], fill, ink)
def arc(c, r, y, a0, a1, z0=0, x0=0, n=60, squash=1.0): return [c(x0+r*np.cos(a), y, z0+r*np.sin(a)*squash) for a in np.linspace(np.radians(a0), np.radians(a1), n)]     # 90 degrees = nearest to us

def spire(L, G, c, x, y, half, deep, neck, z=9, lean=1.0):
    """The body under every deck: two concave sides that run together into one point, three facets, a seam of light in the front one."""
    k = c.size(); t = np.linspace(0, 1, 40); X = half*(1-t)**2.6*.86+neck*(1-t)*.9+half*.0; X[0] = half; Y = y-deep*(.10+.90*(1-(1-t)**1.05)); Y = y-deep*(1-(1-t)**1.0)*1.0
    Y = y-deep*t**1.55; X = half*(1-t)**3.2+neck*(1-t)**.9*t**.35; zz = z*(1-t)
    P = lambda f, a=0, b=40: [c(x+f*X[i], Y[i], zz[i]) for i in range(a, b)]
    def face(f0, f1, col, a=0, b=40): L.poly(P(f0, a, b)+P(f1, a, b)[::-1], col)
    L.line(P(-1)+P(1)[::-1], INK, .62*k)
    face(-1, -.34, PEARL); face(-.34, .34, PEARL2); face(.34, 1, PEARL3)
    a = 21; face(-1, -.34, GRAPH3, a); face(-.34, .34, GRAPH, a); face(.34, 1, GRAPH2, a); L.line([P(-1)[a], P(-.34)[a], P(.34)[a], P(1)[a]], LINE, .32*k)
    L.line(P(.985, 3), ICE, .34*k); L.line(P(-.985, 2), WARM, .5*k)                                                                                       # the ice below throws light back
    for f in (-.34, .34): L.line(P(f), DEEP, .14*k)
    s = [c(x, Y[i], zz[i]) for i in range(9, 39)]; w = np.sin(np.linspace(.12, 1, 30)*np.pi)**.8*neck*.20; q = [(px-ww*k, py) for (px, py), ww in zip(s, w)]+[(px+ww*k, py) for (px, py), ww in zip(s, w)][::-1]; L.poly(q, HALO); G.poly(q, HALO); L.poly([(px+(s[i % 30][0]-px)*.45 if i < 30 else px+(s[59-i][0]-px)*.45, py) for i, (px, py) in enumerate(q)], LINE)

def halo(L, G, c, x, y, r, w, front, cap=False):
    """The ring of light that carries a deck. It leans like the ring of the planet. Drawn in two halves, the body goes between."""
    k = c.size(); a0, a1 = (0, 180) if front else (180, 360); wide = np.linspace(np.radians(a0-6), np.radians(a1+6), 96); e = [c(x+r*np.cos(a), y-.10*r*np.cos(a), r*np.sin(a)*1.05) for a in np.linspace(np.radians(a0), np.radians(a1), 90)]
    o = [c(x+r*np.cos(a), y-.10*r*np.cos(a), r*np.sin(a)*1.05) for a in wide]; L.line(e, INK, (w+.55)*k, cap or not front); e = o if front and not cap else e; L.line(e, PEARL if front else PEARL3, w*k, cap or not front); L.line([(a, b+w*.22*k) for a, b in e], PEARL3 if front else DEEP, w*.5*k); L.line([(a, b-w*.04*k) for a, b in e], LINE if front else ICE, w*.34*k); G.line(e, HALO, w*(1.0 if front else .6)*k)

def main_deck(L, G, c):
    """160 u wide. Above: one clean field. In front: a dark band with the line of light. Below: a body like an upturned spire, and round it the ring of light that carries it."""
    k = c.size(); ink = .30*k; thin = .16*k
    halo(L, G, c, 0, -15.5, 43, 1.5, 0); spire(L, G, c, 0, -3.0, 72, 24.5, 15, 12)
    # ---- the field you stand on, seen a little from above
    rim = [(-80, 0, 3), (-75, 0, 14), (75, 0, 14), (80, 0, 3), (80, 0, -3), (73, 0, -16), (-73, 0, -16), (-80, 0, -3)]
    put(L, c, rim, PEARL2, ink*.7); put(L, c, [(-80, 0, 3), (-75, 0, 14), (30, 0, 14), (8, 0, -16), (-73, 0, -16), (-80, 0, -3)], PEARL)
    for x in (-55, 55): L.line([c(x*.96, 0, -15.6), c(x, 0, 13)], PEARL3, thin)
    for a in (12, 192): L.line(arc(c, 34, 0, a, a+156, z0=-1, squash=.34), HALO, .24*k)
    put(L, c, [(-80, 0, 3), (-75, 0, 14), (-66, 0, 14), (-70, 0, -16), (-73, 0, -16), (-80, 0, -3)], WARM)
    # ---- the edge: dark band, line of light
    put(L, c, [(-80, 0, 3), (-75, 0, 14), (75, 0, 14), (80, 0, 3), (79, -2.2, 3), (74, -4.0, 13), (-74, -4.0, 13), (-79, -2.2, 3)], GRAPH, ink)
    put(L, c, [(-74.8, -3.1, 13.4), (74.8, -3.1, 13.4), (74, -4.0, 13), (-74, -4.0, 13)], GRAPH3)
    for q in (-1, 1): L.line([c(q*46, -1.2, 14), c(q*46, -4.0, 13)], GRAPH2, thin*1.4); L.line([c(q*66, -2.15, 13.8), c(q*62, -2.15, 13.8)], WARM, .5*k, False); L.line([c(q*60.4, -2.15, 13.8), c(q*59.2, -2.15, 13.8)], WARM, .5*k, False)
    e = [c(-80, -.45, 3), c(-75, -.45, 14), c(75, -.45, 14), c(80, -.45, 3)]; L.line(e, HALO, 1.35*k); L.line(e, LINE, .85*k); G.line(e, HALO, 2.2*k)
    halo(L, G, c, 0, -15.5, 43, 1.7, 1)

def platform(L, G, c, x, y, half):
    """The same thing small: field, dark band with the line of light, spire, ring."""
    k = c.size(); ink = .28*k; p = lambda a, b, z=0: (x+a, y+b, z); w = half
    halo(L, G, c, x, y-5.0, w*.50, .7, 0); spire(L, G, c, x, y-1.6, w-3, 7.6, 4.0, 7)
    put(L, c, [p(-w, 0, 2), p(-w+2, 0, 8), p(w-2, 0, 8), p(w, 0, 2), p(w, 0, -2), p(w-3, 0, -9), p(-w+3, 0, -9), p(-w, 0, -2)], PEARL, ink*.7)
    put(L, c, [p(-w, 0, 2), p(-w+2, 0, 8), p(w-2, 0, 8), p(w, 0, 2), p(w-.5, -1.2, 2), p(w-2.5, -2.3, 8), p(-w+2.5, -2.3, 8), p(-w+.5, -1.2, 2)], GRAPH, ink)
    e = [c(*p(-w, -.4, 2)), c(*p(-w+2, -.4, 8)), c(*p(w-2, -.4, 8)), c(*p(w, -.4, 2))]; L.line(e, HALO, 1.2*k); L.line(e, LINE, .78*k); G.line(e, HALO, 2.0*k)
    halo(L, G, c, x, y-5.0, w*.50, .8, 1, True)

ICES = {'light': ('#ffffff', '#cfeefb', '#7fb6e4', '#4a5fb8'), 'dark': ('#8a90e0', '#4e50ac', '#323086', '#23215f'), 'near': ('#eaf8ff', '#8cc4ec', '#4556b0', '#252466')}
def ice(L, x, y, r, seed, kind='light', ink=0):
    """One piece of ice: a broken stone with four flat tones, light from the upper left."""
    g = np.random.default_rng(seed); n = int(g.integers(7, 10)); a = np.sort((np.arange(n)+g.uniform(-.32, .32, n))/n*2*np.pi); rr = r*g.uniform(.74, 1.08, n); flat = g.uniform(.55, .8); tilt = g.uniform(-.4, .4)
    P = np.stack([np.cos(a)*rr, np.sin(a)*rr*flat], 1); R = np.array([[np.cos(tilt), -np.sin(tilt)], [np.sin(tilt), np.cos(tilt)]]); P = P@R; core = P*.50+np.array([-.16, -.13])*r+g.uniform(-.06, .06, (n, 2))*r; C = ICES[kind]; at = np.array([x, y])
    if ink: L.line([tuple(p+at) for p in P]+[tuple(P[0]+at)], INK, ink*2)
    for i in range(n):
        j = (i+1) % n; e = (P[i]+P[j])/2; l = -(e@np.array([.62, .78]))/r; col = C[0] if l > .42 else C[1] if l > .02 else C[2] if l > -.5 else C[3]; L.poly([tuple(p+at) for p in (P[i], P[j], core[j], core[i])], col)
    L.poly([tuple(p+at) for p in core], C[1]); h = core[:max(3, n//2)]; L.poly([tuple(p+at) for p in core[np.argsort(core@np.array([.6, .8]))[:max(3, n//2)]]][:3], C[0])

def field(L):
    """Ice that floats on the lanes of the ring, sorted from far to near. In the game: one MultiMesh."""
    g = np.random.default_rng(77); all_ = []
    for i in range(16000):
        r = 1.545+1.35*g.random()**1.2; th = g.uniform(-np.pi, np.pi); q = sky.ring_point(r, th, g.uniform(.0, .012))
        if 1.85 < r < 1.94 or not q or not (-250 < q[0] < 2170 and 560 < q[1] < 1130): continue
        size = .0013+.0135*g.random()**9; px = size*q[2]
        if px > 1.6: all_.append((q[2], q[0], q[1], px, q[3], i))
    for _, x, y, px, dark, i in sorted(all_): ice(L, x+(W-1920)/2, y, px, i, 'dark' if dark else 'light')
    return len(all_)

NEAR = [(-108, -47, 10, 5.5, 1), (-74, -46, -20, 3.6, 2), (-128, -34, -40, 3.4, 3), (-36, -49, 14, 5, 4), (98, -49, 20, 6.5, 5), (126, -44, -20, 3.4, 6), (62, -52, 10, 4, 7), (20, -60, -10, 3.4, 8), (-6, -66, 0, 5, 9), (150, -50, 40, 9, 10), (-160, -40, 10, 7, 12)]      # x, y, z, radius, seed
def near_ice(L, c):
    for x, y, z, r, s in NEAR: px, py = c(x, y, z); ice(L, px, py, r*c.size(z), s+100, 'near', .22*c.size(z))

# ---- fighters: name, x and y of the lowest point, mirrored, does it stand on something
CAST = [('skip', -41, 27, 0, 1), ('high_five', 20, 0, 0, 1), ('qualm', -26, 3.2, 1, 0), ('humph', 45, 49, 0, 0)]
def stand_in(n, f):
    """Qualm is being redrawn: near black, cold light. Until then her old figure without the bolt, with the red cloth turned near black, so that the test is a fair one."""
    if n != 'qualm': return f
    a = np.asarray(f).astype(np.float32); a[1096:, :, 3] = 0; r, g, b = a[..., 0], a[..., 1], a[..., 2]; v = a[..., :3].max(-1); red = (r > 1.25*b) & (r > 1.6*g) & (v < 150); dark = np.stack([v*.20+8, v*.20+8, v*.42+22], -1); a[..., :3] = np.where(red[..., None], dark, a[..., :3]); return Image.fromarray(a.astype(np.uint8))
def fighters(img, c, grey_line=True):
    for n, x, y, flip, stands in CAST:
        f = Image.open(f'{FIG}/{n}_figure.png').convert('RGBA'); f = stand_in(n, f); f = f.crop(f.getbbox()); f = f.transpose(Image.FLIP_LEFT_RIGHT) if flip else f; k = c.size()/40; f = f.convert('RGBa').resize((max(1, round(f.width*k)), max(1, round(f.height*k))), Image.LANCZOS).convert('RGBA')
        px, py = c(x, y); X, Y = round(px-f.width/2), round(py-f.height+.9*c.size()*stands)
        if y < 10:
            sh = Image.new('RGBA', (W, H), (0, 0, 0, 0)); u = c.size(); gx, gy = c(x, 0); w = (9 if n == 'high_five' else 6)*u; ImageDraw.Draw(sh).ellipse((gx-w, gy-.10*w, gx+w, gy+.10*w), fill=(58, 48, 120, 120)); img.alpha_composite(sh)
        a = np.asarray(f.getchannel('A'), np.float32)/255; r = max(1.0, .17*c.size()); pad = 6; a = np.pad(a, pad); yy, xx = np.mgrid[-pad:pad+1, -pad:pad+1]; disc = np.clip(r+.5-np.hypot(xx, yy), 0, 1)
        from scipy.ndimage import grey_dilation; b = np.zeros_like(a)
        for i, j in zip(*np.nonzero(disc)): b = np.maximum(b, np.roll(a, (i-pad, j-pad), (0, 1))*disc[i, j])
        line = np.zeros(b.shape+(4,), np.uint8); line[..., :3] = (232, 246, 255); line[..., 3] = (b*225).astype(np.uint8); img.alpha_composite(Image.fromarray(line), (X-pad, Y-pad)) if X-pad >= 0 else None; img.alpha_composite(f, (X, Y))

def to_img(a): return Image.fromarray((np.clip(a, 0, 1)*255+.5).astype(np.uint8)).convert('RGBA')
def picture(back, c, cast=True):
    img = back.copy(); G = Layer(); L = Layer(); main_deck(L, G, c)
    for x, y, h in ((-41, 27, 19), (41, 27, 19), (0, 54, 19)): platform(L, G, c, x, y, h)
    N = Layer(); near_ice(N, c); img.alpha_composite(N.small()); lit = glow(G.im, 16, .85); img.alpha_composite(lit); img.alpha_composite(L.small())
    if cast: fighters(img, c)
    return img

def lightness(im):
    a = np.asarray(im.convert('RGB'), float)/255; a = np.where(a <= .04045, a/12.92, ((a+.055)/1.055)**2.4); y = a@np.array([.2126, .7152, .0722]); return np.where(y > .008856, 116*np.cbrt(y)-16, 903.3*y)

def distance(fast, keep):
    """Everything behind the deck: sky, planet, ring, the ice on it, two sister decks further up the road."""
    if keep and os.path.exists(keep): back = Image.open(keep).convert('RGBA')
    else:
        half = fast or W != 1920; back = to_img(sky.sky(W//2, H//2, 2) if half else sky.sky(W, H, 2)).resize((W, H), Image.BICUBIC)
        if keep: back.convert('RGB').save(keep)
    F = Layer(); n = field(F); back.alpha_composite(F.small())
    for x, y, k in ((208, 560, .62), (296, 486, .30)):
        A, B = Layer(), Layer(); main_deck(A, B, Far(x+(W-1920)/2, y, k, .19)); back.alpha_composite(glow(B.im, 5, .9)); back.alpha_composite(A.small())
    print(n, 'pieces of ice'); return back

def check(back, a):
    """Numbers for the style guide: how light is it behind the fight, and how far is every fighter from what is behind them."""
    c = Cam(116, 0, 30); B = lightness(back); (x0, y1), (x1, y0) = c(-90, 0), c(90, 85); z = B[max(0, int(y0)):int(y1), int(x0):int(x1)]
    print('behind the fight: L* 5/50/95 %%: %.0f %.0f %.0f, share between 45 and 65: %.1f %%, 42 or less: %.1f %%' % (*np.percentile(z, (5, 50, 95)), 100*((z > 45) & (z < 65)).mean(), 100*(z <= 42).mean()))
    d = np.abs(np.asarray(a.convert('RGB'), int)-np.asarray(picture(back, c, False).convert('RGB'), int)).sum(-1) > 12; A = lightness(a)
    for n, x, y, *_ in CAST:
        px, py = c(x, y); w = np.zeros(d.shape, bool); w[max(0, int(py-24*c.size())):int(py+2), int(px-13*c.size()):int(px+13*c.size())] = 1; m = w & d; q = A[m]; b = B[m]; print('%-10s fighter L* %.0f (dark quarter %.0f, light quarter %.0f), behind %.0f; %.0f %% of the figure is 15 or more away from it' % (n, q.mean(), np.percentile(q, 25), np.percentile(q, 75), np.median(b), 100*(np.abs(q-np.median(b)) > 15).mean()))

def main():
    global W, S
    os.makedirs(OUT, exist_ok=True); keep = OUT+'/_arena_b_sky.png'
    if 'phone' in sys.argv:                                                                 # 844 x 390: the same height, more to see on both sides
        W, S = 2338, 2; picture(distance(True, ''), Cam(116, 0, 30)).convert('RGB').resize((844, 390), Image.LANCZOS).save(OUT+'/arena_b_phone.png'); return
    if 'keep' not in sys.argv and os.path.exists(keep): os.remove(keep)
    back = distance('fast' in sys.argv, keep); a = picture(back, Cam(116, 0, 30)); a.convert('RGB').save(OUT+'/arena_b.png'); picture(back, Cam(170, 0, 36)).convert('RGB').resize((960, 540), Image.LANCZOS).save(OUT+'/arena_b_far.png')
    check(back, a); L = lightness(a.resize((320, 180), Image.BOX)); Image.fromarray(np.clip(L*2.55, 0, 255).astype(np.uint8)).save(OUT+'/arena_b_grey.png')
if __name__ == '__main__': main()

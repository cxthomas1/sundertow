"""The Ice Road (arena_b): the small maps the shaders of the far picture read. Everything is calculated here, nothing comes from a picture.
python3 art/props/arena_b/maps.py            -> game/data/props/arena_b/maps.bin + maps.json (about 3 s)
field  1024 x 512, one 16 bit float   where a point of the clouds belongs: its latitude, torn and curled. The shader cuts it into flat bands, so edges stay sharp at any size.
bands  1024 x 32  RGBA8               colour of a band by that number: plain, with light threads along the edges, at night
lanes  1024 x 4   RGBA8               the ring from inside to outside: colour, how bright a lane is lit
grain  256 x 256  RGBA8               r soft streaks, g torn mask, b broad waves, a one row of dashes per lane"""
import json, os, zlib
import numpy as np
from scipy.ndimage import gaussian_filter, gaussian_filter1d
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))); OUT = ROOT+'/game/data/props/arena_b'
def hx(s): s = s.lstrip('#'); return np.array([int(s[i:i+2], 16)/255 for i in (0, 2, 4)])
def flat(a): return a.argsort(None).argsort().reshape(a.shape)/a.size                       # every value equally often: 0..1
def noise(h, w, sy, sx, seed, wrap_y=False): return flat(gaussian_filter(np.random.default_rng(seed).standard_normal((h, w)), (sy, sx), mode=('wrap' if wrap_y else 'reflect', 'wrap')))

# ---- the planet. The map holds half a turn (180 degrees) and repeats; latitude as its sine
FW, FH, S0, S1 = 1024, 512, -.68, .96
# (upper edge, day, night) from south to north
BANDS = [(-.60, '#a9b0da', '#1f1a52'), (-.40, '#b6bbe0', '#251d58'), (-.27, '#a9b2dc', '#1f1a52'), (-.09, '#bdc3e4', '#2a2060'), (.09, '#b1b7de', '#251d58'),
         (.205, '#ecb999', '#3d2458'), (.345, '#d9a0ae', '#3a265a'), (.43, '#b4bfe0', '#1f1b55'), (.555, '#a2b2da', '#1b184e'), (.672, '#f4dcbc', '#43306a'),
         (.735, '#8e2f4f', '#2a1040'), (.778, '#5f1b45', '#1c0c38'), (.832, '#b4504f', '#341440'), (.880, '#4d163f', '#180a32'), (1.2, '#380f35', '#12082a')]
CURLS = [(.690, 11, .043, 3.5, 11), (.778, 8, .040, -3.3, 12), (.850, 6, .040, 3.0, 13), (.385, 5, .020, 1.5, 14), (.150, 4, .017, -1.4, 15)]      # latitude, how many, size, turn, seed

def field():
    lon = np.arange(FW)/FW*np.pi; sn = S0+(np.arange(FH)+.5)/FH*(S1-S0); L, S = np.meshgrid(lon, sn); s = S.copy(); wide = 1.75
    for s0, n, rr, turn, seed in CURLS:                                                      # rows of waves where two winds meet: turn the picture round a few centres
        g = np.random.default_rng(seed)
        for i in range(n):
            l0 = (i+g.uniform(-.20, .20))*np.pi/n; q = rr*g.uniform(.78, 1.2); dl = (L-l0+np.pi/2) % np.pi-np.pi/2; ds = s-s0; d2 = (dl/wide)**2+ds**2; a = turn*np.exp(-d2/(q*q)); m = d2 < (3*q)**2
            s = np.where(m, s0+ds*np.cos(a)+dl/wide*np.sin(a), s)
    calm = np.interp(S, [.60, .72], [1, .55])
    s += .032*calm*(noise(FH, FW, 5.0, 22, 1)-.5)+.012*(noise(FH, FW, 1.7, 8.0, 2)-.5)
    return gaussian_filter(s, .55, mode=('nearest', 'wrap')).astype(np.float16)

def bands(n=1024, sub=8):
    t = S0-.06+(np.arange(n*sub)+.5)/(n*sub)*(S1-S0+.12); day = np.zeros((n*sub, 3)); night = day.copy(); day[:] = hx(BANDS[0][1]); night[:] = hx(BANDS[0][2]); th = np.zeros(n*sub)
    for (e, _, _), (_, d, m) in zip(BANDS[:-1], BANDS[1:]):
        k = t > e; day[k] = hx(d); night[k] = hx(m); w = .0044 if e < .6 else .0032; th = np.maximum(th, (np.abs(t-e-w*.9) < w*.5)*(1. if e < .66 else .8))
    # quiet lines that follow the current, more of them in the storm
    g = np.random.default_rng(4)
    for _ in range(46):
        c = g.uniform(-.5, .95); w = g.uniform(.0012, .004)*(1 if c < .66 else .8); k = np.abs(t-c) < w; day[k] *= np.array([.955, .945, .975]) if c < .66 else np.array([.86, .80, .90])
    for _ in range(9): c = g.uniform(.69, .94); k = np.abs(t-c) < g.uniform(.0012, .003); day[k] = day[k]*.72+hx('#e88a62')*.28
    for (e, _, _) in BANDS[:-1]:                                                             # a cloud lies higher than the one south of it: a flat shadow along its edge
        for d, k in (((.021, .935), (.010, .955)) if .6 < e < .7 else ((.0065, .955),)): m = (t > e-d) & (t <= e); day[m] *= np.array([k, k*.965, k*.985])
    light = day+(hx('#fff1df')-day)*(th*.85)[:, None]
    f = lambda a: a.reshape(n, sub, 3).mean(1); a = np.zeros((32, n, 4)); a[..., 3] = 1; a[:11, :, :3] = f(day); a[11:22, :, :3] = f(light); a[22:, :, :3] = f(night); return a

# ---- the ring
RI, RM, RO = 1.22, 1.355, 3.6
def lanes(n=1024, sub=8):
    """Dark ice, few thin bright lines. Alpha: how much the lane throws light back on the road of light (0 = gap)."""
    g = np.random.default_rng(5); r = np.linspace(RI, RO, n*sub); col = np.zeros((n*sub, 3)); al = np.zeros(n*sub)
    zones = [(1.22, 1.335, .55, ['#3a4796', '#49539f', '#333e8c'], .030), (1.335, 1.362, .0, ['#141a52'], .03), (1.362, 1.60, 1, ['#2e3b8a', '#3a4f9c', '#27327e', '#42599f'], .042), (1.60, 1.86, .85, ['#28357f', '#354892', '#222c78', '#3d5299'], .060),
             (1.86, 1.935, 0, ['#10164a'], .04), (1.935, 2.22, .8, ['#2b3a86', '#364b95', '#25307c'], .070), (2.22, 2.25, 0, ['#10164a'], .03), (2.25, 2.95, .7, ['#2a3884', '#354892', '#232d79', '#3b5098'], .10), (2.95, 3.6, .55, ['#2a3884', '#313f8c', '#252f7b'], .14)]
    for a, b, c, cols, wid in zones:
        x = a; j = 0
        while x < b: y = min(b, x+wid*g.uniform(.25, 1.6)); m = (r >= x) & (r < y); col[m] = hx(cols[(j+g.integers(0, 2)) % len(cols)]); al[m] = c*g.uniform(.65, 1); x = y; j += 1
    for a, w, c in [(1.364, .0030, '#a9c8f0'), (1.475, .0016, '#7f9fdc'), (1.602, .0026, '#a9c8f0'), (1.700, .0013, '#6f8fd2'), (1.855, .0034, '#a9c8f0'), (1.938, .0026, '#8fb0e6'), (2.10, .0018, '#7f9fdc'), (2.255, .0034, '#a9c8f0'), (2.48, .0022, '#7f9fdc'), (2.70, .003, '#8fb0e6'), (2.95, .004, '#7f9fdc'), (3.3, .004, '#7f9fdc')]: m = np.abs(r-a) < w; col[m] = hx(c); al[m] = 1
    for _ in range(26): a = g.uniform(1.38, 3.4); m = np.abs(r-a) < g.uniform(.0010, .0032); m &= al > 0; col[m] = hx('#1b2468')
    f = lambda a: a.reshape(n, sub, -1).mean(1); out = np.zeros((4, n, 4)); out[..., :3] = f(col); out[..., 3] = f(al[:, None])[:, 0]; return out

def grain(n=256):
    a = np.zeros((n, n, 4)); a[..., 0] = noise(n, n, 1.7, 22, 21, True); a[..., 1] = noise(n, n, 2.0, 7, 22, True); a[..., 2] = noise(n, n, 9, 13, 23, True)
    d = gaussian_filter1d(np.random.default_rng(24).standard_normal((n, n)), 2.2, axis=1, mode='wrap'); a[..., 3] = flat(d); return a

def main():
    os.makedirs(OUT, exist_ok=True); u8 = lambda a: (np.clip(a, 0, 1)*255+.5).astype(np.uint8); blob = b''; info = {'s0': S0, 's1': S1, 't0': S0-.06, 't1': S1+.06, 'ri': RI, 'rm': RM, 'ro': RO, 'maps': {}}
    for name, a in (('field', field()), ('bands', u8(bands())), ('lanes', u8(lanes())), ('grain', u8(grain()))): info['maps'][name] = [a.shape[1], a.shape[0], 'rh' if a.dtype == np.float16 else 'rgba8', len(blob), a.nbytes]; blob += a.tobytes()
    z = zlib.compress(blob, 9); info['size'] = len(blob); open(OUT+'/maps.bin', 'wb').write(z); json.dump(info, open(OUT+'/maps.json', 'w')); print('raw %.2f MB, packed %.2f MB' % (len(blob)/1e6, len(z)/1e6))
if __name__ == '__main__': main()

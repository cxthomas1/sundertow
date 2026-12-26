"""The clouds of the striped planet for the look test. Our own pattern: bands of wind carry a fine grain along, eddies roll it up.
/opt/blender/venv/bin/python3 planet_map.py <out folder> [width]     -> planet.png (RGB colour as shown, A height of the clouds), whole globe, 2 : 1
"""
import sys, time
import numpy as np
from scipy.ndimage import map_coordinates, gaussian_filter
from PIL import Image
OUT = sys.argv[1]; W = int(sys.argv[2]) if len(sys.argv) > 2 else 4096; H = W // 2; t0 = time.time()
rng = np.random.default_rng(5)

def grid(w, h):
    lon = (np.arange(w, dtype=np.float32) + .5) / w * 2 * np.pi; lat = (.5 - (np.arange(h, dtype=np.float32) + .5) / h) * np.pi
    return np.meshgrid(lon, lat)
def xyz(lon, lat): c = np.cos(lat); return np.stack([c * np.cos(lon), np.sin(lat), c * np.sin(lon)]).astype(np.float32)

PERM = rng.permutation(256).astype(np.int32); PERM = np.concatenate([PERM, PERM, PERM]); GR = rng.normal(size=(256, 3)).astype(np.float32); GR /= np.linalg.norm(GR, axis=1, keepdims=True)
def noise(p):       # gradient noise in space, -1..1
    i = np.floor(p).astype(np.int32); f = p - i; i &= 255; u = f * f * f * (f * (f * 6 - 15) + 10); out = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                g = GR[PERM[PERM[PERM[i[0] + dx] + i[1] + dy] + i[2] + dz] & 255]
                w = (u[0] if dx else 1 - u[0]) * (u[1] if dy else 1 - u[1]) * (u[2] if dz else 1 - u[2])
                out = out + w * (g[..., 0] * (f[0] - dx) + g[..., 1] * (f[1] - dy) + g[..., 2] * (f[2] - dz))
    return out * 1.6
def fbm(p, f, n, gain=.5, seed=0):
    s = 0; a = 1; o = np.array([seed * 7.3, seed * 3.1, seed * 5.7], np.float32).reshape(3, 1, 1)
    for k in range(n): s = s + a * noise(p * f + o + k * 11.7); f *= 2.03; a *= gain
    return s

# ---- the wind, on a smaller grid: jets along the bands, eddies where two jets meet, long storms near the pole, a few big ovals
w, h = 2048, 1024; lon, lat = grid(w, h); P = xyz(lon, lat); s = np.sin(lat)
EDGE = np.array([-.62, -.40, -.17, .055, .29, .53, .70, .80])        # where bands meet, in sine of the latitude
jet = np.zeros_like(lat)
for k, e in enumerate(EDGE): jet += (1 if k % 2 else -1) * np.exp(-((s - e) / .050) ** 2) * (1.0 if e < .6 else .6)
shear = np.zeros_like(lat)
for e in EDGE: shear += np.exp(-((s - e) / .085) ** 2)
polar = np.clip((s - .56) / .16, 0, 1); polar = polar * polar * (3 - 2 * polar)
stretch = np.array([1, 4.2, 1], np.float32).reshape(3, 1, 1)
psi = (.0225 * fbm(P * stretch, 2.6, 2, .5, 1) * (.25 + .75 * shear) + .0065 * fbm(P * stretch, 7.0, 2, .5, 2) * (.15 + shear)) * (1 - .6 * polar) + .050 * fbm(P * np.array([1, 1.7, 1], np.float32).reshape(3, 1, 1), 3.2, 2, .5, 3) * polar + .010 * fbm(P, 10.0, 2, .5, 4) * polar
def oval(lo, la, rx, ry, amp):
    dx = np.angle(np.exp(1j * (lon - lo))) * np.cos(la); dy = lat - la; return amp * np.exp(-((dx / rx) ** 2 + (dy / ry) ** 2) ** 1.3)
OV = [(1.72, .455, .150, .062, .050), (2.35, -.29, .085, .040, -.030), (1.05, .10, .070, .034, .024), (1.42, -.52, .10, .042, .03), (2.60, .30, .05, .026, .016), (.78, .47, .06, .03, .018), (2.05, .02, .045, .024, -.014), (4.2, .3, .13, .05, .04), (5.3, -.3, .1, .05, -.03)]
for o in OV: psi += oval(*o)
dlat = np.pi / h; dlon = 2 * np.pi / w
u = -np.gradient(psi, axis=0) / -dlat * 1.0 + jet * .42; v = (np.roll(psi, -1, 1) - np.roll(psi, 1, 1)) / (2 * dlon) / np.maximum(np.cos(lat), .25)
u = u / np.maximum(np.cos(lat), .25)
vx = (u / dlon).astype(np.float32); vy = (-v / dlat).astype(np.float32)      # in pixels of the small grid for one unit of time
print('wind', round(time.time() - t0, 1), np.abs(u).max())
# ---- where did the air come from
X, Y = np.meshgrid(np.arange(w, dtype=np.float32), np.arange(h, dtype=np.float32)); x, y = X.copy(), Y.copy(); N = 90; T = 1.05; dt = T / N
def at(f, x, y): return map_coordinates(f, [np.clip(y, 0, h - 1), np.mod(x, w)], order=1, mode='grid-wrap')
for k in range(N):
    a, b = at(vx, x, y), at(vy, x, y); x -= a * dt; y -= b * dt
print('traced', round(time.time() - t0, 1))
DX, DY = (x - X), (y - Y)
fold = np.sqrt(np.gradient(x, axis=1).clip(-40, 40) ** 2 + np.gradient(x, axis=0).clip(-40, 40) ** 2 + np.gradient(y, axis=1) ** 2 * 9 + np.gradient(y, axis=0) ** 2 * 9); fold = gaussian_filter(fold, 1.2)      # how often the air has been folded here: fine grain has to fade there or it turns into sand
DX = gaussian_filter(DX, .8); DY = gaussian_filter(DY, .8) 
full = lambda f: np.asarray(Image.fromarray(f.astype(np.float32)).resize((W, H), Image.BICUBIC))
lonF, latF = grid(W, H); lo = lonF + full(DX) * dlon; la = np.clip(latF - full(DY) * dlat, -1.55, 1.55); del x, y
FO = full(fold); keep = np.clip(2.6 / np.maximum(FO, .5), .0, 1); keep2 = np.clip(6.5 / np.maximum(FO, .5), .15, 1)
Q = xyz(lo, la); sq = np.sin(la); PF = xyz(lonF, latF); print('mapped', round(time.time() - t0, 1))
# ---- what the air carries: bands of colour, streaks, fine grain
st = np.array([1, 7.0, 1], np.float32).reshape(3, 1, 1)
band = sq + .020 * fbm(Q, 2.6, 2, .5, 5)
streak = fbm(Q * st, 5.0, 3, .55, 6) + keep2 * .16 * fbm(Q * st, 40.0, 2, .6, 16); fine = fbm(Q * np.array([1, 3.2, 1], np.float32).reshape(3, 1, 1), 26.0, 4, .6, 7) * keep; grain = fbm(PF * np.array([1, 2.0, 1], np.float32).reshape(3, 1, 1) + .02 * np.stack([streak] * 3), 90.0, 3, .6, 8)
print('grain', round(time.time() - t0, 1))
lin = lambda h: np.array([((int(h[i:i+2], 16) / 255 + .055) / 1.055) ** 2.4 for i in (1, 3, 5)], np.float32)
KEY = [(-1.0, '#7a6fb4'), (-.66, '#8f86c8'), (-.60, '#b3a5d8'), (-.44, '#c6aed8'), (-.385, '#e9b48c'), (-.30, '#f0b483'), (-.19, '#e6a07e'), (-.155, '#d98698'), (-.05, '#dd93a2'), (.03, '#e8b0ac'), (.065, '#b3b8e4'), (.17, '#9fb0e2'), (.27, '#aebcea'), (.305, '#f6dcb8'), (.40, '#ffe7c6'), (.50, '#f3cfa6'), (.545, '#a8375a'), (.64, '#8a2548'), (.74, '#6d1c42'), (.86, '#56193f'), (1.0, '#3d1436')]
KS = np.array([k[0] for k in KEY], np.float32); KC = np.stack([lin(k[1]) for k in KEY])
b2 = band + .046 * streak + .008 * fine; col = np.stack([np.interp(b2, KS, KC[:, i]) for i in range(3)], -1).astype(np.float32)
# inside a band: lighter and darker streaks, a second colour that comes and goes
k = streak * .16 + fine * .09 + grain * .035; col *= np.exp(k * 1.05)[..., None]
alt = np.clip(fbm(Q * st, 3.0, 4, .55, 9) * 1.3 - .25, 0, 1)[..., None]; warm = lin('#ffd9b0'); cool = lin('#8f9ad8'); sel = (np.sin(b2 * 34) > 0)[..., None]
col = col * (1 - .30 * alt) + .30 * alt * np.where(sel, warm, cool) * col.mean(-1, keepdims=True) / .55
pol = np.clip((band - .53) / .05, 0, 1)[..., None]; hot = np.clip(fbm(Q, 6.0, 3, .55, 10) * 1.5 - .25 + .35 * keep * fine, 0, 1)[..., None]; col = col * (1 - pol * hot * .75) + pol * hot * .75 * lin('#e2734e')
thin = np.clip(1 - np.abs(fbm(Q, 5.0, 2, .5, 11)) * 9, 0, 1)[..., None] ** 2; col = col * (1 - pol * thin * .55) + pol * thin * .55 * lin('#f6c3a0')
# white high clouds: thin veils that the jets have pulled long, thick where eddies rise
lip = np.zeros_like(band)
for e in EDGE[:6]: lip += np.exp(-((band - e) / .016) ** 2)
vv = np.clip((fbm(Q * st, 4.0, 3, .6, 12) + keep2 * .22 * fbm(Q * st, 33.0, 3, .6, 13)) * 1.25 + .25 * lip - .28, 0, 1); veil = (vv * (.35 + .65 * np.clip(lip, 0, 1)) * (1 - .7 * pol[..., 0]))[..., None]
col = col * (1 - .62 * veil) + .62 * veil * lin('#fff4e8')
for (o, c) in zip(OV, ['#fff0dc', '#ffe3cf', '#e8c0c8', '#fff0e8', '#ffeede', '#ffeede', '#dfe6ff', '#fff0dc', '#fff0dc']):      # the ovals are calm inside
    dx = np.angle(np.exp(1j * (lonF - o[0]))) * np.cos(o[1]); dy = latF - o[1]; r = np.sqrt((dx / o[2]) ** 2 + (dy / o[3]) ** 2); a = (np.exp(-(r / .55) ** 4) * .55)[..., None]; col = col * (1 - a) + a * lin(c) * np.exp(.5 * streak + .2 * fine)[..., None]
high = .5 + .30 * vv * (1 - pol[..., 0]) + .16 * streak + .08 * fine + .04 * grain - .22 * pol[..., 0] * (1 - hot[..., 0]); high = np.clip(high, 0, 1)
srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-6) ** (1 / 2.4) - .055)
img = np.concatenate([np.clip(srgb(np.clip(col, 0, 1)), 0, 1), high[..., None]], -1); from scipy.ndimage import median_filter
m3 = np.stack([median_filter(img[..., i], 3) for i in range(4)], -1); d = np.abs(img - m3).max(-1, keepdims=True); img = np.where(d > .10, m3, img)      # single grains of sand out, everything else stays sharp
Image.fromarray((img * 255 + rng.random(img.shape[:2] + (1,))).clip(0, 255).astype(np.uint8), 'RGBA').save(OUT + '/planet.png', compress_level=6)
print('done', round(time.time() - t0, 1))

"""Two painted-by-light pictures behind the arena, both in the frame x -160..2080, y -90..1170 of the painted picture:
space.png (gas, stars, moon, what is left of the hypergiant) and ring.png (the ice road, with alpha).
/opt/blender/venv/bin/python3 plates.py space <out folder> [scale]     /     plates.py ring <ring.exr> <out folder>"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from common import *; from PIL import Image; from scipy.ndimage import gaussian_filter, zoom
rng = np.random.default_rng(21)
def noise2(h, w, f, n, gain=.5, seed=0):      # clouds in the plane, f = waves over the width
    r = np.random.default_rng(seed); s = np.zeros((h, w), np.float32); a = 1.
    for k in range(n): g = r.normal(size=(int(f * h / w) + 4, int(f) + 4)).astype(np.float32); z = zoom(g, (h / (g.shape[0] - 3), w / (g.shape[1] - 3)), order=3)[:h, :w]; s[:z.shape[0], :z.shape[1]] += a * z; f *= 2.05; a *= gain
    return s / s.std()
def save(p, rgb, a=None):
    o = np.clip(srgb(np.clip(rgb, 0, 1)), 0, 1) * 255 + rng.random(rgb.shape[:2] + (1,)); o = o if a is None else np.concatenate([o, np.clip(a, 0, 1)[..., None] * 255 + .5], -1); Image.fromarray(o.clip(0, 255).astype(np.uint8)).save(p, compress_level=6); print(p, o.shape)
if sys.argv[1] == 'space':
    K = float(sys.argv[3]) if len(sys.argv) > 3 else 1.28; w, h = int(2240 * K), int(1260 * K); X, Y = np.meshgrid((np.arange(w) + .5) / K - 160, (np.arange(h) + .5) / K - 90); hyp = lambda x, y: np.hypot(X - x, Y - y)
    warp = noise2(h, w, 3, 4, .5, 1); g1 = noise2(h, w, 4, 7, .56, 2); g2 = noise2(h, w, 7, 6, .55, 3); g = lambda a, b, s: np.exp(-((a / s) ** 2) - (b / s) ** 2)[..., None]
    c = np.zeros((h, w, 3), np.float32) + lin('#0b0d33') * .75; band = np.exp(-(((Y - 120) + .42 * (X - 300) + 60 * warp) / 300) ** 2)      # a lane of gas from the lower left to the upper right
    dens = np.clip(.55 + .30 * g1 + .12 * g2, 0, 2) ** 2; c = c + (band * dens)[..., None] * lin('#4a2b9e') * .95 + (np.clip(.4 + .4 * g2 + .2 * warp, 0, 2) ** 2 * np.exp(-((X - 1900) / 700) ** 2 - ((Y - 300) / 500) ** 2))[..., None] * lin('#1d3f9e') * .55
    fil = np.clip(1 - np.abs(g1 + .4 * warp) * .8, 0, 1) ** 2; c = c + (fil * band)[..., None] * lin('#b5509a') * .085; dark = np.clip(.5 + .5 * noise2(h, w, 5, 6, .6, 5) - .35, 0, 1) * band; c *= (1 - .75 * np.clip(dark, 0, 1))[..., None]
    r = hyp(436, 250); c = c + (np.exp(-r / 210)[..., None] * lin('#ff9a5c') * .50 + np.exp(-r / 70)[..., None] * lin('#ffd9a0') * .95 + np.exp(-r / 520)[..., None] * lin('#8a3f9a') * .30) * np.clip(.8 + .16 * g1, .4, 1.4)[..., None]      # the star lights the gas round it
    # stars: thousands of faint ones, few bright ones, true colours, thicker in the lane
    n = 5200; sx, sy = rng.uniform(-160, 2080, n), rng.uniform(-90, 1170, n); mag = rng.pareto(1.6, n) * .06; keep = rng.random(n) < np.clip(.35 + .65 * band[((sy + 90) * K).astype(int).clip(0, h - 1), ((sx + 160) * K).astype(int).clip(0, w - 1)], 0, 1); st = np.zeros_like(c)
    for x, y, m, t in zip(sx[keep], sy[keep], np.minimum(mag[keep], 2.6), rng.random(keep.sum())):
        s = (.52 + .30 * min(m, 1.6)) * K; q = int(4 * s) + 1; ix, iy = int((x + 160) * K), int((y + 90) * K)
        if ix < q or iy < q or ix >= w - q or iy >= h - q: continue
        yy, xx = np.mgrid[iy - q:iy + q + 1, ix - q:ix + q + 1]; d2 = (xx - (x + 160) * K) ** 2 + (yy - (y + 90) * K) ** 2; st[iy - q:iy + q + 1, ix - q:ix + q + 1] += (np.exp(-d2 / (2 * s * s)) * m * 1.5)[..., None] * (lin('#ffd2a0') * (1 - t) + lin('#b8d4ff') * t if t > .3 else lin('#ffffff'))
    c = c + st * np.clip(1 - np.exp(-r / 160) * 1.4, 0, 1)[..., None]
    # ---- the moon: a real ball with a relief of craters, lit by the same star
    R = 80.; mx, my = 158, 150; q = int(R * K * 1.06); cx, cy = int((mx + 160) * K), int((my + 90) * K); S = 3; m = 2 * q * S; ux, uy = np.meshgrid((np.arange(m) + .5) / S - q, (np.arange(m) + .5) / S - q); ux, uy = ux / (R * K), -uy / (R * K); rr = np.sqrt(ux ** 2 + uy ** 2); uz = np.sqrt(np.clip(1 - rr ** 2, 0, 1)); N = np.stack([ux, uy, uz], -1); H = np.zeros((m, m)); al = np.ones((m, m))
    for i in range(420):
        d = unit(rng.normal(size=3)); d[2] = abs(d[2]); s = min(.022 * (1 / rng.random()) ** .62, .30); a = np.arccos(np.clip(N @ d, -1, 1)) / s; dep = s * .20; H += np.where(a < 1, dep * (a ** 2 - .75) , dep * .25 * np.exp(-(a - 1) * 5)) * (a < 2.2); al *= 1 - .10 * np.exp(-(a / .9) ** 4) * (rng.random() < .5)
        if i in (7, 40): al *= 1 + .25 * np.exp(-(a / 2.5) ** 2) * np.clip(np.sin(np.arctan2(uy - d[1], ux - d[0]) * 9) * .5 + .6, 0, 1)
    mare = noise2(m, m, 4, 6, .55, 9); al *= np.where(mare + .5 * noise2(m, m, 2, 2, .5, 10) > .45, .66, 1.) if False else 1 - .34 / (1 + np.exp(-(mare - .4) * 5)); H += .004 * noise2(m, m, 24, 5, .6, 11); px_ = 1 / (R * K * S); gx, gy = np.gradient(H, axis=1) / px_, -np.gradient(H, axis=0) / px_; n3 = N - np.stack([gx, gy, 0 * gx], -1) * .8 * uz[..., None] ** .5; n3 /= np.linalg.norm(n3, axis=-1, keepdims=True); L = unit([.80, .42, .30]); lam = np.clip(n3 @ L, 0, 1) ** .8 * np.clip((N @ L) * 6 + .6, 0, 1)
    mo = (lam * al)[..., None] * lin('#efe3e6') * .92 + (al * np.clip(.5 - .5 * (N @ L), 0, 1))[..., None] * lin('#3a3f9a') * .10 + (np.clip(1 - uz, 0, 1) ** 4)[..., None] * lin('#8fb0ff') * .12; a = np.clip((1 - rr) * R * K * S + .5, 0, 1)[..., None]; box = lambda f: f.reshape(2 * q, S, 2 * q, S, -1).mean((1, 3)); a2 = box(a); mo2 = box(mo * a); sl = np.s_[cy - q:cy + q, cx - q:cx + q]; c[sl] = c[sl] * (1 - a2) + mo2 * 1.0
    # ---- what is left of the hypergiant: a torn shell of gas, seen through, a small white core
    bx, by = 1788, 158; q = int(150 * K); cx, cy = int((bx + 160) * K), int((by + 90) * K); gx, gy = np.meshgrid((np.arange(2 * q) - q) / (92 * K), -(np.arange(2 * q) - q) / (92 * K)); em = np.zeros((2 * q, 2 * q, 3)); r0 = np.random.default_rng(33); V = [(unit(r0.normal(size=3)) * r0.uniform(2.0, 26.0), r0.uniform(0, 6.28)) for _ in range(70)]
    for z in np.linspace(-1.1, 1.1, 46):
        p = np.stack([gx * .92 + gy * .22, gy * 1.12 - gx * .15, np.full_like(gx, z)], -1); rad = np.linalg.norm(p, axis=-1); f = sum(np.sin(p @ k + ph + 1.6 * np.sin(p @ (k[[1, 2, 0]] * .6))) / np.linalg.norm(k) ** .55 for k, ph in V) / 2.6; shell = np.exp(-((rad - .78 - .10 * f) / .10) ** 2); fi = np.clip(1 - np.abs(f) * 1.5, 0, 1) ** 3; inn = np.exp(-(rad / .42) ** 2) * np.clip(.5 + .7 * f, 0, 1)
        em += (shell * (.10 + fi))[..., None] * (lin('#ff6a4a') * np.clip(1.3 - rad, 0, 1)[..., None] + lin('#c0387a') * np.clip(rad - .5, 0, 1)[..., None] * 1.5) * .105 + inn[..., None] * lin('#8f5cff') * .016
    rc = np.hypot(gx, gy); em += (np.exp(-rc / .05) * 2.2 + np.exp(-rc / .22) * .22)[..., None] * lin('#fff0dc'); em *= np.clip(1.5 - rc * .95, 0, 1)[..., None]; sl = np.s_[cy - q:cy + q, cx - q:cx + q]; h2, w2 = c[sl].shape[:2]; c[sl] += em[:h2, :w2]
    save(sys.argv[2] + '/space.png', c / (1 + np.maximum(c - .7, 0)))
else:
    e = read_exr(sys.argv[2]); g = lambda n: np.stack([e[[k for k in e if n in k and k.endswith('.' + c)][0]] for c in 'RGB'], -1); a = np.clip(e[[k for k in e if k.endswith('Combined.A')][0]], 0, 1); h, w = a.shape; K = w / 2240; X, Y = np.meshgrid((np.arange(w) + .5) / K - 160, (np.arange(h) + .5) / K - 90)
    key, star, pl, sp = (denoise(g('Combined_' + n), os.path.dirname(os.path.abspath(sys.argv[2]))) for n in ('key', 'star', 'planet', 'space')); d = np.stack([(X - 960) / F, (540 - Y) / F, -np.ones_like(X)], -1); az = np.arctan2(d[..., 0], -d[..., 2]) - np.arctan2(STAR[0], -STAR[2]); az = az + .10 * np.clip((Y - 420) / 700, 0, 1)
    road = np.exp(-(az / (.050 + .035 * np.clip((Y - 380) / 600, 0, 1))) ** 2); near = np.exp(-(az / .20) ** 2); lum = lambda c: c @ np.array([.21, .72, .07], np.float32)
    c = key * 1.9 * np.array([1.03, 1, .96]) + star * (2.6 + 5 * near[..., None]) + pl * 1.15 + sp * .74; hi = lum(key * 1.4 + star * 3 + sp * .5); c = c * np.array([.72, .96, 1.30]); c = c + (road * (np.clip(hi - .03, 0, 2) * 5.5 + .10 * a))[..., None] * lin('#ffc06a') + (near * hi * .16)[..., None] * lin('#ff9f55')
    dist = 1 / np.maximum((Y - 330) / 760, .05); haze = np.clip((dist - .9) / 5, .10, 1)[..., None] * .5; c = c * (1 - haze) + haze * (lin('#8b9ae0') * .55 + near[..., None] * lin('#ffb27a') * .5) * a[..., None]      # far ice sinks into the light of the gas
    c = c / np.maximum(a, 1e-3)[..., None]; c = np.minimum(c, 6); m = c.max(-1, keepdims=True); c = c * (np.where(m > .6, .6 + .4 * (1 - np.exp(-(m - .6) / .5)), m) / np.maximum(m, 1e-4)); save(sys.argv[3] + '/ring.png', c, a)

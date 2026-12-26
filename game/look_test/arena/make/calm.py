"""Last step for the planet: a quieter, larger picture. Fine curls go, large cloud banks come, which lie higher and throw a soft shadow away from the sun.
python calm.py <planet.png from planet_map.py> <../tex/planet.png>"""
import sys, numpy as np; from PIL import Image; from scipy.ndimage import gaussian_filter as G, zoom
a = np.asarray(Image.open(sys.argv[1]).convert('RGBA'), np.float32) / 255; h, w = a.shape[:2]; r = np.random.default_rng(8)
wrap = lambda x, s: np.stack([G(x[..., i], s, mode=('nearest', 'wrap')) for i in range(x.shape[2])], -1) if x.ndim == 3 else G(x, s, mode=('nearest', 'wrap'))
lin = lambda c: c ** 2.2; k = w / 4096
big = wrap(a, (3.2 * k, 6 * k)); wide = wrap(a, (12 * k, 30 * k)); o = big * .80 + wide * .20; o = o + (a - wrap(a, 2.2 * k)) * .15      # the curls melt into bands, a little sharp grain stays
def noise(fx, fy):      # smooth, closes round the ball
    g = r.random((fy, fx)); g = np.concatenate([g, g[:, :3]], 1); z = zoom(g, (h / (fy - 1) if fy > 1 else h, w / fx), order=3, mode='nearest')[:h, :w]; return np.pad(z, ((0, h - z.shape[0]), (0, w - z.shape[1])), 'edge')
n = noise(16, 22) * .50 + noise(40, 50) * .27 + noise(96, 110) * .15 + noise(230, 240) * .08; gy, gx = np.mgrid[0:h, 0:w]; bend = (wrap(a[..., 3], 30 * k) - .5) * 260 * k
from scipy.ndimage import map_coordinates as M; n = M(n, [np.clip(gy + bend, 0, h - 1), (gx + bend * 1.7) % w], order=1, mode='nearest'); n = n * .72 + wide[..., 3] * .28; q = np.quantile(n[::4, ::4], [.60, .86]); b = np.clip((n - q[0]) / (q[1] - q[0]), 0, 1); b = b * b * (3 - 2 * b); b = wrap(b, 3 * k)
sh = np.roll(np.roll(wrap(b, 7 * k), int(26 * k), 1), int(20 * k), 0) * (1 - b)      # the shadow lies right and below: the sun stands left and high
rgb = lin(o[..., :3]); l = rgb @ np.array([.3, .55, .15], np.float32); rgb *= 1 - sh[..., None] * np.array([.30, .30, .16]); top = rgb * .75 + np.array([.20, .17, .20]); rgb = rgb * (1 - b * .30)[..., None] + top * (b * .30)[..., None]
out = np.concatenate([np.clip(rgb, 0, 1) ** (1 / 2.2), np.clip(o[..., 3:] * .8 + b[..., None] * .20, 0, 1)], -1); Image.fromarray((out * 255 + .5).astype('u1')).save(sys.argv[2]); print('planet', w, h)

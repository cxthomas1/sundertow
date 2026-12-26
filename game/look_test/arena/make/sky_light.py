"""The surroundings as a light source: a full-round picture with a high range (1024 x 512, .hdr) of planet, ice, star and space, as the arena stands in them, plus broad soft lights where the eye never looks.
/opt/blender/venv/bin/python3 sky_light.py <planet.png> <out.hdr> [preview.png]      in here the middle of the picture is -z and right is +x; the file is turned half round for Godot"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from common import *; from PIL import Image; from scipy.ndimage import map_coordinates, gaussian_filter
Image.MAX_IMAGE_PIXELS = None; W, H = 1024, 512; S = 2; w, h = W * S, H * S
u, v = np.meshgrid((np.arange(w) + .5) / w, (np.arange(h) + .5) / h); a = (u - .5) * 2 * np.pi; b = (.5 - v) * np.pi; d = np.stack([np.cos(b) * np.sin(a), np.sin(b), -np.cos(b) * np.cos(a)], -1)
G = np.tan(17 * D) / np.tan(10 * D)       # the far picture has a wider lens than the arena: ahead, the sky is spread so that a mirror shows a thing where the eye sees it
front = np.clip(-d[..., 2], 0, 1); k = 1 + (G - 1) * np.clip((front - .35) / .5, 0, 1); f = d * np.stack([k, k, np.ones_like(k)], -1); f /= np.linalg.norm(f, axis=-1, keepdims=True)
soft = lambda t, d0, r, e=2.: np.exp(-(np.arccos(np.clip(t @ unit(d0), -1, 1)) / (r * D)) ** e)[..., None]
c = np.zeros(d.shape) + lin('#1d1a52') * .9; c = c + lin('#5a2f9c') * 1.0 * soft(d, [-.5, .35, -.9], 48) + lin('#2b4fb8') * .7 * soft(d, [.9, .1, -.5], 55) + lin('#7d86d8') * .85 * soft(d, [0, 1, .25], 62)
rng = np.random.default_rng(2)       # a few clouds of gas, so that no mirror is empty
n = sum(gaussian_filter(rng.normal(size=(h, w)), s, mode='wrap') * s for s in (12, 28, 60)); n /= n.std(); c = c * np.clip(1 + .35 * n, .3, 2)[..., None]
c = c + lin('#ffd9a8') * 1.1 * soft(f, STAR, 11, 1.2) + lin('#ff9e5a') * .5 * soft(f, STAR, 30, 1.3)
# planet
bq = f @ C; disc = bq ** 2 - (C @ C - 1); hit = (disc > 0) & (bq > 0); t = bq - np.sqrt(np.maximum(disc, 0)); p = (f * t[..., None] - C); q = np.stack([p @ AX, p @ NRM, p @ AZ], -1)
im = Image.open(sys.argv[1]).convert('RGB').resize((1024, 512), Image.BOX); m = np.asarray(im, np.float32) / 255; m = np.where(m <= .04045, m / 12.92, ((m + .055) / 1.055) ** 2.4)
lo = np.mod(np.arctan2(q[..., 2], q[..., 0]) / (2 * np.pi), 1) * 1024; la = (.5 - np.arcsin(np.clip(q[..., 1], -1, 1)) / np.pi) * 512; alb = np.stack([map_coordinates(m[..., i], [la, lo], order=1, mode='grid-wrap') for i in range(3)], -1)
nl = p @ SUN; day = np.clip((nl + .22) / 1.0, 0, 1)[..., None]; c = np.where(hit[..., None], alb * (day * 1.25 + .02) + lin('#8fc8ff') * .25 * (np.clip(1 + (p * f).sum(-1), 0, 1) ** 3)[..., None] * day, c)
# the ice below: bright, blue, with lanes, and the road of light under the star
nd = f @ NRM; tr = (C @ NRM) / np.where(np.abs(nd) < 1e-5, 1e-5, nd); P = f * tr[..., None]; r = np.linalg.norm(P - C, axis=-1); cov, tint = lanes(r); vis = (tr > 0) & (~hit | (tr < t)); al = (cov * vis)[..., None] * .95; ang = np.exp(-(np.angle(np.exp(1j * (np.arctan2(f[..., 0], -f[..., 2]) - np.arctan2(STAR[0], -STAR[2])))) / .20) ** 2)[..., None]
ice = (lin('#6d95dc') * (1 - tint[..., None]) + lin('#cfe0f7') * tint[..., None]) * .62 + ang * lin('#ffc979') * 1.6; c = c * (1 - al) + al * ice; low = np.clip(-d[..., 1] * 1.6 - .1, 0, 1)[..., None]; c = c * (1 - .85 * low) + .85 * low * (lin('#a9c4f2') * 1.15 + soft(d, [-.4, -.6, .5], 60) * lin('#ffe6d0') * .7)
# star, then the lights behind the eye: a wide warm one from the upper left, a cool one from the right, and two long edges of light behind the fight
c = c + lin('#fff1d8') * 90 * soft(f, STAR, 1.15, 6)
box = lambda az, el, ra, re, e=4.: np.exp(-(np.abs(np.angle(np.exp(1j * (a - az * D)))) * np.cos(b) / (ra * D)) ** e - (np.abs(b - el * D) / (re * D)) ** e)[..., None]
c = c + lin('#fff0df') * 5.2 * box(-138, 46, 26, 17) + lin('#bcd2ff') * 1.5 * box(128, 24, 20, 26) + lin('#cfc8ff') * .55 * box(180, 8, 60, 26, 2) + lin('#9fe4ff') * 3.4 * box(66, 32, 6, 30) + lin('#ffc98a') * 3.0 * box(-62, 26, 6, 26)
c = c.reshape(H, S, W, S, 3).mean((1, 3)); write_hdr(sys.argv[2], np.roll(c, W // 2, 1).astype(np.float32))      # Godot looks for +z in the middle of the picture; print('mean light', c.mean((0, 1)))
if len(sys.argv) > 3: Image.fromarray((np.clip(srgb(c / (1 + c * .35)), 0, 1) * 255).astype(np.uint8)).save(sys.argv[3])

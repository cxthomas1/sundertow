"""Surface patterns for the hull, tileable, 1024 x 1024: R, G = normal, B = roughness around 0.5, A = light and dark around 0.5.
/opt/blender/venv/bin/python3 surfaces.py <out folder>     -> ceramic.png, metal.png, ice.png"""
import sys, numpy as np; from PIL import Image, ImageDraw; from scipy.ndimage import gaussian_filter
OUT = sys.argv[1]; N = 1024; rng = np.random.default_rng(3); fx, fy = np.meshgrid(np.fft.fftfreq(N) * N, np.fft.fftfreq(N) * N)
def noise(lo, hi, p=1., ax=1., ay=1., turn=0.):      # noise between two sizes (waves per tile), stretched if wanted
    c, s = np.cos(turn), np.sin(turn); u = (fx * c + fy * s) * ax; v = (-fx * s + fy * c) * ay; k = np.hypot(u, v) + 1e-6; a = np.where((k > lo) & (k < hi), k ** -p, 0); f = np.fft.ifft2(np.fft.fft2(rng.normal(size=(N, N))) * a).real; return (f / f.std()).astype(np.float32)
def lines(n, l0, l1, wide, lo=40, hi=255, turn=None, bend=.0):      # scratches, wrapped round the edges
    K = 2; im = Image.new('L', (N * K, N * K), 0); d = ImageDraw.Draw(im)
    for _ in range(n):
        x, y = rng.uniform(0, N * K, 2); a = rng.uniform(0, 6.28) if turn is None else rng.normal(turn, .05); l = np.exp(rng.uniform(np.log(l0), np.log(l1))) * K; b = rng.normal(0, bend); pts = [(x, y)]
        for i in range(12): a += b; pts.append((pts[-1][0] + np.cos(a) * l / 12, pts[-1][1] + np.sin(a) * l / 12))
        for ox in (-1, 0, 1):
            for oy in (-1, 0, 1): d.line([(p[0] + ox * N * K, p[1] + oy * N * K) for p in pts], fill=int(rng.uniform(lo, hi)), width=wide)
    return np.asarray(im.resize((N, N), Image.BOX), np.float32) / 255
def save(name, h, rough, tint):
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2; l = np.sqrt(gx ** 2 + gy ** 2 + 1); o = np.stack([-gx / l * .5 + .5, gy / l * .5 + .5, rough, tint], -1); Image.fromarray((np.clip(o, 0, 1) * 255 + .5).astype(np.uint8), 'RGBA').save(OUT + '/' + name + '.png'); print(name, 'slope', gx.std())
# glazed ceramic: long soft waves that bend a reflection, tiny pits, hair scratches, wiped places
soft = noise(2, 9, 1.6); pits = np.clip(noise(60, 220, .4) - 2.3, 0, 2); sc = lines(420, 20, 190, 1, 30, 200, bend=.02); sc2 = lines(26, 200, 700, 2, 120, 255, bend=.012); wipe = np.clip(noise(3, 40, 1.4, .5, 1.6, .5) * .5 + .4, 0, 1)
save('ceramic', soft * 1.5 - pits * .25 - sc * .55 - sc2 * .9 + noise(80, 300, .6) * .035, .5 + .10 * (wipe - .4) + .26 * sc + .3 * sc2 + .10 * pits + .03 * noise(20, 200, .8), .5 + .022 * noise(2, 14, 1.5) - .06 * np.clip(pits, 0, 1) - .10 * sc2 - .04 * sc + .02 * noise(40, 200, .6))
# dark hull metal: blasted grain, a faint direction from rolling, worn bright places
roll = noise(30, 400, .5, .06, 1.); grain = noise(120, 480, .1); sc = lines(300, 15, 120, 1, 60, 230, bend=.02); worn = np.clip(noise(4, 60, 1.3) * .5 + .3, 0, 1)
save('metal', noise(2, 8, 1.6) * .8 + roll * .10 + grain * .10 - sc * .5, .5 + .10 * roll * .4 + .05 * grain + .07 * (worn - .4) - .22 * sc, .5 + .02 * noise(3, 30, 1.3) + .035 * roll + .03 * grain + .30 * sc)
# ice: cracks that shine, frost, bubbles
cr = np.zeros((N, N), np.float32)
for f, a in ((5, 1.), (11, .6), (23, .35)): q = noise(f * .4, f * 1.6, 1.); cr = np.maximum(cr, a * np.exp(-np.abs(q) * 16))
frost = noise(20, 400, .9); save('ice', noise(3, 30, 1.7) * 3.2 + noise(30, 200, 1.2) * .5 - cr * 1.6, .5 + .16 * frost * .6 - .12 * cr + .10 * noise(3, 12, 1.5), .5 + .14 * noise(2, 20, 1.4) + .32 * cr + .05 * frost)

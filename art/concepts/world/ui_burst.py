#!/usr/bin/env python3
"""The burst star of title and results as flat polygons: torn fronts of gas, one inside the other, no straight edge and no tooth. Three thin tilted rings, two thin jets and the white core are drawn by ui_scene.burst_star().
   python3 art/concepts/world/ui_burst.py      writes ui_burst.json (about 10 s)
ui_burst.json: {"fronts": [{"col": hex, "loops": [[x, y, x, y, ...], ...]}, ...]} from the back to the front. Unit: 1 = radius of the largest front, middle = the core, y down. Outer edges and holes are told apart by their winding (area > 0 = solid), as UiShape needs them."""
import json, math, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); FILE = HERE + "/ui_burst.json"
SPACE, WINE, EMBER2, EMBER, GOLD, PALE = "#0A0F2C", "#7A1B3F", "#D9362B", "#FF6B2C", "#FFD65A", "#FFF1C2"
def mix(a, b, k): a, b = [[int(c[i:i + 2], 16) for i in (1, 3, 5)] for c in (a, b)]; return "#" + "".join("%02X" % round(x + (y - x) * k) for x, y in zip(a, b))
def noise(x, y, z, seed):
    """Smooth gradient noise in three directions, about -1..1."""
    g = np.random.default_rng(seed); perm = np.tile(g.permutation(256), 3); v = g.normal(size=(256, 3)); v /= np.linalg.norm(v, axis=1)[:, None]; z = np.broadcast_to(np.asarray(z, float), x.shape)
    i, j, k = (np.floor(q).astype(int) for q in (x, y, z)); fx, fy, fz = x - i, y - j, z - k; s = lambda t: t * t * t * (t * (t * 6 - 15) + 10); u, w, q = s(fx), s(fy), s(fz); i, j, k = i & 255, j & 255, k & 255; o = 0
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1): h = v[perm[perm[perm[i + a] + j + b] + k + c]]; o = o + (h[..., 0] * (fx - a) + h[..., 1] * (fy - b) + h[..., 2] * (fz - c)) * (u if a else 1 - u) * (w if b else 1 - w) * (q if c else 1 - q)
    return o * 1.6
def contours(f, x0, step):
    """Closed lines where the field is 0. Outside the grid the field counts as negative. Marching squares, the solid side always on the same hand."""
    f = np.pad(f, 1, constant_values=-1.0); f = np.where(np.abs(f) < 1e-6, 1e-6, f); h, w = f.shape; pos = f > 0; nxt = {}
    code = pos[:-1, :-1] * 1 + pos[:-1, 1:] * 2 + pos[1:, 1:] * 4 + pos[1:, :-1] * 8
    E = {1: [(3, 0)], 2: [(0, 1)], 3: [(3, 1)], 4: [(1, 2)], 5: [(3, 2), (1, 0)], 6: [(0, 2)], 7: [(3, 2)], 8: [(2, 3)], 9: [(2, 0)], 10: [(0, 3), (2, 1)], 11: [(2, 1)], 12: [(1, 3)], 13: [(1, 0)], 14: [(0, 3)]}
    def key(r, c, e): return [("h", r, c), ("v", r, c + 1), ("h", r + 1, c), ("v", r, c)][e]
    def at(k):
        d, r, c = k; a = f[r, c]; b = f[r, c + 1] if d == "h" else f[r + 1, c]; t = a / (a - b); return (x0 + (c - 1 + (t if d == "h" else 0)) * step, x0 + (r - 1 + (0 if d == "h" else t)) * step)
    for r, c in zip(*np.nonzero((code > 0) & (code < 15))):
        for a, b in E[int(code[r, c])]: nxt[key(r, c, a)] = key(r, c, b)
    out = []
    while nxt:
        s = next(iter(nxt)); loop = [s]; k = nxt.pop(s)
        while k != s and k in nxt: loop.append(k); k = nxt.pop(k)
        out.append([at(q) for q in loop])
    return out
def area(p): q = np.array(p); x, y = q[:, 0], q[:, 1]; return 0.5 * float(np.sum(x * np.roll(y, -1) - np.roll(x, -1) * y))
def thin(p, eps):
    """Fewer points: Douglas and Peucker, the loop cut at its two most distant points."""
    p = np.array(p); a = int(np.argmax(np.hypot(*(p - p[0]).T))); keep = np.zeros(len(p) + 1, bool); q = np.vstack([p, p[:1]]); keep[[0, a, len(p)]] = True; st = [(0, a), (a, len(p))]
    while st:
        i, j = st.pop()
        if j - i < 2: continue
        d = q[j] - q[i]; l = math.hypot(*d) or 1e-9; e = np.abs(d[0] * (q[i + 1:j, 1] - q[i, 1]) - d[1] * (q[i + 1:j, 0] - q[i, 0])) / l; m = int(np.argmax(e))
        if e[m] > eps: keep[i + 1 + m] = True; st += [(i, i + 1 + m), (i + 1 + m, j)]
    return q[:-1][keep[:-1]]
# radius, middle, seed, strength of the wisps, colour of the edge, width of the edge, colour inside
FRONTS = [(1.00, (.05, .03), 23, .17, EMBER2, .060, WINE),
          (.70, (.01, .02), 37, .12, EMBER, .044, "#B4263A"),
          (.43, (-.02, .00), 41, .07, GOLD, .030, EMBER),
          (.225, (-.01, .00), 53, .05, PALE, .018, GOLD)]
def flow(X, Y, steps=9, amp=.027):
    """The gas has been stirred: every point is followed back through a field of eddies. Weak at the core, strong at the outer edge. All fronts share the eddies, so they never cross."""
    x, y = X.copy(), Y.copy(); e = .01
    for i in range(steps):
        r = np.hypot(x, y); k = np.clip((r - .03) / .72, 0, 1.15)
        for f, a, sd in ((1.7, .75, 3), (3.4, .85, 5), (6.8, .40, 8)):
            p = lambda u, v: noise(u * f, v * f, .37 + i * .035, sd)
            dx = (p(x, y + e) - p(x, y - e)) / (2 * e) / f; dy = -(p(x + e, y) - p(x - e, y)) / (2 * e) / f; x = x + dx * a * amp * k; y = y + dy * a * amp * k
    return x, y
def build(n=760, reach=1.8):
    step = 2 * reach / (n - 1); a = np.linspace(-reach, reach, n); X, Y = np.meshgrid(a, a); FX, FY = flow(X, Y); out = []; pts = 0
    for R, (cx, cy), seed, amp, edge, ew, body in FRONTS:
        x, y = FX - cx, FY - cy; r = np.hypot(x, y) + 1e-6; ux, uy = x / r, y / r
        lump = noise(ux * .8, uy * .8, .2, seed + 3) * .10 * R
        t = noise(ux * 4.2, uy * 4.2, r / R * 1.3, seed); wisp = np.sign(t) * np.abs(t) ** 1.25 * amp * R       # wisps run along the gas, outwards
        d = R - r + lump + wisp * np.exp(-((r / R - 1) / .28) ** 2)
        for col, f in ((edge, d), (body, d - ew * np.clip(.75 + 1.5 * noise(ux * 1.6, uy * 1.6, 3.1, seed + 7), .12, 2)) if edge else (body, d)):
            if col is None: continue
            loops = []
            for q in contours(f, -reach, step):
                s = area(q)
                if abs(s) < .0018 * R: continue
                q = thin(q, .0016 * (.5 + .6 * R))[::-1]; loops.append([round(float(v), 4) for p in q for v in p])
            pts += sum(len(q) // 2 for q in loops); out.append({"col": col, "loops": loops})
    json.dump({"fronts": out}, open(FILE, "w"), separators=(",", ":")); print("fronts", len(out), "loops", [len(q["loops"]) for q in out], "points", pts, "bytes", os.path.getsize(FILE))
if __name__ == "__main__": build()

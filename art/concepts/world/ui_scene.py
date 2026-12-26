"""What stands behind and between the interface in the pictures: figures, space, the burst star, the deck of the chosen arena. The figures and the arena come from other teams."""
from functools import lru_cache
import numpy as np
from PIL import ImageFilter
from ui_core import *
# the newest drawing of every fighter wins. file: height in game units of the whole picture, middle of the body (share of the width), lowest point of the body (share of the height), box of the face, final drawing or not
FIGS = {"high_five": [("v3/high_five_figure.png", 21.5, .585, 1.0, (410, 0, 650, 225), True), ("v2/approved/high_five_figure.png", 21.5, .60, 1.0, (410, 10, 640, 235), False)],
        "humph": [("v3/humph_figure.png", 14.0, .50, 1.0, (62, 0, 262, 200), True), ("v2/approved/humph_figure.png", 14.0, .50, 1.0, (62, 0, 262, 200), False)],
        "skip": [("v3/skip_figure.png", 16.6, .50, 1.0, (135, 0, 300, 165), True), ("v3/skip_c_figure.png", 16.6, .47, 1.0, (165, 0, 395, 215), False)],
        "qualm": [("v3/qualm_figure.png", 24.6, .42, .872, (185, 62, 405, 282), True), ("v3/qualm_b_figure.png", 24.6, .42, .872, (185, 62, 405, 282), False)]}
def pick(who): return next(q for q in FIGS[who] if os.path.exists(ROOT + "/out/concepts/" + q[0]))
@lru_cache(None)
def fig(who): return Image.open(ROOT + "/out/concepts/" + pick(who)[0]).convert("RGBA")
def grown(a, n):
    for _ in range(n): a = a.filter(ImageFilter.MaxFilter(3))
    return a
def moved(a, dx, dy): b = Image.new("L", a.size, 0); b.paste(a, (round(dx), round(dy))); return b
def tint(a, col): r = Image.new("RGBA", a.size, tuple(int(col[i:i + 2], 16) for i in (1, 3, 5)) + (0,)); r.putalpha(a); return r
@lru_cache(None)
def ready(who, px, ring="", rim=""):
    """The figure at its real size in pixels, with a pale line round it (ring) or one clean edge of light on one side (rim = "x,y,width,colour", x and y towards the light)."""
    im = fig(who); k = min(1.0, px / im.height); im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS) if k < .99 else im; pad = 14; big = Image.new("RGBA", (im.width + 2 * pad, im.height + 2 * pad), (0, 0, 0, 0)); big.paste(im, (pad, pad)); a = big.getchannel("A").point(lambda v: 255 if v > 110 else 0); under_ = Image.new("RGBA", big.size, (0, 0, 0, 0))
    if ring: w, col = ring.split(","); under_ = tint(grown(a, int(w)).filter(ImageFilter.GaussianBlur(.6)), col)
    if rim: x, y, w, col = rim.split(","); m = math.hypot(float(x), float(y)); q = a
    if rim:
        for i in range(1, int(w) + 1): q = Image.composite(Image.new("L", a.size, 255), q, moved(a, float(x) / m * i, float(y) / m * i))
        under_ = tint(q.filter(ImageFilter.GaussianBlur(.6)), col)
    under_.alpha_composite(big); return under_, pad
def figure(who, x, foot, h, flip=False, ring="", rim=""):
    """x = middle of the body, foot = its lowest point, h = height of the whole picture. rim: towards the light as seen on the screen."""
    _, _, ax, ay, _, _ = pick(who)
    if rim and flip: a, b = rim.split(",", 1); rim = f"{-float(a)},{b}"
    im, pad = ready(who, round(h * 1.0), ring, rim); k = h / (im.height - 2 * pad); w = (im.width - 2 * pad) * k; x0 = x - w * (1 - ax if flip else ax); return png(im, x0 - pad * k, foot - h * ay - pad * k, im.height * k, flip)
def bust(who, x, y, w, h, shape, flip=False, zoom=1.0):
    """The face of a fighter inside a shape. x, y, w, h = the box it fills."""
    im = fig(who); a, b, c, d = pick(who)[4]; k = max(w / (c - a), h / (d - b)) * zoom; X, Y = x + w / 2 - ((im.width - (a + c) / 2) if flip else (a + c) / 2) * k, y + h / 2 - (b + d) / 2 * k; s = im.resize((round(im.width * k * 1.6), round(im.height * k * 1.6)), Image.LANCZOS) if k * 1.6 < 1 else im
    return clip(png(s, X, Y, im.height * k, flip), shape)
# ---------- space
def stars(seed=1, n=70, box=(0, 0, 1920, 1080), col="#C9D3FF"):
    r = random.Random(seed); o = ""
    for _ in range(n):
        x, y, s = r.uniform(box[0], box[2]), r.uniform(box[1], box[3]), r.choice((1.2, 1.4, 1.6, 2.0, 2.4)); o += rect(x - s / 2, y - s / 2, s, s, col, r.choice((.35, .55, .8)))
    return o
def space(w=1920, h=1080, seed=1, a=SPACE, b=SPACE2, n=80):
    """The page of the menus: two tones of deep blue behind one long curve, few stars, nothing else."""
    return rect(0, 0, w, h, a) + f'<path d="M0 {h * .80:.0f} C{w * .3:.0f} {h * .62:.0f} {w * .62:.0f} {h * .74:.0f} {w} {h * .30:.0f} L{w} {h} L0 {h}Z" fill="{b}"/>' + stars(seed, n, (0, 0, w, h))
BURST = json.load(open(HERE + "/ui_burst.json"))["fronts"]
def burst_star(x, y, r, turn=-24):
    """The hypergiant after the burst, as in arena A: torn fronts of gas (ui_burst.json), three thin tilted rings, two thin jets across them, a small white core. r = radius of the wine-red front."""
    o = "".join('<path fill="%s" d="%s"/>' % (q["col"], "".join("M" + "L".join("%.1f %.1f" % (x + l[i] * r, y + l[i + 1] * r) for i in range(0, len(l), 2)) + "Z" for l in q["loops"])) for q in BURST)
    pale = "#FFF6D8"; R = [(.60, .011), (.42, .013), (.27, .015)]
    o += "".join(ell(x, y, r * a, r * a * .30, turn, r * w * .55, pale, 180, 360, o=.75) for a, w in R)      # the far half of each ring is thinner
    c, s = math.cos(math.radians(turn - 90)), math.sin(math.radians(turn - 90))
    for f, w, col in ((.98, .026, GOLD), (.90, .014, "#FFFFFF")): o += poly([(x + c * r * f, y + s * r * f), (x - s * r * w, y + c * r * w), (x - c * r * f, y - s * r * f), (x + s * r * w, y - c * r * w)], col)
    return o + circ(x, y, r * .088, pale) + circ(x, y, r * .070, "#FFFFFF") + "".join(ell(x, y, r * a, r * a * .30, turn, r * w, pale, 0, 180) for a, w in R)
def deck(x0, x1, y, k=1.0, back=62):
    """The landing deck of the arena, close: pearl field seen a little from above, one line of light along the edge you can stand on, a dark band under it."""
    d = back * k; o = poly([(x0, y - 10 * k), (x0 + 70 * k, y - d), (x1, y - d), (x1, y), (x0 + 46 * k, y)], "#DED8EA") + poly([(x0, y - 10 * k), (x0 + 70 * k, y - d), (x0 + 560 * k, y - d), (x0 + 700 * k, y), (x0 + 46 * k, y)], "#F7F3F6") + poly([(x0, y - 10 * k), (x0 + 70 * k, y - d), (x0 + 150 * k, y - d), (x0 + 120 * k, y), (x0 + 46 * k, y)], "#FFE9C8")
    o += poly([(x0, y - 10 * k), (x0 + 46 * k, y), (x1, y), (x1, y + 400), (x0 + 96 * k, y + 400), (x0 + 60 * k, y + 60 * k), (x0 + 8 * k, y + 24 * k)], "#2B2A55") + poly([(x0 + 60 * k, y + 60 * k), (x1, y + 60 * k), (x1, y + 400), (x0 + 200 * k, y + 400)], "#1D1B40")
    for w, c in ((17, RIM), (10, LIGHT)): o += f'<polyline points="{pts([(x0 + 1, y - 10 * k), (x0 + 47 * k, y + 1), (x1, y + 1)])}" fill="none" stroke="{c}" stroke-width="{w * k}" stroke-linejoin="round"/>'
    return o

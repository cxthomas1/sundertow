"""Drawing kit of ui.py: the new interface as flat shapes. Only polygons, lines, arcs and text, no blur and no filter, so that UiKit can draw the same thing in the game.
All lengths are 1920 x 1080 units. Letters: ui_letters.json."""
import base64, io, json, math, os, random, subprocess, tempfile
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE + "/../../.."); OUT = ROOT + "/out/world"
LET = json.load(open(HERE + "/ui_letters.json"))
LOOK = json.load(open(HERE + "/ui_look.json"))      # every number of the look: the pictures and the test in Godot read the same file
# ---------- colour
_c = LOOK["colour"]
INK, SPACE, SPACE2, GLASS, GRAPH, LINE, TRACE, EMPTY = (_c[k] for k in ("ink", "space", "space2", "glass", "graph", "line", "trace", "empty"))      # outlines, page, its lighter part, plate at rest, plate that is not possible, quiet words, orbits, place of something that is not there
PEARL, PEARL2, LIGHT, RIM = (_c[k] for k in ("pearl", "pearl2", "light", "light_rim"))      # words and the chosen plate, their shade, the line of light and its gold rim
GOLD, GOLD2, EMBER, EMBER2, WINE = (_c[k] for k in ("gold", "gold2", "ember", "ember2", "wine"))      # the star: from the middle to the edge
PLAYER = _c["player"]
FIGHTER = {k: (v["shard"], v["dark"], v["pale"], v["bay"], v["name"]) for k, v in LOOK["fighter"].items() if k != "_"}      # colour of the shard, dark part, light part, bay
def mix(a, b, k):
    a, b = [[int(c[i:i + 2], 16) for i in (1, 3, 5)] for c in (a, b)]; return "#" + "".join("%02X" % round(x + (y - x) * k) for x, y in zip(a, b))
# ---------- shapes
_n = [0]
def uid(): _n[0] += 1; return "u%d" % _n[0]
def pts(p): return " ".join("%.1f,%.1f" % (x, y) for x, y in p)
def poly(p, col, edge=None, w=0, o=1.0, extra="", join="miter"):
    e = f' stroke="{edge}" stroke-width="{w}" stroke-linejoin="{join}" stroke-miterlimit="6" paint-order="stroke"' if edge else ""
    return f'<polygon points="{pts(p)}" fill="{col}"{e}' + (f' opacity="{o}"' if o < 1 else "") + f' {extra}/>'
def rect(x, y, w, h, col, o=1.0): return poly([(x, y), (x + w, y), (x + w, y + h), (x, y + h)], col, o=o)
def circ(x, y, r, col, edge=None, w=0, o=1.0): return f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="{col}"' + (f' stroke="{edge}" stroke-width="{w}"' if edge else "") + (f' opacity="{o}"' if o < 1 else "") + "/>"
def line(a, b, w, col, o=1.0): return f'<line x1="{a[0]:.1f}" y1="{a[1]:.1f}" x2="{b[0]:.1f}" y2="{b[1]:.1f}" stroke="{col}" stroke-width="{w}"' + (f' opacity="{o}"' if o < 1 else "") + "/>"
def ell(cx, cy, rx, ry, turn, w, col, a0=0, a1=360, o=1.0, n=90):
    """A piece of an orbit as a line of straight pieces, as the game draws it."""
    c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn)); q = []
    for i in range(n + 1):
        a = math.radians(a0 + (a1 - a0) * i / n); x, y = math.cos(a) * rx, math.sin(a) * ry; q.append((cx + x * c - y * s, cy + x * s + y * c))
    return f'<polyline points="{pts(q)}" fill="none" stroke="{col}" stroke-width="{w}" stroke-linejoin="round"' + (f' opacity="{o}"' if o < 1 else "") + "/>"
def on(cx, cy, rx, ry, turn, a):
    c, s, a = math.cos(math.radians(turn)), math.sin(math.radians(turn)), math.radians(a); x, y = math.cos(a) * rx, math.sin(a) * ry; return cx + x * c - y * s, cy + x * s + y * c
def taper(x0, y, x1, w0, w1, col, o=1.0): return poly([(x0, y - w0 / 2), (x1, y - w1 / 2), (x1, y + w1 / 2), (x0, y + w0 / 2)], col, o=o)      # the line of light: thick at one end, thin at the other
def light(x0, y, x1, w0, w1, rim=RIM, core=LIGHT):
    """THE line of light, the same everywhere: white inside, a rim of gold or of the player's colour, thick where it starts, thin where it ends."""
    return taper(x0, y, x1, w0, w1, rim) + taper(x0, y, x0 + (x1 - x0) * .94, w0 * .46, w1 * .3, core)
def glint(x, y, rx, ry, col, k=0.10, n=6, pow_=2.6):
    """The star of the logo: four points, hollow sides. rx, ry = reach sideways and up."""
    q = []
    for sx, sy in ((1, -1), (-1, -1), (-1, 1), (1, 1)):
        seg = [(rx * (1 - i / n) ** pow_ + k * min(rx, ry) * 0.0, ry * (i / n) ** pow_) for i in range(n + 1)]
        if sx * sy > 0: seg.reverse()
        q += [(x + sx * a, y + sy * b) for a, b in seg]
    return poly(q, col)
def clip(body, p, i=None): i = i or uid(); return f'<clipPath id="{i}"><polygon points="{pts(p)}"/></clipPath><g clip-path="url(#{i})">{body}</g>'
def group(body, x=0, y=0, s=1.0, sx=None, turn=0, o=1.0): return f'<g transform="translate({x:.2f},{y:.2f}) rotate({turn}) scale({sx if sx is not None else s},{s})"' + (f' opacity="{o}"' if o < 1 else "") + f'>{body}</g>'
# ---------- words
def layout(s, track=0.0):
    x, out, last = 0.0, [], ""
    for ch in s.upper():
        if ch not in LET["glyphs"]: ch = " "
        x += LET["kern"].get(last + ch, 0); out.append((ch, x)); x += LET["glyphs"][ch]["adv"] + track; last = ch
    return out, x - track
def width(s, cap, track=0.0): return layout(s, track)[1] * cap / 700
def path(s, x, y, cap, cutname="small", track=0.0, sx=1.0):
    k = cap / 700; d = []
    for ch, gx in layout(s, track)[0]:
        for c in LET["glyphs"][ch][cutname]: d.append("M" + "L".join("%.2f %.2f" % (x + (gx + c[i]) * k * sx, y - c[i + 1] * k) for i in range(0, len(c), 2)) + "Z")
    return "".join(d)
def text(s, x, y, cap, col=PEARL, align=0.0, track=0.0, edge=None, w=0, big=None, max_w=None, o=1.0):
    """y = base line, cap = height of the capitals."""
    wd = width(s, cap, track); sx = 1.0
    if max_w and wd > max_w: sx = max_w / wd; wd = max_w
    cutname = "poly" if (big if big is not None else cap >= 60) else "small"
    e = f' stroke="{edge}" stroke-width="{w * 2}" stroke-linejoin="round" paint-order="stroke"' if edge else ""
    return f'<path d="{path(s, x - wd * align, y, cap, cutname, track, sx)}" fill="{col}" fill-rule="nonzero"{e}' + (f' opacity="{o}"' if o < 1 else "") + "/>"
def body(s, x, y, size, col=PEARL, align="start", weight=600, o=1.0): return f'<text x="{x:.1f}" y="{y:.1f}" font-family="I" font-weight="{weight}" font-size="{size}" fill="{col}" text-anchor="{align}"' + (f' opacity="{o}"' if o < 1 else "") + f'>{s}</text>'
# ---------- plates
def plate(x, y, w, h, c=None):
    """The one plate shape: a rectangle whose lower right corner is cut along the angle of the letters: 0.30 of the height up, twice that to the side."""
    c = 0.30 * h if c is None else c; return [(x, y), (x + w, y), (x + w, y + h - c), (x + w - 2 * c, y + h), (x, y + h)]
def mirror(p, x0): return [(2 * x0 - x, y) for x, y in p][::-1]
def glass(x, y, w, h, col=GLASS, c=None, o=1.0, k=1.0):
    """A plate at rest. k = 0: not possible, no light."""
    return poly(plate(x, y, w, h, c), col, o=o) + (light(x, y + 2, x + w, 4.5, 1.4) if k else taper(x, y + 2, x + w, 3, 1, TRACE))
def chosen(x, y, w, h, acc=GOLD2, c=None):
    """The plate the cursor stands on: pearl. The light above it runs out on both sides, its rim takes the accent colour, the star stands at the left corner."""
    return poly(plate(x, y, w, h, c), PEARL) + light(x - 40, y, x + w + 90, 13, 1.8, acc) + glint(x, y, 46, 42, acc) + glint(x, y, 26, 26, LIGHT)
def under(o, w=5, col=INK): return f'<g stroke="{col}" stroke-width="{w * 2}" stroke-linejoin="round">{o}</g>'
# ---------- pictures
def png(im, x, y, h=None, flip=False, o=1.0):
    b = io.BytesIO(); im.save(b, "PNG"); h = h or im.height; w = h * im.width / im.height
    t = f'<image href="data:image/png;base64,{base64.b64encode(b.getvalue()).decode()}" x="0" y="0" width="{w:.1f}" height="{h:.1f}"/>'
    return f'<g transform="translate({x + (w if flip else 0):.1f},{y:.1f}) scale({-1 if flip else 1},1)"' + (f' opacity="{o}"' if o < 1 else "") + f'>{t}</g>'
def f64(p): return base64.b64encode(open(ROOT + "/game/assets/fonts/" + p, "rb").read()).decode()
def save(name, svg, w=1920, h=1080, scale=1.0, bg=SPACE, folder=None):
    """svg in 1920-units or any others: w, h = size of the picture in those units, scale = pixels per unit."""
    W, H = round(w * scale), round(h * scale); out = os.path.join(folder or OUT, name)
    fonts = "".join(f'@font-face{{font-family:I;font-weight:{q};src:url(data:font/otf;base64,{f64("Inter-%s.otf" % n)})}}' for q, n in ((500, "Medium"), (600, "SemiBold"), (700, "Bold")))
    doc = f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {w} {h}"><style>{fonts}</style><rect width="{w}" height="{h}" fill="{bg}"/>{svg}</svg>'
    with tempfile.TemporaryDirectory() as t:
        open(t + "/s.html", "w").write('<meta charset="utf-8"><body style="margin:0">' + doc)
        open(t + "/s.js", "w").write("const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:%d,height:%d}});await p.goto('file://%s/s.html');await p.waitForTimeout(150);await p.screenshot({path:%r});await b.close()})()" % (W, H, t, os.path.abspath(out)))
        subprocess.run(["node", t + "/s.js"], check=True, timeout=55)
    print(out, W, H); return out

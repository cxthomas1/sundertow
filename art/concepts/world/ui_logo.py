"""The wordmark. One idea: the star that burst stands in the word, and its light is the crossbar of every letter.
logo(word, x, y, cap, ...) works for any word: an I becomes the star; else the star stands in the first O; else in the gap nearest to 62% of the width."""
from ui_kit import *
MID = 348 / 700                            # height of the line of light, share of the cap height
def place(word, track=16):
    """[(letter, x)], x of the star, width. In units of 1/700 cap height."""
    word = word.upper(); l, w = layout(word, track); at = word.find("I"); room = 40.0
    if at >= 0:
        l = [(c, x + (0 if i < at else (room if i == at else 2 * room))) for i, (c, x) in enumerate(l)]; star = l[at][1] + LET["glyphs"]["I"]["adv"] / 2; l.pop(at); return l, star, w + 2 * room, "I"
    if "O" in word: x = l[word.find("O")][1]; return l, x + LET["glyphs"]["O"]["adv"] / 2, w, "O"
    cand = [(abs(l[i][1] - w * 0.62), i) for i in range(1, len(l)) if l[i][0] != " " and l[i - 1][0] != " "]; i = min(cand)[1]; room = 170.0
    return [(c, x + (2 * room if k >= i else 0)) for k, (c, x) in enumerate(l)], l[i][1] + room - track / 2, w + 2 * room, "gap"
def logo_width(word, cap): return place(word)[2] * cap / 700
def star(x, y, cap, col, k=1.0, kind="I"):
    """Its body stands for the I: a spindle taller than the letters, and four hollow points."""
    ry = cap * (0.92 if kind != "O" else 0.86) * k; hw = cap * (0.185 if kind == "I" else 0.10) * k; n = 10
    q = [(x + hw * (1 - i / n) ** 1.2, y - ry * i / n) for i in range(n + 1)] + [(x - hw * (1 - i / n) ** 1.2, y - ry * i / n) for i in range(n, -1, -1)]
    q += [(x - hw * (1 - i / n) ** 1.2, y + ry * i / n) for i in range(1, n + 1)] + [(x + hw * (1 - i / n) ** 1.2, y + ry * i / n) for i in range(n - 1, 0, -1)]
    return poly(q, col) + glint(x, y, cap * 0.62 * k, ry * 0.9, col, pow_=2.5)
def beam(x0, x1, sx, y, cap, col, grow=0.0, reach=(0.9, 0.9), t=(0.140, 0.074)):
    """The line of light: thick at the star, thin at the end of the word, then a needle. grow = extra on each side (for the slit)."""
    a, b = cap * t[0] / 2 + grow, cap * t[1] / 2 + grow; L, R = x0 - cap * reach[0], x1 + cap * reach[1]
    return poly([(L, y), (x0, y - b), (sx, y - a), (x1, y - b), (R, y), (x1, y + b), (sx, y + a), (x0, y + b)], col)
def logo(word, x, y, cap, hi=PEARL, lo=None, light="#FFFFFF", glow=GOLD, glow2=None, edge=None, ew=0, align=0.0, tall=0.0, reach=(0.9, 0.9), rays=True, slit=0.034):
    """x, y = left end and base line. hi, lo = letters above and below the line. light = the line. glow = the coloured rim of the light. edge = outline for busy pictures."""
    l, s, w, kind = place(word); k = cap / 700; lo = lo or hi; m, c1, c2 = uid(), uid(), uid()
    # the word is drawn in perspective: from the star outwards every letter grows, in height and in width, along straight lines
    grow = lambda u: 1 + tall * abs(u) / 7000; far_ = lambda u: math.copysign(abs(u) + tall * u * u / 14000, u); L0, R0 = far_(-s) * k, far_(w - s) * k; W = R0 - L0; x -= W * align; sx = x - L0; ym = y - MID * cap; x1 = x + W
    at = lambda px, py: (sx + far_(px - s) * k, ym - (py * k - MID * cap) * grow(px - s))
    d = "".join("M" + "L".join("%.2f %.2f" % at(gx + c[i], c[i + 1]) for i in range(0, len(c), 2)) + "Z" for ch, gx in l for c in LET["glyphs"][ch]["body"])
    o = f'<mask id="{m}" maskUnits="userSpaceOnUse" x="{x - 9 * cap}" y="{y - 4 * cap}" width="{(x1 - x) + 18 * cap}" height="{8 * cap}"><rect x="{x - 9 * cap}" y="{y - 4 * cap}" width="{(x1 - x) + 18 * cap}" height="{8 * cap}" fill="#fff"/>{beam(x, x1, sx, ym, cap, "#000", cap * slit, reach)}{star(sx, ym, cap, "#000", 1.13, kind) if kind == "O" else ""}</mask>'
    if edge: o += f'<path d="{d}" fill="{edge}" stroke="{edge}" stroke-width="{ew * 2}" stroke-linejoin="round"/>' + f'<g stroke="{edge}" stroke-width="{ew * 1.6}" stroke-linejoin="round">{star(sx, ym, cap, edge, 1.0, kind)}</g>'
    far = 9 * cap
    o += f'<g mask="url(#{m})"><path d="{d}" fill="{lo}"/><clipPath id="{c1}"><rect x="{x - far}" y="{y - 2 * cap}" width="{W + 2 * far}" height="{2 * cap - MID * cap}"/></clipPath><path d="{d}" fill="{hi}" clip-path="url(#{c1})"/>'
    if rays and glow2:                     # the letters next to the star catch its light: two flat steps
        o += f'<clipPath id="{c2}"><path d="{d}"/></clipPath><g clip-path="url(#{c2})">' + poly([(sx - cap * 1.5, ym), (sx, ym - cap * 1.15), (sx + cap * 1.5, ym), (sx, ym + cap * 1.15)], glow2) + "</g>"
    o += "</g>"
    if glow: o += beam(x, x1, sx, ym, cap, glow, 0.0, reach) + star(sx, ym, cap, glow, 1.0, kind) + beam(x, x1, sx, ym, cap, light, -cap * 0.022, (reach[0] * 0.6, reach[1] * 0.6)) + star(sx, ym, cap, light, 0.74, kind)
    else: o += beam(x, x1, sx, ym, cap, light, 0.0, reach) + star(sx, ym, cap, light, 1.0, kind)
    return o
def word_path(l, x, y, cap, fn=None, cutname="body"):
    k = cap / 700; fn = fn or (lambda a, b: (a, b)); return "".join("M" + "L".join("%.2f %.2f" % fn(x + (gx + c[i]) * k, y - c[i + 1] * k) for i in range(0, len(c), 2)) + "Z" for ch, gx in l for c in LET["glyphs"][ch][cutname])
def sketch_burst(word, cx, y, cap, col, paper):
    """Sketch 2: the word breaks along straight cracks that all come from one point, and the pieces drift outwards."""
    l, w = layout(word, 26); k = cap / 700; x = cx - w * k / 2; ox, oy = x + w * k * 0.60, y - cap * 0.36; random.seed(4)
    cracks = "".join(poly([(ox, oy)] + [(ox + math.cos(a + s * 0.010) * 1500, oy + math.sin(a + s * 0.010) * 1500) for s in (-1, 1)], paper) for a in (math.radians(d) for d in (4, 17, 41, 78, 112, 146, 163, 172, 186, 194, 208, 236, 268, 301, 331, 348)))
    return f'<path d="{word_path(l, x, y, cap, cutname="small")}" fill="{col}"/>' + cracks + star(ox, oy, cap * 1.15, paper, 1.0, "O") + glint(ox, oy, cap * 0.44, cap * 0.62, col, pow_=2.3)
def sketch_horizon(word, cx, y, cap, col, paper):
    """Sketch 3: the word stands behind the limb of a dark world, and the star rises where the limb is brightest."""
    l, w = layout(word, 20); k = cap / 700; x = cx - w * k / 2; r = w * k * 1.75; top = y - cap * 0.34; cy = top + r; m = uid(); sx = x + w * k * 0.655
    sy = cy - math.sqrt(r * r - (sx - cx) ** 2); lens = "".join("%.1f,%.1f " % (cx + math.cos(a) * (r + e), cy + math.sin(a) * (r + e) + d) for a, e, d in [(math.radians(-90 + 22 * (i / 30 - 1)), 0, 0) for i in range(61)] + [(math.radians(-90 + 22 * (1 - i / 30)), 0, cap * 0.10 * (1 - abs(1 - i / 30) ** 1.6)) for i in range(61)])
    return f'<mask id="{m}"><rect x="0" y="0" width="1920" height="2000" fill="#fff"/><circle cx="{cx}" cy="{cy}" r="{r + cap * 0.045}" fill="#000"/></mask><path mask="url(#{m})" d="{word_path(l, x, y, cap, cutname="small")}" fill="{col}"/><polygon points="{lens}" fill="{col}"/>' + glint(sx, sy, cap * 1.25, cap * 0.92, paper, pow_=2.4) + glint(sx, sy, cap * 1.02, cap * 0.76, col, pow_=2.6)
def icon(s, word="HYPERGIANT", round_=0.0, bg=SPACE, col=PEARL, lo=PEARL2, glow=GOLD2, light="#FFFFFF", orbit=TRACE):
    """The app icon, for any word: its first letter as in the logo, straight, cut by the light, the star in the middle. s = size. All shares of s."""
    c = s / 2; i, m = uid(), uid(); g_ = LET["glyphs"][word[0]]["body"]; bx = [q[j] for q in g_ for j in range(0, len(q), 2)]; x0, x1 = min(bx), max(bx); W, H = .70 * s, .72 * s; at = lambda px, py: (c + ((px - x0) / (x1 - x0) - .5) * W, c - (py / 700 - .5) * H)
    d = "".join("M" + "L".join("%.2f %.2f" % at(q[j], q[j + 1]) for j in range(0, len(q), 2)) + "Z" for q in g_)
    B = lambda col_, e: poly([(-2, c - s * .006 - e), (c, c - s * .022 - e), (s + 2, c - s * .006 - e), (s + 2, c + s * .006 + e), (c, c + s * .022 + e), (-2, c + s * .006 + e)], col_)
    o = rect(0, 0, s, s, bg) + (ell(c, c, s * .78, s * .20, -24, s * .012, orbit) if orbit else "")
    o += f'<mask id="{m}"><rect width="{s}" height="{s}" fill="#fff"/><rect y="{c - s * .045}" width="{s}" height="{s * .09}" fill="#000"/>{star(c, c, s * .47, "#000", 1.0, "I")}</mask><g mask="url(#{m})"><path d="{d}" fill="{lo}"/><clipPath id="{i}b"><rect width="{s}" height="{c}"/></clipPath><path d="{d}" fill="{col}" clip-path="url(#{i}b)"/></g>'
    o += B(glow, s * .012) + star(c, c, s * .43, glow, 1.0, "I") + (B(light, 0) + star(c, c, s * .43, light, .72, "I") if glow != light else "")      # star() is 0.92 of its size high: 0.40 s up and down
    return f'<clipPath id="{i}"><rect width="{s}" height="{s}" rx="{s * round_}"/></clipPath><g clip-path="url(#{i})">{o}</g>'

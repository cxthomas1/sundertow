"""The core: gauge of the damage, life, mark. And the damage number beside it. Four states with the same limits everywhere: 0 whole, 50 cracked, 100 leaking, 150 critical.
A dark graphite shell of flat plates. The light inside is the only bright thing. All numbers: ui_look.json, "core". The same drawing in GDScript: game/src/tools/ui_look_test.gd, core()."""
from ui_logo import *
CO = LOOK["core"]; ST = CO["states"]; SHELL = CO["shell"]; OX, OY = CO["middle"]
CUT = {k: v["cut"] for k, v in LOOK["fighter"].items() if k != "_"}; CUT[""] = CUT["humph"]      # the outline of a fighter's core. Unit radius, y down. One plate per side
def state(p): return sum(p >= q["from"] for q in ST) - 1
def colours(who): return FIGHTER[who][:3] if who else (GOLD, GOLD2, "#FFF3C9")
def core(x, y, r, p=0, who="", beat=0.0, flip=False, black=None):
    """p = damage in percent. beat = 0..1, how far the pulse of this moment is out. black = one colour for the test in black."""
    col, dark, pale = colours(who); s = state(p); q = ST[s]; cut_ = CUT[who]; n = len(cut_); ew = max(2.0, r * CO["ink"]); ic = black or INK; o = []; plates = []; leaks = []; closed = s < 2
    P = lambda l: [(x + (-u if flip else u) * r, y + v * r) for u, v in l]
    for i in range(n):                     # one plate per side: a triangle from the middle, turned and moved outwards
        a, b = cut_[i], cut_[(i + 1) % n]; mx, my = (a[0] + b[0] + OX) / 3, (a[1] + b[1] + OY) / 3; m = math.hypot(mx, my); w = 1.0 if q["only"] or i in (0, n - 1) else 0.12; out = q["out"] * (1 + beat * CO["beat"]["out"]) * w; t = math.radians(q["turn"] * CO["wobble"][i % 8] * w); k = q["size"]
        plates.append([(mx + ((u - mx) * math.cos(t) - (v - my) * math.sin(t)) * k + mx / m * out, my + ((u - mx) * math.sin(t) + (v - my) * math.cos(t)) * k + my / m * out) for u, v in ((OX, OY), a, b)])
    grow = .9 + .1 * min(1.0, max(0.0, (p - q["from"]) / 50))
    for i, ln in q["leak"]:                # light that shoots out at a corner
        if i >= n: continue
        a = cut_[i]; m = math.hypot(*a); ux, uy = a[0] / m, a[1] / m; ln = ln * grow * (1 + beat * CO["beat"]["leak"]); w = q["wide"]; leaks.append([(-uy * w, ux * w), (ux * ln, uy * ln), (uy * w, -ux * w), (-ux * .1, -uy * .1)])
    for l in leaks: o.append(poly(P(l), ic, ic, ew * 2, join="round"))
    for t in plates: o.append(poly(P(t), ic, ic, ew * 2, join="round"))
    if closed: o.append(poly(P(cut_), ic, ic, ew * 2, join="round"))
    if black: return "".join(o)
    for l in leaks: o.append(poly(P(l), col))
    big = 1.0 if closed else (.80 if s == 2 else .74); o.append(poly(P([(u * big, v * big) for u, v in cut_]), mix(col, pale, .25)))
    for l in leaks: o.append(poly(P([(u * .60, v * .84) for u, v in l]), pale if closed else "#FFFFFF"))
    f = 1 - 3.2 * max(.030, 1.3 / r) if closed else 1.0      # whole and cracked: thin lines of light between the plates
    for i, t in enumerate(plates):
        a, b = cut_[i], cut_[(i + 1) % n]; nx, ny = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2; lit = (-nx * .62 - ny * .78) / math.hypot(nx, ny); z = 0 if lit > .55 else (1 if lit > -.2 else 2); c = mix(SHELL[z], col, CO["tint"])
        gx, gy = sum(v[0] for v in t) / 3, sum(v[1] for v in t) / 3; t = [(gx + (u - gx) * f, gy + (v - gy) * f) for u, v in t]; L = lambda a, b, k: (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k)
        n1, n2 = L(t[0], t[1], q["open"]), L(t[0], t[2], q["open"]); o.append(poly(P([n1, t[1], t[2], n2]), c))      # the plate leaves the middle open
        if CO["bevel"][z]: o.append(poly(P([t[1], t[2], L(t[2], n2, .13), L(t[1], n1, .13)]), mix(c, "#FFFFFF", CO["bevel"][z])))      # its outer edge
    h = q["heart"] * (1 + beat * CO["beat"]["heart"])
    if s == 0: o.append(poly(P([(OX + u * h * .8, OY + v * h * .8) for u, v in ((0, -1.25), (.85, 0), (0, 1.25), (-.85, 0))]), "#FFFFFF"))
    else: o.append(glint(x + (-OX if flip else OX) * r, y + OY * r, r * h * 1.25, r * h * 1.5, "#FFFFFF", pow_=2.0 if s < 3 else 1.8))
    return "".join(o)
def small_core(x, y, r, who="", on=True, ink=.25):
    """One life. on = False: the empty place of one."""
    col = colours(who)[0]; S = lambda k, c=CUT[who]: [(x + u * r * k, y + v * r * k) for u, v in c]
    if not on: return poly(S(1), INK, INK, r * ink * 2) + poly(S(1), EMPTY, LINE, max(1.5, r * .12))
    return poly(S(1), INK, INK, r * ink * 2) + poly(S(1), col) + poly(S(.75), mix(SHELL[2], col, .12)) + poly(S(1, ((0, -.58), (.42, 0), (0, .58), (-.42, 0))), "#FFFFFF")
HEAT = [q[1] for q in LOOK["heat"]]
def heat(p): return max(q for q in LOOK["heat"] if p >= q[0])[1]
def number(p, x, y, cap, align=0.0, ink=INK, col=None):
    """The damage. Whole up to 99. From 100 on one cut runs through it, from 150 on the halves have slipped, with a pearl line round them."""
    s = state(p); t = str(int(p)); w = width(t, cap); x -= w * align; c = col or heat(p); ew = cap * .062; d = path(t, x, y, cap, "small"); o = f'<path d="{d}" fill="{ink}" stroke="{ink}" stroke-width="{ew * 2}" stroke-linejoin="round"/><path d="{d}" fill="{ink}" stroke="{ink}" stroke-width="{ew * 2}" stroke-linejoin="round" transform="translate({cap * .03},{cap * .05})"/>'
    if s < 2: return o + f'<path d="{d}" fill="{c}"/>'
    sl = 0.105; gap = cap * (.045 if s == 2 else .06); sh = 0 if s == 2 else cap * .05; ya = y - cap * .20 + (w / 2) * sl; line_ = lambda e: [(x - 200, ya + 200 * sl + e), (x + w + 200, ya - (w + 200) * sl + e)]; a, b = line_(-gap / 2), line_(gap / 2); i, j = uid(), uid()
    up, lo = a + [(x + w + 200, y - cap * 3), (x - 200, y - cap * 3)], b + [(x + w + 200, y + cap * 2), (x - 200, y + cap * 2)]; r = ""
    if s == 3: r = "".join(f'<path d="{d}" fill="{PEARL}" stroke="{PEARL}" stroke-width="{cap * .05}" stroke-linejoin="round" transform="translate({q},0)"/>' for q in (sh, -sh)); o = f'<path d="{d}" stroke="{ink}" fill="{ink}" stroke-width="{ew * 2.7}" stroke-linejoin="round"/>'
    for k, (h, q) in ((i, (up, sh)), (j, (lo, -sh))): r += f'<clipPath id="{k}"><polygon points="{pts([(u - q, v) for u, v in h])}"/></clipPath><path d="{d}" fill="{c}" clip-path="url(#{k})" transform="translate({q},0)"/>'
    return o + r

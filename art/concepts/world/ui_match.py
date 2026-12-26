"""The match: blocks of the players, clock, marks at the fighters, touch buttons. Numbers: ui_look.json, "hud" and "touch"."""
from ui_scene import *
import ui_stage
HUD, TOUCH = LOOK["hud"], LOOK["touch"]
def chip(x, y, t, col, h=44, cap=31, align=0.0, ink=INK, most=999):
    """A player's mark: the plate shape in the player's colour."""
    w = min(most, width(t, cap)) + 34; x -= w * align; return poly(plate(x, y, w, h, h * .26), col) + text(t, x + 15, y + h / 2 + cap / 2, cap, ink, max_w=most), w
BOOT = [[9, 3, 35, 0, 37, 12, 11, 15], [12, 14.5, 35, 12, 38, 27, 47, 30, 42, 47, 12, 47], [46, 29.5, 58, 35, 62, 47, 41, 47], [9, 46, 64, 46, 64, 55, 32, 55, 30, 60, 9, 60]]
def kit(who, x, y, v):
    """What is special about a fighter, 64 high, x = left end. No frame round it."""
    if who == "high_five": return "".join(poly([(x + i * 22 + 8, y - 28), (x + i * 22 + 22, y - 28), (x + i * 22 + 14, y + 28), (x + i * 22, y + 28)], c if i < v else EMPTY, INK, 7) + (poly([(x + i * 22 + 10, y - 20), (x + i * 22 + 17, y - 20), (x + i * 22 + 14, y), (x + i * 22 + 7, y)], "#FFFFFF") if i < v else "") for i, c in enumerate(("#FF4B3E", "#FFB92E", "#3FCB73", "#37AEFF", "#FF86CC")))
    if who == "humph": h = 60 * v; return rect(x - 5, y - 35, 36, 70, INK) + rect(x, y - 30, 26, 60, EMPTY) + rect(x, y + 30 - h, 26, h, FIGHTER[who][0]) + rect(x + 3, y + 30 - h, 7, h, FIGHTER[who][2]) + rect(x, y + 29 - h, 26, 4, "#FFFFFF")
    if who == "skip": c = ("#F4F5FC", "#F4F5FC", "#A9DBFF", "#38405A") if v else (EMPTY,) * 4; P = lambda q: [(x + q[i], y - 30 + q[i + 1]) for i in range(0, len(q), 2)]; return "".join(poly(P(q), INK, INK, 9) for q in BOOT) + "".join(poly(P(q), k) for q, k in zip(BOOT, c)) + (small_core(x + 23, y + 1, 9, "skip") if v else "")
    if who == "qualm": return "".join(poly([(x + d, y - 30 + d * .1), (x + d + 15, y), (x + d, y + 30 - d * .1), (x + d - 15, y)], c, e, 5) for d, c, e in ((44, EMPTY if v < 2 else "#5666B8", LINE), (18, "#F1F4FF" if v else EMPTY, INK)))
    return ""
KITW = {"high_five": 112, "humph": 30, "skip": 64, "qualm": 60}
def block(l, i, W, who, p, lives, tag, pc, name="", meter=0.0, k=None, beat=0.0, max_=3):
    """One player's instrument. l = a layout of ui_look.json. Core outside, number inside. The right half of the picture is the mirror image, the words are not."""
    X0 = l["x"][i]; left = X0 > 0; x = X0 if left else W + X0; s = l["scale"]; d = 1 if left else -1; R = HUD["core"]; N, M, T = HUD["number"], HUD["meter"], HUD["tag"]; o = ""; bare = l.get("bare"); L = l.get("long", M["long"]); room = l["room"][i] if "room" in l else 0
    # orbit on the outer side, with the spare cores on it. The core in the middle is the life being used
    a0, a1 = HUD["arc"]; r = l["orbit"]; q_ = lambda a: (d * math.cos(math.radians(a)) * r, -math.sin(math.radians(a)) * r); arc_ = [q_(a0 + (a1 - a0) * j / 20) for j in range(21)]
    o += f'<polyline points="{pts(arc_)}" fill="none" stroke="{INK}" stroke-width="{11 / s ** .5}"/><polyline points="{pts(arc_)}" fill="none" stroke="{PEARL2}" stroke-width="{3.5 / s ** .5}"/>'
    for j in range(max_ - 1): xx, yy = q_(180 - (j - (max_ - 2) / 2) * l["step"]); o += small_core(xx, yy, l["life"], who, j < lives - 1)
    o += core(0, 0, R, p, who, beat=beat, flip=not left); n = str(int(p)); cap = N["cap"]; w = width(n, cap); o += number(p, N["x"] if left else -N["x"] - w, N["base"], cap)
    # the line of light under the number is the ultimate. Full: all of it burns and the star stands at its end
    y1 = M["y"]; w0, w1 = M["thick"]; x0 = M["x"]; g_ = lambda f0, f1, c, e=0, m=1.0: poly([(d * (x0 + L * f0), y1 - (w0 + (w1 - w0) * f0) * m / 2 - e), (d * (x0 + L * f1), y1 - (w0 + (w1 - w0) * f1) * m / 2 - e), (d * (x0 + L * f1), y1 + (w0 + (w1 - w0) * f1) * m / 2 + e), (d * (x0 + L * f0), y1 + (w0 + (w1 - w0) * f0) * m / 2 + e)], c); col, dk, pale = FIGHTER[who][:3]
    o += g_(-.012, 1.012, INK, 5) + g_(0, 1, _c["meter"]); f = max(0.0, min(1.0, meter))
    if f > 0: o += g_(0, f, col) + g_(0, f, LIGHT, 0, .52)      # the line of light, its rim in the colour of the shard
    if f >= 1: ex = d * (x0 + L); o += glint(ex, y1, 60, 42, INK, pow_=2.0) + glint(ex, y1, 50, 34, col) + glint(ex, y1, 32, 24, "#FFFFFF")
    q = 1 / s; c, cw = chip(0, 0, tag, pc, T["high"], T["cap"], most=l.get("short", 999)); cx = T["x"] if left else -T["x"] - cw * q; o += group(under(poly(plate(0, 0, cw, 40, 10.4), INK), 4) + c, cx, T["y"], q); cap2 = T["cap"] * q      # words keep their size when the block gets smaller
    if name and not bare:
        t = "ULTIMATE" if f >= 1 else name; most = room / s - cw * q - 12 * q; tw = min(width(t, cap2), most); o += text(t, cx + (cw + 12) * q if left else cx - 12 * q - tw, T["y"] + 35.5 * q, cap2, LIGHT, edge=INK, w=5.5 * q, max_w=most)
    if k is not None and not bare: kx, ks = N["x"] + width("888", cap) + 18, l["kit"]; o += group(kit(who, 0, 0, k), kx if left else -kx - KITW[who] * ks, -12, ks)
    return group(o, x, l["y"], s)
def clock(x, t, k=1.0, hot=False):
    c = "#FF5A3C" if hot else PEARL; w = width(t, 50); o = ""
    for d in (-1, 1): a, b = d * (w / 2 + 24), d * (w / 2 + 244); o += poly([(a - 4 * d, 40), (b + 16 * d, 45), (a - 4 * d, 50)], INK) + poly([(a, 41.8), (b, 45), (a, 48.2)], c if hot else RIM) + poly([(a, 43.3), (b - 14 * d, 45), (a, 46.7)], LIGHT)
    return group(o + text(t, 0, 71, 50, c, .5, edge=INK, w=7), x, 0, k)
def tag_mark(x, y, t, pc, cap=31):
    """Over the head: the player's plate with a needle down to the fighter."""
    w = width(t, cap) + 26; p = [(x - w / 2, y - 66), (x + w / 2, y - 66), (x + w / 2, y - 26), (x + 9, y - 26), (x, y), (x - 9, y - 26), (x - w / 2, y - 26)]; return poly(p, INK, INK, 9) + poly(p, pc) + text(t, x, y - 31, cap, INK, .5)
def away_mark(x, y, who, pc, t, turn):
    """A fighter outside the picture: the face in a cut plate at the edge, a needle towards the place, the way in fighter heights."""
    r = 58; q = [(x + u * r, y + v * r) for u, v in ((-.62, -1), (.62, -1), (1, -.55), (1, .55), (.62, 1), (-.62, 1), (-1, .55), (-1, -.55))]; a = math.radians(turn); n = [(x + math.cos(a + e) * r * f, y + math.sin(a + e) * r * f) for e, f in ((-.34, 1.02), (0, 1.75), (.34, 1.02))]; inner = [(x + (u - x) * .88, y + (v - y) * .88) for u, v in q]
    return poly(n, INK, INK, 12) + poly(q, INK, INK, 14) + poly(n, pc) + poly(q, pc) + poly(inner, mix(SPACE2, FIGHTER[who][3], .6)) + bust(who, x - r * .88, y - r * .88, r * 1.76, r * 1.76, inner) + text(t, x, y + r + 42, 31, PEARL, .5, edge=INK, w=5)
def scene(name, crew):
    """The arena with fighters: [who, x, y of the feet (u), mirrored, tag, player's colour]."""
    W = ui_stage.CAMS[name][0]; o = png(Image.open(ui_stage.OUT + f"/_ui_stage_{name}.png"), 0, 0, 1080); t = ""
    for who, ux, uy, flip, tag, pc in crew:
        X, Y, k = ui_stage.place(name, ux, uy); f = pick(who); h = f[1] * k; im = fig(who); s = h / im.height; fx = ((f[4][0] + f[4][2]) / 2 / im.width - f[2]) * im.width * s * (-1 if flip else 1); fy = Y - h * f[3] + f[4][1] * s
        if uy < 8: o += f'<ellipse cx="{X:.0f}" cy="{ui_stage.place(name, 0, 0)[1] - 6:.0f}" rx="{6.5 * k:.0f}" ry="{.75 * k:.0f}" fill="#3A3078" opacity=".45"/>'
        o += figure(who, X, Y + .4 * k * (uy in (0, 27, 54)), h, flip, ring="2,#E8F6FF"); t += tag_mark(X + fx, fy - 10, tag, pc)
    return o + t
SIGN = {"attack": [(-1, -.1), (.2, -.1), (.2, -.55), (1.05, 0), (.2, .55), (.2, .1), (-1, .1)], "heavy": [(math.cos(math.radians(-90 + 45 * i)) * (1.05 if i % 2 == 0 else .42), math.sin(math.radians(-90 + 45 * i)) * (1.05 if i % 2 == 0 else .42)) for i in range(8)],
        "special": [(.15, -1.05), (-.75, .15), (-.1, .15), (-.25, 1.05), (.75, -.25), (.1, -.25)], "jump": [(0, -1), (.9, -.05), (.34, -.05), (.34, .9), (-.34, .9), (-.34, -.05), (-.9, -.05)], "shield": [(0, -1), (.85, -.5), (.85, .15), (0, 1), (-.85, .15), (-.85, -.5)], "grab": [(-.95, -.8), (-.45, -.8), (-.45, .1), (.45, .1), (.45, -.8), (.95, -.8), (.95, .45), (.4, .95), (-.4, .95), (-.95, .45)]}
PU = 1080 / 390                            # units per point
def touch_button(a, x, y, r, col, behind=False, down=False):
    """Dark glass one can see through, one ring in the colour of the action, sign in the same colour, pearl word. down = a finger is on it: filled with the colour, sign ink."""
    k = r * (.36 if a != "attack" else .40); s = SIGN[a]; fill_ = TOUCH["behind"] if behind else TOUCH["fill"]; o = circ(x, y, r, col, o=.80) if down else circ(x, y, r, INK, o=fill_)
    return o + circ(x, y, r - TOUCH["ring"] / 2 - 1, "none", INK, TOUCH["ring"] + 5, o=.55) + circ(x, y, r - TOUCH["ring"] / 2 - 1, "none", LIGHT if down else col, TOUCH["ring"]) + poly([(x + u * k, y - r * .20 + v * k) for u, v in s], INK if down else col, LIGHT if down else INK, 6) + text(a.upper(), x, y + r * .62, 31, PEARL, .5, edge=INK, w=5, max_w=r * 1.8)
def touch_pad(W, behind=()):
    sx, sy, s, knob = TOUCH["stick"]; o = ""; x, y, r = sx * PU, 1080 - sy * PU, s * PU / 2
    o += circ(x, y, r, INK, o=TOUCH["stick_fill"]) + circ(x, y, r - 3, "none", INK, 8, o=.4) + circ(x, y, r - 3, "none", PEARL2, 4) + "".join(poly([(x + math.cos(a) * r * .88, y + math.sin(a) * r * .88), (x + math.cos(a + .13) * r * .72, y + math.sin(a + .13) * r * .72), (x + math.cos(a - .13) * r * .72, y + math.sin(a - .13) * r * .72)], PEARL2) for a in (0, math.pi / 2, math.pi, -math.pi / 2)) + circ(x + 26, y, knob / 2 * PU, INK) + circ(x + 26, y, knob / 2 * PU - 5, SPACE2, PEARL, 5) + poly([(x + 26, y - 30), (x + 56, y), (x + 26, y + 30), (x - 4, y)], PEARL)
    for a in ("grab", "shield", "heavy", "special", "jump", "attack"): px, py, s, c = TOUCH[a]; o += touch_button(a, W - px * PU, 1080 - py * PU, s * PU / 2, c, a in behind)
    x, y = W - 31 * PU, 31 * PU; return o + "".join(poly([(x + u, y - 24), (x + u + 16, y - 24), (x + u + 16, y + 24), (x + u, y + 24)], PEARL, INK, 9) for u in (-24, 8))
def two(touch=False, back=True):
    n = "2p" if touch else "2"; W = ui_stage.CAMS[n][0]; l = HUD["layout"]["2 touch" if touch else "2"]; o = scene(n, [("high_five", -24 if touch else -30, 0, True, "P1", PLAYER[0]), ("qualm", 44 if touch else 26, 4, False, "P2", PLAYER[1])]) if back else ""
    if touch: o += touch_pad(W, ("jump",))
    return o + block(l, 0, W, "high_five", 128, 3, "P1", PLAYER[0], "HIGH FIVE", .64, 3) + block(l, 1, W, "qualm", 47, 2, "P2", PLAYER[1], "QUALM", 1.0, 1) + clock(W / 2, "2:47")
def four(touch=False, back=True):
    n = "4p" if touch else "4"; W = ui_stage.CAMS[n][0]; l = HUD["layout"]["4 touch" if touch else "4"]; o = scene(n, [("high_five", -48, 0, True, "P1", PLAYER[0]), ("humph", 13 if touch else -6, 54, False, "P2", PLAYER[1]), ("skip", 36 if not touch else 34, 27, True, "P3", PLAYER[2])]) if back else ""; o += away_mark(W - 110, 330 if not touch else 250, "qualm", PLAYER[3], "2 M", 0)
    if touch: o += touch_pad(W)
    for i, (who, p, lv, m, nm, k, tag) in enumerate((("high_five", 34, 3, .3, "HIGH FIVE", 4, "P1"), ("humph", 96, 2, .7, "HUMPH", .55, "P2"), ("skip", 187, 1, .5, "SKIP", True, "P3"), ("qualm", 112, 2, 1.0, "QUALM", 1, "CPU 4"))): o += block(l, i, W, who, p, lv, tag, PLAYER[i], nm, m, k)
    return o + clock(W / 2, "1:09")
from ui_kit import _c

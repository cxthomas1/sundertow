#!/usr/bin/env python3
"""The new letters of the interface and the logo. Same way of building as art/ui/build_font.py: a letter = a list of plus and minus polygons, cut together by art/ui/poly_ops.gd.
   python3 art/concepts/world/ui_letters.py      writes ui_letters.json (same layout as game/assets/fonts/glyphs.json, plus "body" and "bar")
Idea: every middle bar is a line of light. It lies free between the stems with a slit on each side. In the logo the bars are left out and one long line of light takes their place.
Three cuts: poly = large words, bars free. small = bars joined, for letters under 40 units. body = without the bar, for the logo; only the H keeps a joined one."""
import json, math, os, subprocess, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE + "/../../.."); FILE = HERE + "/ui_letters.json"
C, S, H = 700, 172, 126                    # cap height, stem, bar
M0, M1 = 292, 404                          # the band of the light: every middle bar lies in it
GAP, SL = 30, 0.30                         # slit beside a bar, shear of open ends (dx per dy)
def R(x0, y0, x1, y1): return ["+", [[x0, y0], [x1, y0], [x1, y1], [x0, y1]]]
def N(x0, y0, x1, y1): return ["-", [[x0, y0], [x1, y0], [x1, y1], [x0, y1]]]
def P(*p): return ["+", [list(q) for q in p]]
def X(*p): return ["-", [list(q) for q in p]]
def arc(rx, ry, n=7, e=2.35):              # quarter of a squarish ellipse, from (rx, 0) to (0, ry)
    r = []
    for i in range(n + 1):
        a = math.pi / 2 * i / n; r.append((rx * math.cos(a) ** (2 / e) if i < n else 0, ry * math.sin(a) ** (2 / e) if i else 0))
    return r
def cut(x, y, sx, sy, rx, ry=None):        # round an outer corner at (x, y); sx, sy point outwards
    ry = ry or rx; q = [(x - sx * (rx - a), y - sy * (ry - b)) for a, b in arc(rx, ry)]
    return ["-", [list(v) for v in q + [(x - sx * rx, y + sy * 40), (x + sx * 40, y + sy * 40), (x + sx * 40, y - sy * ry)]]]
def fil(x, y, sx, sy, rx, ry=None):        # round an inner corner at (x, y); sx, sy point into the solid corner
    ry = ry or rx; q = [(x - sx * (rx - a), y - sy * (ry - b)) for a, b in arc(rx, ry)]
    return ["+", [list(v) for v in q + [(x - sx * rx, y + sy * 6), (x + sx * 6, y + sy * 6), (x + sx * 6, y - sy * ry)]]]
def shr(x, y0, y1, right=True):            # an open end follows one angle: longer at the top on the right, longer at the bottom on the left
    d = (y1 - y0) * SL
    return X((x, y1 + 1), (x + 90, y1 + 1), (x + 90, y0 - 1), (x - d, y0 - 1)) if right else X((x + d, y1 + 1), (x - 90, y1 + 1), (x - 90, y0 - 1), (x, y0 - 1))
RO, RI = 210, 84                           # outer and inner corner of the round letters
def ring(w, c="abcd", y0=0, y1=C, x0=0, s=S, h=H, ro=RO, ri=RI):   # c: which corners are round. a = top left, b = top right, c = bottom right, d = bottom left
    k = {"a": (-1, 1), "b": (1, 1), "c": (1, -1), "d": (-1, -1)}; o = [R(x0, y0, x0 + w, y1), N(x0 + s, y0 + h, x0 + w - s, y1 - h)]
    for q in c:
        sx, sy = k[q]; o.append(cut(x0 + w if sx > 0 else x0, y1 if sy > 0 else y0, sx, sy, ro)); o.append(fil(x0 + w - s if sx > 0 else x0 + s, y1 - h if sy > 0 else y0 + h, sx, sy, ri))
    return o
def rot(ops, w): return [[o, [[w - x, C - y] for x, y in p]] for o, p in ops]
G = {}                                     # letter: (width, body, bar with slits, bar joined)
LOGO = {}                                  # letters whose body in the logo ends at the light instead of closing
def logo_body(ch, body): LOGO[ch] = [q for o in body for q in (o if o and isinstance(o[0], list) else [o])]
def g(ch, w, body, bar=None, joined=None):
    f = []
    for o in body: f.extend(o) if o and isinstance(o[0], list) else f.append(o)
    G[ch] = (w, f, bar or [], joined if joined is not None else (bar or []))
def B(x0, x1, y0=M0, y1=M1): return R(x0, y0, x1, y1)
L = S + GAP
g("A", 800, [P((0, 0), (258, C), (542, C), (800, 0)), X((192, 0), (608, 0), (424, 508), (376, 508))], [P((290, 178), (510, 178), (472, 284), (328, 284))], [P((240, 178), (560, 178), (524, 284), (276, 284))])
g("B", 700, [R(0, 0, 700, C), N(S, H, 700 - S, C - H), cut(700, C, 1, 1, 160), cut(700, 0, 1, -1, 170), fil(700 - S, C - H, 1, 1, 60), fil(700 - S, H, 1, -1, 66), X((720, 420), (640, 348), (720, 276))], [B(L, 700 - S + 4)], [B(S - 4, 700 - S + 4)])
g("C", 710, [ring(710), X((710 - S - 1, 232), (760, 192), (760, 508), (710 - S - 1, 468))])
g("D", 730, [ring(730, "bc", ro=250, ri=112)])
g("E", 620, [R(0, 0, S, C), R(0, C - H, 620, C), R(0, 0, 620, H), shr(620, C - H, C), shr(620, 0, H)], [B(L, 560), shr(560, M0, M1)], [B(S - 4, 560), shr(560, M0, M1)])
g("F", 600, [R(0, 0, S, C), R(0, C - H, 600, C), shr(600, C - H, C)], [B(L, 536), shr(536, M0, M1)], [B(S - 4, 536), shr(536, M0, M1)])
g("G", 740, [ring(740), X((740 - S - 1, M1), (800, M1), (800, 508), (740 - S - 1, 468))], [B(372, 740 - S + 4), shr(372, M0, M1, False)])
HW = 630                                   # the H is narrow, or its two stems fall apart into two I as soon as a line runs through it
g("H", HW, [R(0, 0, S, C), R(HW - S, 0, HW, C)], [B(L, HW - L)], [B(S - 4, HW - S + 4)])
g("I", S, [R(0, 0, S, C)])
g("J", 600, [R(600 - S, 0, 600, C), R(0, 0, 600, H), R(0, 0, S, 250), cut(0, 0, -1, -1, 170), cut(600, 0, 1, -1, RO), fil(S, H, -1, -1, 40), fil(600 - S, H, 1, -1, RI), X((-20, 214), (S + 10, 250), (S + 10, 300), (-20, 300))])
g("K", 740, [R(0, 0, S, C), P((L + 6, M0 + 56), (L + 186, C), (720, C), (L + 238, M0 + 56), (740, 0), (506, 0))])
g("L", 590, [R(0, 0, S, C), R(0, 0, 590, H), shr(590, 0, H)])
g("M", 900, [R(0, 0, S, C), R(900 - S, 0, 900, C), P((60, C), (236, C), (450, 356), (664, C), (840, C), (540, 104), (360, 104))])
g("N", 760, [R(0, 0, S, C), R(760 - S, 0, 760, C), P((0, C), (226, C), (760, 0), (534, 0))])
g("O", 760, [ring(760)])
g("P", 690, [R(0, 0, S, C), R(0, C - H, 690, C), R(690 - S, M0 - 28, 690, C), cut(690, C, 1, 1, 190), fil(690 - S, C - H, 1, 1, 70), cut(690, M0 - 28, 1, -1, 140, 120)], [R(L, M0 - 28, 690 - S + 40, M1 - 14)], [R(S - 4, M0 - 28, 690 - S + 40, M1 - 14)])
g("Q", 760, [ring(760), P((400, 190), (590, 190), (800, -70), (610, -70))])
g("R", 720, [R(0, 0, S, C), R(0, C - H, 700, C), R(700 - S, M0 - 10, 700, C), cut(700, C, 1, 1, 180), fil(700 - S, C - H, 1, 1, 66), cut(700, M0 - 10, 1, -1, 90, 80), P((700 - S - 130, M0 + 60), (700 - S + 96, M0 + 60), (736, 0), (516, 0))], [R(L, M0 - 10, 700 - S + 30, M1 - 2)], [R(S - 4, M0 - 10, 700 - S + 30, M1 - 2)])
g("S", 690, [R(0, C - H, 670, C), R(0, M0 - 7, S, C), R(0, M0 - 7, 690, M1 + 7), R(690 - S, 0, 690, M1 + 7), R(20, 0, 690, H), cut(0, C, -1, 1, 190), fil(S, C - H, -1, 1, 60), fil(S, M1 + 7, -1, -1, 44), cut(0, M0 - 7, -1, -1, 170), cut(690, 0, 1, -1, 190), fil(690 - S, H, 1, -1, 60), fil(690 - S, M0 - 7, 1, 1, 44), cut(690, M1 + 7, 1, 1, 170), shr(670, C - H, C), shr(20, 0, H, False)])
g("T", 700, [R(0, C - H - 4, 700, C), R(350 - S / 2, 0, 350 + S / 2, C), shr(700, C - H - 4, C), shr(0, C - H - 4, C, False)])
g("U", 740, [ring(740, "cd"), N(S, 300, 740 - S, C + 10)])
g("V", 780, [P((0, C), (200, C), (390, 208), (580, C), (780, C), (504, 0), (276, 0))])
g("W", 1120, [P((0, C), (192, C), (318, 250), (464, C), (656, C), (802, 250), (928, C), (1120, C), (908, 0), (700, 0), (560, 420), (420, 0), (212, 0))])
g("X", 780, [P((0, C), (232, C), (780, 0), (548, 0)), P((780, C), (548, C), (0, 0), (232, 0))])
g("Y", 780, [P((0, C), (214, C), (390, 436), (566, C), (780, C), (476, 252), (476, 0), (304, 0), (304, 252))])
g("Z", 680, [R(0, C - H, 680, C), R(0, 0, 680, H), P((680 - 248, C - H + 10), (680, C - H + 10), (680, C - H - 14), (248, H - 10), (0, H - 10), (0, H + 14)), shr(680, 0, H), shr(0, C - H, C, False)])
ML = (M0 + M1) / 2                         # middle of the light
logo_body("H", [R(0, 0, S, C), R(HW - S, 0, HW, C), R(S - 4, 225, HW - S + 4, 471)])      # the only letter that keeps a bar in the logo: 246 high, the light cuts through it
logo_body("P", [R(0, 0, S, C), R(0, C - H, 690, C), R(690 - S, ML, 690, C), cut(690, C, 1, 1, 190), fil(690 - S, C - H, 1, 1, 70)])
logo_body("R", [R(0, 0, S, C), R(0, C - H, 700, C), R(700 - S, ML, 700, C), cut(700, C, 1, 1, 180), fil(700 - S, C - H, 1, 1, 66), P((700 - S - 130, ML), (700 - S + 96, ML), (736, 0), (516, 0))])
logo_body("G", [ring(740), X((740 - S - 1, 214), (800, 214), (800, 508), (740 - S - 1, 468)), R(400, 196, 740, 300), shr(400, 196, 300, False)])
logo_body("S", [R(0, C - H, 670, C), R(0, ML, S, C), cut(0, C, -1, 1, 190), fil(S, C - H, -1, 1, 60), shr(670, C - H, C), R(20, 0, 690, H), R(690 - S, 0, 690, ML), cut(690, 0, 1, -1, 190), fil(690 - S, H, 1, -1, 60), shr(20, 0, H, False)])
# figures: all the same width, so that the damage number and the clock stand still
FW = 660
g("0", FW, [ring(FW)])
g("1", FW, [R(312, 0, 312 + S, C), P((90, 470), (90, 590), (312, C), (340, C), (340, 566))])
g("2", FW, [R(20, C - H, FW, C), R(FW - S, 400, FW, C), P((FW - S, 450), (FW, 450), (FW, 372), (272, H - 4), (10, H - 4), (10, 148)), R(10, 0, FW, H), cut(FW, C, 1, 1, 190), fil(FW - S, C - H, 1, 1, 66), shr(20, C - H, C, False), shr(FW, 0, H)])
g("3", FW, [R(20, C - H, FW, C), R(20, 0, FW, H), R(FW - S, 0, FW, C), cut(FW, C, 1, 1, 160), cut(FW, 0, 1, -1, 170), fil(FW - S, C - H, 1, 1, 60), fil(FW - S, H, 1, -1, 66), X((FW + 20, 420), (FW - 60, 348), (FW + 20, 276)), shr(20, C - H, C, False), shr(20, 0, H, False)], [B(210, FW - S + 4), shr(210, M0, M1, False)])
g("4", FW, [P((0, 150), (0, 276), (262, C), (464, C), (202, 276), (202, 150)), R(0, 150, FW + 10, 276), R(400, 0, 400 + S, 430), shr(FW + 10, 150, 276)])
g("5", FW, [R(24, C - H, FW - 24, C), R(24, M0, 24 + S, C), R(24, M0, FW - S, M1 + 10), R(FW - S, 0, FW, M1 + 10), R(4, 0, FW, H), cut(FW, M1 + 10, 1, 1, 170), cut(FW, 0, 1, -1, 190), fil(FW - S, H, 1, -1, 66), fil(FW - S, M0, 1, 1, 44), shr(FW - 24, C - H, C), shr(4, 0, H, False)])
six = [R(0, 0, S, C), R(0, C - H, FW - 40, C), R(0, 0, FW, H), R(FW - S, 0, FW, M1 + 14), R(0, M0 + 10, FW, M1 + 14), cut(FW, M1 + 14, 1, 1, 170), cut(FW, 0, 1, -1, 190), cut(0, C, -1, 1, RO), cut(0, 0, -1, -1, 190), fil(S, C - H, -1, 1, RI), fil(S, H, -1, -1, 60), fil(FW - S, H, 1, -1, 60), fil(FW - S, M0 + 10, 1, 1, 44), shr(FW - 40, C - H, C)]
g("6", FW, six); g("9", FW, rot(six, FW))
g("7", FW, [R(10, C - H, FW, C), P((FW, C), (FW, C - H - 40), (376, 0), (180, 0), (460, C - H)), shr(10, C - H, C, False)])
g("8", FW, [ring(FW, ro=176, ri=60), B(S - 4, FW - S + 4), X((-20, 402), (34, 348), (-20, 294)), X((FW + 20, 402), (FW - 34, 348), (FW + 20, 294))], [], [B(S - 4, FW - S + 4)])
dot = lambda x, y=0: R(x, y, x + S - 10, y + S - 10)
g(".", 162, [dot(0)]); g(",", 162, [dot(0), P((40, 4), (162, 4), (96, -130), (0, -130))]); g(":", 162, [dot(0, 70), dot(0, 440)])
g("!", 190, [dot(14), P((0, C), (190, C), (166, 236), (24, 236))])
g("?", 640, [dot(210), R(20, C - H, 640, C), R(640 - S, 410, 640, C), P((640 - S, 460), (640, 460), (640, 392), (372, 236), (210, 236), (210, 320)), cut(640, C, 1, 1, 180), fil(640 - S, C - H, 1, 1, 60), shr(20, C - H, C, False)])
g("-", 380, [R(0, M0 + 4, 380, M1), shr(380, M0 + 4, M1), shr(0, M0 + 4, M1, False)]); g("+", 560, [R(0, M0 - 4, 560, M1 + 4), R(216, 68, 344, 628)])
g("/", 460, [P((290, C + 40), (460, C + 40), (170, -40), (0, -40))]); g("'", 150, [P((0, C), (150, C), (118, 460), (32, 460))]); g("%", 960, [ring(400, "abcd", 316, C, 0, 118, 96, 120, 44), ring(400, "abcd", 0, 384, 560, 118, 96, 120, 44), P((600, C), (750, C), (360, 0), (210, 0))])
g("\u00d7", 480, [P((0, 200), (92, 108), (480, 496), (388, 588)), P((388, 108), (480, 200), (92, 588), (0, 496))])
g('"', 330, [P((0, C), (140, C), (112, 460), (28, 460)), P((190, C), (330, C), (302, 460), (218, 460))]); g("\u2019", 162, [P((0, C), (162, C), (162, C - 130), (96, 430), (0, 430), (40, C - 150), (0, C - 150))]); g(";", 162, [dot(0, 440), dot(0), P((40, 4), (162, 4), (96, -130), (0, -130))]); g("\u2026", 600, [dot(0), dot(219), dot(438)])
paren = [(270, C + 40), (120, C + 40), (0, 540), (0, 160), (120, -40), (270, -40), (156, 190), (156, 510)]
g("(", 270, [P(*paren)]); g(")", 270, [P(*[(270 - a, b) for a, b in paren])]); g("\u2013", 500, [R(0, M0 + 4, 500, M1), shr(500, M0 + 4, M1), shr(0, M0 + 4, M1, False)]); g("\u2014", 800, [R(0, M0 + 4, 800, M1), shr(800, M0 + 4, M1), shr(0, M0 + 4, M1, False)])
g("#", 700, [P((150, C), (276, C), (206, 0), (80, 0)), P((424, C), (550, C), (480, 0), (354, 0)), R(20, 420, 700, 530), R(0, 170, 680, 280)])
g("&", 760, [R(24, C - H, 590, C), R(24, M0, 24 + S, C), R(0, M0 - 7, 760, M1 + 7), R(0, 0, S, M1 + 7), R(0, 0, 480 + S, H), R(480, 0, 480 + S, 520), cut(24, C, -1, 1, 170), fil(24 + S, C - H, -1, 1, 56), cut(0, 0, -1, -1, 180), fil(S, H, -1, -1, 60), cut(480 + S, 0, 1, -1, 180), fil(480, H, 1, -1, 60), shr(590, C - H, C), shr(760, M0 - 7, M1 + 7)])
SB = {"s": 46, "r": 34, "o": 12}
LS = {**{c: "s" for c in "BDEFHIKLMNPRU"}, **{c: "r" for c in "CGOQS0689"}, **{c: "o" for c in "AVWXYTZJ"}}
RS = {**{c: "s" for c in "HIJMNU"}, **{c: "r" for c in "BDGOPQSC0689"}, **{c: "o" for c in "AEFKLRTVWXYZ"}}
KERN = {"AV": -120, "AW": -90, "AY": -110, "AT": -100, "VA": -120, "WA": -90, "YA": -110, "TA": -100, "LT": -120, "LY": -130, "LV": -110, "LW": -80, "FA": -90, "PA": -90, "RY": -20, "RT": -16, "KO": -30, "YO": -30, "TO": -16, "OY": -30, "AN": -4, "HA": -4, "IA": -4, "LO": -20, "TY": 20, "YP": -10, "1:": 10}
def build():
    src = {}
    for i, (ch, (w, body, bar, joined)) in enumerate(G.items()):
        src["%d.body" % i] = LOGO.get(ch, body); src["%d.face" % i] = body; src["%d.small" % i] = body + joined
        if bar: src["%d.bar" % i] = bar
    with tempfile.TemporaryDirectory() as t:
        json.dump(src, open(t + "/i.json", "w")); r = subprocess.run(["godot", "--headless", "-s", ROOT + "/art/ui/poly_ops.gd", "--", t + "/i.json", t + "/o.json", "40"], capture_output=True, text=True, cwd=t, timeout=58)
        if not os.path.exists(t + "/o.json"): raise SystemExit(r.stdout + r.stderr)
        o = json.load(open(t + "/o.json"))
    fl = lambda cs: [[round(v, 1) for p in c for v in p] for c in cs]; out = {"cap": C, "glyphs": {}, "kern": KERN}
    for i, (ch, (w, body, bar, joined)) in enumerate(G.items()):
        l = SB[LS.get(ch, "r")]; adv = w + l + SB[RS.get(ch, "r")]; mv = lambda cs: [[[x + l, y] for x, y in c] for c in cs]
        b = mv(o["%d.body" % i]["face"]); fc = mv(o["%d.face" % i]["face"]); m = mv(o["%d.bar" % i]["face"]) if bar else []
        out["glyphs"][ch] = {"adv": adv, "body": fl(b), "bar": fl(m), "poly": fl(fc + m), "small": fl(mv(o["%d.small" % i]["face"]))}
    out["glyphs"][" "] = {"adv": 300, "body": [], "bar": [], "poly": [], "small": []}; json.dump(out, open(FILE, "w"), separators=(",", ":")); print("letters:", len(G), "bytes:", os.path.getsize(FILE), "points:", sum(len(c) // 2 for g in out["glyphs"].values() for c in g["poly"]))
if __name__ == "__main__": build()

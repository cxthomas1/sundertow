#!/usr/bin/env python3
"""SundertowDisplay: our own display typeface, drawn by code.
   python3 art/ui/build_font.py            builds game/assets/fonts/SundertowDisplay.ttf, SundertowDisplayPlate.ttf (mitred ink backing) and glyphs.json (polygons for the UI)
   python3 art/ui/build_font.py --proof    also draws out/ui/font_proof.png
Design: heavy, slightly wide capitals. Corners are cut flat like a milled plate, round letters have one long and one short cut, bar ends are sheared,
and each letter has one saw cut (the kerf), the same angle as the slot in a bolt."""
import json, os, subprocess, sys
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); OUT = ROOT + "/game/assets/fonts"
C, S, H, SL = 700, 196, 146, 0.30          # cap height, stem, bar, shear of bar ends (dx per dy)
M0, M1 = (C - H) / 2, (C + H) / 2          # middle bar
PLAIN = "--plain" in sys.argv              # inner run for the small-size font
GROW = 50                                  # ink backing around the letter
def R(x0, y0, x1, y1): return ["+", [[x0, y0], [x1, y0], [x1, y1], [x0, y1]]]
def N(x0, y0, x1, y1): return ["-", [[x0, y0], [x1, y0], [x1, y1], [x0, y1]]]
def P(*p): return ["+", [list(q) for q in p]]
def X(*p): return ["-", [list(q) for q in p]]
def cut(x, y, sx, sy, c):                  # cut an outer corner at (x, y); sx, sy point outwards. Facets are a little taller than wide
    a, b = c * 0.84, c
    return X((x - sx * a, y), (x, y - sy * b), (x + sx * 40, y - sy * b), (x + sx * 40, y + sy * 40), (x - sx * a, y + sy * 40))
def fil(x, y, sx, sy, c):                  # fill an inner corner at (x, y); sx, sy point into the solid corner
    if c <= 0: return None
    a, b = c * 0.84, c
    return P((x + sx * 6, y + sy * 6), (x - sx * a, y + sy * 6), (x - sx * a, y), (x, y - sy * b), (x + sx * 6, y - sy * b))
def shr(x, y0, y1, right=True):            # shear a bar end: the end follows the angle, longer at the top on the right, longer at the bottom on the left
    d = (y1 - y0) * SL
    return X((x, y1 + 1), (x + 80, y1 + 1), (x + 80, y0 - 1), (x - d, y0 - 1)) if right else X((x + d, y1 + 1), (x - 80, y1 + 1), (x - 80, y0 - 1), (x, y0 - 1))
def kerf(x, y, d=S * .60, t=30, side=1):   # saw cut from an outer edge inwards, rising to the right. Not in the small-size cut of the font
    if PLAIN: return None
    k = .42; a = 60
    if side > 0: return X((x - a, y - a * k), (x + d, y + d * k), (x + d, y + d * k + t), (x - a, y - a * k + t))
    return X((x + a, y + a * k), (x - d, y - d * k), (x - d, y - d * k + t), (x + a, y + a * k + t))
def ring(w, tl, tr, br, bl, y0=0, y1=C, x0=0, s=S, h=H, i=.5):
    i = i if isinstance(i, tuple) else (i,) * 4
    return [R(x0, y0, x0 + w, y1), N(x0 + s, y0 + h, x0 + w - s, y1 - h), cut(x0, y1, -1, 1, tl), cut(x0 + w, y1, 1, 1, tr), cut(x0 + w, y0, 1, -1, br), cut(x0, y0, -1, -1, bl),
            fil(x0 + s, y1 - h, -1, 1, tl * i[0]), fil(x0 + w - s, y1 - h, 1, 1, tr * i[1]), fil(x0 + w - s, y0 + h, 1, -1, br * i[2]), fil(x0 + s, y0 + h, -1, -1, bl * i[3])]
def rot(ops, w): return [[o, [[w - x, C - y] for x, y in p]] for o, p in ops]
def mir(ops, w): return [[o, [[w - x, y] for x, y in p]] for o, p in ops]
def sc(ops, k, dx=0, dy=0): return [[o, [[x * k + dx, y * k + dy] for x, y in p]] for o, p in ops]
G = {}                                     # name: (width, ops)
KY = 196
def g(n, w, *ops):
    f = []
    for o in ops: f.extend(o) if o and isinstance(o[0], list) or o == [] else f.append(o)
    G[n] = (w, [o for o in f if o])
g("B", 630, R(0, 0, 630, C), N(S, H, 630 - S, M0), N(S, M1, 630 - S - 14, C - H), cut(630, C, 1, 1, 130), cut(630, 0, 1, -1, 170), X((640, 432), (570, M1 - H / 2), (640, 268)), fil(630 - S, H, 1, -1, 50), fil(630 - S - 14, C - H, 1, 1, 40), kerf(0, KY))
g("E", 560, R(0, 0, S, C), R(0, C - H, 560, C), R(0, M0, 510, M1), R(0, 0, 560, H), shr(560, C - H, C), shr(510, M0, M1), shr(560, 0, H), kerf(0, KY))
g("F", 540, R(0, 0, S, C), R(0, C - H, 540, C), R(0, M0 - 20, 480, M1 - 20), shr(540, C - H, C), shr(480, M0 - 20, M1 - 20), kerf(0, KY - 60))
g("H", 670, R(0, 0, S, C), R(670 - S, 0, 670, C), R(0, M0, 670, M1), kerf(0, KY - 20), )
g("I", S + 8, R(0, 0, S + 8, C), kerf(0, KY))
g("K", 690, R(0, 0, S, C), P((S - 2, 206), (S - 2, 442), (424, C), (668, C)), P((290, 320), (440, 478), (696, 0), (462, 0)), kerf(0, KY - 40))
g("L", 530, R(0, 0, S, C), R(0, 0, 530, H), shr(530, 0, H), kerf(0, KY + 40))
g("M", 830, R(0, 0, S, C), R(830 - S, 0, 830, C), P((70, C), (250, C), (415, 420), (580, C), (760, C), (500, 180), (330, 180)), kerf(0, KY))
g("N", 690, R(0, 0, S, C), R(690 - S, 0, 690, C), P((0, C), (222, C), (690, 0), (468, 0)), kerf(0, KY - 20))
g("X", 700, P((0, C), (240, C), (700, 0), (460, 0)), P((700, C), (460, C), (0, 0), (240, 0)))
# figures: one width for all, so the damage number never jitters
g("one", 520, R(170, 0, 170 + S + 6, C), R(10, 0, 520, H), P((214, C), (300, C), (300, 516), (14, 516), (14, 590)), shr(520, 0, H), shr(10, 0, H, False), kerf(170, 262))
six = [R(0, 0, 600, M1 + 12), R(0, 0, S, C), R(0, C - H, 560, C), N(S, H, 600 - S, M0 + 4), cut(0, C, -1, 1, 260), cut(600, M1 + 12, 1, 1, 90), cut(600, 0, 1, -1, 220), cut(0, 0, -1, -1, 90), fil(S, C - H, -1, 1, 90), fil(600 - S, H, 1, -1, 50), shr(560, C - H, C)]
small = lambda dx, dy: sc(ring(366, 140, 60, 140, 60, 0, 404, 0, 120, 100), 1.0, dx, dy)
g("percent", 990, small(0, 296), small(624, 0), P((582, C), (736, C), (408, 0), (254, 0)))
dot = lambda x, y=0, s=S - 4: [R(x, y, x + s, y + 168), cut(x, y + 168, -1, 1, 50), cut(x + s, y, 1, -1, 50)]
g("period", S - 4, dot(0))
g("comma", S - 4, R(0, 0, S - 4, 168), P((40, 4), (S - 4, 4), (S - 60, -130), (0, -130)), cut(0, 168, -1, 1, 50))
g("colon", S - 4, dot(0, 70), dot(0, 420))
g("semicolon", S - 4, dot(0, 420), R(0, 70, S - 4, 238), P((40, 74), (S - 4, 74), (S - 60, -60), (0, -60)))
g("exclam", S + 20, dot(12), P((0, C), (S + 20, C), (S - 6, 236), (26, 236)))
g("quotesingle", 150, P((0, C), (150, C), (118, 440), (32, 440)))
g("quoteright", S - 24, P((10, C), (160, C), (160, 580), (90, 440), (0, 440), (30, 540), (10, 560)))
g("quotedbl", 340, P((0, C), (150, C), (118, 440), (32, 440)), P((190, C), (340, C), (308, 440), (222, 440)))
g("hyphen", 340, R(0, 280, 340, 420), shr(340, 280, 420), shr(0, 280, 420, False))
g("endash", 520, R(0, 280, 520, 420), shr(520, 280, 420), shr(0, 280, 420, False))
g("emdash", 800, R(0, 280, 800, 420), shr(800, 280, 420), shr(0, 280, 420, False))
g("plus", 520, R(0, 280, 520, 420), R(190, 90, 330, 610))
g("multiply", 460, P((0, 210), (100, 110), (460, 470), (360, 570)), P((360, 110), (460, 210), (100, 570), (0, 470)))
g("slash", 440, P((270, C + 40), (440, C + 40), (170, -40), (0, -40)))
g("numbersign", 700, P((190, C), (330, C), (250, 0), (110, 0)), P((450, C), (590, C), (510, 0), (370, 0)), R(20, 410, 690, 530), R(0, 170, 670, 290))
g("ellipsis", 660, dot(0), dot(240), dot(480))
g("A", 690, P((0, 0), (258, C), (690, C), (690, 0), (690 - S, 0), (690 - S, 146), (268, 146), (214, 0)), X((320, 286), (690 - S, 286), (690 - S, 554), (419, 554)), cut(690, C, 1, 1, 80))
g("C", 640, ring(640, 260, 90, 260, 90, i=(.5, 0, 0, .5)), X((640 - S - 1, 262), (700, 226), (700, 494), (640 - S - 1, 446)), kerf(0, KY + 40))
g("D", 660, R(0, 0, 660, C), N(S, H, 660 - S, C - H), cut(660, C, 1, 1, 130), cut(660, 0, 1, -1, 270), fil(660 - S, C - H, 1, 1, 60), fil(660 - S, H, 1, -1, 130), kerf(0, KY))
g("G", 660, ring(660, 260, 90, 260, 90, i=(.5, 0, .5, .5)), X((660 - S - 1, 370), (720, 370), (720, 498), (660 - S - 1, 446)), R(350, 236, 658, 370), kerf(0, KY + 40))
g("J", 540, R(540 - S, 0, 540, C), R(0, 0, 540, H), R(0, 0, S - 8, 270), X((-10, 270 - 60), (S + 10, 270 + 5), (S + 10, 330), (-10, 330)), cut(0, 0, -1, -1, 80), cut(540, 0, 1, -1, 240), fil(540 - S, H, 1, -1, 90))
g("O", 680, ring(680, 270, 95, 270, 95), kerf(0, KY + 30))
g("P", 620, R(0, 0, S, C), R(0, 220, 620, C), N(S, 220 + H, 620 - S, C - H), cut(620, C, 1, 1, 90), cut(620, 220, 1, -1, 200), fil(620 - S, C - H, 1, 1, 40), fil(620 - S, 220 + H, 1, -1, 80), kerf(0, KY - 90))
g("Q", 680, ring(680, 270, 95, 0, 95, i=(.5, .5, 0, .5)), P((370, 176), (584, 176), (740, -90), (524, -90)), kerf(0, KY + 30))
g("R", 660, R(0, 0, S, C), R(0, 226, 636, C), N(S, 226 + H, 636 - S, C - H), cut(636, C, 1, 1, 90), cut(636, 226, 1, -1, 120), fil(636 - S, C - H, 1, 1, 40), fil(636 - S, 226 + H, 1, -1, 50), P((290, 250), (540, 250), (676, 0), (446, 0)), kerf(0, KY - 90))
g("S", 610, R(0, C - H, 590, C), R(0, M0, S, C), R(0, M0, 610, M1), R(610 - S, 0, 610, M1), R(20, 0, 610, H), cut(0, C, -1, 1, 230), cut(0, M0, -1, -1, 80), cut(610, M1, 1, 1, 80), cut(610, 0, 1, -1, 230), fil(S, C - H, -1, 1, 70), fil(610 - S, H, 1, -1, 70), shr(590, C - H, C), shr(20, 0, H, False))
g("T", 620, R(0, C - H - 4, 620, C), R(212, 0, 212 + S, C), shr(620, C - H - 4, C), shr(0, C - H - 4, C, False), kerf(212, KY - 40))
g("U", 660, R(0, 0, S, C), R(660 - S, 0, 660, C), R(0, 0, 660, H), cut(0, 0, -1, -1, 95), cut(660, 0, 1, -1, 270), fil(S, H, -1, -1, 46), fil(660 - S, H, 1, -1, 130), kerf(0, 330))
g("V", 710, P((0, C), (222, C), (355, 246), (488, C), (710, C), (466, 0), (244, 0)))
g("W", 1010, P((0, C), (214, C), (306, 290), (408, C), (602, C), (704, 290), (796, C), (1010, C), (824, 0), (596, 0), (505, 380), (414, 0), (186, 0)))
g("Y", 700, P((0, C), (230, C), (350, 462), (470, C), (700, C), (448, 256), (448, 0), (252, 0), (252, 256)), kerf(252, 80))
g("Z", 600, R(0, C - H, 600, C), R(0, 0, 600, H), P((600 - 236, C - H + 20), (600, C - H + 20), (600, C - H - 10), (236, H - 20), (0, H - 20), (0, H + 10)), shr(600, 0, H), shr(0, C - H, C, False))
g("zero", 604, ring(604, 240, 90, 240, 90), kerf(0, KY + 30))
g("two", 590, R(0, C - H, 590, C), R(590 - S, 380, 590, C), P((590 - S, 430), (590, 430), (590, 340), (262, H - 4), (0, H - 4), (0, 176)), R(0, 0, 590, H), cut(590, C, 1, 1, 150), fil(590 - S, C - H, 1, 1, 60), shr(0, C - H, C, False), shr(590, 0, H))
g("three", 596, R(0, C - H, 596, C), R(150, M0, 596, M1), R(0, 0, 596, H), R(596 - S, 0, 596, C), cut(596, C, 1, 1, 110), cut(596, 0, 1, -1, 220), X((606, 436), (536, M1 - H / 2), (606, 264)), fil(596 - S, C - H, 1, 1, 36), fil(596 - S, H, 1, -1, 60), shr(0, C - H, C, False), shr(0, 0, H, False), shr(150, M0, M1, False))
g("four", 630, P((0, 124), (0, 288), (270, C), (546, C), (546, 0), (546 - S, 0), (546 - S, 124)), R(300, 124, 636, 264), X((194, 264), (546 - S, 264), (546 - S, 510)), shr(636, 124, 264))
g("five", 596, R(10, C - H, 570, C), R(10, M0, 10 + S, C), R(10, M0, 596, M1 + 6), R(596 - S, 0, 596, M1 + 6), R(0, 0, 596, H), cut(596, M1 + 6, 1, 1, 80), cut(596, 0, 1, -1, 230), fil(596 - S, H, 1, -1, 60), shr(570, C - H, C), shr(0, 0, H, False), X((8, M0 - 2), (60, M0 - 2), (8, M0 + 60)))
g("six", 600, six, kerf(0, KY + 90))
g("nine", 600, rot(six, 600))
g("seven", 576, R(0, C - H, 576, C), P((576, C), (576, 536), (336, 0), (116, 0), (362, C - H)), shr(0, C - H, C, False), kerf(206, 196, 120))
g("eight", 604, R(0, 0, 604, C), N(S, H, 604 - S, M0), N(S, M1, 604 - S, C - H), cut(0, C, -1, 1, 200), cut(604, C, 1, 1, 100), cut(604, 0, 1, -1, 220), cut(0, 0, -1, -1, 100), X((-10, 430), (58, 350), (-10, 270)), X((614, 430), (546, 350), (614, 270)), fil(S, C - H, -1, 1, 46), fil(604 - S, H, 1, -1, 46))
par = P((92, -80), (0, 90), (0, 610), (92, 780), (262, 780), (S - 10, 610), (S - 10, 90), (262, -80))
g("parenleft", 262, par)
g("parenright", 262, mir([par], 262))
g("question", 570, dot(150), R(0, C - H, 570, C), R(570 - S, 400, 570, C), P((570 - S, 440), (570, 440), (570, 380), (336, 232), (150, 232), (150, 300)), cut(570, C, 1, 1, 150), fil(570 - S, C - H, 1, 1, 60), shr(0, C - H, C, False))
g("ampersand", 730, sc(ring(500, 200, 80, 60, 60, 330, C, 40, S, 124), 1), sc(ring(570, 60, 60, 200, 90, 0, 440, 0, S, H), 1), P((350, 330), (570, 250), (750, 0), (510, 0)), R(560, 250, 710, 390), shr(710, 250, 390), X((570, 390), (770, 390), (770, 470), (540, 470)))
g("space", 230)
CP = {"zero": 0x30, "one": 0x31, "two": 0x32, "three": 0x33, "four": 0x34, "five": 0x35, "six": 0x36, "seven": 0x37, "eight": 0x38, "nine": 0x39, "percent": 0x25, "period": 0x2E, "comma": 0x2C, "colon": 0x3A, "semicolon": 0x3B, "exclam": 0x21,
      "question": 0x3F, "quotesingle": 0x27, "quoteright": 0x2019, "quotedbl": 0x22, "hyphen": 0x2D, "endash": 0x2013, "emdash": 0x2014, "plus": 0x2B, "multiply": 0xD7, "slash": 0x2F, "parenleft": 0x28, "parenright": 0x29, "ampersand": 0x26, "numbersign": 0x23, "ellipsis": 0x2026, "space": 0x20}
DIG = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
# side bearings: straight sides, cut (round) sides and open or slanted sides get different room
SB = {"s": 40, "r": 30, "o": 14}
LSB = {**{c: "s" for c in "BDEFHIKLMNPRU"}, **{c: "r" for c in "CGOQSJ"}, **{c: "o" for c in "AVWXYTZ"}}
RSB = {**{c: "s" for c in "AHIJMNU"}, **{c: "r" for c in "BDGOPQSC"}, **{c: "o" for c in "EFKLRTVWXYZ"}}
FIGW = 664
def metrics(n):
    w = G[n][0]
    if n in DIG: return FIGW, (FIGW - w) / 2 + {"one": 6, "seven": 4, "four": -6}.get(n, 0)
    if n == "space": return w, 0
    l = SB[LSB[n]] if n in LSB else 30; r = SB[RSB[n]] if n in RSB else 30
    return w + l + r, l
KERN = {("A", "V"): 0, ("L", "T"): -110, ("L", "Y"): -120, ("L", "V"): -90, ("L", "W"): -70, ("L", "O"): -20, ("T", "A"): -120, ("T", "O"): -20, ("T", "C"): -20, ("T", "S"): -20, ("T", "period"): -130, ("T", "comma"): -130, ("F", "A"): -90, ("F", "period"): -130, ("F", "comma"): -130, ("P", "A"): -100,
        ("P", "period"): -150, ("P", "comma"): -150, ("Y", "A"): -120, ("Y", "O"): -40, ("Y", "period"): -140, ("Y", "comma"): -140, ("V", "A"): -120, ("V", "O"): -30, ("V", "period"): -130, ("W", "A"): -90, ("W", "period"): -100, ("K", "O"): -40, ("K", "C"): -40, ("K", "Y"): -20, ("R", "T"): -20, ("R", "Y"): -24, ("R", "V"): -20, ("R", "O"): -10,
        ("D", "Y"): -30, ("D", "V"): -24, ("O", "Y"): -40, ("O", "A"): -50, ("O", "V"): -30, ("O", "X"): -40, ("O", "T"): -20, ("B", "Y"): -30, ("X", "O"): -36, ("X", "C"): -36, ("H", "A"): -8, ("M", "A"): -8, ("N", "A"): -8, ("I", "A"): -8, ("B", "A"): -20, ("S", "A"): -10, ("D", "A"): -40,
        ("P", "J"): -90, ("F", "J"): -80, ("T", "J"): -90, ("Y", "J"): -90, ("V", "J"): -70, ("A", "T"): 0, ("Z", "O"): -14, ("quoteright", "S"): -20, ("L", "quoteright"): -120, ("one", "one"): -40, ("one", "percent"): 0, ("seven", "percent"): 0, ("slash", "slash"): -100}
def lookup_contours():
    tmp = os.environ.get("TMPDIR", "/tmp"); a, b = tmp + "/sd_in.json", tmp + "/sd_out.json"
    json.dump({n: o for n, (w, o) in G.items() if o}, open(a, "w"))
    r = subprocess.run(["godot", "--headless", "-s", ROOT + "/art/ui/poly_ops.gd", "--", a, b, str(GROW)], capture_output=True, text=True, cwd=tmp, timeout=60)
    if "ERROR" in r.stdout + r.stderr: print(r.stdout, r.stderr)
    return json.load(open(b))
def clean(c):                              # drop repeated and collinear points
    c = [p for i, p in enumerate(c) if abs(p[0] - c[i - 1][0]) + abs(p[1] - c[i - 1][1]) > 1.2]; r = []
    for i, p in enumerate(c):
        a, b = c[i - 1], c[(i + 1) % len(c)]
        cr = (p[0] - a[0]) * (b[1] - p[1]) - (p[1] - a[1]) * (b[0] - p[0]); ln = ((b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2) ** .5
        if abs(cr) > .8 * max(ln, 1): r.append(p)
    return r
def area(c): return sum(c[i - 1][0] * p[1] - p[0] * c[i - 1][1] for i, p in enumerate(c)) / 2
def build(cont, key, fname, family):
    order = [".notdef"] + list(G); cmap = {}
    for n in G:
        cp = CP.get(n) or (ord(n) if len(n) == 1 else None)
        cmap[cp] = n
        if len(n) == 1: cmap[ord(n.lower())] = n
    cmap[0xA0] = "space"; cmap[0x2018] = "quoteright"; cmap[0x201C] = cmap[0x201D] = "quotedbl"; cmap[0x2212] = "endash"
    glyphs, hm = {}, {}
    for n in order:
        pen = TTGlyphPen(None)
        if n == ".notdef": hm[n] = (500, 0); glyphs[n] = pen.glyph(); continue
        adv, l = metrics(n)
        for c in (cont[n][key] if n in cont else []):
            pts = [(round(x + l), round(y)) for x, y in reversed(c)]      # TrueType: outer rings clockwise
            pen.moveTo(pts[0]); [pen.lineTo(p) for p in pts[1:]]; pen.closePath()
        glyphs[n] = pen.glyph(); hm[n] = (round(adv), 0)
    fb = FontBuilder(1000, isTTF=True); fb.setupGlyphOrder(order); fb.setupCharacterMap(cmap); fb.setupGlyf(glyphs)
    gl = fb.font["glyf"]; hm = {n: (a, getattr(gl[n], "xMin", 0) or 0) for n, (a, _) in hm.items()}
    fb.setupHorizontalMetrics(hm); fb.setupHorizontalHeader(ascent=860, descent=-200)
    fb.setupNameTable({"familyName": family, "styleName": "Heavy", "uniqueFontIdentifier": family + " 1.0", "fullName": family + " Heavy", "psName": family.replace(" ", "") + "-Heavy", "version": "Version 1.0", "copyright": "Drawn by code for the game SUNDERTOW."})
    fb.setupOS2(sTypoAscender=860, sTypoDescender=-200, usWinAscent=900, usWinDescent=240, sCapHeight=C, sxHeight=C, usWeightClass=900, usWidthClass=6); fb.setupPost()
    fea = "feature kern {\n" + "".join("  pos %s %s %d;\n" % (a, b, v) for (a, b), v in KERN.items() if v) + "} kern;\n"
    fb.addOpenTypeFeatures(fea); fb.save(OUT + "/" + fname)
def polys(cont, n): l = metrics(n)[1]; return [[round(v, 1) for x, y in c for v in (x + l, y)] for c in (cont[n]["face"] if n in cont else [])]
def main():
    os.makedirs(OUT, exist_ok=True); cont = lookup_contours()
    for n in cont:
        for k in ("face", "plate"): cont[n][k] = [c for c in (clean(c) for c in cont[n][k]) if len(c) > 2 and abs(area(c)) > 60]
    if PLAIN:
        build(cont, "face", "SundertowSmall.ttf", "Sundertow Small"); json.dump({n: polys(cont, n) for n in G}, open(os.environ.get("TMPDIR", "/tmp") + "/sd_plain.json", "w")); return
    subprocess.run([sys.executable, os.path.abspath(__file__), "--plain"], check=True)
    build(cont, "face", "SundertowDisplay.ttf", "Sundertow Display"); build(cont, "plate", "SundertowDisplayPlate.ttf", "Sundertow Display Plate")
    plain = json.load(open(os.environ.get("TMPDIR", "/tmp") + "/sd_plain.json"))
    js = {"cap": C, "glyphs": {}, "kern": {}}; u = lambda n: chr(CP.get(n) or ord(n))
    for n in G:
        a, l = metrics(n); js["glyphs"][u(n)] = {"adv": round(a), "poly": polys(cont, n), "small": plain[n]}
    for (a, b), v in KERN.items():
        if v: js["kern"][u(a) + u(b)] = v
    json.dump(js, open(OUT + "/glyphs.json", "w"), separators=(",", ":"), ensure_ascii=False); print("ok", len(G), "glyphs")
    if "--proof" in sys.argv: proof()
def proof():
    from PIL import Image, ImageDraw, ImageFont
    im = Image.new("RGB", (1920, 1500), "#FBF2DE"); d = ImageDraw.Draw(im); F = lambda s, p="", sm=0: ImageFont.truetype(OUT + ("/SundertowSmall.ttf" if sm else "/SundertowDisplay%s.ttf" % p), s); ink = "#1A0F24"
    y = 20
    for t in ["ABCDEFGHIJKLM", "NOPQRSTUVWXYZ", "0123456789%"]: d.text((40, y), t, font=F(150), fill=ink); y += 150
    for t in ["READY  GO!  GAME", "FINAL STOCK  SKIP"]: d.text((40, y), t, font=F(130), fill="#E8392C"); y += 126
    d.text((40, y), "HUMPH  HIGH FIVE  MORSEL  TAVERN  LAYOUT  WAKEFUL  JUXTAPOSED", font=F(44, "", 1), fill=ink); y += 56
    d.text((40, y), "THE OPEN PALM & CO.  “IT’S 3:07, OK?”  #1 – 2×4 (YES/NO) + 50; TYPE-O…  LV.  AVATAR  KYOTO", font=F(36, "", 1), fill=ink); y += 54
    d.rectangle((0, y, 1920, 1500), fill="#F6CDB6"); d.rectangle((960, y, 1920, 1500), fill="#CFE6F2")
    for x0 in (30, 990):
        yy = y + 16
        for i, (t, c) in enumerate([("0", "#FBF2DE"), ("36", "#FFE08A"), ("87", "#FFA62B"), ("124", "#EE5A2B"), ("163", "#A8142C"), ("259", "#A8142C"), ("48", "#FFC93F")]):
            x = x0 + (i % 3) * 300; yv = yy + (i // 3) * 190; w = F(130).getlength(t)
            d.text((x + 3, yv + 5), t, font=F(130, "Plate"), fill=ink); d.text((x, yv), t, font=F(130, "Plate"), fill=ink); d.text((x, yv), t, font=F(130), fill=c)
            d.text((x + w + 2, yv + 65), "%", font=F(65, "Plate"), fill=ink); d.text((x + w + 2, yv + 65), "%", font=F(65), fill=c)
        d.text((x0 + 320, yy + 440), "SKIP  P1  22 PX", font=F(31, "", 1), fill=ink)
    im.save(ROOT + "/out/ui/font_proof.png")
if __name__ == "__main__": main()

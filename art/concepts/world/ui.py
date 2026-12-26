#!/usr/bin/env python3
"""The new look of the interface, as pictures: logo, icon, title, fighter select, HUD, results, and the parts they are made of.
   NODE_PATH=$(npm root -g) python3 art/concepts/world/ui.py <names>      no name = the list. Two or three names per call stay under a minute
   HUD pictures need the arena first: python3 art/concepts/world/ui_stage.py
Writes out/world/ui_*.png. Specification: docs/contracts/UI_LOOK.md. Numbers: ui_look.json. Letters: ui_letters.py, burst star: ui_burst.py, drawing kit: ui_kit.py, wordmark: ui_logo.py, core: ui_core.py, match: ui_match.py."""
import sys
from ui_match import *
from ui_kit import _c
# ====================================================================== logo
def pic_sketches():
    P = "#F7F7FB"; b = ""
    for i, (n, t) in enumerate((("1", "THE LIGHT IS THE CROSSBAR OF EVERY LETTER"), ("2", "THE WORD BREAKS OUT FROM ONE POINT"), ("3", "THE STAR RISES BEHIND THE WORD"))):
        y = 60 + i * 340; b += text(n, 60, y + 44, 44, INK) + text(t, 124, y + 44, 31, INK) + (line((60, y - 26), (1860, y - 26), 2, "#C9CBDD") if i else "")
    band = lambda q, y: clip(q, [(0, y), (1920, y), (1920, y + 250), (0, y + 250)])
    b += band(logo("HYPERGIANT", 960, 320, 112, INK, None, INK, None, align=.5, tall=.8), 124) + band(sketch_burst("HYPERGIANT", 960, 650, 150, INK, P), 464) + band(sketch_horizon("HYPERGIANT", 960, 990, 150, INK, P), 804)
    save("ui_logo_sketches.png", b, bg=P)
def pic_logo():
    b = rect(0, 0, 1920, 560, SPACE) + ell(1220, 270, 1250, 250, -9, 3, TRACE) + logo("HYPERGIANT", 960, 335, 116, PEARL, PEARL2, "#FFFFFF", GOLD2, align=.5, tall=.8, reach=(1.6, 1.3))
    b += rect(0, 560, 1920, 300, "#F4F5FC") + logo("HYPERGIANT", 560, 746, 66, "#121A45", "#3B4A8C", "#FFD65A", EMBER, align=.5, tall=.8)
    b += rect(1120, 560, 800, 300, "#F7B24A") + logo("HYPERGIANT", 1520, 740, 46, INK, None, INK, None, align=.5, tall=.8)
    b += rect(0, 860, 1920, 220, SPACE2)
    for s, x in ((160, 60), (96, 250), (64, 376), (32, 470)): b += group(icon(s, round_=.22), x, 970 - s / 2)
    b += group(icon(64, bg="#F4F5FC", col="#121A45", lo="#3B4A8C", glow=EMBER, light=GOLD, orbit="#C9D0EC", round_=.22), 540, 938) + group(icon(64, bg="#F7F7FB", col=INK, lo=INK, glow=INK, light=INK, orbit=None, round_=.22), 634, 938)
    for w, x in (("SOLSTICE", 930), ("OUTPOST", 1310), ("KESTREL", 1690)): b += logo(w, x, 984, 27, PEARL, PEARL2, "#FFFFFF", GOLD2, align=.5, tall=.8)
    save("ui_logo.png", b)
def pic_icon():
    for s in (512, 180, 64): save(f"ui_icon_{s}.png", icon(512), 512, 512, s / 512)
# ====================================================================== title
def the_logo(x, k=1.0, y=250): return logo("HYPERGIANT", x, y, 116 * k, PEARL, PEARL2, "#FFFFFF", GOLD2, edge=SPACE, ew=9 * k, align=.5, tall=.8, reach=(2.2, 1.6))
def title(W=1920, touch=False):
    """The star stands between the two who want it. Hero right, on the deck, facing it. Villain left, over nothing."""
    m = W / 2; sx, sy = m - 20, 640; b = rect(0, 0, W, 1080, SPACE) + stars(11, 130, (0, 0, W, 1080)) + burst_star(sx, sy, 500)
    b += figure("qualm", m - 500, 926, 860, flip=True, rim="1,-.1,5,#B9C9FF") + deck(m + 150, W + 60, 1030, 1.15) + figure("high_five", m + 460, 1022, 740, flip=True, rim="-1,-.1,5,#FFF1C2") + the_logo(m)
    t = "TAP TO START" if touch else "PRESS ANY BUTTON"; w = width(t, 40) + 104; h = 123 if touch else 104; x = 150 if touch else 96
    return b + chosen(x, 1080 - 58 - h, w, h, GOLD2) + text(t, x + 44, 1080 - 58 - h / 2 + 20, 40, INK)
def pic_title(): save("ui_title.png", title())
def pic_title_phone(): b = title(2337, True); save("ui_title_844.png", b, 2337, 1080, 390 / 1080); save("ui_title_844@2x.png", b, 2337, 1080, 780 / 1080)
def pic_title_arena():
    """The same title over the running arena: for the build that keeps the live picture behind the title."""
    b = png(Image.open(ui_stage.OUT + "/_ui_stage_4.png"), 0, 0, 1080) + figure("qualm", 420, 900, 760, flip=True, ring="4,#E8F6FF") + figure("high_five", 1440, 990, 720, flip=True, ring="4,#E8F6FF") + the_logo(960)
    save("ui_title_arena.png", b + chosen(96, 918, width("PRESS ANY BUTTON", 40) + 104, 104, GOLD2) + text("PRESS ANY BUTTON", 140, 990, 40, INK))
# ====================================================================== fighter select
def arrow(x, y, r, d, col, edge=None, w=0): return poly([(x + d * r, y), (x - d * r * .62, y - r * .9), (x - d * r * .62, y + r * .9)], col, edge, w)
SIDE = {k: v["side"] for k, v in LOOK["fighter"].items() if k != "_"}; SUIT = {k: v["suits"] for k, v in LOOK["fighter"].items() if k != "_"}
def bay_bg(who, x0, x1, low, cx):
    col, dark = FIGHTER[who][:2]; ed = lambda x, y: x + (442 - y) * .2; shape = [(ed(x0, 0), 0), (ed(x1, 0), 0), (ed(x1, low), low), (ed(x0, low), low)]; vill = SIDE[who] == "VILLAIN"
    face = mix(mix(SPACE2, FIGHTER[who][3], .55), SPACE, .30 if vill else .0); o = poly(shape, face) + clip(circ(cx + 20, low * .55, 300, mix(face, col, .10 if vill else .22)) + circ(cx + 20, low * .55, 205, mix(face, col, .20 if vill else .40)) + ell(cx + 20, low * .55, 430, 96, -16, 3, mix(face, col, .55)) + ell(cx + 20, low * .55, 610, 150, -16, 3, mix(face, col, .30)), shape)
    return o, shape, ed
def bay_line(x, y, w, h, t, on=False, acc=GOLD2, arrows=False, ready=False):
    if ready: return poly(plate(x, y, w, h), acc) + light(x - 14, y + 1, x + w, 12, 2, acc) + text(t, x + w / 2, y + h / 2 + 24, 48, INK, .5, max_w=w - 60)
    o = (poly(plate(x, y, w, h), PEARL) + light(x - 14, y + 1, x + w, 12, 2, acc)) if on else (poly(plate(x, y, w, h), "#0E1538", o=.86) + light(x, y + 2, x + w, 4.5, 1.4)); ink = INK if on else PEARL
    if arrows: o += arrow(x + 34, y + h / 2, 17, -1, ink) + arrow(x + w - 40, y + h / 2, 17, 1, ink)
    return o + text(t, x + w / 2, y + h / 2 + 17, 34, ink, .5, max_w=w - 130)
def suit_line(x, y, w, h, suits, sel):
    """The colours: no plate, so that hands and weapon stay in sight. Only the four diamonds and two arrows, each with an ink outline. The place to touch is as large as any other line."""
    o = arrow(x + 34, y + h / 2, 21, -1, PEARL, INK, 12) + arrow(x + w - 40, y + h / 2, 21, 1, PEARL, INK, 12); q = lambda xx, r: [(xx, y + h / 2 - r * 1.3), (xx + r, y + h / 2), (xx, y + h / 2 + r * 1.3), (xx - r, y + h / 2)]
    for i, c in enumerate(suits): xx = x + w / 2 + (i - (len(suits) - 1) / 2) * 66; o += (poly(q(xx, 31), PEARL, INK, 12) + poly(q(xx, 22), c, INK, 4)) if i == sel else poly(q(xx, 21), c, INK, 13)
    return o
def rail(W, y, who, n, marks, tw=186, th=123, gap=23):
    """The fighters in one row. who = those that exist; the places after them stay dark until somebody comes."""
    tot = n * tw + (n - 1) * gap; x0 = (W - tot) / 2; o = ell(W / 2, y + th * .42 + 9000, 9000, 9000, 0, 3, TRACE, 262, 278)
    for i in range(n):
        x = x0 + i * (tw + gap); p = plate(x, y, tw, th)
        if i >= len(who): o += poly(p, "#10183F") + taper(x, y + 2, x + tw, 3, 1, TRACE) + small_core(x + tw / 2, y + th / 2, 20, "", False); continue
        w = who[i]; mk = marks.get(w); col = FIGHTER[w][0]; f = mix(SPACE2, FIGHTER[w][3], .7); o += poly(p, f) + clip(circ(x + tw * .55, y + th * .55, th * .52, mix(f, col, .35)), p) + bust(w, x + tw * .26, y + 5, tw * .72, th - 5, p, zoom=.92)
        if mk: t, pc = mk; c, cw = chip(x, y + th - 42, t, pc, 42); o += light(x - 26, y, x + tw + 26, 12, 2, pc) + poly([(x, y), (x + 5, y), (x + 5, y + th), (x, y + th)], pc) + c
        else: o += light(x, y + 2, x + tw, 4.5, 1.4)
    return o
def big_call(x, y, w, h, t, cap):
    p = plate(x, y, w, h); return poly(p, GOLD) + poly([(x + w * .74, y), (x + w, y)] + p[2:4] + [(x + w * .74 - h * .36, y + h)], GOLD2) + light(x - 80, y, x + w + 180, 15, 2, GOLD2) + glint(x, y, 72, 30, GOLD2) + glint(x, y, 58, 22, LIGHT) + text(t, x + w / 2, y + h / 2 + cap / 2, cap, INK, .5, max_w=w - 90)
# where a fighter stands in his bay: height of the whole picture, lowest point, share of the bay
STAND = {"high_five": (800, 968, .0), "skip": (800, 938, .02), "humph": (600, 800, .02), "qualm": (980, 1010, -.05)}
def select(W, crew, tiles=4, m=28, touch=False):
    """crew: [who, tag, cpu level or 0, ready, costume]."""
    low, H, TAP, GAP, LOW = 738, 1080, 123, 23, 929; o = rect(0, 0, W, H, SPACE); n = len(crew); xs = [W * k / n + (46 * (1 - k / n) if 0 < k < n else (-400 if k == 0 else 400)) for k in range(n + 1)]; over = ""
    for i, (who, tag, cpu, ready, suit) in enumerate(crew):
        x0, x1 = xs[i], xs[i + 1]; pc = PLAYER[i]; vx0, vx1 = max(0, x0), min(W, x1); g_, shape, ed = bay_bg(who, vx0 if i else -220, vx1 if i < n - 1 else W + 220, low, (vx0 + vx1) / 2); L = max(m, ed(x0, 100) + 32); R_ = min(W - m, ed(x1, low - 150) - 26) if i < n - 1 else W - m; bx = max(m, ed(x0, low - 60) + 34); bw = R_ - bx; o += g_
        fh, ft, dx = STAND[who]; fx = (vx0 + vx1) / 2 + 40 + dx * (vx1 - vx0); flip = i >= n / 2 and who != "qualm"; o += clip(figure(who, fx, ft + (44 if touch else 0), fh, flip=flip, rim="-1,-.3,5,#B9C9FF" if who == "qualm" else ""), shape)
        if i: a, c = (ed(x0, 0), 0), (ed(x0, low), low); o += poly([(a[0] - 7, 0), (a[0] + 7, 0), (c[0] + 2, low), (c[0] - 2, low)], PEARL)
        c, cw = chip(L + (0 if i or not touch else 150), 34, tag, pc, 52, 34); over += light(vx0 - 10 if i else -20, 8, vx1, 17, 5, pc) + c
        ny = 178 + (56 if touch else 0); over += text(FIGHTER[who][4], L, ny, 66, PEARL, edge=INK, w=6, max_w=(vx1 - vx0) * .72) + text(SIDE[who], L, ny + 50, 31, PEARL, edge=INK, w=5)
        y1, y2 = low - 20 - TAP, low - 20 - TAP * 2 - GAP
        if ready: over += bay_line(bx, y1, bw, TAP, "READY", acc=pc, ready=True)
        elif cpu: over += bay_line(bx, y1, bw, TAP, f"LEVEL {cpu}", arrows=True)
        else: over += bay_line(bx, y1, bw, TAP, "READY?", on=True, acc=pc) + suit_line(ed(x0, y2) + 40, y2, ed(x1, y2 + TAP) - ed(x0, y2) - 70, TAP, SUIT[who], suit)
    o += over + rect(0, low, W, H - low, SPACE) + taper(-10, low, W + 10, 5, 5, RIM) + taper(-10, low, W + 10, 2.4, 2.4, LIGHT) + rail(W, 762, ["high_five", "humph", "skip", "qualm"], tiles, {"high_five": ("P1", PLAYER[0]), "humph": ("P2", PLAYER[1])}, tw=min(186, (W - 2 * m - 23 * (tiles - 1)) / tiles), th=123)
    k = (W - 2 * m) / 1864; X = lambda v: m + (v - 28) * k; bars = [(28, 380, "cores"), (431, 250, "7:00"), (704, 300, "STAGE"), (1027, 220, "MOVES")]
    for x, w, t in bars:
        xx, ww = X(x), w * k; o += glass(xx, LOW, ww, TAP)
        if t == "cores": o += arrow(xx + 40, LOW + TAP / 2, 17, -1, PEARL) + arrow(xx + ww - 46, LOW + TAP / 2, 17, 1, PEARL) + "".join(small_core(xx + ww / 2 + (j - 1) * 56, LOW + TAP / 2, 23) for j in range(3))
        else: o += text(t, xx + ww / 2, LOW + TAP / 2 + 18, 36, PEARL, .5, max_w=ww - 40)
    o += big_call(X(1290), 911, 602 * k, 141, "FIGHT", 82)
    if touch: o += glass(m, 28, 140, TAP, "#0E1538") + BACK(m + 70, 90)
    return o
def BACK(x, y): return poly([(x - 30, y), (x + 2, y - 30), (x + 2, y - 10), (x + 28, y - 10), (x + 28, y + 10), (x + 2, y + 10), (x + 2, y + 30)], PEARL)
CREW = [("high_five", "P1", 0, True, 0), ("humph", "P2", 0, False, 0), ("skip", "CPU 3", 4, False, 0), ("qualm", "CPU 4", 6, False, 0)]
def pic_select(): save("ui_select.png", select(1920, CREW))
def pic_select_phone():
    b = select(2337, CREW, m=130, touch=True); save("ui_select_844.png", b, 2337, 1080, 390 / 1080); save("ui_select_844@2x.png", b, 2337, 1080, 780 / 1080)
def pic_select_nine(): save("ui_select_9.png", group(select(1920, CREW, tiles=9), 0, -700), 1920, 380)
# ====================================================================== match
def pic_hud(): save("ui_hud_2.png", two()); save("ui_hud_4.png", four())
def pic_hud_phone():
    for n, f in (("2", two), ("4", four)): b = f(True); save(f"ui_hud_{n}_844.png", b, 2338, 1080, 390 / 1080); save(f"ui_hud_{n}_844@2x.png", b, 2338, 1080, 780 / 1080)
def pic_touch():
    im = png(Image.open(ui_stage.OUT + "/_ui_stage_2p.png"), -418, 0, 1080); b = rect(0, 0, 1920, 1080, SPACE) + im + rect(0, 0, 1920, 150, SPACE) + text("THE BUTTONS ON THE GLASS", 60, 104, 52, PEARL) + light(60, 134, 1860, 7, 1.5); r = 128
    for i, (a, t, q) in enumerate((("attack", "At rest: ink at 28 percent", {}), ("attack", "A finger is on it: the colour at 80", {"down": True}), ("attack", "A fighter is behind it: ink at 10", {"behind": True}))):
        x = 330 + i * 630; b += (figure("high_five", x + 10, 500, 330, ring="2,#E8F6FF") if i == 2 else "") + touch_button(a, x, 340, r, TOUCH[a][3], **q)
    b += rect(0, 508, 1920, 70, SPACE) + "".join(body(t, 330 + i * 630, 554, 32, PEARL, "middle") for i, t in enumerate(("At rest: ink at 28 percent", "A finger is on it: the colour at 80", "A fighter is behind it: ink at 10")))
    for i, a in enumerate(("heavy", "special", "jump", "shield", "grab")): x = 220 + i * 370; q = TOUCH[a]; b += touch_button(a, x, 730, q[2] * PU / 2 * 1.15, q[3])
    b += rect(0, 878, 1920, 202, SPACE) + "".join(body(f"{TOUCH[a][0]} / {TOUCH[a][1]}, size {TOUCH[a][2]}", 220 + i * 370, 924, 32, PEARL, "middle") for i, a in enumerate(("heavy", "special", "jump", "shield", "grab")))
    save("ui_touch.png", b + body("Middle of each button in points from the right and the lower edge, on a phone 390 points high.", 60, 996, 30, PEARL2) + body("Ring 6 units. Sign, ring and word always at full strength. The ink takes 4 frames to fade.", 60, 1042, 30, PEARL2))
# ====================================================================== results
def pic_results():
    col, dark, pale, bay, name = FIGHTER["high_five"]; b = rect(0, 0, 1920, 1080, SPACE) + stars(5, 120) + burst_star(1770, 380, 540) + deck(1190, 1990, 1012, 1.15) + figure("high_five", 1545, 1004, 860, rim="1,-.2,5,#FFF1C2")
    b += glass(28, 28, 140, 124) + BACK(98, 90); c, cw = chip(200, 40, "P1", PLAYER[0], 52, 34); b += c + text("AFTER 2:13", 200 + cw + 22, 83, 34, PEARL)
    w = width("WINS", 84); b += text("HIGH FIVE", 60, 312, 112, PEARL, edge=INK, w=9) + text("WINS", 60, 440, 84, pale, edge=INK, w=8) + light(60 + w + 40, 398, 960, 13, 1.5, col)
    H = [("KOS", 590), ("FALLS", 714), ("DEALT", 846), ("TAKEN", 978)]; y = 520; b += "".join(text(h, x, y, 31, LINE, .5, max_w=116) for h, x in H)
    for i, (who, tag, v) in enumerate((("high_five", "P1", (4, 1, 312, 128)), ("humph", "P2", (3, 3, 268, 251)), ("qualm", "CPU 4", (2, 3, 219, 240)), ("skip", "CPU 3", (1, 3, 164, 344)))):
        yy = 540 + i * 78; win = i == 0; pc = PLAYER[[0, 1, 3, 2][i]]; ink = INK if win else PEARL; p = plate(60, yy, 1000, 70); b += poly(p, PEARL if win else GLASS) + (light(20, yy, 1130, 12, 2, col) if win else light(60, yy + 2, 1060, 4, 1.2)); cc, _ = chip(74, yy + 14, tag, pc, 42, 31); b += cc + small_core(290, yy + 35, 19, who) + text(FIGHTER[who][4], 322, yy + 35 + 17, 34, ink, max_w=206) + "".join(text(str(q), x, yy + 52, 34, ink, .5) for q, (_, x) in zip(v, H))
    for x, w_, l in ((610, 230, ("FIGHTER", "SELECT")), (863, 230, ("MAIN", "MENU"))): b += glass(x, 899, w_, 132) + "".join(text(q, x + w_ / 2, 957 + j * 46, 31, PEARL, .5) for j, q in enumerate(l))
    save("ui_results.png", b + big_call(60, 890, 520, 141, "REMATCH", 70))
# ====================================================================== the core and the parts, explained
def pic_core():
    b = rect(0, 0, 1920, 1080, SPACE) + text("THE CORE", 60, 104, 60, PEARL) + light(60, 134, 1860, 7, 1.5); xs = (430, 820, 1210, 1600); R_ = ("0 TO 49", "50 TO 99", "100 TO 149", "FROM 150")
    for i, p in enumerate((12, 74, 128, 187)): x = xs[i]; b += core(x, 330, 104, p, "high_five") + number(p, x, 588, 90, .5) + text(ST[i]["name"], x, 666, 40, heat(p), .5) + text(R_[i], x, 716, 31, LINE, .5)
    b += rect(0, 756, 1920, 324, "#DCE6F5")
    for i, p in enumerate((12, 74, 128, 187)): b += "".join(core(xs[i] - 123 + j * 82, 836, 28, p, w, black=INK) + core(xs[i] - 123 + j * 82, 936, 28, p, w) for j, w in enumerate(("skip", "high_five", "humph", "qualm")))
    b += body("In black", 60, 846, 30, INK) + body("Small", 60, 946, 30, INK)
    for i, f in enumerate((0, 60, 36, 20)):  # rhythm: one mark for every pulse in two seconds
        x0 = xs[i] - 150; b += line((x0, 1040), (x0 + 300, 1040), 3, "#8E9DDC") + ("".join(poly([(x0 + k * f * 2.5 - 5, 1040), (x0 + k * f * 2.5, 1016), (x0 + k * f * 2.5 + 5, 1040)], INK) for k in range(int(120 / f) + 1)) if f else "")
    save("ui_core.png", b + body("Two seconds", 60, 1048, 30, INK))
def pic_parts():
    b = space(seed=4, n=60) + text("PARTS", 60, 104, 60, PEARL) + light(60, 134, 1860, 7, 1.5); L = lambda t, x, y: body(t, x, y, 30, PEARL2)
    b += L("At rest", 60, 178) + glass(60, 226, 420, 123) + text("TRAINING", 100, 306, 40, PEARL) + L("Chosen", 560, 178) + chosen(560, 226, 420, 123, GOLD2) + text("TRAINING", 600, 306, 40, INK) + L("Starts something", 1080, 178) + big_call(1080, 226, 400, 123, "FIGHT", 66) + L("Not possible", 1600, 178) + glass(1600, 226, 260, 123, GRAPH, k=0) + text("STAGE", 1630, 304, 36, _c["graph_word"])
    b += L("How a plate arrives: frame 0, 2, 4, 6, 8 and the pulse at 9", 60, 408)
    for i, f in enumerate((0, 2, 4, 6, 8, 9)):
        k = max(0.0, 1 - f / 8) ** 1.6; x = 60 + i * 306; q = clip(poly(plate(x + k * 300, 440, 250, 96), GLASS) + text("MOVES", x + 26 + k * 300, 440 + 65, 34, PEARL), [(x, 440), (x + 250, 440), (x + 250, 536), (x, 536)]); b += rect(x, 440, 250, 96, "#0C1233") + q + (light(x, 442, x + 250, 13, 2) + glint(x, 442, 46, 42, RIM) + glint(x, 442, 28, 26, LIGHT) if f == 9 else light(x, 442, x + 250, 4.5, 1.4))
    b += L("A new core flies in: frame 0, 8, 14, 20", 60, 640)
    for i, (r, a, on_) in enumerate(((82, 197, 0), (56, 200, 0), (24, 205, 0), (0, 0, 1))):
        x, y = 170 + i * 220, 762; arc_ = [(x + math.cos(math.radians(j)) * 82, y - math.sin(math.radians(j)) * 82) for j in range(128, 233, 5)]; b += f'<polyline points="{pts(arc_)}" fill="none" stroke="{PEARL2}" stroke-width="3.5"/>' + small_core(x + math.cos(math.radians(163)) * 82, y - math.sin(math.radians(163)) * 82, 16.5, "humph")
        if on_: b += glint(x, y, 110, 84, FIGHTER["humph"][2]) + core(x, y, 48, 0, "humph")
        else: b += poly([(x + u * 48, y + v * 48) for u, v in CUT["humph"]], "#0C1233", TRACE, 4) + (poly([(x - 82, y + 24), (x + math.cos(math.radians(a)) * r - 6, y - math.sin(math.radians(a)) * r - 8), (x + math.cos(math.radians(a)) * r + 6, y - math.sin(math.radians(a)) * r + 8)], FIGHTER["humph"][0], o=.6) if i else "") + small_core(x + math.cos(math.radians(a)) * r, y - math.sin(math.radians(a)) * r, 16.5 + i * 7, "humph")
    b += L("The words of a match: cut along the light", 980, 640); c = "LAST CORE"; w = width(c, 96); x = 980 + (880 - w) / 2; y = 800; m1, m2 = uid(), uid(); ym = y - 96 * MID; lens = lambda x0, x1, t, col: poly([(x0, ym), ((x0 + x1) / 2, ym - t), (x1, ym), ((x0 + x1) / 2, ym + t)], col)
    b += lens(980, 1860, 9, GOLD2) + f'<clipPath id="{m1}"><rect x="0" y="0" width="1920" height="{ym - 9}"/></clipPath><clipPath id="{m2}"><rect x="0" y="{ym + 9}" width="1920" height="400"/></clipPath><g clip-path="url(#{m1})"><path d="{path(c, x, y, 96, "body")}" fill="{PEARL}"/></g><g clip-path="url(#{m2})"><path d="{path(c, x, y, 96, "body")}" fill="{PEARL2}"/></g>' + lens(1010, 1830, 5, "#FFFFFF"); cc, cw = chip(1420, 858, "P2", PLAYER[1], 46, 34, .5); b += cc
    b += L("Colours", 60, 922); C = [("page", SPACE), ("page 2", SPACE2), ("glass", GLASS), ("quiet", LINE), ("orbit", TRACE), ("pearl", PEARL), ("pearl 2", PEARL2), ("light rim", RIM), ("gold", GOLD), ("gold 2", GOLD2), ("ember", EMBER), ("ember 2", EMBER2), ("wine", WINE), ("ink", INK)]
    for i, (n, c) in enumerate(C): xx = 60 + i * 130; b += poly(plate(xx, 944, 116, 56), c, LINE, 2) + body(n, xx, 1030, 25, PEARL) + body(c, xx, 1060, 23, PEARL2, weight=500)
    save("ui_parts.png", b)
def pic_letters():
    b = text("LETTERS", 60, 104, 60, PEARL) + light(60, 134, 1860, 7, 1.5)
    for i, s in enumerate(("ABCDEFGHIJKLM", "NOPQRSTUVWXYZ", "0123456789", "&%#+-\u2013\u2014/().,:;!?'\u2019\"\u2026\u00d7")): b += text(s, 60, 256 + i * 122, 84, PEARL, big=True)
    b += body("Large words: the middle bar is a line of light and lies free", 60, 690, 30, PEARL2) + text("REMATCH", 60, 790, 76, PEARL, big=True) + text("HIGH FIVE", 760, 790, 80, GOLD2, big=True) + body("Under 40 units: bars joined", 60, 860, 30, PEARL2) + text("TRAINING CONTROLS OPTIONS CREDITS FIGHTER SELECT", 60, 910, 31, PEARL) + body("Longer text stays Inter, at least 32 units.", 60, 980, 32, PEARL); save("ui_letters.png", b)
def pic_test():
    """The same page that game/src/tools/ui_look_test.gd draws with the real renderer."""
    b = rect(0, 0, 1920, 1080, SPACE) + burst_star(1560, 580, 190) + logo("HYPERGIANT", 960, 250, 116, PEARL, PEARL2, "#FFFFFF", GOLD2, align=.5, tall=.8, reach=(1.6, 1.3)) + glass(60, 380, 420, 123) + text("TRAINING", 100, 460, 40, PEARL) + chosen(60, 560, 420, 123, GOLD2) + text("TRAINING", 100, 640, 40, INK) + big_call(620, 380, 500, 141, "FIGHT", 82) + touch_button("attack", 700, 650, 128, TOUCH["attack"][3]) + touch_button("jump", 1000, 650, 105, TOUCH["jump"][3])
    for i, (p, w) in enumerate(((0, "skip"), (60, "high_five"), (120, "humph"), (180, "qualm"))): x = 110 + i * 450; b += core(x, 956, 60, p, w) + number(p, x + 125, 988, 66)
    save("ui_test_browser.png", b)
def pic_compare():
    """The browser's page and the game's page, how far apart they are, and where. Run "test" and the Godot test first."""
    import numpy as np
    a, b = [Image.open(f"{OUT}/{n}.png").convert("RGB") for n in ("ui_test_browser", "ui_look_godot")]; d = np.abs(np.asarray(a, int) - np.asarray(b, int)).max(2)
    for n, q in (("whole page", (0, 0, 1920, 1080)), ("burst", (1240, 340, 1880, 800)), ("logo", (0, 90, 1920, 330)), ("plates", (0, 340, 1200, 690)), ("touch", (560, 520, 1120, 790)), *((f"core {p}", (i * 450, 830, i * 450 + 440, 1080)) for i, p in enumerate((0, 60, 120, 180)))):
        r = d[q[1]:q[3], q[0]:q[2]]; print(f"{n:11s} mean difference {r.mean():5.2f} of 255, pixels that differ by more than 48: {(r > 48).mean() * 100:5.2f}%")
    c = Image.new("RGB", (1920, 1160), SPACE)
    for i, q in enumerate((a, b)): c.paste(q.resize((960, 540), Image.LANCZOS), (i * 960, 0)); c.paste(q.crop((0, 820, 1800, 1080)).resize((1920, 277), Image.LANCZOS), (0, 560 + i * 300))
    c.save(OUT + "/ui_look_compare.png"); Image.fromarray(np.clip(d * 3, 0, 255).astype("uint8")).save(os.path.join(tempfile.gettempdir(), "ui_look_diff.png")); print(OUT + "/ui_look_compare.png")
if __name__ == "__main__":
    PICS = {k[4:]: v for k, v in list(globals().items()) if k.startswith("pic_")}
    if len(sys.argv) < 2: print("pictures:", " ".join(PICS))
    for a in sys.argv[1:]: PICS[a]()

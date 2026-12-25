"""All sound effects. Every sound is a function(rng, take) that returns a mono signal; TABLE says how many takes and how loud.
python3 sfx.py            render everything
python3 sfx.py hit_ ui_   render names that start with these"""
import os, sys, zlib
import numpy as np
from dsp import *
from instruments import horn_note, cymbal_hit, timpani_note

DEST = os.path.join(ROOT, "game", "assets", "audio", "sfx")
# Notes that fit D major and E major, the two keys of the battle music. Everything with a pitch uses these.
E4, FS4, A4, B4, E5, FS5, A5, B5, E6, FS6, A6, B6 = 329.63, 369.99, 440., 493.88, 659.26, 739.99, 880., 987.77, 1318.5, 1480., 1760., 1975.5
BAR = (1, 2.756, 5.404, 8.933)                         # free metal bar
PLATE = (1, 1.42, 2.09, 2.61, 3.38, 4.17, 5.43, 6.79)  # thin enamelled sheet, irregular
ROOM = make_ir(11, .45, .38, .14, .004)[:, 0]
HALL = make_ir(12, 1.5, 1.25, .5, .016)[:, 0]

def n(d): return int(round(d * SR))
def lay(d, *parts):
    """mix (signal, level dB, start seconds) into a buffer of d seconds"""
    y = np.zeros(n(d))
    for x, g, at in parts: add(y, norm(x) if np.abs(x).max() > 0 else x, at * SR, db(g))
    return y
def room(x, wet_db, ir=ROOM):
    w = signal.oaconvolve(x, ir); y = np.concatenate([x, np.zeros(len(ir) - 1)]); return y + w * db(wet_db)
def vary(r, st_=1.0): return 2 ** (r.uniform(-st_, st_) / 12)
def click(r, dec=.004, hp=1800, pk=3500, g=6, d=.08):
    return filt(noise(r, d) * env(d, .0002, dec), ("hp", hp), ("pk", pk, 1, g), ("lp", 15000))
def thump(r, f0, f1, tau, dec, drive, d=None, a=.0006, sag=0.0):
    """falling sine pushed into saturation: the overtones are what a small speaker can play"""
    d = d or dec * 5; t = t_(d); return sat(sweep((f1 + (f0 - f1) * np.exp(-t / tau)) * (1 - sag * np.minimum(t / (dec * 3), 1)), .6) * env(d, a, dec), drive)
def crunch(r, lo, hi, tau, dec, q=.9, slope=-3, d=None, hp=220):
    d = d or dec * 5; t = t_(d); return filt(svf(noise(r, d, slope) * env(d, .0004, dec), lo + (hi - lo) * np.exp(-t / tau), q), ("hp", hp))
def grains(r, d, count, f_lo, f_hi, dec, skew=1.6):
    """broken bits: many tiny resonant ticks, dense at the start"""
    y = np.zeros(n(d))
    for _ in range(count):
        g = d * .8 * r.uniform(0, 1) ** skew; f = np.exp(r.uniform(np.log(f_lo), np.log(f_hi))); dd = dec * r.uniform(.5, 1.5)
        x = np.sin(2 * np.pi * f * t_(dd * 5) + r.uniform(0, 6)) * np.exp(-t_(dd * 5) / dd); add(y, x, g * SR, r.uniform(.2, 1) * (1 - .7 * g / d))
    return y

# ------------------------------------------------------------------------------------------------ impacts
SWEET = (FS6, B5, A5, E5)
def impact(r, level, kind):
    p = (.06, .40, .76, 1.0)[level]; L = lambda a, b: lerp(a, b, p); v = vary(r, 1.0); D = L(.20, .62); t = t_(D)
    crack = click(r, L(.003, .0075), 1800, 3400 * v, 6, D)
    f1 = L(138, 60) * v; body = thump(r, L(350, 310) * v, f1, L(.010, .021), L(.025, .064), L(8, 18), D, sag=.34)
    meat = sat(svf(noise(r, D, -2) * env(D, .0005, L(.016, .042)), 380 * v + 500 * np.exp(-t / .015), .75, "bp") * 4, 8)      # skin and padding: low and rough, no pitch
    crn = crunch(r, L(1800, 1100), L(6800, 9600), L(.010, .028), L(.016, .060), .9, -3, D)
    knock = modes(r, D, (185 * v, 331 * v, 512 * v), (L(.022, .05), L(.016, .035), .012), (1, .7, .35))
    sweet = fm(D, SWEET[level], 1.414, L(1.5, 4), .03) * env(D, .001, L(.020, .085))
    sub = sweep(42 + 40 * np.exp(-t / .03)) * env(D, .003, .10)
    g = {"crack": L(-5, -2), "body": -7, "crunch": L(-6, 0), "knock": L(-11, -9), "sweet": L(-20, -14), "sub": lerp(-60, -15, max(0, (p - .45) / .55))}
    extra = []
    if kind == "blunt": g.update(meat=L(-3, -1), crack=L(-3, 0), body=L(-7.5, -7), crunch=L(-5, 1), knock=L(-9, -8)); extra = [(modes(r, .12, (1160 * v, 1840 * v, 2730 * v), (L(.007, .014), L(.005, .010), .005), (1, .7, .5)), L(-9, -6), 0)]
    if kind == "slash":
        up = svf(noise(r, D) * env(D, .0008, L(.030, .085)), 3600 * v + 5200 * (1 - np.exp(-t / L(.03, .06))), 1.7, "bp")
        steel = modes(r, D, [L(1240, 890) * v * k for k in BAR], [L(.05, .17), L(.04, .12), .05, .03], (1, .8, .6, .4), .004)
        zip_ = svf(noise(r, D) * env(D, .0003, .012), 9000 - 6000 * np.minimum(t / .02, 1), 3, "bp")
        g.update(body=L(-13, -10), crunch=-14, knock=-24, sweet=-60); extra = [(up, L(-2, 0), 0), (steel, L(-15, -11), 0), (zip_, -4, 0)]
    elif kind == "steam":
        press = svf(noise(r, D, 0) * env(D, .0006, L(.055, .13)), 2300 * v + 3800 * np.exp(-t / .03), 1.1, "bp") * (1 + .35 * drift(r, len(t), 60))
        pipe = svf(noise(r, D) * env(D, .003, L(.05, .12)), (FS6 if level < 2 else E6) * (1 + .05 * np.exp(-t / .02)), 14, "bp")
        g.update(body=L(-9, -8), crunch=L(-12, -7), knock=-20, sweet=-60); extra = [(press, L(-3, 0), 0), (pipe, -13, .004), (grains(r, D, int(L(8, 26)), 900, 3800, .003), -14, .01)]
    elif kind == "beam":
        ch = L(1900, 980) * v; f = ch * np.exp(-t / L(.035, .075)) + L(180, 88)
        zap = np.sin(2 * np.pi * np.cumsum(f) / SR + 5.5 * np.exp(-t / L(.03, .07)) * np.sin(2 * np.pi * np.cumsum(f * 1.5) / SR)) * env(D, .0005, L(.035, .10))
        ring = saw(L(220, 110) * v, len(t)) * np.sin(2 * np.pi * E6 * t) * env(D, .001, L(.03, .08))
        fizz = svf(noise(r, D) * env(D, .001, L(.03, .09)), 5200, 1.2, "bp") * (.6 + .4 * np.sign(np.sin(2 * np.pi * 92 * t)))
        g.update(body=L(-9, -7), crunch=L(-12, -6), knock=-60, sweet=-60); extra = [(filt(zap, ("lp", 9000)), L(-3, -2), 0), (filt(ring, ("hp", 600), ("lp", 9000)), -13, 0), (fizz, L(-10, -8), 0)]
    elif kind == "electric":
        rate = 100 + 45 * np.interp(t, np.linspace(0, D, 12), r.uniform(-1, 1, 12)); gate = (np.sin(2 * np.pi * np.cumsum(rate) / SR) > r.uniform(-.2, .3)).astype(float)
        holes = np.interp(t, np.linspace(0, D, int(D * 90)), (r.uniform(0, 1, int(D * 90)) > .28).astype(float)); holes[:n(.012)] = 1
        arc = svf(noise(r, D) * env(D, .0003, L(.045, .11)), 3000 * v + 3500 * r.uniform(.6, 1.2), .8, "bp") * gate * holes
        steps = r.choice([1, 1.33, .75, 1.5, .89, 2], int(D / .013) + 2); f = L(420, 210) * v * steps[(t / .013).astype(int)]
        buzz = filt((saw(f, len(t)) + saw(f * 1.011, len(t), .3)) * np.sin(2 * np.pi * 1130 * t) * env(D, .0005, L(.035, .085)) * holes, ("hp", 500), ("lp", 10000))
        g.update(body=L(-10, -8), crunch=L(-12, -7), knock=-60, sweet=-60); extra = [(arc, 0, 0), (buzz, L(-7, -6), 0), (grains(r, D, int(L(10, 34)), 3500, 9000, .0012), -9, 0)]
    elif kind == "bite":
        gap = L(.010, .019); teeth = lambda q: modes(r, .12, [f * v * q for f in (640, 1130, 1720, 2480, 3300)], (.013, .010, .008, .006, .004), (1, .9, .7, .5, .3)) + .5 * norm(click(r, .0025, 1500, 2600, 5, .12))
        chew = grains(r, L(.085, .24), int(L(14, 60)), 700, 5200, L(.003, .005), 1.7)
        g.update(body=L(-9, -7), crunch=L(-13, -6), knock=L(-8, -6), sweet=-60, crack=L(-7, -4)); extra = [(teeth(1), L(-3, -1), 0), (teeth(.84), L(-3, -1), gap), (chew, L(-10, -6), gap)]
    dry = lay(D, (crack, g["crack"], 0), (body, g["body"], 0), (crn, g["crunch"], 0), (knock, g["knock"], 0), (meat, g.get("meat", -10), 0), (sweet, g["sweet"], 0), (sub, g["sub"], 0), *extra)
    if level == 3:   # KO power: a second, darker wall 38 ms behind and a longer tail
        D2 = .9; o = lay(D2, (np.concatenate([dry, np.zeros(n(D2) - len(dry))]), 0, 0), (crunch(r, 600, 4200, .05, .095, .8, -4, .5, 120), -11, .034), (thump(r, 170, 50, .05, .105, 11, .55), -12, .028)); dry = o
    dry = sat(filt(norm(dry), ("ls", 160, .7, L(0, -4)), ("pk", 900, .7, L(0, 3)), ("pk", 2600, .9, 2.5)), L(3, 9))
    return room(dry, L(-30, -24) if level < 3 else -22, ROOM if level < 3 else HALL[:n(.9)] * np.linspace(1, 0, n(.9)))

# ------------------------------------------------------------------------------------------------ contact without damage
def block(r, k):
    v = vary(r, .8); D = .26
    y = lay(D, (thump(r, 260 * v, 104 * v, .012, .042, 9, D), -1, 0), (filt(click(r, .006, 500, 1200, 5, D), ("lp", 2600)), -6, 0),
            (modes(r, D, [392 * v * q for q in PLATE[:6]], (.05, .04, .03, .025, .02, .015), (1, .8, .7, .5, .4, .3)), -9, 0))
    return room(filt(y, ("lp", 3400)), -26)
def parry(r, k):
    D = 1.0; t = t_(D); bell = np.zeros(len(t))
    for f, a in ((A5, 1.0), (E6, .85), (A6, .5)):
        bell += a * (fm(D, f, 1.0, 1.4, .10) + .6 * fm(D, f * 1.0025, 2.0, .9, .05)) * env(D, .0006, .23)
    plate = modes(r, D, [A5 * q for q in (2.756, 5.404, 7.13, 8.933)], (.16, .10, .07, .05), (1, .8, .5, .4), .003)
    blat = horn_note(r, 69, .16, 1.15, "trumpet")          # a tiny brass bark, so it reads as brass and not as glass
    y = lay(D, (click(r, .005, 2200, 4600, 7, .1), -1, 0), (bell, -2, 0), (plate, -9, 0), (blat, -7, 0), (modes(r, .1, (610, 1170), (.012, .008), (1, .7)), -6, 0))
    return room(sat(y, 5), -19, HALL)
def clash(r, k):
    v = vary(r, .7); D = .7; f = 523 * v
    clang = modes(r, D, [f * q for q in PLATE] + [f * 1.51 * q for q in BAR], [.20 / (1 + .35 * i) for i in range(8)] + [.16, .1, .06, .04], [1 / (1 + .15 * i) for i in range(8)] + [.9, .7, .5, .3], .006)
    y = lay(D, (click(r, .008, 1500, 3000, 6, .15), 0, 0), (click(r, .006, 2500, 5200, 6, .15), -4, .011), (clang, -3, 0), (thump(r, 300, 90, .014, .06, 12, .35), -5, 0), (crunch(r, 1500, 8000, .02, .04), -5, 0))
    return room(sat(y, 8), -21, HALL[:n(.8)])

# ------------------------------------------------------------------------------------------------ air
def whoosh(r, p, peak=.14, rise=2.0, tone=0.0):
    """peak is early: the file starts on the first active frame of the swing"""
    D = lerp(.13, .34, p); t = t_(D) / D; v = vary(r, 2.0); e = np.where(t < peak, np.abs(np.sin(np.pi / 2 * t / peak)) ** 1.2, ((1 - t) / (1 - peak)) ** rise)
    c = lerp(1750, 560, p) * v; fc = c * (.55 + lerp(1.3, 2.2, p) * e)
    y = (norm(svf(noise(r, D), fc, lerp(1.5, 2.0, p), "bp")) + .40 * norm(svf(noise(r, D), fc * 2.8, 1.1, "bp")) + .35 * norm(svf(noise(r, D), fc * .5, 1.3, "bp"))) * e
    th = thump(r, lerp(240, 170, p) * v, lerp(130, 78, p) * v, .02, lerp(.018, .045, p), 5, a=.004)
    y = lay(D, (y, 0, 0), (click(r, .003, 2500, 4200, 4, .05), -15, 0), (th, lerp(-15, -9, p), 0))
    return y
def launch(r, level):
    p = (.25, .6, 1.0)[level]; D = lerp(.38, .95, p); t = t_(D); v = vary(r, .6)
    f = (lerp(620, 1250, p) * np.exp(-t / (D * .42)) + 120) * v
    tone = svf(sum(saw(f * m, len(t), r.uniform()) for m in (.992, 1, 1.009)) / 3, f * 2.6 + 200, 1.0) * env(D, .008, D * .30)
    air = svf(noise(r, D), 800 + lerp(3600, 6000, p) * np.exp(-t / (D * .35)), 1.1, "bp") * env(D, .010, D * .33) * (1 + .3 * drift(r, len(t), 28))
    flap = filt(noise(r, D, -4), ("lp", 700)) * (np.sin(2 * np.pi * np.cumsum(30 - 12 * t / D) / SR) ** 2) * env(D, .01, D * .4)
    y = lay(D, (air, 0, 0), (tone, lerp(-13, -8, p), 0), (flap, -7, 0), (thump(r, 220, 70, .03, lerp(.03, .07, p), 8, .3), lerp(-12, -5, p), 0), (click(r, .005, 1500, 2800, 4, .06), -9, 0))
    return room(y, -20, HALL[:n(.7)])
def jump(r, k):
    D = .16; t = t_(D); v = vary(r, 1.2); f = (170 + 230 * (1 - np.exp(-t / .045))) * v
    return lay(D, (sweep(f) * env(D, .002, .032), -3, 0), (svf(noise(r, D) * env(D, .001, .028), 900 + 2300 * t / D, 1.1, "bp"), 0, 0), (thump(r, 200, 95, .012, .02, 8, .1), -3, 0), (click(r, .003, 1400, 2600, 4, .04), -7, 0))
def double_jump(r, k):
    D = .30; t = t_(D); v = vary(r, .5); f = E5 * v * (1 + .5 * np.minimum(t / .06, 1))   # puff that leaps a fifth, E to B
    pipe = (np.sin(2 * np.pi * np.cumsum(f) / SR) + .35 * np.sin(4 * np.pi * np.cumsum(f) / SR)) * env(D, .006, .055)
    chiff = svf(noise(r, D) * env(D, .002, .06), f * 1.5, 3.0, "bp"); puff = svf(noise(r, D) * env(D, .001, .05), 700 + 3500 * np.exp(-t / .05), .9, "bp")
    return room(lay(D, (puff, 0, 0), (chiff, -4, 0), (pipe, -8, 0), (thump(r, 240, 110, .012, .025, 8, .14), -4, 0)), -24)
def dash(r, k):
    y = whoosh(r, .35, .10, 1.7); return lay(.30, (y, 0, 0), (crunch(r, 700, 3200, .03, .032, 1.0, -2), -3, 0), (thump(r, 190, 82, .014, .03, 9, .15), -4, 0), (filt(noise(r, .15, -3) * env(.15, .002, .045), ("bp", 480, 1.2)), -7, 0))
def skid(r, k):
    D = .34; t = t_(D); v = vary(r, 1); rate = (95 - 60 * t / D) * v; grit = np.abs(np.sin(np.pi * np.cumsum(rate) / SR)) ** 3
    y = svf(noise(r, D), (2600 - 1500 * t / D) * v, 1.6, "bp") * (.25 + grit) * env(D, .003, .13); sq = svf(noise(r, D), 1480 * v * (1 - .12 * t / D), 18, "bp") * grit * env(D, .01, .09)
    return room(lay(D, (y, 0, 0), (sq, -12, .01), (thump(r, 170, 90, .012, .02, 7, .1), -6, 0)), -26)
def fast_fall(r, k):
    D = .22; t = t_(D); v = vary(r, 1); f = (2100 * np.exp(-t / .10) + 380) * v
    return lay(D, (svf(noise(r, D), f, 3.5, "bp") * env(D, .004, .07), 0, 0), (sweep(f * .5) * env(D, .003, .05), -15, 0), (click(r, .003, 2500, 4000, 4, .04), -8, 0))
def dodge(r, k):
    a, b = whoosh(r, .10, .12), whoosh(r, .22, .2); return lay(.34, (a, -2, 0), (b, 0, .055), (filt(noise(r, .2) * env(.2, .004, .05), ("bp", 6200, 1.0)), -10, .01))

# ------------------------------------------------------------------------------------------------ feet and floor
def step_boot(r, k):
    """Skip's big boot: hollow enamel clonk, brass buckle"""
    v = vary(r, 1.2); D = .16
    return lay(D, (thump(r, 190 * v, 92 * v, .010, .024, 8, D), 0, 0), (modes(r, D, [430 * v * q for q in PLATE[:5]], (.022, .018, .014, .010, .008), (1, .7, .6, .4, .3)), -7, 0),
               (click(r, .002, 1200, 2400, 4, .04), -7, 0), (modes(r, .08, (4100 * v, 5630 * v), (.010, .007), (1, .7)), -22, r.uniform(.012, .022)))
def step_foot(r, k):
    v = vary(r, 1.5); D = .09
    return lay(D, (thump(r, 230 * v, 130 * v, .008, .014, 5, D), 0, 0), (crunch(r, 900, 3800, .008, .012, .8), -4, 0))
def land(r, k):
    v = vary(r, 1); D = .22
    return room(lay(D, (thump(r, 180 * v, 82 * v, .012, .034, 9, D), 0, 0), (crunch(r, 900, 4600, .012, .022), -5, 0), (modes(r, D, [390 * v * q for q in PLATE[:5]], (.03, .024, .018, .012, .01), (1, .7, .6, .4, .3)), -10, 0), (step_foot(r, k), -8, .018)), -27)
def land_heavy(r, k):
    v = vary(r, .8); D = .42
    return room(lay(D, (thump(r, 210 * v, 60 * v, .018, .070, 14, D), 0, 0), (crunch(r, 700, 6000, .02, .05), -3, 0), (click(r, .006, 1300, 2600, 5, .08), -5, 0), (modes(r, D, [300 * v * q for q in PLATE], [.06 / (1 + .3 * i) for i in range(8)], [1 / (1 + .2 * i) for i in range(8)]), -10, 0), (grains(r, .35, 18, 900, 4200, .004), -17, .03)), -23)
def knockdown(r, k):
    a = land_heavy(r, k); b = land(r, k); return lay(.60, (a, 0, 0), (b, -8, .145), (step_foot(r, k), -15, .24))
def tech(r, k):
    v = vary(r, .5); D = .30
    return room(lay(D, (click(r, .006, 900, 1900, 6, .1), 0, 0), (thump(r, 260, 120, .010, .025, 8, .16), -5, 0), (modes(r, D, (E6 * v, E6 * 2.756 * v), (.055, .03), (1, .5), .004), -9, .004), (whoosh(r, .1, .2), -9, .02)), -25)

# ------------------------------------------------------------------------------------------------ shield, ledge, grabs
def shield_on(r, k):
    D = .26; t = t_(D); f = 1 + .5 * np.minimum(t / .05, 1) ; y = (np.sin(2 * np.pi * np.cumsum(E5 * f) / SR) + .4 * np.sin(2 * np.pi * np.cumsum(E5 * 2 * f) / SR)) * env(D, .003, .07)
    return room(lay(D, (y, -8, 0), (svf(noise(r, D) * env(D, .002, .05), 900 + 4200 * t / D, 1.8, "bp"), -1, 0), (thump(r, 210, 140, .01, .02, 8, .1), -3, 0), (modes(r, .1, (1240, 2110, 3300), (.012, .01, .006), (1, .7, .4)), -7, 0)), -24)
def shield_off(r, k):
    D = .18; t = t_(D); f = B5 * (1 - .33 * np.minimum(t / .06, 1)); return lay(D, (sweep(f) * env(D, .002, .035), -10, 0), (svf(noise(r, D) * env(D, .001, .035), 3800 * np.exp(-t / .06) + 500, 1.4, "bp"), 0, 0), (modes(r, .1, (980, 1660), (.012, .008), (1, .6)), -5, 0))
def shield_break(r, k):
    D = 1.25; sh = np.zeros(n(D))
    for i in range(46):
        at = .9 * r.uniform(0, 1) ** 2.1; f = np.exp(r.uniform(np.log(1500), np.log(7800))); add(sh, modes(r, .30, (f, f * 1.53, f * 2.31), (.05, .035, .02), (1, .6, .4)), at * SR, (1 - at) ** 1.5 * r.uniform(.3, 1))
    spring = sweep(420 + 260 * np.sin(2 * np.pi * (19 - 9 * t_(.7)) * t_(.7)) * np.exp(-t_(.7) / .25)) * env(.7, .002, .2)
    y = lay(D, (click(r, .009, 1300, 3000, 7, .2), 0, 0), (thump(r, 420, 74, .03, .12, 14, .7), -2, 0), (crunch(r, 900, 9500, .06, .09), -2, 0), (sh, -4, 0), (spring, -15, .05), (sweep(900 * np.exp(-t_(.8) / .3) + 130) * env(.8, .004, .22), -11, .02))
    return room(sat(y, 7), -18, HALL)
def ledge_grab(r, k):
    v = vary(r, 1); return room(lay(.24, (crunch(r, 1100, 3800, .01, .016), 0, 0), (thump(r, 240 * v, 125 * v, .01, .022, 7, .12), -1, 0), (modes(r, .2, (760 * v, 1490 * v, 2630 * v), (.035, .025, .015), (1, .6, .5)), -8, .003), (crunch(r, 800, 2400, .02, .03), -10, .05)), -26)
def grab(r, k):
    v = vary(r, 1); D = .22; cloth = svf(noise(r, D), 1900 * v, .9, "bp") * env(D, .002, .05) * (1 + .6 * drift(r, n(D), 70))
    return lay(D, (click(r, .005, 700, 1500, 5, .1), 0, 0), (thump(r, 230 * v, 105 * v, .012, .03, 9, .16), -1, 0), (cloth, -4, .008), (step_foot(r, k), -8, .035))
def throw(r, k):
    w = whoosh(r, .8, .16, 1.6); return room(lay(.42, (w, 0, 0), (thump(r, 190, 74, .03, .06, 11, .3), -4, 0), (click(r, .005, 1200, 2300, 4, .06), -7, 0), (svf(noise(r, .3), 1500, 1, "bp") * env(.3, .01, .06) * (1 + .6 * drift(r, n(.3), 45)), -7, .02)), -25)

# ------------------------------------------------------------------------------------------------ big moments
def charge_loop(r, k):
    """pressure and a ratchet that turns the bolt tight. 0.8 s, exactly periodic; the player raises its pitch with the charge"""
    D = .8; N = n(D); t = np.arange(N) / SR; X = np.fft.rfft(r.standard_normal(N)); f = np.fft.rfftfreq(N, 1 / SR)
    band = lambda c, w: norm(np.fft.irfft(X * np.exp(-.5 * (np.log2(np.maximum(f, 1) / c) / w) ** 2), N))
    c = lambda h: round(h * D) / D   # whole cycles per loop
    hum = sum(a * np.sin(2 * np.pi * c(82.4 * m) * t + p) for m, a, p in ((1, .8, 0), (2, 1, .5), (3, .8, 1.1), (4, .5, 2), (6, .35, .2), (8, .2, 1.7)))
    trem = .7 + .3 * np.sin(2 * np.pi * c(15) * t); rat = np.zeros(N); tick = modes(r, .035, (1850, 2950, 4700), (.005, .004, .003), (1, .8, .5)) + .6 * norm(click(r, .0015, 2000, 3500, 4, .035))
    for i in range(12): rat = rat + np.roll(np.concatenate([tick, np.zeros(N - len(tick))]), int(i * N / 12)) * (1 if i % 3 == 0 else .55)
    return sat(norm(hum) * trem * db(-3) + band(1700, .5) * (.4 + .6 * trem) * db(-7) + norm(rat) * db(-6) + band(420, .4) * db(-9), 4)
def go_big(r, k):
    D = 1.0; t = t_(D); up = 1 - np.exp(-t / .09); f = 73.4 * 2 ** (1.0 * up + .583 * np.minimum(t / .30, 1))     # D2 swells to A3, by way of D3
    p = np.clip(t / .02, 0, 1) * (.55 + .75 * np.clip(t / .28, 0, 1)) * np.where(t > .34, np.exp(-(t - .34) / .13), 1)
    g = np.array([1 / (1 + (k_ / 9) ** 2) for k_ in range(1, 60)]); bra = blown(f * (1 + .004 * drift(r, len(t), 9)), p, g, r.uniform(-.4, .4, 59) + 1.2, .10) + .8 * blown(f * 1.502, p * .9, g, r.uniform(-.4, .4, 59) + 1.2, .11)
    rub = svf(noise(r, D), 300 + 2600 * up * np.minimum(t / .3, 1), 3.0, "bp") * np.clip(t / .01, 0, 1) * np.where(t > .3, np.exp(-(t - .3) / .08), 1) * (1 + .5 * np.sin(2 * np.pi * np.cumsum(34 + 60 * t) / SR))
    y = lay(D, (thump(r, 120, 230, .05, .06, 10, .3), -4, 0), (click(r, .005, 1200, 2600, 5, .08), -6, 0), (norm(bra), -1, 0), (rub, -7, 0), (thump(r, 330, 66, .018, .09, 14, .45), -2, .30), (modes(r, .5, (A5, A5 * 2.756, E6), (.15, .08, .1), (1, .5, .6), .003), -13, .30))
    return room(sat(y, 6), -20, HALL)
def ko_boom(r, k):
    D = 1.7; t = t_(D); hit = impact(r, 3, "blunt")
    bl = svf(noise(r, D, -4) * env(D, .002, .34), 230 + 7200 * np.exp(-t / .10), .8); bl = sat(norm(filt(bl, ("hp", 70), ("pk", 700, .7, 5))), 10)
    ch = sum(fm(D, 440 * m * (1 + .0018 * j), 2.0, 2.6, .12) * env(D, .004, .42) / (1 + i * .35) for i, m in enumerate((1, 1.5, 2, 2.245, 3)) for j in (-1, 1))   # A E A B E: open and glad in both keys
    y = lay(D + .3, (hit, 0, 0), (bl, -5, .026), (ch, -13, .030), (thump(r, 120, 38, .09, .26, 12, 1.2), -7, .020))
    return room(sat(norm(y), 5), -19, HALL)
def ko_ping(r, k):
    """one brass bolt. Clear pitch A6, two close partials that beat, and a flutter as it spins away"""
    D = 1.5; t = t_(D); f = A6 * (1 + .0004 * k); y = modes(r, D, (f, f * 2.0, f * 2.756, f * 5.404), (.42, .16, .13, .05), (1, .22, .34, .22), .0022)
    spin = 1 + .22 * np.minimum(t / .1, 1) * np.sin(2 * np.pi * np.cumsum(17 + 7 * t) / SR)
    return room(lay(D, (y * spin * np.minimum(t / .0006, 1), 0, 0), (click(r, .0025, 3500, 6500, 6, .05), -4, 0), (modes(r, .06, (980, 2210), (.008, .006), (1, .6)), -10, 0)), -17, HALL)
def final_hit(r, k):
    D = 2.0; t = t_(D); g = modes(r, D, [82.4 * q for q in (1, 1.52, 2.0, 2.74, 3.76, 5.1)], (.7, .55, .45, .3, .2, .12), (1, .9, .8, .6, .5, .3), .004)
    return room(sat(lay(D, (impact(r, 3, "blunt"), 2, 0), (g, -8, 0), (thump(r, 190, 38, .10, .30, 14, 1.4), -7, .01), (crunch(r, 300, 6400, .16, .26, .8, -4, 1.3, 140), -5, .02)), 6), -16, HALL)
def respawn(r, k):
    D = 1.0; y = np.zeros(n(D))
    for i, f in enumerate((E5, FS5, A5, E6)): add(y, (fm(.6, f, 2.0, 1.3, .06) + .5 * fm(.6, f * 1.003, 1, .6, .1)) * env(.6, .002, .15), i * .062 * SR, .8 + .1 * i)
    return room(lay(D, (y, -3, 0), (svf(noise(r, .5) * env(.5, .05, .12), 1200 + 5200 * t_(.5), 1.4, "bp"), -8, 0), (thump(r, 160, 260, .04, .05, 7, .25), -6, 0)), -17, HALL)
def brass_call(r, notes, d_total, wet=-17, parts=("trumpet", "trumpet", "trombone"), shift=(0, 0, -12)):
    y = np.zeros(n(d_total))
    for at, m, d, v in notes:
        for ins, s in zip(parts, shift): add(y, horn_note(r, m + s, d, v * r.uniform(.95, 1.05), ins), (at + r.uniform(0, .006)) * SR, .5)
    return y
def meter_full(r, k):
    """the theme's call (5 1 2) in A: E A B"""
    y = brass_call(r, ((0, 76, .09, .9), (.10, 81, .07, .85), (.18, 83, .42, 1.05)), .95)
    return room(lay(.95, (y, 0, 0), (modes(r, .6, (B5, B5 * 2.756, E6), (.16, .08, .12), (1, .4, .5), .003), -14, .18), (click(r, .004, 2500, 4500, 5, .05), -9, 0)), -17, HALL)
def ult_start(r, k):
    y = brass_call(r, ((0, 64, .17, 1.05), (.18, 69, .10, 1.0), (.29, 71, .85, 1.15), (.29, 76, .85, 1.0), (.29, 66, .85, .9)), 1.7, parts=("trumpet", "trumpet", "trombone", "trombone"), shift=(0, 12, 0, -12))
    return room(lay(1.8, (y, 0, 0), (timpani_note(r, 45, 1.2, 1.0), -4, 0), (timpani_note(r, 40, 1.4, 1.0), -2, .29), (cymbal_hit(r, "crash", 1.0, 1.4)[:, 0], -8, .29), (whoosh(r, 1, .3), -7, .0), (click(r, .008, 1200, 2600, 6, .1), -5, 0)), -16, HALL)
def ult_hit(r, k):
    D = 1.9; t = t_(D); br = brass_call(r, ((0, 57, .7, 1.2), (0, 64, .7, 1.2), (0, 71, .7, 1.1)), 1.2, parts=("trombone", "trombone", "trumpet"), shift=(0, -12, 0))
    return room(sat(lay(D, (impact(r, 3, "blunt"), 0, 0), (impact(r, 3, "beam"), -7, .012), (thump(r, 170, 34, .08, .30, 14, 1.3), -3, 0), (crunch(r, 300, 8500, .12, .30, .8, -4, 1.4, 80), -4, .015), (br, -11, .0)), 7), -16, HALL)

# ------------------------------------------------------------------------------------------------ Skip
def skip_boot_kick(r, k):
    """the boot leaves: suction pop, heel spark, heavy flutter"""
    D = .55; t = t_(D); pop = sweep(210 + 520 * np.minimum(t_(.09) / .035, 1)) * env(.09, .001, .018)
    tum = svf(noise(r, D, -2), 900 + 700 * np.sin(2 * np.pi * 9 * t), 1.6, "bp") * (.35 + .65 * np.sin(np.pi * 9 * t) ** 2) * env(D, .012, .18)
    return room(lay(D, (pop, -1, 0), (thump(r, 260, 78, .02, .055, 12, .3), -1, .004), (click(r, .006, 1500, 3000, 6, .08), -4, 0), (modes(r, .3, [360 * q for q in PLATE[:6]], (.07, .05, .04, .03, .02, .02), (1, .8, .6, .5, .4, .3)), -9, .004), (tum, -5, .03)), -23)
def skip_lace_yank(r, k):
    """whip crack on the lace, then the line sings as it reels in"""
    D = .5; t = t_(D); f = 700 + 1700 * (t / D) ** 1.4; zing = string(np.concatenate([noise(r, .004) * 4, np.zeros(n(D) - n(.004))]), 196 * (1 + .9 * t / D), .994, .75)
    reel = svf(noise(r, D), f * 1.6, 2.6, "bp") * (.5 + .5 * np.abs(np.sin(np.pi * np.cumsum(38 + 60 * t / D) / SR))) * env(D, .01, .19)
    return room(lay(D, (click(r, .0045, 2600, 5000, 7, .08), 0, 0), (svf(noise(r, .06), 7000 * np.exp(-t_(.06) / .02) + 1500, 2.5, "bp") * env(.06, .0004, .012), -2, 0), (zing, -6, 0), (reel, -4, .012), (thump(r, 200, 110, .01, .02, 7, .12), -7, 0)), -24)
def skip_rocket(r, k):
    D = .85; t = t_(D); thr = svf(noise(r, D, -2), 420 + 3000 * np.exp(-t / .09) + 900 * np.clip(t / .3, 0, 1), .9, "lp") * env(D, .003, .20, .12) * (1 + .35 * drift(r, n(D), 55))
    ris = saw((98 + 190 * np.clip(t / .32, 0, 1) ** .7) * (1 + .01 * drift(r, n(D), 20)), n(D)); ris = svf(ris, 500 + 1500 * np.clip(t / .3, 0, 1), 1.4) * env(D, .01, .15, .2)
    return room(lay(D, (click(r, .008, 1100, 2400, 6, .1), 0, 0), (thump(r, 300, 58, .022, .085, 14, .5), 0, 0), (sat(norm(thr), 8), -2, 0), (ris, -11, .01), (svf(noise(r, D), 1500 + 3800 * np.clip(t / .35, 0, 1), 2.2, "bp") * env(D, .02, .16, .15), -9, .02)), -22, HALL[:n(.8)])
def skip_skim(r, k):
    """three stone skips: wood-hollow knock plus splashy slap, each one step higher: E, F sharp, A"""
    f = (E5, FS5, A5)[k % 3]; D = .34; p = (k % 3) / 2
    return room(lay(D, (modes(r, D, (f, f * 2.41, f * 3.9), (.045, .02, .012), (1, .45, .3)), -3, 0), (thump(r, 290 + 60 * p, 96, .014, .045 + .015 * p, 10 + 3 * p, .25), -1, 0), (click(r, .005, 1300, 2800, 5, .08), -4, 0), (svf(noise(r, .25), 1500 + 4500 * t_(.25) / .25, 1.3, "bp") * env(.25, .002, .05), -6, .004)), -23)
def skip_heel_fall(r, k):
    D = .55; t = t_(D); f = 1650 * np.exp(-t / .42) + 160; return lay(D, (svf(noise(r, D), f, 4, "bp") * env(D, .015, .3), 0, 0), (sweep(f * .5) * env(D, .02, .25), -13, 0), (whoosh(r, .5, .1), -3, 0), (click(r, .004, 2000, 3500, 4, .05), -6, 0))
def skip_heel_land(r, k):
    D = .75; v = vary(r, .9); return room(sat(lay(D, (click(r, .008, 1300, 2700, 7, .12), 1, 0), (thump(r, 270 * v, 54 * v, .024, .10, 16, .6), -2, 0), (crunch(r, 700, 9200, .03, .085, .9, -2), -1, 0), (modes(r, D, [262 * v * q for q in PLATE], [.16 / (1 + .3 * i) for i in range(8)], [1 / (1 + .2 * i) for i in range(8)], .005), -9, 0), (grains(r, .6, 34, 700, 4200, .005), -13, .03)), 7), -21, HALL[:n(.8)])
def skip_whistle(r, k):
    """two fingers in the mouth: short up, long up and over"""
    D = .52; t = t_(D); f = np.interp(t, (0, .03, .10, .115, .15, .20, .40, .52), (1500, 2250, 2420, 1700, 1760, 2650, 2560, 1500)); a = np.interp(t, (0, .008, .085, .105, .12, .16, .38, .50), (0, 1, .8, 0, .7, 1, .8, 0))
    f = f * (1 + .006 * drift(r, n(D), 24) + .012 * np.sin(2 * np.pi * 7 * t)); ph = 2 * np.pi * np.cumsum(f) / SR
    return room((np.sin(ph) + .10 * np.sin(2 * ph + .4) + .03 * np.sin(3 * ph)) * a + norm(svf(noise(r, D), f, 7, "bp")) * a * .30, -15, HALL)
def skip_giant_stomp(r, k):
    D = 2.4; t = t_(D); rat = grains(r, 1.4, 120, 300, 3600, .008, 1.4)
    y = lay(D, (impact(r, 3, "blunt"), 0, 0), (thump(r, 190, 31, .07, .42, 15, 1.9), 0, 0), (crunch(r, 200, 7600, .10, .36, .8, -5, 1.8, 60), -3, .01), (crunch(r, 160, 1800, .22, .5, .8, -6, 2.0, 50), -7, .06), (rat, -11, .05), (modes(r, 1.6, [110 * q for q in PLATE], [.5 / (1 + .3 * i) for i in range(8)], [1 / (1 + .15 * i) for i in range(8)], .006), -11, 0), (thump(r, 120, 40, .04, .16, 12, .8), -8, .21))
    return room(sat(norm(y), 7), -14, HALL)
def skip_shoe_fall(r, k):
    """the giant's boot on its way down: a whistle that sinks while the wind grows. 35 frames, then the stomp cuts it off"""
    D = .72; t = t_(D); q = np.clip(t / .583, 0, 1); e = q ** 2.2 * np.where(t > .583, np.exp(-(t - .583) / .035), 1) + .10 * np.exp(-t / .05); f = 1480 * 2 ** (-1.75 * q ** 1.5)
    y = lay(D, (svf(noise(r, D), 500 + 3400 * q ** 2, .9, "bp") * e, 0, 0), (svf(noise(r, D, -4), 260 + 300 * q, .8, "bp") * e * (1 + .4 * np.sin(2 * np.pi * np.cumsum(17 + 16 * q) / SR)), -2, 0), ((np.sin(2 * np.pi * np.cumsum(f * (1 + .006 * drift(r, n(D), 18))) / SR) + .25 * np.sin(4 * np.pi * np.cumsum(f) / SR)) * (e * .7 + .3 * np.clip(t / .03, 0, 1) * (1 - q ** 4) * (t < .583)), -9, 0))
    return room(y, -22)
def skip_boot_on(r, k):
    D = .3; return room(lay(D, (svf(noise(r, .12), 700 + 2400 * t_(.12) / .12, 2, "bp") * env(.12, .003, .04), -3, 0), (thump(r, 200, 100, .012, .032, 9, .2), 0, .045), (modes(r, .2, [410 * q for q in PLATE[:5]], (.035, .03, .02, .015, .01), (1, .7, .6, .4, .3)), -7, .045), (modes(r, .1, (3900, 5200), (.012, .009), (1, .7)), -13, .075), (click(r, .003, 1400, 2500, 4, .05), -5, 0)), -26)
def boot_bounce(r, k):
    v = vary(r, 1.5); D = .3; return room(lay(D, (thump(r, 210 * v, 88 * v, .012, .038, 10, .24), 0, 0), (modes(r, D, [350 * v * q for q in PLATE[:6]], (.05, .04, .03, .02, .015, .01), (1, .8, .6, .5, .4, .3)), -5, 0), (click(r, .004, 1100, 2300, 5, .06), -5, 0), (modes(r, .1, (4300 * v, 5900 * v), (.014, .01), (1, .6)), -18, .02)), -25)

# ------------------------------------------------------------------------------------------------ interface: latches, rails, bolts, and one soft bell in D
D5, D6, G5 = 587.33, 1174.7, 783.99
def tone(f, d=.3, dec=.07, idx=1.2): return (fm(d, f, 2.0, idx, .03) + .4 * fm(d, f * 1.002, 1.0, .5, .05)) * env(d, .001, dec)
def latch(r, f=1.0): return lay(.08, (modes(r, .08, (1350 * f, 2360 * f, 3900 * f), (.007, .005, .003), (1, .7, .4)), 0, 0), (click(r, .0015, 2200, 4200, 5, .03), -4, 0), (thump(r, 330 * f, 210 * f, .005, .010, 6, .05), -5, 0))
def ui_move(r, k): return lay(.09, (latch(r, 1.1 * vary(r, .4)), 0, 0), (tone(D6, .08, .014, .6), -7, 0))
def ui_confirm(r, k): return room(lay(.42, (latch(r, .8), -1, 0), (tone(D5), -5, 0), (tone(A5), -4, .05), (tone(D6, .32, .09), -2, .10), (latch(r, .6), -6, .10)), -20)
def ui_back(r, k): return room(lay(.26, (latch(r, .9), -1, 0), (tone(A5, .2, .04, .8), -4, 0), (tone(E5, .2, .05, .8), -3, .05)), -23)
def ui_error(r, k): return lay(.24, (latch(r, .55), 0, 0), (tone(E4, .1, .025, .6), -4, 0), (latch(r, .5), -1, .095), (tone(E4, .1, .025, .6), -4, .095))
def ui_slide(r, k):
    D = .19; t = t_(D); e = np.clip(t / .004, 0, 1) * np.where(t < .125, .55 + .45 * np.sin(np.pi * t / .125), np.exp(-(t - .125) / .014) * .55)
    roll = svf(noise(r, D), 700 + 1500 * np.sin(np.pi * np.minimum(t / .13, 1)), 1.3, "bp") * (.55 + .45 * np.abs(np.sin(np.pi * 62 * t)))
    return lay(D, (roll * e, 0, 0), (latch(r, 1.3), -6, 0), (svf(noise(r, D), 5200, 1.2, "bp") * e, -13, 0))
def ui_lock(r, k): return room(lay(.20, (latch(r, .62), 0, 0), (thump(r, 260, 118, .010, .026, 10, .16), 0, .002), (latch(r, 1.25), -7, .028), (modes(r, .15, (A5, A5 * 2.756), (.03, .02), (1, .5)), -14, .002)), -25)
def ui_pause(r, k): return room(lay(.34, (latch(r, .6), 0, 0), (tone(D5, .3, .08, .8), -5, 0), (tone(A4, .3, .08, .8), -5, 0), (ui_slide(r, k), -6, .02)), -22)
def ui_start(r, k):
    y = brass_call(r, ((0, 69, .09, .95), (.10, 74, .07, .9), (.18, 76, .30, 1.05)), .8); return room(lay(.8, (y, -1, 0), (latch(r, .6), -3, 0), (thump(r, 220, 88, .015, .05, 11, .25), -3, .18), (tone(D6, .4, .1), -13, .18)), -18, HALL)
def ui_tick(r, k): return lay(.12, (latch(r, .7), 0, 0), (tone(A5, .11, .022, .6), -6, 0))
def call_ready(r, k):
    """battle intro is in D: a drum pick-up and the first two notes of the call, left hanging"""
    y = brass_call(r, ((0, 69, .30, .85), (.40, 74, .55, .95)), 1.5, parts=("trombone", "trombone", "trumpet"), shift=(0, -12, 0)); roll = np.zeros(n(1.1))
    for i in range(13): add(roll, timpani_note(r, 45, .5, .5 + .04 * i), (.36 + i * .048) * SR, .30 + .045 * i)
    return room(lay(1.5, (y, 0, 0), (timpani_note(r, 38, .9, .9), -3, 0), (roll, -6, 0), (click(r, .006, 1100, 2400, 5, .08), -7, 0)), -17, HALL)
def call_go(r, k):
    y = brass_call(r, ((0, 76, .10, 1.1), (.11, 78, .62, 1.2), (.11, 74, .62, 1.1), (.11, 69, .62, 1.1), (0, 69, .10, 1.0)), 1.3, parts=("trumpet", "trumpet", "trombone"), shift=(0, 0, -12))
    return room(lay(1.6, (y, 0, 0), (timpani_note(r, 45, .4, .9), -5, 0), (timpani_note(r, 38, 1.2, 1.1), -1, .11), (cymbal_hit(r, "crash", 1.0, 1.3)[:, 0], -8, .11), (thump(r, 230, 60, .02, .08, 13, .5), -3, .11), (click(r, .007, 1400, 2800, 6, .1), -4, 0)), -17, HALL)
def call_game(r, k):
    y = brass_call(r, ((0, 81, .9, 1.15), (0, 76, .9, 1.05), (0, 69, .9, 1.1)), 1.5, parts=("trumpet", "trumpet", "trombone"), shift=(0, 0, -12))
    return room(lay(1.9, (y, 0, 0), (timpani_note(r, 45, 1.5, 1.1), -1, 0), (cymbal_hit(r, "crash", 1.0, 1.7)[:, 0], -7, 0), (click(r, .008, 1200, 2600, 6, .1), -4, 0)), -15, HALL)

# name: (function, takes, loudest 400 ms in LUFS). This column IS the loudness order of the game.
TABLE = {}
for kind in ("blunt", "slash", "steam", "beam", "electric", "bite"):
    for lv, loud in enumerate((-20.0, -16.0, -12.5, -10.0)):
        TABLE["hit_%s_%d" % (kind, lv)] = (lambda r, k, lv=lv, kind=kind: impact(r, lv, kind), 4 if kind == "blunt" else 3, loud)
for lv, (nm, loud) in enumerate((("whiff_light", -31.0), ("whiff_medium", -28.0), ("whiff_heavy", -25.0))):
    TABLE[nm] = (lambda r, k, lv=lv: whoosh(r, (.05, .5, 1.0)[lv]), 4, loud)
for lv, (nm, loud) in enumerate((("launch_1", -23.0), ("launch_2", -19.0), ("launch_3", -15.5))):
    TABLE[nm] = (lambda r, k, lv=lv: launch(r, lv), 3, loud)
TABLE.update({
    "ko_boom": (ko_boom, 3, -8.5), "ko_ping": (ko_ping, 3, -14.0), "final_hit": (final_hit, 1, -9.0), "ult_hit": (ult_hit, 2, -9.0), "ult_start": (ult_start, 1, -13.0),
    "block": (block, 4, -19.0), "parry": (parry, 2, -12.0), "clash": (clash, 3, -14.0), "shield_break": (shield_break, 1, -12.0),
    "shield_on": (shield_on, 2, -27.0), "shield_off": (shield_off, 2, -31.0), "ledge_grab": (ledge_grab, 3, -26.0), "grab": (grab, 3, -21.0), "throw": (throw, 3, -21.0), "tech": (tech, 2, -21.0),
    "jump": (jump, 4, -30.0), "double_jump": (double_jump, 3, -28.0), "land": (land, 4, -29.0), "land_heavy": (land_heavy, 3, -23.0), "knockdown": (knockdown, 2, -23.0), "dash": (dash, 3, -28.0), "skid": (skid, 3, -30.0),
    "step_boot": (step_boot, 5, -34.0), "step_foot": (step_foot, 5, -39.0), "fast_fall": (fast_fall, 2, -29.0), "dodge": (dodge, 3, -27.0),
    "charge_loop": (charge_loop, 1, -26.0), "go_big": (go_big, 1, -14.0), "respawn": (respawn, 1, -21.0), "meter_full": (meter_full, 1, -17.0),
    "skip_boot_kick": (skip_boot_kick, 3, -19.0), "skip_lace_yank": (skip_lace_yank, 3, -21.0), "skip_rocket": (skip_rocket, 2, -18.0), "skip_skim": (skip_skim, 3, -21.0), "skip_heel_fall": (skip_heel_fall, 2, -24.0),
    "skip_heel_land": (skip_heel_land, 3, -14.0), "skip_whistle": (skip_whistle, 2, -19.0), "skip_giant_stomp": (skip_giant_stomp, 1, -8.0), "skip_shoe_fall": (skip_shoe_fall, 1, -16.0), "skip_boot_on": (skip_boot_on, 2, -24.0), "boot_bounce": (boot_bounce, 4, -26.0),
    "ui_move": (ui_move, 3, -32.0), "ui_confirm": (ui_confirm, 1, -23.0), "ui_back": (ui_back, 1, -26.0), "ui_error": (ui_error, 1, -25.0), "ui_slide": (ui_slide, 2, -30.0), "ui_lock": (ui_lock, 2, -25.0), "ui_pause": (ui_pause, 1, -24.0),
    "ui_start": (ui_start, 1, -18.0), "ui_tick": (ui_tick, 2, -26.0), "call_ready": (call_ready, 1, -15.5), "call_go": (call_go, 1, -12.0), "call_game": (call_game, 1, -11.0)})
LOOPS = {"charge_loop"}
TV_LIMIT = 3.4      # LU: no sound may live from its bass alone

def finish(y, loud, loop=False):
    """trim the start, set the loudness, keep true peak under -1 dB. If a sound is too spiky for its level it is driven harder, not just limited"""
    y = norm(np.asarray(y, float))
    if not loop:
        y = filt(y, ("hp", 30)); a = np.nonzero(np.abs(y) > db(-34) * np.abs(y).max())[0][0]; y = y[max(0, a - 4):]
        e = ndimage.maximum_filter1d(np.abs(y), 441); k = np.nonzero(e > db(-66))[0][-1] + 1; y = fade(y[:k], 0, min(.10, k / SR * .32))
    tv = lambda q: lufs(q)[1] - lufs(filt(q, ("hp", 180), ("hp", 180)))[1]          # what a small television loses
    cut = 0.0; y0 = y
    while not loop and tv(y) > TV_LIMIT and cut > -14: cut -= 1.0; y = norm(filt(y0, ("ls", 170, .8, cut), ("pk", 1100, .6, -cut * .18)))
    drive = 0.0
    for _ in range(9):
        z = sat(y, drive) if drive > 0 else y; g = db(loud - lufs(np.tile(z, 3) if loop else z)[1]); over = todb(np.abs(z).max() * g) + 1.2
        if over <= 1.0 or drive > 15: break
        drive += max(1.5, over * .8)
    z = z * g; return z if loop else limiter(z, -1.0, .0012, .05)

def render(name):
    fn, takes, loud = TABLE[name]; os.makedirs(DEST, exist_ok=True)
    for k in range(takes):
        r = np.random.default_rng(zlib.crc32(name.encode()) + 7919 * k); y = finish(fn(r, k), loud, name in LOOPS)
        write_wav(os.path.join(DEST, "%s_%d.wav" % (name, k + 1)), y, k)

if __name__ == "__main__":
    names = [x for x in TABLE if len(sys.argv) < 2 or any(x.startswith(a) for a in sys.argv[1:])]
    for x in names: render(x)
    print(len(names), "sounds,", sum(TABLE[x][1] for x in names), "files")

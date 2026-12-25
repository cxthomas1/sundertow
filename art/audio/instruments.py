"""The band. Every function plays one note or one stroke and returns samples; no composition in here."""
import numpy as np
from dsp import *

# ================================================================ wind
# formants: (Hz, width in octaves, gain). hp: the bell radiates less below this. lp, order: how the top falls. bright: how strongly soft playing darkens
WIND = {
    "trumpet":  dict(form=((1250, .55, 1.6), (2500, .45, .9)), hp=720, lp=3300, order=2.6, bright=.34, att=.020, over=.16, scoop=-38, vib=17, noise=.050, level=1.0),
    "trombone": dict(form=((560, .60, 1.7), (1350, .55, .8)), hp=230, lp=1750, order=2.3, bright=.62, att=.026, over=.18, scoop=-48, vib=12, noise=.045, level=1.0),
    "flugel":   dict(form=((640, .70, 1.4), (1500, .5, .35)), hp=330, lp=1500, order=2.4, bright=.55, att=.034, over=.05, scoop=-30, vib=20, noise=.075, level=1.0),
    "mute":     dict(form=((1650, .35, 2.8), (3300, .35, 1.6)), hp=1300, lp=4600, order=2.4, bright=.22, att=.016, over=.12, scoop=-26, vib=16, noise=.060, level=.9),
    "horn":     dict(form=((430, .70, 1.5), (900, .5, .5)), hp=190, lp=1050, order=2.1, bright=.80, att=.038, over=.08, scoop=-35, vib=8, noise=.035, level=1.0),
    "tuba":     dict(form=((240, .70, 1.4), (620, .6, .7)), hp=70, lp=720, order=2.0, bright=1.1, att=.030, over=.20, scoop=-60, vib=7, noise=.050, level=1.1, ph=1.9),
    "bassoon":  dict(form=((470, .32, 3.4), (1180, .30, 1.3), (2100, .35, .6)), hp=240, lp=1900, order=1.8, bright=.12, att=.012, over=.22, scoop=-14, vib=12, noise=.030, level=1.0, ph=1.3),
    "clarinet": dict(form=((900, .8, .6), (1900, .5, .5)), hp=160, lp=1900, order=2.0, bright=.40, att=.020, over=.05, scoop=-12, vib=5, noise=.035, level=1.0, odd=.22),
}
def horn_note(r, m, dur, vel, ins="trumpet", scoop=0.0, fall=0.0, vib=1.0, swell=0.0, legato=False, tune=None):
    """one player. dur = sounding seconds; scoop, fall in semitones; swell = extra pressure towards the end of a long note"""
    w = WIND[ins]; f0 = hz(m); rel = .055 if not fall else .05; ft = min(.34, .10 + .045 * fall) if fall else 0; d = dur + ft + rel * 4; N = int(round(d * SR)); t = np.arange(N) / SR
    k = np.arange(1, int(min(70, SR * .40 / f0)) + 1); f = f0 * k
    g = (f / w["hp"]) / np.sqrt(1 + (f / w["hp"]) ** 2) / (1 + (f / w["lp"]) ** w["order"])
    for c, wd, a in w["form"]: g = g * (1 + a * np.exp(-.5 * (np.log2(f / c) / wd) ** 2))
    if "odd" in w: g = np.where(k % 2 == 0, g * (w["odd"] + .5 * np.clip((k - 6) / 8, 0, 1)), g)
    g = g * 2 ** (r.uniform(-1, 1, len(k)) * .18); g /= np.sqrt((g ** 2).sum())
    att = w["att"] * r.uniform(.85, 1.2) * (1.3 - .35 * vel) * (.6 if legato else 1)
    p = np.clip(t / att, 0, 1) ** 1.4 * (1 + w["over"] * np.exp(-((t - att * 1.8) / (att * 1.6)) ** 2) - .16 * (1 - np.exp(-t / .16)))
    if dur > .5: p *= 1 + (swell + .06) * np.clip((t - .25) / max(.2, dur - .25), 0, 1)
    p *= 1 + .040 * drift(r, N, 9) + .045 * drift(r, N, 38) * (.45 + np.exp(-t / .07)); e = dur      # breath never stands still, least of all in the first moments
    if fall: p *= np.where(t > e, np.maximum(0, 1 - (t - e) / ft) ** .8 * .85 + .15 * np.exp(-(t - e) / .06), 1); e += ft
    p *= np.where(t > e, np.exp(-(t - e) / rel), 1) * vel
    cents = (w["scoop"] * r.uniform(.5, 1.4) * (0.25 if legato else 1) - 100 * scoop) * np.exp(-t / (.016 if not scoop else .045)) + (r.normal(0, 3.5) if tune is None else tune) + 3.2 * drift(r, N, 5) + 5 * drift(r, N, 30) * np.exp(-t / .05)
    cents += vib * w["vib"] * np.clip((t - .24) / .22, 0, 1) * np.sin(2 * np.pi * r.uniform(4.9, 5.7) * t + r.uniform(0, 6)) * (dur > .38)
    if fall: cents -= 100 * fall * np.clip((t - dur) / ft, 0, 1) ** 1.5
    y = blown(f0 * 2 ** (cents / 1200), p, g, np.pi / 2 + r.uniform(-1, 1, len(k)) * w.get("ph", .7), w["bright"] * f0 / 440)
    c = w["form"][0][0]; br = noise(r, d) * (np.exp(-(t / .018) ** 2) * 1.6 + .22) * p
    y += w["noise"] * 4 * svf(br, c * 1.6, .9, "bp")
    return y * .30 * w["level"]

# ================================================================ tonewheel organ and rotary speaker
BARS = (0.5, 1.5, 1, 2, 3, 4, 5, 6, 8)
REG = {"full": "888876668", "gospel": "888800008", "comp": "888630000", "soft": "808400000", "flute": "008060000", "bite": "886040005"}
def organ_note(r, m, dur, reg="comp", perc=0.0, vel=1.0, gliss=False):
    f0 = hz(m); d = dur + .03; t = t_(d); y = np.zeros(len(t))
    for h, b in zip(BARS, REG[reg]):
        b = int(b)
        if not b: continue
        f = f0 * h
        while f > 5900: f /= 2                     # the wheels stop near 5.9 kHz and fold back
        on, off = r.uniform(0, .006), dur + r.uniform(0, .008); a = db(-3.0 * (8 - b)) * r.uniform(.9, 1.1)
        y += a * np.sin(2 * np.pi * f * t * (1 + r.normal(0, .00025)) + r.uniform(0, 6.28)) * np.clip((t - on) / .0012, 0, 1) * np.clip((off - t) / .004, 0, 1)
    if perc: y += perc * 1.5 * np.sin(2 * np.pi * f0 * 3 * t) * np.exp(-t / .16) * np.clip(t / .001, 0, 1)
    y += .10 * filt(noise(r, d), ("bp", 2600, .8)) * (np.exp(-t / .005) + .5 * np.exp(-np.abs(t - dur) / .004))
    return y * .20 * vel
def rotary(x, speed, seed=0):
    """horn and drum of a rotary cabinet. x mono, speed 0 (slow) .. 1 (fast) per sample. Stereo out"""
    N = len(x); r = np.random.default_rng(seed); lo = filt(x, ("lp", 780), ("lp", 780)); hi = filt(x, ("hp", 780), ("hp", 780))
    inert = lambda s, up, dn: _slew(s, up, dn); sh, sd = inert(speed, .55, .9), inert(speed, 1.6, 1.9)
    ah = 2 * np.pi * np.cumsum(.78 + 5.95 * sh) / SR; ad = 1.3 - 2 * np.pi * np.cumsum(.66 + 5.0 * sd) / SR; out = []
    for ch in (0, 1):
        th = ah + ch * 1.9; y = np.zeros(N)
        for off, g, extra in ((0, 1.0, 0.0), (2.4, .33, .0021), (4.1, .22, .0047)):      # direct sound and two cabinet echoes
            c = np.cos(th + off); d = vdelay(hi, (.0012 + extra - .00052 * c) * SR); br = .5 + .5 * c
            y += g * (d * (.62 + .38 * c) * .55 + .45 * svf(d, 1900 + 5200 * br ** 2, .7) * (.7 + .3 * c))
        c = np.cos(ad + ch * 1.6); y += vdelay(lo, (.0012 - .0004 * c) * SR) * (.82 + .18 * c); out.append(y)
    return np.stack(out, 1)
def _slew(s, up, dn):
    y = np.empty(len(s)); step = 64; v = float(s[0])
    for i in range(0, len(s), step):
        q = s[i]; v += (q - v) * (1 - np.exp(-step / SR / ((up if q > v else dn) * .45))); y[i:i + step] = v
    return ndimage.uniform_filter1d(y, 257)

# ================================================================ strings
def bass_note(r, m, dur, vel, style="finger", slide=0.0):
    """electric bass: a real plucked-string loop, then the pickup. style finger, slap, pop, ghost"""
    f = hz(m); d = dur + .10; N = int(round(d * SR)); t = np.arange(N) / SR; T = SR / f
    hard = style in ("slap", "pop"); nb = int(T * (.9 if hard else 1.0)); ex = r.standard_normal(nb) * np.hanning(nb) ** .4
    ex = filt(ex, ("lp", (6500 if hard else 1500 + 1900 * vel)), ("hp", 40)); pos = int(T * (.09 if hard else .21)); x = np.zeros(N); x[:nb] = ex; x[pos:pos + nb] -= ex * .92 if pos + nb <= N else 0
    loss = np.where(t < dur, (.9972 if style != "ghost" else .90), .90); b = {"finger": .50, "slap": .80, "pop": .86, "ghost": .34}[style]
    f0 = f * 2 ** ((slide * np.exp(-t / .03) * -1 + (.22 if hard else .08) * vel * np.exp(-t / .05)) / 12); y = string(x, f0, loss, b); y = filt(y, ("hp", 32)); y = y / (np.abs(y[:int(.12 * SR)]).max() + 1e-9)
    pk = int(T * .13); y = y - .55 * np.concatenate([np.zeros(pk), y[:-pk]])            # pickup position
    body = np.sin(2 * np.pi * np.cumsum(f0) / SR) * np.exp(-t / .55) * np.clip(t / .006, 0, 1) * np.where(t < dur, 1, np.exp(-(t - dur) / .02)) * (0 if style == "ghost" else .62)
    y = .80 * y + body
    if hard:
        tick = modes(r, .05, (1750 if style == "pop" else 1300, 2900, 4300), (.007, .005, .003), (1, .8, .6)) + .7 * norm(filt(noise(r, .05) * env(.05, .0003, .003), ("hp", 1800))); add(y, norm(tick), 0, .55 if style == "pop" else .42)
        y = np.tanh(1.7 * y) / 1.3
    return fade(y, 0, .015) * vel * .5
def guitar_chick(r, notes, dur, vel, mute=.93, up=False):
    """scratchy rhythm guitar: a strum across the strings, hand resting on them"""
    d = dur + .06; N = int(round(d * SR)); y = np.zeros(N); t = np.arange(N) / SR; seq = notes[::-1] if up else notes
    for i, m in enumerate(seq):
        f = hz(m); nb = int(.0035 * SR); x = np.zeros(N); at = int((i * .0032 + r.uniform(0, .0008)) * SR); x[at:at + nb] = filt(r.standard_normal(nb), ("lp", 5200)) * np.hanning(nb)
        y += string(x, f * 2 ** (r.normal(0, 2) / 1200), np.where(t < dur, mute, .80), .74)
    y = filt(y, ("hp", 260), ("pk", 850, .8, 3), ("pk", 2700, .9, 6), ("lp", 5600)); return np.tanh(1.4 * y / (np.abs(y).max() + 1e-9)) * vel * .32
def pluck_bell(r, m, dur, vel):
    """glockenspiel, small and brassy"""
    f = hz(m); d = max(dur, 1.0); return (modes(r, d, (f, f * 2.756, f * 5.404, f * 2.0), (.42, .16, .05, .2), (1, .42, .22, .10), .0012) * np.clip(t_(d) / .0008, 0, 1) + .35 * modes(r, d, (3100, 5200), (.004, .003), (1, .7))) * vel * .22

# ================================================================ drums
def kick(r, vel):
    d = .36; t = t_(d); f = 53 + 95 * np.exp(-t / .014) + 420 * np.exp(-t / .0024)
    y = sat(sweep(f) * env(d, .0006, .085 + .02 * vel, .012), 7 + 4 * vel); beat = filt(noise(r, .05) * env(.05, .0002, .0035), ("lp", 5200), ("pk", 3100, 1.2, 6)); shell = modes(r, .12, (118, 201, 342), (.05, .025, .015), (1, .6, .4))
    y = y * .9; add(y, norm(beat), 0, .34 * vel ** 1.5); add(y, shell, 0, .10); return filt(y, ("pk", 62, 1, 2), ("pk", 330, .9, -5)) * vel
def snare(r, vel, style="hit"):
    d = .34; t = t_(d); v = 2 ** (r.uniform(-.25, .25) / 12); bend = 1 + .10 * vel * np.exp(-t / .012)
    head = sum(a * np.sin(2 * np.pi * np.cumsum(f * v * bend) / SR + r.uniform(0, 6)) * np.exp(-t / dd) for f, a, dd in ((192, 1, .055), (302, .55, .035), (346, .6, .03), (478, .35, .02), (612, .25, .015)))
    if style == "cross":
        return (modes(r, .16, (410 * v, 830 * v, 1720 * v, 2600 * v), (.022, .016, .010, .006), (.7, 1, .7, .4)) + .4 * norm(filt(noise(r, .16) * env(.16, .0002, .004), ("hp", 1500)))) * vel * .55
    wires = filt(noise(r, d), ("hp", 1300 + 500 * (1 - vel)), ("pk", 4200, .8, 5), ("lp", 7000 + 6000 * vel)) * np.clip(t / .0015, 0, 1) * (np.exp(-t / (.045 + .045 * vel)) + .25 * np.exp(-t / .13)) * (1 + .3 * drift(r, len(t), 90))
    crack = filt(noise(r, d) * env(d, .0002, .005), ("hp", 1500), ("pk", 2300, 1, 6))
    y = (.50 * norm(head) + .62 * norm(wires) + .62 * norm(crack) * vel) if style == "hit" else (.32 * norm(head) + .55 * norm(wires))
    return sat(norm(y), 4 + 4 * vel) * vel * .85
_CYM = {}
def cymbal_hit(r, kind, vel, d=None):
    """bronze: a dense cloud of unrelated partials. Low ones ring, high ones bloom and die. Stereo"""
    P = {"hat": (90, 2300, 15500, .030, .020, .09, 1.0), "open": (110, 2100, 15500, .30, .20, .55, 1.0), "pedal": (70, 2000, 9000, .035, .02, .09, .9), "ride": (90, 1500, 13000, .55, .30, 1.1, .7),
         "crash": (190, 420, 15000, 1.25, .55, 2.4, 1.2), "splash": (120, 1100, 15500, .38, .22, .9, 1.1), "china": (150, 500, 12000, .70, .30, 1.5, 1.3)}[kind]
    cnt, lo, hi, dl, dh, dd, ns = P; d = d or dd
    if kind not in _CYM:                                   # the metal itself does not change between strokes
        q = np.random.default_rng(sum(map(ord, kind))); f = np.exp(q.uniform(np.log(lo), np.log(hi), cnt)); _CYM[kind] = (f, q.uniform(.4, 1, cnt) * (f / 3000) ** -.12, q.uniform(.6, 1.4, cnt), q.uniform(.15, .85, cnt))
    f, a, sp, pn = _CYM[kind]; t = t_(d); L = np.zeros(len(t)); R = np.zeros(len(t)); x = np.clip(np.log(f / lo) / np.log(hi / lo), 0, 1)
    dec = (dl + (dh - dl) * x) * sp * (.75 + .25 * vel); bloom = (.0004 + (.018 * x if kind in ("crash", "china", "splash") else 0))
    for i in range(cnt):
        n_ = min(len(t), int(dec[i] * 7 * SR)); tt = t[:n_]; w = a[i] * r.uniform(.5, 1.3) * (vel ** (.3 + 1.2 * x[i])) * np.exp(-tt / dec[i]) * (1 - np.exp(-tt / bloom[i] if np.ndim(bloom) else -tt / bloom)) * np.sin(2 * np.pi * f[i] * tt + r.uniform(0, 6.28))
        L[:n_] += w * np.cos(pn[i] * np.pi / 2); R[:n_] += w * np.sin(pn[i] * np.pi / 2)
    nd = (dl + dh) / 2 * .55; e = env(d, .0005, nd); hp = max(1800, lo * 2.2); mk = lambda: filt(noise(r, d) * e, ("hp", hp), ("pk", 8200, .7, 3), ("lp", 9000 + 6500 * vel))
    s = np.sqrt((L ** 2 + R ** 2)[:2000].mean()) + 1e-9; y = np.stack([L, R], 1) / s * .5 + ns * 2.2 * np.stack([mk(), mk()], 1) * vel
    tip = filt(noise(r, d) * env(d, .0002, .0022), ("hp", 3000)); y += tip[:, None] * .8 * vel
    if kind == "ride": y += (modes(r, d, (3170, 4420, 5830), (.10, .07, .05), (1, .7, .5)) * .8 * vel)[:, None]
    return fade(y, 0, .05) * .30 * vel
def tom(r, m, vel):
    d = .55; t = t_(d); f = hz(m) * (1 + .32 * vel * np.exp(-t / .035)); y = sat(sweep(f) * env(d, .0008, .13), 6)
    y += .30 * modes(r, d, (hz(m) * 1.59, hz(m) * 2.14, hz(m) * 2.65), (.06, .045, .03), (1, .7, .5)); add(y, norm(filt(noise(r, .06) * env(.06, .0002, .006), ("pk", 2600, 1, 6), ("lp", 7000))), 0, .30 * vel); return y * vel * .75
def timpani_note(r, m, d, vel):
    t = t_(d); f = hz(m); y = np.zeros(len(t))
    for q, a, dd in ((1, 1, .55), (1.504, .7, .42), (1.742, .25, .2), (2.0, .5, .30), (2.494, .35, .22), (2.98, .2, .15)):
        y += a * np.sin(2 * np.pi * np.cumsum(f * q * (1 + .012 * np.exp(-t / .05))) / SR + r.uniform(0, 6.28)) * np.exp(-t / dd)
    y = sat(norm(y) * np.clip(t / .001, 0, 1), 5); add(y, norm(filt(noise(r, .09) * env(.09, .0005, .012), ("lp", 900 + 1500 * vel))), 0, .6); return fade(norm(y), 0, d * .3) * vel * .8
def clap(r, vel, people=5):
    """a few people, never quite together. Stereo"""
    d = .26; y = np.zeros((int(d * SR), 2))
    for i in range(people):
        c = r.uniform(950, 1750); x = filt(noise(r, .16) * env(.16, .0004, r.uniform(.010, .022)), ("bp", c, 1.3), ("pk", c * 2.1, 1.2, 5)); x = norm(x) + .5 * norm(filt(noise(r, .16) * env(.16, .0002, .0018), ("hp", 1800)))
        add(y, pan(x, r.uniform(-.8, .8)), abs(r.normal(0, .0065)) * SR, r.uniform(.6, 1))
    return y / people ** .6 * vel * .55
def snap(r, vel):
    c = r.uniform(2050, 2500); return (modes(r, .12, (c, c * 1.62, c * .55), (.011, .007, .010), (1, .5, .35)) + .8 * norm(filt(noise(r, .12) * env(.12, .0003, .007), ("bp", c, 1.6)))) * vel * .4
def tamb(r, vel, d=.16):
    y = np.zeros(int(d * SR))
    for i in range(int(5 + 6 * vel)):
        f = r.uniform(5200, 11500); add(y, modes(r, .09, (f, f * 1.17, f * 1.41), (.022, .016, .012), (1, .8, .6)), (abs(r.normal(0, .010)) + (.0 if i < 3 else .006)) * SR, r.uniform(.4, 1))
    return (norm(y) + .5 * norm(filt(noise(r, d) * env(d, .001, .022), ("hp", 6500)))) * vel * .30
def shaker(r, vel): d = .09; return filt(noise(r, d) * env(d, .014, .018), ("hp", 4200), ("pk", 7000, .9, 4)) * vel * .9
def block_(r, vel, hi=False): f = 1180 if hi else 860; return (modes(r, .12, (f, f * 1.51, f * 2.63), (.020, .012, .006), (1, .5, .3)) + .25 * norm(filt(noise(r, .12) * env(.12, .0002, .002), ("hp", 1200)))) * vel * .45
def cowbell(r, vel): return filt(modes(r, .22, (562, 845, 1410, 2210, 3120), (.075, .06, .03, .02, .012), (1, .95, .5, .4, .25), .002), ("hp", 420)) * vel * .30
def ratchet(r, vel): return (modes(r, .05, (1850, 2950, 4700), (.005, .004, .003), (1, .8, .5)) + .6 * norm(filt(noise(r, .05) * env(.05, .0002, .0015), ("hp", 2500)))) * vel * .35

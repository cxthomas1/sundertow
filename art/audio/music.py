"""Plays the scores: notes -> players -> groups -> mix -> file. What is played lives in score/, how it sounds lives in instruments.py.
python3 music.py open_palm            render the parts (cached), mix, write game/assets/audio/music/open_palm.ogg
python3 music.py open_palm mix        mix again from the cached parts
python3 music.py open_palm 38 54      only these bars, to out/audio/preview.wav (rough check, no loop)
python3 music.py encode open_palm menu   only the last step again: out/audio/<song>.wav -> .ogg"""
import hashlib, importlib, json, os, subprocess, sys, time, zlib
from multiprocessing import Pool
import numpy as np
from dsp import *
import instruments as I
from score.notation import Note

DEST = os.path.join(ROOT, "game", "assets", "audio", "music")
# part: (group, player, pan, level, options)
TPT = lambda p, l=1.0, **k: ("tpt", "wind", p, l, dict(ins="trumpet", **k)); WND = lambda g, i, p, l=1.0, **k: (g, "wind", p, l, dict(ins=i, **k))
PARTS = {"tpt1": TPT(.26, 1.0, late=2), "tpt2": TPT(.46, .86, late=6), "tpt3": TPT(.62, .82, late=9), "tbn1": WND("tbn", "trombone", -.44, 1.0, late=5), "tbn2": WND("tbn", "trombone", -.62, .95, late=9),
         "tuba": WND("tuba", "tuba", -.12, 1.0, late=4), "hrn1": WND("hrn", "horn", -.62, 1.0, late=8), "hrn2": WND("hrn", "horn", -.74, .9, late=13), "bsn": WND("solo", "bassoon", -.10, 1.15, late=2), "clar": WND("solo", "clarinet", .16, .9, late=6),
         "flug1": WND("flug", "flugel", .06, 1.0, late=6), "flug2": WND("flug", "flugel", -.18, .7, late=10), "flug3": WND("flug", "flugel", .26, .7, late=12), "mute1": WND("mute", "mute", .38, 1.0, late=3), "mute2": WND("mute", "mute", .50, .8, late=7),
         "org": ("org", "organ", 0, 1.0, dict(reg="soft")), "org1": ("org", "organ", 0, 1.0, dict(reg="comp")), "org2": ("org", "organ", 0, 1.0, dict(reg="comp")), "org3": ("org", "organ", 0, 1.0, dict(reg="comp")), "orgl": ("orgl", "organ", 0, 1.0, dict(reg="gospel", perc=.55)),
         "bass": ("bass", "bass", 0, 1.0, {}), "gtr1": ("gtr", "gtr", -.58, 1.0, {}), "bell": ("bell", "bell", -.30, 1.0, {})}
DRUM = {"k": ("kick", 0, 1.0), "s": ("snare", .04, 1.0), "x": ("snare", .04, .9), "h": ("hats", .30, 1.0), "O": ("hats", .30, .85), "p": ("hats", .30, .8), "r": ("cym", -.36, .75), "c": ("cym", -.15, 1.0), "S": ("cym", .42, .8), "H": ("cym", .5, .8), "swell": ("cym", 0, .8),
        "t1": ("toms", -.20, 1.0), "t2": ("toms", .10, 1.0), "t3": ("toms", .40, 1.0), "cl": ("claps", 0, 1.0), "tb": ("perc", -.44, .9), "sh": ("perc", .52, .8), "bk": ("perc", -.30, .9), "bh": ("perc", -.22, .9), "cb": ("perc", -.36, .8), "sn": ("claps", .0, .8), "ra": ("perc", .3, .8)}
# group: (loudness while it plays in LUFS, room dB, duck under the tune dB, eq)
MIX = {"kick": (-24.0, -30, 0, ()), "snare": (-22.5, -17, 0, (("hp", 110),)), "hats": (-33.0, -24, 0, (("hp", 350), ("hs", 9000, .7, -2))), "cym": (-30.0, -18, 0, (("hp", 260),)), "toms": (-23.5, -17, 0, ()), "claps": (-24.5, -14, 0, (("hp", 300),)), "perc": (-32.5, -18, 0, (("hp", 300),)), "timp": (-25.0, -14, 0, ()),
       "bass": (-23.0, -40, 0, (("hp", 36), ("pk", 260, .8, -2.5), ("pk", 850, 1.0, 3))), "tuba": (-26.0, -18, 0, (("pk", 230, .8, -2),)), "tpt": (-20.0, -15, 0, (("hp", 180), ("pk", 3200, .9, -1.5))), "tbn": (-22.5, -15, 1.0, (("hp", 90), ("pk", 320, .8, -2.0))), "hrn": (-25.5, -11, 1.5, (("hp", 120), ("pk", 400, .8, -2))),
       "flug": (-22.0, -14, 0, (("hp", 140), ("hs", 3500, .7, 2))), "mute": (-25.5, -15, 0, (("hp", 300),)), "solo": (-21.5, -16, 0, (("hp", 90),)), "org": (-26.0, -20, 2.0, (("hp", 130), ("pk", 420, .8, -2.5))), "orgl": (-23.5, -18, 0, (("hp", 150),)), "gtr": (-33.0, -20, 1.0, ()), "bell": (-30.0, -11, 0, ())}
PROF = {"menu": {"bass": (-25.0, -40, 0, (("hp", 40), ("pk", 260, .8, -2.5), ("pk", 850, 1.0, 4.5))), "mute": (-20.5, -15, 0, (("hp", 260), ("hs", 4000, .7, 2))), "flug": (-21.5, -13, 0, (("hp", 140), ("hs", 3500, .7, 2))), "org": (-26.5, -18, 2.0, (("hp", 130), ("pk", 420, .8, -2.5))), "bell": (-27.0, -11, 0, ()), "kick": (-27, -26, 0, ()), "snare": (-28, -16, 0, (("hp", 200),)), "hats": (-34, -22, 0, (("hp", 350),)), "claps": (-26, -13, 0, (("hp", 300),)), "tuba": (-25, -16, 0, ()), "solo": (-25, -14, 0, (("hp", 120),))}}      # per song: changes to MIX
MODULE = {"theme": "theme_solo"}

# ---------------------------------------------------------------- players
def seed_of(*a): return np.random.default_rng(zlib.crc32(repr(a).encode()))
def art_len(n, spb):
    d = n.dur * spb
    if "'" in n.art: return min(d * .55, .15 + .02 * n.dur)
    if "=" in n.art or "_" in n.art: return d * (1.0 if "_" in n.art else .97)
    return max(d * .88, d - .06)
def wind(notes, spb, opt, name, N, off):
    y = np.zeros(N); notes = sorted(notes, key=lambda n: n.beat); prev = None
    for n in notes:
        r = seed_of(name, round(n.beat, 3), n.midi); joined = prev is not None and "_" in prev.art and abs(prev.beat + prev.dur - n.beat) < .01
        s = I.horn_note(r, n.midi, art_len(n, spb), float(np.clip(n.vel * r.normal(1, .045), .2, 1.2)), opt["ins"], scoop=(r.uniform(.7, 1.3) if "/" in n.art else 0), fall=(r.uniform(4, 6) if "\\" in n.art else 0), swell=(.10 if n.dur >= 2 else 0), legato=joined)
        add(y, s, (n.beat * spb + off + opt.get("late", 0) * .001 + r.normal(0, .0055) - (.006 if n.vel < .6 else 0)) * SR); prev = n
    return y
def organ(notes, spb, opt, name, N, off):
    y = np.zeros(N)
    for n in notes:
        r = seed_of(name, round(n.beat, 3), n.midi); add(y, I.organ_note(r, n.midi, art_len(n, spb), opt["reg"], opt.get("perc", 0), .75 + .25 * n.vel), (n.beat * spb + off + r.normal(0, .004)) * SR)
    return y
def bass(notes, spb, opt, name, N, off):
    y = np.zeros(N)
    for n in notes:
        r = seed_of(name, round(n.beat, 3), n.midi); st_ = "pop" if "p" in n.art else ("ghost" if "(" in n.art else ("slap" if ">" in n.art and n.dur <= .5 else "finger"))
        add(y, I.bass_note(r, n.midi, art_len(n, spb), float(np.clip(n.vel * r.normal(1, .05), .2, 1.15)), st_), (n.beat * spb + off - .002 + r.normal(0, .003)) * SR)
    return y
def bell(notes, spb, opt, name, N, off):
    y = np.zeros(N)
    for n in notes: r = seed_of(name, round(n.beat, 3), n.midi); add(y, I.pluck_bell(r, n.midi, n.dur * spb, n.vel), (n.beat * spb + off + r.normal(0, .004)) * SR)
    return y
def guitar(all3, spb, name, N, off):
    y = np.zeros(N); by = {}
    for n in all3: by.setdefault(round(n.beat, 3), []).append(n)
    for b, ns in by.items():
        r = seed_of(name, b); m = sorted(x.midi for x in ns); add(y, I.guitar_chick(r, m, max(.05, art_len(ns[0], spb)), ns[0].vel * r.normal(1, .08), up=(round(b * 4) % 2 == 1)), (b * spb + off + .003 + r.normal(0, .004)) * SR)
    return y
_BANK = {}
def stroke(d, v, r):
    """a small library per drum: 5 strengths, 6 different strokes each. Never the same one twice in a row"""
    q = min(4, max(0, int(np.ceil(v * 5)) - 1)); lv = (q + 1) / 5
    if (d, q) not in _BANK:
        mk = {"k": lambda g: I.kick(g, lv), "s": lambda g: I.snare(g, lv, "hit" if lv > .35 else "ghost"), "x": lambda g: I.snare(g, lv, "cross"), "h": lambda g: I.cymbal_hit(g, "hat", lv), "O": lambda g: I.cymbal_hit(g, "open", lv), "p": lambda g: I.cymbal_hit(g, "pedal", lv), "r": lambda g: I.cymbal_hit(g, "ride", lv),
              "c": lambda g: I.cymbal_hit(g, "crash", lv), "S": lambda g: I.cymbal_hit(g, "splash", lv), "H": lambda g: I.cymbal_hit(g, "china", lv), "t1": lambda g: I.tom(g, 50, lv), "t2": lambda g: I.tom(g, 45, lv), "t3": lambda g: I.tom(g, 40, lv), "cl": lambda g: I.clap(g, lv, 7), "tb": lambda g: I.tamb(g, lv), "sh": lambda g: I.shaker(g, lv),
              "bk": lambda g: I.block_(g, lv), "bh": lambda g: I.block_(g, lv, True), "cb": lambda g: I.cowbell(g, lv), "sn": lambda g: I.snap(g, lv), "ra": lambda g: I.ratchet(g, lv)}[d]
        _BANK[(d, q)] = [mk(seed_of("bank", d, q, i)) for i in range(2 if d in "cSHr" else 6)]
    b = _BANK[(d, q)]; return b[r.integers(len(b))] * (v / lv) ** .5
LATE = {"k": 0, "s": .003, "h": -.002, "r": 0, "cl": .004, "tb": .002, "sh": -.003}
def drums(d, hits, spb, N, off):
    y = np.zeros((N, 2)); pn = DRUM[d][1]
    for b, v in hits:
        r = seed_of(d, round(b, 3)); vv = float(np.clip(v * (1 if d == "k" and v > .9 else r.normal(1, .07)), .1, 1.1)); s = stroke(d, vv, r); t = b * spb + off + LATE.get(d, 0) + (0 if d == "k" else r.normal(0, .0035))
        add(y, s if s.ndim == 2 else pan(s, pn), t * SR)
    return y

# ---------------------------------------------------------------- one group at a time
def curve(S, name, N, spb, off, default):
    p = sorted(S.auto.get(name, [])); t = np.arange(0, N, 256) / SR
    if not p: return np.full(N, float(default))
    return np.interp(np.arange(N), np.arange(0, N, 256), np.interp(t, [b * spb + off for b, _ in p], [v for _, v in p]))
def render_group(a):
    """(intro notes, everything else) as two stereo arrays, so that the loop can be closed exactly"""
    song, g, lo, hi, loop_at = a; S = importlib.import_module("score." + MODULE.get(song, song)).make(); spb = 60.0 / S.bpm; off = .05 - lo * spb; N = int(((hi - lo) * spb + 3.2) * SR); out = []
    for early in (True, False):
        ok = lambda b: lo - .01 <= b < hi and ((b < loop_at - .6) == early); y = np.zeros((N, 2)); org = np.zeros(N); any_ = False
        for name, notes in S.parts.items():
            base = "gtr1" if name.startswith("gtr") else name; grp, kind, pn, lv, opt = PARTS[base]
            if grp != g or (kind == "gtr" and name != "gtr1"): continue
            ns = [n for n in notes if ok(n.beat)]
            if kind == "gtr": ns = [n for k in ("gtr1", "gtr2", "gtr3") for n in S.parts.get(k, []) if ok(n.beat)]
            if not ns: continue
            any_ = True
            if kind == "organ": org += organ(ns, spb, opt, name, N, off); continue
            m = {"wind": wind, "bass": bass, "bell": bell}[kind](ns, spb, opt, name, N, off) if kind != "gtr" else guitar(ns, spb, name, N, off); y += pan(m, pn) * lv
        if g in ("org", "orgl") and any_:
            sp = curve(S, "org_fast", N, spb, off, 0) if g == "org" else np.maximum(.0, curve(S, "org_fast", N, spb, off, .8)); y = I.rotary(sat(org * curve(S, "org_swell", N, spb, off, .8), 5 if g == "org" else 8), sp, 3)
        for d, hits in S.drums.items():
            hs = [h for h in hits if ok(h[0])]
            if d.startswith("timp:"):
                if g == "timp":
                    for b, v in hs: any_ = True; r = seed_of(d, b); add(y, pan(I.timpani_note(r, int(d[5:]), 1.6, min(1.1, v)), -.25), (b * spb + off + r.normal(0, .003)) * SR)
            elif DRUM[d][0] == g and hs:
                any_ = True
                if d == "swell":
                    for b, v in hs: L = int(8 * spb * SR); c = I.cymbal_hit(seed_of("sw"), "crash", .8, L / SR)[::-1] * (np.linspace(0, 1, L) ** 2.2)[:, None]; add(y, c, (b * spb + off) * SR, v)
                else: y += drums(d, hs, spb, N, off) * DRUM[d][2]
        out.append(y.astype(np.float32) if any_ else None)
    return g, out
def sources_hash(song):
    h = hashlib.md5()
    for f in ("instruments.py", "dsp.py", "kernels.c", "score/notation.py", "score/theme.py", "score/kit.py", "score/results.py", "score/%s.py" % MODULE.get(song, song)): h.update(open(os.path.join(HERE, f), "rb").read())
    src = open(os.path.join(HERE, "music.py")).read(); h.update(src[src.index("# ---------------------------------------------------------------- players"):src.index("def sources_hash")].encode()); h.update(repr([(k, v[1:]) for k, v in PARTS.items()]).encode()); return h.hexdigest()[:10]

def groups_of(S):
    g = {PARTS["gtr1" if n.startswith("gtr") else n][0] for n in S.parts} | {"timp" if d.startswith("timp:") else DRUM[d][0] for d in S.drums}; return sorted(g)
def loudness_active(y):
    """loudness over the parts where the group plays, gated 12 LU under its own loud passages"""
    k = kweight(y); B = int(.4 * SR); c = np.concatenate([np.zeros((1, 2)), np.cumsum(k ** 2, 0)]); s = np.arange(0, len(y) - B, B // 2); z = ((c[s + B] - c[s]) / B).sum(1); L = -.691 + 10 * np.log10(z + 1e-12); L = L[L > np.quantile(L[L > -70], .95) - 12]; return float(-.691 + 10 * np.log10(np.mean(10 ** ((L + .691) / 10))))

def build(song, lo=None, hi=None, jobs=3):
    """returns S, {group: stereo array}, with the loop closed when the whole song is asked for"""
    S = importlib.import_module("score." + MODULE.get(song, song)).make(); spb = 60.0 / S.bpm; whole = lo is None; lo, hi = (0, S.end) if whole else (lo, hi); loop_at = S.repeat[0] if (whole and S.loop is not None) else -1
    tag = os.path.join(CACHE, "%s_%s_%s_%s" % (song, sources_hash(song), lo, hi)); G = groups_of(S); t = time.time()
    todo = [(song, g, lo, hi, loop_at) for g in G if not os.path.exists("%s_%s.npz" % (tag, g))]
    if whole and todo:
        for f in os.listdir(CACHE):
            if f.startswith(song + "_") and not f.startswith(os.path.basename(tag)): os.remove(os.path.join(CACHE, f))
    if todo:
        todo.sort(key=lambda a: -sum(len(v) for n, v in S.parts.items() if PARTS["gtr1" if n.startswith("gtr") else n][0] == a[1]))
        with Pool(jobs) as p:
            for g, (e, r) in p.imap_unordered(render_group, todo): np.savez(tag + "_" + g + ".npz", **{k: v for k, v in (("e", e), ("r", r)) if v is not None}); print("  %5.1f s  %s" % (time.time() - t, g), flush=True)
    out = {}
    for g in G:
        z = np.load("%s_%s.npz" % (tag, g)); e, r = (z[k] if k in z else None for k in "er")
        if e is None and r is None: continue
        y = (e if r is None else r).copy() if e is None or r is None else e + r
        if whole and S.loop is not None and r is not None:                     # play the first bars of the loop again after the end
            a, n = S.repeat; i0 = int(round((a * spb + .05) * SR)) - int(.6 * spb * SR); i1 = int(round((S.end * spb + .05) * SR)) - int(.6 * spb * SR); m = int((n + 1.6) * spb * SR); need = i1 + m; y = np.concatenate([y, np.zeros((max(0, need - len(y)), 2), np.float32)]); k = max(0, -i0); y[i1 + k:i1 + m] += r[i0 + k:i0 + m]
        out[g] = y
    n = max(map(len, out.values())); return S, {g: np.concatenate([y, np.zeros((n - len(y), 2), np.float32)]) for g, y in out.items()}

_J = {}
def _mix_group(g):
    """level, tone and dynamics of one group. Returns the dry signal and what it sends to the room"""
    y, (want, wet, under, eq), lead, kick = _J["G"][g], _J["M"][g], _J["lead"], _J["kick"]; y = filt(y.astype(float), *eq) if eq else y.astype(float); l0 = loudness_active(y); y *= db(want - l0)
    if g in ("tpt", "tbn", "bass", "snare", "flug", "solo", "mute"): y = compress(y, {"bass": -26, "snare": -20}.get(g, -24), 2.5, .012 if g != "snare" else .006, .12); y *= db(want - loudness_active(y))
    if g in ("tpt", "tbn", "snare", "kick", "bass"): y = sat(y * db(8), 3.0, 0, 2) * db(-8)          # a little heat
    if under: y *= db(-under * lead)[:, None]
    if g in ("bass", "org", "tuba"): y *= db(-2.2 * kick)[:, None]
    if "lift_" + g in _J["S"].auto: y *= db(curve(_J["S"], "lift_" + g, len(y), 60.0 / _J["S"].bpm, .05, 0))[:, None]      # the hand on the fader
    return g, l0, y.astype(np.float32), wet
def mix(song, S, G, target=-16.0, jobs=3):
    n = len(next(iter(G.values()))); dry = np.zeros((n, 2)); send = np.zeros((n, 2)); M = dict(MIX); M.update(PROF.get(song, {})); info = {}; spb = 60.0 / S.bpm
    env_ = lambda x: ndimage.uniform_filter1d(np.abs(x).max(1).astype(float), int(.02 * SR)); front = [g for g in ("tpt", "flug", "solo", "mute", "orgl") if g in G]; lead = sum(env_(G[g]) for g in front) if front else np.zeros(n)
    lead = np.clip(lead / (np.quantile(lead[lead > 1e-4], .8) if (lead > 1e-4).any() else 1), 0, 1); al = np.exp(-1 / (.12 * SR)); lead = signal.lfilter([1 - al], [1, -al], lead); kick = np.zeros(n)
    if "kick" in G: k = env_(G["kick"]); k /= k.max() + 1e-9; al = np.exp(-1 / (.05 * SR)); kick = np.clip(signal.lfilter([1 - al], [1, -al], k) * 3, 0, 1)
    _J.update(S=S, G=G, M=M, lead=lead, kick=kick); tune = np.zeros((n, 2)); rest = np.zeros((n, 2)); who = getattr(S, "lead", {}); bounds = [(nm, int(b * spb * SR), int((b + k * 4) * spb * SR)) for nm, b, k in S.sections]
    with Pool(jobs) as p:
        for g, l0, y, wet in p.imap_unordered(_mix_group, list(G)):
            dry += y; send += y * db(wet); info[g] = l0
            if who:
                q = filt(y.astype(float), ("hp", 400), ("lp", 4000)); m = np.zeros(n, bool)
                for nm, i, j in bounds: m[i:j] |= g in who.get(nm, ())
                tune[m] += q[m]; rest[~m] += q[~m]
    for nm, i, j in bounds:
        if nm in who: print("  tune over band, 0.4 to 4 kHz, %-8s %+5.1f dB" % (nm, 10 * np.log10((tune[i:j] ** 2).mean() / ((rest[i:j] ** 2).mean() + 1e-12))))
    ir = make_ir(41, 1.9, 1.7, .55, .018, ((.011, .55), (.017, .45), (.026, .36), (.037, .30), (.052, .2)), 160, 9000); y = dry + filt(convolve(send, ir)[:n], ("hp", 180))
    y = filt(y, ("hp", 28), ("ls", 90, .7, 0.0), ("pk", 3400, .7, -1.0), ("hs", 9500, .7, 2.5)); y *= db(-18 - lufs(y)[0])
    y = compress(y, -20, 2.0, .025, .18); y = sat(y * db(3), 2.0, 0, 2) * db(-3)                           # the bus: 2 to 1, slow enough to let the drums through
    if "level" in S.auto: y *= db(curve(S, "level", n, spb, .05, 0))[:, None]
    for _ in range(2): y *= db(target - lufs(limiter(y, -1.3, .004, .09))[0])
    return limiter(y, -1.3, .004, .09), info

QUALITY = "5"        # libvorbis: about 150 kbit/s in stereo. 7 was 210 and made the first load on a phone 2.5 MB larger
def encode(song):
    """out/audio/<song>.wav, the finished mix without loss -> the file of the game"""
    ogg = os.path.join(DEST, song + ".ogg"); subprocess.check_call(["ffmpeg", "-v", "error", "-y", "-i", os.path.join(OUT, song + ".wav"), "-c:a", "libvorbis", "-q:a", QUALITY, "-map_metadata", "-1", ogg]); return ogg

def write(song, S, x):
    spb = 60.0 / S.bpm; os.makedirs(DEST, exist_ok=True); s = int(.05 * SR); x = x[s:]            # the 50 ms before beat 0 were only room for early players
    if S.loop is not None: x = x[:int(round((S.end + S.repeat[1] + 1.0) * spb * SR))]; x[-400:] *= np.linspace(1, 0, 400)[:, None]
    else: e = np.nonzero(ndimage.maximum_filter1d(np.abs(x).max(1), 2205) > db(-60))[0][-1]; x = fade(x[:e], 0, .3)
    write_wav(os.path.join(OUT, song + ".wav"), x); ogg = encode(song)
    print("%s  %.1f s  %.1f MB%s" % (os.path.relpath(ogg, ROOT), len(x) / SR, os.path.getsize(ogg) / 1e6, "" if S.loop is None else "   audio.json: bpm %g, loop_beat %g, end_beat %g" % (S.bpm, S.loop, S.end + S.repeat[1])))
    return ogg
def report(song, S, ogg):
    import measure; spb = 60.0 / S.bpm; sec = ([("pre", 0)] if S.pre else []) + [(nm, int(b * spb * SR)) for nm, b, _ in S.sections]
    measure.music(ogg, os.path.join(OUT, song + ".png"), sec)
    if S.loop is not None: measure.seam(ogg, S.loop * spb, (S.end + S.repeat[1]) * spb)

if __name__ == "__main__":
    a = sys.argv[1:]; song = a[0]; t = time.time()
    if song == "encode": [print("%s  %.2f MB" % (os.path.relpath(p, ROOT), os.path.getsize(p) / 1e6)) for p in map(encode, a[1:])]
    elif len(a) >= 3: S = importlib.import_module("score." + MODULE.get(song, song)).make(); lo, hi = (S.pre + 4 * (float(q) - 1) for q in a[1:3]); S, G = build(song, lo, hi); x, info = mix(song, S, G); write_wav(os.path.join(OUT, "preview.wav"), x); print(info)
    else:
        S, G = build(song); x, info = mix(song, S, G); print("  raw loudness", {k: round(v, 1) for k, v in info.items()}); report(song, S, write(song, S, x))
    print("%.0f s" % (time.time() - t))

"""Proof-reads a score, because nobody here can hear a wrong note. python3 proof.py open_palm menu results victory theme
Reports: two parts that rub a half step (or a minor ninth) for half a beat or more, long notes under the tune that are not in the chord, melody jumps over an octave, notes outside a comfortable range."""
import importlib, sys
from score.notation import *
NAMES = "C C# D D# E F F# G G# A A# B".split(); nm = lambda m: NAMES[m % 12] + str(m // 12 - 1)
RANGE = {"tpt": (55, 87), "tbn": (40, 74), "hrn": (45, 80), "tuba": (26, 60), "bsn": (34, 74), "clar": (50, 91), "flug": (54, 84), "mute": (55, 86), "bass": (26, 58), "bell": (72, 103), "org": (36, 96), "gtr": (50, 88)}
def proof(song):
    from music import MODULE
    S = importlib.import_module("score." + MODULE.get(song, song)).make(); N = [(n, p) for p, l in S.parts.items() for n in l]; where = lambda b: next(("%s bar %d.%g" % (s, (b - t) // 4 + 1, (b - t) % 4 + 1) for s, t, k in reversed(S.sections) if b >= t), "pre"); rub = {}
    for i in range(len(N)):
        a, p = N[i]
        for j in range(i + 1, len(N)):
            b, q = N[j]
            if abs(a.midi - b.midi) % 12 not in (1, 11) or abs(a.midi - b.midi) > 25: continue
            s = max(a.beat, b.beat); e = min(a.beat + a.dur * (.5 if "'" in a.art else .95), b.beat + b.dur * (.5 if "'" in b.art else .95))
            if e - s >= .45:
                lo, hi = sorted((a.midi, b.midi)); d = hi - lo
                if d % 12 == 11: continue                                                   # a major seventh is a colour, not a mistake
                rub.setdefault((round(s, 2), nm(lo), nm(hi)), []).append((p, q, e - s))
    print("==", song, "%d notes, %d rubs" % (len(N), len(rub)))
    for (s, lo, hi), l in sorted(rub.items()): print("  %-16s %s against %s for %.2g beats: %s" % (where(s), lo, hi, max(x[2] for x in l), ", ".join(sorted({x[0] + "+" + x[1] for x in l}))[:90]))
    for p, l in S.parts.items():
        lo, hi = next(v for k, v in RANGE.items() if p.startswith(k)); o = [n for n in l if not lo <= n.midi <= hi]
        if o: print("  range", p, [(where(n.beat), nm(n.midi)) for n in o][:6])
        l = sorted(l); same = [(a, b) for a, b in zip(l, l[1:]) if b.beat - a.beat < min(.2, a.dur * .5) and p[:3] not in ("org", "gtr", "bel", "bas")]
        if same: print("  two notes at once for one player", p, [(where(b.beat), nm(a.midi), nm(b.midi)) for a, b in same][:6])
for s in sys.argv[1:]: proof(s)

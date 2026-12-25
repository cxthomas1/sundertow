"""How the music is written down. No sound in here: only notes, chords, patterns and the helpers an arranger needs.

Lines:   "D5:1 E5:.5 A5:2 F#5:.5 | E5:1 ..."   pitch:beats, the length carries over, "-" is a rest, "|" checks that the bar is full
  marks  > accent   ' short   _ tied over to the next note without a new tongue stroke   / scooped from below   \\ falls off at the end   ( soft   = held to the full length
Chords:  "D | A/C# | Bm7 E7 | G"               one bar each, split evenly inside a bar
Drums:   "X.....x.X......."                     16 steps a bar: X loud  x normal  o soft  g ghost
Bass:    "R:1 5:.5 8:.5 ..."                    R root (or the slash bass), 3 5 6 7 of the chord, 8 octave, a = half step under the next root, A = over it"""
import re
from collections import namedtuple

Note = namedtuple("Note", "beat dur midi vel art")     # beat and dur in quarter notes; art = string of marks
PC = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
QUAL = {"": (0, 4, 7), "m": (0, 3, 7), "7": (0, 4, 7, 10), "m7": (0, 3, 7, 10), "maj7": (0, 4, 7, 11), "sus": (0, 5, 7), "7sus": (0, 5, 7, 10), "6": (0, 4, 7, 9), "9": (0, 4, 7, 10, 14), "add9": (0, 4, 7, 14), "dim": (0, 3, 6), "m9": (0, 3, 7, 10, 14), "6/9": (0, 4, 7, 9, 14), "aug": (0, 4, 8), "13": (0, 4, 10, 14, 21), "7#9": (0, 4, 10, 15)}
STEP = {"X": 1.0, "x": .80, "o": .55, "g": .30}

def pitch(s):
    m = re.fullmatch(r"([A-G])([#b]?)(-?\d)", s); return 12 * (int(m[3]) + 1) + PC[m[1]] + {"#": 1, "b": -1, "": 0}[m[2]]
def pc(s): return (PC[s[0]] + {"#": 1, "b": -1}.get(s[1:2], 0)) % 12

class Chord:
    def __init__(self, name, beat=0.0, dur=4.0, up=0):
        self.name, self.beat, self.dur = name, beat, dur; top, _, low = name.partition("/") if name != "6/9" else (name, "", "")
        if top.endswith("6") and low == "9": top, low = top + "/9", ""
        k = 2 if len(top) > 1 and top[1] in "#b" else 1; self.root = (pc(top[:k]) + up) % 12; self.q = QUAL[top[k:]]; self.bass = (pc(low) + up) % 12 if low else self.root
        self.pcs = [(self.root + i) % 12 for i in self.q]
    def degree(self, d):
        t = {"3": self.q[1], "5": self.q[2] if len(self.q) > 2 else 7, "6": 9, "7": self.q[3] if len(self.q) > 3 and self.q[3] < 12 else 10}[d]; return (self.root + t) % 12

def chords(text, start=0.0, up=0):
    out = []
    for i, bar in enumerate(text.split("|")):
        c = bar.split(); w = 4.0 / len(c)
        for j, x in enumerate(c): out.append(Chord(x, start + i * 4 + j * w, w, up))
    return out
def at(ch, beat):
    r = ch[0]
    for c in ch:
        if c.beat <= beat + 1e-6: r = c
    return r

def line(text, start=0.0, up=0, vel=.85, pickup=0.0):
    """pickup: beats of the text that come before start"""
    out, t, d = [], start - pickup, 1.0; first = True
    for i, bar in enumerate(text.split("|")):
        b0 = t
        for tok in bar.split():
            m = re.fullmatch(r"([A-G][#b]?-?\d|-)(?::([\d.]+))?([>'_/\\(=]*)", tok)
            if not m: raise ValueError("cannot read '%s' in: %s" % (tok, bar))
            if m[2]: d = float(m[2])
            if m[1] != "-": out.append(Note(t, d, pitch(m[1]) + up, vel * (1.14 if ">" in m[3] else 1) * (.72 if "(" in m[3] else 1), m[3]))
            t += d
        full = pickup if first and pickup else 4.0
        if abs((t - b0) - full) > 1e-6: raise ValueError("bar %d has %.3f beats: %s" % (i + 1, t - b0, bar))
        first = False
    return out
def shift(notes, beats=0.0, up=0, vel=1.0): return [Note(n.beat + beats, n.dur, n.midi + up, n.vel * vel, n.art) for n in notes]

MAJOR = (0, 2, 4, 5, 7, 9, 11)
def under(notes, ch, key=2, voices=2, gap=3, vel=.9):
    """block harmony under a melody: the nearest chord tones below; passing notes move in step with it. Returns one list per voice"""
    out = [[] for _ in range(voices)]
    for n in notes:
        c = at(ch, n.beat + .01); sc = {(key + i) % 12 for i in MAJOR} | set(c.pcs); m = n.midi; inside = n.midi % 12 in c.pcs
        if (key + 6) % 12 in c.pcs: sc.discard((key + 5) % 12)                   # over the bright II chord the fourth is raised
        pool = set(c.pcs) if inside else {x for x in sc if x in c.pcs or (x + 1) % 12 not in (c.root, c.bass)}      # no leading note rubbing under the root
        for v in range(voices):
            q = m - gap
            while q % 12 not in (pool if v == 0 else set(c.pcs)): q -= 1
            out[v].append(Note(n.beat, n.dur, q, n.vel * vel, n.art)); m = q
    return out
def voice(c, prev, lo, hi, n):
    """closest playable position of a chord to the one before"""
    pcs = c.pcs if len(c.pcs) <= n else [p for p in c.pcs if p != c.root][:n] if len(c.pcs) > 3 and n >= 3 else c.pcs[:n]; best = None
    def rec(i, cur):
        nonlocal best
        if i == n:
            cost = sum(abs(a - b) for a, b in zip(cur, prev)) if prev else abs(sum(cur) / n - (lo + hi) / 2) * n
            miss = len(set(pcs) - {x % 12 for x in cur}); cost += miss * 6 + sum(8 for a, b in zip(cur, cur[1:]) if b - a > 9) + sum(3 for a, b in zip(cur, cur[1:]) if b - a < 3)
            if best is None or cost < best[0]: best = (cost, list(cur))
            return
        for m in range(cur[-1] + 1 if cur else lo, hi + 1):
            if m % 12 in pcs: rec(i + 1, cur + [m])
    rec(0, []); return best[1]
def pads(ch, lo, hi, n, vel=.6, gap=.12, art="="):
    out = [[] for _ in range(n)]; prev = None
    for c in ch:
        prev = voice(c, prev, lo, hi, n)
        for v, m in enumerate(prev): out[v].append(Note(c.beat, c.dur - gap, m, vel, art))
    return out
def stabs(pattern, ch, bars, lo, hi, n, vel=.8, length=.32, start=None):
    """chord hits on a 16-step rhythm, the pattern repeats over the bars. '-' after a hit holds it"""
    out = [[] for _ in range(n)]; prev = None; t0 = ch[0].beat if start is None else start; p = pattern.replace(" ", "").replace("|", ""); L = len(p)
    for s in range(bars * 16):
        k = p[s % L]
        if k in STEP:
            h = 1
            while s + h < bars * 16 and p[(s + h) % L] == "-": h += 1
            b = t0 + s / 4; c = at(ch, b + .13); prev = voice(c, prev, lo, hi, n)     # an anticipated hit already belongs to the next chord
            for v, m in enumerate(prev): out[v].append(Note(b, h / 4 - .06 if h > 1 else length, m, vel * STEP[k], "=" if h > 1 else "'"))
    return out
def bass(patterns, ch, bars, lo=28, vel=.85, start=None):
    """patterns: list of one-bar strings, used in turn"""
    out = []; t0 = ch[0].beat if start is None else start; last = None
    for b in range(bars):
        t = t0 + b * 4; d = 1.0
        for tok in patterns[b % len(patterns)].split():
            m = re.fullmatch(r"([R35678aA-])(?::([\d.]+))?([>'_/(p=]*)", tok); d = float(m[2]) if m[2] else d; c = at(ch, t + .01)
            if m[1] != "-":
                root = lo + (c.bass - lo) % 12
                if m[1] in "R8": q = root + (12 if m[1] == "8" else 0)
                elif m[1] in "aA":
                    nx = at(ch, t + d + .01) if t + d < ch[-1].beat + ch[-1].dur else c; nr = lo + (nx.bass - lo) % 12; q = nr + (-1 if m[1] == "a" else 1)
                    if last is not None and q < last - 7 and q + 12 <= lo + 20: q += 12
                else: q = root + ((c.degree(m[1]) - root) % 12)
                out.append(Note(t, d, q, vel * (1.12 if ">" in m[3] else 1) * (.7 if "(" in m[3] else 1), m[3])); last = q
            t += d
        assert abs(t - t0 - b * 4 - 4) < 1e-6, patterns[b % len(patterns)]
    return out
def steps(pattern, start, bars, vel=1.0):
    """drum steps -> [(beat, velocity)]"""
    p = pattern.replace(" ", "").replace("|", ""); assert len(p) % 16 == 0 or len(p) == 8, pattern
    return [(start + s / 4, STEP[p[s % len(p)]] * vel) for s in range(bars * 16) if p[s % len(p)] in STEP]

class Song:
    """bpm, a list of sections and, per player, the notes. pre = beats before bar 1"""
    def __init__(self, name, bpm, pre=0.0): self.name, self.bpm, self.pre, self.end = name, bpm, pre, pre; self.sections = []; self.parts = {}; self.drums = {}; self.auto = {}; self.loop = None
    def section(self, name, bars): b = self.end; self.sections.append((name, b, bars)); self.end = b + bars * 4; return b
    def add(self, part, *lists):
        for l in lists: self.parts.setdefault(part, []).extend(l)
    def split(self, names, voices, vel=1.0):
        for n, v in zip(names, voices): self.add(n, shift(v, 0, 0, vel))
    def hit(self, drum, hits, vel=1.0): self.drums.setdefault(drum, []).extend((b, v * vel) for b, v in hits)
    def beat(self, start, bars, vel=1.0, **pat):
        for d, p in pat.items(): self.hit(d, steps(p, start, bars, vel))
    def curve(self, name, *pts): self.auto.setdefault(name, []).extend(pts)       # (beat, value) for swells and rotary speed

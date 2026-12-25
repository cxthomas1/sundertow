"""Battle music for The Open Palm. 150 BPM: one beat is 24 frames. The clouds, the brass, and a giant hand that claps back.
pre (6 beats, READY) | intro 8 | A 16 | A2 16 | B 16 | bassoon 8 | build 8 | C 16 in E | turn 8, then back to A"""
from .notation import *
from . import theme as T, kit

def make():
    S = Song("open_palm", 150, pre=6.0); L = lambda t, b, up=0, v=.85, p=0.0: line(t, b, up, v, p)
    TPT, TBN = ("tpt2", "tpt3"), ("tbn1", "tbn2")
    WALK = ["R:1> 5:.5 8:.5' R:.5 8:.5' 5:.5 a:.5", "R:.75> R:.25( 8:.5' 5:.5 6:.5 5:.5 3:.5 a:.5"]
    DRIVE = ["R:.5> R:.5( 8:.5p 5:.5 R:.5> 8:.5p 7:.5 a:.5", "R:.75> R:.25( 8:.5p R:.5 5:.5> 6:.5 5:.5 A:.5"]

    # ---------------------------------------------------------------- READY: only a pulse, so that the signal can speak
    S.beat(0, 1, .55, h="x.o.x.o.x.o.x.o.", k="x.......x......."); S.beat(4, 1, .75, h="x.o.x.o.........", k="x.......", s=".gooxxXX")
    S.add("org", [Note(0, 5.4, 50, .45, "="), Note(0, 5.4, 57, .40, "="), Note(2, 3.4, 62, .40, "=")]); S.curve("org_swell", (0, .35), (5, 1.0))
    S.add("bass", [Note(0, 5.5, 38, .55, "=")])

    # ---------------------------------------------------------------- intro: the swagger
    i = S.section("intro", 8); ch = chords(" | ".join([T.CH_R] * 4), i); riff = L(T.RIFF, i, 0, .92)
    for r in range(4): S.add("tbn1", shift(riff, r * 8)); S.add("tbn2", shift(riff, r * 8, 0, .9)); S.add("tuba", shift(riff, r * 8, -12, .85)); S.add("bass", shift(riff, r * 8, -12 if min(n.midi for n in riff) - 12 >= 28 else 0, .9))
    kit.play(S, i, 8, "r1", {3: "f1", 7: "f4"}, (0, 4)); S.beat(i, 8, .9, cl="................|..........X.X..."); S.hit("timp:38", [(i, 1.0), (i + 16, .9)])
    S.split(("org1", "org2", "org3"), stabs("..x...x...x...x. | X--...x...X-----", ch, 8, 57, 71, 3, .8)); S.split(("gtr1", "gtr2", "gtr3"), stabs("..x...x...x...x.", ch, 8, 62, 76, 3, .7, .18))
    top = L("-:2 -:.5 A5:.5'> A5:.5' -:.5 | -:4 | -:2 -:.5 A5:.5'> B5:.5' -:.5 | -:3 E5:.5 G5:.5 | A5:2.5=> -:1.5 | -:2 C6:.5'> B5:.5' G5:.5' -:.5 | A5:2.5=> A5:.5'> B5:.5' -:.5 | C6:.5'> C6:.5' B5:.5' G5:.5' A5:1.5>/ A4:.5", i, 0, .9)
    S.add("tpt1", top[:-1]); S.split(("tpt2", "tpt3"), under(top[:-1], ch), .95); S.add("tpt1", top[-1:]); S.add("tpt2", top[-1:])

    # ---------------------------------------------------------------- A: the tune, plain, then in harmony
    a = S.section("A", 16); ch = chords(T.CH_1 + "|" + T.CH_2, a); tune = L(T.WHOLE, a, 0, .92, .5)[1:]; half = a + 32 - .75
    S.add("tpt1", tune); S.add("tpt2", [n for n in tune if n.beat < half]); lower = under(tune, ch)
    S.add("tpt2", [n for n in lower[0] if n.beat >= half]); S.add("tpt3", [n for n in lower[1] if n.beat >= half])
    S.split(TBN, [[n for n in v if n.beat < a + 28] for v in pads(ch, 50, 64, 2, .50)])                       # soft trombones under the first half
    S.split(TBN, stabs("X...............|......x.x.......|X...............|......x.x.......|X-----..x-----..|X-----..x-----..|..x..x....x..x..|X-..............", ch[9:], 8, 50, 66, 2, .85, start=a + 32))
    S.split(("hrn1", "hrn2"), [L("A4:3= B4:1 | C#5:2= -:2 | B4:3= C#5:1 | B4:2= -:2 | D5:2= B4:2 | A4:2= F#4:2 | B4:2= C#5:2 | D5:1.5= A4:.5' F#4:.5' -:1.5", a + 32, -0, .62), L("F#4:3= G4:1 | A4:2= -:2 | F#4:3= F#4:1 | G#4:2= -:2 | B4:2= G4:2 | F#4:2= D4:2 | G4:2= G4:2 | F#4:1.5= F#4:.5' D4:.5' -:1.5", a + 32, 0, .58)])
    kit.play(S, a, 16, "a1", {7: "f1", 15: "f2"}, (0, 8)); S.beat(a, 6, 1, cl=T.CLAPS); S.beat(a + 32, 6, 1, cl=T.CLAPS)
    S.add("bass", bass(WALK, ch, 16)); S.split(("org1", "org2", "org3"), stabs("..x...x...x...x.", ch, 16, 57, 72, 3, .70, .22)); S.split(("gtr1", "gtr2", "gtr3"), stabs("..x..xx...x..x..|..x...x...x.x.x.", ch, 16, 62, 76, 3, .62, .16))
    S.add("tuba", bass(["R:1.5' 5:.5' R:1' 5:1'"], ch[9:], 8, 26, .55, a + 32)); S.beat(a + 32, 7, .8, tb="....x.......x...")
    S.hit("timp:38", [(a, .7), (a + 60, .9), (a + 61, .6)]); S.hit("timp:45", [(a + 60.5, .6)])

    # ---------------------------------------------------------------- A2: trombones take it, trumpets answer from above; second half all together
    b = S.section("A2", 16); ch = chords(T.CH_1 + "|" + T.CH_2, b); tune = L("A4:.5 | " + T.SECOND.replace(T.CLOSE, T.OPEN) + " | " + T.SECOND, b, 0, .95, .5); low = shift([n for n in tune if n.beat < b + 31.4], 0, -12)
    S.add("tbn1", low); S.add("tbn2", low); S.add("hrn1", shift(low, 0, 0, .8)); S.add("hrn2", shift(low, 0, 0, .7))
    ans = L("-:4 | -:2 A5:.5'> A5:.5'> -:.5 E5:.5 | -:4 | -:2 B5:.5'> B5:.5'> -:1 | D6:.5'> -:1 B5:.5'> -:2 | A5:.5'> -:1 F#5:.5'> -:.5 D5:.5 F#5:.5 A5:.5 | B5:2=> G5:1 B5:1 | A5:.5'> A5:.5' G#5:.5' A5:.5'/ -:1.5 A4:.5", b, 0, .88)
    S.add("tpt1", ans); S.split(TPT, under(ans[:-1], ch), .95); S.add("tpt2", ans[-1:])
    hi = [n for n in tune if n.beat >= b + 32 - .1]; S.add("tpt1", hi); S.split(TPT, under(hi, ch), 1.0)
    S.split(TBN, stabs("X..x..x...X.....|..x...x...x.X...|X..x..x...X.....|..x...x...x.X...|X-----X-----X---|X-----X-----X---|X..X..X..X..X...|X-.....X.X......", ch[9:], 8, 50, 67, 2, .9, start=b + 32))
    S.split(("hrn1", "hrn2"), [L("F#4:1 A4:1 D5:2= | C#5:3= B4:.5 A4:.5 | B4:1 D5:1 F#5:2= | E5:3= D5:.5 C#5:.5 | B4:2= D5:2 | F#5:2= D5:2 | B4:1 D5:1 C#5:1 E5:1 | D5:3= -:1", b + 32, 0, .74), L("F#4:1 A4:1 D5:2= | C#5:3= B4:.5 A4:.5 | B4:1 D5:1 F#5:2= | E5:3= D5:.5 C#5:.5 | B4:2= D5:2 | F#5:2= D5:2 | B4:1 D5:1 C#5:1 E5:1 | D5:3= -:1", b + 32, -12, .6)])
    kit.play(S, b, 8, "a2", {7: "f3"}, (0,)); kit.play(S, b + 32, 8, "a3", {7: "f2"}, (0, 4)); S.beat(b, 6, 1, cl=T.CLAPS); S.beat(b + 32, 6, 1, cl=T.CLAPS)
    S.add("bass", bass(DRIVE, ch, 16, 28, .9)); S.split(("org1", "org2", "org3"), stabs("X--x--X---x-x...", ch, 16, 57, 72, 3, .72)); S.split(("gtr1", "gtr2", "gtr3"), stabs("..x...x...x...x.", ch, 16, 62, 76, 3, .62, .16))
    S.add("bell", [n for n in L("D6:.5 E6:.5 A6:3 | -:4 | D6:.5 E6:.5 B6:3 | -:4 | -:4 | -:4 | -:4 | D6:.5 F#6:.5 A6:.5 D7:2.5", b + 32, 0, .5)]); S.add("tuba", bass(["R:1' 5:1' R:1' 5:1'"], ch[9:], 8, 26, .6, b + 32)); S.hit("timp:38", [(b + 60, .9)]); S.hit("timp:45", [(b, .7), (b + 32, .7)])

    # ---------------------------------------------------------------- B: the second tune, half time, organ out front
    c = S.section("B", 16); ch = chords(T.CH_S1 + "|" + T.CH_S2, c); s1 = L(T.SONG, c, 0, .80); s2 = L(T.SONG_2, c + 32, 0, .88)
    S.add("orgl", s1); S.add("flug1", s1); S.add("clar", shift(s1, 0, 0, .7))
    S.add("hrn1", [n if n.midi < 81 else n._replace(midi=n.midi - 12) for n in s2]); S.add("tbn1", shift(s2, 0, -12, .85)); S.add("tpt1", [n for n in shift(s2, 0, 0, .95) if n.beat >= c + 48]); v = under(s2, ch); S.add("hrn2", v[0]); S.split(TPT, [[n for n in q if n.beat >= c + 48] for q in v], .9)
    S.curve("org_fast", (0, 0), (c - 1, 0), (c + 6, 1), (c + 28, 1), (c + 30, 0)); S.curve("org_swell", (c, .8), (c + 14, 1.0), (c + 16, .8), (c + 30, 1.1), (c + 62, 1.1))
    S.split(("org1", "org2", "org3"), pads(ch, 54, 69, 3, .62)); S.split(("flug2", "flug3"), pads(ch[8:12], 57, 69, 2, .42))
    ans = L("-:4 | -:4 | -:2 D5:.5' G5:.5' B5:.5' -:.5 | -:4 | -:4 | -:4 | -:2 G5:.5' F#5:.5' E5:.5' -:.5 | -:1 A#4:.5' C#5:.5' E5:.5' F#5:.5'> -:1", c, 0, .7); S.add("mute1", ans); S.add("mute2", under(ans, ch, voices=1)[0])
    kit.play(S, c, 8, "h1", {7: "f5"}, (0,), .9); kit.play(S, c + 32, 7, "h2", {}, (0, 4), .95); S.beat(c + 60, 1, 1, k="X...X...X...X...", s="xoxoxxoxxxxxXXXX", t3="X.......X......."); S.beat(c + 32, 7, .8, cl="........X.......")
    S.add("bass", bass(["R:2.5> R:.5( 5:.5 8:.5p", "R:1.5> 8:.5p 5:1 3:.5 a:.5"], ch, 15)); S.add("bass", L("A1:.5'> -:.5 A1:.5' -:.5 A1:.5'> B1:.5 C#2:.5 C#2:.5", c + 60, 0, .95)); S.split(("gtr1", "gtr2", "gtr3"), stabs("....x.......x...|....x.....x.x...", ch, 14, 62, 76, 3, .5, .14))
    S.hit("timp:45", [(c + 56 + k / 2, .45 + .06 * k) for k in range(8)]); S.add("tuba", pads([Chord(x.name, x.beat, x.dur) for x in ch[8:14]], 31, 43, 1, .6)[0])

    # ---------------------------------------------------------------- the bassoon tells a joke; the hands get it before the tuba does
    d = S.section("bassoon", 8); ch = chords("D | D | G | D | E7 | A7 | Em7 A7 | D", d)
    S.add("bsn", L("D3:.5'> -:.5 E3:.5' -:.5 A3:.5' G#3:.5' A3:1 | -:1 F#3:.5' E3:.5' D3:1 -:1 | D3:.5'> -:.5 E3:.5' -:.5 B3:.5' A#3:.5' B3:1 | -:1 A3:.5' F#3:.5' D3:1 -:1 | G#3:.5'> -:.5 B3:.5' -:.5 D4:.5' C#4:.5' D4:1 | -:1 C#4:.5' B3:.5' A3:1/ -:1 | E3:.5' F#3:.5' G3:.5' G#3:.5' A3:.5' A#3:.5' B3:.5' C#4:.5' | D4:.5'> -:3.5", d, 0, .9))
    S.add("clar", L("-:4 | -:4 | -:4 | -:4 | -:4 | -:4 | -:2 C#5:.5' D5:.5' E5:.5' G5:.5' | F#5:.5'> -:3.5", d, 0, .75))
    S.add("tuba", L("D2:.5' -:.5 A1:.5' -:.5 D2:.5' -:.5 A1:.5' -:.5 | D2:.5' -:2.5 D2:.5' A1:.5'\\ | G1:.5' -:.5 D2:.5' -:.5 G1:.5' -:.5 D2:.5' -:.5 | D2:.5' -:2.5 D2:.5' A1:.5'\\ | E2:.5' -:.5 B1:.5' -:.5 E2:.5' -:.5 B1:.5' -:.5 | A1:.5' -:2.5 E2:.5' A1:.5'\\ | E2:1' G2:1' A2:1' A1:1' | D2:.5'> -:2.5 -:.5 D1:.5\\>", d, 0, .9))
    S.add("mute1", L("-:4 | -:4 | -:4 | -:2 F#5:.5'/ A5:.5'> -:1 | -:4 | -:2 G5:.5'/ C#6:.5'> -:1 | -:4 | A5:.5'> -:3.5", d, 0, .75)); S.beat(d, 6, .95, cl="................|..........X.X...")
    kit.play(S, d, 7, "b1", {}, (), .9); S.beat(d, 7, .8, sn="....x.......x..."); S.beat(d + 28, 1, 1, k="X...............", S="X...............", cl="....X.X.........", bh="..........x.....", bk="............x...")
    S.split(("gtr1", "gtr2", "gtr3"), stabs("....x.......x...", ch, 7, 62, 76, 3, .5, .12)); S.add("bass", bass(["R:1' 5:1' R:1' 5:1'"], ch, 7, 28, .55))

    # ---------------------------------------------------------------- build: the call climbs until the ground tilts up a whole tone
    e = S.section("build", 8); ch = chords("G | G | A | A | Bm7 | Bm7 | B7sus | B7", e)
    climb = "D4:.5' G4:.5' A4:1' D5:1.5>= -:.5 | -:2 D5:.5'> D5:.5'> -:1 | E4:.5' A4:.5' B4:1' E5:1.5>= -:.5 | -:2 E5:.5'> E5:.5'> -:1 | F#4:.5' B4:.5' C#5:1' F#5:1.5>= -:.5 | F#4:.5' B4:.5' C#5:1' F#5:1>= A5:.5'> F#5:.5' | E5:1.5>= F#5:.5 A5:2= | B5:3=> -:.5 B4:.5"
    up = L(climb, e, 0, .86); S.add("hrn1", [n if n.midi < 81 else n._replace(midi=n.midi - 12) for n in up]); S.add("tpt1", [n for n in shift(up, 0, 0, 1.05) if n.beat >= e + 16]); v = under(up[:-1], ch); S.add("hrn2", v[0]); S.split(TPT, [[n for n in q if n.beat >= e + 16] for q in v]); S.add("tpt2", up[-1:])
    S.split(TBN, pads(ch, 47, 62, 2, .60)); S.split(("org1", "org2", "org3"), pads(ch, 57, 73, 3, .66)); S.add("orgl", [Note(e + 24 + k * .25, .27, m, .7, "") for k, m in enumerate([59, 61, 63, 64, 66, 68, 69, 71] + [71, 73, 75, 76, 78, 80, 81, 83])]); S.add("orgl", [Note(e + 28, 3.5, 83, .8, "="), Note(e + 28, 3.5, 78, .7, "=")])
    S.curve("org_swell", (e, .55), (e + 30, 1.25), (e + 32, .95)); S.curve("org_fast", (e, 0), (e + 14, 0), (e + 20, 1), (e + 31, 1), (e + 34, 0)); S.add("bass", bass(["R:.5> R:.5 R:.5 R:.5 R:.5 R:.5 R:.5 R:.5"], ch, 8, 28, .74)); S.add("tuba", bass(["R:3=> -:1"], ch, 8, 28, .7))
    S.beat(e, 4, .62, s="o.o.o.o.o.o.o.o.", k="X.......x.......", cl="..........X.X..."); S.beat(e + 16, 2, .75, s="x.x.x.x.x.x.x.x.", k="X...x...X...x...", cl="....x.......x..."); S.beat(e + 24, 1, .85, s="xoxoxoxoxoxoxoxo", k="X...X...X...X...", cl="x...x...x...x..."); S.beat(e + 28, 1, 1, s="xxxxxxxxXXXX....", t1="............XX..", t3="..............XX", k="X...X...X.......", cl="x...x...x...x...")
    S.beat(e, 7, .7, sh="o.x.o.x.o.x.o.xo"); S.hit("timp:47", [(e + 24 + k / 4, .35 + .035 * k) for k in range(16)]); S.hit("c", [(e, .8), (e + 16, .7)]); S.hit("swell", [(e + 24, 1.0)])

    # ---------------------------------------------------------------- C: everything, a tone higher
    f = S.section("C", 16); up = 2; ch = chords(T.CH_1 + "|" + T.CH_2, f, up); tune = L(T.WHOLE, f, up, .98, .5)[1:]; v = under(tune, ch, T.KEY + up)
    S.add("tpt1", tune); S.split(TPT, v); S.add("tbn1", [n for n in shift(tune, 0, -12, .9) if n.beat < f + 32 - .6])
    S.add("tbn2", [n for n in stabs("X..x..x...X.....|..x...x...x.X...", ch, 16, 47, 60, 1, .9)[0] if n.beat < f + 60]); S.add("tbn1", [n for n in stabs("X-----X-----X---", ch[9:], 8, 54, 66, 1, .85, start=f + 32)[0] if n.beat < f + 60])
    cl = L("F#4:1 A4:1 D5:2= | C#5:3= B4:.5 A4:.5 | B4:1 D5:1 F#5:2= | E5:3= D5:.5 C#5:.5 | D5:2= B4:2 | A4:2= D5:2 | G4:1 B4:1 E5:2= | D5:2= C#5:.5 B4:.5 C#5:.5 E5:.5 | F#5:2=> A4:1 D5:1 | C#5:3= B4:.5 A4:.5 | F#5:2=> B4:1 D5:1 | E5:3= D5:.5 C#5:.5 | D5:1 E5:1 G5:2= | F#5:2= D5:2 | G5:1 E5:1 C#5:1 E5:1 | D5:3= -:1", f, up, .80); S.add("hrn1", cl); S.add("hrn2", shift(cl, 0, 0, .9))
    kit.play(S, f, 16, "c1", {7: "f3", 15: "stop"}, (0, 4, 8, 12)); S.beat(f, 6, 1, cl=T.CLAPS); S.beat(f + 32, 6, 1, cl=T.CLAPS); S.beat(f, 14, .75, cl="....x.......x...")
    S.add("bass", bass(DRIVE, ch, 15, 28, .95)); S.add("bass", L("E2:.5'> -:1 E2:.5'> -:1 F#2:.5 G#2:.5", f + 60, 0, 1.0)); S.add("tuba", bass(["R:1' 5:1' R:1' 5:1'"], ch, 15, 28, .72)); S.split(("org1", "org2", "org3"), stabs("X-----x---x-x---", ch, 16, 57, 74, 3, .85)); S.split(("gtr1", "gtr2", "gtr3"), stabs("..x...x...x...x.", ch, 15, 62, 78, 3, .6, .16))
    S.curve("org_fast", (f + 44, 0), (f + 52, 1), (f + 62, 1), (f + 66, 0)); S.add("bell", shift([n for n in tune if n.dur >= .5 and n.beat >= f + 31.4], 0, 12, .5)); S.hit("timp:40", [(f, 1.0), (f + 32, 1.0), (f + 60, 1.0), (f + 61.5, 1.0)]); S.hit("timp:47", [(f + 30, .5), (f + 30.5, .6), (f + 31, .7), (f + 31.5, .8)])

    # ---------------------------------------------------------------- turn: the swagger in E, then down the stairs to D
    g = S.section("turn", 8); ch = chords("E | D A | E | D A | G | G | A7sus | A7", g); r2 = L(T.RIFF, g, 2, .95)
    for k in (0, 8): S.add("tbn1", shift(r2, k)); S.add("tbn2", shift(r2, k, 0, .9)); S.add("tuba", shift(r2, k, -12, .85)); S.add("bass", shift(r2, k, -12, .95)); S.add("hrn1", shift(r2, k, 0, .7))
    kit.play(S, g, 8, "r1", {3: "f1", 7: "f4"}, (0, 4)); S.beat(g, 6, 1, cl="................|..........X.X..."); S.split(("org1", "org2", "org3"), stabs("..x...x...x...x.", ch, 4, 57, 72, 3, .75)); S.split(("org1", "org2", "org3"), pads(ch[6:], 57, 72, 3, .7)); S.split(("gtr1", "gtr2", "gtr3"), stabs("..x...x...x...x.", ch, 7, 62, 76, 3, .6, .16))
    tp = L("-:2 -:.5 B5:.5'> B5:.5' -:.5 | -:4 | -:2 -:.5 B5:.5'> C#6:.5' -:.5 | -:3 F#5:.5 A5:.5 | B5:2=> A5:.5' G5:.5' A5:.5' B5:.5' | D6:1.5>= B5:.5 G5:2= | E5:1>= D5:.5' E5:.5' G5:1>= A5:.5' G5:.5' | A5:1.5>= G5:.5' E5:.5' C#5:.5' -:.5 A4:.5", g, 0, .92); S.add("tpt1", tp); S.split(TPT, under(tp[:-1], ch), .95); S.add("tpt2", tp[-1:])
    S.split(TBN, stabs("X-----..x-----..", ch[6:], 2, 50, 64, 2, .8, start=g + 16)); S.split(TBN, stabs("X-....X-..X-....|X-----X...X.....", ch[8:], 2, 50, 66, 2, .9, start=g + 24)); S.add("bass", bass(["R:.75> R:.25( 8:.5p R:.5 5:.5> 6:.5 5:.5 a:.5"], ch[6:], 4, 28, .92, g + 16)); S.hit("timp:45", [(g + 24, .8), (g + 26, .7), (g + 30, .8), (g + 30.5, .8), (g + 31, .9)])
    S.lead = {"intro": ("tbn", "tuba"), "A": ("tpt",), "A2": ("tpt", "tbn"), "B": ("orgl", "flug", "hrn", "tpt", "tbn"), "bassoon": ("solo",), "build": ("hrn", "tpt", "orgl"), "C": ("tpt",), "turn": ("tbn", "tuba", "tpt")}
    S.curve("lift_tpt", (0, 0), (e - 1, 0), (e, 1.5), (f, 2.2), (g - 1, 2.2), (g, 0)); S.curve("lift_tbn", (0, 1.2), (a - 1, 1.2), (a, 0), (f - 1, 0), (f, -1), (g - 1, -1), (g, 0)); S.curve("lift_org", (0, -1), (a, 0), (f - 1, 0), (f, -2), (g - 1, -2), (g, 0)); S.curve("lift_hrn", (0, 0), (e - 1, 0), (e, 2), (f - 1, 2), (f, -1), (g, -1)); S.curve("level", (0, 0), (a - 1, 0), (a, -.8), (a + 31, -.8), (a + 32, -.2), (b, 0), (c - .5, 0), (c, -1.2), (c + 31, -1.0), (c + 33, 0), (d, -.5), (e, -1.0), (e + 30, .4), (f, .9), (g - 1, .9), (g, .2), (S.end - 1, 0), (S.end, -.8))
    S.loop = a + 8                                          # after two repeated bars of A every tail of the turn is gone
    S.repeat = (a, 8)
    return S

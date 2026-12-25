"""Results, 120 BPM: four bars of triumph (the call, straight up), then 16 bars of strut that repeat while people read their numbers."""
from .notation import *
from . import theme as T, kit

def sting(S, b, up=0, v=1.0):
    """the call, twice as proud: 5 1 2 5, then up to the top"""
    L = lambda t, u=0, k=.95: line(t, b, up + u, k * v); ch = chords("D | Bm7 G | A | D", b, up)
    top = L("A4:.5'> D5:.5'> E5:.5'> A5:2.5=> | B5:1> A5:.5' B5:.5' D6:2=> | C#6:1.5> B5:.5' C#6:.5' A5:.5' B5:.5' C#6:.5' | D6:3.5=> -:.5")
    S.add("tpt1", top); S.split(("tpt2", "tpt3"), under(top, ch, T.KEY + up)); S.add("tbn1", L("A3:.5'> D4:.5'> E4:.5'> F#4:2.5=> | F#4:2= G4:2= | E4:2= E4:2= | F#4:3.5=> -:.5")); S.add("tbn2", L("A3:.5'> A3:.5'> A3:.5'> D4:2.5=> | D4:2= B3:2= | A3:2= G3:2= | A3:3.5=> -:.5"))
    S.add("hrn1", L("-:1.5 D5:.5 F#5:1 A4:1 | D5:2= G4:.5 A4:.5 B4:.5 C#5:.5 | E5:2= G5:2= | F#5:.5' F#5:.5' F#5:.5' F#5:2= -:.5", 0, .75)); S.add("tuba", L("D2:.5'> -:.5 D2:.5' D2:2= -:.5 | B1:2 G1:2 | A1:1 A1:1 A1:.5 B1:.5 C#2:1 | D2:.5'> D2:.5' D2:.5' D2:2=> -:.5")); S.add("bass", L("D2:.5'> -:.5 D2:.5' D2:2.5= | B1:2 G1:2 | A1:1 A1:1 A1:.5 B1:.5 C#2:1 | D2:.5'> D2:.5' D2:.5' D2:2.5=>"))
    S.split(("org1", "org2", "org3"), pads(ch, 57, 74, 3, .7)); S.hit("c", [(b, 1), (b + 12, 1), (b + 13.5, .9)]); S.hit("timp:%d" % (38 + up), [(b, 1), (b + 1.5, .8), (b + 12, 1), (b + 12.5, .7), (b + 13, .8), (b + 13.5, 1)]); S.hit("timp:%d" % (45 + up), [(b + 8 + k * .25, .4 + .035 * k) for k in range(16)])
    S.beat(b, 2, 1, k="X.....X.........|X.......X.......", s="........xoxxX.X.|....X.......X.xx"); S.beat(b + 8, 1, 1, k="X...X...X...X...", s="oooxoxxxxxxxXXXX", cl="x...x...x...x..."); S.beat(b + 12, 1, 1, k="X.x.x.X.........", s="X.X.X.X........."); S.add("bell", L("-:4 | -:4 | -:4 | D6:.5 F#6:.5 A6:.5 D7:2.5", 0, .7))

def make():
    S = Song("results", 120); b = S.section("fanfare", 4); sting(S, b); L = lambda t, b, up=0, v=.8, p=0.0: line(t, b, up, v, p)
    a = S.section("strut", 16); ch = chords(" | ".join([T.CH_R] * 2 + ["G | D/F# | Em7 | Asus A"] + [T.CH_R] * 2 + ["G | D/F# | Em7 A7 | D"]), a); low = L("D3:.5'> D3:.5' -:.5 F#3:.5' G3:.5 A3:.5> -:1 | C4:.5> B3:.5' A3:.5 G3:.5' A3:1> -:1", a, 0, .78)
    for k in (0, 8, 32, 40): S.add("tbn1", shift(low, k)); S.add("tuba", shift(low, k, -12, .85)); S.add("bass", shift(low, k, -12, .85))
    S.add("tbn1", pads([c for c in ch if a + 16 <= c.beat < a + 32], 50, 62, 1, .6)[0]); S.add("bass", bass(["R:1.5> 5:.5 8:1' 5:.5 a:.5"], [c for c in ch if a + 16 <= c.beat < a + 32], 4, 28, .8)); S.add("bass", bass(["R:1.5> 5:.5 8:1' 5:.5 a:.5"], [c for c in ch if c.beat >= a + 48], 4, 28, .8))
    S.add("flug1", L("-:4 | -:3.5 A4:.5 | D5:1> E5:.5 A5:1.5 -:1 | -:3.5 A5:.5 | " + T.HILL + " | " + T.OPEN, a, 0, .8)); S.add("tpt1", L("-:4 | -:3.5 A4:.5 | D5:1> E5:.5 A5:1.5 -:1 | -:3.5 A5:.5 | " + T.HILL + " | " + T.CLOSE, a + 32, 0, .82)); S.add("clar", L("-:4 | -:2 G5:.5' E5:.5' -:1 | -:4 | -:2 G5:.5' A5:.5' -:1 | -:4 | -:4 | -:4 | -:4 | -:4 | -:2 G5:.5' E5:.5' -:1 | -:4 | -:2 G5:.5' A5:.5' -:1", a, 0, .6))
    S.split(("org1", "org2", "org3"), stabs("..x...x...x...x.|X---..x...x.x...", ch, 16, 57, 72, 3, .62, .22)); S.split(("gtr1", "gtr2", "gtr3"), stabs("..x...x...x...x.", ch, 16, 62, 76, 3, .5, .14)); S.split(("hrn1", "hrn2"), pads([c for c in ch if a + 48 <= c.beat], 55, 69, 2, .5))
    kit.play(S, a, 16, "r1", {7: "f1", 15: "f2"}, (0, 8), .85); S.beat(a, 15, .85, cl="....X.......X...|....X.......X.x."); S.beat(a, 16, .6, tb="....x..o....x..o"); S.hit("timp:38", [(a, .9)])
    S.lead = {"fanfare": ("tpt",), "strut": ("tbn", "tuba", "flug", "tpt")}; S.loop = a + 8; S.curve("lift_tpt", (0, 1.8), (a - 1, 1.8), (a, 0)); S.curve("lift_tbn", (0, -1), (a - 1, -1), (a, 0)); S.repeat = (a, 8); S.curve("level", (0, -.8), (15, -.8), (17, -.6), (S.end, -.6))
    return S

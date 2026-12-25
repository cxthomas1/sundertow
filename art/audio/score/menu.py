"""Menu music, 120 BPM (one beat = 30 frames, for menu animation). The theme on a sunny terrace: snaps, muted trumpet, flute stops, a tuba in slippers.
vamp 4 | tune 16 | second tune 8 | bells 4 | tune 8, back to the start"""
from .notation import *
from . import theme as T, kit

def make():
    S = Song("menu", 120); L = lambda t, b, up=0, v=.7, p=0.0: line(t, b, up, v, p); VAMP = "D6/9 | G/D | D6/9 | Asus A"
    SOFT = ["R:1.5 5:.5 8:1' 5:.5 a:.5", "R:1.5 5:.5 6:.5 5:.5 3:.5 a:.5"]
    def rhythm(b, bars, crash=False, tamb=False, v=1.0):
        S.beat(b, bars, .55 * v, k="X.....x...x.....|X.....x.........", h="x.o.x.o.x.o.x.oo"); S.beat(b, bars, .60 * v, x="....x.......x...|....x.......x..o", sn="....X.......X..."); S.beat(b, bars, .5 * v, sh="o.x.o.x.o.x.o.x.")
        if tamb: S.beat(b, bars, .5, tb="....x.......x...")
    # ---- vamp
    v = S.section("vamp", 4); ch = chords(VAMP, v); rhythm(v, 4); S.add("bass", bass(SOFT, ch, 4, 28, .62)); S.split(("org1", "org2", "org3"), stabs("X-----..x---....", ch, 4, 57, 71, 3, .5))
    S.add("bell", L("A5:.5 D6:.5 E6:.5 A6:2.5 | -:4 | A5:.5 D6:.5 E6:.5 B6:2.5 | A6:1 G6:1 E6:2", v, 0, .5)); S.add("mute1", L("-:4 | -:2 A5:.5' A5:.5' -:1 | -:4 | -:2 A5:.5'/ B5:.5' -:.5 A4:.5", v, 0, .6))
    # ---- the tune
    a = S.section("tune", 16); ch = chords(T.CH_1 + "|" + T.CH_2, a); tune = L(T.WHOLE, a, 0, .72, .5)[1:]; first = [n for n in tune if n.beat < a + 31.4]; second = [n for n in tune if n.beat >= a + 31.4]
    S.add("mute1", first); S.add("flug1", second); S.add("clar", shift(second, 0, 0, .7)); S.add("flug2", under(second, ch, voices=1)[0])
    S.add("clar", L("-:4 | -:2 E5:.5' A5:.5' -:1 | -:4 | -:2 E5:.5' G#5:.5' B5:.5' -:.5 | -:4 | -:4 | -:4 | -:2 C#5:.5 B4:.5 A4:1", a, 0, .5))
    S.split(("hrn1", "hrn2"), pads(ch, 50, 64, 2, .42)); rhythm(a, 16); S.beat(a, 6, .75, cl=T.CLAPS); S.beat(a + 32, 6, .8, cl=T.CLAPS); S.beat(a + 32, 8, .5, tb="....x.......x...")
    S.add("bass", bass(SOFT, ch, 16, 28, .66)); S.split(("org1", "org2", "org3"), stabs("..x...x...x...x.|..x...x---..x...", ch, 16, 57, 71, 3, .46, .2)); S.add("tuba", L("-:4 | -:3 E2:.5' A1:.5' | -:4 | -:3 B1:.5' E2:.5' | -:4 | -:4 | -:4 | -:4 | -:4 | -:3 E2:.5' A1:.5' | -:4 | -:3 B1:.5' E2:.5' | -:4 | -:4 | -:4 | -:2 A1:.5' D2:.5'\\ -:1", a, 0, .7))
    # ---- second tune, flute stops
    b = S.section("song", 8); ch = chords(T.CH_S1.replace("F#7", "F#7"), b); s1 = L(T.SONG, b, 0, .66); S.add("orgl", s1); S.add("flug1", shift(s1, 0, 0, .75)); S.split(("hrn1", "hrn2"), pads(ch, 50, 64, 2, .45)); S.split(("org1", "org2", "org3"), pads(ch, 57, 71, 3, .42))
    S.beat(b, 8, .5, k="X.........x.....", x="........x.......", h="x...o...x...o...", sh="o.x.o.x.o.x.o.x."); S.beat(b, 8, .55, sn="........X......."); S.add("bass", bass(["R:2.5 5:.5 8:1", "R:1.5 8:.5 5:1 3:.5 a:.5"], ch, 8, 28, .66)); S.add("bell", L("-:4 | -:2 B5:.5 D6:.5 G6:1 | -:4 | -:2 A5:.5 C#6:.5 E6:1 | -:4 | -:2 D6:.5 F#6:.5 B6:1 | -:4 | -:1 C#6:.5 E6:.5 A#6:2", b, 0, .45))
    # ---- bells and tuba
    c = S.section("bells", 4); ch = chords("G | D/F# | Em7 | Asus A", c); S.add("bell", L("G5:.5 B5:.5 D6:.5 A6:.5 G6:1 D6:1 | F#5:.5 A5:.5 D6:.5 E6:.5 A6:2 | E5:.5 G5:.5 B5:.5 D6:.5 G6:1 F#6:1 | E6:1 D6:1 C#6:2", c, 0, .55)); S.split(("org1", "org2", "org3"), pads(ch, 57, 71, 3, .42))
    S.add("tuba", L("G2:.5' -:.5 D2:.5' -:.5 G2:.5' D2:.5' -:1 | F#2:.5' -:.5 A1:.5' -:.5 D2:1 -:1 | E2:.5' -:.5 B1:.5' -:.5 E2:.5' B1:.5' -:1 | A1:.5' -:.5 E2:.5' -:.5 A1:1 -:1", c, 0, .7)); S.beat(c, 4, .55, sn="....X.......X...", sh="o.x.o.x.o.x.o.x.", x="....x.......x..."); S.beat(c + 12, 1, .6, s="........g.oox.x."); S.add("bass", bass(["R:3= -:1"], ch, 4, 28, .5)); S.add("mute1", [Note(c + 15.5, .5, 69, .66, "")])
    # ---- the tune once more, a little fuller
    d = S.section("tune2", 8); ch = chords(T.CH_2.replace("Em7 A7 | D", "Em7 A7 | D A"), d); t2 = L(T.SECOND, d, 0, .78); S.add("mute1", t2); S.add("flug1", shift(t2, 0, -12, .8)); S.split(("mute2",), under(t2, ch, voices=1)); S.split(("hrn1", "hrn2"), pads(ch, 50, 64, 2, .46)); rhythm(d, 8, tamb=True, v=1.1); S.beat(d, 6, .8, cl=T.CLAPS)
    S.add("bass", bass(SOFT, ch, 8, 28, .70)); S.split(("org1", "org2", "org3"), stabs("..x...x...x...x.", ch, 8, 57, 71, 3, .5, .2)); S.add("clar", L("-:4 | -:2 E5:.5' A5:.5' -:1 | -:4 | -:2 E5:.5' G#5:.5' B5:.5' -:.5 | -:4 | -:4 | -:4 | -:1 A4:.5' D5:.5' F#5:.5' A5:.5' -:1", d, 0, .5))
    S.lead = {"tune": ("mute", "flug", "solo"), "song": ("orgl", "flug"), "bells": ("bell",), "tune2": ("mute", "flug")}; S.loop = 8; S.repeat = (0, 8); S.curve("lift_bell", (0, 0), (c - 1, 0), (c, 3.5), (d - 1, 3.5), (d, 0)); S.curve("lift_org", (0, 0), (c - 1, 0), (c, -3.5), (d - 1, -3.5), (d, 0)); S.curve("org_swell", (0, .8)); S.curve("org_fast", (0, 0), (b - 1, 0), (b + 4, .8), (b + 26, .8), (b + 30, 0))
    return S

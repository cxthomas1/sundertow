"""The main theme for judging: eight bars with one trumpet and the organ, then eight with the band. Nothing to hide behind."""
from .notation import *
from . import theme as T, kit
def make():
    S = Song("theme", 150, pre=4.0); b = S.section("solo", 8); c = S.section("band", 8); L = lambda t, b, up=0, v=.85, p=0.0: line(t, b, up, v, p); S.beat(0, 1, .6, sn="X...X...X...X...")
    tune = L(T.WHOLE, b, 0, .85, .5); ch = chords(T.CH_1 + "|" + T.CH_2, b); S.add("tpt1", tune); band = [n for n in tune if n.beat > c - .7]; v = under(band, ch); S.split(("tpt2", "tpt3"), v); S.split(("org1", "org2", "org3"), pads(ch[:9], 57, 71, 3, .6)); S.split(("org1", "org2", "org3"), stabs("..x...x...x...x.", ch[9:], 8, 57, 71, 3, .7, .2))
    S.beat(b, 8, .7, sn="....X.......X..."); S.beat(b, 6, .9, cl=T.CLAPS); S.beat(c, 6, 1, cl=T.CLAPS); S.add("bass", bass(["R:3= 5:.5 a:.5"], ch[:9], 8, 28, .6)); S.add("bass", bass(["R:1> 5:.5 8:.5' R:.5 8:.5' 5:.5 a:.5"], ch[9:], 7)); S.add("bass", L("D2:.5'> -:1 D2:.5'> A1:.5'> D2:1.5=>", c + 28)); kit.play(S, c, 7, "a1", {}, (0,)); S.beat(c + 28, 1, 1, k="X.....X.X.X.....", s="....X...X.X.....", c="X.........X.....")
    S.split(("tbn1", "tbn2"), pads(ch[9:], 50, 64, 2, .7)); S.lead = {"solo": ("tpt",), "band": ("tpt",)}; return S

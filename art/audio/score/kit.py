"""Drum patterns and fills, 16 steps a bar. k kick, s snare, x cross-stick, h closed hat, O open hat, p foot hat, r ride, c crash, S splash, H china, t1 t2 t3 toms, cl claps, tb tambourine, sh shaker, bk block, bh high block, cb cowbell, sn finger snaps, ra ratchet"""
GROOVE = {
 # straight, bouncing; ghost notes on the snare
 "a1": dict(k="X.....x.X....... | X.....x...x..... | X.....x.X....... | X..x..x...x...x.", s="....X..g.g..X..g | ....X..g....X... | ....X..g.g..X..g | ....X..g.g..X.g.", h="x.o.x.o.x.o.x.o."),
 "a2": dict(k="X.....x.X.x..... | X..x..x...x..... | X.....x.X.x...x. | X..x..x.X.x.....", s="....X..g.gg.X..g | ....X..g.g..X.g. | ....X..g.gg.X..g | ....X.gg.g..X..g", h="x.oox.o.x.oox... ", O="..............x."),
 # ride cymbal and tambourine: open and wide
 "a3": dict(k="X..x..x.X..x.... | X..x..x...x...x. | X..x..x.X..x.... | X..x..x.X.x...x.", s="....X..g.g.gX..g | ....X..g.g..X.g. ", r="X.x.xox.X.x.xox.", p="....x.......x...", tb="....x..o....x..o"),
 # half time for the second tune
 "h1": dict(k="X.........x..... | X......x..x.....", s="........X....... | ........X.....g.", h="x...o...x...o...", sh="o.x.o.x.o.x.o.xo"),
 "h2": dict(k="X.....x...x..... | X.....x...x..x..", s="........X......g | ........X..g..g.", r="X...x.o.x...x.o.", sh="o.x.o.x.o.x.o.xo", tb="........x......."),
 # climax
 "c1": dict(k="X..x..x.X..x..x. | X..x..x.X.x...x. | X..x..x.X..x..x. | X..x..x.X.xx..x.", s="....X..g.g.gX..g | ....X..g.gg.X.g.", O="X...x...X...x...", r="..x...x...x...x.", tb="x.o.X.o.x.o.X.o."),
 # stomp for the low brass
 "r1": dict(k="X.x...x.X....... | X...x...X.......", s="....X..g....X..g | ....X..g....X.g.", h="x.o.x.o.x.o.x.o."),
 # two in a bar, dry, for the bassoon
 "b1": dict(k="o.......o.......", p="....x.......x...", x="......o......o.. | ......o...o.....", bk="....x.......x... | ....x.....x.x..."),
}
FILL = {                                                           # a whole bar, replaces the groove
 "f1": dict(k="X.....x.........", s="....X...x.xxX.x.", t1="", h="x.o.x.o."),
 "f2": dict(k="X.......x.......", s="....X.xx........", t1="........xx......", t2="..........xx....", t3="............X.x."),
 "f3": dict(k="X.....x.X...X...", s="xxoxX.xx..xx..xx", t2="........xx......", t3="............xx.."),
 "f4": dict(k="X...X...X...X...", s="X.xxX.xxX.xxXxXx", O="X...X...X...X..."),
 "f5": dict(k="X...............", s="............x.xX", t1="......x.x.......", t3="..........x....."),
 "stop": dict(k="X.....X.........", s="....X.....x.xxXx", c="X.....X........."),
}
def play(S, start, bars, groove, fills=None, crash=(), vel=1.0):
    """fills: {bar number: name}. crash: bars that open with a cymbal"""
    from .notation import steps
    fills = fills or {}
    for d, p in GROOVE[groove].items():
        n = max(1, len(p.replace(" ", "").replace("|", "")) // 16); q = p.replace(" ", "").replace("|", "")
        for b in range(bars):
            if b not in fills: S.hit(d, steps(q[(b % n) * 16:(b % n) * 16 + 16], start + b * 4, 1, vel))
    for b, f in fills.items():
        for d, p in FILL[f].items():
            if p: S.hit(d, steps((p + "." * 16)[:16], start + b * 4, 1, vel))
    for b in crash: S.hit("c", [(start + b * 4, 1.0 * vel)])

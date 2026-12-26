"""The free human base (MakeHuman, CC0, see LICENSE.md) as numbers. Only a start: face, hair, clothes and paint of every fighter are our own work.
from human import Human
h = Human(); v = h.shape({"nose/nose-width1-decr": .4, "head/head-oval": .3})   # points in metres, z up, looks to -y, feet at 0
h.faces_of("body", "helper-l-eye")   # quads (a triangle repeats its last corner); h.uv, h.quv = UV places and UV corners
START is the adult woman (about 25) that every one of our people begins with. h.shapes lists all names."""
import os
import numpy as np
START = {"macrodetails/caucasian-female-young": 1.0, "macrodetails/universal-female-young-averagemuscle-averageweight": 1.0}
class Human:
    def __init__(s):
        d = np.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), "human.npz"))
        s.v0, s.uv, s.quads, s.quv, s.group = [d[k] for k in ("verts", "uv", "faces", "faces_uv", "group")]
        s.groups, s.shapes = list(d["groups"]), list(d["shapes"]); s._a, s._i, s._m = d["at"], d["index"], d["move"]; s._n = {n: i for i, n in enumerate(s.shapes)}
    def shape(s, weights=None, start=START, floor=True):
        v = s.v0.astype("f8").copy()
        for n, w in list((start or {}).items()) + list((weights or {}).items()):
            a, b = s._a[s._n[n]], s._a[s._n[n] + 1]; np.add.at(v, s._i[a:b], s._m[a:b] * w)
        v = np.stack([v[:, 0], -v[:, 2], v[:, 1]], 1) * .1
        if floor: v[:, 2] -= v[np.unique(s.faces_of("body")), 2].min()
        return v
    def faces_of(s, *names): return s.quads[np.isin(s.group, [s.groups.index(n) for n in names])]

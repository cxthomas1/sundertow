"""The victory sting alone, 150 BPM, four bars and a ring."""
from .notation import *
from .results import sting
def make(): S = Song("victory", 150); sting(S, S.section("fanfare", 4)); S.lead = {"fanfare": ("tpt",)}; S.curve("lift_tpt", (0, 1.8)); S.curve("lift_tbn", (0, -1)); return S

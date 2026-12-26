#!/usr/bin/env python3
"""The chosen arena (B, above the rings) as ground for the HUD pictures: painted by arena_b.py with the changes of ad_arena_b.py, without fighters.
   python3 art/concepts/world/ui_stage.py       about 40 s, writes out/world/_ui_stage_*.png and .json (camera)"""
import json, os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + "/../../../out/world")
# name: width of the picture, height of the view in u, middle of the view in u. The floor (y 0) stays above 82% of the height
CAMS = {"2": (1920, 100, 26.5), "4": (1920, 122, 33), "2p": (2338, 92, 22.5), "4p": (2338, 108, 28)}
def place(name, x, y):
    """A point of the game (u) in the picture, and the size of one u."""
    w, h, cy = CAMS[name]; k = 1080 / h; return w / 2 + x * k, 540 - (y - cy) * k, k
def build(names):
    import ad_arena_b as A
    from PIL import Image
    B = A.B; back = {}; t = time.time()
    for n in names:
        w, h, cy = CAMS[n]
        if w not in back: back[w] = A.back(w)
        B.W, B.S = w, 2; B.picture(back[w], B.Cam(h, 0, cy), cast=False).convert("RGB").save(OUT + f"/_ui_stage_{n}.png"); print(n, round(time.time() - t), "s", flush=True)
if __name__ == "__main__": build(sys.argv[1:] or list(CAMS))

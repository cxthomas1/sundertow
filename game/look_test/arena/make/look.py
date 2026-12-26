"""Quick look at an EXR of ring_plate.py: look.py <exr> <png> [key star planet space]"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from common import *; from PIL import Image
e = read_exr(sys.argv[1]); print(sorted(e)); w = [float(a) for a in sys.argv[3:]] or [1, 1, 1, 1]
g = lambda n: np.stack([e[[k for k in e if n in k and k.endswith('.' + c)][0]] for c in 'RGB'], -1)
c = sum(g('Combined_' + n) * k for n, k in zip(('key', 'star', 'planet', 'space'), w)); a = e[[k for k in e if k.endswith('Combined.A')][0]][..., None]; bg = lin('#141235'); c = c + (1 - a) * bg; c = c * (1 + c / 9) / (1 + c); Image.fromarray((np.clip(srgb(c * 1.3), 0, 1) * 255).astype(np.uint8)).save(sys.argv[2])

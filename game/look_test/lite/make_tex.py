"""Pictures for the light version: half the size in each direction, packed (Basis Universal: one file that every phone and computer unpacks into its own format). python make_tex.py ; then godot --headless --path game --import"""
import glob, os
from PIL import Image
import numpy as np
H = os.path.dirname(os.path.abspath(__file__)); L = os.path.dirname(H); SKIP = ('backdrop', 'deck_albedo', 'deck_normal', 'deck_orm', 'lanes', 'eye', 'weave', 'hose_albedo', 'hose_normal', 'hose_orm')
SIZE = {'planet': (2048, 1024), 'space': (1432, 804), 'ring': (1432, 804), 'hair': (1024, 512), 'lash': (512, 128), 'pore': (256, 256), 'ceramic': (512, 512), 'metal': (512, 512), 'ice': (512, 512), 'lining': (512, 512), 'small_light': (512, 512), 'smoke_a': (512, 256), 'smoke_b': (512, 256)}
IMP = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=4\ncompress/high_quality=false\ncompress/uastc_level=1\ncompress/rdo_quality_loss=0.8\ncompress/normal_map=2\nmipmaps/generate=true\nmipmaps/limit=-1\nprocess/fix_alpha_border=false\ndetect_3d/compress_to=0\n'
for f in sorted(glob.glob(L + '/*/tex/*.png')):
    who, n = f[len(L) + 1:].split('/')[0], os.path.basename(f)[:-4]
    if n in SKIP or who == 'lite': continue
    im = Image.open(f); s = SIZE.get(n, (1024, 1024)); a = np.asarray(im, np.float32)
    small = lambda c: np.asarray(Image.fromarray(c, 'F').resize(s, Image.BOX if im.width == s[0]*2 else Image.LANCZOS))
    o = np.dstack([small(a[..., k]) for k in range(a.shape[2])]); o = np.clip(o + .5, 0, 255).astype(np.uint8); p = f'{H}/tex/{who}_{n}.png'; Image.fromarray(o).save(p)
    if not os.path.exists(p + '.import'): open(p + '.import', 'w').write(IMP)
    print(p[len(L) + 1:], s)

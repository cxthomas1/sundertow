"""Art direction for arena B, The Ice Road: the same painting with the changes the art director asks for, so that the numbers can be copied from here.
python3 art/concepts/world/ad_arena_b.py [fighter folder]   -> out/world/ad_arena_b.png (match, 116 u high), ad_arena_b_close.png (86 u, where most of a match happens), ad_arena_b_phone.png (92 u). About 25 s.
The sky is calculated at half size here. For the game use sky.sky(1920, 1080, 2)."""
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import arena_b as B, arena_b_sky as S
hx = S.hx
# 1. bands: no lilac, wine and ember in the storm crown (the colours of the burst star in the interface)
S.BANDS = [(-.60, '#a9b0da', '#1f1a52'), (-.40, '#b3b8de', '#251d58'), (-.27, '#a9b0da', '#1f1a52'), (-.08, '#bcc0e2', '#2a2060'), (.10, '#b1b7de', '#251d58'),
           (.20, '#ecb999', '#3d2458'), (.34, '#d9a0ae', '#3a265a'), (.41, '#b4bfe0', '#1f1b55'), (.52, '#a2b2da', '#1b184e'), (.615, '#f4dcbc', '#43306a'),
           (.70, '#8e2f4f', '#2a1040'), (.755, '#5f1b45', '#1c0c38'), (.83, '#b4504f', '#341440'), (.89, '#4d163f', '#180a32'), (1.1, '#380f35', '#12082a')]
# 2. the ring is dark; only the road of light, thin hairlines and the loose stones are bright
_c, _a = S.lanes(); _l = _c.mean(1, keepdims=True); _q = np.clip((_l-.72)/.25, 0, 1)
S.LANES = (np.where(_l > .965, hx('#a9c8f0'), hx('#222c78')+(hx('#42599f')-hx('#222c78'))*_q).astype(np.float32), _a)
B.ICES['light'] = ('#f4fbff', '#b4d6f4', '#5f86cc', '#2c3888')
# 3. the light of the decks is the light of the logo: white with a gold rim
B.LINE, B.HALO, B.ICE = '#fffdf2', '#ffc766', '#9fc4f4'
# 4. only the main deck has a carrying ring
_h = B.halo
B.halo = lambda L, G, c, x, y, r, *a: _h(L, G, c, x, y, r, *a) if r > 30 else None

def burst(img, x, y):
    """5. what is left of the hypergiant, small, where the second moon was."""
    L = Image.new('RGBA', (img.width*3, img.height*3), (0, 0, 0, 0)); d = ImageDraw.Draw(L); mx = x+64; d.ellipse([(mx-30)*3, (86-30)*3, (mx+30)*3, (86+30)*3], fill=(11, 17, 66, 255))
    def shell(R, j, seed, n=44): g = np.random.default_rng(seed); k = 1+g.uniform(-j, j, n)+.05*np.sin(np.linspace(0, 14, n)); return [((x+R*k[i]*math.cos(math.tau*i/n))*3, (y+R*k[i]*math.sin(math.tau*i/n))*3) for i in range(n)]
    for R, j, s, c in ((50, .05, 1, '#4a184a'), (45, .05, 1, '#c45454'), (39, .05, 1, '#702652'), (24, .04, 2, '#a03a54')): d.polygon(shell(R, j, s), fill=c)
    for f in (.62, .95): p = [(34*f*math.cos(q), 11*f*math.sin(q)) for q in np.linspace(0, math.tau, 90)]; d.line([((x+a*.94+b*.34)*3, (y-a*.34+b*.94)*3) for a, b in p], fill='#ffd696', width=4)
    d.polygon([((x+u)*3, (y+v)*3) for u, v in ((-74, 0), (-5, -3.4), (0, -22), (5, -3.4), (74, 0), (5, 3.4), (0, 22), (-5, 3.4))], fill='#fffaec'); img.alpha_composite(L.resize(img.size, Image.BOX))

def back(W):
    B.W, B.S = W, 2; img = B.to_img(S.sky(W//2, 540, 2)).resize((W, 1080), Image.BICUBIC); burst(img, 1782+(W-1920)/2, 150); F = B.Layer(); B.field(F); img.alpha_composite(F.small()); return img
if __name__ == '__main__':
    B.FIG = sys.argv[1] if len(sys.argv) > 1 else B.FIG; b = back(1920)
    B.CAST[:] = [('skip', -41, 27, 0, 1), ('high_five', -20, 0, 1, 1), ('qualm', 22, 3.2, 0, 0), ('humph', 52, 20, 0, 0)]
    B.picture(b, B.Cam(116, 0, 30)).convert('RGB').save(B.OUT+'/ad_arena_b.png'); B.picture(b, B.Cam(86, 0, 21.5)).convert('RGB').save(B.OUT+'/ad_arena_b_close.png')
    b = back(2338); B.picture(b, B.Cam(92, 0, 22)).convert('RGB').resize((1688, 780), Image.LANCZOS).save(B.OUT+'/ad_arena_b_phone.png'); print('ok')

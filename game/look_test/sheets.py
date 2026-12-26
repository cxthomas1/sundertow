"""Puts pictures side by side for the owner. python sheets.py <folder with today's picture> <folder of older test pictures> <folder with the six details>   writes into out/look_test
before_after = today's game beside the test, same place, same height of the camera. grey = the test before and after the new light, in colour and in grey, at the size of a phone. detail = six large cuts. outline = the shape of Skip beside the shape on the approved sheet."""
import sys, os
from PIL import Image, ImageDraw, ImageFont, ImageOps
import numpy as np
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); O = R + '/out/look_test/'; F = R + '/game/assets/fonts/Inter-'; font = lambda n, s: ImageFont.truetype(F + n + '.otf', s)
BG = (16, 17, 28); INK = (238, 240, 250); DIM = (168, 172, 196); today, old, det = sys.argv[1:4]; op = lambda p: Image.open(p).convert('RGB')
def head(d, x, t, s, l2):
    d.text((x, 24), t, font=font('ExtraBold', 64), fill=INK); w = d.textlength(t, font=font('ExtraBold', 64)); d.text((x + w + 28, 36), s, font=font('Bold', 36), fill=INK); d.text((x + w + 28, 84), l2, font=font('Medium', 30), fill=DIM)
a, b = op(today + '/game_arena_b_hud_1080.png'), op(O + 'match_display.png'); g, h = 24, 150; o = Image.new('RGB', (1920 * 2 + g * 3, 1080 + h + g), BG); d = ImageDraw.Draw(o)
for i, (im, t, s, l2) in enumerate([(a, 'TODAY', 'the game as it runs now', 'Ink lines, flat colour in two steps, the older models of the fighters'), (b, 'TEST', 'same arena, same place, same distance of the camera', 'New materials, light, models and display. A still picture with frozen poses, not yet playable')]):
    x = g + i * (1920 + g); o.paste(im, (x, h)); head(d, x, t, s, l2)
o.save(O + 'before_after.png')
W, H, L = 844, 390, 64; o = Image.new('RGB', (W * 2 + g * 3, (H + 12) * 2 + L + g), BG); d = ImageDraw.Draw(o)
for i, (im, t) in enumerate([(op(old + '/phone.png'), 'Before: pale planet. Camera nearer than in the game'), (op(O + 'phone.png'), 'Now: dark planet, warm edge light, camera as in the game')]):
    x = g + i * (W + g); im = im.resize((W, H), Image.LANCZOS); d.text((x, 16), t, font=font('Bold', 30), fill=INK); o.paste(im, (x, L)); o.paste(ImageOps.grayscale(im).convert('RGB'), (x, L + H + 12))
o.save(O + 'grey.png')
C = [('d_face', 'Skin, eyes and hair'), ('d_coat', 'Cloth, knit, gloves, visor of coloured glass'), ('d_armour', 'Lacquered plates over dark metal joints'), ('d_head', 'Alien skin, wet eyes, light of the shard'), ('d_gun', 'Blaster, gloves, suit cloth, boots, plasma'), ('d_arena', 'Arena: hull, light band, reactor')]
w, h = 1240, 909; L = 76; o = Image.new('RGB', (w * 3 + g * 4, (h + L) * 2 + g * 2), BG); d = ImageDraw.Draw(o)
for i, (n, t) in enumerate(C): x = g + (i % 3) * (w + g); y = (i // 3) * (h + L + g); d.text((x, y + 18), t, font=font('Bold', 40), fill=INK); o.paste(op(det + '/' + n + '.png'), (x, y + L))
o.save(O + 'detail.png')
# the shape alone: two pictures with everything but the fighter hidden (HIDE=... in take.gd), one of them without the fighter too (NOFIG=1)
s = op(R + '/out/concepts/v3/skip.png').crop((895, 200, 1118, 508)); m = np.asarray(ImageOps.grayscale(s)) < 70; s = Image.fromarray(np.where(m, 20, 235).astype('u1')); k = 1000 / s.height; s = s.resize((int(s.width * k), 1000), Image.LANCZOS)
q = op(det + '/skip_shape.png'); n = op(det + '/skip_empty.png'); m = np.abs(np.asarray(q, float) - np.asarray(n, float)).max(2) > 6; ys, xs = np.nonzero(m); q = Image.fromarray(np.where(m, 20, 235).astype('u1')).crop((xs.min() - 20, ys.min() - 20, xs.max() + 20, ys.max() + 20)); k = 1000 / q.height; q = q.resize((int(q.width * k), 1000), Image.LANCZOS)
o = Image.new('L', (s.width + q.width + g * 3, 1100), 235); d = ImageDraw.Draw(o); o.paste(s, (g, 80)); o.paste(q, (g * 2 + s.width, 80)); d.text((g, 16), 'Approved sheet', font=font('Bold', 40), fill=20); d.text((g * 2 + s.width, 16), 'Model', font=font('Bold', 40), fill=20); o.save(O + 'skip_outline.png')

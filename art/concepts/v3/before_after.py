"""High Five and Humph before and after the theme change. Only places finished figures.
Run: python3 art/concepts/v3/before_after.py -> out/concepts/v3/before_after.png (1600 x 1000)"""
import os
from PIL import Image, ImageDraw, ImageFont
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
OLD = ROOT + '/out/concepts/v2/approved/'; NEW = ROOT + '/out/concepts/v3/'; F = ROOT + '/game/assets/fonts/'
INK = (29, 18, 48); BG = (207, 231, 234); GROUND = (181, 211, 216); SHADE = (143, 178, 187)
disp = lambda s: ImageFont.truetype(F + 'SundertowDisplay.ttf', s); text = lambda s: ImageFont.truetype(F + 'Inter-SemiBold.otf', s)
W, H, floor = 1600, 1000, 632; im = Image.new('RGB', (W, H), BG); d = ImageDraw.Draw(im); d.rectangle((0, floor - 22, W, H), fill=GROUND)
fig = lambda p: Image.open(p).convert('RGBA'); PU = 28.0        # px per game unit for all four figures
# name, file, px per game unit in the file, x of the two figures, lift over the floor, crop of the changed part
for name, f, k, xs, up, box in (('HIGH FIVE', 'high_five', 976/20, (8, 480), 0, (165, 215, 405, 435)), ('HUMPH', 'humph', 40, (1010, 1312), 34, (205, 40, 376, 197))):
    d.text((xs[0] + 14, 22), name, font=disp(44), fill=INK)
    for i, (src, word) in enumerate(((OLD, 'BEFORE'), (NEW, 'NOW'))):
        g = fig(src + f + '_figure.png'); s = PU/k; q = g.resize((round(g.width*s), round(g.height*s)), Image.LANCZOS); y = floor - up - q.height; cx = xs[i] + q.width/2
        r = q.width*.34; e = Image.new('L', (int(r*8), 64), 0); ImageDraw.Draw(e).ellipse((0, 0, e.width - 1, 63), fill=255); e = e.resize((int(r*2), 16), Image.LANCZOS); im.paste(SHADE, (int(cx - r), floor - 9), e)
        im.paste(q, (round(xs[i]), y), q); d.text((cx, 656), word.lower(), font=text(20), fill=INK, anchor='ms')
        c = Image.new('RGBA', g.size, BG + (255,)); c.alpha_composite(g); w, h = 366, 292; bw = box[2] - box[0]; bh = bw*h/w; my = (box[1] + box[3])/2; c = c.crop((box[0], round(my - bh/2), box[2], round(my + bh/2))).resize((w, h), Image.LANCZOS)
        x = 24 + (0 if name == 'HIGH FIVE' else 788) + i*(w + 28); d.rectangle((x - 5, 688 - 5, x + w + 4, 688 + h + 4), fill=INK); im.paste(c.convert('RGB'), (x, 688)); d.text((x, 676), word, font=disp(22), fill=INK, anchor='ls')
im.save(NEW + 'before_after.png')

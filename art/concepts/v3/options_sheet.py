"""Choice sheets for the client and the line-up of the cast. Only places finished figures, changes nothing in them.
Run: python3 art/concepts/v3/options_sheet.py [skip|qualm|cast]  -> out/concepts/v3/skip_options.png, qualm_options.png, cast.png
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
OUT = ROOT + '/out/concepts/v3/'; OK = ROOT + '/out/concepts/v2/approved/'; F = ROOT + '/game/assets/fonts/'
INK = (26, 15, 36); BG = (207, 231, 234); GROUND = (181, 211, 216); SHADE = (143, 178, 187)
disp = lambda s: ImageFont.truetype(F + 'SundertowDisplay.ttf', s)
text = lambda s: ImageFont.truetype(F + 'Inter-SemiBold.otf', s)
fig = lambda p: Image.open(p).convert('RGBA')

# crown = top of the head, sole = lowest foot, foot = x between the feet (px in the figure file); face = box in the close up of the artist's own sheet
OPT = {
    'skip': dict(head='SKIP', gap=0, body=626, items=[
        dict(l='A', n='RELIC HUNTER', f='skip_a', crown=4, sole=868, foot=180, face=(705, 199, 1075, 569)),
        dict(l='B', n='OUTLAW PILOT', f='skip_b', crown=4, sole=893, foot=400, face=(820, 184, 1106, 470)),
        dict(l='C', n='THE STAR THIEF', f='skip_c', crown=2, sole=893, foot=400, face=(800, 183, 1154, 537))]),
    'qualm': dict(head='QUALM', gap=44, body=520, items=[
        dict(l='A', n='THE ECLIPSE', f='qualm_a', crown=64, sole=896, foot=395, face=(884, 130, 1225, 471)),
        dict(l='B', n='THE COMET', f='qualm_b', crown=72, sole=786, foot=425, face=(955, 56, 1290, 391)),
        dict(l='C', n='THE COLLAPSED STAR', f='qualm_c', crown=58, sole=892, foot=315, face=(851, 110, 1172, 431))])}

def shadow(im, cx, y, rx, ry):
    k = 4; e = Image.new('L', (int(rx * 2 * k), int(ry * 2 * k)), 0); ImageDraw.Draw(e).ellipse((0, 0, e.width - 1, e.height - 1), fill=255)
    e = e.resize((int(rx * 2), int(ry * 2)), Image.LANCZOS); im.paste(SHADE, (int(cx - rx), int(y - ry)), e)

def options(who):
    o = OPT[who]; W, H = 1800, 1000; floor = 756; fs = 172
    im = Image.new('RGB', (W, H), BG); d = ImageDraw.Draw(im); d.rectangle((0, floor - 14, W, H), fill=GROUND)
    d.text((44, 26), o['head'], font=disp(54), fill=INK)
    d.text((W - 44, 44), 'Three directions. Concept drawings, not game models.', font=text(22), fill=INK, anchor='ra')
    figs = []
    for it in o['items']:
        g = fig(f"{OUT}{it['f']}_figure.png"); k = o['body'] / (it['sole'] - it['crown']); figs.append((it, g.resize((round(g.width * k), round(g.height * k)), Image.LANCZOS), k))
    space = (W - sum(g.width for _, g, _ in figs)) / (len(figs) + 1); x = space
    for it, g, k in figs:
        y = floor - o['gap'] - it['sole'] * k
        shadow(im, x + it['foot'] * k, floor, 140 if o['gap'] else 155, 12)
        im.paste(g, (round(x), round(y)), g)
        # name row and face, centred under the figure
        cx = x + g.width / 2; name = disp(31); letter = disp(86)
        lw = d.textlength(it['l'], font=letter); nw = d.textlength(it['n'], font=name); tw = max(lw, nw); full = fs + 24 + tw; bx = cx - full / 2; by = H - fs - 20
        bx = min(max(bx, 30), W - full - 30)
        face = Image.open(f"{OUT}{it['f']}.png").convert('RGB').crop(it['face']).resize((fs, fs), Image.LANCZOS)
        d.rectangle((bx - 5, by - 5, bx + fs + 4, by + fs + 4), fill=INK); im.paste(face, (round(bx), round(by)))
        d.text((bx + fs + 24, by + 92), it['l'], font=letter, fill=INK, anchor='ls'); d.text((bx + fs + 24, by + 142), it['n'], font=name, fill=INK, anchor='ls')
        x += g.width + space
    im.save(f'{OUT}{who}_options.png')

def tiny(g, h, mode):
    k = g.resize((max(1, round(g.width * h / g.height)), h), Image.LANCZOS); a = k.getchannel('A')
    if mode == 'grey': v = k.convert('L'); k = Image.merge('RGBA', (v, v, v, a))
    if mode == 'black': k = Image.new('RGBA', k.size, INK + (255,)); k.putalpha(a)
    return k

def cast(skip='skip_c', qualm='qualm_c', out='cast.png'):
    """Heights in game units: Humph 14, Skip 16, High Five 21, Qualm 19."""
    W, H = 1920, 1050; floor = 786; u = 33.0; im = Image.new('RGB', (W, H), BG); d = ImageDraw.Draw(im); d.rectangle((0, floor - 30, W, H), fill=GROUND)
    s = next(i for i in OPT['skip']['items'] if i['f'] == skip); q = next(i for i in OPT['qualm']['items'] if i['f'] == qualm)
    # name, file, crown, sole, units, x of the feet on the sheet, foot in the file, gap to the ground, width of the shadow
    row = [('QUALM', f'{OUT}{qualm}_figure.png', q['crown'], q['sole'], 19, 1560, q['foot'], 1.4, 130),
           ('HUMPH', OK + 'humph_figure.png', 0, 571, 14, 208, 240, 0.8, 120),
           ('HIGH FIVE', OK + 'high_five_figure.png', 0, 976, 21, 1022, 510, 0, 220),
           ('SKIP', f'{OUT}{skip}_figure.png', s['crown'], s['sole'], 16, 572, s['foot'], 0, 170)]
    small = []
    for name, p, crown, sole, units, x, foot, gap, sh in row:
        g = fig(p); k = units * u / (sole - crown); b = g.resize((round(g.width * k), round(g.height * k)), Image.LANCZOS)
        shadow(im, x, floor, sh, 14); im.paste(b, (round(x - foot * k), round(floor - gap * u - sole * k)), b); small.append((x, name, g))
    f = disp(30); t = text(22); small.sort(key=lambda r: r[0])
    for x, name, _ in small: d.text((x, floor + 58), name, font=f, fill=INK, anchor='ms')
    for x, name, g in small:
        w = [tiny(g, 64, m) for m in ('colour', 'grey', 'black')]; full = sum(i.width for i in w) + 2 * 34; px = x - full / 2
        for i in w: im.paste(i, (round(px), floor + 100), i); px += i.width + 34
    d.text((W / 2, H - 38), 'The same four at 64 px: colour, grey, black.', font=t, fill=INK, anchor='ms')
    im.save(os.path.join(OUT, out))

if __name__ == '__main__':
    what = sys.argv[1:] or ['skip', 'qualm', 'cast']
    for w in what: cast(*w.split(':')[1:]) if w.startswith('cast') else options(w)

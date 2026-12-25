"""Drawing kit for flat concept sheets in our enamel style. Example: morsel.py. Run: python3 art/concepts/<id>.py -> docs/concepts/<id>.png
A figure is a function that returns SVG text, drawn in a box about 800 wide with the ground at y = 860, seen from the front or three-quarter, light from the upper left.
Draw from back to front. Every solid shape goes through part(): ink edge, a shade tone, and the lit tone moved towards the light, so all shapes get the same hard two-tone light."""
import base64, io, math, os, re, subprocess, tempfile
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
INK = '#1d1230'; BRASS = '#e0a238'; BRASS_S = '#93561f'; BG = '#cfe7ea'
_n = [0]
def _id(): _n[0] += 1; return f'c{_n[0]}'

def part(d, fill, shade, off=(-20, -14), w=9, inside='', over=''):
    """d = SVG path. off = how far the lit tone moves (bigger = more shadow). w = ink width. inside = SVG clipped to the shape (stripes, highlights, wear). over = SVG on top."""
    i = _id()
    return (f'<clipPath id="{i}"><path d="{d}"/></clipPath><path d="{d}" fill="{shade}" stroke="{INK}" stroke-width="{w*2}" stroke-linejoin="round"/>'
            f'<g clip-path="url(#{i})"><path d="{d}" fill="{fill}" transform="translate({off[0]},{off[1]})"/>{inside}</g>{over}')
def flat(d, fill, w=0): return f'<path d="{d}" fill="{fill}"' + (f' stroke="{INK}" stroke-width="{w*2}" stroke-linejoin="round"' if w else '') + '/>'
def line(d, col, w, ink=0):
    """A tube or stroke; ink = extra edge on both sides."""
    s = f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="{w+ink*2}" stroke-linecap="round" stroke-linejoin="round"/>' if ink else ''
    return s + f'<path d="{d}" fill="none" stroke="{col}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
def bolt(x, y, r, turn=20):
    """The one brass bolt that every fighter wears."""
    p = lambda k: f'{x + r*math.cos(math.radians(turn + 60*k)):.1f},{y + r*math.sin(math.radians(turn + 60*k)):.1f}'
    c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn))
    return f'<polygon points="{" ".join(p(k) for k in range(6))}" fill="{BRASS}" stroke="{INK}" stroke-width="{max(4, r*.32):.1f}" stroke-linejoin="round"/><path d="M{x-r*.55*c:.1f},{y-r*.55*s:.1f} L{x+r*.55*c:.1f},{y+r*.55*s:.1f}" stroke="{BRASS_S}" stroke-width="{r*.26:.1f}"/>'
def aura(outer, inner, col, pale):
    """Two flat layers of drawn flames, no blur. Put it behind the giant's part. Wrapped so that the silhouette leaves it out."""
    return f'<g class="aura">{flat(outer, col)}{flat(inner, pale)}</g>'
def group(svg, x=0, y=0, scale=1.0, turn=0, cx=0, cy=0): return f'<g transform="translate({x},{y}) scale({scale}) rotate({turn},{cx},{cy})">{svg}</g>'
def black(svg):
    """The same figure as one black shape."""
    s = re.sub(r'<g class="aura">.*?</g>', '', svg, flags=re.S); s = re.sub(r'<clipPath.*?</clipPath>', '', s, flags=re.S)
    s = re.sub(r'<g clip-path="[^"]*">.*?</g>', '', s, flags=re.S)
    s = re.sub(r'fill="(?!none)[^"]+"', f'fill="{INK}"', s); return re.sub(r'(?<!-)stroke="(?!none)[^"]+"', f'stroke="{INK}"', s)
def f64(p): return base64.b64encode(open(os.path.join(ROOT, 'game/assets/fonts', p), 'rb').read()).decode()
def picture(path, x, y, h, crop=None):
    """Put a PNG (for example Skip from the game: docs/concepts/_skip_idle.png, 16 u tall, transparent) on the sheet with height h."""
    im = Image.open(path).convert('RGBA'); im = im.crop(crop) if crop else im; b = io.BytesIO(); im.save(b, 'PNG')
    return f'<image href="data:image/png;base64,{base64.b64encode(b.getvalue()).decode()}" x="{x}" y="{y}" width="{h*im.width/im.height:.1f}" height="{h}"/>'
def title(t, x, y, size=36): return f'<text x="{x}" y="{y}" class="d" font-size="{size}">{t}</text>'
def note(t, x, y, size=21, anchor='start'): return f'<text x="{x}" y="{y}" class="s" font-size="{size}" text-anchor="{anchor}">{t}</text>'
def swatches(cols, x, y, w=78, gap=14):
    return ''.join(f'<rect x="{x+i*(w+gap)}" y="{y}" width="{w}" height="58" fill="{c}" stroke="{INK}" stroke-width="6"/>' + note(t, x + i*(w+gap) + w/2, y + 86, 21, 'middle') for i, (c, t) in enumerate(cols))
def sheet(out, body, w=1800, h=1125, floor=1010, bg=BG, ground='#b5d3d8'):
    """Writes out (PNG) through the installed browser."""
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><style>@font-face{{font-family:D;src:url(data:font/ttf;base64,{f64("SundertowDisplay.ttf")})}}'
           f'@font-face{{font-family:I;src:url(data:font/otf;base64,{f64("Inter-SemiBold.otf")})}}.d{{font-family:D;fill:{INK}}}.s{{font-family:I;fill:{INK}}}</style>'
           f'<rect width="{w}" height="{h}" fill="{bg}"/>' + (f'<path d="M0,{floor} L{w},{floor} L{w},{h} L0,{h}Z" fill="{ground}"/>' if floor else '') + body + '</svg>')
    with tempfile.TemporaryDirectory() as t:
        open(t + '/s.html', 'w').write('<meta charset="utf-8"><body style="margin:0">' + svg)
        open(t + '/s.js', 'w').write("const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:%d,height:%d}});await p.goto('file://%s/s.html');await p.waitForTimeout(300);await p.screenshot({path:%r});await b.close()})()" % (w, h, t, os.path.abspath(out)))
        subprocess.run(['node', t + '/s.js'], check=True)

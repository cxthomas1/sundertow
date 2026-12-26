"""Takes out of a COPY of the game what a player never needs, before it is exported. Called by build.py. Everything here follows from the data, so nothing has to be changed by hand when a fighter or a stage comes or goes.
Not here, because it is the same for every version of the game: tests, tools and test stages (exclude_filter in game/export_presets.cfg), the sound format (the .import notes), the mesh format (art/sculpt/mesh_bin.mjs)."""
import glob, os, re, subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# characters that stay in the text fonts: Latin, Greek, Cyrillic, punctuation, currency, letterlike signs, arrows, mathematics, technical signs, shapes
KEEP = [(0x20, 0x24F), (0x370, 0x3FF), (0x400, 0x45F), (0x2000, 0x206F), (0x20A0, 0x20BF), (0x2100, 0x214F), (0x2190, 0x23FF), (0x25A0, 0x26FF)]
FEATURES = ['kern', 'mark', 'mkmk', 'ccmp', 'calt', 'case', 'tnum', 'locl', 'liga', 'clig', 'rlig', 'cpsp']

FIRST = ['theme']     # music that is needed at once: the title. The other pieces come when the game is already getting ready (shell.js, audio_director.gd)

def text(paths): return '\n'.join(open(p, encoding='utf8', errors='replace').read() for p in paths)

def meshes(game):
    """Meshes of the first format: written by a tool that is older than mesh_bin.mjs."""
    old = [p for p in glob.glob(game + '/data/**/*.bin', recursive=True) if open(p, 'rb').read(8) == b'SCLP\1\0\0\0']
    if not old: return
    try: subprocess.run(['node', ROOT + '/art/sculpt/mesh_bin.mjs', 'pack', *old], check=True, capture_output=True, timeout=600)
    except (OSError, subprocess.SubprocessError) as e: yield f'WARNING: {len(old)} meshes stay in the old, 15 times larger form, the packer did not run: {e}'; return
    yield f'{len(old)} meshes were still in the old, 15 times larger form and were packed for this build: ' + ', '.join(os.path.relpath(p, game + '/data') for p in old) + '. In the project: node art/sculpt/mesh_bin.mjs pack <file>'

def sounds(game):
    """hit_<effect>_<level>_<take>.wav where no fighter has a hit with that effect. The game would play the blunt one instead."""
    said = text(glob.glob(game + '/data/fighters/**/*.json', recursive=True) + glob.glob(game + '/src/sim/kits/*.gd')); out = {}
    for p in glob.glob(game + '/assets/audio/sfx/hit_*.wav'):
        e = re.match(r'hit_(\w+?)_\d', os.path.basename(p)).group(1)
        if e != 'blunt' and f'"{e}"' not in said: out.setdefault(e, []).append(p)
    for l in out.values():
        for p in l: os.remove(p); os.remove(p + '.import')
    if out: yield f'left out {sum(map(len, out.values()))} hit sounds, no fighter here has these effects: ' + ', '.join(sorted(out))
    loud = [p for p in glob.glob(game + '/assets/audio/sfx/*.wav.import') if 'compress/mode=0' in open(p).read()]
    if loud: yield f'WARNING: {len(loud)} sounds are not compressed, five times larger than needed. Set compress/mode=2 in ' + ', '.join(os.path.basename(p) for p in loud[:4]) + (' ...' if len(loud) > 4 else '')

def fonts(game):
    try: from fontTools import subset
    except ImportError: yield 'WARNING: fonts stay whole (0.9 MB more): pip install fonttools'; return
    a = b = 0; said = {ord(c) for c in text(glob.glob(game + '/src/**/*.gd', recursive=True) + glob.glob(game + '/data/**/*.json', recursive=True) + glob.glob(game + '/assets/fonts/*.txt'))}
    for p in glob.glob(game + '/assets/fonts/*.[ot]tf'):
        if os.path.getsize(p) < 100000: continue
        o = subset.Options(); o.layout_features = FEATURES; o.name_IDs = ['*']; o.notdef_outline = True; o.glyph_names = False; f = subset.load_font(p, o); s = subset.Subsetter(o); s.populate(unicodes=said | {c for x, y in KEEP for c in range(x, y + 1)}); s.subset(f)
        a += os.path.getsize(p); subset.save_font(f, p, o); f.close(); b += os.path.getsize(p)
    if a: yield f'text fonts without the scripts the game never writes: {a / 1e6:.1f} -> {b / 1e6:.1f} MB'

def unused(game):
    """Large files that no script and no data file seems to name. Only a hint: nothing is removed."""
    said = text([p for e in ('gd', 'json', 'tscn', 'tres', 'gdshader', 'txt', 'godot') for p in glob.glob(f'{game}/**/*.{e}', recursive=True) if '/tests/' not in p and '/src/tools/' not in p]); out = []
    for p in glob.glob(game + '/assets/**/*', recursive=True) + glob.glob(game + '/data/props/**/*.bin', recursive=True):
        if not os.path.isfile(p) or p.endswith(('.import', '.uid')) or os.path.getsize(p) < 50000 or '/portraits/' in p: continue
        n = os.path.basename(p); part = os.path.basename(os.path.dirname(p)); names = {n, os.path.splitext(n)[0], re.sub(r'_\d+$', '', os.path.splitext(n)[0])} if n != 'model.bin' else {part}
        if re.match(r'(hit|launch)_', n) or n.startswith('Inter-') or any(re.search(r'(?<![A-Za-z0-9])' + re.escape(q) + r'(?![A-Za-z0-9])', said) for q in names): continue
        out.append(f'{os.path.relpath(p, game)} ({os.path.getsize(p) / 1e6:.2f} MB)')
    if out: yield 'nothing seems to use: ' + ', '.join(out)

def music(game):
    """Takes the music that can come later out of the copy. -> {name: bytes}"""
    out = {}
    for p in sorted(glob.glob(game + '/assets/audio/music/*.ogg')):
        n = os.path.basename(p)[:-4]
        if n not in FIRST: out[n] = open(p, 'rb').read(); os.remove(p); os.remove(p + '.import')
    return out

def slim(game):
    for step in (meshes, sounds, fonts, unused): yield from step(game)

"""What is in a Godot data pack (.pck), and how big it is once packed for the way.
    python3 web/pack.py game.pck [--all]          the 20 largest files (--all: every file) and the sums by kind
"Packed" is each file on its own with gzip, so the sums are a little higher than the whole pack in one piece."""
import re, struct, sys, zlib

KINDS = [('fighters: meshes', r'^data/fighters/.*\.bin$'), ('stages: meshes', r'^data/props/.*\.bin$'), ('music', r'^assets/audio/music/'), ('sound effects', r'^assets/audio/sfx/'),
    ('fonts', r'^assets/fonts/|\.(ttf|otf|fontdata)$'), ('pictures', r'\.(png|webp|ctex|svg|jpg)$'), ('code and shaders', r'\.(gd|gdc|gdshader|gdshader\.txt|remap)$'), ('data (json)', r'\.json$')]

def read(path):
    """-> [(name, offset, size)]. Understands the packs of Godot 4 (format 2 to 4), without encryption."""
    b = open(path, 'rb').read(); magic, form = struct.unpack_from('<4sI', b, 0)
    if magic != b'GDPC' or form not in (2, 3, 4): raise ValueError(f'{path}: not a pack this tool knows (format {form})')
    flags, base = struct.unpack_from('<IQ', b, 20); at = struct.unpack_from('<Q', b, 32)[0] if form > 2 else 32 + 64
    n, = struct.unpack_from('<I', b, at); at += 4; out = []
    for _ in range(n):
        k, = struct.unpack_from('<I', b, at); name = b[at + 4:at + 4 + k].rstrip(b'\0').decode(); off, size = struct.unpack_from('<QQ', b, at + 4 + k); at += 4 + k + 16 + 16 + 4
        out.append((name.removeprefix('res://'), off + (base if flags & 2 else 0), size))
    return b, out

def table(path):
    """-> [{name, raw, packed, kind}], largest first. An imported file goes under the name of its source."""
    b, files = read(path); src = {}
    for n, o, s in files:                    # x.png.import says where the imported file lies
        if n.endswith('.import'):
            for d in re.findall(r'"res://(\.godot/imported/[^"]+)"', b[o:o + s].decode('utf8', 'replace')): src[d] = n[:-7]
    out = []
    for n, o, s in files:
        shown = src.get(n, n); kind = 'engine files' if n.startswith('.godot/') and n not in src or n in ('project.binary',) else None
        if n.endswith('.import'): kind = 'import notes'
        for k, rx in KINDS if kind is None else []:
            if re.search(rx, shown): kind = k; break
        out.append({'name': shown, 'raw': s, 'packed': len(zlib.compress(b[o:o + s], 9)) if s else 0, 'kind': kind or 'other'})
    return sorted(out, key=lambda r: -r['raw'])

def report(path, count=20, beside=()):
    """-> (text, bytes of the whole pack). beside: more files of the build that are not in the pack, [(name, bytes)]"""
    rows = sorted(table(path) + [{'name': n, 'raw': len(b), 'packed': len(zlib.compress(b, 9)), 'kind': next(k for k, rx in KINDS if re.search(rx, n))} for n, b in beside], key=lambda r: -r['raw']); size = len(open(path, 'rb').read()) + sum(len(b) for _, b in beside); mb = lambda v: f'{v / 1e6:7.2f}'; out = [f'{"raw MB":>7} {"packed":>7}  the {min(count, len(rows))} largest of {len(rows)} files']
    out += [f'{mb(r["raw"])} {mb(r["packed"])}  {r["name"]}' for r in rows[:count]]; kinds = {}
    for r in rows: k = kinds.setdefault(r['kind'], [0, 0, 0]); k[0] += r['raw']; k[1] += r['packed']; k[2] += 1
    out += ['', f'{"raw MB":>7} {"packed":>7}  files  kind'] + [f'{mb(v[0])} {mb(v[1])}  {v[2]:5}  {k}' for k, v in sorted(kinds.items(), key=lambda x: -x[1][0])]
    out += [f'{mb(sum(v[0] for v in kinds.values()))} {mb(sum(v[1] for v in kinds.values()))}  {len(rows):5}  all']; return '\n'.join(out), size

if __name__ == '__main__': print(report(sys.argv[1], 10 ** 6 if '--all' in sys.argv else 20)[0])

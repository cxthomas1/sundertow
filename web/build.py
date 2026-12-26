#!/usr/bin/env python3
"""Builds the web version of the game.
    python3 web/build.py out_folder            for a web host such as Cloudflare: with install to the home screen and play without a connection
    python3 web/build.py out_folder --artifact for a claude.ai page: the same without those two
    --max-data 40      lets the data grow to 40 MB. Without it the build stops above LIMIT, because every megabyte is loaded over the phone network
The game is exported from a copy, so nobody's files are touched and work in progress cannot change under it. Needs the Godot web export template.
What is left out: slim.py. What is in the data and how big: pack.py prints it at every build."""
import base64, glob, gzip, hashlib, json, os, re, shutil, subprocess, sys, tempfile, time

sys.dont_write_bytecode = True
import pack, slim
HERE = os.path.dirname(os.path.abspath(__file__)); GAME = os.path.join(os.path.dirname(HERE), 'game')
PART = 20 * 1000 * 1000                  # Cloudflare takes at most 25 MiB per file, so bigger ones are cut into parts
LIMIT = 30.0                             # MB of data, not packed
TEXT = 18 * 1000 * 1000                  # bytes per text file of a claude.ai page (a multiple of 3): 24 MB of base64

def brotli(d, name):
    """The engine is the same as long as Godot is: packed once (one to two minutes), then kept in web/.packed."""
    keep = f'{HERE}/.packed/{name}.br'
    if not os.path.exists(keep):
        os.makedirs(HERE + '/.packed', exist_ok=True); [os.remove(p) for p in glob.glob(HERE + '/.packed/*.br')]; print('packing the engine once with brotli, one to two minutes', flush=True)
        js = "const z=require('zlib'),c=z.constants,d=require('fs').readFileSync(0);process.stdout.write(z.brotliCompressSync(d,{params:{[c.BROTLI_PARAM_QUALITY]:11,[c.BROTLI_PARAM_LGWIN]:24,[c.BROTLI_PARAM_SIZE_HINT]:d.length}}))"
        try: z = subprocess.run(['node', '-e', js], input=d, capture_output=True, check=True, timeout=900).stdout
        except (OSError, subprocess.SubprocessError) as e: print('* no brotli, node did not do it:', e); return None
        open(keep, 'wb').write(z)
    return open(keep, 'rb').read()

def main():
    limit = float(sys.argv[sys.argv.index('--max-data') + 1]) if '--max-data' in sys.argv else LIMIT
    out = os.path.abspath(sys.argv[1]); art = '--artifact' in sys.argv; tmp = tempfile.mkdtemp(prefix='webbuild-', dir=os.environ.get('WEB_TMP'))
    game = os.path.join(tmp, 'game'); raw = os.path.join(tmp, 'raw'); os.makedirs(raw); os.makedirs(out, exist_ok=True)
    shutil.copytree(GAME, game, ignore=shutil.ignore_patterns('look_test'))          # trials of a new look are no part of the game
    for note in slim.slim(game): print('*', note)
    music = slim.music(game)
    t = time.time(); r = subprocess.run(['godot', '--headless', '--path', game, '--export-release', 'Web', raw + '/index.html'], capture_output=True, text=True, timeout=300)
    log = r.stdout + r.stderr; bad = [l for l in log.splitlines() if 'SCRIPT ERROR' in l or 'Parse Error' in l or l.startswith('ERROR')]
    if bad or not os.path.exists(raw + '/index.pck'): sys.exit('build: export failed\n' + '\n'.join(bad[:12] or log.splitlines()[-12:]))
    print(f'export {time.time() - t:.0f} s')
    text, size = pack.report(raw + '/index.pck', beside=[(f'assets/audio/music/{n}.ogg', b) for n, b in music.items()]); print('\n' + text + '\n')
    if size > limit * 1e6: shutil.rmtree(tmp); sys.exit(f'build: STOPPED. The data is {size / 1e6:.1f} MB, the limit is {limit:.0f}. The list above shows what is large. To build all the same: --max-data {int(size / 1e6) + 1}')
    files, sizes = {}, {}
    for f in ('index.wasm', 'index.pck'):
        d = open(f'{raw}/{f}', 'rb').read(); n = f"{f.split('.')[1]}-{hashlib.sha256(d).hexdigest()[:10]}"; sizes[f] = len(d)
        if not art: z = gzip.compress(d, 9, mtime=0); parts, how, end = [z[i:i + PART] for i in range(0, len(z), PART)], 'gzip', 'bin'
        elif f == 'index.wasm': parts, how, end = [d], 'plain', 'wasm'
        else: parts, how, end = [b'"' + base64.b64encode(d[i:i + TEXT]) + b'"' for i in range(0, len(d), TEXT)], 'text', 'json'
        files[f] = {'parts': [f'{n}-{i}.{end}' for i in range(len(parts))], 'how': how}; print(f'{f}: {len(d) / 1e6:.1f} MB, to load {sum(map(len, parts)) / 1e6:.1f} MB in {len(parts)} part(s)')
        for q, b in zip(files[f]['parts'], parts): open(f'{out}/{q}', 'wb').write(b)
        if f == 'index.wasm' and not art and '--no-brotli' not in sys.argv: # the same once more in the smaller packing, for browsers that can unpack it (shell.js)
            z = brotli(d, n)
            if z: files[f]['br'] = [f'{n}-{i}.br.bin' for i in range((len(z) - 1) // PART + 1)]; [open(f'{out}/{q}', 'wb').write(z[i * PART:(i + 1) * PART]) for i, q in enumerate(files[f]['br'])]; print(f'   or with brotli {len(z) / 1e6:.1f} MB')
    late = {}                            # the rest of the music: a file each, see slim.music
    for n, d in music.items():
        end, how, b = ('json', 'text', b'"' + base64.b64encode(d) + b'"') if art else ('ogg', 'plain', d); q = f'music-{n}-{hashlib.sha256(d).hexdigest()[:10]}.{end}'; late[n] = {'parts': [q], 'how': how}; open(f'{out}/{q}', 'wb').write(b)
    if music: print(f'music: {sum(map(len, music.values())) / 1e6:.1f} MB in {len(music)} files, loaded after the program and the data')
    for f in os.listdir(out):            # files of older builds
        if re.fullmatch(r'((wasm|pck)-[0-9a-f]{10}(-\d+)?|music-\w+-[0-9a-f]{10})\.(bin|br\.bin|json|wasm|ogg)', f) and f not in sum((x['parts'] + x.get('br', []) for x in [*files.values(), *late.values()]), []): os.remove(f'{out}/{f}')
    plain = ['index.js', 'index.audio.worklet.js', 'index.audio.position.worklet.js']; own = ['pad.js', 'shell.js', 'shell.css', 'display.woff', 'body.woff', 'icon.png']; app = ['manifest.webmanifest', 'icon-180.png', 'icon-192.png', 'icon-512.png', 'icon-mask-192.png', 'icon-mask-512.png']
    for f in plain: shutil.copy(f'{raw}/{f}', out)
    for f in own + ([] if art else app + ['404.html', '_headers']): shutil.copy(f'{HERE}/{f}', out)
    pad = {k: v for k, v in json.load(open(game + '/data/ui/touch.json')).items() if not k.startswith('_')}          # the touch buttons: one file for the page and the game
    build = {'files': files, 'sizes': sizes, 'music': late, 'pad': pad}; html = open(HERE + '/index.html').read(); head = ''
    if not art: # tag = what is in it: the same game built again is no new version
        h = hashlib.sha256((json.dumps(build) + html + open(HERE + '/sw.js').read()).encode()); [h.update(open(f'{out}/{f}', 'rb').read()) for f in plain + own + app]; build['tag'] = h.hexdigest()[:10]
        head = '<link rel="manifest" href="manifest.webmanifest">\n<link rel="apple-touch-icon" href="icon-180.png">'
        names = ['./', *plain, *own, *app, *[q for x in [*files.values(), *late.values()] for q in ([{'br': x['br'], 'gz': x['parts']}] if 'br' in x else x['parts'])]]
        open(out + '/sw.js', 'w').write(open(HERE + '/sw.js').read().replace("'BUILD'", json.dumps(build['tag'])).replace("['FILES']", json.dumps(names)))
    build['version'] = build.get('tag') or time.strftime('%Y-%m-%d %H:%M', time.gmtime())
    open(out + '/index.html', 'w').write(html.replace('/*BUILD*/{}', json.dumps(build)).replace('<!--HEAD-->', head)); shutil.rmtree(tmp)
    if os.path.exists(out + '/skip.webp'): os.remove(out + '/skip.webp')          # from older builds
    big = [f for f in os.listdir(out) if os.path.getsize(f'{out}/{f}') > 25 * 1024 * 1024]
    if big and not art: sys.exit('build: Cloudflare takes no file above 25 MiB: ' + ', '.join(big))
    print('all files:', f"{sum(os.path.getsize(f'{out}/{f}') for f in os.listdir(out)) / 1e6:.1f} MB in {out}")
main()

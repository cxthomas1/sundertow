#!/usr/bin/env python3
"""Builds the web version of the game.
    python3 web/build.py out_folder            for a web host such as Cloudflare: with install to the home screen and play without a connection
    python3 web/build.py out_folder --artifact for a claude.ai page: the same without those two
    --max-data 40      lets the data grow to 40 MB. Without it the build stops above LIMIT, because every megabyte is loaded over the phone network
The game is exported from a copy, so nobody's files are touched and work in progress cannot change under it. Needs the Godot web export template.
What is left out: slim.py. What is in the data and how big: pack.py prints it at every build."""
import base64, gzip, hashlib, json, os, re, shutil, subprocess, sys, tempfile, time

sys.dont_write_bytecode = True
import pack, slim
HERE = os.path.dirname(os.path.abspath(__file__)); GAME = os.path.join(os.path.dirname(HERE), 'game')
PART = 20 * 1000 * 1000                  # Cloudflare takes at most 25 MiB per file, so bigger ones are cut into parts
LIMIT = 30.0                             # MB of data, not packed
TEXT = 18 * 1000 * 1000                  # bytes per text file of a claude.ai page (a multiple of 3): 24 MB of base64

def main():
    limit = float(sys.argv[sys.argv.index('--max-data') + 1]) if '--max-data' in sys.argv else LIMIT
    out = os.path.abspath(sys.argv[1]); art = '--artifact' in sys.argv; tmp = tempfile.mkdtemp(prefix='webbuild-', dir=os.environ.get('WEB_TMP'))
    game = os.path.join(tmp, 'game'); raw = os.path.join(tmp, 'raw'); os.makedirs(raw); os.makedirs(out, exist_ok=True)
    shutil.copytree(GAME, game)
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
    late = {}                            # the rest of the music: a file each, see slim.music
    for n, d in music.items():
        end, how, b = ('json', 'text', b'"' + base64.b64encode(d) + b'"') if art else ('ogg', 'plain', d); q = f'music-{n}-{hashlib.sha256(d).hexdigest()[:10]}.{end}'; late[n] = {'parts': [q], 'how': how}; open(f'{out}/{q}', 'wb').write(b)
    if music: print(f'music: {sum(map(len, music.values())) / 1e6:.1f} MB in {len(music)} files, loaded after the program and the data')
    for f in os.listdir(out):            # files of older builds
        if re.fullmatch(r'((wasm|pck)-[0-9a-f]{10}(-\d+)?|music-\w+-[0-9a-f]{10})\.(bin|json|wasm|ogg)', f) and f not in sum((x['parts'] for x in [*files.values(), *late.values()]), []): os.remove(f'{out}/{f}')
    for f in ('index.js', 'index.audio.worklet.js', 'index.audio.position.worklet.js'): shutil.copy(f'{raw}/{f}', out)
    for f in ('shell.js', 'shell.css', 'skip.webp', 'display.woff', 'body.woff', 'icon.png'): shutil.copy(f'{HERE}/{f}', out)
    build = {'version': time.strftime('%Y-%m-%d %H:%M', time.gmtime()), 'files': files, 'sizes': sizes, 'music': late}
    html = open(HERE + '/index.html').read().replace('/*BUILD*/{}', json.dumps(build)); head = ''
    if not art:
        head = '<link rel="manifest" href="manifest.webmanifest">\n<link rel="apple-touch-icon" href="icon-180.png">'
        for f in ('manifest.webmanifest', 'icon-180.png', 'icon-512.png', '_headers'): shutil.copy(f'{HERE}/{f}', out)
        names = sorted(f for f in os.listdir(out) if f not in ('sw.js', '_headers')); tag = hashlib.sha256(json.dumps(build).encode()).hexdigest()[:10]
        open(out + '/sw.js', 'w').write(open(HERE + '/sw.js').read().replace("'BUILD'", json.dumps(tag)).replace("['FILES']", json.dumps(names)))
        html = html.replace('<script>Shell.start();</script>', "<script>Shell.start(); if ('serviceWorker' in navigator) navigator.serviceWorker.register('sw.js').catch(() => {});</script>")
    open(out + '/index.html', 'w').write(html.replace('<!--HEAD-->', head)); shutil.rmtree(tmp)
    print('all files:', f"{sum(os.path.getsize(f'{out}/{f}') for f in os.listdir(out)) / 1e6:.1f} MB in {out}")
main()

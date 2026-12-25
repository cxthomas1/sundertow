#!/usr/bin/env python3
"""Builds the web version of the game.
    python3 web/build.py out_folder            for a web host such as Cloudflare: with install to the home screen and play without a connection
    python3 web/build.py out_folder --artifact for a claude.ai page: the same without those two
The game is exported from a copy, so nobody's files are touched and work in progress cannot change under it. Needs the Godot web export template."""
import base64, gzip, hashlib, json, os, re, shutil, subprocess, sys, tempfile, time

HERE = os.path.dirname(os.path.abspath(__file__)); GAME = os.path.join(os.path.dirname(HERE), 'game')
PART = 20 * 1000 * 1000                  # Cloudflare takes at most 25 MiB per file, so bigger ones are cut into parts
TEXT = 18 * 1000 * 1000                  # bytes per text file of a claude.ai page (a multiple of 3): 24 MB of base64

def patch(path, old, new):
    s = open(path).read()
    if new in s: return
    if s.count(old) != 1: sys.exit(f'build: cannot find the place to change in {path}: {old[:60]}')
    open(path, 'w').write(s.replace(old, new))

def main():
    out = os.path.abspath(sys.argv[1]); art = '--artifact' in sys.argv; tmp = tempfile.mkdtemp(prefix='webbuild-', dir=os.environ.get('WEB_TMP'))
    game = os.path.join(tmp, 'game'); raw = os.path.join(tmp, 'raw'); os.makedirs(raw); os.makedirs(out, exist_ok=True)
    shutil.copytree(GAME, game)
    # what the web version sets differently
    patch(game + '/project.godot', '[display]', '[autoload]\n\nWebLink="*res://src/app/web_link.gd"\n\n[audio]\n\ndriver/output_latency.web=90\n\n[display]')
    patch(game + '/src/input/device_input.gd', 'const SOFT := 0.55', 'static var touch: Object = null      # the touch controls of the web page, see app/web_link.gd\nconst SOFT := 0.55')
    patch(game + '/src/audio/audio_director.gd', '_music.append(_new_player("MusicDuck"))', '_music.append(_new_player("MusicDuck")); _music[i].playback_type = AudioServer.PLAYBACK_TYPE_STREAM')      # as a sample a whole track would be unpacked at once: a stop of a second or more on a phone
    s = open(game + '/src/input/device_input.gd').read()
    if 'touch.merge(f)' not in s:
        s = re.sub(r'(func poll\(\) -> InputFrame:.*?)\n\treturn f\n', r'\1\n\tif touch != null and device == "kb1": touch.merge(f)\n\treturn f\n', s, count=1, flags=re.S)
        assert 'touch.merge(f)' in s; open(game + '/src/input/device_input.gd', 'w').write(s)
    t = time.time(); r = subprocess.run(['godot', '--headless', '--path', game, '--export-release', 'Web', raw + '/index.html'], capture_output=True, text=True, timeout=300)
    log = r.stdout + r.stderr; bad = [l for l in log.splitlines() if 'SCRIPT ERROR' in l or 'Parse Error' in l or l.startswith('ERROR')]
    if bad or not os.path.exists(raw + '/index.pck'): sys.exit('build: export failed\n' + '\n'.join(bad[:12] or log.splitlines()[-12:]))
    print(f'export {time.time() - t:.0f} s')
    files, sizes = {}, {}
    for f in ('index.wasm', 'index.pck'):
        d = open(f'{raw}/{f}', 'rb').read(); n = f"{f.split('.')[1]}-{hashlib.sha256(d).hexdigest()[:10]}"; sizes[f] = len(d)
        if not art: z = gzip.compress(d, 9, mtime=0); parts, how, end = [z[i:i + PART] for i in range(0, len(z), PART)], 'gzip', 'bin'
        elif f == 'index.wasm': parts, how, end = [d], 'plain', 'wasm'
        else: parts, how, end = [b'"' + base64.b64encode(d[i:i + TEXT]) + b'"' for i in range(0, len(d), TEXT)], 'text', 'json'
        files[f] = {'parts': [f'{n}-{i}.{end}' for i in range(len(parts))], 'how': how}; print(f'{f}: {len(d) / 1e6:.1f} MB, to load {sum(map(len, parts)) / 1e6:.1f} MB in {len(parts)} part(s)')
        for q, b in zip(files[f]['parts'], parts): open(f'{out}/{q}', 'wb').write(b)
    for f in os.listdir(out):            # files of older builds
        if re.fullmatch(r'(wasm|pck)-[0-9a-f]{10}(-\d+)?\.(bin|json|wasm)', f) and f not in sum((x['parts'] for x in files.values()), []): os.remove(f'{out}/{f}')
    for f in ('index.js', 'index.audio.worklet.js', 'index.audio.position.worklet.js'): shutil.copy(f'{raw}/{f}', out)
    for f in ('shell.js', 'shell.css', 'skip.webp', 'display.woff', 'body.woff', 'icon.png'): shutil.copy(f'{HERE}/{f}', out)
    build = {'version': time.strftime('%Y-%m-%d %H:%M', time.gmtime()), 'files': files, 'sizes': sizes}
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

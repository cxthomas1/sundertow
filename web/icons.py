#!/usr/bin/env python3
"""Makes the icons of the web app from two drawings: icon.svg (whole square) and icon-mask.svg (the same, smaller, because Android cuts a circle or a rounded square out of it).
    python3 web/icons.py          needs node with playwright. Run it when a drawing has changed; the pictures are kept beside it.
Drawn from art/concepts/world/ui_logo.py, icon()."""
import os, subprocess, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
WANT = [('icon.svg', 'icon.png', 64), ('icon.svg', 'icon-180.png', 180), ('icon.svg', 'icon-192.png', 192), ('icon.svg', 'icon-512.png', 512), ('icon-mask.svg', 'icon-mask-192.png', 192), ('icon-mask.svg', 'icon-mask-512.png', 512)]
JS = """const {chromium}=require('playwright'),fs=require('fs');(async()=>{const b=await chromium.launch(),p=await b.newPage();for(const [s,d,n] of %s){await p.setViewportSize({width:n,height:n});await p.setContent('<style>*{margin:0}svg{display:block;width:100vw;height:100vh}</style>'+fs.readFileSync('%s/'+s,'utf8'));await p.screenshot({path:'%s/'+d})}await b.close()})()"""
with tempfile.TemporaryDirectory() as t:
    open(t + '/i.js', 'w').write(JS % ([list(w) for w in WANT], HERE, HERE))
    subprocess.run(['node', t + '/i.js'], check=True, env={**os.environ, 'NODE_PATH': subprocess.check_output(['npm', 'root', '-g'], text=True).strip()})
try:                                      # fewer bytes: these drawings have few colours
    from PIL import Image
    for _, d, n in WANT: Image.open(f'{HERE}/{d}').convert('RGB').quantize(96).save(f'{HERE}/{d}', optimize=True)
except ImportError: pass
for _, d, n in WANT: print(d, n, os.path.getsize(f'{HERE}/{d}'), 'bytes')

// usage: node render.mjs chars/x.js out.png [scale=1] [W=900] [H=1100]
import { createRequire } from 'module'; import fs from 'fs'; import path from 'path'; import url from 'url';
const require = createRequire('/opt/node22/lib/node_modules/'); let pw; try { pw = require('playwright') } catch { pw = createRequire(import.meta.url)('playwright') }
const [,, file, out, scale='1', W='900', H='1100', ov=''] = process.argv; const here = path.dirname(url.fileURLToPath(import.meta.url));
const lib = fs.readFileSync(path.join(here,'lib.glsl'),'utf8'), eng = fs.readFileSync(path.join(here,'engine.js'),'utf8');
const def = (await import(url.pathToFileURL(path.resolve(file)))).default; if (ov) Object.assign(def, JSON.parse(ov));
const b = await pw.chromium.launch({ args:['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--disable-gpu-watchdog'] });
const p = await b.newPage(); p.on('console', m => console.log(m.text())); p.on('pageerror', e => console.log('PAGEERR', e.message));
await p.setContent('<canvas id=c></canvas>'); await p.addScriptTag({ content: eng });
const t0 = Date.now(); const r = await p.evaluate(a => window.renderChar(a), { def, lib, scale:+scale, W:+W, H:+H });
if (r.err) { console.log(r.err); await b.close(); process.exit(1) }
fs.writeFileSync(out, Buffer.from(r.png.split(',')[1],'base64')); console.log('ok', out, ((Date.now()-t0)/1000).toFixed(1)+'s'); await b.close();

/* The switches for known faults of browsers and engine (web/shell.js, "ways around known faults"), with the real game in Chromium.
 *   NODE_PATH=$(npm root -g) node web/test/ways.js <folder of a build for a web host> [folder for pictures]
 * It shows that the switches do what they say. It cannot show that they cure an iPhone or an Android phone: the faults do not happen here. Takes about three minutes. */
'use strict';
const { chromium } = require('playwright'), fs = require('fs'), path = require('path'), http = require('http'), zlib = require('zlib');
const [dir, pics] = process.argv.slice(2), zz = ms => new Promise(r => setTimeout(r, ms)); let bad = 0; const ok = (n, yes, s = '') => { if (!yes) bad++; console.log((yes ? 'pass  ' : 'FAIL  ') + n + '  ' + s); };
const IPHONE = 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1', ANDROID = 'Mozilla/5.0 (Linux; Android 15; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Mobile Safari/537.36';
(async () => {
	const kinds = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.webmanifest': 'application/manifest+json' }, asked = [];
	const srv = http.createServer((q, a) => { const n = path.basename(q.url.split('?')[0]) || 'index.html', f = path.join(dir, n); asked.push(n); if (!fs.existsSync(f)) { a.writeHead(404); a.end(); return; } a.writeHead(200, { 'Content-Type': kinds[path.extname(f)] || 'application/octet-stream' }); a.end(fs.readFileSync(f)); }); await new Promise(r => srv.listen(0, r));
	const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--autoplay-policy=no-user-gesture-required'] }), home = `http://127.0.0.1:${srv.address().port}/`;
	const phone = async (ua, init, arg) => { const c = await b.newContext({ viewport: { width: 844, height: 390 }, hasTouch: true, isMobile: true, userAgent: ua }); await c.addInitScript(() => { window.plays = 0; const s = AudioBufferSourceNode.prototype.start; AudioBufferSourceNode.prototype.start = function (...a) { plays++; return s.apply(this, a); }; }); if (init) await c.addInitScript(init, arg); return c; };
	const open = async (c, hash = '') => { const p = await c.newPage(); p.errors = []; p.on('pageerror', e => p.errors.push(e.message)); p.on('console', m => { if (m.type() === 'error' && !/rim\.gdshader|stencil/.test(m.text())) p.errors.push(m.text().slice(0, 160)); }); await p.goto(home + hash); return p; };
	const up = p => p.waitForFunction(() => window.Shell && Shell.ready, null, { timeout: 90000 }), get = (p, f) => p.evaluate(f), shot = async (p, n) => { if (pics) await p.screenshot({ path: `${pics}/way_${n}.png` }); };
	const fight = async p => { await zz(1500); await p.touchscreen.tap(420, 200); await zz(3500); await p.touchscreen.tap(310, 65); await zz(4500); await p.touchscreen.tap(650, 355); await p.waitForFunction(() => !document.body.classList.contains('menu'), null, { timeout: 60000 }); await zz(6000); };
	const only = process.env.ONLY || 'sound skin figures brotli';

	if (only.includes('sound')) {
		const c = await phone(IPHONE); let p = await open(c); await up(p); ok('iPhone: short sounds start as samples', await get(p, () => Shell.ways.sound) === 'sample'); await fight(p); const n = await get(p, () => plays); ok('they are played by the browser', n > 0, `${n} so far`);
		ok('the page notes that a match runs', await get(p, () => !!localStorage.getItem('hypergiant.alive'))); p.goto('chrome://crash').catch(() => {}); await zz(1500); await p.close().catch(() => {});
		p = await open(c); await up(p); ok('after a crash in a match: the engine mixes them', await get(p, () => Shell.ways.sound) === 'stream'); await fight(p); const m = await get(p, () => plays); ok('the browser plays none any more', m === 0, `${m}`); await shot(p, 'stream');
		await p.close({ runBeforeUnload: false }); p = await open(c); ok('and it stays so', await get(p, () => Shell.ways.sound) === 'stream'); await p.close(); p = await open(c, '#sound='); ok('#sound= takes it back', await get(p, () => Shell.ways.sound) === 'sample'); await c.close();
		const d = await phone(IPHONE); p = await open(d); await up(p); await fight(p); await p.reload(); ok('leaving a match in a normal way is no crash', await get(p, () => Shell.ways.sound) === 'sample'); await d.close();
	}
	if (only.includes('skin')) {
		const c = await phone(ANDROID); let p = await open(c); await up(p); const w = await get(p, () => Shell.ways); ok('Android: programs that bend figures are new at every start', w.skin === 'fresh' && w.fresh > 0, `${w.fresh} programs`); await shot(p, 'fresh'); ok('no errors', p.errors.length === 0, p.errors[0]); await p.close();
		p = await open(c, '#skin=cache'); await up(p); const v = await get(p, () => Shell.ways); ok('#skin=cache switches it off', v.skin === 'cache' && !v.fresh); await c.close();
	}
	if (only.includes('figures')) {
		const c = await phone(IPHONE); let p = await open(c); await up(p); await zz(1500); await get(p, () => { const g = document.getElementById('canvas').getContext('webgl2'); g.getExtension('WEBGL_lose_context').loseContext(); }); await zz(1500); await shot(p, 'lost');
		ok('picture lost in a menu: a card with a button', await get(p, () => document.body.classList.contains('failed'))); await p.reload(); await up(p); ok('from then on the large figures stand still', await get(p, () => Shell.ways.figures) === 'still'); await zz(1500); await p.touchscreen.tap(420, 200); await zz(3500); await shot(p, 'still_1'); await zz(900); await shot(p, 'still_2'); await p.touchscreen.tap(310, 65); await zz(4500); await shot(p, 'still_select'); await c.close();
	}
	if (only.includes('brotli')) {
		const name = fs.readdirSync(dir).filter(f => f.endsWith('.br.bin')).sort(), want = name.reduce((n, f) => n + fs.statSync(path.join(dir, f)).size, 0), plain = zlib.brotliDecompressSync(Buffer.concat(name.map(f => fs.readFileSync(path.join(dir, f))))); // this Chromium cannot unpack brotli for a page, so a stand-in takes the packed bytes, counts them and gives what node unpacked
		const stand = broken => { const Real = DecompressionStream; window.DecompressionStream = class { constructor(f) { if (f !== 'brotli') return new Real(f); let n = 0; const t = new TransformStream({ transform(b) { n += b.length; }, async flush(c) { window.packed = n; if (broken) throw new Error('damaged'); const x = new XMLHttpRequest(); x.open('GET', '__plain'); x.responseType = 'arraybuffer'; await new Promise(r => { x.onload = r; x.send(); }); c.enqueue(new Uint8Array(x.response)); } }); return t; } }; };
		for (const broken of [false, true]) {
			const c = await phone(IPHONE, stand, broken); await c.route('**/__plain', r => r.fulfill({ body: plain })); asked.length = 0; const p = await open(c); await up(p); const br = asked.filter(f => f.endsWith('.br.bin')).length, gz = asked.filter(f => /^wasm.*\.bin$/.test(f) && !f.endsWith('.br.bin')).length;
			if (!broken) ok('a browser with brotli loads the small packing', await get(p, () => window.packed) === want && br > 0, `${(want / 1e6).toFixed(1)} MB, asked for gzip ${gz} times (the service worker of this browser)`); else ok('it does not come out right: once more with gzip, and the game starts', br > 0 && gz > 0 && await get(p, () => localStorage.getItem('hypergiant.nobrotli')) === '1'); await c.close();
		}
	}
	console.log(bad ? `${bad} failed` : 'all passed'); await b.close(); srv.close(); process.exit(bad ? 1 : 0);
})();

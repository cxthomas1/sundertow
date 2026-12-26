/* The page around the game: loads it, gives the picture its size, draws the touch controls and wakes the sound.
 * The other half is game/src/app/web_link.gd. Page -> game: Shell.onpad(x, y, bits, flick, way x, way y) and Shell.onpress(name, value). Game -> page: Shell.screen(name), pad(json), edit(), reset_pad(), keep_size(step), stats(text).
 * The touch controls themselves: pad.js.
 * The two big files (program and data) come in parts, see build.py: packed with gzip for a web host, which takes at most 25 MB per file,
 * or, for a claude.ai page, which takes no data packages, the program as it is and the data as text (base64). They are put together while they load. */
'use strict';
const Shell = (() => {
	const $ = id => document.getElementById(id);
	const build = window.SHELL_BUILD, body = document.body, canvas = $('canvas');

	// ---------- ways around known faults of browsers and engine (docs/research/future/05-engine-and-technology.md, 2.2). All switches are here. In the address, for example #sound=stream, they are set by hand and kept on the device; #sound= takes it back
	//   sound: sample = the browser plays the short sounds itself, at once. stream = the engine mixes them, about 0.1 s later. An iPhone page can crash after 10 to 30 minutes with samples (Godot issue 116750): there it changes to stream by itself after the first crash
	//   skin: fresh = the programs that bend the figures are new at every start. cache = the browser may keep them. On some Android phones figures vanish from the second start on (issues 110197, 122256)
	//   figures: live = the large figures in the menus move. still = they are drawn once. Some iPhones lose the picture with a second 3D view (issue 100272): after the first loss there they stand still
	const ios = /iP(hone|ad|od)/.test(navigator.userAgent) || (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1), android = /Android/.test(navigator.userAgent);
	const note = (k, v) => { try { if (v === undefined) return localStorage.getItem('hypergiant.' + k) || ''; v ? localStorage.setItem('hypergiant.' + k, v) : localStorage.removeItem('hypergiant.' + k); } catch (_) {} return ''; };
	const ways = { sound: 'sample', skin: android ? 'fresh' : 'cache', figures: 'live' }; for (const k in ways) { const m = new RegExp('[#&]' + k + '=(\\w*)').exec(location.hash); if (m) note('way.' + k, m[1]); ways[k] = note('way.' + k) || ways[k]; }
	const alive = on => { if (ios) note('alive', on ? String(Date.now()) : ''); }; // stands there while a match is on the glass. Still there at the start = the page died in the middle of it
	if (ios && note('alive') && !note('way.sound')) { ways.sound = 'stream'; note('way.sound', 'stream'); console.warn('The last visit ended in a crash: short sounds are now mixed by the engine.'); } alive(false);
	if (ways.skin === 'fresh' && window.WebGL2RenderingContext) { // a number of its own in the source: a kept program of an earlier start does not fit any more
		const P = WebGL2RenderingContext.prototype, plain = P.transformFeedbackVaryings, u = 'fresh_' + Math.random().toString(36).slice(2, 10);
		P.transformFeedbackVaryings = function (prog, ...a) {
			for (const s of this.getAttachedShaders(prog) || []) {
				if (this.getShaderParameter(s, this.SHADER_TYPE) !== this.VERTEX_SHADER) continue; const old = this.getShaderSource(s), now = old.includes(u) ? old : old.replace(/void\s+main\s*\(\s*\)\s*\{/, m => `uniform highp float ${u};\n${m}\nif (${u} != 0.0) gl_Position = vec4(${u});\n`);
				if (now === old) continue; this.shaderSource(s, now); this.compileShader(s); if (!this.getShaderParameter(s, this.COMPILE_STATUS)) { this.shaderSource(s, old); this.compileShader(s); } else ways.fresh = (ways.fresh || 0) + 1;
			}
			return plain.call(this, prog, ...a);
		};
	}

	// ---------- sound: browsers start it only after a touch, and phones stop it after a call or a locked screen
	const ears = []; let quiet = false; // quiet = the page is hidden
	for (const n of ['AudioContext', 'webkitAudioContext']) {
		const Real = window[n]; if (!Real) continue;
		window[n] = class extends Real { constructor(...a) { super(...a); ears.push(this); this.addEventListener('statechange', () => { if (this.state === 'interrupted') away(); }); } }; // interrupted: Safari, a call or an alarm took the sound
	}
	const wake = () => { if (!quiet) for (const c of ears) if (c.state !== 'running' && c.state !== 'closed') c.resume().catch(() => c.suspend().then(() => c.resume()).catch(() => {})); };
	const hush = () => { for (const c of ears) if (c.state === 'running') c.suspend().catch(() => {}); };
	for (const e of ['pointerup', 'touchend', 'keydown', 'click']) addEventListener(e, wake, { capture: true, passive: true });
	const press = (name, value) => { if (api.onpress) api.onpress(name, value); };

	// ---------- the page is put away: a call, another app, a locked screen. The match pauses, the sound stops. Back again: silent until it may sound, at the latest with the next tap
	const away = () => press('away');
	const hide = () => { if (quiet) return; quiet = true; if (window.Pad) Pad.drop(); alive(false); away(); hush(); sleepy(); };
	const back = () => { if (document.hidden) return; quiet = false; wake(); awake(); alive(wanted); };
	document.addEventListener('visibilitychange', () => document.hidden ? hide() : back()); addEventListener('pagehide', hide); addEventListener('pageshow', back); addEventListener('focus', back); addEventListener('blur', () => { if (window.Pad) Pad.drop(); });

	// the screen of the phone stays on during a match
	let lock = null, wanted = false;
	const awake = async () => { if (!wanted || lock || document.hidden || !navigator.wakeLock) return; try { const l = await navigator.wakeLock.request('screen'); if (!wanted) { l.release(); return; } lock = l; l.addEventListener('release', () => { if (lock === l) lock = null; }); } catch (_) {} };
	const sleepy = () => { const l = lock; lock = null; if (l) l.release().catch(() => {}); };

	// ---------- files
	const net = window.fetch.bind(window), shelf = build.tag && window.caches ? caches.open('game-' + build.tag).catch(() => null) : null;
	const get = async (n, o) => { // the big files go straight onto the shelf of the service worker (sw.js), so that it does not load them a second time
		const r = await net(n, o); if (shelf && r.ok && !(navigator.serviceWorker && navigator.serviceWorker.controller) && /\.(bin|ogg)$/.test(String(n))) { const c = r.clone(); shelf.then(s => s && s.put(String(n), c)).catch(() => {}); }
		return r;
	};
	const chain = names => { // several files read as one stream
		let i = 0, now = null;
		return new ReadableStream({ async pull(c) {
			for (;;) {
				if (!now) { if (i >= names.length) { c.close(); return; } const r = await get(names[i++]); if (!r.ok) throw new Error('missing file ' + names[i - 1]); now = r.body.getReader(); }
				const { done, value } = await now.read(); if (!done) { c.enqueue(value); return; } now = null;
			}
		} });
	};
	const from64 = () => {
		const val = new Uint8Array(256).fill(255); [...'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'].forEach((c, i) => { val[c.charCodeAt(0)] = i; }); let acc = 0, n = 0;
		return new TransformStream({ transform(b, c) {
			const out = new Uint8Array((b.length * 3 >> 2) + 3); let o = 0;
			for (let i = 0; i < b.length; i++) { const v = val[b[i]]; if (v === 255) continue; acc = acc << 6 | v; n += 6; if (n >= 8) { n -= 8; out[o++] = acc >> n & 255; acc &= (1 << n) - 1; } }
			c.enqueue(out.subarray(0, o));
		} });
	};
	const small = (() => { try { new DecompressionStream('brotli'); return !note('nobrotli'); } catch (_) { return false; } })(); // brotli is 3 MB less for the engine, but only few browsers unpack it for a page (sw.js asks the same)
	const brotli = names => { // if it does not come out right, once more with gzip
		const r = chain(names).pipeThrough(new DecompressionStream('brotli')).getReader(), bad = e => { note('nobrotli', '1'); console.error('brotli', e); location.reload(); return new Promise(() => {}); };
		return new ReadableStream({ async pull(c) { const { done, value } = await r.read().catch(bad); done ? c.close() : c.enqueue(value); } });
	};
	const unpack = f => { if (f.br && small) return brotli(f.br); const s = chain(f.parts); return f.how === 'gzip' ? s.pipeThrough(new DecompressionStream('gzip')) : f.how === 'text' ? s.pipeThrough(from64()) : s; };
	window.fetch = (what, o) => {
		const name = String(what.url || what).split('/').pop().split('?')[0], f = build.files && build.files[name];
		if (!f) return get(what, o);
		return Promise.resolve(new Response(unpack(f), { status: 200, headers: { 'Content-Type': name.endsWith('.wasm') ? 'application/wasm' : 'application/octet-stream' } }));
	};

	// ---------- music: comes after the program and the data, while the game already gets ready. audio_director.gd asks for it by name and gets the bytes, or null if they did not come: then it asks again later.
	const music = (name, back) => {
		const f = build.music && build.music[name]; if (!f) return false;
		new Response(unpack(f)).arrayBuffer().then(b => { mark('music ' + name); back(name, b); }, () => back(name, null)); return true;
	};

	// ---------- picture
	const coarse = matchMedia('(pointer: coarse)'), root = document.documentElement, installed = () => navigator.standalone === true || ['fullscreen', 'standalone'].some(m => matchMedia(`(display-mode: ${m})`).matches);
	let touch = coarse.matches || /[#&]touch/.test(location.hash), tall = false, upright = false, screen_ = 'loading', room = '{}';
	/* what the phone itself needs at the edges. An iPhone says the same on both sides; only the side with the camera is really covered, half way up */
	function insets() {
		const p = getComputedStyle($('probe')), v = n => parseFloat(p['padding' + n]) || 0; const o = { t: v('Top'), r: v('Right'), b: v('Bottom'), l: v('Left') };
		if (o.l > 20 && o.l === o.r) { const a = window.orientation !== undefined ? +window.orientation : screen.orientation ? screen.orientation.angle : 90; if (a === 90) o.r = 14; else o.l = 14; }
		return o;
	}
	function layout() {
		const W = innerWidth, H = innerHeight, e = insets(); tall = touch && H > W; if (!tall) upright = false;
		body.classList.toggle('tall', tall); body.classList.toggle('touch', touch); const turn = tall && !upright && !body.classList.contains('loading'); if (turn && $('turn').hidden) away(); $('turn').hidden = !turn;
		// wide: the picture fills the window, from 5:4 to 2.9:1. Upright: 16:9 at the top, the controls below
		const top = tall ? e.t : 0; let w = W, h = tall ? W * 9 / 16 : H; if (!tall) { w = Math.min(W, H * 2.9); h = Math.min(H, W / 1.25); }
		const box = { x: (W - w) / 2, y: tall ? top : (H - h) / 2, w, h }, p = $('picture').style; p.width = w + 'px'; p.height = h + 'px'; p.left = box.x + 'px'; p.top = box.y + 'px';
		const dpr = Math.min(devicePixelRatio || 1, (touch ? weak ? 810 : 1080 : 1440) / h), cw = Math.max(320, Math.round(w * dpr)), ch = Math.max(180, Math.round(h * dpr));
		if (canvas.width !== cw || canvas.height !== ch) { canvas.width = cw; canvas.height = ch; }
		const rest = H - h - top - 8, k = tall ? Math.max(0.78, Math.min(1.4, W / 354, rest / 400)) : Math.max(0.8, Math.min(1.25, H / 390));
		const cover = (side, free) => Math.max(0, side - free); // the stick stands 48 points from the edge, the buttons 9: only what is missing is added
		if (window.Pad) Pad.layout({ w: W, h: H, k, tall, box, left: tall ? 0 : cover(e.l, 48 * k), right: tall ? 0 : cover(e.r, 9 * k), low: tall ? Math.max(e.b, (rest - 330 * k) * 0.42) : cover(e.b, 26 * k) });
		const c = $('pause').style; c.right = 8 + Math.min(12, tall ? 0 : e.r) + 'px'; c.top = (tall ? box.y + h + 8 : 8 + e.t) + 'px'; const q = $('corner').style; q.right = 8 + (tall ? 0 : Math.min(12, e.r)) + 'px'; q.top = (tall ? box.y + h + 8 : 8 + e.t) + 'px';
		// what the game has to know about the glass
		const f = v => Math.round(v * 1000) / 1000; room = JSON.stringify({ safe: tall ? [0, 0, 0, 0] : [f(e.l / w), f(e.t / h), f(e.r / w), f(e.b / h)], thumbs: touch && window.Pad ? Pad.between().map(f) : [0, 1], low: touch && window.Pad ? f(Pad.low()) : 0, fighter: touch ? f(Math.max(1, Math.min(1.35, 468 / h))) : 0, places: touch && window.Pad && !tall ? Pad.places() : {} });
		if (room !== told) { told = room; press('room', room); }
		corner();
	}
	let told = '';

	// ---------- touch controls
	if (window.Pad) { Pad.tell.send = (x, y, b, flick, wx, wy) => { if (api.onpad) api.onpad(x, y, b, flick, wx, wy); }; Pad.tell.moved = layout; }
	const show = () => { $('pad').hidden = !touch || screen_ === 'loading'; };
	let held = 0; // a short press pauses, holding it for a second shows how fast the game runs
	$('pause').addEventListener('pointerdown', () => { held = setTimeout(() => { held = 0; press('stats'); }, 900); });
	$('pause').addEventListener('pointerup', () => { if (held) { clearTimeout(held); held = 0; press('pause'); } });
	$('pause').addEventListener('pointercancel', () => { clearTimeout(held); held = 0; });
	// no zoom, no scrolling, no menu after a long press, no swipe back in Safari
	for (const e of ['touchstart', 'touchmove', 'gesturestart', 'gesturechange', 'contextmenu', 'dblclick', 'selectstart']) document.addEventListener(e, x => { if (x.cancelable && !(e.startsWith('touch') && x.target.closest && x.target.closest('#canvas, a, button, .sheet'))) x.preventDefault(); }, { passive: false });
	addEventListener('wheel', e => { if (e.ctrlKey && e.cancelable) e.preventDefault(); }, { passive: false });
	function setTouch(on) { if (touch === on) return; touch = on; if (window.Pad) Pad.drop(); show(); press(on ? 'touch' : 'no_touch'); layout(); }
	addEventListener('pointerdown', e => { if (e.pointerType === 'touch') setTouch(true); guard(); }, true);
	addEventListener('keydown', e => { if (e.isTrusted && !coarse.matches) setTouch(false); }, true);
	addEventListener('gamepadconnected', () => setTouch(false)); addEventListener('gamepaddisconnected', () => setTouch(coarse.matches));

	// ---------- the back button and the back gesture of the phone: one step back in the game. At the title they leave the page as everywhere
	let guarded = false;
	const guard = () => { if (guarded || !touch || screen_ === 'title' || screen_ === 'loading') return; guarded = true; history.pushState({ game: 1 }, ''); };
	addEventListener('popstate', () => { guarded = false; if (screen_ === 'title' || screen_ === 'loading') return; if (!$('card').hidden) $('card').hidden = true; else if (window.Pad && Pad.editing) Pad.done(); else press('back'); guard(); });

	// ---------- full screen (Android, tablets, computers) or the way to the home screen (iPhone, which has no full screen for pages)
	const can = root.requestFullscreen || root.webkitRequestFullscreen, isFull = () => document.fullscreenElement || document.webkitFullscreenElement; let offer = null;
	addEventListener('beforeinstallprompt', e => { e.preventDefault(); offer = e; corner(); }); addEventListener('appinstalled', () => { offer = null; corner(); });
	async function goFull() { try { if (isFull()) { (document.exitFullscreen || document.webkitExitFullscreen).call(document); return; } await can.call(root, { navigationUI: 'hide' }); } catch (_) { return; } try { await screen.orientation.lock('landscape'); } catch (_) {} canvas.focus(); }
	function corner() { // only where no plate of the game stands: always at the title, else beside the 16:9 middle
		const free = screen_ === 'title' || !tall && (innerWidth - innerHeight * 16 / 9) / 2 > 58 || tall, menu = !['match', 'loading'].includes(screen_); $('full').hidden = !can || installed() && !isFull(); $('install').hidden = !(screen_ === 'title' && (offer || ios && !installed()));
		$('corner').hidden = !menu || !free || !touch || ($('full').hidden && $('install').hidden); $('turnfull').hidden = !can || !!isFull() || ios;
	}
	const card = (head, html, word = 'OK', then = null) => { $('cardhead').textContent = head; $('cardtext').innerHTML = html; $('cardok').textContent = word; $('cardok').onclick = then || (() => { $('card').hidden = true; canvas.focus(); }); $('card').hidden = false; };
	$('full').addEventListener('click', goFull); $('turnfull').addEventListener('click', goFull); $('upright').addEventListener('click', () => { upright = true; layout(); });
	$('install').addEventListener('click', async () => {
		if (offer) { const o = offer; offer = null; try { o.prompt(); await o.userChoice; } catch (_) {} corner(); return; }
		card('PUT IT ON YOUR HOME SCREEN', '<p>Then the game fills the whole screen and starts without a network too.</p><ol><li>Tap the Share button of Safari. In newer versions it is behind the three dots.</li><li>Choose Add to Home Screen.</li><li>Start the game with its new icon.</li></ol>');
	});
	for (const e of ['fullscreenchange', 'webkitfullscreenchange']) document.addEventListener(e, () => { layout(); setTimeout(layout, 300); });

	// ---------- how much this device can take: how large the 3D picture is at the start. The game lowers it when a match is slow (picture_size.gd) and says so; that is kept until the next version
	const memory = navigator.deviceMemory || (coarse.matches ? 4 : 8), weak = coarse.matches && (memory <= 3 || (navigator.hardwareConcurrency || 8) <= 4 && !ios); let kept = null; try { kept = JSON.parse(localStorage.getItem('hypergiant.size')); } catch (_) {}
	const first = kept && kept.version === build.version ? kept.step : weak ? 1 : 0;
	const fast = () => { let n = 0, a = 0; const f = t => { if (!n++) a = t; if (n < 40) requestAnimationFrame(f); else if (39000 / (t - a) > 100) press('fast_screen'); }; requestAnimationFrame(f); };

	// ---------- a new version waits beside the old one (sw.js) and takes over at the next start, before anything is loaded
	async function fresh() {
		if (!build.tag || !('serviceWorker' in navigator) || sessionStorage.getItem('fresh') === build.tag) return;
		const reg = await Promise.race([navigator.serviceWorker.getRegistration(), new Promise(r => setTimeout(r, 700))]); if (!reg || !reg.waiting || !navigator.serviceWorker.controller) return;
		sessionStorage.setItem('fresh', build.tag); say('Getting the new version'); await new Promise(r => { navigator.serviceWorker.addEventListener('controllerchange', () => { location.reload(); }, { once: true }); reg.waiting.postMessage('go'); setTimeout(r, 4000); });
	}
	// register() alone does not look for a new version once there is one, so ask
	const later = () => { if (build.tag && 'serviceWorker' in navigator) navigator.serviceWorker.register('sw.js', { updateViaCache: 'none' }).then(r => r.update()).catch(() => {}); if (installed() && navigator.storage && navigator.storage.persist) navigator.storage.persist().catch(() => {}); };

	// ---------- start
	let t0 = performance.now(), over = false; const times = {}, mark = n => { if (!(n in times)) times[n] = Math.round(performance.now() - t0); };
	const say = s => { $('note').textContent = s; };
	const fail = (m, head = 'THE GAME CANNOT START') => { console.error(m); body.classList.add('failed'); if (window.Pad) Pad.drop(); card(head, `<p>${String(m).replace(/[<&]/g, '')}</p>`, 'TRY AGAIN', () => location.reload()); };
	const api = {
		onpad: null, onpress: null, ready: 0, build, music, ways, times, first_size: first, // times: milliseconds since the page began: here (program and data), running (first word from the game), title, music
		get touch() { mark('running'); return touch; }, get room() { return room; },
		/* the game tells which screen it shows */
		screen(name) {
			screen_ = name; body.classList.toggle('menu', name !== 'match'); wanted = name === 'match'; if (wanted) awake(); else sleepy(); alive(wanted);
			if (!over) { over = true; body.classList.remove('loading'); mark(name); api.ready = times[name]; console.info('start:', JSON.stringify(times)); setTimeout(later, 1500); fast(); }
			if (window.Pad) { if (Pad.editing) Pad.done(); Pad.drop(); } show(); layout();
			if (name === 'title' && guarded) { guarded = false; history.back(); } // nothing left to go back to in the game
		},
		pad(json) { if (window.Pad) Pad.game(JSON.parse(json)); }, edit() { if (window.Pad && touch) Pad.edit(); }, reset_pad() { if (window.Pad) Pad.reset(); },
		keep_size(step) { try { localStorage.setItem('hypergiant.size', JSON.stringify({ version: build.version, step })); } catch (_) {} },
		stats(s) { const o = $('stats'); o.hidden = !s; if (s) o.textContent = s; },
		async start() {
			layout(); addEventListener('resize', layout); addEventListener('orientationchange', () => { layout(); for (const t of [120, 400, 900]) setTimeout(layout, t); });
			await fresh().catch(() => {});
			const lacks = Engine.getMissingFeatures({ threads: false });
			if (lacks.length || typeof DecompressionStream === 'undefined') { fail('This browser is too old for the game. Please update it, or use Safari 16.4 or newer, Chrome or Firefox.'); return; }
			new Engine({ args: [], canvasResizePolicy: 0, executable: 'index', experimentalVK: false, fileSizes: build.sizes, focusCanvas: true, gdextensionLibs: [], ensureCrossOriginIsolationHeaders: false })
				.startGame({ onProgress(now, all) { const k = all > 0 ? now / all : 0; if (k >= 1) mark('here'); $('fill').style.width = Math.round(k * 100) + '%'; say(k < 1 ? `Loading ${Math.round(k * 100)}%` : 'Starting the game'); } })
				.catch(e => fail('Something did not arrive: ' + (e && e.message || e) + '. Is there a network?'));
			addEventListener('webglcontextlost', e => { e.preventDefault(); e.stopImmediatePropagation(); if (ios && screen_ !== 'match' && !note('way.figures')) note('way.figures', 'still'); alive(false); fail('The phone needed its memory for something else. Your settings are kept.', 'THE PICTURE WAS LOST'); }, true);
		}
	};
	return api;
})();
window.Shell = Shell;

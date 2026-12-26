/* The page around the game: loads it, gives the picture its size, draws the touch controls and wakes the sound.
 * The other half is game/src/app/web_link.gd. Page -> game: Shell.onpad(x, y, bits) and Shell.onpress(name). Game -> page: Shell.screen(name), Shell.stats(text).
 * The two big files (program and data) come in parts, see build.py: packed with gzip for a web host, which takes at most 25 MB per file,
 * or, for a claude.ai page, which takes no data packages, the program as it is and the data as text (base64). They are put together while they load. */
'use strict';
const Shell = (() => {
	const $ = id => document.getElementById(id);
	const build = window.SHELL_BUILD, body = document.body, canvas = $('canvas');

	// ---------- sound: browsers start it only after a touch, and phones stop it after a call or a locked screen
	const ears = [];
	for (const n of ['AudioContext', 'webkitAudioContext']) {
		const Real = window[n]; if (!Real) continue;
		window[n] = class extends Real { constructor(...a) { super(...a); ears.push(this); } };
	}
	const wake = () => { for (const c of ears) if (c.state !== 'running' && c.state !== 'closed') c.resume().catch(() => {}); };
	for (const e of ['pointerup', 'touchend', 'keydown', 'click']) addEventListener(e, wake, { capture: true, passive: true });

	// ---------- files
	const get = window.fetch.bind(window);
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
	const unpack = f => { const s = chain(f.parts); return f.how === 'gzip' ? s.pipeThrough(new DecompressionStream('gzip')) : f.how === 'text' ? s.pipeThrough(from64()) : s; };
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
	const coarse = matchMedia('(pointer: coarse)');
	let touch = coarse.matches || /[#&]touch/.test(location.hash), wide = true, screen_ = 'loading';
	function layout() {
		const W = innerWidth, H = innerHeight, probe = getComputedStyle($('stats'));
		wide = !touch || W >= H; body.classList.toggle('wide', wide); body.classList.toggle('tall', !wide); body.classList.toggle('touch', touch);
		const top = wide ? 0 : Math.max(0, parseFloat(probe.top) - 6) || 0;
		const w = Math.min(W, (wide ? H : H * 0.5) * 16 / 9), h = w * 9 / 16, p = $('picture').style;
		p.width = w + 'px'; p.height = h + 'px'; p.left = (W - w) / 2 + 'px'; p.top = (wide ? (H - h) / 2 : top) + 'px';
		const dpr = Math.min(devicePixelRatio || 1, (touch ? 1080 : 1440) / h), cw = Math.max(320, Math.round(w * dpr)), ch = Math.round(cw * 9 / 16);
		if (canvas.width !== cw || canvas.height !== ch) { canvas.width = cw; canvas.height = ch; }
		const room = H - h - top - 8; body.style.setProperty('--room', (wide ? H : room) + 'px');
		const k = wide ? Math.max(0.74, Math.min(1.25, H / 390)) : Math.max(0.78, Math.min(1.4, W / 354, room / 400));
		document.documentElement.style.setProperty('--k', k); place(k, W, H, room);
	}

	// ---------- touch controls. Places are measured from the lower right corner of the screen, in points at a 390 point high phone.
	const KEYS = [
		{ id: 'attack', bit: 1, name: 'ATTACK', size: 92, wide: [148, 70], tall: [140, 96], c: '--tomato', d: '--tomato2', icon: 34, svg: '<path d="M5 9c0-2 3-3 4-1 0-3 4-3 4 0 1-2 4-2 4 1 2-1 3 0 3 2v5c0 3-3 5-7 5s-8-2-8-6z"/><path d="M4 12h9v3H4z"/>' },
		{ id: 'heavy', bit: 2, name: 'HEAVY', size: 74, wide: [106, 158], tall: [150, 192], c: '--yellow', d: '#E2A234', icon: 28, svg: '<path d="M12 1l3 6 7-2-3 6 5 4-7 1 1 7-6-4-6 4 1-7-7-1 5-4-3-6 7 2z"/>' },
		{ id: 'special', bit: 4, name: 'SPECIAL', size: 74, wide: [56, 92], tall: [52, 146], c: '--blue', d: '#1C5FC0', icon: 28, svg: '<path d="M14 1L4 14h6l-1 9 11-14h-7z"/>' },
		{ id: 'jump', bit: 8, name: 'JUMP', size: 76, wide: [236, 112], tall: [62, 52], c: '--green', d: '#177A4C', icon: 28, svg: '<path d="M12 2l10 10h-6v9H8v-9H2z"/>' },
		{ id: 'shield', bit: 16, name: 'SHIELD', size: 66, wide: [42, 178], tall: [60, 240], c: '--mint', d: '#3FB4CC', icon: 24, svg: '<path d="M12 1l9 4v7c0 5-4 9-9 11-5-2-9-6-9-11V5z"/>' },
		{ id: 'grab', bit: 32, name: 'GRAB', size: 62, wide: [184, 214], tall: [146, 276], c: '--violet', d: '#4A3C63', icon: 24, svg: '<path d="M4 3h4v8l4-3 4 3V3h4v10c0 5-3 8-8 8s-8-3-8-8z"/>' }];
	const col = c => c.startsWith('--') ? `var(${c})` : c;
	$('keys').innerHTML = KEYS.map(q => `<button type="button" class="key" id="k_${q.id}" style="--c:${col(q.c)};--d:${col(q.d)};--i:${q.icon}px"><svg viewBox="0 0 24 24" aria-hidden="true">${q.svg}</svg><span>${q.name}</span></button>`).join('');
	let home = [0, 0], R = 52;
	function place(k, W, H, room) {
		const cs = getComputedStyle($('pause')), sr = parseFloat(cs.right) - 8 || 0, low = wide ? 0 : Math.max(26, (room - 330 * k) * 0.42);
		for (const q of KEYS) { const s = $('k_' + q.id).style, [x, y] = wide ? q.wide : q.tall; s.width = s.height = q.size * k + 'px'; s.right = sr + (x - q.size / 2) * k + 'px'; s.bottom = low + (y - q.size / 2) * k + 'px'; }
		const z = $('stickzone').getBoundingClientRect(); R = 50 * k; home = [Math.max(sr, 0) + (wide ? 112 : 92) * k, z.height - low - (wide ? 104 : 128) * k]; ring(home); knob(0, 0);
	}
	const ring = p => { $('ring').style.left = p[0] + 'px'; $('ring').style.top = p[1] + 'px'; };
	const knob = (x, y) => { $('knob').style.transform = `translate(${x * R}px, ${y * R}px)`; };

	// every finger holds one thing: the stick, or the keys it is on. A finger may slide from key to key.
	const fingers = new Map(); let sx = 0, sy = 0, bits = 0, sent = '';
	const tell = () => { const s = sx.toFixed(3) + sy.toFixed(3) + '/' + bits; if (s !== sent) { sent = s; if (api.onpad) api.onpad(sx, -sy, bits); } };
	function keysAt(x, y) { // the nearest key within reach. Between two keys the finger presses only one
		let best = null, d0 = 1e9;
		for (const q of KEYS) { const r = $('k_' + q.id).getBoundingClientRect(), d = Math.hypot(x - r.left - r.width / 2, y - r.top - r.height / 2) - r.width / 2; if (d < d0) { d0 = d; best = q; } }
		return d0 < 16 ? best.bit : 0;
	}
	function press() {
		let b = 0; for (const f of fingers.values()) b |= f.bits || 0;
		if (b === bits) return; for (const q of KEYS) $('k_' + q.id).classList.toggle('on', (b & q.bit) !== 0); bits = b;
	}
	function stick(f, x, y) {
		const z = $('stickzone').getBoundingClientRect(); let dx = x - z.left - f.at[0], dy = y - z.top - f.at[1]; const l = Math.hypot(dx, dy);
		if (l > R * 1.35) { const m = (l - R * 1.35) / l; f.at = [f.at[0] + dx * m, f.at[1] + dy * m]; ring(f.at); dx = x - z.left - f.at[0]; dy = y - z.top - f.at[1]; } // the ring follows a thumb that wanders off
		const n = Math.hypot(dx, dy) / R, dead = 0.16, a = n < dead ? 0 : Math.min(1, (n - dead) / (0.86 - dead)); const u = n > 0 ? a / (n * R) : 0; sx = dx * u; sy = dy * u; const c = Math.min(1, n) / Math.max(n, 1e-6) / R; knob(dx * c, dy * c);
	}
	const pad = $('pad');
	pad.addEventListener('pointerdown', e => {
		if (e.target.closest('#pause')) return; e.preventDefault(); try { e.target.releasePointerCapture(e.pointerId); } catch (_) {}
		const b = keysAt(e.clientX, e.clientY), z = $('stickzone').getBoundingClientRect();
		if (b) fingers.set(e.pointerId, { bits: b });
		else if (e.clientX < z.right && e.clientY > z.top && ![...fingers.values()].some(f => f.at)) {
			const p = [e.clientX - z.left, e.clientY - z.top], near = Math.hypot(p[0] - home[0], p[1] - home[1]) < R * 1.3, f = { at: near ? home.slice() : p }; fingers.set(e.pointerId, f); ring(f.at); stick(f, e.clientX, e.clientY);
		} else fingers.set(e.pointerId, { bits: 0, free: true });
		press(); tell();
	});
	addEventListener('pointermove', e => { const f = fingers.get(e.pointerId); if (!f) return; const l = e.getCoalescedEvents ? e.getCoalescedEvents() : [], p = l.length ? l[l.length - 1] : e; if (f.at) stick(f, p.clientX, p.clientY); else { f.bits = keysAt(p.clientX, p.clientY); press(); } tell(); }, { passive: true });
	const up = e => { const f = fingers.get(e.pointerId); if (!f) return; fingers.delete(e.pointerId); if (f.at) { sx = sy = 0; ring(home); knob(0, 0); } press(); tell(); };
	addEventListener('pointerup', up); addEventListener('pointercancel', up);
	const drop = () => { fingers.clear(); sx = sy = 0; ring(home); knob(0, 0); press(); tell(); };
	addEventListener('blur', drop); document.addEventListener('visibilitychange', () => { if (document.hidden) drop(); else wake(); });
	let held = 0; // a short press pauses, holding it for a second shows how fast the game runs
	$('pause').addEventListener('pointerdown', () => { held = setTimeout(() => { held = 0; if (api.onpress) api.onpress('stats'); }, 900); });
	$('pause').addEventListener('pointerup', () => { if (held) { clearTimeout(held); held = 0; if (api.onpress) api.onpress('pause'); } });
	$('pause').addEventListener('pointercancel', () => { clearTimeout(held); held = 0; });
	for (const e of ['touchstart', 'touchmove', 'gesturestart', 'contextmenu', 'dblclick']) document.addEventListener(e, x => { if (x.cancelable && !x.target.closest('#canvas, a')) x.preventDefault(); }, { passive: false });

	function setTouch(on) { if (touch === on) return; touch = on; $('pad').hidden = !on || screen_ === 'loading'; drop(); layout(); if (api.onpress) api.onpress(on ? 'touch' : 'no_touch'); }
	addEventListener('pointerdown', e => { if (e.pointerType === 'touch') setTouch(true); }, true);
	addEventListener('keydown', e => { if (e.isTrusted && !coarse.matches) setTouch(false); }, true);
	addEventListener('gamepadconnected', () => setTouch(false));

	// ---------- start
	let t0 = performance.now(), over = false; const times = {}, mark = n => { if (!(n in times)) times[n] = Math.round(performance.now() - t0); };
	const say = s => { $('note').textContent = s; };
	const fail = m => { body.classList.add('failed'); say(m); console.error(m); };
	const api = {
		onpad: null, onpress: null, build, music, times, // times: milliseconds since the page began: here (program and data), running (first word from the game), title, music
		get touch() { mark('running'); return touch; },
		/* the game tells which screen it shows */
		screen(name) { screen_ = name; body.classList.toggle('menu', name !== 'match'); if (!over) { over = true; body.classList.remove('loading'); mark(name); api.ready = times[name]; console.info('start:', JSON.stringify(times)); } $('pad').hidden = !touch; drop(); layout(); },
		stats(s) { const o = $('stats'); o.hidden = !s; if (s) o.textContent = s; },
		start() {
			layout(); addEventListener('resize', layout); addEventListener('orientationchange', () => setTimeout(layout, 250));
			const lacks = Engine.getMissingFeatures({ threads: false });
			if (lacks.length || typeof DecompressionStream === 'undefined') { fail('This browser is too old for the game. Please update it, or try Safari 16.4 or newer, Chrome or Firefox.'); return; }
			new Engine({ args: [], canvasResizePolicy: 0, executable: 'index', experimentalVK: false, fileSizes: build.sizes, focusCanvas: true, gdextensionLibs: [], ensureCrossOriginIsolationHeaders: false })
				.startGame({ onProgress(now, all) { const k = all > 0 ? now / all : 0; if (k >= 1) mark('here'); $('fill').style.width = Math.round(k * 100) + '%'; say(k < 1 ? `Loading ${Math.round(k * 100)}%` : 'Starting the game'); } })
				.catch(e => fail('The game could not start: ' + (e && e.message || e)));
			addEventListener('webglcontextlost', () => { fail('The picture was lost. Please reload the page.'); body.classList.add('loading'); }, true);
		}
	};
	return api;
})();
window.Shell = Shell;

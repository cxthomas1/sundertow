/* The touch controls: stick, buttons, and the place where a player moves them. Look and standard places: game/data/ui/touch.json (build.py puts it into SHELL_BUILD.pad).
 * First part: the sums, without a page, tested by web/test/pad.test.js. Second part: what is on the glass.
 * All lengths of a place are points of a phone that is 390 points high; k turns them into points of this one. */
'use strict';
const PadMath = {
	/* How far a thumb pushes. R = radius of the ring. dead = share of the way that does not count. A flick = a quick push outwards: it goes all the way at once, however far the thumb gets. */
	FLICK: 0.42,          // points a millisecond (at k = 1). A calm push has 0.1 to 0.25, a flick 0.5 and more
	WHILE: 48,            // ms that are looked at for the speed
	EDGE: 0.84,           // from here on the stick is at its end
	AXIS: 9,              // degrees round up, down, left and right that count as exactly that
	stick(home, R, k) { return { at: home.slice(), home, R, k, hist: [], out: [0, 0], full: false }; },
	/* the thumb comes down: near the ring it takes the ring where it is, elsewhere the ring comes to it */
	down(s, x, y, t) { const near = Math.hypot(x - s.home[0], y - s.home[1]) < s.R * 1.35; s.at = near ? s.home.slice() : [x, y]; s.hist = [[t, x, y]]; s.full = false; s.out = [0, 0]; return s; },
	/* the thumb moves. -> true when this is a new flick */
	move(s, x, y, t, dead) {
		let dx = x - s.at[0], dy = y - s.at[1], l = Math.hypot(dx, dy); const lim = s.R * 1.3;
		if (l > lim) { const m = (l - lim) / l; s.at = [s.at[0] + dx * m, s.at[1] + dy * m]; dx = x - s.at[0]; dy = y - s.at[1]; l = lim; } // the ring follows a thumb that wanders off
		s.hist.push([t, x, y]); while (s.hist.length > 2 && s.hist[1][0] <= t - this.WHILE) s.hist.shift();
		const a = s.hist[0], way = [x - a[1], y - a[2]], far = Math.hypot(way[0], way[1]), dt = Math.max(8, t - a[0]), n = l / s.R;
		const fast = far / dt > this.FLICK * s.k && far > 9 * s.k, outward = l > 0 && (way[0] * dx + way[1] * dy) / (far * l || 1) > 0.6; let fresh = false, dir = [dx, dy];
		if (fast && outward && n > 0.18) { // the way of the thumb says more than its place as long as it is near the middle
			dir = n < 0.55 ? [dx / l + way[0] / far, dy / l + way[1] / far] : [dx, dy]; const h = Math.hypot(...dir), was = Math.hypot(...s.out); fresh = !s.full || (was > 0 && (dir[0] * s.out[0] + dir[1] * s.out[1]) / (h * was) < 0.5); s.full = true;
		} else if (n < 0.45 || !outward && n < 0.62) s.full = false; // it comes back: from here on the place counts again
		let size = s.full ? 1 : n < dead ? 0 : Math.min(1, (n - dead) / Math.max(0.05, this.EDGE - dead)); const h = Math.hypot(...dir) || 1; let ux = dir[0] / h, uy = dir[1] / h; const lean = Math.tan(this.AXIS * Math.PI / 180);
		if (Math.abs(uy) < Math.abs(ux) * lean) { ux = Math.sign(ux); uy = 0; } else if (Math.abs(ux) < Math.abs(uy) * lean) { uy = Math.sign(uy); ux = 0; }
		s.out = [ux * size, uy * size]; return fresh;
	},
	/* One finger on ATTACK does everything. down = the light attack, at once. Then: up again = that was all (tap); a way of SWIPE points or more = a heavy to that side (swipe); still there after LONG = a heavy that charges (hold).
	 * `doubt` = it may still become a swipe: the game lets the light attack begin, but keeps its hit back for a few frames (game/src/sim/sim_actions.gd, _turn). A finger that lies still for DOUBT ms is not swiping.
	 * Points here are those of the glass, not times k: a thumb has the same size on every phone. */
	SWIPE: 12, LONG: 250, DOUBT: 84, LAST: 120, LIFT: 17,
	attack(x, y, t) { return { x, y, t, far: 0, mode: 'tap', doubt: true, dir: [0, 0] }; },
	/* -> true when something has changed */
	attackMove(a, x, y, t, lifted = false) {
		if (a.mode !== 'tap') return false; const dx = x - a.x, dy = y - a.y, d = Math.hypot(dx, dy); a.far = Math.max(a.far, d);
		if (t - a.t < this.LONG && d >= (lifted ? this.LIFT : this.SWIPE)) { a.mode = 'swipe'; a.doubt = false; a.dir = Math.abs(dx) >= Math.abs(dy) ? [Math.sign(dx), 0] : [0, Math.sign(dy)]; return true; } // a finger that rolls while it is lifted jumps: then it needs more
		return !lifted && this.attackTime(a, t);
	},
	attackTime(a, t) {
		if (a.mode !== 'tap') return false; const d = t - a.t; if (d >= this.LONG - 0.5) { a.mode = 'hold'; a.doubt = false; return true; }
		if (a.doubt && (d >= this.LAST - 0.5 || d >= this.DOUBT - 0.5 && a.far < 3)) { a.doubt = false; return true; } return false;
	},
	/* what the game gets: 1 attack, 2 heavy, 128 not decided yet, 256 the heavy comes from the finger on ATTACK */
	attackBits(a) { return a.mode === 'tap' ? 1 | (a.doubt ? 128 : 0) : 2 | 256; },

	/* the standard places, with what the player has changed. own: {stick: [x, y, size], attack: [...]}. swipe: no button for HEAVY */
	places(look, own, tall, swipe = true) {
		const o = {}, one = (q, id) => { const w = !tall && own && own[id], b = !swipe && q.own, a = tall ? b ? b.slice(3) : q.tall : b || q.at; return Array.isArray(w) && w.length === 3 && w.every(Number.isFinite) ? w.slice() : [a[0], a[1], b ? b[2] : q.size]; };
		o.stick = one(look.stick, 'stick'); for (const id in look.keys) if (!swipe || id !== 'heavy') o[id] = one(look.keys[id], id); return o;
	},
	/* keeps a place on the glass, on its own side, off the pause button and large enough for a thumb. W = width in points of a 390 high phone */
	clamp(id, p, W) {
		const [lo, hi] = id === 'stick' ? [96, 190] : [48, 130], s = Math.max(lo, Math.min(hi, p[2])), r = s / 2, half = W * (id === 'stick' ? 0.42 : 0.46);
		const top = id !== 'stick' && p[0] - r < 66 ? 390 - 66 : 390 - 6; return [Math.max(r + 4, Math.min(half - r, p[0])), Math.max(r + 4, Math.min(top - r, p[1])), s].map(v => Math.round(v * 10) / 10);
	},
	/* the first of the others that this one would lie on, or null */
	hits(id, p, all) { if (id === 'stick') return null; for (const q in all) { if (q === id || q === 'stick') continue; const o = all[q]; if (Math.hypot(o[0] - p[0], o[1] - p[1]) < (o[2] + p[2]) / 2 - 3) return q; } return null; },
	/* the button under a finger: the nearest within reach (points). In the gap between two it is the nearer one, never both */
	key(x, y, spots, reach) { let best = null, d0 = 1e9; for (const q of spots) { const d = Math.hypot(x - q.x, y - q.y) - q.r; if (d < d0) { d0 = d; best = q; } } return best && d0 < reach ? best : null; },
	/* the width that stays free for the HUD between the thumbs, as shares of the picture: only what stands in its lowest fifth counts */
	between(spots, stick, box) {
		const low = box.y + box.h * 0.82; let a = 0, b = 1; const share = x => (x - box.x) / box.w;
		if (stick && stick.y + stick.r > low) a = share(stick.x + stick.r * 0.92) + 0.008;
		for (const q of spots) if (q.y + q.r > low) b = Math.min(b, share(q.x - q.r) - 0.008);
		return [Math.max(0, Math.min(0.45, a)), Math.max(0.55, Math.min(1, b))].map(v => Math.round(v * 1000) / 1000);
	},
	/* how much of the height, from below, belongs to the thumb of the buttons: up to the upper edge of the button that reaches furthest into the picture. The camera keeps the main floor above it */
	low(spots, box) { let far = null; for (const q of spots) if (!far || q.x - q.r < far.x - far.r) far = q; return far ? Math.max(0, Math.min(1, (box.y + box.h - far.y + far.r) / box.h)) : 0; }
};
if (typeof module !== 'undefined') module.exports = PadMath;

const Pad = typeof document === 'undefined' ? null : (() => {
	const $ = id => document.getElementById(id), M = PadMath, KEEP = 'hypergiant.pad';
	const look = (window.SHELL_BUILD && SHELL_BUILD.pad) || null; if (!look) return null;
	const root = $('pad'), keys = $('keys'), ring = $('ring'), knob = $('knob'), css = document.documentElement.style; const tell = { send() {}, moved() {}, haptic() {}, learnt() {} }; root.classList.add('swipe');
	let all = {}; try { all = JSON.parse(localStorage.getItem(KEEP)) || {}; } catch (_) {}
	let swipe = true, own = all.swipe || {}; // moved places are kept for each of the two ways to do a heavy
	const keep = () => { all[swipe ? 'swipe' : 'button'] = own; try { Object.values(all).some(o => Object.keys(o).length) ? localStorage.setItem(KEEP, JSON.stringify(all)) : localStorage.removeItem(KEEP); } catch (_) {} };

	// ---------- the drawings: the same polygons as in the game
	const poly = a => { let d = ''; for (let i = 0; i < a.length; i += 2) d += (i ? 'L' : 'M') + a[i] + ' ' + a[i + 1]; return d + 'z'; };
	for (const n of ['ink', 'word', 'quiet']) css.setProperty('--pad-' + n, look[n]);
	for (const n of ['fill', 'stick_fill', 'behind', 'down']) css.setProperty('--pad-' + n.replace('_', '-'), look[n] * 100 + '%');
	keys.innerHTML = Object.entries(look.keys).map(([id, q]) => `<div class="key" id="k_${id}" style="--c:${q.colour}"><svg viewBox="-1.5 -1.5 3 3" aria-hidden="true"><path d="${poly(q.sign)}"/></svg><span>${q.name}</span></div>`).join('');
	$('k_attack').insertAdjacentHTML('afterbegin', '<svg class="ways" viewBox="-60 -60 120 120" aria-hidden="true"><circle class="back" r="56"/><circle class="charge" r="56" pathLength="1"/>' + [0, 90, 180, 270].map(a => `<path transform="rotate(${a})" d="M64-9L76 0L64 9z"/>`).join('') + '</svg>'); // four small marks: it can be swiped. The ring fills while a heavy charges
	const hint = $('hint'), mark = (a, more) => `<svg viewBox="-34 -34 68 68" aria-hidden="true"><circle r="25" class="b"/><path class="a" transform="scale(15)" d="${poly(look.keys.attack.sign)}"/>${more}<circle r="9" class="f"/></svg>`;
	hint.innerHTML = `<div class="h1">${mark(0, '<path class="w" d="M20-7L33 0L20 7z"/>')}<b>SWIPE</b><span>HEAVY HIT</span></div><div class="h2">${mark(1, '<circle r="30" class="r" pathLength="1"/>')}<b>HOLD</b><span>CHARGE IT</span></div>`;
	const hit = $('k_attack'), face = hit.querySelector('svg:not(.ways) path'), arrow = poly(look.keys.attack.sign), star = poly(look.keys.heavy.sign); css.setProperty('--heavy', look.keys.heavy.colour);

	// ---------- places
	let k = 1, box = { x: 0, y: 0, w: 1, h: 1 }, tall = false, shift = [0, 0, 0], now = {}, spots = [], stick = null, W0 = 844; const home = [0, 0], fingers = new Map(); let bits = 0, sent = '', dead = 0.16, full = false, editing = false;
	/* o: {w, h = size of the page, k, tall, room = height below the picture (tall), box = the picture, left, right, low = points the phone itself needs there} */
	function layout(o) {
		if (last && tall !== o.tall) drop(); // the screen was turned: nothing stays pressed
		k = o.k; tall = o.tall; box = o.box; shift = [o.left, o.right, o.low]; css.setProperty('--k', k); W0 = (o.w - o.left - o.right) / k; now = M.places(look, own, tall, swipe); if (!tall) for (const id in now) if (own[id]) now[id] = M.clamp(id, now[id], W0); set(o);
	}
	let last = null;
	function set(o = last) {
		last = o; const px = {}; spots = [];
		for (const id in now) { const [x, y, s] = now[id], left = id === 'stick'; px[id] = { x: left ? o.left + x * k : o.w - o.right - x * k, y: o.h - o.low - y * k, r: s * k / 2 }; }
		for (const id in look.keys) { const e = $('k_' + id), q = px[id]; e.hidden = !q; if (!q) continue; e.style.width = e.style.height = q.r * 2 + 'px'; e.style.left = q.x - q.r + 'px'; e.style.top = q.y - q.r + 'px'; e.style.setProperty('--s', q.r * 2 + 'px'); if (id !== 'ultimate' || full || editing) spots.push({ id, bit: look.keys[id].bit, ...q }); }
		home[0] = px.stick.x; home[1] = px.stick.y; const R = px.stick.r * 0.8; stick = Object.assign(M.stick(home, R, k), { r: px.stick.r }); ring.style.width = ring.style.height = px.stick.r * 2 + 'px'; ring.style.setProperty('--knob', look.stick.knob / look.stick.size); show(home, [0, 0]);
	}
	const show = (at, d) => { ring.style.left = at[0] - stick.r + 'px'; ring.style.top = at[1] - stick.r + 'px'; knob.style.transform = `translate(${d[0] * stick.R}px, ${d[1] * stick.R}px)`; };
	const zone = (x, y) => tall ? x < box.x + box.w * 0.46 && y > box.y + box.h : x < (box.w + 2 * box.x) * 0.44 && y > last.h * 0.16;

	// ---------- fingers: each holds one thing, the stick or the button it is on, and may slide from button to button
	const send = flick => { const s = stick.out, w = atk() ? atk().dir : [0, 0], t = s[0].toFixed(3) + ' ' + s[1].toFixed(3) + ' ' + bits + ' ' + w; if (t !== sent || flick) { sent = t; tell.send(s[0], -s[1], bits, !!flick, w[0], w[1] ? -w[1] : 0); } };
	const atk = () => { for (const f of fingers.values()) if (f.atk) return f.atk; return null; };
	function press() {
		let b = 0; for (const f of fingers.values()) b |= f.atk ? M.attackBits(f.atk) : f.bits || 0; if (b === bits) return;
		for (const id in look.keys) $('k_' + id).classList.toggle('on', id === 'attack' && b & 256 ? true : (b & look.keys[id].bit) !== 0 && !(id === 'heavy' && b & 256)); bits = b;
		const a = atk(), heavy = !!a && a.mode !== 'tap'; if (heavy !== hit.classList.contains('heavy')) { // the button shows what the finger has done: the colour of a heavy, the arrow to its side, the star without a side
			hit.classList.toggle('heavy', heavy); face.setAttribute('d', heavy && a.mode === 'hold' ? star : arrow); hit.style.setProperty('--way', heavy && a.mode === 'swipe' ? Math.atan2(a.dir[1], a.dir[0]) + 'rad' : '0rad');
			if (heavy) { tell.haptic(); if (a.mode === 'swipe') tell.learnt(); }
		}
	}
	// ---------- the first fights show how it goes, until a swipe has worked. Once is enough
	const LEARNT = 'hypergiant.swipe'; let known = 0, shows = 0, buzz = false; try { known = +localStorage.getItem(LEARNT) || 0; } catch (_) {}
	const know = n => { known = n; try { localStorage.setItem(LEARNT, n); } catch (_) {} };
	function teach(fight) { const yes = fight && swipe && known < 3 && !editing; if (yes === !hint.hidden) return; hint.hidden = !yes; clearTimeout(shows); if (yes) shows = setTimeout(() => { hint.hidden = true; know(known + 1); }, 9000); } // three fights at most
	tell.haptic = () => { if (buzz && navigator.vibrate) navigator.vibrate(8); };
	tell.learnt = () => { if (known >= 3) return; know(3); hint.classList.add('done'); setTimeout(() => { hint.hidden = true; hint.classList.remove('done'); }, 700); };
	const look_again = (id, a, t, n = 0, busy = false) => { // the browser hands over what a finger did just before it draws. So a long press is only decided after the next picture, on a slow phone after two more: the end of a tap may still be on its way
		const f = fingers.get(id), now = performance.now(); if (!f || f.atk !== a) return; busy = busy || now - a.t - t > (n ? 34 : 12);
		if (t === M.LONG ? n < (busy ? 3 : 1) : busy && n < 1) { requestAnimationFrame(() => look_again(id, a, t, n + 1, busy)); return; }
		if (M.attackTime(a, Math.max(now, a.t + t))) { press(); send(); } // a timer may also ring a little early
	};
	const on = e => { const q = M.key(e.clientX, e.clientY, spots, 15 * k); return q ? q.bit : 0; };
	function down(e) {
		if (editing || e.target.closest('button')) return; e.preventDefault(); try { e.target.releasePointerCapture(e.pointerId); } catch (_) {}
		const b = on(e);
		if (b === 1 && swipe && !atk()) { const a = M.attack(e.clientX, e.clientY, e.timeStamp); fingers.set(e.pointerId, { atk: a }); for (const t of [M.DOUBT, M.LAST, M.LONG]) setTimeout(look_again, Math.max(0, e.timeStamp + t - performance.now()), e.pointerId, a, t); }
		else if (b) fingers.set(e.pointerId, { bits: b });
		else if (zone(e.clientX, e.clientY) && ![...fingers.values()].some(f => f.stick)) { fingers.set(e.pointerId, { stick: true }); M.down(stick, e.clientX, e.clientY, e.timeStamp); const f = M.move(stick, e.clientX, e.clientY, e.timeStamp + 9, dead); draw(e); if (f) send(true); }
		else fingers.set(e.pointerId, { bits: 0 });
		press(); send();
	}
	const draw = e => { const dx = (e.clientX - stick.at[0]) / stick.R, dy = (e.clientY - stick.at[1]) / stick.R, l = Math.max(1, Math.hypot(dx, dy)); show(stick.at, [dx / l, dy / l]); };
	function move(e) {
		const f = fingers.get(e.pointerId); if (!f) return;
		const l = e.getCoalescedEvents ? e.getCoalescedEvents() : [];
		if (f.atk) { let q = false; for (const p of l.length ? l : [e]) q = M.attackMove(f.atk, p.clientX, p.clientY, p.timeStamp) || q; if (q) { press(); send(); } } // this finger belongs to ATTACK until it is lifted, wherever it goes
		else if (f.stick) { let flick = false; for (const p of l.length ? l : [e]) flick = M.move(stick, p.clientX, p.clientY, p.timeStamp, dead) || flick; draw(e); send(flick); }
		else { f.bits = on(e); press(); send(); }
	}
	const calm = () => { stick.out = [0, 0]; stick.at = home.slice(); show(home, [0, 0]); };
	function up(e) {
		const f = fingers.get(e.pointerId); if (!f) return; if (f.atk && e.type === 'pointerup' && M.attackMove(f.atk, e.clientX, e.clientY, e.timeStamp, true)) { press(); send(); }
		fingers.delete(e.pointerId); if (f.stick) calm(); press(); send();
	}
	const drop = () => { fingers.clear(); if (stick) calm(); press(); if (stick) send(); hit.classList.remove('charging'); };
	root.addEventListener('pointerdown', down); addEventListener('pointermove', e => editing ? drag(e) : move(e), { passive: true }); for (const n of ['pointerup', 'pointercancel']) addEventListener(n, e => editing ? put(e) : up(e));

	/* what the game says, ten times a second at most and only when it has changed: {dead, ultimate, behind: [[x, y], ...] = the fighters, as shares of the picture} */
	function game(o) {
		dead = Math.max(0.05, o.dead * 0.68); // the middle of the option is the middle for a thumb
		if (o.swipe !== undefined && o.swipe !== swipe) { drop(); swipe = o.swipe; own = all[swipe ? 'swipe' : 'button'] || {}; root.classList.toggle('swipe', swipe); if (last) layout({ ...last, k, tall, box }); tell.moved(); }
		if (o.buzz !== undefined) buzz = o.buzz; if (o.charge !== undefined) { hit.style.setProperty('--full', (o.charge || 48) / 60 + 's'); hit.classList.toggle('charging', o.charge > 0); }
		if (o.fight !== undefined) teach(o.fight);
		if (o.ultimate !== undefined && o.ultimate !== full) { full = o.ultimate; root.classList.toggle('full', full); set(); }
		const p = (o.behind || []).map(q => [box.x + q[0] * box.w, box.y + q[1] * box.h]), near = q => p.some(f => Math.hypot(f[0] - q.x, f[1] - q.y) < q.r + 26 * k);
		for (const q of spots) $('k_' + q.id).classList.toggle('thin', near(q)); ring.classList.toggle('thin', near({ x: home[0], y: home[1], r: stick.r }));
	}

	// ---------- moving the buttons
	const words = $('editwords'), size = $('editsize'); let held = null, pick = null;
	const label = id => id === 'stick' ? 'STICK' : look.keys[id].name, node = id => id === 'stick' ? ring : $('k_' + id), standard = id => id === 'stick' ? look.stick.size : look.keys[id].size;
	function say(m) { words.textContent = m || (pick ? label(pick) : 'Drag a button to its new place'); const l = pick ? [pick] : Object.keys(now); size.textContent = Math.round(l.reduce((s, id) => s + now[id][2] / standard(id), 0) / l.length * 100) + '%'; for (const id in now) node(id).classList.toggle('pick', id === pick); }
	function edit() { if (tall) return; drop(); editing = true; full = true; pick = null; document.body.classList.add('edit'); root.classList.add('full'); $('edit').hidden = false; set(); say(); }
	function done() { editing = false; full = false; document.body.classList.remove('edit'); root.classList.remove('full'); $('edit').hidden = true; for (const id in now) node(id).classList.remove('pick', 'no'); keep(); set(); tell.moved(); }
	root.addEventListener('pointerdown', e => {
		if (!editing || held || e.target.closest('button')) return; const q = M.key(e.clientX, e.clientY, [...spots, { id: 'stick', x: home[0], y: home[1], r: stick.r }], 12 * k); pick = q ? q.id : null; say(); if (!q) return;
		held = { p: e.pointerId, id: q.id, dx: e.clientX - q.x, dy: e.clientY - q.y, was: now[q.id].slice() };
	});
	function drag(e) {
		if (!held || held.p !== e.pointerId) return; const x = e.clientX - held.dx, y = e.clientY - held.dy, id = held.id; const p = [(id === 'stick' ? x - last.left : last.w - last.right - x) / k, (last.h - last.low - y) / k, now[id][2]];
		now[id] = M.clamp(id, p, W0); set(); const h = M.hits(id, now[id], now); node(id).classList.toggle('no', !!h); say(h ? `Too close to ${label(h)}` : '');
	}
	function put(e) {
		if (!held || held.p !== e.pointerId) return; const { id, was } = held; held = null; node(id).classList.remove('no');
		if (M.hits(id, now[id], now)) { now[id] = was; set(); say('There was no room: back to the old place'); } else { own[id] = now[id].slice(); keep(); say(); }
	}
	function grow(d) {
		const l = pick ? [pick] : Object.keys(now), next = {}; for (const id in now) next[id] = now[id].slice();
		for (const id of l) next[id] = M.clamp(id, [now[id][0], now[id][1], now[id][2] + standard(id) * d], W0);
		for (const id of l) { const h = M.hits(id, next[id], next); if (h && d > 0) { say(`No room: ${label(id)} and ${label(h)} would touch`); return; } }
		now = next; for (const id of l) own[id] = now[id].slice(); keep(); set(); say();
	}
	function reset() { own = {}; keep(); pick = null; if (last) layout({ ...last, k, tall, box }); if (editing) say('The standard places are back'); tell.moved(); }
	$('editless').addEventListener('click', () => grow(-0.08)); $('editmore').addEventListener('click', () => grow(0.08)); $('editreset').addEventListener('click', reset); $('editdone').addEventListener('click', done);

	return { layout, drop, game, edit, reset, done, tell, places: () => { const o = {}; for (const id in now) o[id] = now[id]; return o; }, between: () => tall ? [0, 1] : M.between(spots.filter(q => q.id !== 'ultimate'), { x: home[0], y: home[1], r: stick.r }, box), low: () => tall ? 0 : M.low(spots.filter(q => q.id !== 'ultimate'), box), get editing() { return editing; }, get swipe() { return swipe; }, spot: id => spots.find(q => q.id === id), get state() { return { out: stick.out, bits, fingers: fingers.size }; } };
})();
if (Pad) window.Pad = Pad;

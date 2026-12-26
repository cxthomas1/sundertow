/* The sums of the touch controls, without a browser:  node web/test/pad.test.js */
'use strict';
const M = require('../pad.js'), look = JSON.parse(require('fs').readFileSync(__dirname + '/../../game/data/ui/touch.json', 'utf8')); let bad = 0, n = 0;
const ok = (name, yes, said = '') => { n++; if (!yes) bad++; console.log((yes ? 'pass  ' : 'FAIL  ') + name + '  ' + said); };
const home = [112, 286], R = 51, DEAD = 0.16, len = v => Math.hypot(v[0], v[1]);
/* a thumb: from the middle, in points and ms, one report every `every` ms */
function thumb(way, ms, every = 16, dead = DEAD, k = 1, start = [0, 0]) {
	const h = home.map(v => v * k), s = M.stick(h, R * k, k), out = []; M.down(s, h[0] + start[0] * k, h[1] + start[1] * k, 0); let flicks = 0;
	for (let t = every; t <= ms + 0.01; t += every) { const q = t / ms; if (M.move(s, h[0] + (start[0] + way[0] * q) * k, h[1] + (start[1] + way[1] * q) * k, t, dead)) flicks++; out.push([t, s.out.slice()]); }
	return { s, out, flicks, end: s.out };
}
for (const [every, what] of [[16.7, '60 reports a second'], [8.3, '120'], [33, '30']]) for (const [far, ms] of [[34, 60], [50, 80], [70, 110]]) {
	const r = thumb([far, 3], ms, every); ok(`flick ${far} points in ${ms} ms, ${what}`, r.flicks === 1 && len(r.end) === 1 && r.end[1] === 0, `flicks ${r.flicks}, end ${r.end.map(v => v.toFixed(2))}, first full after ${(r.out.find(o => len(o[1]) === 1) || ['-'])[0]} ms`);
}
{ const r = thumb([24, 0], 160); ok('a calm push to half way walks, no flick', r.flicks === 0 && r.end[0] > 0.25 && r.end[0] < 0.7, r.end[0].toFixed(2)); }
{ const r = thumb([46, 0], 420); ok('a slow push to the end runs without a flick', r.flicks === 0 && r.end[0] === 1, r.end[0].toFixed(2)); }
{ const r = thumb([6, 4], 200); ok('a thumb that only rests does nothing', len(r.end) === 0); }
{ const a = thumb([12, 0], 200, 16, 0.1), b = thumb([12, 0], 200, 16, 0.25); ok('dead zone of the option counts', len(a.end) > 0 && len(b.end) === 0, `${len(a.end).toFixed(2)} / ${len(b.end)}`); }
for (const [w, want] of [[[0, -44], [0, -1]], [[5, -44], [0, -1]], [[-44, 5], [-1, 0]], [[3, 44], [0, 1]]]) { const r = thumb(w, 70); ok(`direction ${w}: exactly ${want}`, r.end[0] === want[0] && r.end[1] === want[1] && r.flicks === 1, r.end.map(v => v.toFixed(2)).join(' ')); }
{ const r = thumb([32, -32], 70); ok('a slanted flick stays slanted', r.end[0] > 0.6 && r.end[1] < -0.6, r.end.map(v => v.toFixed(2)).join(' ')); }
{ // there and back again: a dash dance
	const r = thumb([44, 0], 70), s = r.s; let f = 0, t = 70; const list = []; for (let i = 0; i < 6; i++) { t += 16; if (M.move(s, home[0] + 44 - (i + 1) * 15, home[1], t, DEAD)) f++; list.push(s.out[0].toFixed(1)); } ok('from right to left in one go: a second flick', f === 1 && s.out[0] === -1, list.join(' '));
}
{ // walk, then flick on
	const r = thumb([24, 0], 200), s = r.s; let f = 0, t = 200; for (let i = 0; i < 8; i++) { t += 16; M.move(s, home[0] + 24, home[1], t, DEAD); } const w = s.out[0]; for (let i = 0; i < 4; i++) { t += 16; if (M.move(s, home[0] + 24 + (i + 1) * 10, home[1], t, DEAD)) f++; } ok('out of a walk: a flick', w < 0.7 && f === 1 && s.out[0] === 1, `walk ${w.toFixed(2)}`);
}
{ // back to the middle: not full any more
	const r = thumb([40, 0], 60), s = r.s; let t = 60, f = 0; for (let i = 0; i < 20; i++) { t += 16; if (M.move(s, home[0] + 40 - i * 1.6, home[1], t, DEAD)) f++; } ok('coming back: gets less again', s.out[0] < 0.4 && f === 0, s.out[0].toFixed(2));
}
{ const r = thumb([160, 0], 500), s = r.s; ok('the ring follows a thumb that wanders', s.at[0] > home[0] + 80 && r.end[0] === 1, `ring at ${s.at[0].toFixed(0)}`); }
{ const r = thumb([40, 0], 70, 16.7, DEAD, 0.88); ok('small phone (k 0.88): the same flick', r.flicks === 1 && r.end[0] === 1); }
{ const s = M.stick(home, R, 1); M.down(s, 200, 200, 0); ok('a thumb far from the ring takes the ring along', s.at[0] === 200 && s.at[1] === 200); M.down(s, home[0] + 20, home[1], 0); ok('near the ring it takes it where it is', s.at[0] === home[0]); }

// ---- one finger on ATTACK: 2000 made-up swipes, taps and long presses (web/test/thumbs.js)
{
	const T = require('./thumbs.js'), r = T.random(11), N = 2000, play = g => { const a = M.attack(0, 0, 0), times = [M.DOUBT, M.LAST, M.LONG], said = []; const say = () => { const b = M.attackBits(a); if (said[said.length - 1] !== b) said.push(b); }; say(); let at = 0;
		g.list.forEach((p, i) => { if (!i) return; while (times.length && times[0] <= p[0]) { const w = times.shift(); if (M.attackTime(a, w) && a.mode === 'hold') at = w; say(); } const was = a.mode; M.attackMove(a, p[1], p[2], p[0], i === g.list.length - 1); say(); if (was === 'tap' && a.mode !== 'tap') at = p[0]; }); return { a, said, at }; };
	for (const kind of ['swipe', 'tap', 'hold']) { let good = 0, heavy = 0, ms = 0; for (let i = 0; i < N; i++) { const g = T[kind](r), q = play(g); if (q.a.mode === kind && (kind !== 'swipe' || q.a.dir.join() === T.WAYS[g.want].join())) good++; if (q.a.mode !== 'tap') heavy++; ms += q.at; }
		ok(`${N} made-up fingers, ${kind}`, kind === 'tap' ? heavy / N < 0.01 : good / N > 0.98, `${(good / N * 100).toFixed(1)}% right` + (kind === 'tap' ? `, ${(heavy / N * 100).toFixed(2)}% turn into a heavy` : `, known after ${(ms / N).toFixed(0)} ms`)); }
	const g = { list: [[0, 0, 0], [30, 9, 0], [60, 16, 0]] }, h = { list: [[0, 0, 0], [30, 9, 0], [60, 18, 0]] }; ok('the jump of a finger that is lifted needs more', play(g).a.mode === 'tap' && play(h).a.mode === 'swipe');
	ok('what the game hears', play({ list: [[0, 0, 0], [40, 1, 0]] }).said.join() === '129' && play({ list: [[0, 0, 0], [80, 1, 0], [90, 1, 0]] }).said.join() === '129,1' && play({ list: [[0, 0, 0], [40, 0, -20], [90, 0, -50]] }).said.join() === '129,258' && play({ list: [[0, 0, 0], [300, 1, 0], [400, 60, 0]] }).said.join() === '129,1,258');
	const s = play({ list: [[0, 0, 0], [40, 0, -20], [60, 60, 0], [90, 90, 0]] }); ok('once a swipe has its side it keeps it', s.a.dir.join() === '0,-1');
}

// ---- buttons
const spots = (p, W, H, k) => Object.keys(look.keys).filter(id => p[id]).map(id => ({ id, x: W - p[id][0] * k, y: H - p[id][1] * k, r: p[id][2] * k / 2 }));
for (const swipe of [true, false]) for (const [W, H] of [[844, 390], [932, 430], [667, 375], [844, 342], [1180, 820]]) {
	const k = Math.max(0.8, Math.min(1.25, H / 390)), p = M.places(look, {}, false, swipe), l = spots(p, W, H, k); let lap = '', small = '', out = '';
	for (const a of l) { if (a.r * 2 < 44) small += a.id; if (a.x + a.r > W || a.y + a.r > H || a.y - a.r < 0) out += a.id + ' '; for (const b of l) if (a.id < b.id && Math.hypot(a.x - b.x, a.y - b.y) < a.r + b.r - 3 * k - 0.01) lap += `${a.id}/${b.id} `; }
	const s = { x: p.stick[0] * k, y: H - p.stick[1] * k, r: p.stick[2] * k / 2 }, t = M.between(l.filter(q => q.id !== 'ultimate'), s, { x: 0, y: 0, w: W, h: H });
	ok(`${W}x${H}, heavy by ${swipe ? 'swipe' : 'button'}: buttons apart, on the glass, 44 points or more`, !lap && !small && !out && Object.keys(p).every(id => String(M.clamp(id, p[id], W / k)) === String(p[id])), lap + small + out + ` HUD from ${Math.round(t[0] * W)} to ${Math.round(t[1] * W)}`);
}
{ const p = M.places(look, {}, false), l = spots(p, 844, 390, 1), a = l.find(q => q.id === 'attack'), j = l.find(q => q.id === 'jump'); let got = []; for (let i = 0; i <= 20; i++) { const q = M.key(a.x + (j.x - a.x) * i / 20, a.y + (j.y - a.y) * i / 20, l, 15); got.push(q ? q.id : '-'); } ok('sliding from attack to jump: one, then the other, no hole', [...new Set(got)].join() === 'attack,jump', [...new Set(got)].join()); }
{ const p = M.places(look, { attack: [200, 200, 90], stick: [1, 2], jump: ['x', 1, 2] }, false); ok('kept places are read, broken ones are not', p.attack[0] === 200 && p.stick[0] === 112 && p.jump[0] === look.keys.jump.at[0]); }
{ const c = M.clamp('stick', [700, 20, 300], 844), d = M.clamp('attack', [700, 380, 20], 844), e = M.clamp('shield', [30, 380, 66], 844); ok('limits: stick left, buttons right, never under the pause button', c[0] < 844 * 0.45 && c[2] === 190 && d[0] <= 844 * 0.46 && d[2] === 48 && e[1] + e[2] / 2 <= 324, [c, d, e].join(' | ')); }
{ const p = M.places(look, {}, false); ok('two buttons on one place are noticed', M.hits('jump', p.attack, p) === 'attack' && M.hits('jump', p.jump, p) === null); }
console.log(`${n - bad} passed, ${bad} failed`); process.exit(bad ? 1 : 0);

/* Made-up thumbs for the tests of the touch controls. Each is a list of [ms, x, y] from the middle of the button (0, 0 = where the finger comes down), the last one is where it is lifted.
 * The spread is a guess from what is known about thumbs on phones, not measured on people: swipes 20 to 90 points in 50 to 180 ms, up to 20 degrees off, slow at the start and the end, slightly bent, and shaky; taps 40 to 190 ms that roll up to 10 points. */
'use strict';
function random(seed) { let a = seed >>> 0; return () => { a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }
const WAYS = [[1, 0], [0, -1], [-1, 0], [0, 1]]; // right, up, left, down in the page (y down)
const smooth = q => q * q * q * (10 - 15 * q + 6 * q * q); // speed of a hand that starts and stops
function swipe(r, o = {}) {
	const want = o.way ?? Math.floor(r() * 4), far = 20 + 70 * r(), ms = 50 + 130 * r(), off = (r() * 2 - 1) * 20 * Math.PI / 180, bend = (r() * 2 - 1) * 0.12, every = [16.7, 8.3, 4.2][Math.floor(r() * 3)];
	const rest = r() * 25, a = Math.atan2(WAYS[want][1], WAYS[want][0]) + off, c = Math.cos(a), s = Math.sin(a), out = [[0, 0, 0]]; // many begin to move a moment after they touch
	for (let t = every * (0.3 + 0.7 * r()); t < rest + ms; t += every) { const q = smooth(Math.max(0, t - rest) / ms), x = far * q, y = far * bend * Math.sin(Math.PI * q) + (r() - 0.5) * 1.2; out.push([t, x * c - y * s + (r() - 0.5) * 1.2, x * s + y * c]); }
	out.push([rest + ms, far * c, far * s]); return { kind: 'swipe', want, far, ms: rest + ms, list: out };
}
function tap(r) {
	const ms = 40 + 150 * r() * r() + 40 * r(), roll = 10 * r(), a = r() * Math.PI * 2, every = [16.7, 8.3, 4.2][Math.floor(r() * 3)], late = r() < 0.5, out = [[0, 0, 0]]; // half of them roll only when they are lifted
	for (let t = every * r(); t < ms; t += every) { const q = late ? Math.max(0, (t - ms * 0.6) / (ms * 0.4)) : t / ms; out.push([t, roll * q * Math.cos(a) + (r() - 0.5) * 0.8, roll * q * Math.sin(a) + (r() - 0.5) * 0.8]); }
	out.push([ms, roll * Math.cos(a), roll * Math.sin(a)]); return { kind: 'tap', far: roll, ms, list: out };
}
function hold(r) {
	const ms = 320 + 900 * r(), out = [[0, 0, 0]], a = r() * 6.3, roll = 6 * r(); for (let t = 16.7 * r(); t < ms; t += 16.7) out.push([t, roll * t / ms * Math.cos(a) + (r() - 0.5), roll * t / ms * Math.sin(a) + (r() - 0.5)]);
	out.push([ms, roll * Math.cos(a), roll * Math.sin(a)]); return { kind: 'hold', far: roll, ms, list: out };
}
module.exports = { random, swipe, tap, hold, WAYS };

// The Open Palm: shared materials, paint code and shapes. Units: Godot units, world axes.
import { V, mix, clamp, sstep, loft, surf, box, prism, lathe, tube, sag, blob, blade, flat, mul, tr, rx, ry, rz, sc, basis, rng, apply } from '../kit.mjs';
export const MATS = [{ name: 'none', base: '#ff00ff' },
  { name: 'enamel', base: '#c3e5e9', type: 'cloth', sh1: '#98bcd9', sh2: '#6c82ba' }, { name: 'enamel2', base: '#9fd0dd', type: 'cloth', sh1: '#7aa7cf', sh2: '#5669a8' },
  { name: 'cream', base: '#fff3dc', type: 'cloth', sh1: '#e2c4bf', sh2: '#a088ac' }, { name: 'brass', base: '#f2bd5e', type: 'cloth', sh1: '#c5803d', sh2: '#8a4d42', hi: '#fff3c4' },
  { name: 'floor', base: '#ffefd3', type: 'cloth', sh1: '#e8c6b2', sh2: '#bd9bae' }, { name: 'leather', base: '#f8cfae', type: 'cloth', sh1: '#d99c90', sh2: '#966a88' },
  { name: 'dark', base: '#6b5478', type: 'cloth', sh1: '#46345f', sh2: '#2f2350' }, { name: 'grass', base: '#b7d774', type: 'cloth', sh1: '#74ab77', sh2: '#4b7f7e' },
  { name: 'leaf', base: '#93c46f', type: 'cloth', sh1: '#55906f', sh2: '#3a6472' }, { name: 'wood', base: '#dca676', type: 'cloth', sh1: '#a86c60', sh2: '#6e4560' },
  { name: 'wall', base: '#fff4e2', type: 'cloth', sh1: '#dcc3c8', sh2: '#a08cb0' }, { name: 'wall2', base: '#ffd9bd', type: 'cloth', sh1: '#dba39b', sh2: '#9d7391' },
  { name: 'roof', base: '#f28d6c', type: 'cloth', sh1: '#c25a62', sh2: '#833c64' }, { name: 'roof2', base: '#7fc0c4', type: 'cloth', sh1: '#4f88a6', sh2: '#3a5688' },
  { name: 'lamp', base: '#ffd980', type: 'glow' }, { name: 'glass', base: '#7fa6c4', type: 'cloth', sh1: '#5a78a8', sh2: '#3f4c86' }, { name: 'rope', base: '#e8cfa6', type: 'cloth' },
  { name: 'white', base: '#fffaf0', type: 'cloth', sh1: '#d8d0e4', sh2: '#a49cc4' }, { name: 'coral', base: '#ff9c80', type: 'cloth', sh1: '#d96a72', sh2: '#94456f' }, { name: 'sky', base: '#8fd0ea', type: 'cloth', sh1: '#5b93c8', sh2: '#3f5a9a' },
  { name: 'rust', base: '#c8764a', type: 'cloth', sh1: '#93494a', sh2: '#5e3050' }, { name: 'st_red', base: '#ffb6a0', sh1: '#e39390', sh2: '#a3688a' }, { name: 'st_blue', base: '#a5dad8', sh1: '#7db1c6', sh2: '#5a78aa' }, { name: 'st_gold', base: '#fad995', sh1: '#deac78', sh2: '#a37878' }, { name: 'earth', base: '#c99a7c', type: 'cloth', sh1: '#946470', sh2: '#5f436b' }];
// part ids for paint()
export const P = { plain: 0, floor: 1, enamel: 2, lip: 3, tiles: 4, planks: 5, plaster: 6, pad: 7, stripes: 8, lining: 9, sleeve: 10, brass: 11, wash: 12, deck: 13, cloth: 14, print: 15 };
export const PAINT = `
float ph3(vec3 p){ p = fract(p * vec3(0.1031, 0.1130, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float pn3(vec3 p){ vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
 return mix(mix(mix(ph3(i), ph3(i + vec3(1,0,0)), f.x), mix(ph3(i + vec3(0,1,0)), ph3(i + vec3(1,1,0)), f.x), f.y), mix(mix(ph3(i + vec3(0,0,1)), ph3(i + vec3(1,0,1)), f.x), mix(ph3(i + vec3(0,1,1)), ph3(i + vec3(1,1,1)), f.x), f.y), f.z); }
float pline(float d, float w){ float a = fwidth(d) * 0.75 + 1e-5; return (1.0 - smoothstep(w - a, w + a, abs(d))) * min(1.0, w * 2.5 / a); } // fades out before it can shimmer
vec4 paint(int part, vec3 p, vec3 n, int expr){
 if (part == 1) { // the palm: worn cream enamel, brass inlaid palm lines, grass creeping in from the back
  float a = pn3(p * vec3(1.1, 1.0, 2.2) + 3.0), b = pn3(p * vec3(4.0, 1.0, 9.0)); vec3 c = vec3(1.0, 0.930, 0.810);
  c = mix(c, vec3(0.985, 0.868, 0.742), st(0.60, a * 0.75 + b * 0.25));
  float g = -p.z - 2.55 + (a - 0.5) * 1.7 + (b - 0.5) * 0.8 + smoothstep(5.6, 8.0, abs(p.x)) * 1.1; vec3 gr = mix(vec3(0.760, 0.880, 0.520), vec3(0.655, 0.810, 0.470), st(0.55, b));
  float life = pline(length(vec2((p.x - 5.6) * 0.62, p.z + 4.2)) - 3.1, 0.05), head = pline(p.z + 0.55 + 0.085 * p.x + 0.35 * sin(p.x * 0.42), 0.05), seam = pline(abs(p.x) - 6.35 + p.z * 0.10, 0.03), rim = pline(p.z - 0.86, 0.022) * step(abs(p.x), 6.9);
  float l = max(max(life * step(p.x, 5.4), head * step(-5.8, p.x) * step(p.x, 3.9)), 0.0); c = mix(c, vec3(0.905, 0.690, 0.390), l * step(0.32, b)); c = mix(c, vec3(0.880, 0.745, 0.690), max(seam, rim) * 0.8);
  c = mix(c, vec3(0.865, 0.760, 0.560), pline(g + 0.07, 0.07) * 0.8); c = mix(c, gr, st(0.0, g)); return vec4(c, 1.0); }
 if (part == 2 || part == 10) { // enamel: chips show warm primer with a pale lip, long faded rain streaks
  float a = pn3(p * 0.7 + 11.0), b = pn3(p * 3.6), d = pn3(p * vec3(6.0, 0.5, 6.0)); float ch = a * 0.66 + b * 0.34; float lim = 0.735;
  if (ch > lim + 0.022) return vec4(0.835, 0.660, 0.610, 1.0); if (ch > lim) return vec4(0.655, 0.790, 0.850, 1.0);   // the edge is the paint's own shadow: a pale edge would shine like a cut-out
  if (d > 0.70 && b > 0.35) return vec4(0.800, 0.910, 0.925, 1.0); return vec4(0.0); }
 if (part == 3) { // rolled cream lip: worn only towards the ends, the middle of the floor belongs to the feet
  float b = pn3(p * vec3(5.0, 9.0, 5.0)), a = pn3(p * 1.4 + 5.0); float ch = a * 0.6 + b * 0.4 - 0.25 * (1.0 - smoothstep(4.6, 6.4, abs(p.x))); if (ch > 0.705) return vec4(0.925, 0.760, 0.580, 1.0); if (ch > 0.68) return vec4(0.960, 0.855, 0.720, 1.0); return vec4(0.0); }
 if (part == 4) { float r = p.y * 7.0; float row = floor(r), f = fract(r), k = p.x * 6.0 + mod(row, 2.0) * 0.5; float h = ph3(vec3(floor(k), row, floor(p.z * 3.0))); float sc1 = abs(fract(k) - 0.5); float ln = pline(f - 0.10 - sc1 * sc1 * 1.0, 0.10); return h > 0.80 ? vec4(1.0, 0.70, 0.55, 1.0 - 0.0) * vec4(vec3(1.0), step(0.5, 1.0 - ln)) : (ln > 0.5 ? vec4(0.86, 0.47, 0.41, 1.0) : vec4(0.0)); }
 if (part == 5) { float k = p.x * 4.5; float ln = pline(fract(k) - 0.5, 0.06); if (ln > 0.5) return vec4(0.70, 0.47, 0.40, 1.0); float h = ph3(vec3(floor(k + 0.5), 1.0, 2.0)); return h > 0.62 ? vec4(0.925, 0.745, 0.560, 1.0) : vec4(0.0); }
 if (part == 6) { float a = pn3(p * vec3(2.2, 3.5, 2.2) + 7.0), b = pn3(p * 7.0); if (a * 0.7 + b * 0.3 > 0.68) return vec4(0.960, 0.800, 0.690, 1.0); return vec4(0.0); }
 if (part == 7) { float e = max(abs(p.x), abs(p.y)); float s = pline(e - 0.86, 0.018) * step(0.5, fract((abs(p.x) > abs(p.y) ? p.y : p.x) * 9.0)); if (s > 0.5) return vec4(1.0, 0.93, 0.82, 1.0); float a = pn3(p * vec3(2.5, 2.5, 1.0) + 2.0); if (a > 0.64) return vec4(0.985, 0.800, 0.655, 1.0); return vec4(0.0); }
 if (part == 8) { if (fract(p.x * 3.0) > 0.5) return vec4(1.0, 0.965, 0.90, 1.0); return vec4(0.0); }
 if (part == 15) { // finger pad: soft leather with a stitched seam and the giant's own finger print
  float e = max(abs(p.x), abs(p.y)); float s = pline(e - 0.88, 0.016) * step(0.5, fract((abs(p.x) > abs(p.y) ? p.y : p.x) * 9.0)); if (s > 0.5) return vec4(1.0, 0.95, 0.87, 1.0);
  vec2 q = vec2(p.x * 0.90, p.y + 0.05); float r = q.y > 0.0 ? length(q * vec2(1.0, 0.86)) : abs(q.x) + 0.12 * q.y * q.y; r += 0.02 * sin(p.y * 4.0 + 1.0); float ln = abs(fract(r * 5.6) - 0.5), a = fwidth(r * 5.6); float k = (1.0 - smoothstep(0.10 - a, 0.10 + a, ln)) * (1.0 - smoothstep(0.70, 0.72, r)) * smoothstep(-0.78, -0.62, p.y) * step(abs(p.x), 0.78); return vec4(mix(vec3(0.990, 0.865, 0.765), vec3(0.948, 0.775, 0.690), k), 1.0); }
 if (part == 13) { float k = p.z * 3.4 + 0.2; float ln = pline(fract(k) - 0.5, 0.05); float h = ph3(vec3(floor(k + 0.5), floor(p.x * 0.55 + floor(k + 0.5) * 0.37), 2.0)); if (ln > 0.5) return vec4(0.890, 0.745, 0.640, 1.0); return h > 0.55 ? vec4(1.0, 0.945, 0.845, 1.0) : vec4(1.0, 0.915, 0.790, 1.0); }
 if (part == 12) { float a = pn3(p * vec3(1.0, 7.0, 1.0)), b = pn3(p * 2.2 + 4.0); if (a * 0.6 + b * 0.4 > 0.64) return vec4(0.800, 0.905, 0.930, 1.0); return vec4(0.0); }
 if (part == 9) { float a = p.x * 14.0; vec2 q = vec2(a, p.y * 4.0); float s = max(pline(fract(q.x + q.y) - 0.5, 0.045), pline(fract(q.x - q.y) - 0.5, 0.045)); if (s > 0.5) return vec4(0.77, 0.52, 0.46, 1.0); return vec4(0.0); }
 return vec4(0.0); }`;
// ---------- shapes used by more than one part of the stage
/** Raised plate on any curved surface: at(s,t,h) gives the point at height h over (s,t). Chamfered rim of width bs, bt (in s and t). */
export function plate(at, s0, s1, t0, t1, h, bs, bt, nu = 6, nv = 4, sink = -.04, flip = false) {
  const U = [s0, s0, s0 + bs, ...Array.from({ length: nu - 1 }, (_, i) => mix(s0 + bs, s1 - bs, (i + 1) / nu)), s1 - bs, s1, s1], W = [t0, t0, t0 + bt, ...Array.from({ length: nv - 1 }, (_, i) => mix(t0 + bt, t1 - bt, (i + 1) / nv)), t1 - bt, t1, t1];
  const hh = (i, n) => i === 0 || i === n - 1 ? 0 : i === 1 || i === n - 2 ? 1 : 2; const R = W.map((t, j) => U.map((s, i) => { const k = Math.min(hh(i, U.length), hh(j, W.length)); return at(s, t, k === 0 ? sink : k === 1 ? h * .45 : h) }));
  const l = W.flatMap(t => U.map(s => [((s - s0) / (s1 - s0) - .5) * 2, ((t - t0) / (t1 - t0) - .5) * 2, 0])); return loft(R, { closed: false, l, flip });
}
/** Round bolt head with a slot, along +z. */
export function bolt(scene, m, r, { mat = 'brass', slot = 0, group = 'bolts', seg = 12 } = {}) {
  const f = mul(m, rx(90)); scene.add(lathe([[r * 1.18, -r * .2], [r * 1.18, r * .10], [r * 1.02, r * .18], [r * .98, r * .20], [r * .94, r * .42], [r * .66, r * .60], [0, r * .62]].map(([a, b]) => [Math.max(a, 1e-5), b]), seg), { mat, m: f, crease: 30, group });
  if (r > .2) scene.add(box(r * 1.35, r * .16, r * .24), { mat: 'rust', m: mul(m, rz(slot), tr(0, 0, r * .55)), group });
}
export function house(S, m, { w = 1.1, d = 1, h = 1.1, rh = .7, wall = 'wall', roof = 'roof', win = 2, door = true, chimney = true, floors = 1, seed = 1, lit = 0, g = 'town' } = {}) {
  const R = rng(seed * 97 + 5), gable = z => surf(8, 9, (u, v) => { const x = mix(-w/2, w/2, u); return [x, v * (h + rh * (1 - Math.abs(u - .5) * 2)), z] }, { flip: z < 0 }), wo = { mat: wall, part: P.plaster, m, group: g }; S.add(gable(d/2), wo); S.add(gable(-d/2), wo); for (const k of [-1, 1]) S.add(surf(3, 4, (u, v) => [k * w/2, v * h, mix(d/2, -d/2, u)], { flip: k < 0 }), wo);
  const sl = Math.hypot(w/2, rh), an = Math.atan2(rh, w/2) * 180 / Math.PI, ov = .16; for (const s of [-1, 1]) S.add(box(sl + ov, .09, d + .28, .02), { mat: roof, part: P.tiles, m: mul(m, tr(s * w/4, h + rh/2, 0), rz(-s * an), tr(s * ov/2, .05, 0)), group: g, tess: .5, ls: 1 });
  S.add(box(.14, .10, d + .32, .02), { mat: 'cream', m: mul(m, tr(0, h + rh + .07, 0)), group: g });
  const fh = h / floors; for (let f = 0; f < floors; f++) { const n = f === 0 && door ? win : win; for (let i = 0; i < n; i++) { const x = n === 1 ? 0 : mix(-w * .27, w * .27, i / (n - 1)); if (f === 0 && door && i === (seed % n)) { S.add(box(w * .24, fh * .66, .06, .015), { mat: 'cream', m: mul(m, tr(x, fh * .33, d/2 + .01)), group: g }); S.add(box(w * .17, fh * .58, .08, 0), { mat: seed % 2 ? 'coral' : 'sky', m: mul(m, tr(x, fh * .30, d/2 + .015)), group: g }); continue }
      const y = f * fh + fh * .56, ww = w * .19, wh = fh * .34; S.add(box(ww + .09, wh + .09, .05, .012), { mat: 'cream', m: mul(m, tr(x, y, d/2 + .01)), group: g }); S.add(box(ww, wh, .06), { mat: R() < lit ? 'lamp' : 'glass', m: mul(m, tr(x, y, d/2 + .015)), group: g }); S.add(box(ww + .14, .05, .13, .01), { mat: seed % 3 ? 'leaf' : 'cream', m: mul(m, tr(x, y - wh/2 - .06, d/2 + .06)), group: g }) } }
  S.add(lathe([[1e-5, -.02], [w * .10, -.02], [w * .10, .02], [1e-5, .02]], 10), { mat: 'glass', m: mul(m, tr(0, h + rh * .38, d/2 + .01), rx(90)), group: g });
  if (chimney) { const cx = w * (seed % 2 ? .27 : -.27); S.add(box(.18, .55, .18, .02), { mat: 'wall2', m: mul(m, tr(cx, h + rh * .75, -d * .2)), group: g }); S.add(box(.25, .08, .25, .02), { mat: 'cream', m: mul(m, tr(cx, h + rh * .75 + .29, -d * .2)), group: g }) }
}
export function tuft(S, m, seed, { n = 5, h = .3, w = .07, spread = .16, mat = 'grass', g = 'grass' } = {}) { const R = rng(seed); for (let i = 0; i < n; i++) { const hh = h * (.6 + R() * .7); S.add(blade(hh, w, (R() - .3) * hh * .7, 2), { mat: R() < .3 ? 'leaf' : mat, m: mul(m, tr((R() - .5) * spread * 2, 0, (R() - .5) * spread), ry((R() - .5) * 90), rz((R() - .5) * 46)), up: true, shadow: false, lit: true, sway: v => Math.pow(clamp(v[1] / hh, 0, 1), 1.5) * .5, group: g }) } }
/** One ivy leaf: three lobes, folded along the middle. */
const LEAF = { v: [[0,0,0],[.30,.10,.02],[.52,-.20,.06],[.30,-.40,.03],[.30,-.70,.05],[0,-1.05,.08],[-.30,-.70,.05],[-.30,-.40,.03],[-.52,-.20,.06],[-.30,.10,.02],[0,-.45,-.05]].map(v => v), f: [[10,1,0],[10,2,1],[10,3,2],[10,4,3],[10,5,4],[10,6,5],[10,7,6],[10,8,7],[10,9,8],[10,0,9]] };
export function ivy(S, a, len, seed, g = 'ivy', s0 = .13) { const R = rng(seed), n = Math.ceil(len / .062), pts = [a.slice()]; let p = a.slice(), dx = 0; for (let i = 0; i < n; i++) { dx = clamp(dx + (R() - .5) * .03, -.03, .03); p = [p[0] + dx, p[1] - .062, p[2] + (R() - .5) * .012]; pts.push(p); const u = i / n, s = s0 * (1.15 - u * .65) * (.75 + R() * .5), k = i % 2 ? 1 : -1; S.add(LEAF, { mat: R() < .30 ? 'grass' : 'leaf', m: mul(tr(p[0] + k * s * .28, p[1], p[2] + .015 + R() * .02), rz(k * (18 + R() * 34)), ry(k * 24), rx(-14 - R() * 26), sc(s)), shadow: false, sway: .5 * u, group: g, crease: 70 }) } if (pts.length > 2) S.add(tube(pts, .010, 4, false), { mat: 'leaf', group: g, shadow: false }) }
/** Superellipse point. */
export const sup = (a, rx, ry, n = 2.5) => { const c = Math.cos(a), s = Math.sin(a); return [Math.sign(c) * Math.pow(Math.abs(c), 2/n) * rx, Math.sign(s) * Math.pow(Math.abs(s), 2/n) * ry] };
/** Transform that puts +z along n and keeps up close to `u`. */
export const face = (p, n, u = [0, 1, 0]) => { const z = V.norm(n), x = V.norm(V.cross(u, z)); return { x, y: V.cross(z, x), z, o: p } };
/** Armour lame: a skin from ring(t, off) with a rolled lip at its lower edge. ring(t, off) returns the closed list of points at t, pushed out by off. */
export function lame(S, ring, t0, t1, { h = .16, n = 6, lip = .10, mat = 'enamel', lipmat = 'cream', part = 2, g = 'lame', h0 = 0, tuck = .05, crease = 38 } = {}) {
  S.add(loft(Array.from({ length: n + 1 }, (_, i) => { const u = i / n; return ring(mix(t0, t1, u), h0 + h * Math.pow(u, 1.4)) })), { mat, part, group: g, crease });
  const k = lip * .55 / Math.max(.2, Math.abs(ring(1, 0)[0][1] - ring(0, 0)[0][1])); // lip height in t
  S.add(loft([[-.2, -.02], [0, .30], [.55, .62], [1.1, .62], [1.6, .30], [1.7, -.1], [1.5, -.8], [1.3, -1.6 - h / lip]].map(([a, b]) => ring(t1 + a * k, h0 + h + b * lip * .7))), { mat: lipmat, part: lipmat === 'cream' ? P.lip : 0, group: g });
}
export { V, mix, clamp, sstep, loft, surf, box, prism, lathe, tube, sag, blob, blade, flat, mul, tr, rx, ry, rz, sc, basis, rng, apply };

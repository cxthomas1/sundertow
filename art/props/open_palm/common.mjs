// The Open Palm: shared materials, paint code and shapes. Units: Godot units, world axes.
import { V, mix, clamp, sstep, loft, surf, box, prism, lathe, tube, sag, blob, blade, flat, mul, tr, rx, ry, rz, sc, basis, rng, apply } from '../kit.mjs';
export const MATS = [{ name: 'none', base: '#ff00ff' },
  { name: 'enamel', base: '#a6d3df', type: 'cloth', sh1: '#6a90bf', sh2: '#454f8d' }, { name: 'enamel2', base: '#7fb6cf', type: 'cloth', sh1: '#4d71ab', sh2: '#363d7c' },
  { name: 'cream', base: '#fff3dc', type: 'cloth', sh1: '#d5b7bd', sh2: '#8f7ba6' }, { name: 'brass', base: '#eab04a', type: 'cloth', sh1: '#b9702f', sh2: '#7a3f38', hi: '#fff0b8' },
  { name: 'floor', base: '#ffeccd', type: 'cloth', sh1: '#e3bfae', sh2: '#b795aa' }, { name: 'leather', base: '#f1bd94', type: 'cloth', sh1: '#c07f7a', sh2: '#7e5073' },
  { name: 'dark', base: '#6b5478', type: 'cloth', sh1: '#46345f', sh2: '#2f2350' }, { name: 'grass', base: '#b7d774', type: 'cloth', sh1: '#74ab77', sh2: '#4b7f7e' },
  { name: 'leaf', base: '#93c46f', type: 'cloth', sh1: '#55906f', sh2: '#3a6472' }, { name: 'wood', base: '#dca676', type: 'cloth', sh1: '#a86c60', sh2: '#6e4560' },
  { name: 'wall', base: '#fff4e2', type: 'cloth', sh1: '#dcc3c8', sh2: '#a08cb0' }, { name: 'wall2', base: '#ffd9bd', type: 'cloth', sh1: '#dba39b', sh2: '#9d7391' },
  { name: 'roof', base: '#f28d6c', type: 'cloth', sh1: '#c25a62', sh2: '#833c64' }, { name: 'roof2', base: '#7fc0c4', type: 'cloth', sh1: '#4f88a6', sh2: '#3a5688' },
  { name: 'lamp', base: '#ffd980', type: 'glow' }, { name: 'glass', base: '#7fa6c4', type: 'cloth', sh1: '#5a78a8', sh2: '#3f4c86' }, { name: 'rope', base: '#e8cfa6', type: 'cloth' },
  { name: 'white', base: '#fffaf0', type: 'cloth', sh1: '#d8d0e4', sh2: '#a49cc4' }, { name: 'coral', base: '#ff9c80', type: 'cloth', sh1: '#d96a72', sh2: '#94456f' }, { name: 'sky', base: '#8fd0ea', type: 'cloth', sh1: '#5b93c8', sh2: '#3f5a9a' },
  { name: 'rust', base: '#c8764a', type: 'cloth', sh1: '#93494a', sh2: '#5e3050' }, { name: 'earth', base: '#c99a7c', type: 'cloth', sh1: '#946470', sh2: '#5f436b' }];
// part ids for paint()
export const P = { plain: 0, floor: 1, enamel: 2, lip: 3, tiles: 4, planks: 5, plaster: 6, pad: 7, stripes: 8, lining: 9, sleeve: 10, brass: 11 };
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
  float a = pn3(p * 0.9 + 11.0), b = pn3(p * 5.5), d = pn3(p * vec3(9.0, 0.8, 9.0)); float ch = a * 0.62 + b * 0.38; float lim = part == 2 ? 0.655 : 0.69;
  float chip = st(lim, ch), halo = st(lim - 0.028, ch); if (chip > 0.5) return vec4(mix(vec3(0.86, 0.56, 0.42), vec3(0.74, 0.44, 0.36), st(0.5, b)), 1.0); if (halo > 0.5) return vec4(0.93, 0.965, 0.95, 1.0);
  if (d > 0.70 && b > 0.35) return vec4(part == 2 ? vec3(0.715, 0.865, 0.900) : vec3(0.745, 0.880, 0.905), 1.0); return vec4(0.0); }
 if (part == 3) { float b = pn3(p * vec3(5.0, 9.0, 5.0)), a = pn3(p * 1.4 + 5.0); float ch = a * 0.6 + b * 0.4; if (ch > 0.69) return vec4(0.90, 0.68, 0.42, 1.0); if (ch > 0.665) return vec4(1.0, 0.985, 0.94, 1.0); return vec4(0.0); }
 if (part == 4) { float r = p.y * 7.0; float row = floor(r), f = fract(r), k = p.x * 6.0 + mod(row, 2.0) * 0.5; float h = ph3(vec3(floor(k), row, floor(p.z * 3.0))); float sc1 = abs(fract(k) - 0.5); float ln = pline(f - 0.10 - sc1 * sc1 * 1.0, 0.10); return h > 0.80 ? vec4(1.0, 0.70, 0.55, 1.0 - 0.0) * vec4(vec3(1.0), step(0.5, 1.0 - ln)) : (ln > 0.5 ? vec4(0.86, 0.47, 0.41, 1.0) : vec4(0.0)); }
 if (part == 5) { float k = p.x * 4.5; float ln = pline(fract(k) - 0.5, 0.06); if (ln > 0.5) return vec4(0.70, 0.47, 0.40, 1.0); float h = ph3(vec3(floor(k + 0.5), 1.0, 2.0)); return h > 0.62 ? vec4(0.925, 0.745, 0.560, 1.0) : vec4(0.0); }
 if (part == 6) { float a = pn3(p * vec3(2.2, 3.5, 2.2) + 7.0), b = pn3(p * 7.0); if (a * 0.7 + b * 0.3 > 0.68) return vec4(0.960, 0.800, 0.690, 1.0); return vec4(0.0); }
 if (part == 7) { float e = max(abs(p.x), abs(p.y)); float s = pline(e - 0.86, 0.018) * step(0.5, fract((abs(p.x) > abs(p.y) ? p.y : p.x) * 9.0)); if (s > 0.5) return vec4(1.0, 0.93, 0.82, 1.0); float a = pn3(p * vec3(2.5, 2.5, 1.0) + 2.0); if (a > 0.64) return vec4(0.985, 0.800, 0.655, 1.0); return vec4(0.0); }
 if (part == 8) { if (fract(p.x * 3.0) > 0.5) return vec4(1.0, 0.965, 0.90, 1.0); return vec4(0.0); }
 if (part == 9) { float a = p.x * 14.0; vec2 q = vec2(a, p.y * 4.0); float s = max(pline(fract(q.x + q.y) - 0.5, 0.045), pline(fract(q.x - q.y) - 0.5, 0.045)); if (s > 0.5) return vec4(0.77, 0.52, 0.46, 1.0); return vec4(0.0); }
 return vec4(0.0); }`;
// ---------- shapes used by more than one part of the stage
/** Raised plate on any curved surface: at(s,t,h) gives the point at height h over (s,t). Chamfered rim of width bs, bt (in s and t). */
export function plate(at, s0, s1, t0, t1, h, bs, bt, nu = 6, nv = 4, sink = -.04) {
  const U = [s0, s0, s0 + bs, ...Array.from({ length: nu - 1 }, (_, i) => mix(s0 + bs, s1 - bs, (i + 1) / nu)), s1 - bs, s1, s1], W = [t0, t0, t0 + bt, ...Array.from({ length: nv - 1 }, (_, i) => mix(t0 + bt, t1 - bt, (i + 1) / nv)), t1 - bt, t1, t1];
  const hh = (i, n) => i === 0 || i === n - 1 ? 0 : i === 1 || i === n - 2 ? 1 : 2; const R = W.map((t, j) => U.map((s, i) => { const k = Math.min(hh(i, U.length), hh(j, W.length)); return at(s, t, k === 0 ? sink : k === 1 ? h * .45 : h) }));
  const l = W.flatMap(t => U.map(s => [((s - s0) / (s1 - s0) - .5) * 2, ((t - t0) / (t1 - t0) - .5) * 2, 0])); return loft(R, { closed: false, l });
}
/** Round bolt head with a slot, along +z. */
export function bolt(scene, m, r, { mat = 'brass', slot = 0, group = 'bolts', seg = 12 } = {}) {
  const f = mul(m, rx(90)); scene.add(lathe([[r * 1.18, -r * .2], [r * 1.18, r * .10], [r * 1.02, r * .18], [r * .98, r * .20], [r * .94, r * .42], [r * .66, r * .60], [0, r * .62]].map(([a, b]) => [Math.max(a, 1e-5), b]), seg), { mat, m: f, crease: 30, group });
  if (r > .2) scene.add(box(r * 1.35, r * .16, r * .24), { mat: 'rust', m: mul(m, rz(slot), tr(0, 0, r * .55)), group });
}
export function house(S, m, { w = 1.1, d = 1, h = 1.1, rh = .7, wall = 'wall', roof = 'roof', win = 2, door = true, chimney = true, floors = 1, seed = 1, lit = 0, g = 'town' } = {}) {
  const R = rng(seed * 97 + 5), poly = [[-w/2, 0], [w/2, 0], [w/2, h], [0, h + rh], [-w/2, h]]; S.add(prism(poly, d, 0), { mat: wall, part: P.plaster, m, group: g, tess: .45 });
  const sl = Math.hypot(w/2, rh), an = Math.atan2(rh, w/2) * 180 / Math.PI, ov = .16; for (const s of [-1, 1]) S.add(box(sl + ov, .09, d + .28, .02), { mat: roof, part: P.tiles, m: mul(m, tr(s * w/4, h + rh/2, 0), rz(-s * an), tr(s * ov/2, .05, 0)), group: g, tess: .5, ls: 1 });
  S.add(box(.14, .10, d + .32, .02), { mat: 'cream', m: mul(m, tr(0, h + rh + .07, 0)), group: g });
  const fh = h / floors; for (let f = 0; f < floors; f++) { const n = f === 0 && door ? win : win; for (let i = 0; i < n; i++) { const x = n === 1 ? 0 : mix(-w * .27, w * .27, i / (n - 1)); if (f === 0 && door && i === (seed % n)) { S.add(box(w * .24, fh * .66, .06, .015), { mat: 'cream', m: mul(m, tr(x, fh * .33, d/2 + .01)), group: g }); S.add(box(w * .17, fh * .58, .08, 0), { mat: seed % 2 ? 'coral' : 'sky', m: mul(m, tr(x, fh * .30, d/2 + .015)), group: g }); continue }
      const y = f * fh + fh * .56, ww = w * .19, wh = fh * .34; S.add(box(ww + .09, wh + .09, .05, .012), { mat: 'cream', m: mul(m, tr(x, y, d/2 + .01)), group: g }); S.add(box(ww, wh, .06), { mat: R() < lit ? 'lamp' : 'glass', m: mul(m, tr(x, y, d/2 + .015)), group: g }); S.add(box(ww + .14, .05, .13, .01), { mat: seed % 3 ? 'leaf' : 'cream', m: mul(m, tr(x, y - wh/2 - .06, d/2 + .06)), group: g }) } }
  S.add(lathe([[1e-5, -.02], [w * .10, -.02], [w * .10, .02], [1e-5, .02]], 10), { mat: 'glass', m: mul(m, tr(0, h + rh * .38, d/2 + .01), rx(90)), group: g });
  if (chimney) { const cx = w * (seed % 2 ? .27 : -.27); S.add(box(.18, .55, .18, .02), { mat: 'wall2', m: mul(m, tr(cx, h + rh * .75, -d * .2)), group: g }); S.add(box(.25, .08, .25, .02), { mat: 'cream', m: mul(m, tr(cx, h + rh * .75 + .29, -d * .2)), group: g }) }
}
export function tuft(S, m, seed, { n = 5, h = .3, w = .07, spread = .16, mat = 'grass', g = 'grass' } = {}) { const R = rng(seed); for (let i = 0; i < n; i++) { const hh = h * (.6 + R() * .7); S.add(blade(hh, w, (R() - .3) * hh * .7, 2), { mat: R() < .3 ? 'leaf' : mat, m: mul(m, tr((R() - .5) * spread * 2, 0, (R() - .5) * spread), ry((R() - .5) * 90), rz((R() - .5) * 46)), up: true, shadow: false, lit: true, sway: v => Math.pow(clamp(v[1] / hh, 0, 1), 1.5) * .5, group: g }) } }
export function ivy(S, a, len, seed, g = 'ivy') { const R = rng(seed), n = Math.ceil(len / .13); let p = a.slice(); for (let i = 0; i < n; i++) { p = [p[0] + (R() - .5) * .07, p[1] - .13, p[2] + (R() - .5) * .03]; const s = .13 + R() * .09, k = i % 2 ? 1 : -1; S.add({ v: [[0,0,0],[s*.55,-s*.35,.03],[0,-s*1.15,.05],[-s*.55,-s*.35,.03]], f: [[0,3,2,1]] }, { mat: R() < .35 ? 'grass' : 'leaf', m: mul(tr(...p), rz(k * (25 + R() * 30)), ry(k * 20), rx(-R() * 25)), shadow: false, sway: .15 * i / n, group: g, crease: 60 }) } }
export { V, mix, clamp, sstep, loft, surf, box, prism, lathe, tube, sag, blob, blade, flat, mul, tr, rx, ry, rz, sc, basis, rng, apply };

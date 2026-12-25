// Four fingers curl up behind the palm, the thumb beside it. Enamel shells outside, leather pads inside (toward us), brass hinges at the joints.
import { Scene } from '../kit.mjs'; import * as C from './common.mjs'; const { V, mix, clamp, sstep, loft, surf, box, prism, lathe, tube, sag, blob, mul, tr, rx, ry, rz, sc, rng, apply, P, plate, bolt, tuft, ivy, sup, face } = C;
// joints: base, knuckle, middle, tip. w = half width, d = half depth at the base
export const FINGERS = {
  little: { j: [[-6.1, -1.1, -3.3], [-8.1, .7, -6.6], [-10.1, 3.7, -8.4], [-11.3, 6.3, -7.9]], w: 1.28, d: 1.0 },
  ring: { j: [[-2.35, -1.1, -3.4], [-3.35, .95, -7.8], [-4.45, 5.0, -10.2], [-4.95, 8.6, -9.3]], w: 1.45, d: 1.12 },
  middle: { j: [[1.75, -1.1, -3.4], [2.35, 1.05, -8.2], [2.95, 5.4, -10.8], [3.2, 9.3, -9.7]], w: 1.52, d: 1.18 },
  index: { j: [[5.8, -1.1, -3.3], [7.5, .85, -7.2], [9.2, 4.5, -9.3], [10.3, 7.7, -8.6]], w: 1.45, d: 1.12 },
  thumb: { j: [[4.6, -1.85, -2.4], [9.7, -1.85, -4.2], [12.5, 1.25, -5.2], [13.0, 4.7, -4.9]], w: 1.60, d: 1.22, thumb: true, gap: .15 } };
/** Frame of one bone: T along it, B across (to the right), N out of the pad, toward us and up. */
export function frame(a, b, f) { const T = V.norm(V.sub(b, a)), ref = f.thumb ? V.norm([-.55, .25, .8]) : [0, .35, 1]; const B = V.norm(V.cross(T, ref)), N = V.cross(B, T); return { T, B, N, L: V.len(V.sub(b, a)) } }
/** Point on a phalanx: s = angle (90 = middle of the pad), t = 0..1 along it. */
export function shell(f, k, tap = 1) { const a = f.j[k], b = f.j[k + 1], F = frame(a, b, f), w0 = f.w * Math.pow(.90, k) * tap, w1 = f.w * Math.pow(.90, k + 1) * .97, d0 = f.d * Math.pow(.88, k), d1 = f.d * Math.pow(.88, k + 1) * .97, tip = k === 2;
  const fn = (s, t, h = 0) => { let kx = 1, ky = 1; const q = clamp(t, -.2, 1.2); if (tip) { const e = clamp((q - .52) / .5, 0, 1); kx = ky = Math.pow(Math.max(0, 1 - Math.pow(e, 2.6)), .48) } else { const w = 1 - .085 * Math.sin(Math.PI * clamp(q, 0, 1)); kx = w } const c = sup(s, mix(w0, w1, q) * kx + h, mix(d0, d1, q) * ky + h, 2.7), len = tip ? F.L * 1.12 : F.L; return V.add(V.add(a, V.mul(F.T, len * q)), V.add(V.mul(F.B, c[0]), V.mul(F.N, c[1] * (c[1] > 0 ? .86 : 1)))) }; fn.F = F; fn.w = t => mix(w0, w1, t); fn.d = t => mix(d0, d1, t); return fn }
export function fingers() {
  const S = new Scene(C.MATS, C.PAINT), K = 40; let n = 0;
  for (const [name, f] of Object.entries(FINGERS)) { n++;
    for (let k = 0; k < 3; k++) { const sh = shell(f, k), F = sh.F, tip = k === 2, rg = (t, h) => Array.from({ length: K }, (_, i) => sh(i / K * Math.PI * 2, t, h)); const g = 'shell', gp = f.gap || .10, t0 = k ? gp : 0, t1 = tip ? 1 : 1 - gp * (k ? .8 : 1);
      const ts = Array.from({ length: tip ? 20 : 8 }, (_, i) => tip ? mix(t0, 1, Math.pow(i / 19, .62)) : mix(t0, t1, i / 7)); S.add(loft(ts.map(t => rg(t, 0)), { cap1: tip, cap0: !k, flip: true }), { mat: 'enamel2', part: P.enamel, group: g });
      // rolled lips at both ends, the sleeve of soft leather in the joint
      const L = F.L, lip = (t, s, m, h = .10) => S.add(loft([[0, -.02], [0, h * .8], [.03, h], [.10, h], [.13, h * .7], [.15, -.02]].map(([a, b]) => rg(t + s * a / L, b)), { flip: s > 0 }), { mat: m, part: m === 'cream' ? P.lip : 0, group: g });
      if (k) lip(t0 - .01, 1, 'cream'); if (!tip) { lip(t1 + .01, -1, k ? 'brass' : 'cream'); }
      if (!tip) { const nx = shell(f, k + 1), m0 = rg(t1 - .02, -.16), m1 = Array.from({ length: K }, (_, i) => nx(i / K * Math.PI * 2, gp + .02, -.16)), J = f.j[k + 1]; const rings = Array.from({ length: 9 }, (_, i) => { const u = i / 8, r = i % 2 ? .06 : -.05; return m0.map((p, q) => { const o = V.mix(p, m1[q], u), c = V.mix(V.mix(f.j[k], f.j[k + 1], t1), J, 1); return V.add(o, V.mul(V.norm(V.sub(o, c)), r)) }) }); S.add(loft(rings, { flip: true }), { mat: 'leather', group: 'joint' });
        // hinge caps left and right
        for (const s of [-1, 1]) { const B = V.norm(V.add(F.B, nx.F.B)), p = V.add(J, V.mul(B, s * (sh.w(1) * (f.thumb ? .84 : .99)))), m = face(p, V.mul(B, s), F.T); S.add(lathe([[.52, -.35], [.52, .06], [.46, .13], [.30, .13], [.26, .20], [1e-5, .22]], 20), { mat: 'brass', m: mul(m, rx(90)), group: 'joint' }) } }
      // pad: a raised leather cushion with a stitched edge, then a smaller enamel plate on the middle bones
      const a0 = Math.PI * .5 - (tip ? 1.02 : 1.0), a1 = Math.PI * .5 + (tip ? 1.02 : 1.0), p0 = k ? .20 : .30, p1 = tip ? .80 : .82; const am = (a0 + a1) / 2, ah = (a1 - a0) / 2, tm = (p0 + p1) / 2, th = (p1 - p0) / 2; const pt = (s, t, h) => { const u = (s - am) / ah, v = (t - tm) / th; return sh(am + ah * u * (1 - .20 * v * v * v * v), tm + th * v * (1 - .07 * u * u * u * u), h) };
      S.add(plate(pt, a0, a1, p0, p1, .10, .16, .07, 14, 8, -.04, true), { mat: tip ? 'leather' : 'enamel', part: tip ? P.print : P.enamel, group: 'pad', crease: 50 });
      for (const [s, t] of [[a0 + .24, p0 + .09], [a1 - .24, p0 + .09], [a0 + .24, p1 - .09], [a1 - .24, p1 - .09]]) { const p = pt(s, t, .09), q = pt(s, t, 1); bolt(S, face(p, V.sub(q, p)), .085, { seg: 8 }) }
      // a nail plate edge shows at the tip
      if (tip) S.add(plate(sh, Math.PI * 1.5 - .7, Math.PI * 1.5 + .7, .35, .82, .08, .1, .05, 8, 6, -.04, true), { mat: 'cream', group: 'pad' }) } }
  return S; }

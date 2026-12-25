// The palm: floor, rolled lip, armour plates, and the open sleeve underneath with its harbour.
import { Scene } from '../kit.mjs'; import * as C from './common.mjs'; const { V, mix, clamp, sstep, loft, surf, box, prism, lathe, tube, sag, blob, mul, tr, rx, ry, rz, sc, rng, P, plate, bolt, house, tuft, ivy } = C;
export const ZF = 1.2, ZB = -3.8, CY = -3.95; const RF = 1.0, RB = .9;
export const hw = z => { let w = 8 - Math.pow(Math.max(0, z), 1.4) * .22; if (z > ZF - RF) w -= RF - Math.sqrt(Math.max(0, RF*RF - (z - ZF + RF) ** 2)); if (z < ZB + RB) w -= RB - Math.sqrt(Math.max(0, RB*RB - (ZB + RB - z) ** 2)); return w };
const zs = Array.from({ length: 27 }, (_, i) => { const t = i / 26; return mix(ZB, ZF, t < .5 ? .5 - Math.sqrt(.25 - t*t) * 1 + 0 : .5 + Math.sqrt(.25 - (1-t)*(1-t))) }).map((z, i, a) => mix(z, mix(ZB, ZF, i / 26), .45));
// outline: right side back to front, front right to left, left side front to back, back left to right
const OUT = []; { for (const z of zs) OUT.push([hw(z), z]); const f = hw(ZF); for (let i = 1; i < 56; i++) OUT.push([mix(f, -f, i / 56), ZF]); for (const z of zs.slice().reverse()) OUT.push([-hw(z), z]); const b = hw(ZB); for (let i = 1; i < 24; i++) OUT.push([mix(-b, b, i / 24), ZB]) }
const N = OUT.length, OUTN = OUT.map((_, i) => { const a = OUT[(i+N-2)%N], b = OUT[(i+2)%N], d = [b[0]-a[0], b[1]-a[1]], l = Math.hypot(...d) || 1; return [d[1]/l, -d[0]/l] });
const at = (s, off, y) => { s = ((s % N) + N) % N; const i = Math.floor(s), f = s - i, j = (i+1)%N; const p = [mix(OUT[i][0], OUT[j][0], f), mix(OUT[i][1], OUT[j][1], f)], n = [mix(OUTN[i][0], OUTN[j][0], f), mix(OUTN[i][1], OUTN[j][1], f)]; return [p[0] - n[0]*off, y, p[1] - n[1]*off] };
const ring = (off, y) => OUT.map((_, i) => at(i, off, y)); const FR = 27, FL = 27 + 55; // index range of the front edge
const sup = (a, rx, ry, z, n = 2.5) => { const c = Math.cos(a), s = Math.sin(a); return [Math.sign(c) * Math.pow(Math.abs(c), 2/n) * rx, CY + Math.sign(s) * Math.pow(Math.abs(s), 2/n) * ry, z] }; const top = (x, rx, ry, n = 2.5) => CY + ry * Math.pow(Math.max(0, 1 - Math.pow(Math.min(1, Math.abs(x) / rx), n)), 1/n);
export function body() {
  const S = new Scene(C.MATS, C.PAINT);
  // floor
  S.add(surf(84, 26, (u, v) => { const z = zs[Math.round((1 - v) * 26)]; return [mix(-1, 1, u) * (hw(z) - .02), 0, z] }, { flip: false }), { mat: 'floor', part: P.floor, group: 'floor' });
  // rolled lip: the bright line you stand on
  S.add(loft([[.02, 0], [-.02, -.015], [-.05, -.06], [-.06, -.13], [-.05, -.21], [0, -.26], [.10, -.28], [.34, -.28]].map(([o, y]) => ring(o, y))), { mat: 'cream', part: P.lip, group: 'lip' });
  // plate 1: a band of separate enamel tiles with brass bolts
  S.add(loft([[.26, -.24], [.26, -1.10], [.5, -1.16]].map(([o, y]) => ring(o, y))), { mat: 'enamel2', group: 'plate' });
  const span = [[FR - 9.5, FR + 1.5], [FR + 1.5, FR + 11], [FR + 11, FR + 20], [FR + 20, FR + 35.5], [FR + 35.5, FR + 44.5], [FR + 44.5, FR + 54], [FR + 54, FR + 64.5], [FR - 20, FR - 9.5], [FR + 64.5, FR + 76]];
  span.forEach(([a, b], i) => { S.add(plate((s, t, h) => at(s, .24 - h - .05 * Math.sin((t + 1.04) / .62 * Math.PI), t), a + .16, b - .16, -1.05, -.36, .10, .28, .05, 10, 4), { mat: 'enamel', group: 'plate', crease: 32 }); });
  // plate 2: the heel of the hand, down to the sleeve
  const A = ring(.42, -1.12), rA = 6.32, rB = 2.62, Bq = A.map(([x, , z]) => { const xb = clamp(x * .93, -rA + .03, rA - .03); return [xb, top(xb, rA, rB) - .12, Math.min(z * .92 - .1, .82)] }), q = t => A.map((a, i) => { const b = Bq[i], c = [a[0], mix(a[1], b[1], .72), a[2] + .06]; return V.mix(V.mix(a, c, t), V.mix(c, b, t), t) });
  S.add(loft([0, .14, .28, .42, .56, .7, .84, 1].map(q)), { mat: 'enamel2', part: P.enamel, group: 'heel' });
  S.add(loft([[.40, -1.06], [.30, -1.10], [.27, -1.16], [.31, -1.22], [.44, -1.24]].map(([o, y]) => ring(o, y))), { mat: 'brass', group: 'lip' });
  // sleeve (cuff): outside, rolled rim, quilted lining, back wall
  const K = 112, R1 = (rx, ry, z) => Array.from({ length: K }, (_, i) => sup(i / K * Math.PI * 2, rx, ry, z)), sl = (pr, o) => S.add(loft(pr.map(([z, a, b]) => R1(a, b, z))), { group: 'cuff', ...o });
  sl([[-4.4, 5.6, 2.05], [-.6, 5.65, 2.1], [.3, 5.95, 2.3], [.80, 6.38, 2.62]], { mat: 'enamel', part: P.enamel });
  sl([[.74, 6.34, 2.58], [.80, 6.50, 2.70], [.90, 6.60, 2.80], [1.04, 6.64, 2.84], [1.18, 6.60, 2.80], [1.27, 6.50, 2.71], [1.29, 6.40, 2.62], [1.24, 6.32, 2.55], [1.12, 6.28, 2.52]], { mat: 'cream', part: P.lip });
  sl([[1.14, 6.30, 2.53], [1.12, 6.12, 2.38], [1.02, 6.06, 2.33]], { mat: 'enamel', part: P.enamel }); sl([[1.06, 6.10, 2.36], [1.10, 6.04, 2.31], [1.06, 5.97, 2.25], [.94, 5.95, 2.23]], { mat: 'brass' });
  { const pr = [[1.0, 5.98, 2.26], [.5, 5.62, 2.02], [-.3, 5.28, 1.84], [-1, 5.18, 1.78], [-2.4, 5.12, 1.75], [-3.6, 5.08, 1.72]], l = pr.flatMap((q, j) => Array.from({ length: K }, (_, i) => [i / K, j * .5, 0])); S.add(loft(pr.map(([z, a, b]) => R1(a, b, z)), { l, cap1: true }), { mat: 'leather', part: P.lining, group: 'cuff' }) }
  for (let i = 0; i < 22; i++) { const a = (i + .5) / 22 * Math.PI * 2, p = sup(a, 6.20, 2.45, 1.12); bolt(S, tr(...p), .085, { seg: 8 }) }
  span.forEach(([a, b], i) => { if (i > 6) return; for (const e of [a + .75, b - .75]) for (const y of [-.52, -.90]) { const p = at(e, .13, y), n = V.norm(V.sub(at(e, -1, y), p)); bolt(S, { x: V.norm(V.cross([0,1,0], n)), y: [0,1,0], z: n, o: p }, .055, { seg: 8 }) } });
  // the one big bolt of the giant
  { const p = [6.05, -1.92, .72], n = V.norm([.42, -.10, 1]), x = V.norm(V.cross([0,1,0], n)), m = { x, y: V.cross(n, x), z: n, o: p }; S.add(lathe([[.84, -.3], [.84, .02], [.78, .08], [.66, .08]].map(v => v), 28), { mat: 'cream', m: mul(m, rx(90)), group: 'bolts' }); bolt(S, mul(m, tr(0, 0, .06)), .55, { slot: 28, seg: 28 }) }
  return S;
}

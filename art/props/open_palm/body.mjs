// The palm: floor, rolled lip, plate band, three overlapping lames down to the wrist, and the bell-shaped cuff that stands in the clouds. The hand is bent back at the wrist, so the palm lies flat and open.
import { Scene } from '../kit.mjs'; import * as C from './common.mjs'; const { V, mix, clamp, sstep, loft, surf, box, prism, lathe, tube, sag, blob, mul, tr, rx, ry, rz, sc, rng, P, plate, bolt, house, tuft, ivy, sup, face, lame } = C;
export const ZF = 1.2, ZB = -3.8; const RF = 1.0, RB = .9;
export const hw = z => { let w = 8 - Math.pow(Math.max(0, z), 1.4) * .22; if (z > ZF - RF) w -= RF - Math.sqrt(Math.max(0, RF*RF - (z - ZF + RF) ** 2)); if (z < ZB + RB) w -= RB - Math.sqrt(Math.max(0, RB*RB - (ZB + RB - z) ** 2)); return w };
const zs = Array.from({ length: 27 }, (_, i) => { const t = i / 26; return mix(ZB, ZF, t < .5 ? .5 - Math.sqrt(.25 - t*t) * 1 + 0 : .5 + Math.sqrt(.25 - (1-t)*(1-t))) }).map((z, i, a) => mix(z, mix(ZB, ZF, i / 26), .45));
// outline: right side back to front, front right to left, left side front to back, back left to right
const OUT = []; { for (const z of zs) OUT.push([hw(z), z]); const f = hw(ZF); for (let i = 1; i < 56; i++) OUT.push([mix(f, -f, i / 56), ZF]); for (const z of zs.slice().reverse()) OUT.push([-hw(z), z]); const b = hw(ZB); for (let i = 1; i < 24; i++) OUT.push([mix(-b, b, i / 24), ZB]) }
const N = OUT.length, OUTN = OUT.map((_, i) => { const a = OUT[(i+N-2)%N], b = OUT[(i+2)%N], d = [b[0]-a[0], b[1]-a[1]], l = Math.hypot(...d) || 1; return [d[1]/l, -d[0]/l] }).map(n => [-n[0], -n[1]]).map((n, i) => { const o = OUT[i]; return n[0]*o[0] + n[1]*(o[1]+1.3) < 0 ? [-n[0], -n[1]] : n });
const at = (s, off, y) => { s = ((s % N) + N) % N; const i = Math.floor(s), f = s - i, j = (i+1)%N; const p = [mix(OUT[i][0], OUT[j][0], f), mix(OUT[i][1], OUT[j][1], f)], n = [mix(OUTN[i][0], OUTN[j][0], f), mix(OUTN[i][1], OUTN[j][1], f)]; return [p[0] - n[0]*off, y, p[1] - n[1]*off] };
const ring = (off, y) => OUT.map((_, i) => at(i, off, y)); const FR = 27, FL = 27 + 55; // index range of the front edge
// the heel of the hand: from the palm outline to the wrist oval
const WC = -3.75, WX = 4.0, WZ = 2.1, Y0 = -1.05, Y1 = -3.35; const A = ring(.36, 0), W = A.map(([x, , z]) => { const a = Math.atan2((z + 1.3) / 2.5, x / 8); const q = sup(a, WX, WZ, 2.3); return [q[0], 0, WC + q[1]] });
export const heel = (i, t, off = 0) => { const e = Math.pow(clamp(t, 0, 1.2), 1.9), a = A[i % N], w = W[i % N], n = OUTN[i % N], front = clamp(n[1] * 1.3, 0, 1), b = front * Math.sin(Math.PI * clamp(t * 1.05, 0, 1)) * (.95 * Math.exp(-(((a[0] - 4.6) / 1.9) ** 2)) + .75 * Math.exp(-(((a[0] + 4.2) / 2.4) ** 2)) - .12); const dn = -.55 * t; return [mix(a[0], w[0], e) + n[0] * (off + b), mix(Y0, Y1, Math.pow(Math.max(0, t), .78)) + dn * (off + b * .8), mix(a[2], w[2], e) + n[1] * (off + b)] };
const hring = (t, off) => OUT.map((_, i) => heel(i, t, off));
// cuff: bell from the wrist down into the cloud
export const cuff = (a, t, off = 0) => { const k = Math.pow(t, 1.35), rx = mix(WX - .15, 7.0, k), rz = mix(WZ - .1, 3.0, k), q = sup(a, rx + off, rz + off, 2.35); return [q[0], mix(Y1 - .1, -9.2, t) + off * .35, WC - .2 * t + q[1]] };
export function body() {
  const S = new Scene(C.MATS, C.PAINT);
  S.add(surf(96, 26, (u, v) => { const z = zs[Math.round((1 - v) * 26)]; return [mix(-1, 1, u) * (hw(z) - .02), 0, z] }), { mat: 'floor', part: P.floor, group: 'floor' });
  // rolled lip: the bright line you stand on, with a brass bead under it
  S.add(loft([[.02, 0], [-.03, -.02], [-.075, -.075], [-.085, -.15], [-.06, -.225], [0, -.27], [.12, -.29], [.34, -.29]].map(([o, y]) => ring(o, y))), { mat: 'cream', part: P.lip, group: 'lip' });
  S.add(loft([[.10, -.27], [.03, -.30], [.02, -.35], [.05, -.39], [.2, -.40]].map(([o, y]) => ring(o, y))), { mat: 'brass', group: 'lip' });
  S.add(loft([[.12, -.39], [.12, -.46], [.24, -.47]].map(([o, y]) => ring(o, y))), { mat: 'dark', group: 'lip' });
  // plate band
  S.add(loft([[.26, -.36], [.26, -1.16], [.6, -1.2]].map(([o, y]) => ring(o, y))), { mat: 'enamel2', group: 'plate' });
  const edges = [FR - 27, FR - 18, FR - 8.5, FR + 1.2, FR + 9.5, FR + 17.4, FR + 21.5, FR + 34.0, FR + 42.0, FR + 51.6, FR + 56.4, FR + 65, FR + 74, FR + 84], R = rng(4), PM = ['enamel', 'enamel', 'enamel', 'enamel', 'cream', 'enamel2', 'enamel', 'enamel', 'enamel', 'enamel2', 'enamel', 'enamel', 'enamel'];
  for (let k = 0; k < edges.length - 1; k++) { const a = edges[k], b = edges[k + 1], m = PM[k], hh = .12 + R() * .05; if (k === 5) { // a lost plate: planks nailed over the hole
      for (let j = 0; j < 4; j++) { const s0 = mix(a, b, j / 4) + .06, s1 = mix(a, b, (j + 1) / 4) - .06, p = at((s0 + s1) / 2, .17, -.74 + (R() - .5) * .04); S.add(box(.235, .70 + R() * .06, .09, .02), { mat: 'wood', part: P.planks, m: mul(tr(...p), rz((R() - .5) * 5)), group: 'plate' }); for (const y of [.24, -.24]) S.add(lathe([[.022, 0], [.022, .02], [1e-5, .03]], 6), { mat: 'dark', m: mul(tr(p[0], p[1] + y, p[2] + .045), rx(90)), group: 'plate' }) } continue }
    S.add(plate((s, t, h) => at(s, .25 - h - .06 * Math.sin((t + 1.10) / .70 * Math.PI), t), a + .12, b - .12, -1.10, -.48, hh, .30, .055, 12, 6, -.04, true), { mat: m, group: 'plate', crease: 32, part: m === 'cream' ? P.lip : P.enamel });
    if (b - a > 5) for (const e of [a + .85, b - .85]) for (const y of [-.57, -.97]) { const p = at(e, .25 - hh - .035, y), n = V.sub(at(e, -1, y), at(e, 0, y)); bolt(S, face(p, n), .052, { seg: 8 }) } }
  // round windows: people live in here
  for (const s of [FR + 5.4, FR + 27.8, FR + 38]) { const p = at(s, .06, -.77), m = face(p, V.sub(at(s, -1, 0), at(s, 0, 0))); S.add(lathe([[.24, -.05], [.24, .05], [.20, .08], [.17, .06], [.17, -.02]], 20), { mat: 'brass', m: mul(m, rx(90)), group: 'plate' }); S.add(lathe([[1e-5, 0], [.175, 0], [.175, .012], [1e-5, .02]], 16), { mat: s === FR + 27.8 ? 'glass' : 'lamp', m: mul(m, rx(90)), group: 'plate' }); S.add(box(.03, .34, .03), { mat: 'cream', m: mul(m, tr(0, 0, .03)), group: 'plate' }); S.add(box(.34, .03, .03), { mat: 'cream', m: mul(m, tr(0, 0, .03)), group: 'plate' }) }
  // heel: three lames
  lame(S, hring, -.02, .34, { h: .13, n: 7, lip: .11, mat: 'enamel', lipmat: 'cream' }); lame(S, hring, .30, .66, { h: .15, n: 7, lip: .10, mat: 'enamel2', lipmat: 'brass' }); lame(S, hring, .62, 1.0, { h: .13, n: 7, lip: .11, mat: 'enamel', lipmat: 'cream' });
  for (const [t, o, st, r] of [[.27, .115, 2.6, .05], [.59, .135, 3.4, .05], [.92, .12, 4, .045]]) for (let s = FR - 12; s < FR + 68; s += st) { const i = Math.round(s), p = heel(i, t, o), q = heel(i, t, o + 1); bolt(S, face(p, V.sub(q, p)), r, { seg: 7 }) }
  // wrist strap: leather with a brass buckle, then the bell cuff
  const K = 96, cr = (t, off) => Array.from({ length: K }, (_, i) => cuff(-i / K * Math.PI * 2, t, off)), cl = a => S.add(loft(a.map(([t, o]) => cr(t, o)), { flip: true }), a.o);
  const cu = (pr, o) => S.add(loft(pr.map(([t, f]) => cr(t, f))), { group: 'cuff', ...o });
  cu([[-.02, -.05], [.0, .10], [.02, .13], [.085, .13], [.105, .10], [.12, -.05]], { mat: 'leather' });
  cu([[.10, 0], [.18, .02], [.26, .04], [.34, .05], [.42, .05]], { mat: 'enamel', part: P.enamel }); cu([[.40, .03], [.405, .13], [.42, .17], [.45, .17], [.465, .13], [.47, .02]], { mat: 'cream', part: P.lip }); cu([[.46, .02], [.56, .02], [.68, .02], [.82, .02], [1, .02]], { mat: 'enamel2', part: P.enamel });
  { const p = cuff(Math.PI / 2 - .30, .05, .16), q = cuff(Math.PI / 2 - .30, .05, 1.16), m = face(p, V.sub(q, p)); for (const [w, h, x, y] of [[.95, .10, 0, .27], [.95, .10, 0, -.27], [.10, .64, -.44, 0], [.10, .64, .44, 0], [.70, .07, .1, 0]]) S.add(box(w, h, .12, .03), { mat: 'brass', m: mul(m, tr(x, y, .02)), group: 'cuff' }) }
  // raised ribs fanning down the cuff
  for (let i = 0; i < 13; i++) { const a = Math.PI * (.02 + .96 * i / 12), w = .045; S.add(plate((s, t, h) => cuff(s, t, .05 + h), a - w, a + w, .13, .395, .07, .012, .006, 2, 6), { mat: i % 3 === 1 ? 'brass' : 'cream', group: 'cuff' }); const p = cuff(a, .15, .12), q = cuff(a, .15, 1); bolt(S, face(p, V.sub(q, p)), .055, { seg: 8 }) }
  // the gate at the water line: the gauntlet is hollow, the ferries go in and out
  const ga = Math.PI / 2 + .02, arch = (r, h, n = 14) => { const o = [[r, -h], [r, 0]]; for (let i = 1; i < n; i++) { const a = i / n * Math.PI; o.push([Math.cos(a) * r, Math.sin(a) * r]) } o.push([-r, 0], [-r, -h]); return o }; const gm = mul(tr(0, -6.55, WC + 2.52), rx(-9));
  { const o = arch(1.12, 1.3), i = arch(.86, 1.3), rr = (a, z) => a.map(p => [p[0], p[1], z]); S.add(loft([rr(o, -.5), rr(o, .16), rr(o.map((p, k) => [mix(p[0], i[k][0], .2), mix(p[1], i[k][1], .2)]), .24), rr(o.map((p, k) => [mix(p[0], i[k][0], .8), mix(p[1], i[k][1], .8)]), .24), rr(i, .16), rr(i, -.5)], { closed: false }), { mat: 'cream', part: P.lip, m: gm, group: 'gate' }); S.add(prism(i.slice().map(p => [p[0] * 1.02, p[1] * 1.02]), .02), { mat: 'dark', m: mul(gm, tr(0, 0, .08)), group: 'gate', lit: true }); for (let k = 0; k < 9; k++) { const a = (k + .5) / 9 * Math.PI; bolt(S, mul(gm, tr(Math.cos(a) * .99, Math.sin(a) * .99, .24)), .05, { seg: 8 }) }
    S.add(lathe([[1e-5, -.1], [.09, -.1], [.12, .04], [.05, .14], [1e-5, .14]], 8), { mat: 'lamp', m: mul(gm, tr(0, .46, .14)), group: 'gate', lit: true }); S.add(tube([[0, .86, .14], [0, .58, .14]], .018, 5), { mat: 'dark', m: gm, group: 'gate' }) }
  // the one big bolt of the giant, on the ball of the thumb
  { const i = FR + 10, p = heel(i, .20, .10), q = heel(i, .20, 1.1), n = V.norm(V.add(V.sub(q, p), [.12, .10, .15])), m = face(V.add(p, V.mul(n, .02)), n); S.add(lathe([[.80, -.3], [.80, .06], [.75, .12], [.60, .12]], 32), { mat: 'cream', part: P.lip, m: mul(m, rx(90)), group: 'bolts' }); bolt(S, mul(m, tr(0, 0, .10)), .52, { slot: 28, seg: 32 }) }
  return S;
}

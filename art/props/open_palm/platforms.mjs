// The three platforms: same cream lip and brass bead as the palm, planks on top, a scalloped canvas skirt, brass brackets that reach back to the fingers.
import { Scene } from '../kit.mjs'; import * as C from './common.mjs'; const { V, mix, clamp, loft, surf, box, prism, lathe, tube, sag, mul, tr, rx, ry, rz, rng, P, bolt, ivy, tuft, face } = C;
export const PARTS = ['platforms', 'arms'];
function slab(S, x0, x1, y, { stripe = 'st_red', seed = 1, ferns = true } = {}) {
  const cx = (x0 + x1) / 2, hw = (x1 - x0) / 2, zf = 1.0, zb = -1.05, r = .32, R = rng(seed), O = []; const cor = (sx, z, s0) => { for (let i = 0; i <= 5; i++) { const a = (s0 + i / 5 * .5) * Math.PI; O.push([cx + sx * (hw - r) + Math.cos(a) * r, z + Math.sin(a) * r]) } };
  const edge = (a, b, n) => { for (let i = 1; i < n; i++) O.push(V.mix(a, b, i / n)) };
  cor(1, zf - r, 0); edge([cx + hw - r, zf], [cx - hw + r, zf], 14); cor(-1, zf - r, .5); edge([cx - hw, zf - r], [cx - hw, zb + r], 3); cor(-1, zb + r, 1); edge([cx - hw + r, zb], [cx + hw - r, zb], 8); cor(1, zb + r, 1.5); edge([cx + hw, zb + r], [cx + hw, zf - r], 3);
  const c = [cx, (zf + zb) / 2], ring = (o, yy) => O.map(([x, z]) => { const dx = x - c[0], dz = z - c[1], kx = (hw - o) / hw, kz = (1.025 - o) / 1.025; return [c[0] + dx * kx, y + yy, c[1] + dz * kz] });
  // deck, lip, bead, box, bottom
  S.add(loft([ring(.05, 0), ring(.9, 0)], { cap1: true }), { mat: 'floor', part: P.deck, group: 'deck' });
  S.add(loft([[.05, 0], [0, -.015], [-.045, -.055], [-.055, -.115], [-.035, -.17], [.02, -.205], [.16, -.215]].map(([o, yy]) => ring(o, yy))), { mat: 'cream', part: P.lip, group: 'lip' });
  S.add(loft([[.06, -.20], [.005, -.225], [0, -.26], [.03, -.29], [.12, -.295]].map(([o, yy]) => ring(o, yy))), { mat: 'brass', group: 'lip' });
  S.add(loft([[.05, -.28], [.05, -.37], [.12, -.375]].map(([o, yy]) => ring(o, yy))), { mat: 'dark', group: 'box' });
  S.add(loft([[.10, -.36], [.10, -.43], [.16, -.46], [.9, -.50]].map(([o, yy]) => ring(o, yy)), { cap1: true }), { mat: 'wood', group: 'box' });
  // canvas skirt: stripes that end in scallops. It hangs from the BACK edge: who flies past under a platform is never hidden by it
  const n = Math.round((x1 - x0) / .317), w = (x1 - x0 - .12) / n; for (let i = 0; i < n; i++) { const x = x0 + .06 + w * (i + .5), v = [], f = [], m = 6; for (let k = 0; k <= m; k++) { const u = k / m * 2 - 1, d = -.27 - .15 * Math.sqrt(Math.max(0, 1 - u * u)); v.push([u * w * .5, 0, 0], [u * w * .5, d * .55, .035], [u * w * .5, d, .05]) } for (let k = 0; k < m; k++) for (const j of [0, 1]) f.push([k*3+j+1, k*3+3+j+1, k*3+3+j, k*3+j]); S.add({ v, f }, { mat: i % 2 ? 'cream' : stripe, m: tr(x, y - .46, zb + .06), group: 'skirt', shadow: false, lit: true, sway: p => clamp(-p[1] / .4, 0, 1) * .10, crease: 60 }) }
  for (let i = 0; i < 5; i++) bolt(S, tr(mix(x0 + .35, x1 - .35, i / 4), y - .115, zf + .05), .035, { seg: 7 });
  if (ferns) { ivy(S, [x0 + .15, y - .46, zb + .16], .7 + R() * .3, seed); ivy(S, [x0 + .34, y - .46, zb + .16], .42, seed + 9); ivy(S, [x1 - .22, y - .46, zb + .16], .46, seed + 4); tuft(S, tr(x0 + .3, y, zb + .12), seed + 2, { n: 6, h: .17, spread: .14 }) } }
const arm = (S, pts, r = .10) => { S.add(tube(pts, r, 8), { mat: 'brass', group: 'arm', crease: 60 }) };
const curve = (a, b, c, n = 14) => Array.from({ length: n + 1 }, (_, i) => { const t = i / n; return V.add(V.add(V.mul(a, (1-t)*(1-t)), V.mul(b, 2*t*(1-t))), V.mul(c, t*t)) });
export function platforms() {
  const S = new Scene(C.MATS, C.PAINT); slab(S, -6.0, -2.2, 2.7, { seed: 3 }); slab(S, 2.2, 6.0, 2.7, { seed: 7, stripe: 'st_blue' }); slab(S, -1.9, 1.9, 5.4, { seed: 12, stripe: 'st_gold' });
  // lanterns and a bell under the side platforms
  for (const [x, y, l] of [[-2.75, 2.24, .52], [5.45, 2.24, .52]]) { const LZ = -.62; S.add(tube([[x, y, LZ], [x, y - l, LZ]], .014, 5), { mat: 'dark', group: 'lamp' }); S.add(lathe([[.02, .20], [.10, .13], [.12, .10], [.12, .08]], 8), { mat: 'brass', m: tr(x, y - l - .16, LZ), group: 'lamp' }); S.add(lathe([[1e-5, -.12], [.07, -.12], [.09, 0], [.08, .09], [1e-5, .09]], 8), { mat: 'lamp', m: tr(x, y - l - .16, LZ), group: 'lamp', lit: true }); S.add(lathe([[1e-5, -.17], [.06, -.17], [.09, -.13], [.09, -.11], [1e-5, -.11]], 8), { mat: 'brass', m: tr(x, y - l - .16, LZ), group: 'lamp' }) }
  return S; }

// brass struts from the platforms back to the fingers, almost hidden behind the platforms when you look straight on
export function arms() { const S = new Scene(C.MATS, C.PAINT);
  for (const [a, b] of [[[-4.6, 2.36, -.8], [-4.05, 2.55, -8.4]], [[-3.0, 2.36, -.8], [-3.7, 2.55, -8.4]], [[2.9, 2.36, -.8], [3.0, 2.6, -8.9]], [[5.2, 2.36, -.8], [7.55, 2.6, -8.0]], [[-1.1, 5.06, -.8], [-4.0, 5.9, -9.2]], [[1.1, 5.06, -.8], [2.7, 6.0, -9.8]]]) { arm(S, curve(a, V.add(V.mix(a, b, .5), [0, -.25, 0]), b)); S.add(lathe([[1e-5, 0], [.34, 0], [.34, .10], [.16, .14], [.12, .3]], 14), { mat: 'brass', m: mul(face(b, V.sub(a, b)), rx(90)), group: 'arm' }); arm(S, [V.add(a, [0, .25, .5]), a, V.add(a, [0, -.02, -.3])], .12) }
  return S; }

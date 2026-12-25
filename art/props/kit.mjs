// Parametric prop kit: crisp bevelled geometry for stages, in the same file format as art/sculpt (SCLP model.bin + model.json).
// World axes: x right, y up, z toward the camera, 1 = one Godot unit. Faces are counter-clockwise from outside.
// const s = new Scene(materials, paintGLSL); s.add(prim, {mat, part, m, crease, sway, tess, shadow}); s.write('open_palm/body')
import fs from 'fs'; import path from 'path'; import url from 'url';
export const ROOT = path.resolve(path.dirname(url.fileURLToPath(import.meta.url)), '../..');
// ---------- vectors and transforms (3x4, column vectors)
export const V = { add: (a, b) => [a[0]+b[0], a[1]+b[1], a[2]+b[2]], sub: (a, b) => [a[0]-b[0], a[1]-b[1], a[2]-b[2]], mul: (a, s) => [a[0]*s, a[1]*s, a[2]*s], dot: (a, b) => a[0]*b[0]+a[1]*b[1]+a[2]*b[2],
  cross: (a, b) => [a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]], len: a => Math.hypot(...a), norm: a => { const l = Math.hypot(...a) || 1; return [a[0]/l, a[1]/l, a[2]/l] }, mix: (a, b, t) => a.map((v, i) => v + (b[i] - v) * t) };
export const mix = (a, b, t) => a + (b - a) * t, clamp = (v, a, b) => Math.min(b, Math.max(a, v)), sstep = (a, b, v) => { const t = clamp((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t) };
const D = Math.PI / 180, ap = (m, v) => [0, 1, 2].map(i => m.x[i]*v[0] + m.y[i]*v[1] + m.z[i]*v[2] + m.o[i]), dir = (m, v) => [0, 1, 2].map(i => m.x[i]*v[0] + m.y[i]*v[1] + m.z[i]*v[2]);
export const apply = ap;
export const mul = (...ms) => ms.reduce((a, b) => ({ x: dir(a, b.x), y: dir(a, b.y), z: dir(a, b.z), o: ap(a, b.o) }));
export const I = { x: [1,0,0], y: [0,1,0], z: [0,0,1], o: [0,0,0] };
export const tr = (x, y, z) => ({ ...I, o: [x, y, z] }), sc = (x, y = x, z = x) => ({ x: [x,0,0], y: [0,y,0], z: [0,0,z], o: [0,0,0] });
export const rx = d => { const c = Math.cos(d*D), s = Math.sin(d*D); return { x: [1,0,0], y: [0,c,s], z: [0,-s,c], o: [0,0,0] } }, ry = d => { const c = Math.cos(d*D), s = Math.sin(d*D); return { x: [c,0,-s], y: [0,1,0], z: [s,0,c], o: [0,0,0] } }, rz = d => { const c = Math.cos(d*D), s = Math.sin(d*D); return { x: [c,s,0], y: [-s,c,0], z: [0,0,1], o: [0,0,0] } };
export const basis = (x, y, z, o) => ({ x, y, z, o });
export const rng = seed => { let a = seed >>> 0; return () => { a = (a + 0x6D2B79F5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296 } };
// ---------- primitives: {v:[points], f:[faces], l?:[local coordinates for paint]}
/** Rings of equal length joined into a skin. closed = rings are loops. Rings run so that (next in ring) x (next ring) points outwards. */
export function loft(rings, { closed = true, cap0 = false, cap1 = false, flip = false, l = null } = {}) {
  const n = rings[0].length, v = rings.flat(), f = [], m = closed ? n : n - 1;
  for (let j = 0; j < rings.length - 1; j++) for (let i = 0; i < m; i++) { const a = j*n+i, b = j*n+(i+1)%n, c = (j+1)*n+(i+1)%n, d = (j+1)*n+i; f.push(flip ? [a, d, c, b] : [a, b, c, d]) }
  const capf = (o, rev) => { const c = v.length, r = v.slice(o, o + n); v.push(r.reduce((s, p) => V.add(s, p), [0,0,0]).map(k => k / n)); if (l) l.push(l[o]); for (let i = 0; i < n; i++) { const a = o+i, b = o+(i+1)%n; f.push(rev !== flip ? [c, b, a] : [c, a, b]) } };
  if (l) l = l.slice(); if (cap0) capf(0, true); if (cap1) capf((rings.length - 1) * n, false);
  return { v, f, l };
}
/** Surface from a function of (u,v) in 0..1. */
export function surf(nu, nv, fn, { flip = false, local = null } = {}) { const r = [], l = []; for (let j = 0; j <= nv; j++) { const a = []; for (let i = 0; i <= nu; i++) { a.push(fn(i / nu, j / nv)); if (local) l.push(local(i / nu, j / nv)) } r.push(a) } return loft(r, { closed: false, flip, l: local ? l : null }) }
/** Box centred at the origin with chamfered edges. */
export function box(w, h, d, b = 0) {
  const x = w/2, y = h/2, z = d/2; if (!b) { const v = []; for (const k of [z, -z]) v.push([-x,-y,k],[x,-y,k],[x,y,k],[-x,y,k]); return { v, f: [[0,1,2,3],[5,4,7,6],[1,5,6,2],[4,0,3,7],[3,2,6,7],[4,5,1,0]] } }
  const v = [], id = {}, S = [-1, 1], f = []; for (const a of S) for (const c of S) for (const e of S) { id[[a,c,e,0]] = v.push([a*x, c*(y-b), e*(z-b)]) - 1; id[[a,c,e,1]] = v.push([a*(x-b), c*y, e*(z-b)]) - 1; id[[a,c,e,2]] = v.push([a*(x-b), c*(y-b), e*z]) - 1 }
  const out = q => { const p = q.map(i => v[i]), n = V.cross(V.sub(p[1], p[0]), V.sub(p[2], p[0])), c = p.reduce((s, k) => V.add(s, k), [0,0,0]); f.push(V.dot(n, c) < 0 ? q.slice().reverse() : q) };
  for (const a of S) { out([id[[a,-1,-1,0]], id[[a,1,-1,0]], id[[a,1,1,0]], id[[a,-1,1,0]]]); out([id[[-1,a,-1,1]], id[[1,a,-1,1]], id[[1,a,1,1]], id[[-1,a,1,1]]]); out([id[[-1,-1,a,2]], id[[1,-1,a,2]], id[[1,1,a,2]], id[[-1,1,a,2]]]) }
  for (const a of S) for (const c of S) { out([id[[a,c,-1,0]], id[[a,c,1,0]], id[[a,c,1,1]], id[[a,c,-1,1]]]); out([id[[a,-1,c,0]], id[[a,1,c,0]], id[[a,1,c,2]], id[[a,-1,c,2]]]); out([id[[-1,a,c,1]], id[[1,a,c,1]], id[[1,a,c,2]], id[[-1,a,c,2]]]); for (const e of S) out([id[[a,c,e,0]], id[[a,c,e,1]], id[[a,c,e,2]]]) }
  return { v, f };
}
/** Extrudes a polygon [[x,y]...] (counter-clockwise) along z, centred. b = chamfer of the front and back edges. */
export function prism(poly, d, b = 0) {
  const n = poly.length, z = d / 2, ins = poly.map((p, i) => { const a = poly[(i+n-1)%n], c = poly[(i+1)%n], e1 = V.norm([p[0]-a[0], p[1]-a[1], 0]), e2 = V.norm([c[0]-p[0], c[1]-p[1], 0]), n1 = [-e1[1], e1[0]], n2 = [-e2[1], e2[0]], k = 1 / Math.max(.3, 1 + n1[0]*n2[0] + n1[1]*n2[1]); return [p[0] + (n1[0]+n2[0])*k*b, p[1] + (n1[1]+n2[1])*k*b] });
  const R = b ? [ins.map(p => [...p, -z]), poly.map(p => [...p, -z+b]), poly.map(p => [...p, z-b]), ins.map(p => [...p, z])] : [poly.map(p => [...p, -z]), poly.map(p => [...p, z])];
  const g = loft(R), o = (R.length - 1) * n; g.f.push(R[0].map((_, i) => o + i), R[0].map((_, i) => n - 1 - i)); return g;
}
/** Spins a profile [[radius, y]...] (listed bottom to top) around y. */
export function lathe(prof, seg = 16, { sx = 1, sz = 1 } = {}) { return loft(prof.map(([r, y]) => Array.from({ length: seg }, (_, i) => { const a = -i / seg * Math.PI * 2; return [Math.cos(a) * r * sx, y, Math.sin(a) * r * sz] })), { cap0: prof[0][0] > 1e-4, cap1: prof[prof.length-1][0] > 1e-4 }) }
/** Round pipe or rope through points. r = number or function of t. */
export function tube(pts, r = .05, seg = 6, caps = true) {
  const n = pts.length, R = []; let up = [0, 1, 0]; for (let i = 0; i < n; i++) { const t = V.norm(V.sub(pts[Math.min(n-1, i+1)], pts[Math.max(0, i-1)])); if (Math.abs(V.dot(t, up)) > .95) up = [0, 0, 1]; const s = V.norm(V.cross(t, up)), u = V.cross(s, t), rr = typeof r === 'function' ? r(i / (n - 1)) : r; up = u; R.push(Array.from({ length: seg }, (_, k) => { const a = -k / seg * Math.PI * 2; return V.add(pts[i], V.add(V.mul(s, Math.cos(a) * rr), V.mul(u, Math.sin(a) * rr))) })) }
  return loft(R, { cap0: caps, cap1: caps });
}
export const sag = (a, b, d, n = 10) => Array.from({ length: n + 1 }, (_, i) => { const t = i / n, p = V.mix(a, b, t); p[1] -= d * 4 * t * (1 - t); return p });
/** Lumpy ball for foliage. */
export function blob(r, seed = 1, amp = .18, det = 2) {
  let v = [], f = []; const g = (1 + Math.sqrt(5)) / 2; for (const [a, b] of [[-1, g], [1, g], [-1, -g], [1, -g]]) v.push([a, b, 0]); for (const [a, b] of [[-1, g], [1, g], [-1, -g], [1, -g]]) v.push([0, a, b]); for (const [a, b] of [[g, -1], [g, 1], [-g, -1], [-g, 1]]) v.push([a, 0, b]);
  v = v.map(V.norm); f = [[0,11,5],[0,5,1],[0,1,7],[0,7,10],[0,10,11],[1,5,9],[5,11,4],[11,10,2],[10,7,6],[7,1,8],[3,9,4],[3,4,2],[3,2,6],[3,6,8],[3,8,9],[4,9,5],[2,4,11],[6,2,10],[8,6,7],[9,8,1]];
  for (let k = 0; k < det; k++) { const c = {}, m = (a, b) => { const q = a < b ? a + '_' + b : b + '_' + a; return c[q] ??= v.push(V.norm(V.add(v[a], v[b]))) - 1 }; f = f.flatMap(([a, b, d]) => { const x = m(a, b), y = m(b, d), z = m(d, a); return [[a, x, z], [b, y, x], [d, z, y], [x, y, z]] }) }
  const R = rng(seed), L = Array.from({ length: 9 }, () => [V.norm([R()-.5, R()-.3, R()-.5]), .6 + R()*.5]); return { v: v.map(p => { let k = 0; for (const [d, w] of L) k = Math.max(k, Math.pow(Math.max(0, V.dot(p, d)), 5) * w); return V.mul(p, r * (1 - amp + amp * 1.7 * k)) }), f };
}
/** Arched, tapered strip (grass, leaf). Two sided. */
export function blade(h, w, bend, n = 3) { const v = [], f = []; for (let i = 0; i <= n; i++) { const t = i / n, x = w * (1 - t * t) * .5; v.push([-x, h * t, bend * t * t], [x, h * t, bend * t * t]) } for (let i = 0; i < n; i++) f.push([i*2, i*2+1, i*2+3, i*2+2]); const m = v.length; for (const q of f.slice()) f.push(q.map(k => k + m).reverse()); return { v: v.concat(v.map(p => [p[0], p[1], p[2] - .002])), f } }
export const flat = (w, h) => ({ v: [[-w/2,-h/2,0],[w/2,-h/2,0],[w/2,h/2,0],[-w/2,h/2,0]], f: [[0,1,2,3]] });
// ---------- colour: same OKLCH shadow rules as art/sculpt/kernel.js
const hx = c => [1,3,5].map(i => parseInt(c.slice(i, i+2), 16) / 255), s2l = v => v <= .04045 ? v/12.92 : Math.pow((v+.055)/1.055, 2.4);
function toLch(c) { const [r,g,b] = hx(c).map(s2l), l = Math.cbrt(.4122214708*r+.5363325363*g+.0514459929*b), m = Math.cbrt(.2119034982*r+.6806995451*g+.1073969566*b), s = Math.cbrt(.0883024619*r+.2817188376*g+.6299787005*b), A = 1.9779984951*l-2.428592205*m+.4505937099*s, B = .0259040371*l+.7827717662*m-.808675766*s; return [.2104542553*l+.793617785*m-.0040720468*s, Math.hypot(A, B), (Math.atan2(B, A)*180/Math.PI+360)%360] }
function lchLin(L, C, H) { for (let k = 0; k < 40; k++) { const h = H*Math.PI/180, a = C*Math.cos(h), b = C*Math.sin(h), l = (L+.3963377774*a+.2158037573*b)**3, m = (L-.1055613458*a-.0638541728*b)**3, s = (L-.0894841775*a-1.291485548*b)**3, o = [4.0767416621*l-3.3077115913*m+.2309699292*s, -1.2684380046*l+2.6097574011*m-.3413193965*s, -.0041960863*l-.7034186147*m+1.707614701*s]; if (o.every(v => v >= -.0005 && v <= 1.0005)) return o.map(v => clamp(v, 0, 1)); C *= .94 } return [L,L,L].map(v => v**3) }
const hsh = (H, t, d) => { const e = ((t-H+540)%360)-180; return (H + Math.sign(e)*Math.min(Math.abs(e), d) + 360) % 360 };
export function tones(m) { const [L, C, H] = toLch(m.base), ty = m.type || 'cloth', r = { skin: .86, cloth: C < .03 ? .80 : .76, hair: .78, metal: .68, glass: .62, glow: .9, enamel: .76 }[ty], tg = H >= 25 && H <= 115 ? 25 : 285;
  const a = C < .03 ? lchLin(L*r, .035, 285) : lchLin(L*r, C, hsh(H, tg, 14)), b = C < .03 ? lchLin(L*r*.72, .045, 285) : lchLin(L*r*.72, C*.88, hsh(H, tg, 24)), q = (k, d) => m[k] ? hx(m[k]).map(s2l) : d;
  return { base: hx(m.base).map(s2l), s1: q('sh1', a), s2: q('sh2', b), hi: q('hi', lchLin(Math.min(.98, L+.14), C*.5, hsh(H, 95, 10))), line: q('line', lchLin(.19+.12*L, Math.min(C*.6, .08), C < .03 ? 285 : hsh(H, tg, 24))), type: { cloth: 0, skin: 1, metal: 2, glow: 3, hair: 4, glass: 5, enamel: 6 }[ty] } }
// ---------- ray casting for baked occlusion and sun shadow
class BVH { constructor(T) { const n = T.length / 9; this.T = T; this.ix = Int32Array.from({ length: n }, (_, i) => i); const c = new Float32Array(n * 3); for (let i = 0; i < n; i++) for (let k = 0; k < 3; k++) c[i*3+k] = (T[i*9+k] + T[i*9+3+k] + T[i*9+6+k]) / 3; this.N = []; this.build(0, n, c) }
  build(a, b, c) { const T = this.T, lo = [1e9,1e9,1e9], hi = [-1e9,-1e9,-1e9]; for (let i = a; i < b; i++) { const t = this.ix[i] * 9; for (let j = 0; j < 9; j++) { const k = j % 3, v = T[t+j]; if (v < lo[k]) lo[k] = v; if (v > hi[k]) hi[k] = v } } const id = this.N.length; this.N.push([...lo, ...hi, a, b, -1]); if (b - a > 6) { let ax = 0, e = -1; for (let k = 0; k < 3; k++) if (hi[k] - lo[k] > e) { e = hi[k] - lo[k]; ax = k } const s = this.ix.subarray(a, b); s.sort((p, q) => c[p*3+ax] - c[q*3+ax]); const m = (a + b) >> 1; this.build(a, m, c); this.N[id][8] = this.N.length; this.build(m, b, c) } }
  /** Distance to the nearest hit, or max. any = stop at the first hit. */
  cast(o, d, max, any) { const T = this.T, inv = [1/(d[0]||1e-9), 1/(d[1]||1e-9), 1/(d[2]||1e-9)], st = [0]; let best = max; while (st.length) { const i = st.pop(), N = this.N[i]; let t0 = 1e-4, t1 = best; for (let k = 0; k < 3; k++) { let a = (N[k] - o[k]) * inv[k], b = (N[k+3] - o[k]) * inv[k]; if (a > b) { const x = a; a = b; b = x } if (a > t0) t0 = a; if (b < t1) t1 = b } if (t0 > t1) continue; if (N[8] >= 0) { st.push(N[8], i + 1); continue }
      for (let j = N[6]; j < N[7]; j++) { const t = this.ix[j]*9, ax = T[t], ay = T[t+1], az = T[t+2], e1x = T[t+3]-ax, e1y = T[t+4]-ay, e1z = T[t+5]-az, e2x = T[t+6]-ax, e2y = T[t+7]-ay, e2z = T[t+8]-az, px = d[1]*e2z-d[2]*e2y, py = d[2]*e2x-d[0]*e2z, pz = d[0]*e2y-d[1]*e2x, det = e1x*px+e1y*py+e1z*pz; if (Math.abs(det) < 1e-12) continue; const q = 1/det, tx = o[0]-ax, ty = o[1]-ay, tz = o[2]-az, u = (tx*px+ty*py+tz*pz)*q; if (u < 0 || u > 1) continue; const qx = ty*e1z-tz*e1y, qy = tz*e1x-tx*e1z, qz = tx*e1y-ty*e1x, v = (d[0]*qx+d[1]*qy+d[2]*qz)*q; if (v < 0 || u + v > 1) continue; const h = (e2x*qx+e2y*qy+e2z*qz)*q; if (h > 1e-3 && h < best) { best = h; if (any) return h } } } return best } }
// ---------- scene
export class Scene {
  constructor(materials, paint = '') { this.mats = materials; this.paint = paint; this.pos = []; this.nor = []; this.loc = []; this.col = []; this.idx = []; this.occ = []; this.tags = {}; this.log = {} }
  m(name) { const i = this.mats.findIndex(m => m.name === name); if (i < 0) throw new Error('no material ' + name); return i }
  /** mat: name. part: id for paint(). m: transform. crease: degrees above which an edge stays hard. sway: 0..1 or fn(point before transform). tess: longest edge. shadow: casts. lit: true = never gets baked shadow. */
  add(prim, { mat, part = 0, m = I, crease = 38, sway = 0, tess = 0, shadow = true, lit = false, ls = 1, group = 'misc', up = false } = {}) {
    let { v, f, l } = prim; l = l || v; const mi = this.m(mat);
    if (tess) { const nv = v.slice(), nl = l.slice(), nf = []; for (const q of f) { if (q.length !== 4) { nf.push(q); continue } const [a, b, c, d] = q, nu = Math.max(1, Math.ceil(Math.max(V.len(V.sub(v[a], v[b])), V.len(V.sub(v[d], v[c]))) / tess)), nw = Math.max(1, Math.ceil(Math.max(V.len(V.sub(v[a], v[d])), V.len(V.sub(v[b], v[c]))) / tess)); if (nu * nw === 1) { nf.push(q); continue } const o = nv.length; for (let j = 0; j <= nw; j++) for (let i = 0; i <= nu; i++) { nv.push(V.mix(V.mix(v[a], v[b], i/nu), V.mix(v[d], v[c], i/nu), j/nw)); nl.push(V.mix(V.mix(l[a], l[b], i/nu), V.mix(l[d], l[c], i/nu), j/nw)) } for (let j = 0; j < nw; j++) for (let i = 0; i < nu; i++) { const k = o + j*(nu+1) + i; nf.push([k, k+1, k+nu+2, k+nu+1]) } } v = nv; l = nl; f = nf }
    const P = v.map(p => ap(m, p)), neg = V.dot(V.cross(m.x, m.y), m.z) < 0; if (neg) f = f.map(q => q.slice().reverse());
    const FN = f.map(q => { let n = [0,0,0]; for (let i = 1; i < q.length - 1; i++) n = V.add(n, V.cross(V.sub(P[q[i]], P[q[0]]), V.sub(P[q[i+1]], P[q[0]]))); return n }), U = FN.map(V.norm), at = {}; const key = p => p.map(k => Math.round(k * 2e3)).join(); const K = P.map(key); f.forEach((q, i) => q.forEach(a => (at[K[a]] ??= []).push(i)));
    const cs = Math.cos(crease * D), seen = {}, t0 = this.idx.length;
    f.forEach((q, i) => { if (V.len(FN[i]) < 1e-10) return; const ids = q.map(a => { let n = [0,0,0]; for (const j of at[K[a]]) if (V.dot(U[i], U[j]) >= cs) n = V.add(n, FN[j]); n = up ? [0, 1, 0] : V.norm(n); const k = a + '|' + n.map(x => Math.round(x * 200)).join(); if (seen[k] !== undefined) return seen[k]; const id = this.pos.length / 3; this.pos.push(...P[a]); this.nor.push(...n); this.loc.push(l[a][0]*ls, l[a][1]*ls, l[a][2]*ls, part); this.col.push(lit ? 2 : 1, typeof sway === 'function' ? sway(v[a]) : sway, mi, 1); return seen[k] = id }); for (let k = 1; k < ids.length - 1; k++) { this.idx.push(ids[0], ids[k], ids[k+1]); if (shadow) for (const a of [q[0], q[k], q[k+1]]) this.occ.push(...P[a]) } });
    this.log[group] = (this.log[group] || 0) + (this.idx.length - t0) / 3; return this;
  }
  /** Bakes contact occlusion and one hard sun shadow into the shading value (the toon shader subtracts (1 - ao) * 0.34 from its light value). extra = other scenes that also cast shadow. */
  bake({ key = [-.45, .75, .62], reach = 1.4, rays = 20, sun = 5, spread = .025, strength = 1.5, extra = [], dark = .42 } = {}) {
    const all = [this, ...extra].flatMap(s => [s.occ]), n = all.reduce((s, a) => s + a.length, 0), T = new Float32Array(n); let o = 0; for (const a of all) { T.set(a, o); o += a.length } const B = new BVH(T), K = V.norm(key), R = rng(7), dirs = Array.from({ length: rays }, (_, i) => { const r = Math.sqrt((i + .5) / rays), a = i * 2.39996; return [r * Math.cos(a), r * Math.sin(a), Math.sqrt(1 - r * r)] }), sd = Array.from({ length: sun }, (_, i) => { const a = i / sun * 6.283; return i ? [Math.cos(a) * spread, Math.sin(a) * spread] : [0, 0] }), kx = V.norm(V.cross(K, [0, 1, 0])), ky = V.cross(kx, K);
    for (let i = 0; i < this.pos.length / 3; i++) { if (this.col[i*4] > 1.5) { this.col[i*4] = 1; continue } const p = this.pos.slice(i*3, i*3+3), N = this.nor.slice(i*3, i*3+3), q = V.add(p, V.mul(N, .02)); const t = V.norm(V.cross(N, Math.abs(N[1]) > .9 ? [1,0,0] : [0,1,0])), b = V.cross(N, t); let oc = 0; for (const d of dirs) { const w = V.add(V.add(V.mul(t, d[0]), V.mul(b, d[1])), V.mul(N, d[2])), h = B.cast(q, w, reach, false); oc += 1 - h / reach }
      let ao = 1 - oc / rays * strength; const nk = V.dot(N, K); if (nk > -.05) { let s = 0; for (const e of sd) if (B.cast(q, V.norm(V.add(K, V.add(V.mul(kx, e[0]), V.mul(ky, e[1])))), 60, true) < 60) s++; s /= sun; const target = 1 - Math.max(0, nk * .5 + .5 - dark) / .34; ao = Math.min(ao, mix(1, target, s)) } this.col[i*4] = ao }
    return this;
  }
  write(id, meta = {}) {
    const used = [...new Set(this.col.filter((_, i) => i % 4 === 2))].sort((a, b) => a - b), map = Object.fromEntries(used.map((k, i) => [k, i])); if (used.length > 24) throw new Error('more than 24 materials in ' + id); for (let i = 2; i < this.col.length; i += 4) this.col[i] = map[this.col[i]]; this.mats = used.map(k => this.mats[k]);
    const dir = path.join(ROOT, 'game/data/props', id); fs.mkdirSync(dir, { recursive: true }); const nv = this.pos.length / 3, B = a => Buffer.from(a.buffer), F = a => new Float32Array(a), hd = Buffer.alloc(16); hd.write('SCLP', 0); hd.writeInt32LE(1, 4); hd.writeInt32LE(nv, 8); hd.writeInt32LE(this.idx.length, 12); const bw = new Float32Array(nv * 4); for (let i = 0; i < nv; i++) bw[i*4] = 1;
    fs.writeFileSync(path.join(dir, 'model.bin'), Buffer.concat([hd, B(F(this.pos)), B(F(this.nor)), B(F(this.loc)), B(F(this.col)), B(new Int32Array(nv * 4)), B(bw), B(new Int32Array(this.idx))]));
    fs.writeFileSync(path.join(dir, 'model.json'), JSON.stringify({ id, materials: this.mats.map(tones), mat_names: this.mats.map(m => m.name), palettes: [], paint: this.paint, tags: this.tags, sway: true, ...meta }));
    console.log(id, 'verts', nv, 'tris', this.idx.length / 3, JSON.stringify(this.log));
  }
}

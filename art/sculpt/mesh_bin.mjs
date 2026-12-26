// The compact mesh file of the game (model.bin, version 2). One writer for all tools: art/sculpt/sculpt.mjs and art/props/kit.mjs. Reader: game/src/view/mesh_bin.gd.
// node art/sculpt/mesh_bin.mjs pack model.bin [...]    rewrites files of version 1 (or 2 again) in the compact form
// node art/sculpt/mesh_bin.mjs info model.bin [...]    what is inside: size, vertices, blocks, step
// node art/sculpt/mesh_bin.mjs sample game/tests/data  writes one small made-up mesh in both versions, mesh_1.bin and mesh_2.bin, for the test t_mesh.gd
//
// File: "SCLP", int32 version = 2, int32 vertices, int32 indices, int32 method (3 = brotli), int32 size of the body, then the body, packed.
// Body: int32 blocks, int32 flags (1 = has bones), int32 own positions, int32 normal scale, float32 step, 3 x 0, then
//   blocks x 20 float32: first vertex, count, part, own (1 = positions of its own, 0 = local place x matrix), low corner of the local places (3), flip, matrix or low corner of the positions (12: x, y, z axis, origin)
//   uint16 x 3 local places      (value * step + low corner), all vertices
//   uint16 x 3 positions         the same way, only the vertices of blocks with positions of their own
//   uint16 x 3 normals           value / normal scale - 1
//   half   x 4 occlusion, ink width, material, flip
//   int32      indices, each as the difference to the one before; triangles already wind clockwise, as Godot wants them
//   int32 x 4 bones, float32 x 4 weights    only with flag 1
// step is one number for the whole file, so two parts that share an edge get exactly the same points and no gap opens. It is 1/32768 (a fortieth of a pixel at the closest camera),
// or larger if a part is larger than two units: size of the largest part / 65535. A block is a run of vertices of one part with a box of its own.
import fs from 'fs'; import zlib from 'zlib'; import url from 'url'; import path from 'path';
export const STEP = 1 / 32768, NORMAL = 511;
const F2 = new Float32Array(1), I2 = new Uint32Array(F2.buffer);
/** Number -> 16 bit float, rounded to the nearest. */
export function half(v) { F2[0] = v; const x = I2[0], s = x >>> 16 & 0x8000, e = (x >>> 23 & 255) - 112, m = x & 0x7fffff; if (e <= 0) return e < -10 ? s : s | Math.round((m | 0x800000) / 2 ** (14 - e)); if (e >= 31) return s | 0x7bff; const r = (e << 10) + Math.round(m / 8192); return s | Math.min(r, 0x7bff) }
export const unhalf = h => { const s = h & 0x8000 ? -1 : 1, e = h >> 10 & 31, m = h & 1023; return e ? s * 2 ** (e - 15) * (1 + m / 1024) : s * m / 2 ** 24 };

/** Matrix that turns the local places of vertices a..b into their positions (3 axes and origin, 12 numbers), or null when there is none that fits to within tol. */
function fit(loc, pos, a, b, tol) {
  const ok = M => { for (let i = a; i < b; i++) for (let k = 0; k < 3; k++) if (!(Math.abs(M[k] * loc[i*4] + M[3+k] * loc[i*4+1] + M[6+k] * loc[i*4+2] + M[9+k] - pos[i*3+k]) <= tol)) return false; return true };
  for (const s of [1, -1]) { const M = [s,0,0, 0,1,0, 0,0,1, pos[a*3] - s * loc[a*4], pos[a*3+1] - loc[a*4+1], pos[a*3+2] - loc[a*4+2]]; if (ok(M)) return M }   // moved, or moved and mirrored: every part of a sculpt
  const c = [0,0,0], n = b - a; for (let i = a; i < b; i++) for (let k = 0; k < 3; k++) c[k] += loc[i*4+k] / n; const A = Array.from({ length: 4 }, () => new Float64Array(7));
  for (let i = a; i < b; i++) { const r = [loc[i*4] - c[0], loc[i*4+1] - c[1], loc[i*4+2] - c[2], 1]; for (let j = 0; j < 4; j++) { for (let k = 0; k < 4; k++) A[j][k] += r[j] * r[k]; for (let k = 0; k < 3; k++) A[j][4+k] += r[j] * pos[i*3+k] } }
  const top = Math.max(A[0][0], A[1][1], A[2][2], 1e-12);
  for (let j = 0; j < 4; j++) { let p = j; for (let k = j + 1; k < 4; k++) if (Math.abs(A[k][j]) > Math.abs(A[p][j])) p = k; if (Math.abs(A[p][j]) < top * 1e-7) return null; [A[j], A[p]] = [A[p], A[j]]; for (let k = 0; k < 4; k++) if (k !== j) { const f = A[k][j] / A[j][j]; for (let q = j; q < 7; q++) A[k][q] -= f * A[j][q] } }
  const X = A.map((r, j) => [4, 5, 6].map(k => r[k] / r[j])), M = [...X[0], ...X[1], ...X[2], ...[0, 1, 2].map(k => X[3][k] - X[0][k] * c[0] - X[1][k] * c[1] - X[2][k] * c[2])];
  for (let k = 0; k < 3; k++) if (Math.abs(M[k]) + Math.abs(M[3+k]) + Math.abs(M[6+k]) > 2) return null;    // would make the rounding of the local places visible
  return ok(M) ? M : null;
}

/** m: {pos, nor (3 per vertex), loc, col (4 per vertex), idx (counter-clockwise from outside), bi, bw (4 per vertex, or none)}. cuts: vertex numbers where a new piece starts, if the tool knows them. -> {buf, info} */
export function encode(m, { step = STEP, normal = NORMAL, quality = 11, cuts = [] } = {}) {
  let { pos, nor, loc, col, idx, bi, bw } = m, nv = pos.length / 3; const bad = new Uint8Array(nv); let nbad = 0;
  for (let i = 0; i < nv; i++) { let s = 0; for (let k = 0; k < 3; k++) s += pos[i*3+k] + nor[i*3+k] + loc[i*4+k]; for (let k = 0; k < 4; k++) s += col[i*4+k]; if (!Number.isFinite(s)) { bad[i] = 1; nbad++ } }
  if (nbad) { // a point without a place cannot be drawn: leave it out, and its triangles with it
    const to = new Int32Array(nv).fill(-1), keep = []; for (let i = 0; i < nv; i++) if (!bad[i]) { to[i] = keep.length; keep.push(i) } const pick = (a, w) => { if (!a) return a; const o = new Float64Array(keep.length * w); keep.forEach((i, j) => { for (let k = 0; k < w; k++) o[j*w+k] = a[i*w+k] }); return o };
    const t = []; for (let i = 0; i < idx.length; i += 3) if (!bad[idx[i]] && !bad[idx[i+1]] && !bad[idx[i+2]]) t.push(to[idx[i]], to[idx[i+1]], to[idx[i+2]]);
    console.warn(`mesh: ${nbad} vertices without a place (NaN) and ${(idx.length - t.length) / 3} triangles left out`); cuts = cuts.map(c => { while (c < nv && bad[c]) c++; return c < nv ? to[c] : keep.length }); [pos, nor, loc, col, bi, bw, idx, nv] = [pick(pos, 3), pick(nor, 3), pick(loc, 4), pick(col, 4), pick(bi, 4), pick(bw, 4), t, keep.length];
  }
  const start = new Set([0, ...cuts]), runs = []; for (let i = 0; i < nv; i++) if (start.has(i) || loc[i*4+3] !== loc[i*4-1] || col[i*4+3] !== col[i*4-1]) runs.push([i, nv]); runs.forEach((r, i) => { if (runs[i+1]) r[1] = runs[i+1][0] });
  const box = (a, w, r) => { const lo = [1e9,1e9,1e9], hi = [-1e9,-1e9,-1e9]; for (let i = r[0]; i < r[1]; i++) for (let k = 0; k < 3; k++) { const v = a[i*w+k]; if (v < lo[k]) lo[k] = v; if (v > hi[k]) hi[k] = v } return [lo, hi] };
  // pieces with the same part and the same matrix become one block again
  const eq = (A, B) => A === B || A && B && A.every((v, i) => Math.abs(v - B[i]) < step / 50), blocks = [];
  for (const r of runs) { const M = fit(loc, pos, r[0], r[1], step / 2), p = blocks[blocks.length - 1]; if (p && loc[p.a*4+3] === loc[r[0]*4+3] && col[p.a*4+3] === col[r[0]*4+3] && eq(p.M, M)) p.b = r[1]; else blocks.push({ a: r[0], b: r[1], M }) }
  let big = 0; for (const b of blocks) { b.L = box(loc, 4, [b.a, b.b]); if (!b.M) b.P = box(pos, 3, [b.a, b.b]); for (const q of [b.L, b.P]) if (q) for (let k = 0; k < 3; k++) big = Math.max(big, q[1][k] - q[0][k]) }
  step = Math.fround(Math.max(step, big / 65530)); const low = v => Math.floor(v / step) * step, own = blocks.filter(b => !b.M).reduce((s, b) => s + b.b - b.a, 0);
  const H = new Float32Array(blocks.length * 20), L = new Uint16Array(nv * 3), P = new Uint16Array(own * 3), N = new Uint16Array(nv * 3), C = new Uint16Array(nv * 4), X = new Int32Array(idx.length); let o = 0;
  blocks.forEach((b, j) => { const l = b.L[0].map(low), p = b.P && b.P[0].map(low); H.set([b.a, b.b - b.a, loc[b.a*4+3], b.M ? 0 : 1, ...l, col[b.a*4+3], ...(b.M || [1,0,0, 0,1,0, 0,0,1, ...p])], j * 20);
    for (let i = b.a; i < b.b; i++) for (let k = 0; k < 3; k++) L[i*3+k] = Math.round((loc[i*4+k] - l[k]) / step); if (p) for (let i = b.a; i < b.b; i++) for (let k = 0; k < 3; k++) P[o++] = Math.round((pos[i*3+k] - p[k]) / step) });
  for (let i = 0; i < nv; i++) { for (let k = 0; k < 3; k++) N[i*3+k] = Math.round(Math.max(-1, Math.min(1, nor[i*3+k])) * normal) + normal; C[i*4] = half(Math.round(col[i*4] * 256) / 256); for (let k = 1; k < 4; k++) C[i*4+k] = half(col[i*4+k]) }
  let last = 0; for (let i = 0; i < idx.length; i++) { const v = idx[i % 3 === 0 ? i : i % 3 === 1 ? i + 1 : i - 1]; X[i] = v - last; last = v }
  const by = a => Buffer.from(a.buffer, a.byteOffset, a.byteLength), body = [by(new Int32Array([blocks.length, bi ? 1 : 0, own, normal])), by(new Float32Array([step, 0, 0, 0])), ...[H, L, P, N, C, X].map(by)]; if (bi) body.push(by(Int32Array.from(bi)), by(Float32Array.from(bw)));
  const raw = Buffer.concat(body), Z = zlib.constants, z = zlib.brotliCompressSync(raw, { params: { [Z.BROTLI_PARAM_QUALITY]: quality, [Z.BROTLI_PARAM_LGWIN]: 22, [Z.BROTLI_PARAM_SIZE_HINT]: raw.length } });
  const h = Buffer.alloc(24); h.write('SCLP', 0); [2, nv, idx.length, 3, raw.length].forEach((v, i) => h.writeInt32LE(v, 4 + i * 4)); const buf = Buffer.concat([h, z]); return { buf, info: { verts: nv, tris: idx.length / 3, blocks: blocks.length, own, step, bytes: buf.length } };
}

/** Reads both versions. -> the same arrays encode() takes. */
export function decode(b) {
  if (b.toString('latin1', 0, 4) !== 'SCLP') throw new Error('not a mesh file'); const ver = b.readInt32LE(4), nv = b.readInt32LE(8), ni = b.readInt32LE(12); let o = 16; const take = (T, n) => { const a = new T(b.buffer.slice(b.byteOffset + o, b.byteOffset + o + n * T.BYTES_PER_ELEMENT)); o += n * T.BYTES_PER_ELEMENT; return a };
  if (ver === 1) { const m = { pos: take(Float32Array, nv*3), nor: take(Float32Array, nv*3), loc: take(Float32Array, nv*4), col: take(Float32Array, nv*4), bi: take(Int32Array, nv*4), bw: take(Float32Array, nv*4), idx: take(Int32Array, ni) }; if (m.bi.every(v => v === 0)) delete m.bi, delete m.bw; return m }
  b = zlib.brotliDecompressSync(b.subarray(24)); o = 0; const [nb, flags, own, normal] = take(Int32Array, 4), [step] = take(Float32Array, 4), H = take(Float32Array, nb*20), L = take(Uint16Array, nv*3), P = take(Uint16Array, own*3), N = take(Uint16Array, nv*3), C = take(Uint16Array, nv*4), X = take(Int32Array, ni);
  const m = { pos: new Float32Array(nv*3), nor: Float32Array.from(N, v => v / normal - 1), loc: new Float32Array(nv*4), col: Float32Array.from(C, unhalf), idx: new Int32Array(ni), step, blocks: nb }; let q = 0, s = 0;
  for (let j = 0; j < nb; j++) { const h = H.subarray(j*20, j*20+20); for (let i = h[0]; i < h[0] + h[1]; i++) { for (let k = 0; k < 3; k++) m.loc[i*4+k] = L[i*3+k] * step + h[4+k]; m.loc[i*4+3] = h[2]; for (let k = 0; k < 3; k++) m.pos[i*3+k] = h[3] ? P[q++] * step + h[17+k] : m.loc[i*4] * h[8+k] + m.loc[i*4+1] * h[11+k] + m.loc[i*4+2] * h[14+k] + h[17+k] } }
  for (let i = 0; i < ni; i++) { s += X[i]; m.idx[i % 3 === 0 ? i : i % 3 === 1 ? i + 1 : i - 1] = s } if (flags & 1) { m.bi = take(Int32Array, nv*4); m.bw = take(Float32Array, nv*4) } return m;
}

/** The first form of the file: 32 bit numbers, one after the other. Nothing writes it any more, only the test does. */
export function encode1(m) { const nv = m.pos.length / 3, F = a => Buffer.from(Float32Array.from(a).buffer), I = a => Buffer.from(Int32Array.from(a).buffer), h = Buffer.alloc(16); h.write('SCLP', 0); [1, nv, m.idx.length].forEach((v, i) => h.writeInt32LE(v, 4 + i * 4)); return Buffer.concat([h, F(m.pos), F(m.nor), F(m.loc), F(m.col), I(m.bi), F(m.bw), I(m.idx)]) }
/** A made-up mesh with everything the format has to carry: a part that is moved, one that is mirrored, one that is turned and scaled, one whose places follow no matrix, one nine units long, and two bones that share a point. */
function sample() {
  let a = 12345; const R = () => (a = (a * 1103515245 + 12345) & 0x7fffffff) / 0x7fffffff, m = { pos: [], nor: [], loc: [], col: [], bi: [], bw: [], idx: [] }, c = Math.cos(.7), s = Math.sin(.7);
  [p => [p[0] + .3, p[1] + 1.2, p[2] - .1], p => [-p[0] - .3, p[1] + 1.2, p[2] - .1], p => [(c * p[0] - s * p[1]) * 1.3, s * p[0] + c * p[1] + 4, p[2] - 9], p => [p[0] ** 2, Math.sin(p[1] * 9), p[2] + p[0]], p => [p[0] * 9, p[1], p[2]]].forEach((f, part) => { const o = m.pos.length / 3, k = part === 4 ? 9 : 1;
    for (let i = 0; i < 60; i++) { const p = [R() - .5, R() * .8 - .2, R() * .3], z = R() * 2 - 1, w = R() * 6.283, q = Math.sqrt(1 - z * z), t = i % 5 ? 0 : R(); m.pos.push(...f(p)); m.nor.push(...(i % 7 ? [q * Math.cos(w), q * Math.sin(w), z] : [0, i % 2 ? 1 : -1, 0])); m.loc.push(p[0] * k, p[1], p[2], part * 19); m.col.push(R() * 1.7 - .7, part ? 1 : R(), part * 4, part === 1 ? -1 : 1); m.bi.push(part, t ? part + 1 : 0, 0, 0); m.bw.push(1 - t, t, 0, 0) }
    for (let i = 0; i < 40; i++) { const x = o + Math.floor(R() * 58); m.idx.push(x, x + 1, x + 2) } });
  return m;
}

/** Writes a mesh and says how big it became. */
export function write(file, m, opt) { const { buf, info } = encode(m, opt), t = file + '.new'; fs.writeFileSync(t, buf); fs.renameSync(t, file); return info }

if (process.argv[1] && import.meta.url === url.pathToFileURL(path.resolve(process.argv[1])).href) {
  const [cmd, ...files] = process.argv.slice(2).filter(a => !a.startsWith('--')), q = +(process.argv.find(a => a.startsWith('--quality='))?.slice(10) || 11);
  for (const f of files) { const b = cmd === 'sample' ? null : fs.readFileSync(f), v = b?.readInt32LE(4); if (cmd === 'pack') { const m = decode(b), i = write(f, m, { quality: q }), n = decode(fs.readFileSync(f)); let far = 0; if (n.pos.length === m.pos.length) for (let k = 0; k < n.pos.length; k++) far = Math.max(far, Math.abs(n.pos[k] - m.pos[k])); console.log(`${f}: ${(b.length / 1e6).toFixed(2)} -> ${(i.bytes / 1e6).toFixed(2)} MB, ${i.verts} vertices, ${i.blocks} blocks, step 1/${Math.round(1 / i.step)}, no point moved by more than ${far.toFixed(6)}`) } else if (cmd === 'sample') { const m = sample(); fs.writeFileSync(f + '/mesh_1.bin', encode1(m)); write(f + '/mesh_2.bin', m) } else { const m = decode(b); console.log(`${f}: version ${v}, ${(b.length / 1e6).toFixed(2)} MB, ${m.pos.length / 3} vertices, ${m.idx.length / 3} triangles${v > 1 ? `, ${m.blocks} blocks, step 1/${Math.round(1 / m.step)}` : ''}`) } }
}

// node art/props/open_palm/build.mjs [body fingers platforms town ...]  -> game/data/props/open_palm/<part>/. Without names: everything (about 10 s).
import fs from 'fs'; const dir = new URL('.', import.meta.url), want = process.argv.slice(2), t0 = Date.now(), all = {};
for (const f of ['body', 'fingers', 'platforms', 'town', 'life', 'far']) if (fs.existsSync(new URL(f + '.mjs', dir))) { const m = await import('./' + f + '.mjs'); for (const k of m.PARTS || [f]) all[k] = m[k] }
for (const k of want.length ? want : Object.keys(all)) { const S = all[k](), o = S.bakeOpts || {}; S.bake(o); S.write('open_palm/' + k, S.metaExtra || {}); console.log(k, (Date.now() - t0) / 1000 + 's') }

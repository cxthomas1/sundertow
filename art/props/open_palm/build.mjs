// node art/props/open_palm/build.mjs [body|platform|town|...]  -> game/data/props/open_palm/<part>/
const want = process.argv.slice(2), t0 = Date.now(); const { body } = await import('./body.mjs');
const all = { body };
for (const k of want.length ? want : Object.keys(all)) { const S = all[k](); S.bake(); S.write('open_palm/' + k); console.log(k, (Date.now() - t0) / 1000 + 's') }

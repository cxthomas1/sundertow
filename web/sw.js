/* Keeps the game on the device after the first visit: from then on it starts from here, with or without a network.
 * A new build has a new tag. It loads its files beside the old ones while the old version is being played, waits, and takes over at the next start (shell.js, fresh()). */
const TAG = 'game-' + 'BUILD', SMALL = (() => { try { new DecompressionStream('brotli'); return true; } catch (_) { return false; } })(), FILES = ['FILES'].flatMap(f => f.gz ? (SMALL ? f.br : f.gz) : f); // the engine comes in two packings, only one is kept
self.addEventListener('install', e => e.waitUntil((async () => {
	const now = await caches.open(TAG);
	for (const f of FILES) { // one after the other: a phone network likes that better. The big files have their content in their name, so an old copy is as good as a new one; the page may have put them here already
		if (await now.match(f)) continue; const fixed = /\.(bin|ogg)$/.test(f), old = fixed && await caches.match(f); if (old) { await now.put(f, old); continue; }
		const r = await fetch(new Request(f, { cache: fixed ? 'default' : 'reload' })); if (!r.ok) throw new Error(f + ' ' + r.status);
		await now.put(f, r.redirected ? new Response(await r.blob(), { status: 200, headers: r.headers }) : r); // a browser refuses a kept answer that came by a detour
	}
})()));
self.addEventListener('message', e => { if (e.data === 'go') self.skipWaiting(); });
self.addEventListener('activate', e => e.waitUntil((async () => { for (const k of await caches.keys()) if (k !== TAG && k.startsWith('game-')) await caches.delete(k); await self.clients.claim(); })()));
self.addEventListener('fetch', e => {
	const u = new URL(e.request.url); if (e.request.method !== 'GET' || u.origin !== location.origin) return;
	const start = e.request.mode === 'navigate' && (u.pathname === new URL('./', location).pathname || u.pathname.endsWith('/index.html'));
	e.respondWith((async () => {
		const c = await caches.open(TAG), kept = await c.match(start ? './' : e.request, { ignoreSearch: true }); if (kept) return kept;
		const r = await fetch(e.request); if (r.ok && /\.(bin|ogg)$/.test(u.pathname)) c.put(e.request, r.clone()).catch(() => {}); // the engine in the other packing, if the page could not use the first
		return r;
	})());
});

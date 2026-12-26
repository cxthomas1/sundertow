/* Keeps the game on the device after the first visit. A new build has a new tag: it loads its files beside the old ones and then drops those. */
const TAG = 'game-' + 'BUILD', FILES = ['FILES'];
self.addEventListener('install', e => e.waitUntil((async () => {
	const now = await caches.open(TAG);
	for (const f of FILES) { const fixed = /\.(bin|ogg)$/.test(f), old = fixed && await caches.match(f); if (old) await now.put(f, old); else await now.add(new Request(f, { cache: fixed ? 'default' : 'reload' })); }
	await self.skipWaiting();
})()));
self.addEventListener('activate', e => e.waitUntil((async () => { for (const k of await caches.keys()) if (k !== TAG) await caches.delete(k); await self.clients.claim(); })()));
self.addEventListener('fetch', e => {
	if (e.request.method !== 'GET' || new URL(e.request.url).origin !== location.origin) return;
	e.respondWith(caches.match(e.request.mode === 'navigate' ? 'index.html' : e.request, { ignoreSearch: true }).then(r => r || fetch(e.request)));
});

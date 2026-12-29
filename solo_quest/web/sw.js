// Keeps the app opening without internet. tool/release_web.sh fills in the two
// lines below; a changed version makes phones fetch the new app in the
// background; the open page keeps running and the next start is the new one.
const VERSION = 'dev';
const FILES = [];
const CACHE = 'solo-quest-' + VERSION;

self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(FILES.map((f) => new Request(f, { cache: 'reload' })))).then(() => self.skipWaiting()));
});
self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys()
      .then((ks) => Promise.all(ks.filter((k) => k.startsWith('solo-quest-') && k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});
self.addEventListener('fetch', (e) => {
  const u = new URL(e.request.url);
  if (VERSION === 'dev' || e.request.method !== 'GET' || ![location.origin, 'https://fonts.gstatic.com'].includes(u.origin)) return;
  e.respondWith((async () => {
    const c = await caches.open(CACHE);
    const key = e.request.mode === 'navigate' ? './' : e.request;
    const hit = await c.match(key, { ignoreSearch: true });
    if (hit) return hit;
    const r = await fetch(e.request);
    if (r.status === 200) e.waitUntil(c.put(key, r.clone()));
    return r;
  })());
});

// Wait for existing clients to close. Never delete the previous shell or notes.
self.addEventListener('install', event => event.waitUntil((async () => {
  const cache = await caches.open(version);
  await cache.addAll(files.map(url => new Request(url, {cache:'reload'})));
})()));
self.addEventListener('fetch', event => {
  const url = new URL(event.request.url);
  const path = url.pathname === '/' ? '/index.html' : url.pathname;
  if (event.request.method !== 'GET' || url.origin !== location.origin || !files.includes(path)) return;
  event.respondWith(caches.open(version).then(async cache =>
    await cache.match(path) || fetch(event.request)));
});

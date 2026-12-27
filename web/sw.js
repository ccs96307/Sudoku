'use strict';

const CACHE = 'still-sudoku-offline-v1.0.0-9';
const SHELL = ['./', './index.html', './privacy.html', './manifest.webmanifest', './favicon.svg',
  './icon-192.png', './icon-512.png', './notices.txt',
  './styles.css', './i18n.js', './generator.js', './app.js', './storage.js',
  './library.js', './scan.js', './scan-worker.js', './recognizer.js', './digits.bin'];

self.addEventListener('install', (event) => {
  // A broken deploy never replaces a complete local shell.
  event.waitUntil(caches.open(CACHE).then((cache) => cache.addAll(
      SHELL.map((path) => new Request(path, {cache: 'reload'})))));
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter((key) =>
      key.startsWith('still-sudoku-') && key !== CACHE).map((key) => caches.delete(key)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET' || !request.url.startsWith(self.registration.scope)) return;
  const key = request.mode === 'navigate' && new URL(request.url).pathname ===
      new URL(self.registration.scope).pathname ? './index.html' : request;
  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    return await cache.match(key, {ignoreSearch: true}) || fetch(request);
  })());
});

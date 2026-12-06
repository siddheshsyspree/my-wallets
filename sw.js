// Offline support: page = network first (so updates show), everything else = cache first.
const CACHE = "wallets-v62";
const CORE = ["./", "index.html", "manifest.webmanifest", "icon-192.png", "icon-512.png", "logo-white.png"];
self.addEventListener("install", e => { e.waitUntil(caches.open(CACHE).then(c => c.addAll(CORE))); self.skipWaiting(); });
self.addEventListener("activate", e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))));
  self.clients.claim();
});
self.addEventListener("fetch", e => {
  const req = e.request;
  if (req.method !== "GET" || !req.url.startsWith("http")) return;
  if (req.url.includes("version.json")) return;   // update check always goes to the network
  if (req.mode === "navigate") {
    // no-cache: always ask GitHub if the page changed (cheap check), so a reopen never shows a stale page
    e.respondWith(fetch(new Request(req, {cache: "no-cache"})).then(r => { if (r.ok) { const copy = r.clone(); caches.open(CACHE).then(c => c.put("./", copy)); } return r; })
      .catch(() => caches.match("./")));
    return;
  }
  e.respondWith(caches.match(req).then(hit => hit || fetch(req).then(r => {
    if (r.ok || r.type === "opaque") { const copy = r.clone(); caches.open(CACHE).then(c => c.put(req, copy)); }
    return r;
  })));
});

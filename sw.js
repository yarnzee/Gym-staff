// Minimal service worker so the app can be installed. It caches nothing,
// so staff always get the latest version and live data.
self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", e => e.waitUntil(self.clients.claim()));
self.addEventListener("fetch", () => {});

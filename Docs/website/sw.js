"use strict";
const CACHE = "sofutest-__BUILD_ID__";
const SHELL = "__PRECACHE__";
self.addEventListener("install", (event) => {
	event.waitUntil(
		caches
			.open(CACHE)
			.then((cache) => cache.addAll(SHELL))
			.then(() => self.skipWaiting()),
	);
});
self.addEventListener("activate", (event) => {
	event.waitUntil(
		caches
			.keys()
			.then((keys) =>
				Promise.all(
					keys
						.filter(
							(key) =>
								key.startsWith("sofutest-") && key !== CACHE,
						)
						.map((key) => caches.delete(key)),
				),
			)
			.then(() => self.clients.claim()),
	);
});
self.addEventListener("fetch", (event) => {
	const url = new URL(event.request.url),
		scope = new URL(self.registration.scope);
	// Never cache certificate/OTA data, API responses, user links or uploaded files.
	if (
		event.request.method !== "GET" ||
		url.origin !== scope.origin ||
		!url.pathname.startsWith(scope.pathname)
	)
		return;
	if (
		url.pathname === new URL("site-config.json", scope).pathname &&
		!url.search
	) {
		event.respondWith(
			caches
				.match(event.request)
				.then((cached) => cached || fetch(event.request)),
		);
		return;
	}
	if (
		/\.(json|plist|mobileconfig|ipa|ipsw)$/i.test(url.pathname) ||
		(url.search && event.request.mode !== "navigate")
	)
		return;
	if (event.request.mode === "navigate") {
		event.respondWith(
			fetch(event.request).catch(() =>
				caches
					.match(url.pathname)
					.then(
						(response) =>
							response || caches.match(new URL("./", scope).href),
					),
			),
		);
		return;
	}
	event.respondWith(
		caches
			.match(event.request)
			.then((cached) => cached || fetch(event.request)),
	);
});

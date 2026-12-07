"use strict";
(() => {
	const form = document.getElementById("itunes-form");
	if (!form) return;
	let controller,
		generation = 0;
	form.addEventListener("submit", async (e) => {
		e.preventDefault();
		const id = document.getElementById("itunes-id").value.trim(),
			country = document.getElementById("itunes-country").value;
		if (!/^\d{5,15}$/.test(id) || !["us", "bd", "gb"].includes(country))
			return;
		const current = ++generation;
		controller?.abort();
		controller = new AbortController();
		const timer = setTimeout(() => controller.abort(), 15000);
		const status = document.getElementById("itunes-status"),
			result = document.getElementById("itunes-result");
		result.replaceChildren();
		status.textContent = "Looking up app…";
		try {
			const r = await fetch(
				"https://itunes.apple.com/lookup?id=" +
					id +
					"&country=" +
					country,
				{
					signal: controller.signal,
					credentials: "omit",
					referrerPolicy: "no-referrer",
				},
			);
			if (!r.ok) throw Error();
			const data = await r.json();
			if (current !== generation) return;
			const app = Array.isArray(data.results)
				? data.results.find((a) => String(a.trackId) === id)
				: null;
			if (!app) {
				status.textContent = "No app found in this region.";
				return;
			}
			const h = document.createElement("h2");
			h.textContent = String(app.trackName || "App").slice(0, 200);
			h.setAttribute("data-no-i18n", "");
			const p = document.createElement("p");
			p.textContent = [
				app.artistName,
				app.version,
				app.minimumOsVersion && "iOS " + app.minimumOsVersion + "+",
			]
				.filter(Boolean)
				.join(" · ");
			p.setAttribute("data-no-i18n", "");
			result.append(h, p);
			const url = window.SofuPortal.httpsURL(app.trackViewUrl);
			if (url && url.hostname === "apps.apple.com") {
				const a = document.createElement("a");
				a.href = url.href;
				a.textContent = "View in App Store ↗";
				a.className = "text-link";
				result.append(a);
			}
			status.textContent = "Public App Store metadata.";
		} catch {
			if (current === generation)
				status.textContent =
					"Lookup unavailable. Check your connection and try again.";
		} finally {
			clearTimeout(timer);
			window.SofuLanguage?.translate(form.parentElement);
		}
	});
})();

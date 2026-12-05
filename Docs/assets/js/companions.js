/* SofuTest companion release selection. Only the combined upstream artifact qualifies. */
(function (root) {
	"use strict";
	function selectRelease(releases, channel) {
		if (
			!["stable", "nightly"].includes(channel) ||
			!Array.isArray(releases)
		)
			return null;
		const candidates = releases
			.filter(
				(r) =>
					r &&
					r.draft === false &&
					typeof r.tag_name === "string" &&
					(channel === "nightly"
						? r.prerelease === true || /nightly/i.test(r.tag_name)
						: r.prerelease === false &&
							!/nightly/i.test(r.tag_name)),
			)
			.sort(
				(a, b) =>
					(Date.parse(b.published_at) || 0) -
					(Date.parse(a.published_at) || 0),
			);
		for (const release of candidates) {
			for (const asset of Array.isArray(release.assets)
				? release.assets
				: []) {
				if (asset.name !== "LiveContainer+SideStore.ipa") continue;
				try {
					const url = new URL(asset.browser_download_url);
					if (
						url.protocol !== "https:" ||
						url.hostname !== "github.com" ||
						url.port ||
						url.username ||
						url.password ||
						url.search ||
						url.hash ||
						!url.pathname.startsWith(
							"/LiveContainer/LiveContainer/releases/download/",
						) ||
						decodeURIComponent(url.pathname.split("/").pop()) !==
							"LiveContainer+SideStore.ipa"
					)
						continue;
					return {
						name: "LiveContainer + SideStore",
						version: release.tag_name.slice(0, 120),
						url: url.href,
						subtitle:
							channel === "nightly"
								? "Nightly · prerelease"
								: "Stable release",
						publisher: "LiveContainer",
						category: "Utilities",
					};
				} catch {}
			}
		}
		return null;
	}
	root.SofuCompanions = { selectRelease };
	if (typeof module !== "undefined") module.exports = { selectRelease };
	if (
		typeof document === "undefined" ||
		!document.getElementById("companions")
	)
		return;
	const P = root.SofuPortal;
	let generation = 0;
	function reset(card, message) {
		card.querySelector(".companion-status").textContent = message;
		card.querySelectorAll("a").forEach((a) => {
			a.removeAttribute("href");
			a.setAttribute("aria-disabled", "true");
		});
		card.querySelector(".companion-qr").disabled = true;
	}
	async function load() {
		const current = ++generation;
		const cards = ["stable", "nightly"].map((c) =>
			document.getElementById("companion-" + c),
		);
		cards.forEach((c) => {
			reset(c, "Checking upstream releases…");
			c.querySelector(".companion-retry").disabled = true;
		});
		try {
			const releases = await P.request(
				"https://api.github.com/repos/LiveContainer/LiveContainer/releases?per_page=30",
			);
			if (current !== generation) return;
			["stable", "nightly"].forEach((channel, i) => {
				const card = cards[i],
					app = selectRelease(releases, channel);
				if (!app) {
					reset(
						card,
						"Combined IPA unavailable for this channel. Check upstream releases.",
					);
					return;
				}
				card.querySelector(".companion-status").textContent =
					app.version;
				card.querySelector(".companion-status").setAttribute(
					"data-no-i18n",
					"",
				);
				const open = card.querySelector(".companion-open"),
					download = card.querySelector(".companion-download"),
					qr = card.querySelector(".companion-qr");
				open.href =
					"sofutest://install?url=" + encodeURIComponent(app.url);
				open.removeAttribute("aria-disabled");
				download.href = app.url;
				download.removeAttribute("aria-disabled");
				download.rel = "noopener noreferrer";
				qr.disabled = false;
				qr.onclick = () => {
					root.SofuCatalogDetails.open(app, "LiveContainer", qr);
					document.getElementById("app-detail-send").click();
				};
			});
		} catch {
			if (current === generation)
				cards.forEach((c) =>
					reset(
						c,
						"Release service unavailable. Retry or visit upstream.",
					),
				);
		} finally {
			if (current === generation) {
				cards.forEach(
					(c) =>
						(c.querySelector(".companion-retry").disabled = false),
				);
				root.SofuLanguage?.translate(
					document.getElementById("companions"),
				);
			}
		}
	}
	document.querySelectorAll(".companion-retry").forEach((b) =>
		b.addEventListener("click", () => {
			document
				.querySelectorAll(".companion-status")
				.forEach((s) => s.removeAttribute("data-no-i18n"));
			load();
		}),
	);
	load();
})(typeof window !== "undefined" ? window : globalThis);

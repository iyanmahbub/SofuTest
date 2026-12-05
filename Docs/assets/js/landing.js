/* SofuTest landing: genuine release metadata, local sharing, illustrative preview. */
"use strict";
(() => {
	const $ = (id) => document.getElementById(id),
		P = window.SofuPortal;
	if (!$("channel-download")) return;
	const tr = (root) => window.SofuLanguage?.translate(root),
		text = (s) => window.SofuLanguage?.text(s) || s;
	const configs = {
		stable: {
			bundle: "ryuk2.anoxclan.com",
			files: ["SofuTest.ipa", "RyukSign.ipa"],
		},
		nightly: {
			bundle: "ryuk2.anoxclan.com.nightly",
			files: ["SofuTest-Nightly.ipa"],
		},
		dev: { bundle: "ryuk2.anoxclan.com.dev", files: ["SofuTest-Dev.ipa"] },
	};
	let channel = "stable",
		feed = null,
		failed = false;
	try {
		channel =
			new URL(location.href).searchParams.get("channel") ||
			localStorage.getItem("sofutest-release-channel") ||
			channel;
	} catch {}
	if (!configs[channel]) channel = "stable";
	function safePackage(raw, names) {
		const url = P.httpsURL(raw);
		if (!url || !P.releaseAsset(url.href) || url.search || url.hash)
			return null;
		try {
			return names.includes(
				decodeURIComponent(url.pathname.split("/").pop()),
			)
				? url.href
				: null;
		} catch {
			return null;
		}
	}
	function selectedRelease() {
		const config = configs[channel],
			app = (Array.isArray(feed?.apps) ? feed.apps : []).find(
				(a) => a && a.bundleIdentifier === config.bundle,
			);
		if (app) {
			const versions = Array.isArray(app.versions) ? app.versions : [];
			// Preserve publisher order, but only accept this channel's exact artifact names and repository.
			for (const version of [app, ...versions]) {
				if (!version || typeof version !== "object") continue;
				const url = safePackage(version.downloadURL, config.files);
				if (!url) continue;
				return {
					url,
					version: String(
						version.version ||
							app.version ||
							"Version not supplied",
					).slice(0, 80),
					size: version.size,
					sha: version.sha256,
					notes:
						version.versionDescription ||
						app.versionDescription ||
						version.localizedDescription ||
						"Visit Releases for published notes.",
				};
			}
		}
		if (channel === "stable" && window.SofuLatestRelease) {
			const release = window.SofuLatestRelease;
			const asset = (
				Array.isArray(release.assets) ? release.assets : []
			).find(
				(a) =>
					config.files.includes(a.name) &&
					safePackage(a.browser_download_url, config.files),
			);
			if (asset)
				return {
					url: asset.browser_download_url,
					version: String(
						release.tag_name || "Version not supplied",
					).slice(0, 80),
					size: asset.size,
					sha:
						typeof asset.digest === "string"
							? asset.digest.replace(/^sha256:/, "")
							: "",
					notes:
						release.body || "Visit Releases for published notes.",
				};
		}
		return null;
	}
	function drawQR(url) {
		const root = $("landing-qr");
		root.replaceChildren();
		try {
			const qr = window.qrcode(0, "M");
			qr.addData(url);
			qr.make();
			const n = qr.getModuleCount(),
				ns = "http://www.w3.org/2000/svg";
			const svg = document.createElementNS(ns, "svg");
			svg.setAttribute("viewBox", `0 0 ${n + 8} ${n + 8}`);
			svg.setAttribute("shape-rendering", "crispEdges");
			svg.setAttribute("aria-hidden", "true");
			const bg = document.createElementNS(ns, "rect");
			bg.setAttribute("width", String(n + 8));
			bg.setAttribute("height", String(n + 8));
			bg.setAttribute("fill", "#fff");
			const path = document.createElementNS(ns, "path");
			let d = "";
			for (let y = 0; y < n; y++)
				for (let x = 0; x < n; x++)
					if (qr.isDark(y, x)) d += `M${x + 4} ${y + 4}h1v1h-1z`;
			path.setAttribute("d", d);
			path.setAttribute("fill", "#000");
			svg.append(bg, path);
			root.append(svg);
		} catch {
			root.textContent = text("QR unavailable. Copy the link instead.");
		}
	}
	function shareURL() {
		const u = new URL("https://iyanmahbub.github.io/SofuTest/");
		u.searchParams.set("channel", channel);
		return u.href;
	}
	function render() {
		const release = selectedRelease();
		document
			.querySelectorAll("[data-channel]")
			.forEach((b) =>
				b.setAttribute(
					"aria-pressed",
					String(b.dataset.channel === channel),
				),
			);
		$("channel-version").textContent = release
			? release.version
			: text("No published package");
		$("channel-version").setAttribute("data-no-i18n", "");
		const size = Number(release?.size),
			hasSize = Number.isSafeInteger(size) && size > 0;
		$("channel-size").textContent = hasSize
			? (size / 1048576).toFixed(1) + " MB"
			: text("Size unavailable");
		$("channel-size").title = hasSize ? size + " bytes" : "";
		$("channel-download").href =
			release?.url ||
			"https://github.com/iyanmahbub/SofuTest/releases" +
				(channel === "stable" ? "/latest" : "");
		$("channel-download").textContent = text(
			release ? "Download IPA ↗" : "Browse Releases ↗",
		);
		$("channel-status").textContent = text(
			release
				? "Published package. Signing is a separate step."
				: failed
					? "Live feed unavailable. Browse Releases or try again later."
					: channel === "stable"
						? "No SofuTest package published in this feed yet."
						: "No package published for this channel yet.",
		);
		const sha =
			typeof release?.sha === "string" &&
			/^[a-f0-9]{64}$/i.test(release.sha)
				? release.sha.toLowerCase()
				: null;
		$("channel-sha").textContent =
			sha || text("Checksum not published for this asset.");
		$("channel-sha-copy").disabled = !sha;
		$("channel-notes").textContent = String(
			release?.notes || text("Visit Releases for published notes."),
		).slice(0, 20000);
		$("portal-share-link").textContent = shareURL();
		drawQR(shareURL());
		tr($("channel-status"));
		tr($("channel-download"));
	}
	document.querySelectorAll("[data-channel]").forEach((button) =>
		button.addEventListener("click", () => {
			channel = button.dataset.channel;
			try {
				localStorage.setItem("sofutest-release-channel", channel);
			} catch {}
			render();
		}),
	);
	document.addEventListener("sofu-latest-release", render);
	document.addEventListener("sofutest:language", render);
	// The shared language layer translates fallback UI in place, while publisher metadata stays literal.
	render();
	P.request("./app-repo.json")
		.then((data) => {
			feed = data;
			render();
		})
		.catch(() => {
			failed = true;
			render();
		});
	$("portal-share").addEventListener("click", async () => {
		try {
			if (navigator.share) {
				await navigator.share({
					title: "SofuTest by Iyan Mahbub",
					url: shareURL(),
				});
				$("share-status").textContent = text("Link shared.");
			} else
				$("share-status").textContent = text(
					(await P.copy(shareURL()))
						? "Link copied."
						: "Copy the link above to share.",
				);
		} catch (e) {
			$("share-status").textContent = text(
				e.name === "AbortError"
					? "Sharing cancelled."
					: "Sharing unavailable. Copy the link instead.",
			);
		}
	});
	const content = $("phone-content"),
		buttons = [...document.querySelectorAll("[data-walkthrough]")],
		play = $("walkthrough-play");
	const reduce = matchMedia("(prefers-reduced-motion: reduce)");
	let step = 0,
		running = !reduce.matches,
		inside = true,
		hover = false,
		timer;
	const scenes = [
		'<span class="tour-kicker">YOUR FILES</span><h3>Import an IPA.</h3><p class="tour-lead">Start with an app you trust.</p><div class="tour-file"><span>IPA</span><b>MyApp.ipa</b><small>Example package · ready to import</small></div><div class="tour-row"><span>Files</span><b>Import</b></div><div class="tour-action">Choose from Files</div><p class="tour-note">Illustrative preview. No file is opened.</p>',
		'<span class="tour-kicker">YOUR IDENTITY</span><h3>Select a certificate.</h3><p class="tour-lead">Bring your own signing identity.</p><div class="tour-certificate"><span>◎</span><b>Personal identity</b><small>.p12 + provisioning profile</small></div><div class="tour-row"><span>Profile</span><b>Selected</b></div><div class="tour-action">Use this identity</div><p class="tour-note">Example only. This is not a live certificate check.</p>',
		'<span class="tour-kicker">YOUR HOME SCREEN</span><h3>Sign. Then install.</h3><p class="tour-lead">Complete the steps in the native app.</p><div class="tour-install"><span>✓</span><b>Ready for your next step</b><small>Preview complete</small></div><div class="tour-row"><span>MyApp.ipa</span><b>Review</b></div><div class="tour-action">Sign &amp; Install</div><p class="tour-note">No signing or installation happens in this preview.</p>',
	];
	function paint() {
		content.innerHTML =
			'<div class="tour-scene">' + scenes[step] + "</div>";
		buttons.forEach((b, i) =>
			b.setAttribute("aria-pressed", String(i === step)),
		);
		document.querySelectorAll("[data-screen]").forEach((b) => {
			b.classList.remove("selected");
			b.setAttribute("aria-pressed", "false");
		});
		tr(content);
	}
	function schedule() {
		clearInterval(timer);
		if (
			running &&
			!reduce.matches &&
			inside &&
			!hover &&
			!document.hidden &&
			!$("hero-device").contains(document.activeElement)
		)
			timer = setInterval(() => {
				step = (step + 1) % 3;
				paint();
			}, 5500);
		play.disabled = reduce.matches;
		play.textContent = text(
			reduce.matches
				? "Use step buttons"
				: running
					? "Pause walkthrough"
					: "Play walkthrough",
		);
		play.setAttribute("aria-pressed", String(running && !reduce.matches));
	}
	buttons.forEach((b, i) =>
		b.addEventListener("click", () => {
			step = i;
			running = false;
			paint();
			schedule();
		}),
	);
	play.addEventListener("click", () => {
		running = !running;
		if (running) paint();
		schedule();
	});
	document.addEventListener("sofu-preview-mode", () => {
		running = false;
		buttons.forEach((b) => b.setAttribute("aria-pressed", "false"));
		schedule();
	});
	const device = $("hero-device");
	device.addEventListener("pointerenter", () => {
		hover = true;
		schedule();
	});
	device.addEventListener("pointerleave", () => {
		hover = false;
		schedule();
	});
	device.addEventListener("focusin", schedule);
	device.addEventListener("focusout", () => setTimeout(schedule, 0));
	device.addEventListener("click", () => {
		running = false;
		schedule();
	});
	document.addEventListener("visibilitychange", schedule);
	reduce.addEventListener("change", () => {
		if (reduce.matches) running = false;
		schedule();
	});
	if ("IntersectionObserver" in window)
		new IntersectionObserver(
			(entries) => {
				inside = entries[0].isIntersecting;
				schedule();
			},
			{ threshold: 0.15 },
		).observe(device);
	paint();
	schedule();
})();

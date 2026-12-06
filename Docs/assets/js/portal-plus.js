"use strict";
(() => {
	const $ = (id) => document.getElementById(id),
		P = window.SofuPortal;
	const notify = (t) => window.SofuNotify?.(t),
		tr = (root) => window.SofuLanguage?.translate(root);
	const feed =
		"https://raw.githubusercontent.com/iyanmahbub/OmniSource/main/apps.json";
	function save(name, text, type) {
		const u = URL.createObjectURL(new Blob([text], { type })),
			a = document.createElement("a");
		a.href = u;
		a.download = name;
		a.click();
		setTimeout(() => URL.revokeObjectURL(u), 2000);
	}
	if ("serviceWorker" in navigator && location.protocol === "https:")
		navigator.serviceWorker
			.register("./sw.js")
			.then(() => navigator.serviceWorker.ready)
			.then(() => {
				const status = $("offline-status");
				if (status) {
					status.textContent =
						"Offline Ready · portal and local tools";
					tr(status);
				}
			})
			.catch(() => {
				const status = $("offline-status");
				if (status) {
					status.textContent = "Offline setup unavailable";
					tr(status);
				}
			});
	else if ($("offline-status"))
		$("offline-status").textContent =
			"Offline setup requires HTTPS and service worker support";
	const quick = $("quick-dialog");
	let opener;
	function results() {
		const q = $("quick-input").value.trim().toLowerCase(),
			root = $("quick-results");
		root.replaceChildren();
		const tools = [
			["Downloads", "./#channel-download"],
			["Verify IPA", "./#hash-verifier"],
			["Questions, answered", "./#faq"],
			["Install", "./#install"],
			["Catalog", "./#store"],
			["Web Signer", "./signer.html"],
			["Identity & manifest", "./engineering.html#signer"],
			["Repository builder", "./engineering.html#repository"],
			["Device inspector", "./engineering.html#device"],
			["iOS Firmware", "./ipsw.html"],
			["Profile Inspector", "./profile-viewer.html"],
			["DNS Profile Builder", "./dns-builder.html"],
			["Source Maker", "./repo-builder.html"],
			["Shortcuts", "./#shortcuts"],
			["iTunes App Lookup", "./itunes-lookup.html"],
			["My Apps", "./#my-apps"],
		];
		for (const [label, url] of tools.filter(
			([label]) =>
				!q ||
				(label + " " + (label === "Verify IPA" ? "SHA-256 hash checksum integrity" : "") + " " + (window.SofuLanguage?.text(label) || label))
					.toLowerCase()
					.includes(q),
		)) {
			const a = document.createElement("a");
			a.href = url;
			a.textContent = label;
			a.addEventListener("click", () => {
				quick.close();
				const hash = new URL(a.href).hash;
				const target = hash && document.getElementById(hash.slice(1));
				if (!target) return;
				for (let node = target; node; node = node.parentElement)
					if (node.tagName === "DETAILS") node.open = true;
				requestAnimationFrame(() => {
					target.scrollIntoView({ block: "center" });
					if (
						!target.matches(
							"a,button,input,select,textarea,[tabindex]",
						)
					) {
						target.setAttribute("tabindex", "-1");
						target.addEventListener(
							"blur",
							() => target.removeAttribute("tabindex"),
							{ once: true },
						);
					}
					target.focus({ preventScroll: true });
				});
			});
			root.append(a);
		}
		if (document.getElementById("hero-device")) {
			const tours = {
				native: [
					"Import & Inspect",
					"Select Identity",
					"Customize App",
					"Sign & Install",
					"Trust & Launch",
				],
				terminal: [
					"Open a-Shell",
					"Paste & Run",
					"Download & Verify",
					"Saved & Ready",
				],
			};
			for (const [mode, labels] of Object.entries(tours))
				labels.forEach((label, step) => {
					const name =
						(window.SofuLanguage?.text(
							mode === "native"
								? "Native App"
								: "On-Device (No PC)",
						) || mode) +
						" · " +
						(step + 1) +
						" · " +
						(window.SofuLanguage?.text(label) || label);
					if (q && !(name + " " + label).toLowerCase().includes(q))
						return;
					const button = document.createElement("button");
					button.textContent = name;
					button.addEventListener("click", () => {
						opener = null;
						quick.close();
						document.dispatchEvent(
							new CustomEvent("sofutest:tour-jump", {
								detail: { mode, step },
							}),
						);
					});
					root.append(button);
				});
		}
		for (const app of (window.SofuCatalogItems || [])
			.filter((a) => q && a.name.toLowerCase().includes(q))
			.slice(0, 8)) {
			const a = document.createElement("a");
			a.href = "./?q=" + encodeURIComponent(app.name) + "#store";
			a.textContent = app.name;
			a.setAttribute("data-no-i18n", "");
			root.append(a);
		}
		if (q) {
			const a = document.createElement("a");
			a.href =
				"./?q=" +
				encodeURIComponent($("quick-input").value.trim()) +
				"#store";
			a.textContent = "Search the catalog ↗";
			root.append(a);
		}
		tr(root);
	}
	function openQuick(trigger) {
		if (!quick) return;
		opener = trigger;
		quick.showModal();
		results();
		$("quick-input").focus();
	}
	document
		.querySelectorAll(".quick-open")
		.forEach((b) => b.addEventListener("click", () => openQuick(b)));
	$("quick-close")?.addEventListener("click", () => quick.close());
	quick?.addEventListener("close", () => opener?.focus());
	$("quick-input")?.addEventListener("input", results);
	quick?.addEventListener("keydown", (event) => {
		if (!["ArrowDown", "ArrowUp"].includes(event.key)) return;
		const items = [...$("quick-results").querySelectorAll("a,button")];
		if (!items.length) return;
		event.preventDefault();
		const current = items.indexOf(document.activeElement);
		const next =
			event.key === "ArrowDown"
				? (current + 1) % items.length
				: current <= 0
					? items.length - 1
					: current - 1;
		items[next].focus();
	});
	document.addEventListener("keydown", (e) => {
		const typing = e.target.closest(
			"input,textarea,select,[contenteditable=true]",
		);
		if (
			((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") ||
			(e.key === "/" && !typing)
		) {
			if (document.querySelector("dialog[open]") && !quick?.open) return;
			e.preventDefault();
			if (!quick.open) openQuick(document.activeElement);
		}
	});
	if ($("device-advice")) {
		const ua = navigator.userAgent,
			isIOS =
				/iPhone|iPad|iPod/.test(ua) ||
				(navigator.platform === "MacIntel" &&
					navigator.maxTouchPoints > 1),
			safari =
				/Safari/.test(ua) &&
				!/(CriOS|FxiOS|EdgiOS|Chrome|Android)/.test(ua);
		$("device-advice").textContent = isIOS
			? safari
				? "On iPhone or iPad: choose Direct Install or a terminal route."
				: "On iPhone or iPad: open this page in Safari for install links."
			: "On a computer: download an IPA, or scan an app’s QR code on your iPhone.";
		tr($("device-advice"));
	}
	const health = $("ocsp-checked");
	if (health) {
		P.request("./cert-status.json")
			.then((data) => {
				const state = P.health(data);
				health.textContent = "OCSP · " + state.label;
				health.title = state.detail;
				tr(health);
			})
			.catch(() => {
				health.textContent = "OCSP · Unavailable";
				tr(health);
			});
	}
	const countdown = $("sign-countdown");
	if (countdown) {
		const tick = () => {
			const now = Date.now(),
				next = (Math.floor(now / 21600000) + 1) * 21600000,
				seconds = Math.floor((next - now) / 1000),
				h = String(Math.floor(seconds / 3600)).padStart(2, "0"),
				m = String(Math.floor(seconds / 60) % 60).padStart(2, "0"),
				s = String(seconds % 60).padStart(2, "0");
			countdown.textContent =
				"Scheduled check in " +
				h +
				":" +
				m +
				":" +
				s +
				" · timing is not guaranteed";
			tr(countdown);
		};
		tick();
		setInterval(tick, 1000);
	}
	function network() {
		if ($("network-state")) {
			$("network-state").textContent = navigator.onLine
				? "Browser online"
				: "Offline · saved tools available";
			tr($("network-state"));
		}
	}
	network();
	window.addEventListener("online", network);
	window.addEventListener("offline", network);
	if ($("source-clients")) {
		for (const [name, scheme] of [
			["SofuTest", "sofutest://source?url="],
			["AltStore", "altstore://source?url="],
			["SideStore", "sidestore://source?url="],
			["Feather", "feather://source?url="],
			["ESign", "esign://addsource?url="],
		]) {
			const a = document.createElement("a");
			a.className = "button secondary";
			a.textContent = name;
			a.href = scheme + encodeURIComponent(feed);
			$("source-clients").append(a);
		}
		const b = document.createElement("button");
		b.className = "button secondary";
		b.textContent = "Copy Source Link";
		b.addEventListener("click", async () =>
			notify(
				(await P.copy(feed))
					? "Source URL copied."
					: "Copy is unavailable in this browser.",
			),
		);
		$("source-clients").append(b);
		$("copy-source").addEventListener("click", async () =>
			notify(
				(await P.copy(feed))
					? "Source URL copied."
					: "Copy is unavailable in this browser.",
			),
		);
	}
	if ($("renewal-form")) {
		$("renewal-date").value = new Date().toISOString().slice(0, 10);
		$("renewal-form").addEventListener("submit", (e) => {
			e.preventDefault();
			const value = $("renewal-date").value;
			if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) return;
			const start = new Date(value + "T00:00:00Z");
			if (!Number.isFinite(start.getTime())) return;
			start.setUTCDate(start.getUTCDate() + 7);
			const end = new Date(start);
			end.setUTCDate(end.getUTCDate() + 1);
			const day = (d) => d.toISOString().slice(0, 10).replaceAll("-", "");
			save(
				"SofuTest-renewal.ics",
				[
					"BEGIN:VCALENDAR",
					"VERSION:2.0",
					"PRODID:-//SofuTest//Renewal Reminder//EN",
					"BEGIN:VEVENT",
					"UID:" + crypto.randomUUID() + "@sofutest",
					"DTSTAMP:" +
						new Date()
							.toISOString()
							.replace(/[-:]/g, "")
							.replace(/\.\d{3}/, ""),
					"DTSTART;VALUE=DATE:" + day(start),
					"DTEND;VALUE=DATE:" + day(end),
					"SUMMARY:Review SofuTest signing expiry",
					"DESCRIPTION:Check the actual profile expiry and renew in your signing tool.",
					"BEGIN:VALARM",
					"TRIGGER:-PT12H",
					"ACTION:DISPLAY",
					"DESCRIPTION:Review signing expiry",
					"END:VALARM",
					"END:VEVENT",
					"END:VCALENDAR",
					"",
				].join("\r\n"),
				"text/calendar",
			);
		});
	}
	if ($("release-changelog"))
		P.request(
			"https://api.github.com/repos/iyanmahbub/SofuTest/releases/latest",
		)
			.then((data) => {
				$("release-changelog").textContent =
					typeof data.body === "string" && data.body.trim()
						? data.body.slice(0, 16000)
						: "No release notes published.";
			})
			.catch(() => {
				$("release-changelog").textContent =
					"Release API unavailable. Open the release notes link.";
				tr($("release-changelog"));
			});
	if ($("firmware-widget")) {
		try {
			const id = localStorage.getItem("sofutest-firmware-device");
			if (id && /^(iPhone|iPad)\d+,\d+$/.test(id))
				P.request(
					"https://api.ipsw.me/v4/device/" +
						encodeURIComponent(id) +
						"?type=ipsw",
				)
					.then((data) => {
						const n = (data.firmwares || []).filter(
							(b) => b.signed === true,
						).length;
						$("firmware-widget").textContent =
							`${id} · ${n} reported signed releases · checked ${new Date().toLocaleTimeString()}`;
					})
					.catch(() => {
						$("firmware-widget").textContent =
							"Firmware API unavailable. Open explorer to retry.";
						tr($("firmware-widget"));
					});
		} catch {}
	}
	const answers = {
		install:
			"Open in Safari. If Direct Install is not ready, use the Computer tab to download the IPA.",
		trust: "Review trust in Settings → General → VPN & Device Management. Expired or revoked signing needs a valid identity; DNS cannot repair it.",
		sign: "Check certificate expiry, the provisioning profile, bundle identifier and signing tool’s error. Do not share private keys in support requests.",
		source: "Refresh the catalog, check the publisher’s URL and try Download IPA. A network failure does not establish app availability.",
		jit: "This build has no native debugger adapter. A VPN or shortcut alone cannot enable JIT.",
	};
	$("trouble-choice")?.addEventListener("change", () => {
		$("trouble-answer").textContent =
			answers[$("trouble-choice").value] || "";
		tr($("trouble-answer"));
	});
	$("preview-search")?.addEventListener("click", () =>
		openQuick($("preview-search")),
	);
	document.querySelectorAll("[data-preview-accent]").forEach((b) =>
		b.addEventListener("click", () => {
			$("hero-device").style.setProperty(
				"--preview-accent",
				b.dataset.previewAccent,
			);
		}),
	);
})();

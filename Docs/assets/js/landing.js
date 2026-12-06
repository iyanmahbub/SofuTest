/* Release channels, sharing and the landing-page walkthrough. */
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
			// Keep feed order; reject packages from another channel or repository.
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
	window.SofuReleaseSelection = () => ({
		channel,
		release: selectedRelease(),
	});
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
		document.dispatchEvent(new CustomEvent("sofutest:release-selection"));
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
	// Translate UI labels, not publisher metadata.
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
	function setupWalkthrough() {
		const content = $("phone-content"),
			device = $("hero-device"),
			play = $("walkthrough-play");
		const stepsRoot = document.querySelector(".walkthrough-steps");
		const modeButtons = [...document.querySelectorAll("[data-tour-mode]")];
		const reduce = matchMedia("(prefers-reduced-motion: reduce)");
		const command =
			"curl -fsSL https://iyanmahbub.github.io/SofuTest/install.sh | sh";
		const modes = {
			native: [
				{
					label: "Import & Inspect",
					title: "Import an IPA.",
					kicker: "YOUR FILES",
					lead: "Select an IPA or browse the catalog.",
					symbol: "IPA",
					name: "MyApp.ipa",
					detail: "Package metadata · ready to inspect",
					row: ["Source", "Files or catalog"],
					action: "Import & Inspect",
					note: "Illustrative preview. No file is opened.",
				},
				{
					label: "Select Identity",
					title: "Select a certificate.",
					kicker: "YOUR IDENTITY",
					lead: "Attach your certificate and provisioning profile.",
					symbol: "ID",
					name: "Personal identity",
					detail: ".p12 + provisioning profile",
					row: ["Profile", "Selected"],
					action: "Use this identity",
					note: "Example only. This is not a live certificate check.",
				},
				{
					label: "Customize App",
					title: "Make it yours.",
					kicker: "APP DETAILS",
					lead: "Edit the name, icon or bundle identifier.",
					symbol: "Aa",
					name: "My Custom App",
					detail: "com.example.myapp",
					row: ["App icon", "Custom artwork"],
					action: "Review changes",
					note: "Preview settings do not change an installed app.",
				},
				{
					label: "Sign & Install",
					title: "Sign. Then install.",
					kicker: "ON YOUR DEVICE",
					lead: "Sign locally in SofuTest, then install on device.",
					symbol: "✓",
					name: "MyApp.ipa",
					detail: "Your signing identity",
					row: ["Next step", "Review & sign"],
					action: "Sign & Install",
					note: "No signing or installation happens in this preview.",
				},
				{
					label: "Trust & Launch",
					title: "Your next launch.",
					kicker: "YOUR HOME SCREEN",
					lead: "Follow the iOS trust prompts, then open your app.",
					symbol: "↗",
					name: "My Custom App",
					detail: "Settings → General → VPN & Device Management",
					row: ["Trust profile", "When required"],
					action: "Open app",
					note: "Trust steps depend on your installation method.",
				},
			],
			terminal: [
				{
					label: "Open a-Shell",
					title: "Start on iPhone.",
					kicker: "ZERO-PC SETUP",
					lead: "Open a-Shell or a-Shell mini on your iPhone.",
					symbol: ">_",
					name: "a-Shell / a-Shell mini",
					detail: "Recommended terminal",
					row: ["Device", "Your iPhone"],
					action: "Open terminal",
					note: "Use the recommended command beside this preview.",
				},
				{
					label: "Paste & Run",
					title: "One line. Ready.",
					kicker: "THE COMMAND",
					lead: "Paste the portable command, then press Return.",
					symbol: "sh",
					name: "Download Stable",
					detail: "No computer required",
					command,
					row: ["Channel", "Stable"],
					action: "Paste & Run",
					note: "The terminal command always downloads Stable.",
				},
				{
					label: "Download & Verify",
					title: "Check the package.",
					kicker: "DOWNLOAD CHECK",
					lead: "Download the IPA and check its ZIP header.",
					symbol: "ZIP",
					name: "SofuTest.ipa",
					detail: "ZIP header: PK 03 04",
					row: ["Existing files", "Never overwritten"],
					action: "Download & Verify",
					note: "A ZIP header check is not signature verification.",
				},
				{
					label: "Saved & Ready",
					title: "Ready in Files.",
					kicker: "YOUR DOCUMENTS",
					lead: "Find the IPA in Documents and open your signer.",
					symbol: "↓",
					name: "SofuTest.ipa",
					detail: "~/Documents/SofuTest.ipa",
					row: ["Next step", "Open Signer"],
					action: "Saved & Ready",
					note: "Downloading does not sign, install or trust the app.",
				},
			],
		};
		let mode = "native",
			step = 0,
			running = !reduce.matches,
			inside = true,
			hover = false,
			timer,
			previewActive = true;
		function element(tag, className, value) {
			const node = document.createElement(tag);
			node.className = className;
			if (value !== undefined) node.textContent = value;
			return node;
		}
		function paint(announce = false) {
			const scenes = modes[mode],
				scene = scenes[step];
			previewActive = true;
			const panel = element("div", "tour-scene");
			panel.dataset.mode = mode;
			panel.append(
				element("span", "tour-kicker", scene.kicker),
				element("h3", "", scene.title),
				element("p", "tour-lead", scene.lead),
			);
			const card = element("div", "tour-visual");
			card.append(
				element("span", "tour-symbol", scene.symbol),
				element("b", "", scene.name),
				element("small", "", scene.detail),
			);
			if (scene.command) {
				card.classList.add("has-command");
				const code = element("code", "tour-command", scene.command);
				code.setAttribute("data-no-i18n", "");
				card.append(code);
			}
			const row = element("div", "tour-row");
			row.append(
				element("span", "", scene.row[0]),
				element("b", "", scene.row[1]),
			);
			const progress = element("div", "tour-progress");
			progress.setAttribute("aria-hidden", "true");
			scenes.forEach((_, i) => {
				const dot = element("span", i === step ? "current" : "");
				progress.append(dot);
			});
			panel.append(
				card,
				row,
				element("div", "tour-action", scene.action),
				element("p", "tour-note", scene.note),
				progress,
			);
			content.replaceChildren(panel);
			content.scrollTop = 0;
			device.dataset.activeTour = mode;
			const existing = [
				...stepsRoot.querySelectorAll("[data-walkthrough]"),
			];
			scenes.forEach((s, i) => {
				let button = existing[i];
				if (!button) {
					button = element("button", "");
					button.dataset.walkthrough = String(i);
					stepsRoot.append(button);
				}
				button.hidden = false;
				button.textContent = i + 1 + ". " + text(s.label);
				button.setAttribute("aria-pressed", String(i === step));
			});
			existing.slice(scenes.length).forEach((b) => {
				b.hidden = true;
				b.setAttribute("aria-pressed", "false");
			});
			modeButtons.forEach((b) =>
				b.setAttribute(
					"aria-pressed",
					String(b.dataset.tourMode === mode),
				),
			);
			document.querySelectorAll("[data-screen]").forEach((b) => {
				b.classList.remove("selected");
				b.setAttribute("aria-pressed", "false");
			});
			tr(content);
			if (announce)
				$("walkthrough-status").textContent =
					text(
						mode === "native" ? "Native App" : "On-Device (No PC)",
					) +
					": " +
					(step + 1) +
					" / " +
					scenes.length +
					" — " +
					text(scene.label);
		}
		function schedule() {
			clearInterval(timer);
			if (
				running &&
				!reduce.matches &&
				inside &&
				!hover &&
				!document.hidden &&
				!device.contains(document.activeElement)
			)
				timer = setInterval(() => {
					step = (step + 1) % modes[mode].length;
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
			play.setAttribute(
				"aria-pressed",
				String(running && !reduce.matches),
			);
		}
		stepsRoot.addEventListener("click", (event) => {
			const button = event.target.closest("[data-walkthrough]");
			if (!button) return;
			step = Number(button.dataset.walkthrough);
			running = false;
			paint(true);
			schedule();
		});
		modeButtons.forEach((button) =>
			button.addEventListener("click", () => {
				mode = button.dataset.tourMode;
				step = 0;
				running = false;
				paint(true);
				schedule();
			}),
		);
		document.addEventListener("sofutest:tour-jump", (event) => {
			const target = event.detail;
			if (!target || !modes[target.mode]?.[target.step]) return;
			mode = target.mode;
			step = target.step;
			running = false;
			paint(true);
			schedule();
			if (target.focus !== false)
				device.scrollIntoView({ block: "center", behavior: "instant" });
			if (target.focus !== false)
				modeButtons
					.find((b) => b.dataset.tourMode === mode)
					?.focus({ preventScroll: true });
		});
		play.addEventListener("click", () => {
			running = !running;
			if (running) paint();
			schedule();
		});
		document.addEventListener("sofu-preview-mode", () => {
			previewActive = false;
			running = false;
			stepsRoot
				.querySelectorAll("button")
				.forEach((b) => b.setAttribute("aria-pressed", "false"));
			modeButtons.forEach((b) => b.setAttribute("aria-pressed", "false"));
			schedule();
		});
		device.addEventListener("pointerenter", (event) => {
			if (event.pointerType !== "mouse") return;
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
		document.addEventListener("sofutest:language", () => {
			if (previewActive) paint();
			schedule();
		});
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
		window.addEventListener("pagehide", () => clearInterval(timer));
		paint();
		schedule();
	}

	function setupHardware() {
		const device = $("hero-device"),
			stage = device.closest(".hardware-stage");
		const reduce = matchMedia("(prefers-reduced-motion: reduce)"),
			fine = matchMedia("(hover: hover) and (pointer: fine)");
		let frame = 0,
			bounds = null,
			touch = false,
			x = 0,
			y = 0;
		function reset() {
			cancelAnimationFrame(frame);
			frame = 0;
			bounds = null;
			device.style.removeProperty("--tilt-x");
			device.style.removeProperty("--tilt-y");
			delete device.dataset.tilting;
		}
		function flush() {
			frame = 0;
			device.style.setProperty("--tilt-x", x.toFixed(2) + "deg");
			device.style.setProperty("--tilt-y", y.toFixed(2) + "deg");
		}
		stage.addEventListener("pointerenter", (event) => {
			if (
				event.pointerType !== "mouse" ||
				reduce.matches ||
				!fine.matches
			)
				return;
			touch = false;
			bounds = stage.getBoundingClientRect();
		});
		stage.addEventListener(
			"pointermove",
			(event) => {
				if (
					event.pointerType !== "mouse" ||
					touch ||
					reduce.matches ||
					!fine.matches ||
					document.hidden
				)
					return;
				bounds ||= stage.getBoundingClientRect();
				const clamp = (v) => Math.max(-4, Math.min(4, v));
				x = clamp(
					(0.5 - (event.clientY - bounds.top) / bounds.height) * 8,
				);
				y = clamp(
					((event.clientX - bounds.left) / bounds.width - 0.5) * 8,
				);
				device.dataset.tilting = "true";
				if (!frame) frame = requestAnimationFrame(flush);
			},
			{ passive: true },
		);
		stage.addEventListener("pointerleave", reset);
		stage.addEventListener("pointercancel", reset);
		stage.addEventListener(
			"pointerdown",
			(event) => {
				if (event.pointerType === "touch") {
					touch = true;
					reset();
				}
			},
			{ passive: true },
		);
		window.addEventListener("scroll", reset, { passive: true });
		window.addEventListener("resize", reset, { passive: true });
		document.addEventListener("visibilitychange", reset);
		reduce.addEventListener("change", reset);
		fine.addEventListener("change", reset);
		window.addEventListener("pagehide", reset);
	}
	setupWalkthrough();
	setupHardware();
})();

/* Local integrity checks; no file data is sent over the network. */
(() => {
	const $ = (id) => document.getElementById(id);
	const fileInput = $("hash-file"),
		expected = $("hash-expected"),
		status = $("hash-status"),
		result = $("hash-result"),
		drop = $("hash-drop");
	if (!fileInput) return;
	let digest = "",
		generation = 0;
	function compare() {
		if (!digest) return;
		const value = expected.value.trim().toLowerCase();
		status.textContent = !value
			? "Hash ready. Add an expected digest to compare."
			: !/^[a-f0-9]{64}$/.test(value)
				? "Enter a valid 64-character SHA-256 digest."
				: value === digest
					? "Match. The file matches the expected digest."
					: "Mismatch. Do not use this file until you confirm its source.";
		window.SofuLanguage?.translate(status);
	}
	async function inspect(file) {
		const current = ++generation;
		digest = "";
		result.textContent = "";
		if (!file) {
			status.textContent = "Choose a file to begin.";
		} else if (!/\.ipa$/i.test(file.name)) {
			status.textContent = "Choose an .ipa file.";
		} else if (!file.size || file.size > 512 * 1024 * 1024) {
			status.textContent =
				"Choose a non-empty IPA up to 512 MB. Use a desktop hash tool for larger files.";
		} else if (!window.crypto?.subtle) {
			status.textContent =
				"Local hashing requires HTTPS and Web Crypto support.";
		} else {
			status.textContent = "Calculating SHA-256 locally…";
			window.SofuLanguage?.translate(status);
			try {
				const bytes = await file.arrayBuffer();
				if (current !== generation) return;
				const hash = await crypto.subtle.digest("SHA-256", bytes);
				if (current !== generation) return;
				digest = Array.from(new Uint8Array(hash), (b) =>
					b.toString(16).padStart(2, "0"),
				).join("");
				result.textContent = digest;
				compare();
			} catch {
				if (current !== generation) return;
				status.textContent =
					"Could not read this file. Try again or use a desktop hash tool.";
			}
		}
		window.SofuLanguage?.translate(status);
	}
	fileInput.addEventListener("change", () => inspect(fileInput.files[0]));
	expected.addEventListener("input", compare);
	for (const type of ["dragenter", "dragover"])
		drop.addEventListener(type, (e) => {
			e.preventDefault();
			drop.classList.add("drag-active");
		});
	drop.addEventListener("dragleave", () =>
		drop.classList.remove("drag-active"),
	);
	drop.addEventListener("drop", (e) => {
		e.preventDefault();
		drop.classList.remove("drag-active");
		fileInput.value = "";
		inspect(e.dataTransfer.files[0]);
	});
})();

(() => {
	const $ = (id) => document.getElementById(id),
		dialog = $("install-wizard");
	if (!dialog) return;
	const text = (value) => window.SofuLanguage?.text(value) || value;
	const titles = [
		"Choose Track & Channel",
		"Prepare Environment",
		"Enable Developer Mode",
		"Device Pairing & Tunnel Setup",
		"Verify & Sign Package",
		"Direct Install to Home Screen",
		"Trust Profile & Launch",
	];
	const descriptions = {
		phone: [
			"Choose PC-Free and a release channel. Stable OTA is available only when release metadata is verified.",
			"Install a-Shell or a-Shell mini, then run the Stable download command. Use Safari for an eligible OTA handoff.",
			"When required by your signing method, enable Settings › Privacy & Security › Developer Mode, restart and confirm on the device.",
			"If your setup needs a tunnel, connect LocalDevVPN in loopback mode. Import an existing pairing record through Files in SofuTest when required.",
			"Compare the IPA with a trusted SHA-256 digest. Attach your .p12 and provisioning profile inside SofuTest, not on this page.",
			"Request the available handoff. Verified Stable OTA opens in Safari; other published packages go to SofuTest for review and signing.",
			"Review Settings › General › VPN & Device Management, trust the developer when prompted, then launch your app.",
		],
		companion: [
			"Choose macOS, Linux or Windows with a companion tool. Select Stable, Nightly or Dev independently of the Stable shell command.",
			"Install your compatible companion runtime on the computer. Connect the unlocked device by USB and accept Trust This Computer.",
			"Enable Developer Mode when your iOS version and signing method require it. Restart and confirm before continuing.",
			"Transfer the .mobiledevicepairing file securely to your iPhone. In Files, share it to SofuTest or import it in the app’s pairing settings. Enable Wi-Fi pairing only after the initial USB trust step.",
			"Verify your IPA locally, then attach a valid signing identity in SofuTest or your companion signer. Keep private keys and pairing records off public services.",
			"Request the handoff after signing. A paired device still needs a valid certificate and a compatible installation transport.",
			"Confirm the installed profile and launch the app. If signing has expired or been revoked, re-sign with a valid identity; DNS cannot repair it.",
		],
	};
	const boundaries = [
		"The terminal command always downloads Stable. Nightly and Dev remain separate release channels.",
		"Use a trusted runtime. Downloading an IPA does not install or sign it.",
		"Developer Mode is a device setting. This page cannot enable it for you.",
		"This page cannot generate pairing credentials or start a tunnel. A tunnel alone does not sign apps or enable JIT.",
		"A matching hash checks file integrity, not certificate trust. This browser never receives your signing keys or pairing record.",
		"A handoff request is not confirmation of installation. Approve the prompts on your device.",
		"Free development profiles generally expire after seven days. Set a reminder and re-sign before expiry.",
	];
	const stage = document.querySelector(".hardware-stage"),
		verifier = $("hash-verifier");
	const stageHome = document.createComment("hardware position"),
		verifierHome = document.createComment("verifier position");
	stage.before(stageHome);
	verifier.before(verifierHome);
	let track = "phone",
		step = 0,
		opener;
	function handoffURL() {
		const selection = window.SofuReleaseSelection?.();
		const ota = $("ota-install");
		if (
			selection?.channel === "stable" &&
			ota?.getAttribute("aria-disabled") !== "true"
		) {
			const href = ota.getAttribute("href");
			const expected = ota.dataset.otaUrl;
			if (
				href &&
				href === expected &&
				href.startsWith("itms-services://")
			)
				return href;
		}
		const url = selection?.release?.url;
		return window.SofuPortal.releaseAsset(url)
			? "sofutest://install?url=" + encodeURIComponent(url)
			: null;
	}
	function updateHandoff() {
		const selection = window.SofuReleaseSelection?.();
		$("wizard-channel").value = selection?.channel || "stable";
		const href = handoffURL(),
			link = $("wizard-handoff");
		link.removeAttribute("href");
		link.setAttribute("aria-disabled", String(!href));
		if (href) link.href = href;
		link.textContent = text(
			href?.startsWith("itms-services:")
				? "Install via Safari"
				: "Open SofuTest",
		);
		$("wizard-handoff-status").textContent = text(
			href
				? "Confirm the handoff on your device. Signing may still be required."
				: "No eligible package is available. Use the terminal route or check Releases.",
		);
	}
	function syncPreview() {
		const mapping =
			track === "phone"
				? [
						["terminal", 0],
						["terminal", 0],
						["native", 0],
						["terminal", 1],
						["native", 1],
						["native", 3],
						["native", 4],
					]
				: [
						["native", 0],
						["native", 0],
						["native", 0],
						["native", 1],
						["native", 1],
						["native", 3],
						["native", 4],
					];
		const [mode, index] = mapping[step];
		document.dispatchEvent(
			new CustomEvent("sofutest:tour-jump", {
				detail: { mode, step: index, focus: false },
			}),
		);
	}
	function paint(focus = false) {
		document
			.querySelectorAll("[data-wizard-track]")
			.forEach((button) =>
				button.setAttribute(
					"aria-pressed",
					String(button.dataset.wizardTrack === track),
				),
			);
		$("wizard-steps").replaceChildren();
		titles.forEach((title, index) => {
			const item = document.createElement("li"),
				button = document.createElement("button");
			button.textContent = index + 1 + ". " + text(title);
			button.setAttribute(
				"aria-current",
				index === step ? "step" : "false",
			);
			button.addEventListener("click", () => {
				step = index;
				paint(true);
			});
			item.append(button);
			$("wizard-steps").append(item);
		});
		$("wizard-counter").textContent = step + 1 + " / 7";
		$("wizard-progress").value = step + 1;
		$("wizard-identity-link").hidden = step !== 4;
		$("wizard-step-title").textContent = text(titles[step]);
		$("wizard-description").textContent = text(descriptions[track][step]);
		$("wizard-boundary").textContent = text(boundaries[step]);
		$("wizard-command-box").hidden = ![1, 3].includes(step);
		$("wizard-command").textContent =
			step === 3 && track === "companion"
				? 'curl -fsSL https://iyanmahbub.github.io/SofuTest/install.sh -o "$HOME/Documents/sofutest-install.sh" && sh "$HOME/Documents/sofutest-install.sh" --pairing'
				: "curl -fsSL https://iyanmahbub.github.io/SofuTest/install.sh | sh";
		$("wizard-verifier").hidden = step !== 4;
		$("wizard-handoff").hidden = step !== 5;
		$("wizard-back").disabled = step === 0;
		$("wizard-next").textContent = text(step === 6 ? "Done" : "Next");
		$("wizard-copy").textContent = text("Copy");
		updateHandoff();
		if (dialog.open) syncPreview();
		window.SofuLanguage?.translate(dialog);
		if (focus) $("wizard-step-title").focus({ preventScroll: true });
	}
	function requestHandoff(event) {
		const href = handoffURL();
		if (!href) {
			event?.preventDefault();
			updateHandoff();
			return;
		}
		$("wizard-handoff-status").textContent = text(
			"Handoff requested. Confirm in Safari or SofuTest.",
		);
		if (!event) {
			const link = document.createElement("a");
			link.href = href;
			link.click();
		} else $("wizard-handoff").href = href;
	}
	$("guided-install").addEventListener("click", (event) => {
		opener = event.currentTarget;
		$("wizard-preview-slot").append(stage);
		$("wizard-verifier-slot").append(verifier);
		dialog.showModal();
		paint();
		$("wizard-step-title").focus({ preventScroll: true });
		requestHandoff();
	});
	$("wizard-close").addEventListener("click", () => dialog.close());
	dialog.addEventListener("close", () => {
		stageHome.after(stage);
		verifierHome.after(verifier);
		opener?.focus({ preventScroll: true });
	});
	$("wizard-back").addEventListener("click", () => {
		step = Math.max(0, step - 1);
		paint(true);
	});
	$("wizard-next").addEventListener("click", () => {
		if (step === 6) dialog.close();
		else {
			step++;
			paint(true);
		}
	});
	document.querySelectorAll("[data-wizard-track]").forEach((button) =>
		button.addEventListener("click", () => {
			track = button.dataset.wizardTrack;
			step = 0;
			paint(true);
		}),
	);
	$("wizard-channel").addEventListener("change", (event) =>
		document
			.querySelector(`[data-channel="${event.target.value}"]`)
			?.click(),
	);
	$("wizard-handoff").addEventListener("click", requestHandoff);
	$("wizard-copy").addEventListener("click", async () => {
		const copied = await window.SofuPortal.copy(
			$("wizard-command").textContent,
		);
		$("wizard-copy").textContent = text(copied ? "Copied" : "Copy failed");
	});
	document.addEventListener("sofutest:language", () => {
		if (dialog.open) paint();
	});
	document.addEventListener("sofutest:release-selection", updateHandoff);
	document.addEventListener("sofutest:ota-status", updateHandoff);
})();

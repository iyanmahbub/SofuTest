/* Public setup guidance. Device work stays inside the authenticated local runtime. */
"use strict";
(async () => {
	let config;
	try {
		const response = await fetch("./site-config.json", {
			cache: "no-store",
		});
		if (!response.ok) throw Error();
		config = await response.json();
	} catch {
		return;
	}
	window.SufoStore = Object.freeze(config);
	const $ = (id) => document.getElementById(id);
	const nav = document.querySelector(".nav");
	let drawer = $("preferences-dialog");
	if (!drawer) {
		drawer = document.createElement("dialog");
		drawer.id = "store-settings";
		drawer.className = "preferences-drawer";
		drawer.innerHTML =
			'<div class="dialog-top"><h2>Settings</h2><button type="button" data-close-settings aria-label="Close settings">×</button></div>';
		document.body.append(drawer);
		drawer.querySelector("[data-close-settings]").onclick = () =>
			drawer.close();
	}
	const controls = document.createElement("div");
	controls.className = "store-settings-controls";
	const languages = document.querySelector(".language-picker");
	const theme = $("theme-toggle");
	if (languages) controls.append(languages);
	if (theme) {
		const label = document.createElement("label");
		label.textContent = "Appearance · Auto / Light / OLED ";
		label.append(theme);
		controls.append(label);
	}
	const oldLanguage = document.querySelector(".language-switch");
	if (oldLanguage) oldLanguage.hidden = true;
	const links = document.createElement("nav");
	links.className = "store-settings-links";
	links.setAttribute("aria-label", "Store tools");
	for (const [label, url] of [
		["Web Crypto identity & manifest", "./engineering.html#signer"],
		["Local SHA-256 Verifier", "./#hash-verifier"],
		["UDID Profile Inspector", "./profile-viewer.html"],
		["Firmware Explorer", "./ipsw.html"],
		["Source Builder & Decoder", "./engineering.html#repository"],
		["7-Day Refresh FAQ", "./#store-shortcuts"],
		["All installation options", "./#install"],
	]) {
		const a = document.createElement("a");
		a.textContent = label;
		a.href = url;
		links.append(a);
	}
	controls.append(links);
	drawer.prepend(controls);
	if (!$("offline-status")) {
		const badge = document.createElement("p");
		badge.id = "offline-status";
		badge.className = "offline-status";
		badge.textContent = "Offline setup pending";
		controls.append(badge);
		if (location.protocol === "https:" && navigator.serviceWorker)
			navigator.serviceWorker.ready.then(() => {
				badge.textContent = "Offline Ready · portal and local tools";
			});
	}

	if (nav) {
		const brand = nav.querySelector(".brand");
		if (brand) {
			const img = brand.querySelector("img");
			brand.replaceChildren();
			if (img) brand.append(img);
			const word = document.createElement("span");
			word.textContent = config.brand;
			brand.append(word);
		}
		const search = nav.querySelector(".quick-open");
		const gear = document.createElement("button");
		gear.className = "store-circle";
		gear.type = "button";
		gear.textContent = "⚙";
		gear.setAttribute("aria-label", "Store settings");
		gear.setAttribute("aria-haspopup", "dialog");
		gear.onclick = () => drawer.showModal();
		if (search) {
			search.className = "quick-open store-circle";
			search.textContent = "⌕";
		}
		const legacy = document.createElement("div");
		legacy.hidden = true;
		for (const child of [...nav.children])
			if (child !== brand) legacy.append(child);
		drawer.append(legacy);
		const actions = document.createElement("div");
		actions.className = "store-header-actions";
		if (search) actions.append(search);
		actions.append(gear);
		nav.append(actions);
	}
	if (!$("guided-install")) return;
	const hero = document.querySelector(".hero-copy h1");
	if (hero) {
		hero.replaceChildren();
		const name = document.createElement("span");
		name.className = "store-headline-brand";
		name.textContent = config.brand + ":";
		hero.append(name, document.createTextNode(" Sideloading, Reimagined."));
	}
	const kicker = document.querySelector(".app-intro .eyebrow");
	if (kicker) kicker.textContent = "NATIVE · PRIVATE · PRECISE";
	const subtitle = document.querySelector(".hero-sub");
	if (subtitle)
		subtitle.textContent =
			"No jailbreak required · Local signing · No store app slot";
	$("guided-install").textContent = "Launch Store (a-Shell)";
	const shortcuts = document.createElement("a");
	shortcuts.className = "button secondary";
	shortcuts.href = "#store-shortcuts";
	shortcuts.textContent = "Get Shortcut";
	$("guided-install").after(shortcuts);
	const setup = document.createElement("div");
	setup.className = "store-setup";
	setup.setAttribute("aria-label", "On-device setup");
	["Wi-Fi & VPN", "Pair iPhone", "Apple ID", "Done"].forEach((label, i) => {
		const button = document.createElement("button");
		button.type = "button";
		button.textContent = i + 1 + ". " + label;
		button.dataset.setupStep = i;
		button.onclick = () => open(null, i);
		setup.append(button);
	});
	document.querySelector(".hero-install-actions").after(setup);
	const sheet = document.createElement("dialog");
	sheet.id = "store-install-sheet";
	sheet.className = "store-install-sheet";
	sheet.setAttribute("aria-labelledby", "store-sheet-title");
	sheet.innerHTML = `<div class="sheet-grip" aria-hidden="true"></div><div class="dialog-top"><div><p class="eyebrow">ON YOUR DEVICE</p><h2 id="store-sheet-title">Open your local store.</h2></div><button type="button" id="store-sheet-close" aria-label="Close installer">×</button></div><div class="store-tracks" role="group" aria-label="Install track"><button type="button" data-store-track="local" aria-pressed="true">a-Shell local store<br><small>BariStore engine · no store slot</small></button><button type="button" data-store-track="bootstrap" aria-pressed="false">On-device bootstrap<br><small>siboot · SideInstaller · AltLoad</small></button><button type="button" data-store-track="certificate" aria-pressed="false">Certificate OTA<br><small>Local .p12 inspection & manifest</small></button></div><p id="store-track-copy"></p><p id="store-app-selection" class="fine"></p><div class="store-command-row"><code id="store-runtime-command" dir="ltr"></code><button type="button" id="store-command-copy">Copy</button></div><progress id="store-install-progress" max="100" value="0" aria-label="Setup progress"></progress><p id="store-install-status" role="status" aria-live="polite">Ready when you are.</p><p class="fine">Progress below records your acknowledgments—not a device installation. Live signing, installation and Cancel are handled by the local runtime after it opens.</p><div class="actions"><a class="button primary" id="store-runtime-open">Open a-Shell</a><a class="button secondary" id="store-mini-open">Open a-Shell mini</a><a class="button secondary" id="store-certificate-open" href="./engineering.html#signer" hidden>Open identity inspector</a><button class="button secondary" id="store-confirm-step" type="button">I completed this step</button><button class="button secondary" id="store-cancel" type="button">Cancel</button></div><details><summary>Pairing, refresh & trust</summary><p>iOS 27+: use the runtime’s pairing code with Developer Mode enabled. iOS 17.4–26.3 requires a pairing file made once on a computer; 26.4–26.7 requires a remote pairing file. These bootstrap routes do not support iOS 15–17.3.</p><p>Use Settings › General › VPN & Device Management to review and trust your developer. Safari cannot change that setting. Never share pairing records or Apple account credentials with this public page.</p><a href="#store-shortcuts" id="store-trust-help">Trust & 7-day refresh instructions</a><button type="button" id="store-advanced">Open seven-step companion guide</button></details>`;
	document.body.append(sheet);
	let track = "local",
		step = 0,
		opener,
		selected = null;
	const stages = [
		"Connect Wi-Fi and LocalDevVPN, then install the runtime in a-Shell.",
		"Complete pairing in the local runtime.",
		"Sign in to Apple only through the local runtime after reviewing its source and network services.",
		"Setup acknowledged. Open the local store to sign and install.",
	];
	function paint() {
		sheet
			.querySelectorAll("[data-store-track]")
			.forEach((b) =>
				b.setAttribute(
					"aria-pressed",
					String(b.dataset.storeTrack === track),
				),
			);
		$("store-track-copy").textContent =
			track === "local"
				? "The pinned local store runs at a private loopback address inside a-Shell. The store itself uses no free Apple ID app slot; installed native apps still count."
				: track === "bootstrap"
					? "siboot installs SideInstaller on-device. AltLoad provides its own native pairing, AltServer and refresh workflow; native stores use an app slot."
					: "Inspect an RSA .p12 identity and profile locally, then generate a manifest for an already signed, separately hosted IPA. This does not re-sign executable code.";
		const command =
			track === "bootstrap"
				? `curl -fsSL ${config.bootstrapURL} | sh`
				: `curl -fsSL ${config.baseURL}install.sh -o "$HOME/Documents/store-install.sh" && sh "$HOME/Documents/store-install.sh" --store`;
		$("store-runtime-command").textContent = command;
		$("store-runtime-open").href =
			config.shellScheme +
			encodeURIComponent(
				track === "bootstrap" ? "siboot" : config.runtimeCommand,
			);
		$("store-mini-open").href =
			config.miniShellScheme +
			encodeURIComponent(
				track === "bootstrap" ? "siboot" : config.runtimeCommand,
			);
		$("store-mini-open").hidden = track === "certificate";
		$("store-runtime-open").hidden = track === "certificate";
		$("store-certificate-open").hidden = track !== "certificate";
		$("store-runtime-command").parentElement.hidden =
			track === "certificate";
		$("store-install-progress").value = [0, 25, 55, 80, 100][step];
		$("store-install-status").textContent =
			step === 4
				? "Setup acknowledged—not installation confirmation."
				: stages[step];
		$("store-confirm-step").disabled = step === 4;
		$("store-confirm-step").hidden = track === "certificate";
		$("store-app-selection").textContent = selected
			? "Selected package: " +
				selected +
				". Choose it in the local store after setup."
			: "Keep a-Shell open while it works. Approve local-network access when prompted.";
		setup
			.querySelectorAll("button")
			.forEach((b, i) =>
				b.setAttribute(
					"aria-current",
					i === Math.min(step, 3) ? "step" : "false",
				),
			);
		if (window.SofuLanguage) window.SofuLanguage.translate(sheet);
	}
	function open(app, index = 0) {
		selected = app;
		step = index;
		opener = document.activeElement;
		paint();
		sheet.showModal();
	}
	sheet.querySelectorAll("[data-store-track]").forEach(
		(b) =>
			(b.onclick = () => {
				track = b.dataset.storeTrack;
				step = 0;
				paint();
			}),
	);
	$("store-confirm-step").onclick = () => {
		step = Math.min(4, step + 1);
		paint();
	};
	$("store-command-copy").onclick = async () => {
		$("store-command-copy").textContent = (await window.SofuPortal.copy(
			$("store-runtime-command").textContent,
		))
			? "Copied"
			: "Copy failed";
	};
	$("store-cancel").onclick = () => {
		step = 0;
		sheet.close();
	};
	$("store-sheet-close").onclick = () => sheet.close();
	sheet.addEventListener("close", () => opener?.focus());
	$("store-advanced").onclick = () => {
		sheet.close();
		$("guided-install").dataset.advanced = "true";
		$("guided-install").click();
		delete $("guided-install").dataset.advanced;
	};
	document.addEventListener(
		"click",
		(event) => {
			const button = event.target.closest("#guided-install,.get-button");
			if (!button || button.dataset.advanced) return;
			event.preventDefault();
			event.stopImmediatePropagation();
			open(
				button.closest(".app-card")?.querySelector("h3")?.textContent ||
					null,
			);
		},
		true,
	);
	const screen = document.querySelector("#hero-device .phone-screen");
	if (screen) {
		const demo = document.createElement("div");
		demo.className = "store-demo-card";
		demo.setAttribute("aria-label", "Illustrative install preview");
		demo.innerHTML =
			'<small>PREVIEW · NOT DEVICE STATUS</small><strong>Signing LiveContainer…</strong><div class="store-demo-progress"><i></i></div><span>78% · local signing</span>';
		screen.append(demo);
	}
	const trust = document.createElement("section");
	trust.className = "section-shell store-trust";
	trust.innerHTML =
		"<article><h3>Local Keys</h3><p>Never uploaded by this portal.</p></article><article><h3>Zero Telemetry</h3><p>No analytics or tracking scripts.</p></article><article><h3>Verifiable Releases</h3><p>Compare SHA-256 before installation.</p></article>";
	document.querySelector("main").append(trust);
	const guide = document.createElement("section");
	guide.id = "store-shortcuts";
	guide.className = "section-shell store-shortcuts";
	guide.innerHTML =
		'<p class="eyebrow">ONE TAP, LESS FRICTION</p><h2>Refresh daily. Keep your week clear.</h2><p>Create a Shortcut with LocalDevVPN’s Connect action, Wait 3 seconds, then a-Shell’s Execute Command. Choose Open the app: No for a refresh; Yes for the store or JIT.</p><div class="store-shortcut-commands"></div><p>In Shortcuts › Automation, add a daily Time of Day trigger, Run Immediately, check that Wi-Fi is connected, then run your refresh shortcut. iOS background time and Apple account prompts can interrupt a refresh. Check expiry in the store; scheduling is not a renewal guarantee.</p><p>Free development profiles generally last seven days. The local web store uses no app slot; native SideStore, AltStore, AltLoad and LiveContainer installations still count toward Apple’s limits.</p>';
	const commands = guide.querySelector(".store-shortcut-commands");
	for (const suffix of ["", " refresh", " openjit YOUR.BUNDLE.ID"]) {
		const row = document.createElement("p"),
			code = document.createElement("code");
		code.textContent = config.runtimeCommand + suffix;
		const button = document.createElement("button");
		button.textContent = "Copy";
		button.onclick = async () => {
			button.textContent = (await window.SofuPortal.copy(
				code.textContent,
			))
				? "Copied"
				: "Copy failed";
		};
		row.append(code, button);
		commands.append(row);
	}
	const altload = document.createElement("a");
	altload.href = config.altloadURL;
	altload.textContent = "AltLoad: native AltServer & renewal setup ↗";
	altload.rel = "noopener noreferrer";
	sheet.querySelector("details").append(altload);
	const shortcutLink = document.createElement("a");
	shortcutLink.className = "button secondary";
	shortcutLink.href = config.shortcutURL;
	shortcutLink.textContent = "Open Shortcuts";
	guide.append(shortcutLink);
	trust.before(guide);
	window.SofuLanguage?.translate(document.body);
})();

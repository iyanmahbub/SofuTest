"use strict";
(() => {
	const $ = (s) => document.querySelector(s);
	const $$ = (s) => [...document.querySelectorAll(s)];
	const P = window.SofuPortal;
	let toastTimer;
	function notify(text) {
		const toast = $("#toast");
		if (!toast) return;
		toast.textContent = text;
		toast.hidden = false;
		clearTimeout(toastTimer);
		toastTimer = setTimeout(() => {
			toast.hidden = true;
		}, 3200);
	}
	window.SofuNotify = notify;
	let theme = "auto";
	try {
		theme = localStorage.getItem("sofutest-theme") || "auto";
	} catch {}
	if (!["light", "dark", "auto"].includes(theme)) theme = "auto";
	function applyTheme() {
		if (theme === "auto") delete document.documentElement.dataset.theme;
		else document.documentElement.dataset.theme = theme;
		const button = $("#theme-toggle");
		if (button) {
			button.textContent = theme === "dark" ? "☼" : "◐";
			button.setAttribute("aria-label", `Theme: ${theme}. Change theme`);
			button.title = `Theme: ${theme}`;
		}
	}
	applyTheme();
	$("#theme-toggle")?.addEventListener("click", () => {
		theme = ["auto", "light", "dark"][
			(["auto", "light", "dark"].indexOf(theme) + 1) % 3
		];
		applyTheme();
		try {
			localStorage.setItem("sofutest-theme", theme);
		} catch {}
	});
	if (
		"IntersectionObserver" in window &&
		!matchMedia("(prefers-reduced-motion: reduce)").matches
	) {
		const observer = new IntersectionObserver(
			(entries) =>
				entries.forEach((entry) => {
					if (entry.isIntersecting) {
						entry.target.classList.add("visible");
						observer.unobserve(entry.target);
					}
				}),
			{ threshold: 0.08 },
		);
		$$(".reveal").forEach((element) => observer.observe(element));
		document.documentElement.classList.add("js-reveal");
	}
	const tabs = $$("[role=tab][data-tab]");
	function selectTab(name, focus = false) {
		if (!tabs.some((tab) => tab.dataset.tab === name)) return;
		tabs.forEach((tab) => {
			const active = tab.dataset.tab === name;
			tab.setAttribute("aria-selected", String(active));
			tab.tabIndex = active ? 0 : -1;
			const panel = document.getElementById(
				tab.getAttribute("aria-controls"),
			);
			if (panel) panel.hidden = !active;
			if (active && focus) tab.focus();
		});
	}
	tabs.forEach((tab, i) => {
		tab.addEventListener("click", () => selectTab(tab.dataset.tab));
		tab.addEventListener("keydown", (event) => {
			let next;
			if (["ArrowRight", "ArrowDown"].includes(event.key))
				next = (i + 1) % tabs.length;
			if (["ArrowLeft", "ArrowUp"].includes(event.key))
				next = (i + tabs.length - 1) % tabs.length;
			if (event.key === "Home") next = 0;
			if (event.key === "End") next = tabs.length - 1;
			if (next !== undefined) {
				event.preventDefault();
				selectTab(tabs[next].dataset.tab, true);
			}
		});
	});
	$$("[data-install]").forEach((button) =>
		button.addEventListener("click", () =>
			selectTab(button.dataset.install),
		),
	);
	function hashTab() {
		if (location.hash.startsWith("#panel-"))
			selectTab(location.hash.slice(7));
	}
	hashTab();
	window.addEventListener("hashchange", hashTab);
	$$("[data-copy]").forEach((button) =>
		button.addEventListener("click", async () => {
			const code = document.getElementById(button.dataset.copy);
			if (!code) return;
			const value = [
				"recommended-command",
				"curl-command",
				"wget-command",
			].includes(button.dataset.copy)
				? code.textContent.replace(/\s+/g, " ").trim()
				: code.textContent;
			const copied = await P.copy(value);
			notify(
				copied
					? "Command copied."
					: "Copy the command from the terminal card.",
			);
			button.dataset.copyState = copied ? "success" : "failed";
			button.setAttribute(
				"aria-label",
				copied ? "Copied" : "Copy failed",
			);
			clearTimeout(button.copyTimer);
			button.copyTimer = setTimeout(() => {
				delete button.dataset.copyState;
				button.removeAttribute("aria-label");
			}, 2200);
		}),
	);

	// Handcrafted, deterministic interface previews. They never represent device state.
	const row = (symbol, name, detail, badge, color = "") =>
		`<div class="ui-row"><div class="ui-icon ${color}">${symbol}</div><div><b>${name}</b><small>${detail}</small></div><em>${badge}</em></div>`;
	const heading = (label, title) =>
		`<span class="ui-eyebrow">${label}</span><div class="ui-heading"><h3>${title}</h3><span class="ui-avatar">im</span></div>`;
	const screens = {
		settings:
			heading("YOUR WORKSPACE", "Settings") +
			row("◐", "Theme", "Choose a preview accent", "EDIT", "lime") +
			row("◎", "Certificates", "Manage your identities", "VIEW") +
			'<p class="ui-caption">Preview only. Device settings stay in the native app.</p>',
		home:
			heading("HOME COMMAND CENTER", "Good morning.") +
			'<div class="ui-welcome"><span class="ui-eyebrow">MADE FOR YOUR iPHONE</span><h4>A little more<br>possibility.</h4><p>Find something worth installing.</p><span class="ui-chip">Explore the Store ↗</span></div><div class="ui-stats"><div>YOUR LIBRARY<b>12</b>apps, all together</div><div>SIGNING IDENTITY<b>01</b>ready for your next IPA</div></div><div class="ui-section-heading">Quick actions <span>See all ↗</span></div>' +
			row("↗", "Import an IPA", "Choose from Files", "ADD", "lime") +
			row("◎", "Certificates", "Manage your identities", "VIEW"),
		store:
			heading("DISCOVER SOMETHING NEW", "The Store.") +
			'<div class="ui-segments"><b>Today</b><span>Games</span><span>Apps</span><span>Sources</span></div><div class="ui-welcome"><span class="ui-eyebrow">THE DAILY COLLECTION</span><h4>Small apps.<br>Big possibilities.</h4><p>Curate a Home Screen that’s yours.</p><span class="ui-chip">Explore the collection ↗</span></div><div class="ui-section-heading">Made for your everyday <span>See all</span></div>' +
			row(
				"◈",
				"Explore your sources",
				"Fresh picks from your catalog",
				"GET",
				"lime",
			) +
			row(
				"▧",
				"A place to play",
				"Your games, collected",
				"GET",
				"blue",
			) +
			row(
				"⌁",
				"A little utility",
				"Something for every day",
				"GET",
				"peach",
			),
		library:
			heading("YOUR COLLECTION", "My Apps.") +
			'<div class="ui-search">⌕ Search your library</div><div class="ui-segments"><b>All apps</b><span>Signed</span><span>Imported</span></div><div class="ui-section-heading">In your library <span>12 apps</span></div>' +
			row("S", "SofuTest", "Your everyday workspace", "OPEN") +
			row(
				"▦",
				"Daily collection",
				"Imported · ready to sign",
				"IPA",
				"lime",
			) +
			row("♫", "Weekend sounds", "Personal library", "IPA", "peach") +
			row("◈", "Pocket arcade", "Personal library", "IPA", "blue") +
			'<div class="ui-section-heading">More ways to launch <span>↗</span></div><div class="ui-welcome"><span class="ui-eyebrow">YOUR APPS, ORGANIZED</span><h4>Room for<br>your favorites.</h4><p>Import. Sign. Make it your own.</p></div>',
		certificates:
			heading("SIGNING & IDENTITIES", "Certificates.") +
			'<div class="ui-certificate"><span>◎</span><span class="ui-eyebrow">PERSONAL SIGNING IDENTITY</span><b>Your certificate.</b><small>Manage identities on your device</small><span class="ui-chip">Identity workspace</span></div><div class="ui-section-heading">Your signing setup <span>Manage ↗</span></div>' +
			row("↗", "Apple ID", "Developer signing account", "VIEW", "lime") +
			row(
				"⌘",
				"Import certificate",
				".p12 + provisioning profile",
				"ADD",
				"blue",
			) +
			row(
				"◎",
				"Certificate status",
				"Check the published report",
				"OCSP",
			) +
			'<p class="ui-caption">Signing identities, profiles and certificate details. Together in one place.</p>',
		signing:
			heading("ON-DEVICE SIGNING", "Make it yours.") +
			'<div class="ui-big-icon">↗</div><div class="ui-sign-title">Your next app.ipa</div>' +
			row(
				"◎",
				"Signing identity",
				"Choose a certificate",
				"SELECT",
				"lime",
			) +
			row(
				"▧",
				"Bundle settings",
				"Name, identifier & icon",
				"EDIT",
				"blue",
			) +
			row("⌘", "Signing preset", "Your preferred options", "VIEW") +
			'<div class="ui-wide-button">Sign IPA ↗</div><p class="ui-caption">Import a file. Choose your identity. Sign on your iPhone.</p>',
	};
	function showScreen(name) {
		document.dispatchEvent(
			new CustomEvent("sofu-preview-mode", { detail: { screen: name } }),
		);
		const content = $("#phone-content");
		if (!content || !screens[name]) return;
		content.innerHTML = screens[name];
		content.scrollTop = 0;
		content.classList.remove("screen-enter");
		void content.offsetWidth;
		content.classList.add("screen-enter");
		$$("[data-screen]").forEach((button) => {
			const active = button.dataset.screen === name;
			button.classList.toggle("selected", active);
			button.setAttribute("aria-pressed", String(active));
		});
	}
	document
		.getElementById("preview-motion")
		?.addEventListener("click", (event) => {
			const paused =
				document.documentElement.classList.toggle("motion-off");
			event.currentTarget.setAttribute("aria-pressed", String(paused));
			event.currentTarget.textContent = paused
				? "Resume motion ↗"
				: "Pause motion Ⅱ";
		});
	showScreen("home");
	$$("[data-screen]").forEach((button) =>
		button.addEventListener("click", () =>
			showScreen(button.dataset.screen),
		),
	);
	$$("[data-preview]").forEach((element) => {
		element.innerHTML = screens[element.dataset.preview] || "";
	});
	const dialog = $("#preview-dialog");
	let opener;
	$$("[data-expand]").forEach((button) =>
		button.addEventListener("click", () => {
			if (!dialog) return;
			opener = button;
			$("#lightbox-title").textContent =
				button.querySelector("h3").textContent;
			$("#lightbox-content").innerHTML =
				screens[button.dataset.expand] || "";
			if (dialog.showModal) dialog.showModal();
			else {
				dialog.setAttribute("open", "");
				$("#close-preview")?.focus();
			}
		}),
	);
	function closePreview() {
		if (dialog?.close) dialog.close();
		else dialog?.removeAttribute("open");
		opener?.focus();
	}
	$("#close-preview")?.addEventListener("click", closePreview);
	dialog?.addEventListener("click", (event) => {
		if (event.target === dialog) {
			const rect = dialog.getBoundingClientRect();
			if (
				event.clientX < rect.left ||
				event.clientX > rect.right ||
				event.clientY < rect.top ||
				event.clientY > rect.bottom
			)
				closePreview();
		}
	});
	dialog?.addEventListener("close", () => opener?.focus());

	let statusBusy = false;
	async function loadStatus() {
		if (!$("#certificate-status") || statusBusy) return;
		statusBusy = true;
		$("#refresh-status").disabled = true;
		const install = $("#ota-install");
		install.removeAttribute("href");
		install.setAttribute("aria-disabled", "true");
		const results = await Promise.allSettled([
			P.request(
				"https://api.github.com/repos/iyanmahbub/SofuTest/releases/latest",
			).then((release) => {
				window.SofuLatestRelease = release;
				document.dispatchEvent(new CustomEvent("sofu-latest-release"));
				return release;
			}),
			P.request("./cert-status.json"),
			P.request("./manifest.plist", "text"),
		]);
		const [release, feed, manifest] = results.map((result) =>
			result.status === "fulfilled" ? result.value : null,
		);
		if (release) {
			$("#release-version").textContent =
				`${String(release.tag_name || "Latest release").slice(0, 45)} · Now available`;
			const asset = (
				Array.isArray(release.assets) ? release.assets : []
			).find(
				(a) =>
					/\.ipa$/i.test(a.name) &&
					P.releaseAsset(a.browser_download_url),
			);
			if (asset) {
				$("#ipa-download").href = asset.browser_download_url;
				$("#ipa-download").textContent = "Download IPA ↗";
			}
		} else $("#release-version").textContent = "Explore the latest release";
		const health = feed
			? P.health(feed)
			: { state: "unknown", label: "Unavailable" };
		$("#certificate-status").textContent = `Certificate · ${health.label}`;
		const dot = $(".inline-status .status-dot");
		if (dot)
			dot.style.background =
				health.state === "valid"
					? "#6b9340"
					: health.state === "revoked"
						? "#c0775c"
						: "#93a28c";
		let ready = false;
		try {
			ready = !!(
				release &&
				feed &&
				manifest &&
				!P.otaReadiness(release, P.manifestMetadata(manifest), feed)
			);
		} catch {}
		if (ready) {
			install.href = install.dataset.otaUrl;
			install.removeAttribute("aria-disabled");
			$("#ota-status").textContent =
				"Signed release ready. Continue in Safari.";
		} else
			$("#ota-status").textContent =
				"Direct Install is not ready. Use the Computer tab for the latest release.";
		$("#refresh-status").disabled = false;
		statusBusy = false;
		document.dispatchEvent(new CustomEvent("sofutest:ota-status"));
	}
	$("#refresh-status")?.addEventListener("click", loadStatus);
	loadStatus();

	// Reveal retained utilities only when requested by a navigation link.
	function revealTarget(hash) {
		if (!hash || !hash.startsWith("#")) return;
		const target = document.getElementById(hash.slice(1));
		for (let p = target?.parentElement; p; p = p.parentElement)
			if (p.tagName === "DETAILS") p.open = true;
	}
	document.querySelectorAll('a[href^="#"]').forEach((a) =>
		a.addEventListener("click", () => {
			revealTarget(a.hash);
			a.closest(".tools-menu")?.removeAttribute("open");
		}),
	);
	window.addEventListener("hashchange", () => revealTarget(location.hash));
	revealTarget(location.hash);
	const toolsMenu = document.querySelector(".tools-menu");
	document.addEventListener("keydown", (e) => {
		if (e.key === "Escape" && toolsMenu?.open) {
			toolsMenu.open = false;
			toolsMenu.querySelector("summary").focus();
		}
	});
	document.addEventListener("click", (e) => {
		if (toolsMenu && !toolsMenu.contains(e.target)) toolsMenu.open = false;
	});
	// Portal preferences only affect this website and its illustrative preview.
	const prefs = $("#preferences-dialog");
	const customTabs = [
		"Appearance",
		"Accent",
		"Density",
		"Language",
		"Home",
		"Store",
		"Library",
		"Certificates",
		"Search",
		"Sources",
		"Firmware",
		"Privacy",
	];
	let activePreference = 0;
	function preferenceTab(index, focus = false) {
		activePreference = index;
		$$("#customizer-tabs button").forEach((b, i) => {
			b.setAttribute("aria-selected", String(i === index));
			b.tabIndex = i === index ? 0 : -1;
		});
		const panel = $("#customizer-panel");
		panel.replaceChildren();
		panel.setAttribute("aria-labelledby", "preference-tab-" + index);
		const h = document.createElement("h3");
		h.textContent = customTabs[index];
		panel.append(h);
		const action = (label, fn) => {
			const b = document.createElement("button");
			b.textContent = label;
			b.addEventListener("click", fn);
			panel.append(b);
		};
		if (index === 0)
			["auto", "light", "dark"].forEach((value) =>
				action(
					{ auto: "Auto", light: "Light", dark: "OLED True Dark" }[
						value
					],
					() => {
						theme = value;
						applyTheme();
						try {
							localStorage.setItem("sofutest-theme", value);
						} catch {}
					},
				),
			);
		else if (index === 1)
			["#d9ecbc", "#c1d9e4", "#f2d6bd", "#b7c9ff"].forEach((color, i) =>
				action(["Sage", "Sky", "Sand", "Blue"][i], () =>
					$("#hero-device").style.setProperty(
						"--preview-accent",
						color,
					),
				),
			);
		else if (index === 2)
			["Comfortable", "Compact"].forEach((label, i) =>
				action(label, () => {
					document.body.classList.toggle("density-compact", !!i);
					try {
						localStorage.setItem(
							"sofutest-density",
							i ? "compact" : "comfortable",
						);
					} catch {}
				}),
			);
		else if (index === 3)
			["en", "bn", "es", "ar", "ja", "fr"].forEach((lang) =>
				action(
					{
						en: "English",
						bn: "বাংলা",
						es: "Español",
						ar: "العربية",
						ja: "日本語",
						fr: "Français",
					}[lang],
					() => window.SofuLanguage.setLanguage(lang),
				),
			);
		else if (index >= 4 && index <= 7)
			action("Show preview", () => {
				showScreen(
					["home", "store", "library", "certificates"][index - 4],
				);
				prefs.close();
				$("#hero-device").scrollIntoView({ block: "center" });
			});
		else if (index === 8)
			action("Quick search", () => {
				prefs.close();
				$(".quick-open").click();
			});
		else if (index === 9 || index === 10) {
			const a = document.createElement("a");
			a.href = index === 9 ? "#sources" : "./ipsw.html";
			a.textContent =
				index === 9 ? "Source hub ›" : "Firmware Explorer ›";
			a.addEventListener("click", () => prefs.close());
			panel.append(a);
		} else {
			const p = document.createElement("p");
			p.textContent =
				"Files are inspected locally. Theme, language and layout preferences are stored in this browser. Live catalogs and firmware require network access.";
			panel.append(p);
		}
		if (focus) $("#preference-tab-" + index).focus();
	}
	customTabs.forEach((name, i) => {
		if (!$("#customizer-tabs")) return;
		const b = document.createElement("button");
		b.id = "preference-tab-" + i;
		b.role = "tab";
		b.setAttribute("aria-controls", "customizer-panel");
		b.textContent = name;
		b.addEventListener("click", () => preferenceTab(i));
		b.addEventListener("keydown", (e) => {
			let n = i;
			if (e.key === "ArrowRight") n = (i + 1) % 12;
			else if (e.key === "ArrowLeft") n = (i + 11) % 12;
			else if (e.key === "Home") n = 0;
			else if (e.key === "End") n = 11;
			else return;
			e.preventDefault();
			preferenceTab(n, true);
		});
		$("#customizer-tabs").append(b);
	});
	if (prefs) {
		preferenceTab(activePreference);
		$$(".settings-open").forEach((b) =>
			b.addEventListener("click", () => {
				showScreen("settings");
				$("#hero-device").scrollIntoView({ block: "center" });
				prefs.showModal();
				$("#preference-tab-" + activePreference).focus();
			}),
		);
		$("#preferences-close").addEventListener("click", () => prefs.close());
		prefs.addEventListener("click", (e) => {
			if (
				e.target === prefs &&
				e.clientX < prefs.getBoundingClientRect().left
			)
				prefs.close();
		});
	}
	try {
		document.body.classList.toggle(
			"density-compact",
			localStorage.getItem("sofutest-density") === "compact",
		);
	} catch {}
	["prev", "next"].forEach((direction, i) =>
		$("#rail-" + direction)?.addEventListener("click", () =>
			$("#discovery-rail").scrollBy({
				left: (i ? 1 : -1) * 320,
				behavior: matchMedia("(prefers-reduced-motion: reduce)").matches
					? "instant"
					: "smooth",
			}),
		),
	);
	function renderDiscovery() {
		const rail = $("#discovery-rail");
		if (!rail) return;
		rail.querySelectorAll("[data-discovery-app]").forEach((n) =>
			n.remove(),
		);
		const fragment = document.createDocumentFragment();
		apps.slice(0, 10).forEach((app) => {
			const card = document.createElement("button");
			card.type = "button";
			card.className = "rail-card";
			card.dataset.discoveryApp = "";
			card.setAttribute("data-no-i18n", "");
			const fallback = document.createElement("span");
			fallback.className = "rail-symbol";
			fallback.replaceChildren(window.SofuIcons.monogram(app.name));
			if (app.icon) {
				const img = document.createElement("img");
				img.alt = "";
				img.loading = "lazy";
				img.referrerPolicy = "no-referrer";
				card.append(img);
				window.SofuIcons.load(img, app, () =>
					img.replaceWith(fallback),
				);
			} else card.append(fallback);
			const h = document.createElement("h3");
			h.textContent = app.name;
			const p = document.createElement("p");
			p.textContent = app.subtitle;
			card.append(h, p);
			card.addEventListener("click", () => {
				const search = $("#app-search");
				search.value = app.name;
				category = "all";
				limit = 12;
				$$("[data-category]").forEach((b) =>
					b.setAttribute(
						"aria-pressed",
						String(b.dataset.category === "all"),
					),
				);
				renderApps();
				$("#store").scrollIntoView({ block: "start" });
				search.focus({ preventScroll: true });
			});
			fragment.append(card);
		});
		rail.prepend(fragment);
	}
	if (!$("#app-grid")) return;
	let apps = [],
		category = "all",
		limit = 12;
	function normalize(feed, local = false) {
		const entries = Array.isArray(feed)
			? feed
			: Array.isArray(feed?.apps)
				? feed.apps
				: [];
		return entries.slice(0, 3000).flatMap((app) => {
			if (!app || typeof app !== "object") return [];
			// Pages also publishes a root repository snapshot. Keep this product entry current.
			if (local && app.bundleIdentifier === "ryuk2.anoxclan.com") {
				app = {
					...app,
					name: "SofuTest",
					developerName: "iyanmahbub",
					subtitle: "Sign, install and manage iOS apps.",
					iconURL: new URL("./assets/logo.svg", location.href).href,
					downloadURL:
						"https://github.com/iyanmahbub/SofuTest/releases/latest/download/RyukSign.ipa",
				};
			}
			const builds = Array.isArray(app.versions) ? app.versions : [];
			const build =
				builds.find(
					(version) =>
						version &&
						typeof version === "object" &&
						P.httpsURL(version.downloadURL),
				) || {};
			const url =
				P.httpsURL(app.downloadURL) || P.httpsURL(build.downloadURL);
			if (!url || typeof app.name !== "string") return [];
			return [
				{
					name: app.name.slice(0, 120),
					version: String(
						app.version || build.version || "Latest",
					).slice(0, 40),
					category: String(app.category || "Apps").slice(0, 50),
					subtitle: String(
						app.subtitle || app.developerName || "iOS app",
					).slice(0, 100),
					icon: P.httpsURL(app.iconURL)?.href,
					url: url.href,
					publisher:
						typeof app.developerName === "string"
							? app.developerName.slice(0, 160)
							: "",
					minimumOS:
						typeof (app.minOSVersion || build.minOSVersion) ===
						"string"
							? (app.minOSVersion || build.minOSVersion).slice(
									0,
									40,
								)
							: "",
					size: app.size ?? build.size,
					description:
						typeof app.localizedDescription === "string"
							? app.localizedDescription.slice(0, 12000)
							: "",
					releaseNotes:
						typeof (
							app.versionDescription || build.localizedDescription
						) === "string"
							? (
									app.versionDescription ||
									build.localizedDescription
								).slice(0, 12000)
							: "",
				},
			];
		});
	}
	function element(tag, className, text) {
		const node = document.createElement(tag);
		if (className) node.className = className;
		if (text !== undefined) node.textContent = text;
		return node;
	}
	function renderApps() {
		const query = $("#app-search").value.trim().toLowerCase();
		const filtered = apps.filter(
			(app) =>
				(!query ||
					`${app.name} ${app.category} ${app.subtitle}`
						.toLowerCase()
						.includes(query)) &&
				(category === "all" ||
					(category === "emulators"
						? /emulat|delta|provenance|ppsspp|retroarch|dolphinios|flycast/i.test(
								app.category + " " + app.name,
							)
						: category === "games"
							? /game|emulat|arcade/i.test(app.category)
							: /utilit|tool|productiv/i.test(app.category))),
		);
		const grid = $("#app-grid");
		grid.replaceChildren();
		for (const app of filtered.slice(0, limit)) {
			const card = element("article", "app-card");
			const top = element("button", "app-card-top app-details-trigger");
			top.type = "button";
			top.setAttribute("aria-haspopup", "dialog");
			top.setAttribute("aria-controls", "app-detail-dialog");
			top.addEventListener("click", () =>
				window.SofuCatalogDetails?.open(app, sourceLabel, top),
			);
			const img = document.createElement("img");
			img.className = "catalog-icon";
			img.width = 56;
			img.height = 56;
			img.alt = "";
			img.loading = "lazy";
			img.referrerPolicy = "no-referrer";
			const fallback = () => {
				const tile = element(
					"span",
					"catalog-icon catalog-fallback",
					app.name.slice(0, 2).toUpperCase(),
				);
				tile.setAttribute("aria-label", "Icon unavailable");
				tile.replaceChildren(window.SofuIcons.monogram(app.name));
				img.replaceWith(tile);
			};

			const title = element("div");
			title.append(
				element("h3", "", app.name),
				element("small", "", app.subtitle),
			);
			title.setAttribute("data-no-i18n", "");
			top.append(img, title);
			window.SofuIcons.load(img, app, fallback);
			const tags = element("div", "app-card-tags");
			tags.append(
				element("span", "", app.category),
				element("span", "", `v${app.version}`),
			);
			const actions = element("div", "app-card-actions");
			const get = element("a", "get-button", "GET");
			get.href = `sofutest://install?url=${encodeURIComponent(app.url)}`;
			get.setAttribute("aria-label", `Get ${app.name} in SofuTest`);
			const download = element("a", "download-link", "Download IPA ↗");
			download.href = app.url;
			download.rel = "noopener noreferrer";
			download.setAttribute("aria-label", `Download ${app.name} IPA`);
			actions.append(get, download);
			card.append(top, tags, actions);
			grid.append(card);
		}
		if (!filtered.length)
			grid.append(
				element(
					"p",
					"fine",
					apps.length
						? "No matches. Try another name or category."
						: "The collection is offline. Please try again shortly.",
				),
			);
		$("#show-more").hidden = filtered.length <= limit;
		$("#catalog-status").textContent =
			`${filtered.length} ${filtered.length === 1 ? "app" : "apps"}${sourceLabel ? " · " + sourceLabel : ""}`;
	}
	let sourceLabel = "";
	async function loadCatalog() {
		for (const [url, label] of [
			[
				"https://raw.githubusercontent.com/iyanmahbub/OmniSource/main/apps.json",
				"OmniSource",
			],
			["./app-repo.json", "Local collection"],
		]) {
			try {
				apps = normalize(
					await P.request(url),
					label === "Local collection",
				);
				if (apps.length) {
					sourceLabel = label;
					break;
				}
			} catch {}
		}
		if (
			document.getElementById("companions") &&
			!apps.some((a) => a.name.toLowerCase() === "zeus")
		)
			apps.push({
				name: "Zeus",
				version: "3.6",
				category: "Utilities",
				subtitle: "Companion signer · official publisher release",
				publisher: "Zeus",
				icon: "https://getzeus.app/zeus-mark.svg",
				url: "https://repo.getzeus.app/assets/apps/zeus/Zeus-3.6-25.ipa",
				description:
					"Official publisher download listed at getzeus.app. Visit the publisher for newer versions and requirements.",
			});
		window.SofuCatalogItems = apps;
		renderDiscovery();
		const query = new URLSearchParams(location.search).get("q");
		if (query) $("#app-search").value = query.slice(0, 120);
		renderApps();
	}
	$("#app-search").addEventListener("input", () => {
		limit = 12;
		renderApps();
	});
	$$("[data-category]").forEach((button) =>
		button.addEventListener("click", () => {
			category = button.dataset.category;
			limit = 12;
			$$("[data-category]").forEach((b) =>
				b.setAttribute("aria-pressed", String(b === button)),
			);
			renderApps();
		}),
	);
	$("#show-more").addEventListener("click", () => {
		limit += 12;
		renderApps();
	});
	loadCatalog();
})();

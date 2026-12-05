"use strict";
(() => {
	const dialog = document.getElementById("app-detail-dialog");
	if (!dialog) return;
	const $ = (id) => document.getElementById(id);
	let opener, handoff;
	function fact(label, value, literal = false) {
		if (!value) return;
		const row = document.createElement("div"),
			term = document.createElement("dt"),
			description = document.createElement("dd");
		term.textContent = label;
		description.textContent = value;
		if (literal) description.setAttribute("data-no-i18n", "");
		row.append(term, description);
		$("app-detail-facts").append(row);
	}
	function open(app, source, trigger) {
		const url = window.SofuPortal.httpsURL(app.url);
		if (!url) return;
		opener = trigger;
		$("app-detail-handoff").querySelector("svg")?.remove();
		$("app-detail-title").textContent = app.name;
		$("app-detail-subtitle").textContent = app.subtitle;
		const icon = $("app-detail-icon");
		icon.hidden = false;
		dialog.querySelector(".detail-icon-fallback")?.remove();
		const fallback = () => {
			icon.onerror = null;
			icon.hidden = true;
			const tile = document.createElement("span");
			tile.className =
				"catalog-icon catalog-fallback detail-icon-fallback";
			tile.textContent = app.name.slice(0, 2).toUpperCase();
			tile.setAttribute("aria-label", "Icon unavailable");
			icon.after(tile);
		};
		icon.onerror = fallback;
		const iconURL = window.SofuPortal.httpsURL(app.icon);
		if (iconURL) icon.src = iconURL.href;
		else {
			icon.removeAttribute("src");
			fallback();
		}
		$("app-detail-facts").replaceChildren();
		fact("Version", app.version, true);
		fact("Category", app.category);
		fact("Source", source);
		fact("Publisher", app.publisher, true);
		fact("Minimum iOS", app.minimumOS, true);
		const size =
			typeof app.size === "number" ||
			(typeof app.size === "string" && /^\d+$/.test(app.size))
				? Number(app.size)
				: NaN;
		if (Number.isSafeInteger(size) && size > 0)
			fact(
				"Download size",
				new Intl.NumberFormat("en", {
					maximumFractionDigits: 1,
				}).format(size / 1048576) + " MB",
				true,
			);
		fact("Download host", url.hostname, true);
		$("app-detail-get").href =
			"sofutest://install?url=" + encodeURIComponent(url.href);
		$("app-detail-download").href = url.href;
		handoff = new URL("https://iyanmahbub.github.io/SofuTest/open.html");
		handoff.searchParams.set("url", url.href);
		$("app-detail-link").value = handoff.href;
		$("app-detail-handoff").hidden = true;
		$("app-detail-send").setAttribute("aria-expanded", "false");
		$("app-detail-qr-status").textContent = "";
		$("app-detail-qr").hidden = true;
		for (const [suffix, value] of [
			["description", app.description],
			["notes", app.releaseNotes],
		]) {
			const text = typeof value === "string" ? value.trim() : "";
			$("app-detail-" + suffix).textContent = text;
			$("app-detail-" + suffix + "-section").hidden = !text;
		}
		if (dialog.showModal) dialog.showModal();
		else dialog.setAttribute("open", "");
		dialog.scrollTop = 0;
		window.SofuLanguage?.translate(dialog);
	}
	function close() {
		if (dialog.close) dialog.close();
		else dialog.removeAttribute("open");
		opener?.focus();
	}
	$("close-app-detail").addEventListener("click", close);
	dialog.addEventListener(
		"close",
		() => opener?.isConnected && opener.focus(),
	);
	dialog.addEventListener("click", (event) => {
		if (event.target !== dialog) return;
		const rect = dialog.getBoundingClientRect();
		if (
			event.clientX < rect.left ||
			event.clientX > rect.right ||
			event.clientY < rect.top ||
			event.clientY > rect.bottom
		)
			close();
	});
	$("app-detail-send").addEventListener("click", () => {
		if (!handoff) return;
		const panel = $("app-detail-handoff");
		panel.hidden = !panel.hidden;
		$("app-detail-send").setAttribute(
			"aria-expanded",
			String(!panel.hidden),
		);
		if (panel.hidden) return;
		const canvas = $("app-detail-qr");
		panel.querySelector("svg")?.remove();
		canvas.hidden = true;
		try {
			// Encode only a public HTTPS relay URL. Nothing is sent to a QR service.
			if (
				handoff.href.length > 1800 ||
				typeof window.qrcode !== "function"
			)
				throw new Error("QR unavailable");
			const qr = window.qrcode(0, "M");
			qr.addData(handoff.href);
			qr.make();
			const count = qr.getModuleCount(),
				scale = 5,
				quiet = 4;
			canvas.width = canvas.height = (count + quiet * 2) * scale;
			const context = canvas.getContext("2d");
			if (!context) throw new Error("Canvas unavailable");
			context.fillStyle = "#fff";
			context.fillRect(0, 0, canvas.width, canvas.height);
			context.fillStyle = "#000";
			for (let y = 0; y < count; y++)
				for (let x = 0; x < count; x++)
					if (qr.isDark(y, x))
						context.fillRect(
							(x + quiet) * scale,
							(y + quiet) * scale,
							scale,
							scale,
						);
			const ns = "http://www.w3.org/2000/svg",
				svg = document.createElementNS(ns, "svg"),
				background = document.createElementNS(ns, "rect"),
				path = document.createElementNS(ns, "path");
			const extent = count + quiet * 2;
			svg.setAttribute("viewBox", `0 0 ${extent} ${extent}`);
			svg.setAttribute("role", "img");
			svg.setAttribute(
				"aria-label",
				"QR code for this app’s SofuTest handoff",
			);
			svg.setAttribute("shape-rendering", "crispEdges");
			svg.classList.add("inline-qr");
			background.setAttribute("width", String(extent));
			background.setAttribute("height", String(extent));
			background.setAttribute("fill", "#fff");
			let d = "";
			for (let y = 0; y < count; y++)
				for (let x = 0; x < count; x++)
					if (qr.isDark(y, x))
						d += `M${x + quiet} ${y + quiet}h1v1h-1z`;
			path.setAttribute("d", d);
			path.setAttribute("fill", "#000");
			svg.append(background, path);
			canvas.parentElement.querySelector("svg")?.remove();
			canvas.after(svg);
			canvas.hidden = true;
			$("app-detail-qr-status").textContent = "";
		} catch {
			$("app-detail-qr-status").textContent =
				"QR unavailable. Copy the handoff link instead.";
		}
		window.SofuLanguage?.translate(panel);
	});
	$("app-detail-copy").addEventListener("click", async () => {
		if (!handoff) return;
		const copied = await window.SofuPortal.copy(handoff.href);
		if (!copied) {
			$("app-detail-link").focus();
			$("app-detail-link").select();
		}
		window.SofuNotify(
			copied
				? "Handoff link copied."
				: "Select and copy the handoff link.",
		);
	});
	window.SofuCatalogDetails = { open };
})();

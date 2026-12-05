"use strict";
(() => {
	const $ = (id) => document.getElementById(id);
	if (!$("device-select")) return;
	const P = window.SofuPortal;
	let devices = [],
		generation = 0;
	function status(text) {
		$("firmware-status").textContent = text;
		window.SofuLanguage?.translate($("firmware-status"));
	}
	function options() {
		const current = $("device-select").value,
			q = $("device-search").value.trim().toLowerCase();
		$("device-select").replaceChildren(new Option("Choose a device", ""));
		for (const d of devices
			.filter((d) =>
				`${d.name} ${d.identifier}`.toLowerCase().includes(q),
			)
			.slice(0, 3000))
			$("device-select").add(
				new Option(`${d.name} · ${d.identifier}`, d.identifier),
			);
		if ([...$("device-select").options].some((o) => o.value === current))
			$("device-select").value = current;
		window.SofuLanguage?.translate($("device-select"));
	}
	async function load() {
		const id = $("device-select").value,
			seq = ++generation;
		$("firmware-list").replaceChildren();
		if (!id) {
			status("Choose a device.");
			return;
		}
		status("Checking live firmware status…");
		try {
			const result = await P.request(
				"https://api.ipsw.me/v4/device/" +
					encodeURIComponent(id) +
					"?type=ipsw",
			);
			if (seq !== generation) return;
			const builds = Array.isArray(result.firmwares)
				? result.firmwares
				: [];
			const rows = builds
				.filter((b) => !$("signed-only").checked || b.signed === true)
				.slice(0, 500);
			for (const b of rows) {
				const row = document.createElement("article");
				row.className = "firmware-row";
				const title = document.createElement("h3");
				title.textContent = `iOS ${String(b.version || "—").slice(0, 40)} · ${String(b.buildid || "—").slice(0, 60)}`;
				const signed = document.createElement("span");
				signed.className = "firmware-pill";
				signed.dataset.signed = String(b.signed === true);
				signed.textContent =
					b.signed === true
						? "Reported signed"
						: b.signed === false
							? "Reported unsigned"
							: "Status unknown";
				row.append(title, signed);
				const link = P.httpsURL(b.url);
				if (link) {
					const a = document.createElement("a");
					a.href = link.href;
					a.textContent = "Download IPSW ↗";
					a.className = "text-link";
					a.rel = "noopener noreferrer";
					row.append(a);
				}
				$("firmware-list").append(row);
			}
			status(
				`${rows.length} firmware releases · ${new Date().toLocaleTimeString()}`,
			);
			try {
				localStorage.setItem("sofutest-firmware-device", id);
			} catch {}
			window.SofuLanguage?.translate($("firmware-list"));
		} catch {
			if (seq === generation)
				status(
					"Firmware API unavailable. Reconnect and refresh; no signing status is inferred.",
				);
		}
	}
	$("device-search").addEventListener("input", options);
	$("device-select").addEventListener("change", load);
	$("signed-only").addEventListener("change", load);
	$("firmware-refresh").addEventListener("click", () =>
		devices.length ? load() : loadDevices(),
	);
	function loadDevices() {
		return P.request("https://api.ipsw.me/v4/devices?type=ipsw")
			.then((data) => {
				devices = (Array.isArray(data) ? data : [])
					.filter(
						(d) =>
							d &&
							typeof d.identifier === "string" &&
							/^(iPhone|iPad)/.test(d.identifier) &&
							typeof d.name === "string",
					)
					.sort((a, b) => a.name.localeCompare(b.name));
				options();
				status("Choose a device.");
				try {
					const last = localStorage.getItem(
						"sofutest-firmware-device",
					);
					if (devices.some((d) => d.identifier === last)) {
						$("device-select").value = last;
						load();
					}
				} catch {}
			})
			.catch(() =>
				status(
					"Firmware API unavailable. Reconnect and refresh; no signing status is inferred.",
				),
			);
	}
	loadDevices();
})();

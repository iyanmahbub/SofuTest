"use strict";
(() => {
	const P = window.SofuPortal,
		$ = (id) => document.getElementById(id);
	const say = (id, text) => {
		if ($(id)) {
			$(id).textContent = text;
			window.SofuLanguage?.translate($(id));
		}
	};
	const save = (name, text, type) => {
		const url = URL.createObjectURL(new Blob([text], { type }));
		const a = document.createElement("a");
		a.href = url;
		a.download = name;
		a.click();
		setTimeout(() => URL.revokeObjectURL(url), 2000);
	};
	const xml = (s) =>
		String(s).replace(
			/[<>&"']/g,
			(c) =>
				({
					"<": "&lt;",
					">": "&gt;",
					"&": "&amp;",
					'"': "&quot;",
					"'": "&apos;",
				})[c],
		);
	function parsePlist(data) {
		const bytes = data instanceof Uint8Array ? data : new Uint8Array(data);
		if (new TextDecoder().decode(bytes.subarray(0, 8)) === "bplist00")
			return binaryPlist(bytes);
		const raw = new TextDecoder().decode(bytes),
			start = raw.indexOf("<?xml"),
			end = raw.indexOf("</plist>");
		const content =
			start >= 0 && end >= start ? raw.slice(start, end + 8) : raw;
		const doc = new DOMParser().parseFromString(content, "application/xml");
		if (doc.querySelector("parsererror") || !doc.querySelector("plist"))
			throw Error("No readable plist found.");
		let count = 0;
		function read(node, depth = 0) {
			if (++count > 20000 || depth > 64)
				throw Error("Plist is too complex.");
			const children = [...node.children];
			switch (node.tagName) {
				case "dict": {
					const out = Object.create(null);
					for (let i = 0; i < children.length; i += 2) {
						if (children[i].tagName !== "key" || !children[i + 1])
							throw Error("Invalid plist dictionary.");
						out[children[i].textContent] = read(
							children[i + 1],
							depth + 1,
						);
					}
					return out;
				}
				case "array":
					return children.map((n) => read(n, depth + 1));
				case "true":
					return true;
				case "false":
					return false;
				case "integer":
				case "real":
					return Number(node.textContent);
				default:
					return node.textContent;
			}
		}
		return read(doc.querySelector("plist").firstElementChild);
	}
	function binaryPlist(b) {
		if (b.length < 40) throw Error("Truncated binary plist.");
		const view = new DataView(b.buffer, b.byteOffset, b.byteLength),
			tr = b.length - 32;
		const uint = (at, n) => {
			if (
				!Number.isSafeInteger(at) ||
				n < 1 ||
				n > 8 ||
				at < 0 ||
				at + n > b.length
			)
				throw Error("Invalid plist offset.");
			let v = 0;
			for (let i = 0; i < n; i++) v = v * 256 + b[at + i];
			if (!Number.isSafeInteger(v))
				throw Error("Plist integer exceeds safe range.");
			return v;
		};
		const os = b[tr + 6],
			rs = b[tr + 7],
			count = uint(tr + 8, 8),
			top = uint(tr + 16, 8),
			table = uint(tr + 24, 8);
		if (count > 20000 || !count || top >= count || table + count * os > tr)
			throw Error("Invalid binary plist table.");
		let visited = 0;
		const active = new Set();
		function obj(id, depth = 0) {
			if (
				id >= count ||
				depth > 64 ||
				++visited > 40000 ||
				active.has(id)
			)
				throw Error("Invalid plist graph.");
			active.add(id);
			try {
				let at = uint(table + id * os, os);
				if (at < 8 || at >= table)
					throw Error("Invalid object offset.");
				const tag = b[at++],
					kind = tag >> 4;
				let len = tag & 15;
				if (len === 15 && [4, 5, 6, 10, 13].includes(kind)) {
					const marker = b[at++];
					if (marker >> 4 !== 1) throw Error("Invalid length.");
					len = uint(at, 2 ** (marker & 15));
					at += 2 ** (marker & 15);
				}
				if (len > 20000 && kind !== 4 && kind !== 5 && kind !== 6)
					throw Error("Plist collection too large.");
				const bound = (n) => {
					if (at + n > table) throw Error("Truncated object.");
				};
				switch (kind) {
					case 0:
						return len === 9 ? true : len === 8 ? false : null;
					case 1:
						return uint(at, 2 ** len);
					case 2:
						bound(2 ** len);
						return len === 2
							? view.getFloat32(at)
							: len === 3
								? view.getFloat64(at)
								: null;
					case 3:
						bound(8);
						return new Date(
							(view.getFloat64(at) + 978307200) * 1000,
						).toISOString();
					case 4:
						bound(len);
						return `[${len} bytes]`;
					case 5:
						bound(len);
						return new TextDecoder().decode(
							b.subarray(at, at + len),
						);
					case 6: {
						bound(len * 2);
						let s = "";
						for (let i = 0; i < len; i++)
							s += String.fromCharCode(
								view.getUint16(at + i * 2),
							);
						return s;
					}
					case 10:
						bound(len * rs);
						return Array.from({ length: len }, (_, i) =>
							obj(uint(at + i * rs, rs), depth + 1),
						);
					case 13: {
						bound(len * rs * 2);
						const out = Object.create(null);
						for (let i = 0; i < len; i++)
							out[String(obj(uint(at + i * rs, rs), depth + 1))] =
								obj(uint(at + (len + i) * rs, rs), depth + 1);
						return out;
					}
					default:
						throw Error("Unsupported binary plist object.");
				}
			} finally {
				active.delete(id);
			}
		}
		return obj(top);
	}
	window.SofuTools = { parsePlist, save, xml };
	let profileGeneration = 0,
		ipaGeneration = 0,
		activeIPAReader = null;
	if ($("profile-file"))
		$("profile-file").addEventListener("change", async () => {
			const generation = ++profileGeneration;
			try {
				const f = $("profile-file").files[0];
				if (!f) return;
				if (f.size > 5 * 1048576)
					throw Error("Choose a profile under 5 MB.");
				const p = parsePlist(await f.arrayBuffer());
				const summary = {
					Name: p.Name,
					UUID: p.UUID,
					TeamName: p.TeamName,
					ExpirationDate: p.ExpirationDate,
					ProvisionedDevices: p.ProvisionedDevices || [],
					ProvisionsAllDevices: p.ProvisionsAllDevices === true,
					Entitlements: p.Entitlements || {},
				};
				if (generation === profileGeneration)
					say("profile-output", JSON.stringify(summary, null, 2));
			} catch (e) {
				if (generation === profileGeneration)
					say("profile-output", e.message);
			}
		});
	if ($("dns-form"))
		$("dns-form").addEventListener("submit", (e) => {
			e.preventDefault();
			try {
				const endpoint = P.httpsURL($("dns-url").value);
				if (!endpoint)
					throw Error(
						"Enter an HTTPS resolver URL without credentials.",
					);
				const domains = [
					...new Set(
						$("dns-domains-input")
							.value.split(/[\s,]+/)
							.filter(Boolean),
					),
				];
				if (
					domains.length > 100 ||
					domains.some(
						(d) =>
							d.length > 253 ||
							d.split(".").some((label) => label.length > 63) ||
							!/^(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,}$/i.test(
								d,
							),
					)
				)
					throw Error("Enter up to 100 valid domain names.");
				if (!domains.length)
					throw Error(
						"Add at least one domain; this builder does not create device-wide DNS.",
					);
				const id = crypto.randomUUID(),
					inner = crypto.randomUUID();
				const text = `<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd"><plist version="1.0"><dict><key>PayloadType</key><string>Configuration</string><key>PayloadVersion</key><integer>1</integer><key>PayloadIdentifier</key><string>com.sofutest.dns.${id}</string><key>PayloadUUID</key><string>${id}</string><key>PayloadDisplayName</key><string>SofuTest DNS</string><key>PayloadRemovalDisallowed</key><false/><key>PayloadContent</key><array><dict><key>PayloadType</key><string>com.apple.dnsSettings.managed</string><key>PayloadVersion</key><integer>1</integer><key>PayloadIdentifier</key><string>com.sofutest.dns.${inner}</string><key>PayloadUUID</key><string>${inner}</string><key>PayloadDisplayName</key><string>SofuTest DNS</string><key>DNSSettings</key><dict><key>DNSProtocol</key><string>HTTPS</string><key>ServerURL</key><string>${xml(endpoint.href)}</string><key>SupplementalMatchDomains</key><array>${domains.map((d) => `<string>${xml(d.toLowerCase())}</string>`).join("")}</array></dict></dict></array></dict></plist>`;
				save(
					"SofuTest-DNS.mobileconfig",
					text,
					"application/x-apple-aspen-config",
				);
				say(
					"dns-result",
					"Profile ready. Review it in Settings before installation.",
				);
			} catch (err) {
				say("dns-result", err.message);
			}
		});
	if ($("repo-form"))
		$("repo-form").addEventListener("submit", (e) => {
			e.preventDefault();
			try {
				const url = P.httpsURL($("repo-download").value),
					icon = P.httpsURL($("repo-icon").value);
				if (!url || !icon)
					throw Error(
						"Use HTTPS download and icon URLs without credentials.",
					);
				const repo = {
					name: $("repo-name").value.trim(),
					identifier: "com.sofutest.source." + crypto.randomUUID(),
					apps: [
						{
							name: $("repo-app").value.trim(),
							bundleIdentifier: $("repo-bundle").value.trim(),
							developerName: $("repo-author").value.trim(),
							iconURL: icon.href,
							versions: [
								{
									version: $("repo-version").value.trim(),
									date: new Date().toISOString(),
									downloadURL: url.href,
								},
							],
						},
					],
				};
				if (
					![
						repo.name,
						repo.apps[0].name,
						repo.apps[0].developerName,
						repo.apps[0].versions[0].version,
					].every(Boolean)
				)
					throw Error("Names and version cannot be blank.");
				if (
					!/^[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$/.test(
						repo.apps[0].bundleIdentifier,
					)
				)
					throw Error("Enter a valid bundle identifier.");
				const text = JSON.stringify(repo, null, 2);
				say("repo-output", text);
				save("apps.json", text, "application/json");
			} catch (err) {
				say("repo-output", err.message);
			}
		});
	if ($("ipa-file"))
		$("ipa-file").addEventListener("change", async () => {
			const generation = ++ipaGeneration;
			await activeIPAReader?.cancel().catch(() => {});
			const f = $("ipa-file").files[0];
			if (!f) return;
			say("ipa-output", "Reading IPA metadata…");
			let reader;
			try {
				if (f.size > 64 * 1048576)
					throw Error(
						"Choose an IPA under 64 MB for browser inspection.",
					);
				let found = null,
					entries = 0,
					fail = null;
				const unzip = new fflate.Unzip((file) => {
					if (++entries > 20000) {
						fail = Error("Archive has too many entries.");
						return;
					}
					if (!/^Payload\/[^/]+\.app\/Info\.plist$/.test(file.name))
						return;
					if (found) {
						fail = Error("Multiple app metadata files found.");
						return;
					}
					if (file.originalSize > 2 * 1048576) {
						fail = Error("App metadata exceeds 2 MB.");
						return;
					}
					let size = 0,
						chunks = [];
					found = {};
					file.ondata = (err, data, final) => {
						if (err) {
							fail = err;
							return;
						}
						size += data.length;
						if (size > 2 * 1048576) {
							file.terminate();
							fail = Error("Metadata exceeds 2 MB.");
							return;
						}
						chunks.push(data);
						if (final) {
							const all = new Uint8Array(size);
							let pos = 0;
							for (const chunk of chunks) {
								all.set(chunk, pos);
								pos += chunk.length;
							}
							found = parsePlist(all);
						}
					};
					file.start();
				});
				unzip.register(fflate.UnzipInflate);
				reader = f.stream().getReader();
				activeIPAReader = reader;
				while (true) {
					const { done, value } = await reader.read();
					if (generation !== ipaGeneration) return;
					unzip.push(value || new Uint8Array(), done);
					if (fail) throw fail;
					if (done) break;
				}
				if (!found || !found.CFBundleIdentifier)
					throw Error("No readable app Info.plist found.");
				const report = {
					name: found.CFBundleDisplayName || found.CFBundleName,
					bundleIdentifier: found.CFBundleIdentifier,
					version: found.CFBundleShortVersionString,
					minimumOS: found.MinimumOSVersion,
					urlTypes: found.CFBundleURLTypes || [],
					privacy: Object.fromEntries(
						Object.entries(found).filter(([k]) =>
							/^NS.*UsageDescription$/.test(k),
						),
					),
				};
				if (generation === ipaGeneration)
					say("ipa-output", JSON.stringify(report, null, 2));
			} catch (err) {
				if (generation === ipaGeneration)
					say("ipa-output", err.message);
			} finally {
				await reader?.cancel().catch(() => {});
			}
		});
})();

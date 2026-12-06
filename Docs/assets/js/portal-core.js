/* SofuTest portal helpers. No credentials or private signing material belong here. */
(function (root) {
	"use strict";
	function httpsURL(value) {
		try {
			const url = new URL(value);
			return url.protocol === "https:" && !url.username && !url.password
				? url
				: null;
		} catch {
			return null;
		}
	}
	function releaseAsset(value) {
		const url = httpsURL(value);
		return (
			!!url &&
			url.hostname === "github.com" &&
			url.pathname.startsWith("/iyanmahbub/SofuTest/releases/download/")
		);
	}
	function health(data, now = Date.now()) {
		const report =
			data && typeof data.ocsp === "object" && data.ocsp !== null
				? data.ocsp
				: {};
		const checked = Date.parse(report.checkedAt);
		const next = report.nextUpdate
			? Date.parse(report.nextUpdate)
			: checked + 6 * 3600000;
		const fresh =
			Number.isFinite(checked) &&
			Number.isFinite(next) &&
			checked <= now + 300000 &&
			checked <= now &&
			now - checked <= 6 * 3600000 &&
			next > now;
		if (
			!report.signatureVerified ||
			report.signatureVerified !== true ||
			!fresh
		) {
			return {
				state: "unknown",
				label: report.checkedAt ? "Stale / unverified" : "Unknown",
				detail: "No fresh, signature-verified OCSP report is published. This page does not run an OCSP check.",
			};
		}
		if (!["valid", "revoked"].includes(report.status))
			return {
				state: "unknown",
				label: "Unknown",
				detail: "The report does not establish certificate validity.",
			};
		return {
			state: report.status,
			label:
				report.status === "valid"
					? "Reported valid"
					: "Reported revoked",
			detail: `Report checked ${new Date(checked).toLocaleString()}. This is publisher-reported health, not an independent check by this browser.`,
		};
	}
	function manifestMetadata(xml) {
		const document = new DOMParser().parseFromString(
			xml,
			"application/xml",
		);
		if (document.querySelector("parsererror"))
			throw new Error("Invalid OTA manifest");
		const values = {};
		document.querySelectorAll("key").forEach((key) => {
			if (key.nextElementSibling?.tagName === "string")
				values[key.textContent] = key.nextElementSibling.textContent;
		});
		return {
			identifier: values["bundle-identifier"],
			version: values["bundle-version"],
			url: values.url,
		};
	}
	function otaReadiness(release, metadata, feed) {
		const asset = (
			Array.isArray(release?.assets) ? release.assets : []
		).find(
			(item) =>
				item.name === "SofuTest-Signed.ipa" &&
				releaseAsset(item.browser_download_url),
		);
		if (!asset)
			return "No SofuTest-Signed.ipa asset is available in the latest release. Use Computer Install or check Releases.";
		if (health(feed).state !== "valid")
			return "A signed asset exists, but there is no fresh verified certificate report. Direct install is not offered as ready.";
		const ota = feed?.ota;
		if (
			!ota ||
			ota.metadataVerified !== true ||
			ota.releaseTag !== release.tag_name ||
			ota.bundleIdentifier !== metadata.identifier ||
			String(ota.bundleVersion) !== metadata.version
		)
			return "The signed package identity/version has not been verified against this manifest. Use the release download until matching metadata is published.";
		const expected =
			"https://github.com/iyanmahbub/SofuTest/releases/latest/download/SofuTest-Signed.ipa";
		if (
			metadata.url !== expected &&
			metadata.url !== asset.browser_download_url
		)
			return "The manifest does not point to the matching signed release asset.";
		return null;
	}
	async function request(url, type = "json") {
		const controller = new AbortController();
		const timeout = setTimeout(() => controller.abort(), 12000);
		try {
			const response = await fetch(url, {
				signal: controller.signal,
				cache: "no-cache",
				credentials: "omit",
				referrerPolicy: "no-referrer",
			});
			if (!response.ok) {
				const error = new Error(`HTTP ${response.status}`);
				error.status = response.status;
				throw error;
			}
			return await (type === "text" ? response.text() : response.json());
		} finally {
			clearTimeout(timeout);
		}
	}
	async function copy(text) {
		if (navigator.clipboard?.writeText) {
			try {
				await navigator.clipboard.writeText(text);
				return true;
			} catch {}
		}
		const field = document.createElement("textarea");
		field.value = text;
		field.readOnly = true;
		field.style.position = "fixed";
		field.style.top = "0";
		field.style.left = "-9999px";
		const focused = document.activeElement;
		document.body.append(field);
		field.select();
		let success = false;
		try {
			success = document.execCommand("copy");
		} catch {
		} finally {
			field.remove();
			focused?.focus?.();
		}
		return success;
	}
	const api = {
		httpsURL,
		releaseAsset,
		health,
		manifestMetadata,
		otaReadiness,
		request,
		copy,
	};
	root.SofuPortal = api;
	if (typeof module !== "undefined") module.exports = api;
})(typeof window !== "undefined" ? window : globalThis);

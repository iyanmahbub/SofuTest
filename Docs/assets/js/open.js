"use strict";
(() => {
	const raw = new URLSearchParams(location.search).get("url");
	const target = raw && window.SofuPortal.httpsURL(raw);
	const status = document.getElementById("relay-status");
	const button = document.getElementById("open-btn");
	if (target) {
		button.href = `sofutest://install?url=${encodeURIComponent(target.href)}`;
		button.removeAttribute("aria-disabled");
		status.textContent =
			"Tap below to send this IPA to your iPhone workspace.";
		const label = document.getElementById("relay-target");
		label.hidden = false;
		label.textContent = target.href;
	} else {
		status.textContent = raw
			? "This link needs a valid HTTPS download URL."
			: "Open your workspace to import an IPA.";
		if (!raw) {
			button.href = "sofutest://";
			button.removeAttribute("aria-disabled");
		}
	}
})();

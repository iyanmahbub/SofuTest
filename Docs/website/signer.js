"use strict";
(() => {
	const P = window.SofuPortal;
	let handoff = "";
	document
		.getElementById("handoff-form")
		.addEventListener("submit", (event) => {
			event.preventDefault();
			const target = P.httpsURL(
				document.getElementById("ipa-url").value.trim(),
			);
			const result = document.getElementById("handoff-result");
			result.hidden = false;
			const button = document.getElementById("handoff-open");
			if (!target) {
				document.getElementById("handoff-status").textContent =
					"Enter an HTTPS link without credentials.";
				button.removeAttribute("href");
				button.setAttribute("aria-disabled", "true");
				document.getElementById("copy-handoff").hidden = true;
				return;
			}
			handoff = new URL("./open.html", location.href);
			handoff.searchParams.set("url", target.href);
			document.getElementById("handoff-status").textContent =
				"Ready. SofuTest will open the download for signing.";
			button.href = `sofutest://install?url=${encodeURIComponent(target.href)}`;
			button.removeAttribute("aria-disabled");
			document.getElementById("copy-handoff").hidden = false;
		});
	document.getElementById("ipa-url").addEventListener("input", () => {
		document.getElementById("handoff-result").hidden = true;
	});
	document
		.getElementById("copy-handoff")
		.addEventListener("click", async () => {
			if (handoff)
				window.SofuNotify(
					(await P.copy(handoff.href))
						? "Handoff link copied."
						: "Copy is unavailable in this browser.",
				);
		});
})();

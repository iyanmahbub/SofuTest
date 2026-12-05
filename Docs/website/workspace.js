"use strict";
(() => {
	const checks = [...document.querySelectorAll("[data-check]")];
	const key = "sofutest-workspace-checks-v2";
	function progress() {
		document.getElementById("checklist-progress").textContent =
			`${checks.filter((c) => c.checked).length} of 5 steps complete`;
	}
	try {
		const saved = JSON.parse(localStorage.getItem(key) || "{}");
		checks.forEach((c) => {
			c.checked = saved[c.dataset.check] === true;
		});
	} catch {}
	checks.forEach((c) =>
		c.addEventListener("change", () => {
			progress();
			try {
				localStorage.setItem(
					key,
					JSON.stringify(
						Object.fromEntries(
							checks.map((c) => [c.dataset.check, c.checked]),
						),
					),
				);
			} catch {}
		}),
	);
	document.getElementById("reset-checklist").addEventListener("click", () => {
		checks.forEach((c) => {
			c.checked = false;
		});
		try {
			localStorage.removeItem(key);
		} catch {}
		progress();
	});
	progress();
	const link = document.getElementById("handoff-open");
	document.getElementById("handoff-form").addEventListener("input", () => {
		link.hidden = true;
		link.removeAttribute("href");
	});
	document
		.getElementById("handoff-form")
		.addEventListener("submit", (event) => {
			event.preventDefault();
			const target = window.SofuPortal.httpsURL(
				document.getElementById("handoff-url").value.trim(),
			);
			const message = document.getElementById("handoff-message");
			if (!target) {
				message.textContent =
					"Enter an HTTPS link without credentials.";
				link.hidden = true;
				link.removeAttribute("href");
				return;
			}
			const action =
				document.getElementById("handoff-type").value === "source"
					? "source"
					: "install";
			link.href = `sofutest://${action}?url=${encodeURIComponent(target.href)}`;
			link.hidden = false;
			message.textContent =
				"Your link is ready. Tap below to continue in SofuTest.";
		});
})();

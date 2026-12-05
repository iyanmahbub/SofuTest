"use strict";
(() => {
	const dialog = document.getElementById("shortcut-dialog");
	if (!dialog) return;
	const recipes = {
		refresh: {
			title: "Background 7-Day Auto-Refresh",
			steps: [
				"Create a weekly reminder to review signing expiry.",
				"In Shortcuts, add a URL action with sofutest://refresh, followed by Open URLs.",
				"Use a Time of Day personal automation to run the shortcut. This checks source updates; it does not renew signing profiles.",
			],
			command: "sofutest://refresh",
		},
		quick: {
			title: "1-Tap Quick Sign IPA",
			steps: [
				"Paste a direct HTTPS IPA link below and copy the action URL.",
				"In Shortcuts, add URL and Open URLs actions. Paste the copied URL.",
				"Name it SofuTest. Run it, then complete signing inside the app.",
			],
			input: "url",
		},
		share: {
			title: "Share Sheet IPA Import",
			steps: [
				"Create a shortcut and enable Show in Share Sheet. Accept URLs.",
				"Add URL Encode for Shortcut Input, then Text: sofutest://install?url= followed by the encoded input. Finish with Open URLs.",
				"For a local IPA, use Files → Share → SofuTest, or import it in Library.",
			],
			command: "sofutest://install?url=",
		},
		jit: {
			title: "Launch with JIT",
			steps: [
				"JIT needs a compatible running app, signing identity, pairing and debugger transport.",
				"No native debugger adapter is linked in this build. This request will not enable JIT.",
				"A bundle-ID URL only opens the app’s confirmation flow. It does not launch or debug a process by itself.",
			],
			input: "bundle",
		},
	};
	let current = "quick",
		opener;
	const input = document.getElementById("shortcut-input");
	const action = document.getElementById("shortcut-action");
	const feedback = document.getElementById("shortcut-feedback");
	function command(value) {
		document.getElementById("shortcut-command").textContent = value;
		action.hidden = false;
	}
	document.querySelectorAll("[data-shortcut]").forEach((button) =>
		button.addEventListener("click", () => {
			current = button.dataset.shortcut;
			document.getElementById("copy-shortcut-action").textContent =
				current === "share"
					? "Copy URL prefix ↗"
					: "Copy action URL ↗";
			const recipe = recipes[current];
			if (!recipe) return;
			opener = button;
			document.getElementById("shortcut-title").textContent =
				recipe.title;
			const steps = document.getElementById("shortcut-steps");
			steps.replaceChildren();
			recipe.steps.forEach((text) => {
				const li = document.createElement("li");
				li.textContent = text;
				steps.append(li);
			});
			document.getElementById("shortcut-form").hidden = !recipe.input;
			input.type = recipe.input === "bundle" ? "text" : "url";
			input.required = !!recipe.input;
			input.value = "";
			input.placeholder =
				recipe.input === "bundle"
					? "com.example.app"
					: "https://example.com/app.ipa";
			document.getElementById("shortcut-input-label").textContent =
				recipe.input === "bundle"
					? "Target bundle identifier"
					: "IPA download URL";
			action.hidden = true;
			feedback.textContent = "";
			if (recipe.command) command(recipe.command);
			document.getElementById("create-shortcut").href =
				"shortcuts://create-shortcut?name=" +
				encodeURIComponent("SofuTest");
			if (dialog.showModal) dialog.showModal();
			else dialog.setAttribute("open", "");
			window.SofuLanguage?.translate(dialog);
		}),
	);
	function close() {
		if (dialog.close) dialog.close();
		else dialog.removeAttribute("open");
		opener?.focus();
	}
	document.getElementById("close-shortcut").addEventListener("click", close);
	dialog.addEventListener("close", () => opener?.focus());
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
	input.addEventListener("input", () => {
		action.hidden = true;
		feedback.textContent = "";
	});
	document
		.getElementById("shortcut-form")
		.addEventListener("submit", (event) => {
			event.preventDefault();
			const value = input.value.trim();
			if (current === "jit") {
				if (
					value.length > 255 ||
					!/^[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$/.test(value)
				) {
					feedback.textContent = "Enter a valid bundle identifier.";
					window.SofuLanguage?.translate(dialog);
					return;
				}
				command("sofutest://jit?bundleID=" + encodeURIComponent(value));
			} else {
				const url = window.SofuPortal.httpsURL(value);
				if (!url) {
					feedback.textContent =
						"Enter an HTTPS link without credentials.";
					window.SofuLanguage?.translate(dialog);
					return;
				}
				command(
					"sofutest://install?url=" + encodeURIComponent(url.href),
				);
			}
			feedback.textContent =
				"Action ready. Add it to URL → Open URLs in Shortcuts.";
			window.SofuLanguage?.translate(dialog);
		});
	document
		.getElementById("copy-shortcut-action")
		.addEventListener("click", async () => {
			const copied = await window.SofuPortal.copy(
				document.getElementById("shortcut-command").textContent,
			);
			window.SofuNotify(
				copied
					? "Action URL copied."
					: "Copy is unavailable in this browser.",
			);
		});
})();

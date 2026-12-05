const { chromium } = require("playwright"),
	assert = require("assert");
(async () => {
	const b = await chromium.launch({
		executablePath: process.env.SOFUTEST_BROWSER_EXECUTABLE,
		args: JSON.parse(process.env.SOFUTEST_CHROMIUM_ARGS || "[]"),
	});
	try {
		const p = await b.newPage(),
			errors = [];
		p.on("pageerror", (e) => errors.push(e.message));
		await p.route("https://**", (r) => r.abort());
		await p.route("**/app-repo.json", (r) =>
			r.fulfill({
				json: {
					apps: [
						{
							name: "Delta",
							category: "Emulators",
							downloadURL: "https://example.com/delta.ipa",
						},
						{
							name: "PPSSPP",
							category: "Emulators",
							downloadURL: "https://example.com/ppsspp.ipa",
						},
						{
							name: "Calculator",
							category: "Utilities",
							downloadURL: "https://example.com/calc.ipa",
						},
					],
				},
			}),
		);
		await p.goto(process.env.SOFUTEST_BASE_URL || "http://127.0.0.1:4174/");
		await p.waitForSelector(".store-header-actions");
		await p.waitForSelector(".app-card");
		await p.click('[data-category="emulators"]');
		assert.equal(await p.locator(".app-card").count(), 2);
		await p.fill("#app-search", "PPSSPP");
		assert.equal(await p.locator(".app-card").count(), 1);
		await p.locator(".get-button").first().click();
		assert(await p.locator("#store-install-sheet").isVisible());
		await p.click("#store-cancel");
		await p.fill("#app-search", "");
		await p.click('[data-category="all"]');
		for (const width of [320, 375, 768, 1024, 1440]) {
			await p.setViewportSize({ width, height: 1000 });
			assert.equal(await p.locator(".nav button").count(), 2);
			assert.equal(
				await p.locator(".nav .brand").innerText(),
				"SufoStore",
			);
			assert(
				await p.evaluate(
					() => document.documentElement.scrollWidth <= innerWidth,
				),
			);
			await p.click(
				'.store-header-actions [aria-label="Store settings"]',
			);
			for (const lang of ["en", "bn", "es", "ar", "ja", "fr"]) {
				await p.selectOption("#portal-language", lang);
				assert(
					await p.evaluate(
						() =>
							document.documentElement.scrollWidth <= innerWidth,
					),
				);
			}
			await p.selectOption("#portal-language", "en");
			await p.keyboard.press("Escape");
			await p.click("#guided-install");
			assert(await p.locator("#store-install-sheet").isVisible());
			for (const track of ["local", "bootstrap", "certificate"]) {
				await p.click("[data-store-track=" + track + "]");
				assert.equal(
					await p
						.locator("#store-install-progress")
						.getAttribute("value"),
					"0",
				);
				if (track !== "certificate") {
					for (const expected of [25, 55, 80, 100]) {
						await p.click("#store-confirm-step");
						assert.equal(
							await p
								.locator("#store-install-progress")
								.getAttribute("value"),
							String(expected),
						);
					}
					assert(
						(
							await p.locator("#store-install-status").innerText()
						).includes("not installation"),
					);
				} else
					assert(
						await p.locator("#store-certificate-open").isVisible(),
					);
				assert(
					await p
						.locator("#store-install-sheet")
						.evaluate((e) => e.scrollWidth <= e.clientWidth),
				);
			}
			await p.click("#store-cancel");
			assert(!(await p.locator("#store-install-sheet").isVisible()));
		}
		assert.equal(await p.locator(".store-trust article").count(), 3);
		await p.keyboard.press("/");
		assert(await p.locator("#quick-dialog").isVisible());
		assert.deepEqual(errors, []);
		console.log(
			"PASS: two-button SufoStore header, settings-only languages, six-language 320–1440px layouts, three-track sheet, acknowledged progress, Cancel, trust strip and quick search.",
		);
	} finally {
		await b.close();
	}
})().catch((e) => {
	console.error(e);
	process.exit(1);
});

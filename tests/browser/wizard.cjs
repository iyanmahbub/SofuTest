const { chromium } = require("playwright"),
	assert = require("assert");
(async () => {
	const browser = await chromium.launch({
		headless: true,
		args: JSON.parse(process.env.SOFUTEST_CHROMIUM_ARGS || "[]"),
		executablePath: process.env.SOFUTEST_BROWSER_EXECUTABLE || undefined,
	});
	const p = await browser.newPage({
			viewport: { width: 1440, height: 1100 },
		}),
		errors = [];
	p.on("pageerror", (e) => errors.push(e.message));
	await p.route("https://**", (r) => r.abort());
	await p.goto(process.env.SOFUTEST_BASE_URL || "http://127.0.0.1:4174/");
	await p.waitForSelector(".tour-scene");
	await p.waitForSelector(".store-header-actions");
	await p
		.locator("#guided-install")
		.evaluate((e) => (e.dataset.advanced = "true"));
	for (const lang of ["en", "bn", "es", "ar", "ja", "fr"]) {
		await p.locator("#portal-language").evaluate((e, v) => {
			e.value = v;
			e.dispatchEvent(new Event("change", { bubbles: true }));
		}, lang);
		for (const width of [320, 1440]) {
			await p.setViewportSize({ width, height: 1000 });
			await p.locator("#guided-install").click();
			assert(await p.locator("#install-wizard").isVisible());
			assert.equal(
				await p.locator("#wizard-preview-slot #hero-device").count(),
				1,
			);
			for (const track of ["phone", "companion"]) {
				await p.locator(`[data-wizard-track=${track}]`).click();
				for (let i = 0; i < 7; i++) {
					await p.locator("#wizard-steps button").nth(i).click();
					assert.equal(
						await p.locator("#wizard-counter").innerText(),
						`${i + 1} / 7`,
					);
					assert(
						await p.evaluate(
							() =>
								document.documentElement.scrollWidth <=
								innerWidth,
						),
					);
					assert(
						await p
							.locator("#install-wizard")
							.evaluate((e) => e.scrollWidth <= e.clientWidth),
					);
					if (i === 4) {
						assert.equal(
							await p
								.locator("#wizard-verifier-slot #hash-file")
								.count(),
							1,
						);
						await p
							.locator("#wizard-verifier")
							.evaluate((e) => (e.open = true));
					}
					if (i === 5)
						assert.equal(
							await p
								.locator("#wizard-handoff")
								.getAttribute("href"),
							null,
						);
				}
			}
			await p.keyboard.press("Escape");
			await p.waitForSelector(".hero-stage #hero-device");
			assert.equal(
				await p.locator(".hero-stage #hero-device").count(),
				1,
			);
			assert.equal(
				await p.locator(".landing-drawer #hash-file").count(),
				1,
			);
			assert.equal(
				await p
					.locator("#guided-install")
					.evaluate((e) => e === document.activeElement),
				true,
			);
		}
	}
	await p.locator("#portal-language").evaluate((e, v) => {
		e.value = v;
		e.dispatchEvent(new Event("change", { bubbles: true }));
	}, "en");
	await p.setViewportSize({ width: 1440, height: 1100 });
	await p.locator("#guided-install").click();
	await p.locator("#wizard-channel").selectOption("dev");
	assert.equal(
		await p.locator("[data-channel=dev]").getAttribute("aria-pressed"),
		"true",
	);
	await p.locator("#wizard-steps button").nth(2).click();
	await p.keyboard.press("Escape");
	assert.deepEqual(errors, []);
	assert.equal(await p.locator("[data-app-icon] img").count(), 3);
	for (const image of await p.locator("[data-app-icon] img").all()) {
		assert(await image.evaluate((e) => e.complete && e.naturalWidth > 0));
	}
	console.log(
		"PASS: wizard tracks/steps in six languages at 320–1440px, channel sync, fail-closed handoff, Escape/focus, hardware/verifier restoration, original companion icons.",
	);
	await browser.close();
})().catch((e) => {
	console.error(e);
	process.exit(1);
});

const { chromium } = require("playwright"),
	assert = require("assert");
(async () => {
	const browser = await chromium.launch({
		headless: true,
		args: JSON.parse(process.env.SOFUTEST_CHROMIUM_ARGS || "[]"),
		executablePath: process.env.SOFUTEST_BROWSER_EXECUTABLE || undefined,
	});
	const p = await browser.newPage();
	await p.addInitScript(() => {
		window.handoffs = [];
		const click = HTMLAnchorElement.prototype.click;
		HTMLAnchorElement.prototype.click = function () {
			if (/^(sufostore|itms-services):/.test(this.href)) {
				handoffs.push(this.href);
				return;
			}
			return click.call(this);
		};
		document.addEventListener(
			"click",
			(e) => {
				const a = e.target.closest("a");
				if (a && /^(sufostore|itms-services):/.test(a.href)) {
					e.preventDefault();
					handoffs.push(a.href);
				}
			},
			true,
		);
	});
	await p.route("https://**", (r) => r.abort());
	const url =
		"https://github.com/iyanmahbub/SofuTest/releases/download/v4.4.0/SofuTest.ipa";
	await p.route("**/app-repo.json", (r) =>
		r.fulfill({
			json: {
				apps: [
					{
						name: "SofuTest",
						bundleIdentifier: "ryuk2.anoxclan.com",
						version: "4.4.0",
						downloadURL: url,
					},
				],
			},
		}),
	);
	await p.goto(process.env.SOFUTEST_BASE_URL || "http://127.0.0.1:4174/");
	await p.waitForFunction(() => SofuReleaseSelection().release);
	await p.waitForSelector(".store-header-actions");
	await p
		.locator("#guided-install")
		.evaluate((e) => (e.dataset.advanced = "true"));
	await p.locator("#guided-install").click();
	assert.equal(
		(await p.evaluate(() => handoffs))[0],
		require("../../Docs/website/site-config.json").scheme +
			"install?url=" +
			encodeURIComponent(url),
	);
	await p.locator("#wizard-steps button").nth(5).click();
	assert.equal(
		await p.locator("#wizard-handoff").getAttribute("href"),
		require("../../Docs/website/site-config.json").scheme +
			"install?url=" +
			encodeURIComponent(url),
	);
	await p.locator("#wizard-channel").selectOption("nightly");
	assert.equal(await p.locator("#wizard-handoff").getAttribute("href"), null);
	await p.keyboard.press("Escape");
	await p.waitForSelector(".hero-stage #hero-device");
	await p.locator("[data-channel=stable]").click();
	const ota = await p.locator("#ota-install").evaluate((a) => {
		a.href = a.dataset.otaUrl;
		a.removeAttribute("aria-disabled");
		return a.href;
	});
	await p.waitForSelector(".store-header-actions");
	await p
		.locator("#guided-install")
		.evaluate((e) => (e.dataset.advanced = "true"));
	await p.locator("#guided-install").click();
	assert.equal((await p.evaluate(() => handoffs)).at(-1), ota);
	await p.locator("#wizard-steps button").nth(2).click();
	await p.locator("#wizard-verifier").evaluate((e) => (e.open = true));
	await p.locator("#hash-file").setInputFiles({
		name: "test.ipa",
		mimeType: "application/octet-stream",
		buffer: Buffer.from("abc"),
	});
	await p.waitForFunction(
		() => document.querySelector("#hash-result").textContent.length === 64,
	);
	await p.locator("#wizard-close").click();
	await p.waitForSelector(".hero-stage #hero-device");
	assert.equal(
		await p.locator("#hash-result").textContent(),
		"ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
	);
	console.log(
		"PASS real native handoff request, stable-only gated OTA, unavailable-channel rejection and verifier-state restoration.",
	);
	await browser.close();
})().catch((e) => {
	console.error(e);
	process.exit(1);
});

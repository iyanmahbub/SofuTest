const { chromium } = require("playwright");
const assert = require("assert");
const path = require("path");
const entries = require(
	path.resolve(__dirname, "../../Docs/assets/app-icons/sources.json"),
).icons;
(async () => {
	const browser = await chromium.launch({
		headless: true,
		args: JSON.parse(process.env.SOFUTEST_CHROMIUM_ARGS || "[]"),
		executablePath: process.env.SOFUTEST_BROWSER_EXECUTABLE || undefined,
	});
	const page = await browser.newPage({
		viewport: { width: 1440, height: 1000 },
	});
	const errors = [];
	page.on("pageerror", (error) => errors.push(error.message));
	await page.route("https://**", (route) => route.abort());
	const hidden = require("../../Docs/website/site-config.json").hiddenCatalogNames.map((name) => name.toLowerCase());
    const unique = [...new Set(entries.map((entry) => entry.name))].filter((name) => !hidden.includes(name.toLowerCase()));
	await page.route("**/app-repo.json", (route) =>
		route.fulfill({
			json: {
				apps: unique.map((name) => ({
					name,
					iconURL: "https://unavailable.example/icon.png",
					downloadURL: "https://example.com/app.ipa",
				})),
			},
		}),
	);
	await page.goto(process.env.SOFUTEST_BASE_URL || "http://127.0.0.1:4174/");
	await page.waitForSelector(".app-card");
	while (await page.locator("#show-more").isVisible())
		await page.locator("#show-more").click();
	await page
		.locator(".app-card img")
		.evaluateAll((images) =>
			images.forEach((image) => (image.loading = "eager")),
		);
	await page.waitForFunction(() =>
		[...document.querySelectorAll(".app-card img")].every(
			(image) => image.complete && image.naturalWidth > 0,
		),
	);
	assert.equal(await page.locator(".app-card img").count(), unique.length);
	assert.equal(await page.locator(".app-card .catalog-fallback").count(), 0);
	const generated = await page.evaluate(() => {
		const first = SofuIcons.monogram("<unsafe> 🦊"),
			second = SofuIcons.monogram("<unsafe> 🦊");
		return {
			stable: first.outerHTML === second.outerHTML,
			text: first.querySelector("text").textContent,
			scripts: first.querySelectorAll("script").length,
		};
	});
	assert.equal(generated.stable, true);
	assert.equal(generated.scripts, 0);
	assert.equal(generated.text, "UN");
	assert.deepEqual(errors, []);
	console.log(
		`PASS: ${unique.length} cached original catalog icons survive upstream failure; deterministic text-safe SVG monograms.`,
	);
	await browser.close();
})().catch((error) => {
	console.error(error);
	process.exit(1);
});

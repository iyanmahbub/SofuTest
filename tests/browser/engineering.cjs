const { chromium } = require("playwright"),
	assert = require("assert"),
	crypto = require("crypto");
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
	let uploads = 0;
	p.on("request", (r) => {
		if (r.method() !== "GET") uploads++;
	});
	await p.route("https://**", (r) => r.abort());
	await p.goto(process.env.SOFUTEST_BASE_URL || "http://127.0.0.1:4174/");
	await p.waitForSelector(".tour-scene");
	const over = [];
	for (const lang of ["en", "bn", "es", "ar", "ja", "fr"]) {
		await p.locator("#portal-language").evaluate((e, v) => {
			e.value = v;
			e.dispatchEvent(new Event("change", { bubbles: true }));
		}, lang);
		assert.equal(
			await p.locator("html").getAttribute("dir"),
			lang === "ar" ? "rtl" : "ltr",
		);
		const trustLabel = await p
			.locator(".trust-strip strong")
			.first()
			.innerText();
		assert.equal(
			trustLabel,
			{
				en: "Keys Stay Local",
				bn: "কী থাকে ডিভাইসেই",
				es: "Tus claves, en tu dispositivo",
				ar: "مفاتيحك تبقى على جهازك",
				ja: "鍵はデバイスの中に",
				fr: "Vos clés restent sur l’appareil",
			}[lang],
		);
		for (const tourWidth of [320, 1440]) {
			await p.setViewportSize({ width: tourWidth, height: 1000 });
			for (const mode of ["native", "terminal"]) {
				await p.locator(`button[data-tour-mode=${mode}]`).click();
				for (let i = 0; i < (mode === "native" ? 5 : 4); i++) {
					await p.locator(`[data-walkthrough="${i}"]`).click();
					await p.waitForTimeout(100);
					const a = await p.locator(".tour-scene").evaluate((e) => ({
						h: e.scrollHeight,
						max: e.parentElement.clientHeight,
					}));
					if (a.h > a.max)
						over.push({ lang, mode, i, tourWidth, ...a });
				}
			}
			const unobscured = await p
				.locator("#phone-content")
				.evaluate(
					(e) =>
						e.getBoundingClientRect().bottom <=
						document
							.querySelector(".preview-extras")
							.getBoundingClientRect().top,
				);
			assert(unobscured, "preview controls overlap content");
		}
		for (const width of [320, 390, 768, 1024, 1440]) {
			await p.setViewportSize({ width, height: 1000 });
			assert(
				await p.evaluate(
					() => document.documentElement.scrollWidth <= innerWidth,
				),
				`${lang} overflow ${width}`,
			);
		}
	}
	assert.deepEqual(over, [], "walkthrough content must fit");
	await p.locator("#portal-language").evaluate((e, v) => {
		e.value = v;
		e.dispatchEvent(new Event("change", { bubbles: true }));
	}, "en");
	await p.keyboard.press("/");
	assert(await p.locator("#quick-dialog").isVisible());
	await p.locator("#quick-input").fill("Customize");
	await p.keyboard.press("ArrowDown");
	await p.keyboard.press("Enter");
	assert.equal(
		await p.locator('[data-walkthrough="2"]').getAttribute("aria-pressed"),
		"true",
	);
	await p.keyboard.press("Control+k");
	await p.locator("#quick-input").fill("SHA-256");
	await p.locator("#quick-results a").first().click();
	assert(await p.locator("#hash-file").isVisible());
	const data = Buffer.from("local integrity fixture"),
		sha = crypto.createHash("sha256").update(data).digest("hex");
	await p.locator("#hash-file").setInputFiles({
		name: "test.ipa",
		mimeType: "application/octet-stream",
		buffer: data,
	});
	await p.waitForFunction(
		() => document.querySelector("#hash-result").textContent.length === 64,
	);
	assert.equal(await p.locator("#hash-result").textContent(), sha);
	await p.locator("#hash-expected").fill(sha.toUpperCase());
	assert((await p.locator("#hash-status").innerText()).startsWith("Match."));
	await p.locator("#hash-expected").fill("0".repeat(64));
	assert(
		(await p.locator("#hash-status").innerText()).startsWith("Mismatch."),
	);
	await p.locator("#hash-expected").fill("invalid");
	assert(
		(await p.locator("#hash-status").innerText()).startsWith(
			"Enter a valid",
		),
	);
	await p.locator("#hash-file").setInputFiles({
		name: "test.txt",
		mimeType: "text/plain",
		buffer: data,
	});
	assert.equal(await p.locator("#hash-result").innerText(), "");
	assert((await p.locator("#hash-status").innerText()).includes(".ipa"));
	await p.locator("#hash-drop").evaluate((element) => {
		const dataTransfer = new DataTransfer();
		dataTransfer.items.add(new File(["abc"], "drop.ipa"));
		element.dispatchEvent(
			new DragEvent("drop", {
				bubbles: true,
				cancelable: true,
				dataTransfer,
			}),
		);
	});
	const abc =
		"ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad";
	await p.waitForFunction(
		(hash) => document.querySelector("#hash-result").textContent === hash,
		abc,
	);
	await p.locator("#hash-expected").fill(abc);
	await p.locator("#portal-language").evaluate((e, v) => {
		e.value = v;
		e.dispatchEvent(new Event("change", { bubbles: true }));
	}, "fr");
	assert(
		(await p.locator("#hash-status").innerText()).startsWith(
			"Correspondance.",
		),
	);
	await p.locator("#portal-language").evaluate((e, v) => {
		e.value = v;
		e.dispatchEvent(new Event("change", { bubbles: true }));
	}, "en");
	await p.locator("#hash-file").setInputFiles({
		name: "empty.ipa",
		mimeType: "application/octet-stream",
		buffer: Buffer.alloc(0),
	});
	assert((await p.locator("#hash-status").innerText()).includes("non-empty"));
	await p.evaluate(() => {
		window.originalDigest = crypto.subtle.digest.bind(crypto.subtle);
		crypto.subtle.digest = async (...args) => {
			await new Promise((resolve) => setTimeout(resolve, 400));
			return window.originalDigest(...args);
		};
	});
	await p.locator("#hash-file").setInputFiles({
		name: "slow.ipa",
		mimeType: "application/octet-stream",
		buffer: data,
	});
	await p.locator("#hash-file").setInputFiles({
		name: "replacement.txt",
		mimeType: "text/plain",
		buffer: data,
	});
	await p.waitForTimeout(600);
	assert.equal(await p.locator("#hash-result").innerText(), "");
	assert((await p.locator("#hash-status").innerText()).includes(".ipa"));
	await p.evaluate(() => {
		crypto.subtle.digest = window.originalDigest;
		delete window.originalDigest;
	});
	assert.equal(uploads, 0);
	await p
		.locator('.store-header-actions [aria-label="Settings"]')
		.click();
	await p
		.locator("#customizer-panel button")
		.getByText("OLED True Dark", { exact: true })
		.click();
	assert.equal(await p.locator("html").getAttribute("data-theme"), "dark");
	await p.locator("#preferences-close").click();
	await p.locator("#portal-language").evaluate((e, v) => {
		e.value = v;
		e.dispatchEvent(new Event("change", { bubbles: true }));
	}, "ar");
	await p.reload();
	assert.equal(await p.locator("html").getAttribute("dir"), "rtl");
	await p.locator(".hardware-stage").scrollIntoViewIfNeeded();
	assert.deepEqual(errors, []);
	console.log(
		"PASS six-language layouts, RTL persistence, quick jumps, local SHA-256 match/mismatch/validation, zero uploads, OLED.",
	);
	await browser.close();
})().catch((e) => {
	console.error(e);
	process.exit(1);
});

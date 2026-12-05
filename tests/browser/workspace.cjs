/* Local fixtures are generated for each run; no signing material is committed. */
const { chromium } = require("playwright");
const assert = require("assert");
const fs = require("fs");
const os = require("os");
const path = require("path");
const { execFileSync } = require("child_process");
(async () => {
	const fixture = fs.mkdtempSync(path.join(os.tmpdir(), "sofu-workspace-"));
	const openssl = (...args) =>
		execFileSync("openssl", args, { cwd: fixture, stdio: "ignore" });
	openssl(
		"req",
		"-x509",
		"-newkey",
		"rsa:2048",
		"-nodes",
		"-keyout",
		"key.pem",
		"-out",
		"cert.pem",
		"-days",
		"2",
		"-subj",
		"/CN=Local Test/OU=TESTTEAM/O=Test",
	);
	openssl(
		"pkcs12",
		"-export",
		"-out",
		"identity.p12",
		"-inkey",
		"key.pem",
		"-in",
		"cert.pem",
		"-passout",
		"pass:test-password",
	);
	openssl("x509", "-in", "cert.pem", "-outform", "DER", "-out", "cert.der");
	execFileSync("python", [
		"-c",
		`import plistlib,zipfile,datetime,pathlib
p=pathlib.Path(${JSON.stringify(fixture)})
now=datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None)
profile={'Name':'Local Test','UUID':'fixture','TeamIdentifier':['TESTTEAM'],'CreationDate':now-datetime.timedelta(days=1),'ExpirationDate':now+datetime.timedelta(days=1),'DeveloperCertificates':[(p/'cert.der').read_bytes()],'Entitlements':{'application-identifier':'TESTTEAM.ryuk2.anoxclan.com'},'ProvisionedDevices':['fixture-device']}
(p/'profile.mobileprovision').write_bytes(plistlib.dumps(profile))
with zipfile.ZipFile(p/'package.ipa','w') as z:z.writestr('Payload/SofuTest.app/Info.plist',plistlib.dumps({'CFBundleIdentifier':'ryuk2.anoxclan.com','CFBundleShortVersionString':'1.0','CFBundleVersion':'1','CFBundleDisplayName':'SofuTest'},fmt=plistlib.FMT_BINARY))
`,
	]);
	const browser = await chromium.launch({
		headless: true,
		args: JSON.parse(process.env.SOFUTEST_CHROMIUM_ARGS || "[]"),
		executablePath: process.env.SOFUTEST_BROWSER_EXECUTABLE || undefined,
	});
	try {
		const page = await browser.newPage();
		const errors = [],
			uploads = [];
		page.on("pageerror", (e) => errors.push(e.message));
		page.on("request", (r) => {
			if (r.method() !== "GET") uploads.push(r.url());
		});
		await page.route("https://**", (r) => r.abort());
		await page.goto(
			(process.env.SOFUTEST_BASE_URL || "http://127.0.0.1:4174/") +
				"engineering.html",
		);
		await page.waitForFunction(() => !!window.SofuEngineering);
		for (const width of [320, 375, 768, 1024, 1440]) {
			await page.setViewportSize({ width, height: 1000 });
			for (const lang of ["en", "bn", "es", "ar", "ja", "fr"]) {
				await page.locator("#portal-language").evaluate((e, v) => {
					e.value = v;
					e.dispatchEvent(new Event("change", { bubbles: true }));
				}, lang);
				assert(
					await page.evaluate(
						() =>
							document.documentElement.scrollWidth <= innerWidth,
					),
					`Overflow ${width}/${lang}`,
				);
			}
		}
		await page.locator("#portal-language").evaluate((e, v) => {
			e.value = v;
			e.dispatchEvent(new Event("change", { bubbles: true }));
		}, "en");
		await page.fill(
			"#json-input",
			'{"name":"Test","identifier":"com.test.feed","apps":[null]}',
		);
		await page.click("#load-json");
		assert(
			(await page.locator("#validation-output").innerText()).includes(
				"must be an object",
			),
		);
		const feed = {
			name: "<img src=x onerror=alert(1)>",
			identifier: "com.test.feed",
			apps: [1, 2].map((i) => ({
				name: "App " + i,
				bundleIdentifier: "com.test.app" + i,
				versions: [
					{
						version: "1.0",
						downloadURL: "https://example.com/" + i + ".ipa",
					},
				],
			})),
		};
		await page.fill("#json-input", JSON.stringify(feed));
		await page.click("#load-json");
		assert.equal(
			JSON.parse(await page.locator("#json-output").innerText()).apps
				.length,
			2,
		);
		assert.equal(await page.locator("#apps-list img").count(), 0);
		await page.fill("#json-input", "{");
		await page.click("#decode-json");
		assert(
			(await page.locator("#validation-output").innerText()).includes(
				"JSON parse error",
			),
		);
		for (const [id, file] of [
			["p12-file", "identity.p12"],
			["provision-file", "profile.mobileprovision"],
			["ipa-file", "package.ipa"],
		])
			await page
				.locator("#" + id)
				.setInputFiles(path.join(fixture, file));
		await page.fill("#ipa-url", "https://example.com/package.ipa");
		await page.fill("#manifest-url", "https://example.com/manifest.plist");
		await page.fill("#bundle-version", "1.0");
		await page.fill("#p12-password", "wrong-password");
		await page.click("#signer-run");
		await page.waitForFunction(
			() => !document.querySelector("#signer-run").disabled,
		);
		assert.equal(
			await page.locator("#download-manifest").isDisabled(),
			true,
		);
		await page.fill("#p12-password", "test-password");
		await page.click("#signer-run");
		await page.waitForFunction(
			() => !document.querySelector("#signer-run").disabled,
		);
		assert(
			(await page.locator("#signer-status").innerText()).includes(
				"Manifest built",
			),
			await page.locator("#signer-status").innerText(),
		);
		assert.equal(
			await page.locator("#workspace-ota-install").isVisible(),
			false,
		);
		await page.check("#manifest-confirm");
		assert.equal(
			await page.locator("#workspace-ota-install").getAttribute("href"),
			"itms-services://?action=download-manifest&url=https%3A%2F%2Fexample.com%2Fmanifest.plist",
		);
		assert(
			(await page.locator("#manifest-output").innerText()).includes(
				"ryuk2.anoxclan.com",
			),
		);
		assert.equal(await page.locator("#p12-password").inputValue(), "");
		await page.fill("#bundle-id", "com.mismatch.test");
		assert.equal(
			await page.locator("#workspace-ota-install").isVisible(),
			false,
		);
		await page.click("#clear-identity");
		assert.equal(await page.locator("#p12-file").inputValue(), "");
		assert.equal(await page.locator("#signer-output").innerText(), "");
		await page.fill("#collector-url", "https://example.com/enroll");
		await page.click("#create-profile");
		assert(
			(await page.locator("#profile-status").innerText()).includes(
				"Enter the HTTPS endpoint",
			),
		);
		assert.deepEqual(uploads, []);
		assert.deepEqual(errors, []);
		console.log(
			"PASS: local RSA PKCS12 password/key checks, binary IPA metadata, manifest consent/invalidation, session clear, multi-app decoder, malformed feed safety, UDID consent, zero uploads, six languages at 320–1440px.",
		);
	} finally {
		await browser.close();
		fs.rmSync(fixture, { recursive: true, force: true });
	}
})().catch((e) => {
	console.error(e);
	process.exit(1);
});

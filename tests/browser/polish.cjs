const { chromium } = require('playwright');
const assert = require('assert');
(async () => {
    const browser = await chromium.launch({ executablePath: process.env.SOFUTEST_BROWSER_EXECUTABLE, args: JSON.parse(process.env.SOFUTEST_CHROMIUM_ARGS || '[]') });
    try {
        const page = await browser.newPage();
        const errors = [], remoteIcons = [], violations = [];
        page.on('pageerror', error => errors.push(error.message));
        page.on('request', request => { if (request.resourceType() === 'image' && /^https:/.test(request.url())) remoteIcons.push(request.url()); });
        await page.addInitScript(() => {
            window.cspViolations = [];
            document.addEventListener('securitypolicyviolation', event => window.cspViolations.push(event.violatedDirective));
        });
        await page.route('https://**', route => route.abort());
        await page.route('http://127.0.0.1:8765/sufo-store-health', route => route.fulfill({ json: { service: 'SufoStore', ready: true }, headers: { 'Access-Control-Allow-Origin': '*' } }));
        await page.route('**/app-repo.json', route => route.fulfill({ json: { apps: [
            { name: 'Delta', downloadURL: 'https://example.com/delta.ipa', iconURL: 'https://example.com/icon.png' },
            { name: 'Zeus', downloadURL: 'https://example.com/store.ipa' }
        ] } }));
        await page.goto(process.env.SOFUTEST_BASE_URL || 'http://127.0.0.1:4175/');
        await page.waitForSelector('#store-local-status', { state: 'attached' });
        await page.waitForFunction(() => document.querySelector('#store-local-status').textContent === 'Local store is ready');
        assert.equal(await page.locator('.nav button').count(), 2);
        assert.equal(await page.locator('.app-card').count(), 1);
        assert.equal(await page.locator('#tab-pc').getAttribute('data-recommended'), 'true');
        for (const language of ['en', 'bn', 'es', 'ar', 'ja', 'fr']) {
            await page.evaluate(language => SofuLanguage.setLanguage(language), language);
            assert.equal(await page.locator('html').getAttribute('dir'), language === 'ar' ? 'rtl' : 'ltr');
            for (const width of [320, 390, 768, 1440]) {
                await page.setViewportSize({ width, height: 1000 });
                assert(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth), `${language} overflows at ${width}`);
            }
            const missing = await page.evaluate(language => Object.keys(SufoStore.labels).filter(label => language !== 'en' && SofuLanguage.text(label) === label), language);
            assert.deepEqual(missing, [], `${language} labels missing`);
        }
        await page.evaluate(() => SofuLanguage.setLanguage('en'));
        await page.locator('.get-button').first().click();
        assert(await page.locator('#store-install-sheet').isVisible());
        assert.equal(await page.locator('#store-runtime-open').getAttribute('href'), 'ashell://sufostore');
        assert.equal(await page.locator('#store-install-sheet a').filter({ hasText: 'Open LocalDevVPN' }).getAttribute('href'), 'localdevvpn://');
        await page.locator('#store-cancel').click();
        assert.equal(await page.locator('#my-apps strong').textContent(), 'Delta');
        await page.locator('#my-apps input').fill('2030-01-01T12:00');
        await page.locator('#my-apps input').dispatchEvent('change');
        assert(!(await page.locator('#my-apps').innerText()).includes('Profile expiry not added'));
        await page.reload();
        await page.waitForSelector('#my-apps strong');
        assert.equal(await page.locator('#my-apps strong').textContent(), 'Delta');
        const visible = await page.locator('body').innerText();
        assert(!/BariStore|SideInstaller|AltLoad|Zeus|Zero Telemetry|OmniSource/.test(visible));
        violations.push(...await page.evaluate(() => window.cspViolations));
        assert.deepEqual(violations, []);
        assert.deepEqual(remoteIcons, []);
        assert.deepEqual(errors, []);
        const ipad = await browser.newPage();
        await ipad.addInitScript(() => {
            Object.defineProperty(navigator, 'platform', { get: () => 'MacIntel' });
            Object.defineProperty(navigator, 'maxTouchPoints', { get: () => 5 });
        });
        await ipad.route('https://**', route => route.abort());
        await ipad.goto(process.env.SOFUTEST_BASE_URL || 'http://127.0.0.1:4175/');
        await ipad.waitForSelector('#tab-terminal[data-recommended="true"]');
        assert.equal(await ipad.locator('#tab-terminal').getAttribute('aria-selected'), 'true');
        console.log('PASS: six-language labels and 320–1440px layouts, desktop/iPad recommendations, local discovery, queue persistence and expiry, local-only icons, CSP and white-label navigation.');
    } finally { await browser.close(); }
})().catch(error => { console.error(error); process.exit(1); });

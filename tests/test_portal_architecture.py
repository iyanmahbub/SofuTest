"""Portal migration, deployment and unverified-certificate regression checks."""
import importlib.util
import io
import json
import os
import pathlib
import plistlib
import re
import tempfile
import subprocess
import unittest
from unittest.mock import patch

ROOT = pathlib.Path(__file__).resolve().parents[1]
WEB = ROOT / 'Docs' / 'website'
ASSETS = ROOT / 'Docs/assets'
METHODS = ROOT / 'Docs/methods'
def source(name):
    return (WEB / name) if (WEB / name).exists() else ASSETS / 'js' / name

class PortalArchitectureTests(unittest.TestCase):
    def test_single_portal_and_complete_package(self):
        self.assertFalse((ROOT / 'docs').exists())
        for name in ['index.html', 'styles.css', 'app.js',
                     'signer.html', 'open.html', 'install.sh', 'manifest.plist',
                     'manifest.webmanifest', 'NovaDNS-Dynamic.mobileconfig', 'cert-status.json']:
            self.assertTrue(((METHODS if name in ['install.sh','manifest.plist','NovaDNS-Dynamic.mobileconfig','cert-status.json'] else WEB) / name).is_file(), name)
        self.assertTrue((ROOT / 'Docs/assets/logo.svg').is_file())

    def test_pwa_and_dns_payloads(self):
        manifest = json.loads((WEB / 'manifest.webmanifest').read_text())
        self.assertEqual(manifest['name'], 'SofuTest')
        self.assertEqual(manifest['start_url'], './')
        self.assertEqual(manifest['scope'], './')
        for icon in manifest['icons']:
            self.assertTrue((ROOT / 'Docs' / icon['src'][2:]).is_file())
        profile = plistlib.loads((METHODS / 'NovaDNS-Dynamic.mobileconfig').read_bytes())
        self.assertEqual(len(profile['PayloadContent'][0]['DNSSettings']['SupplementalMatchDomains']), 13)
        plistlib.loads((METHODS / 'manifest.plist').read_bytes())

    def test_pages_and_writer_use_new_paths(self):
        pages = (ROOT / '.github/workflows/pages.yml').read_text()
        for value in ["'Docs/website/**'", "'Docs/assets/**'", 'python3 scripts/build_portal.py --output _site',
                      'actions/deploy-pages@v4']:
            self.assertIn(value, pages)
        self.assertNotIn('cp -r docs/', pages)
        workflow = (ROOT / '.github/workflows/auto-sign-ota.yml').read_text()
        self.assertNotIn('Docs/', workflow)
        self.assertIn('--status-output "$RUNNER_TEMP/cert-status.json"', workflow)
        self.assertNotRegex(workflow, r'(?m)^\s+push:')
        release = (ROOT / '.github/workflows/release.yml').read_text()
        self.assertRegex(release, r'on:\s*\n\s+workflow_dispatch:')
        self.assertIn("workflows: ['iOS Build & Simulator QA']", release)
        self.assertIn('branches: [main]', release)
        self.assertIn('head_repository.full_name == github.repository', release)
        self.assertIn("tags: ['v*', 'dev-*', 'nightly-*', 'beta-*']", release)

    def test_bilingual_and_shortcut_contracts(self):
        language = source('language.js').read_text()
        self.assertIn('sofutest-language', language)
        self.assertIn('MutationObserver', language)
        self.assertIn('স্বয়ংক্রিয়', language)
        for name in ['index.html', 'signer.html', 'open.html', 'workspace.html']:
            html = (WEB / name).read_text()
            for value in ['data-language="en"', 'data-language="bn"', './assets/js/language.js', 'Iyan Mahbub']:
                self.assertIn(value, html)
        html = (WEB / 'index.html').read_text()
        for recipe in ['refresh', 'quick', 'share', 'jit']:
            self.assertIn(f'data-shortcut="{recipe}"', html)
        shortcuts = source('shortcuts.js').read_text()
        for marker in ['shortcuts://create-shortcut', 'sofutest://refresh', 'encodeURIComponent',
                       'does not renew signing profiles', 'will not enable JIT']:
            self.assertIn(marker, shortcuts)

    def load_writer(self):
        spec = importlib.util.spec_from_file_location('certificate_status_writer', ROOT / 'scripts/fetch_and_sign_public_cert.py')
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module

    def test_discovery_never_becomes_verified_ocsp(self):
        writer = self.load_writer()
        with tempfile.TemporaryDirectory() as tmp:
            path = pathlib.Path(tmp) / 'nested' / 'cert-status.json'
            with patch.dict(os.environ, {'CERT_STATUS_PATH': str(path), 'CERT_FEED_URL': ''}), \
                 patch.object(writer.urllib.request, 'urlopen', return_value=io.BytesIO(b'[{"name":"Fixture"}]')):
                self.assertEqual(writer.main(), 0)
            data = json.loads(path.read_text())
            self.assertEqual(data['status'], 'unknown')
            self.assertIs(data['ocsp']['signatureVerified'], False)
            self.assertIs(data['ota']['metadataVerified'], False)
            self.assertIsNone(data['ocsp']['checkedAt'])
            self.assertEqual(data['certificate'], 'Fixture')

    def test_unreachable_feeds_preserve_report(self):
        writer = self.load_writer()
        with tempfile.TemporaryDirectory() as tmp:
            path = pathlib.Path(tmp) / 'cert-status.json'
            original = '{"status":"unknown"}\n'
            path.write_text(original)
            with patch.dict(os.environ, {'CERT_STATUS_PATH': str(path), 'CERT_FEED_URL': ''}), \
                 patch.object(writer.urllib.request, 'urlopen', side_effect=OSError('offline')):
                self.assertEqual(writer.main(), 0)
            self.assertEqual(path.read_text(), original)

    def test_catalog_details_keep_metadata_optional_and_literal(self):
        details = source('catalog-details.js').read_text()
        catalog = (WEB / 'app.js').read_text()
        for marker in ['minimumOS', 'releaseNotes', 'publisher', 'description']:
            self.assertIn(marker, catalog)
        for marker in ['Number.isSafeInteger(size)', 'textContent = value', 'textContent = text', 'hidden = !text']:
            self.assertIn(marker, details)
        self.assertNotIn('innerHTML', details)
        self.assertIn('data-no-i18n', details)
        self.assertIn('app-detail-dialog', (WEB / 'index.html').read_text())

    def test_handoff_uses_local_qr_and_public_relay(self):
        details = source('catalog-details.js').read_text()
        self.assertIn('https://iyanmahbub.github.io/SofuTest/open.html', details)
        self.assertIn('handoff.searchParams.set("url", url.href)', details)
        self.assertIn('handoff.href.length > 1800', details)
        self.assertIn('canvas.getContext("2d")', details)
        self.assertNotIn('fetch(', details)
        self.assertNotIn('localhost', details)
        self.assertIn('QR unavailable. Copy the handoff link instead.', details)

    def test_bundled_qr_encoder_smoke(self):
        self.assertTrue((ASSETS / 'vendor/QR-LICENSE.txt').is_file())
        script = """const qr = require(process.argv[1])(0, 'M');
qr.addData('https://iyanmahbub.github.io/SofuTest/open.html?url=https%3A%2F%2Fexample.com%2Fa.ipa');
qr.make(); const n = qr.getModuleCount();
if (n < 21 || n % 4 !== 1 || !qr.isDark(0,0)) process.exit(1);
"""
        subprocess.run(['node', '-e', script, str(ASSETS / 'vendor/qrcode.js')], check=True)

    def test_pages_artifact_is_unique_per_attempt_and_matches_deploy(self):
        pages = (ROOT / '.github/workflows/pages.yml').read_text()
        name = 'github-pages-${{ github.run_id }}-${{ github.run_attempt }}'
        self.assertIn('name: ' + name, pages)
        self.assertIn('artifact_name: ' + name, pages)
        self.assertEqual(pages.count(name), 2)

"""Portal migration, deployment and unverified-certificate regression checks."""
import importlib.util
import io
import json
import os
import pathlib
import plistlib
import re
import tempfile
import unittest
from unittest.mock import patch

ROOT = pathlib.Path(__file__).resolve().parents[1]
WEB = ROOT / 'Docs' / 'website'

class PortalArchitectureTests(unittest.TestCase):
    def test_single_portal_and_complete_package(self):
        self.assertFalse((ROOT / 'docs').exists())
        for name in ['index.html', 'styles.css', 'app.js', 'language.js', 'shortcuts.js',
                     'signer.html', 'open.html', 'install.sh', 'manifest.plist',
                     'manifest.webmanifest', 'NovaDNS-Dynamic.mobileconfig', 'cert-status.json']:
            self.assertTrue((WEB / name).is_file(), name)
        self.assertTrue((ROOT / 'Docs/assets/logo.svg').is_file())

    def test_pwa_and_dns_payloads(self):
        manifest = json.loads((WEB / 'manifest.webmanifest').read_text())
        self.assertEqual(manifest['name'], 'SofuTest')
        self.assertEqual(manifest['start_url'], './')
        self.assertEqual(manifest['scope'], './')
        for icon in manifest['icons']:
            self.assertTrue((ROOT / 'Docs' / icon['src'][2:]).is_file())
        profile = plistlib.loads((WEB / 'NovaDNS-Dynamic.mobileconfig').read_bytes())
        self.assertEqual(len(profile['PayloadContent'][0]['DNSSettings']['SupplementalMatchDomains']), 13)
        plistlib.loads((WEB / 'manifest.plist').read_bytes())

    def test_pages_and_writer_use_new_paths(self):
        pages = (ROOT / '.github/workflows/pages.yml').read_text()
        for value in ["'Docs/website/**'", "'Docs/assets/**'", 'cp -r Docs/website/. _site/',
                      'cp -r Docs/assets/. _site/assets/', 'cp repos.json', 'cp app-repo.json',
                      'actions/deploy-pages@v4']:
            self.assertIn(value, pages)
        self.assertNotIn('cp -r docs/', pages)
        workflow = (ROOT / '.github/workflows/auto-sign-ota.yml').read_text()
        self.assertIn('CERT_STATUS_PATH: Docs/website/cert-status.json', workflow)
        self.assertNotRegex(workflow, r'(?m)^\s+push:')
        release = (ROOT / '.github/workflows/release.yml').read_text()
        self.assertRegex(release, r'on:\s*\n\s+workflow_dispatch:')
        self.assertNotRegex(release, r'(?m)^\s+(push|workflow_run):')

    def test_bilingual_and_shortcut_contracts(self):
        language = (WEB / 'language.js').read_text()
        self.assertIn('sofutest-language', language)
        self.assertIn('MutationObserver', language)
        self.assertIn('স্বয়ংক্রিয়', language)
        for name in ['index.html', 'signer.html', 'open.html', 'workspace.html']:
            html = (WEB / name).read_text()
            for value in ['data-language="en"', 'data-language="bn"', './language.js', 'Iyan Mahbub']:
                self.assertIn(value, html)
        html = (WEB / 'index.html').read_text()
        for recipe in ['refresh', 'quick', 'share', 'jit']:
            self.assertIn(f'data-shortcut="{recipe}"', html)
        shortcuts = (WEB / 'shortcuts.js').read_text()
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

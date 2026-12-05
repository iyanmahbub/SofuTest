"""Preserved portal hooks, private setup and original icon provenance."""
import hashlib
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


class GuidedPortalTests(unittest.TestCase):
    def test_existing_ids_are_preserved(self):
        html = (ROOT / 'Docs/website/index.html').read_text()
        ids = re.findall(r'\bid="([^"]+)"', html)
        baseline = json.loads((ROOT / 'tests/fixtures/portal_ids.json').read_text())
        self.assertEqual(len(ids), len(set(ids)))
        self.assertTrue(set(baseline).issubset(ids))

    def test_original_icons_match_source_blobs(self):
        folder = ROOT / 'Docs/assets/app-icons'
        provenance = json.loads((folder / 'sources.json').read_text())
        self.assertGreaterEqual(len(provenance['icons']), 128)
        for entry in provenance['icons']:
            data = (folder / entry['file']).read_bytes()
            blob = b'blob ' + str(len(data)).encode() + b'\0' + data
            self.assertEqual(hashlib.sha1(blob).hexdigest(), entry['blob'])
        helper = (ROOT / 'Docs/assets/js/app-icons.js').read_text()
        self.assertIn('createElementNS', helper)
        self.assertIn('text.textContent', helper)
        self.assertIn('new Set', helper)

    def test_pairing_stays_in_native_tools(self):
        script = (ROOT / 'Docs/assets/js/landing.js').read_text()
        wizard = script[script.index('const titles = ['):]
        for value in ['Prepare Environment', 'Device Pairing & Tunnel Setup',
                      'Verify & Sign Package', 'Direct Install to Home Screen',
                      'Trust Profile & Launch', 'stageHome.after(stage)',
                      'verifierHome.after(verifier)', 'SofuPortal.releaseAsset(url)']:
            self.assertIn(value, wizard)
        self.assertNotIn('FileReader', wizard)
        self.assertNotIn('fetch(', wizard)
        self.assertIn('selection?.channel === "stable"', wizard)
        self.assertIn('getAttribute("aria-disabled") !== "true"', wizard)

    def test_pages_uses_current_action_runtimes(self):
        pages = (ROOT / '.github/workflows/pages.yml').read_text()
        for action in ['checkout@v7', 'configure-pages@v6',
                       'upload-pages-artifact@v5', 'deploy-pages@v5']:
            self.assertIn('actions/' + action, pages)

    def test_engineering_workspace_is_private_and_additive(self):
        html = (ROOT / 'Docs/website/engineering.html').read_text()
        script = (ROOT / 'Docs/assets/js/engineering.js').read_text()
        self.assertIn('manifest-confirm', html)
        self.assertIn('collector-consent', html)
        self.assertIn('clear-identity', html)
        self.assertIn('ryuk2.anoxclan.com', html)
        self.assertIn('window.SofuTools.parsePlist', script)
        self.assertIn('crypto.subtle.verify', script)
        self.assertIn('identity.macValid !== true', script)
        self.assertNotIn('fetch(', script)
        self.assertNotIn('localStorage', script)
        self.assertIn('!validateFeed(parsed)', script)
        self.assertIn('generation', script)

    def test_seven_install_stages_and_official_icon_routes(self):
        script = (ROOT / 'Docs/assets/js/landing.js').read_text()
        self.assertIn('Choose Track & Channel', script)
        self.assertIn('Enable Developer Mode', script)
        self.assertIn('" / 7"', script)
        self.assertIn('step === 6', script)
        self.assertIn('head -c 4', (ROOT / 'Docs/methods/install.sh').read_text())
        icons = (ROOT / 'Docs/assets/js/app-icons.js').read_text()
        self.assertIn('https://getzeus.app/icon-192.png', icons)
        self.assertIn('https://getzeus.app/zeus-mark.svg', icons)
        self.assertIn('livecontainer-1024.png', icons)

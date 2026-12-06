"""Store copy, local artwork and deployment security."""
import base64
import hashlib
import json
from pathlib import Path
import re
import tempfile
import unittest
from scripts.build_portal import build
from scripts.configure_store import configure

ROOT = Path(__file__).resolve().parents[1]


class StorePolishTests(unittest.TestCase):
    def test_local_artwork_and_private_health_probe(self):
        icons = (ROOT/'Docs/assets/js/app-icons.js').read_text()
        self.assertNotIn('https://', icons)
        self.assertIn('./assets/app-icons/', icons)
        experience = (ROOT/'Docs/assets/js/store-experience.js').read_text()
        self.assertIn('credentials: "omit"', experience)
        self.assertIn('AbortSignal.timeout(1800)', experience)
        self.assertNotIn('setInterval', experience)
        self.assertNotIn('result.key', experience)

    def test_csp_matches_built_scripts_and_aasa_waits_for_owner(self):
        with tempfile.TemporaryDirectory() as folder:
            output = build(folder)
            for page in output.glob('*.html'):
                text = page.read_text()
                self.assertIn('Content-Security-Policy', text)
                self.assertNotIn("script-src 'self' 'unsafe-inline'", text)
                for attrs, code in re.findall(r'<script([^>]*)>(.*?)</script>', text, re.S):
                    if 'src=' not in attrs and code.strip():
                        digest = base64.b64encode(hashlib.sha256(code.encode()).digest()).decode()
                        self.assertIn(digest, text)
            aasa = json.loads((output/'.well-known/apple-app-site-association').read_text())
            self.assertEqual(aasa['applinks']['details'], [])
            self.assertIn("frame-ancestors 'none'", (output/'_headers').read_text())

    def test_local_discovery_cannot_target_another_service(self):
        config = json.loads((ROOT/'Docs/website/site-config.json').read_text())
        config['localDetectionURL'] = 'https://other.example/session'
        with tempfile.TemporaryDirectory() as folder:
            with self.assertRaises(ValueError):
                configure(Path(folder), config)

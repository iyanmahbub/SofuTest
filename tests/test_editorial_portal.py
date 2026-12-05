"""Keep the editorial redesign connected to the existing interactive portal."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]


class EditorialPortalTests(unittest.TestCase):
    def test_editorial_structure_and_preserved_hooks(self):
        html = (ROOT / 'Docs/website/index.html').read_text()
        for hook in ['id="hero-device"', 'id="app-grid"', 'id="quick-dialog"',
                     'id="portal-tools"', 'id="sources"', 'id="renewal-form"',
                     'id="preferences-dialog"', 'id="customizer-panel"',
                     'id="discovery-rail"', 'data-language="bn"']:
            self.assertIn(hook, html)
        self.assertEqual(html.count('class="promo-tile'), 4)
        self.assertIn('Copyright © 2026 Iyan Mahbub. All rights reserved.', ' '.join(html.split()))
        self.assertIn('Browser IPA signing and automatic renewal are not', html)

    def test_preferences_and_original_icon_rail(self):
        js = (ROOT / 'Docs/website/app.js').read_text()
        for hook in ['preferenceTab', 'ArrowRight', 'ArrowLeft', 'prefs.showModal()',
                     'window.SofuIcons.load', 'renderDiscovery()', 'prefers-reduced-motion']:
            self.assertIn(hook, js)
        css = (ROOT / 'Docs/website/styles.css').read_text()
        for rule in ['saturate(180%) blur(20px)', 'scroll-snap-type: x mandatory',
                     '.footer-directory', '.preferences-drawer']:
            self.assertIn(rule, css)

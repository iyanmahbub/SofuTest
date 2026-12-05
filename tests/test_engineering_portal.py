"""Local integrity, trust-copy and localization contracts."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]


class EngineeringPortalTests(unittest.TestCase):
    def test_verifier_is_local_and_bounded(self):
        script = (ROOT / 'Docs/assets/js/landing.js').read_text()
        verifier = script.split('/* Local integrity checks;', 1)[1]
        self.assertIn('crypto.subtle.digest("SHA-256", bytes)', verifier)
        self.assertIn('512 * 1024 * 1024', verifier)
        self.assertIn('current !== generation', verifier)
        self.assertNotIn('fetch(', verifier)
        self.assertNotIn('XMLHttpRequest', verifier)
        self.assertIn('dataTransfer.files[0]', verifier)

    def test_six_languages_and_rtl(self):
        script = (ROOT / 'Docs/assets/js/language.js').read_text()
        self.assertIn('["en", "bn", "es", "ar", "ja", "fr"]', script)
        self.assertIn('language === "ar" ? "rtl" : "ltr"', script)
        self.assertIn('new Intl.NumberFormat(language)', script)
        for sample in ['Nunca se suben', 'لا تُرفع أبدًا', 'アップロードなし', 'Jamais envoyées']:
            self.assertIn(sample, script)
        html = (ROOT / 'Docs/website/index.html').read_text()
        for lang in ['en', 'bn', 'es', 'ar', 'ja', 'fr']:
            self.assertIn(f'value="{lang}"', html)

    def test_trust_and_offline_states_remain_qualified(self):
        html = (ROOT / 'Docs/website/index.html').read_text()
        for label in ['Local Keys', 'Zero Telemetry', 'Verifiable Releases',
                      'Matching hashes do not prove who signed an app.',
                      'A reminder does not renew a certificate;',
                      'initial pairing may still need another setup.']:
            self.assertIn(label, ' '.join(html.split()))
        script = (ROOT / 'Docs/assets/js/portal-plus.js').read_text()
        self.assertIn('navigator.serviceWorker.ready', script)
        self.assertIn('Offline setup unavailable', script)
        self.assertIn('sofutest:tour-jump', script)
        self.assertIn('ArrowDown', script)
        self.assertIn('Local SHA-256 Verifier', script)

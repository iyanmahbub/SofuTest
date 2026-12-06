"""Offline cryptographic/protocol tests. All secrets are synthetic and generated in memory."""
import base64
import contextlib
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import re
import secrets
import stat
import tempfile
import time
import unittest

try:
    from cryptography.exceptions import InvalidTag
    from cryptography.hazmat.primitives.ciphers.aead import AESGCM
except ImportError:
    AESGCM = None

ROOT = Path(__file__).resolve().parents[1]
PUBLIC_REPO = 'https://github.com/iyanmahbub/OmniSource'
PUBLIC_API = 'https://api.github.com/repos/iyanmahbub/OmniSource/contents/apps.json?ref=main'

@unittest.skipIf(AESGCM is None, 'Install cryptography in a virtualenv to run crypto tests')
class VIPPayloadTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        spec = importlib.util.spec_from_file_location('vip_generator', ROOT / 'scripts/generate_vip_payload.py')
        cls.generator = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cls.generator)

    def setUp(self):
        self.code = secrets.token_urlsafe(24)
        self.pat = secrets.token_urlsafe(40)  # Random test bytes; not a GitHub credential.

    def decrypt_independently(self, payload, code=None, aad=b'SofuTest.VIP.v1'):
        encoded = payload.removeprefix('STVIP1.')
        data = base64.urlsafe_b64decode(encoded + '=' * (-len(encoded) % 4))
        key = hashlib.sha256((code or self.code).encode()).digest()
        return json.loads(AESGCM(key).decrypt(data[:12], data[12:], aad))

    def test_round_trip_and_canonical_target(self):
        payload = self.generator.generate_payload(self.code, PUBLIC_REPO, self.pat)
        plain = self.decrypt_independently(payload)
        self.assertEqual(plain, {'version': 1, 'feedURL': PUBLIC_API, 'token': self.pat})
        for secret in (self.code, self.pat, PUBLIC_API):
            self.assertNotIn(secret, payload)

    def test_nonce_uniqueness(self):
        samples = {self.generator.generate_payload(self.code, PUBLIC_REPO, self.pat) for _ in range(10)}
        self.assertEqual(len(samples), 10)

    def test_wrong_code_aad_and_ciphertext_fail_authentication(self):
        payload = self.generator.generate_payload(self.code, PUBLIC_REPO, self.pat)
        with self.assertRaises(InvalidTag):
            self.decrypt_independently(payload, code=secrets.token_urlsafe(24))
        with self.assertRaises(InvalidTag):
            self.decrypt_independently(payload, aad=b'wrong-domain')
        encoded = payload[7:]
        data = bytearray(base64.urlsafe_b64decode(encoded + '=' * (-len(encoded) % 4)))
        data[14] ^= 1
        altered = 'STVIP1.' + base64.urlsafe_b64encode(data).decode().rstrip('=')
        with self.assertRaises(InvalidTag):
            self.decrypt_independently(altered)

    def test_expiry_and_invalid_inputs(self):
        expiry = int(time.time()) + 86400
        payload = self.generator.generate_payload(self.code, PUBLIC_REPO, self.pat, expiry)
        self.assertEqual(self.decrypt_independently(payload)['expiresAt'], expiry)
        for invalid in (int(time.time()) - 1, 4102444801):
            with self.assertRaises(ValueError):
                self.generator.generate_payload(self.code, PUBLIC_REPO, self.pat, invalid)
        for code in ('short', 'with spaces ' * 3, 'a' * 257):
            with self.assertRaises(ValueError):
                self.generator.generate_payload(code, PUBLIC_REPO, self.pat)
        with self.assertRaises(ValueError):
            self.generator.generate_payload(self.code, PUBLIC_REPO, self.pat + '\r\n')

    def test_allowlisted_host_path_query(self):
        for invalid in ('http://github.com/a/b', 'https://github.com.evil.test/a/b',
                        'https://api.github.com@evil.test/repos/a/b/contents/apps.json',
                        'https://github.com/a/b?token=not-a-secret', 'https://github.com/a/b#fragment',
                        'https://api.github.com/repos/a/b/contents/../apps.json',
                        'https://api.github.com/repos/a/b/contents/%2e%2e/apps.json',
                        'https://api.github.com/repos/a/b/contents/apps.json?ref=main&ref=other',
                        'https://api.github.com/repos/a/b/contents/apps.json?access_token=unused',
                        'https://api.github.com:443/repos/a/b/contents/apps.json',
                        'https://raw.githubusercontent.com/a/b/main/password.txt'):
            with self.subTest(url=invalid), self.assertRaises(ValueError):
                self.generator.canonical_feed_url(invalid)
        self.assertEqual(self.generator.canonical_feed_url('https://raw.githubusercontent.com/iyanmahbub/OmniSource/main/apps.json'), PUBLIC_API)
        self.assertEqual(self.generator.canonical_feed_url(PUBLIC_API), PUBLIC_API)

    def test_cli_exclusive_output_and_no_plaintext_output(self):
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary) / 'payload.json'
            args = ['--code=' + self.code, '--url', PUBLIC_REPO, '--token=' + self.pat, '--bundle-output', str(output)]
            capture = io.StringIO()
            with contextlib.redirect_stdout(capture):
                self.assertEqual(self.generator.main(args), 0)
            text = output.read_text()
            self.assertNotIn(self.code, text + capture.getvalue())
            self.assertNotIn(self.pat, text + capture.getvalue())
            self.assertEqual(stat.S_IMODE(output.stat().st_mode), 0o600)
            original = output.read_bytes()
            error = io.StringIO()
            with contextlib.redirect_stderr(error):
                self.assertEqual(self.generator.main(args), 1)
            self.assertEqual(original, output.read_bytes())
            self.assertNotIn(self.code, error.getvalue())
            self.assertNotIn(self.pat, error.getvalue())
            token = json.loads(text)['tokens'][0]
            self.assertEqual(self.decrypt_independently(token)['feedURL'], PUBLIC_API)

    def test_swift_security_and_integration_contracts(self):
        text = (ROOT / 'RyukSign/Backend/Sources/VIPAccessManager.swift').read_text()
        for token in ('AES.GCM.open', 'SHA256.hash', 'kSecAttrAccessibleWhenUnlockedThisDeviceOnly',
                      'completionHandler(nil)', 'configuration.urlCache = nil', 'configuration.httpCookieStorage = nil',
                      'Authorization', 'Bearer ', 'Task.checkCancellation()', 'current == generation',
                      'privateRepository = nil', 'insertInto: nil'):
            self.assertIn(token, text)
        self.assertNotIn('UserDefaults', text)
        self.assertEqual(json.loads((ROOT / 'RyukSign/Resources/vip-payloads.json').read_text())['tokens'], [])
        store = (ROOT / 'RyukSign/Views/Odysseus/Discover/ODCatalogStore.swift').read_text()
        self.assertIn('loaded.append(vip)', store)
        self.assertIn('registerPublicSourceIfNeeded()', store)
        self.assertIn('sofuVIPCatalogChanged', store)
        loader = (ROOT / 'RyukSign/Views/Sources/SourcesViewModel.swift').read_text()
        self.assertIn('try await SofuOmniSourceHTTP.publicRepository()', loader)
        self.assertIn('Self.failureDetail(error)', loader)

    def test_unique_primary_updates_view_retains_all_settings(self):
        swift = list((ROOT / 'RyukSign').rglob('*.swift'))
        count = sum(len(re.findall(r'\bstruct\s+UpdatesSettingsView\b', f.read_text())) for f in swift)
        self.assertEqual(count, 1)
        sections = (ROOT / 'RyukSign/Views/Settings/UpdateSchedulingControlsSections.swift').read_text()
        for setting in ('wifiOnly', 'nightOnlyWindow', 'holdAll', 'pinCertificate'):
            self.assertIn('SofuTest.updates.' + setting, sections)
        primary = (ROOT / 'RyukSign/Views/Settings/Updates/UpdatesSettingsView.swift').read_text()
        for token in ('UpdateSchedulingControlsSections()', '_optionsSection', '_statusSection', '_ignoredSection', 'AllVersionsView()'):
            self.assertIn(token, primary)

if __name__ == '__main__':
    unittest.main()

"""Offline checks for the separated portal package and its bounded client tools."""
import importlib.util
import json
import pathlib
import tempfile
import unittest
import xml.etree.ElementTree as ET

ROOT=pathlib.Path(__file__).resolve().parents[1]
WEB=ROOT/'Docs/website'
JS=ROOT/'Docs/assets/js'

class PortalFeaturesTests(unittest.TestCase):
    def builder(self):
        spec=importlib.util.spec_from_file_location('portal_build',ROOT/'scripts/build_portal.py')
        module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module);return module

    def test_strict_core_folder_separation(self):
        allowed={'index.html','styles.css','app.js','signer.html','ipsw.html','repo-builder.html',
                 'profile-viewer.html','dns-builder.html','open.html','workspace.html','itunes-lookup.html',
                 'manifest.webmanifest','sw.js','engineering.html','site-config.json',
                 'sitemap.xml','robots.txt'}
        if (WEB/'app-repo.json').exists(): allowed.add('app-repo.json')
        self.assertEqual({p.name for p in WEB.iterdir()},allowed)
        self.assertEqual({p.name for p in (ROOT/'Docs/methods').iterdir()}, {'install.sh','manifest.plist','NovaDNS-Dynamic.mobileconfig','cert-status.json'})
        self.assertFalse((ROOT/'docs').exists())
        self.assertTrue((ROOT/'app-repo.json').is_file())
        self.assertTrue((ROOT/'repos.json').is_file())

    def test_build_materializes_assets_and_versioned_offline_shell(self):
        builder=self.builder()
        with tempfile.TemporaryDirectory() as directory:
            out=builder.build(directory)
            sw=(out/'sw.js').read_text()
            self.assertNotIn('__BUILD_ID__',sw)
            self.assertNotIn('__PRECACHE__',sw)
            self.assertTrue((out/'assets/js/tools.js').is_file())
            self.assertTrue((out/'assets/vendor/fflate.js').is_file())
            self.assertEqual(json.loads((out/'app-repo.json').read_text()),json.loads((ROOT/'app-repo.json').read_text()))
            (out/'stale.html').write_text('stale')
            builder.build(directory)
            self.assertFalse((out/'stale.html').exists())
            self.assertEqual(sw,(out/'sw.js').read_text())

    def test_cannot_stage_over_source(self):
        with self.assertRaises(ValueError):self.builder().build(ROOT)
        with self.assertRaises(ValueError):self.builder().build(WEB)

    def test_status_initializer_never_invents_health(self):
        with tempfile.TemporaryDirectory() as directory:
            path=pathlib.Path(directory)/'missing.json'
            status=self.builder().ensure_status(path)
            self.assertEqual(status['status'],'unknown')
            self.assertIs(status['ocsp']['signatureVerified'],False)
            self.assertIs(status['ota']['metadataVerified'],False)
            self.assertIs(status['schedule']['guaranteed'],False)

    def test_sitemap_and_seo(self):
        sitemap=ET.parse(WEB/'sitemap.xml')
        links=[n.text for n in sitemap.findall('.//{*}loc')]
        self.assertIn('https://iyanmahbub.github.io/SofuTest/ipsw.html',links)
        for page in WEB.glob('*.html'):
            html=page.read_text()
            for marker in ['og:title','og:image','rel="canonical"','./assets/js/portal-plus.js']:
                self.assertIn(marker,html)

    def test_no_false_signing_or_status_engine(self):
        html=(WEB/'signer.html').read_text()
        self.assertIn('does not sign an IPA', ' '.join(html.split()))
        firmware=(JS/'firmware.js').read_text()
        self.assertIn('https://api.ipsw.me/v4/',firmware)
        self.assertIn('b.signed === true',firmware)
        self.assertIn('Status unknown',firmware)
        self.assertIn('P.httpsURL(b.url)',firmware)
        tools=(JS/'tools.js').read_text()
        for marker in ['64 * 1048576','5 * 1048576','20000','2 * 1048576','bplist00','PayloadRemovalDisallowed']:
            self.assertIn(marker,tools)
        self.assertNotIn('fetch(',tools)

    def test_original_icons_and_inline_qr(self):
        app=(WEB/'app.js').read_text()
        self.assertIn('icon: P.httpsURL(app.iconURL)',app)
        self.assertIn('window.SofuIcons.load',app)
        self.assertIn('catalog-fallback',app)
        details=(JS/'catalog-details.js').read_text()
        self.assertIn('createElementNS',details)
        self.assertIn('inline-qr',details)

"""Static portal integrity checks. Run: python -m unittest discover -s tests."""
import unittest
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / 'Docs' / 'website'

class Document(HTMLParser):
    def __init__(self, text):
        super().__init__()
        self.ids = []
        self.elements = []
        self.feed(text)
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        self.elements.append((tag, attrs))
        if 'id' in attrs:
            self.ids.append(attrs['id'])

class WebsiteTests(unittest.TestCase):
    def test_local_links_and_unique_ids(self):
        for name in ('index.html', 'signer.html', 'workspace.html'):
            doc = Document((ROOT / name).read_text())
            self.assertEqual(len(doc.ids), len(set(doc.ids)))
            for tag, attrs in doc.elements:
                for key in ('href', 'src'):
                    link = attrs.get(key, '')
                    if link.startswith('./'):
                        target = link.split('#')[0]
                        resolved = ROOT.parent / target[2:] if target.startswith('./assets/') else ROOT / target
                        if not resolved.exists(): resolved = ROOT.parent / 'methods' / target[2:]
                        self.assertTrue(resolved.exists(), f'{name}: {link}')
                    elif link.startswith('#'):
                        self.assertIn(link[1:], doc.ids)
    def test_accessible_tabs(self):
        doc = Document((ROOT / 'index.html').read_text())
        tabs = [attrs for _, attrs in doc.elements if attrs.get('role') == 'tab']
        self.assertEqual(len(tabs), 4)
        self.assertEqual(sum(t.get('aria-selected') == 'true' for t in tabs), 1)
        for tab in tabs:
            self.assertIn(tab['aria-controls'], doc.ids)
    def test_shell_commands_and_optional_dns(self):
        doc = Document((ROOT / 'index.html').read_text())
        for _, attrs in doc.elements:
            if 'data-copy' in attrs:
                self.assertIn(attrs['data-copy'], doc.ids)
        tabs = [attrs['data-tab'] for _, attrs in doc.elements if attrs.get('role') == 'tab']
        self.assertEqual(set(tabs), {'pc', 'direct', 'terminal', 'dns'})
        dns = next(attrs for _, attrs in doc.elements if attrs.get('id') == 'panel-dns')
        self.assertIn('hidden', dns)
        self.assertEqual(dns.get('role'), 'tabpanel')

    def test_ota_is_not_enabled_before_verification(self):
        doc = Document((ROOT / 'index.html').read_text())
        ota = next(attrs for _, attrs in doc.elements if attrs.get('id') == 'ota-install')
        self.assertEqual(ota.get('aria-disabled'), 'true')
        self.assertNotIn('href', ota)
    def test_shell_store_links_and_preview_controls(self):
        doc = Document((ROOT / 'index.html').read_text())
        links = {attrs.get('href') for _, attrs in doc.elements}
        for app_id in ('1473805438', '1543537943', '1436902243'):
            self.assertIn(f'https://apps.apple.com/app/id{app_id}', links)
        self.assertIn('preview-motion', doc.ids)
        self.assertIn('not device captures', ' '.join((ROOT / 'index.html').read_text().split()))

    def test_no_external_project_promotions(self):
        for name in ('index.html', 'workspace.html'):
            text = (ROOT / name).read_text()
            for domain in ('barismd.github.io', 'sideinstaller.net', 'altload.org',
                           'github.com/SideStore/', 'github.com/LiveContainer/', 'github.com/altstoreio/'):
                self.assertNotIn(domain, text)

    def test_workspace_handoff_requires_confirmation(self):
        doc = Document((ROOT / 'workspace.html').read_text())
        link = next(attrs for _, attrs in doc.elements if attrs.get('id') == 'handoff-open')
        self.assertIn('hidden', link)
        self.assertNotIn('href', link)
        self.assertEqual(sum('data-check' in attrs for _, attrs in doc.elements), 5)
        self.assertFalse(any(attrs.get('type') in ('password', 'file') for _, attrs in doc.elements))

    def test_no_fake_signing_inputs(self):
        doc = Document((ROOT / 'signer.html').read_text())
        self.assertFalse(any(attrs.get('type') == 'password' for _, attrs in doc.elements))
        self.assertIn('ipa-file', doc.ids)

if __name__ == '__main__':
    unittest.main()

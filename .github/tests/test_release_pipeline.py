import importlib.util
import json
from pathlib import Path
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / '.github/scripts'))
from ci_dashboard import dashboard
from release_notes import categorize, gallery, hero, render, sync_notes
from sync_release import channel_for_tag


class ReleasePipelineTests(unittest.TestCase):
    def test_notes_filter_noise_and_categorize_changes(self):
        commits = [('Dev', 'feat: Add certificate import'), ('Dev', 'feat(ui): Refine tab navigation'),
                   ('Dev', 'fix: Prevent signing crash'), ('dependabot[bot]', 'Update package'),
                   ('Dev', 'ci: Tune cache'), ('Dev', 'chore: Update metadata')]
        highlights, groups = categorize(commits)
        self.assertEqual(highlights, ['Add certificate import', 'Refine tab navigation'])
        self.assertEqual(groups['Fixes & Stability'], ['Prevent signing crash'])
        info = {'filename': 'SofuTest.ipa', 'size': 1_500_000, 'sha256': 'a' * 64}
        text = render('stable', info, commits, 'v1.0')
        for heading in ['Highlights', 'System & Signing', 'Design & Interface', 'Fixes & Stability', 'Package Verification']:
            self.assertIn('## ' + heading, text)
        self.assertNotIn('Tune cache', text)
        self.assertIn('1.50', text)
        self.assertIn('a' * 64, text)

    def test_gallery_requires_real_image_headers(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            with self.assertRaises(FileNotFoundError):
                gallery('owner/repo', 'v1.0', root)
            for name, magic in [('ui-walkthrough.gif', b'GIF89a'), ('light.png', b'\x89PNG\r\n\x1a\n'), ('dark.png', b'\x89PNG\r\n\x1a\n')]:
                (root / name).write_bytes(magic)
            text = gallery('owner/repo', 'v1.0', root)
            self.assertIn('releases/download/v1.0/ui-walkthrough.gif', text)
            self.assertIn('| Animated Walkthrough | Light Mode | Dark Mode |', text)
            (root / 'dark.png').write_text('not an image')
            with self.assertRaises(ValueError):
                gallery('owner/repo', 'v1.0', root)

    def test_hero_has_brand_version_channel_and_date(self):
        text = hero('owner/repo', 'abc123', 'beta', '1.2.3', '2026-12-04')
        for value in ['SufoStore 1.2.3', 'Beta', '2026-12-04', '/abc123/Docs/assets/release-banner.svg']:
            self.assertIn(value, text)
        self.assertNotIn('<img', render('beta', {'filename': 'App.ipa', 'size': 100, 'sha256': 'a' * 64}, [], 'beta-1.2.3'))

    def test_notes_sync_only_current_channel(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            from release_common import identity
            feed = {'apps': [{'bundleIdentifier': identity('stable')['bundle_id'], 'versions': [{'version': '2'}, {'version': '1'}]},
                             {'bundleIdentifier': 'other.app', 'versionDescription': 'Keep me'}]}
            (root / 'app-repo.json').write_text(json.dumps(feed))
            sync_notes(root, 'stable', 'Release text')
            result = json.loads((root / 'app-repo.json').read_text())
            self.assertEqual(result['apps'][0]['versions'][0]['versionDescription'], 'Release text')
            self.assertNotIn('versionDescription', result['apps'][0]['versions'][1])
            self.assertEqual(result['apps'][1]['versionDescription'], 'Keep me')
            self.assertEqual((root / 'RELEASE_NOTES.md').read_text(), 'Release text')

    def test_channel_tags(self):
        for tag, channel in [('v1.2.3', 'stable'), ('v1.2.3-beta.2', 'beta'), ('beta-1.2-5', 'beta'), ('dev-1.2-10', 'dev'), ('nightly-1-4', 'nightly')]:
            self.assertEqual(channel_for_tag(tag), channel)
        for tag in ['latest', '../private', 'v1.2-stable', 'dev-v1']:
            with self.assertRaises(ValueError):
                channel_for_tag(tag)

    def test_dashboard_fails_on_missing_success_artifacts(self):
        stages = {'preflight': {'result': 'success'}, 'device-ipa': {'result': 'skipped'}, 'simulator-qa': {'result': 'success'}}
        with tempfile.TemporaryDirectory() as folder:
            with self.assertRaises(ValueError):
                dashboard(stages, Path(folder), [])
            self.assertIn('Available', dashboard(stages, Path(folder), [{'name': 'ui-screenshots'}]))
            stages['device-ipa']['result'] = 'success'
            with self.assertRaises(ValueError):
                dashboard(stages, Path(folder), [{'name': 'ui-screenshots'}])

    def test_relay_uses_calls_not_token_generated_events(self):
        publish = (ROOT / '.github/workflows/publish-release.yml').read_text()
        self.assertIn('needs: [build, publish]', publish)
        self.assertIn('needs: [build, sign-ota]', publish)
        self.assertIn('softprops/action-gh-release@v2', publish)
        catalog = (ROOT / '.github/workflows/update-repo.yml').read_text()
        self.assertIn('needs: [sync]', catalog)
        self.assertIn('source-ref: ${{ needs.sync.outputs.commit }}', catalog)


if __name__ == '__main__':
    unittest.main()

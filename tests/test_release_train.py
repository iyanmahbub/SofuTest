"""Offline release-train identities, integrity, repair boundaries and sequential configuration."""
import hashlib
import importlib
import json
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys
import tempfile
import unittest
import zipfile

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'scripts'))
from release_common import identity, package_info
from configure_channel import configure
from ai_auto_healer import balanced, deterministic, safe_path, validate, redact
from generate_release_notes import generate, clean
from update_app_repo import update
from auto_maintenance import candidates
from preflight_audit import audit


def ipa(root,channel='stable',version='4.3.2'):
    config=identity(channel);path=root/config['filename']
    with zipfile.ZipFile(path,'w') as z:
        z.writestr('Payload/SofuTest.app/Info.plist',plistlib.dumps({'CFBundleIdentifier':config['bundle_id'],'CFBundleShortVersionString':version}))
    return path


class ReleaseTrainTests(unittest.TestCase):
    def test_channel_isolation_and_idempotency(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory)
            for name in ['RyukSign/Resources/Info.plist','RyukSign.xcodeproj/project.pbxproj',
                         'RyukSign/Supporting Files/RyukSign.entitlements','RyukSignWidgetExtension/RyukSignWidgetExtension.entitlements',
                         'RyukSign/Backend/AppIntents/SofuTestURLHandler.swift','RyukSignWidgetExtension/ExpiryWidgetSnapshot.swift',
                         'RyukSign/Backend/Observable/SelfUpdateManager.swift']:
                dest=root/name;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(ROOT/name,dest)
            for channel in ['nightly','dev','beta','stable','test-only']:
                c=configure(root,channel,'4.3.2',42)
                info=plistlib.loads((root/'RyukSign/Resources/Info.plist').read_bytes())
                self.assertEqual(info['CFBundleDisplayName'],c['display_name'])
                schemes=[s for t in info['CFBundleURLTypes'] for s in t['CFBundleURLSchemes']]
                self.assertEqual(set(schemes),{'feather', c['scheme']} if channel == 'stable' else {c['scheme']})
                project=(root/'RyukSign.xcodeproj/project.pbxproj').read_text()
                self.assertIn('PRODUCT_BUNDLE_IDENTIFIER = '+c['widget_id']+';',project)
                self.assertTrue(c['widget_id'].startswith(c['bundle_id']+'.'))
                handler=(root/'RyukSign/Backend/AppIntents/SofuTestURLHandler.swift').read_text()
                self.assertIn('== "'+c['scheme']+'"',handler)
                before={p:p.read_bytes() for p in root.rglob('*') if p.is_file()}
                configure(root,channel,'4.3.2',42)
                self.assertEqual(before,{p:p.read_bytes() for p in before})

    def test_package_checksum_notes_and_feed_snapshots(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory);path=ipa(root,'nightly')
            feed={'apps':[{'name':'Stable fixture','bundleIdentifier':identity('stable')['bundle_id'],'versions':[]}],'news':[]}
            (root/'app-repo.json').write_text(json.dumps(feed))
            url='https://github.com/iyanmahbub/SofuTest/releases/download/nightly-4.3.2-42/'+path.name
            info=update(root,path,'nightly',url,'2026-12-04T12:00:00Z')
            self.assertEqual(info['sha256'],hashlib.sha256(path.read_bytes()).hexdigest())
            self.assertEqual((root/'app-repo.json').read_bytes(),(root/'Docs/website/app-repo.json').read_bytes())
            data=json.loads((root/'app-repo.json').read_text());self.assertEqual(data['apps'][0],feed['apps'][0])
            update(root,path,'nightly',url)
            self.assertEqual(len(json.loads((root/'app-repo.json').read_text())['apps'][1]['versions']),1)
            notes=generate('nightly',[path],['feat: channel switch','perf: signing path','fix: OCSP freshness'],'Nightly preview')
            for s in [str(path.stat().st_size),info['sha256'],'Highlights & New Features','Signing Engine & Performance','Security, OCSP & Bug Fixes']:self.assertIn(s,notes)
            self.assertNotIn(chr(0x1f600),clean('release '+chr(0x1f600)))
            with self.assertRaises(ValueError):package_info(path,'dev')
            with self.assertRaises(ValueError):update(root,path,'nightly','https://evil.example/app.ipa')

    def test_healer_deterministic_and_safety_boundaries(self):
        text='struct Screen: View { var body: some View { Text("Test") } }\n'
        fixed=deterministic(text,["cannot find type 'View' in scope"])
        self.assertTrue(fixed.startswith('import SwiftUI\n'))
        self.assertEqual(deterministic(fixed,["cannot find type 'View' in scope"]),fixed)
        validate(text,fixed,'.swift',require_compiler=False)
        self.assertTrue(balanced('func f() { let x = "}" /* { */ }'))
        with self.assertRaises(ValueError):validate(text,'struct Other {}','.swift',False)
        with self.assertRaises(ValueError):safe_path(ROOT,'../outside.swift')
        self.assertNotIn('private-value',redact('let token = "private-value"'))
        # AI edits require an Apple compiler parser; braces alone cannot authorize a repair.
        from unittest.mock import patch
        with patch('ai_auto_healer.shutil.which',return_value=None):
            with self.assertRaises(ValueError):validate(text,fixed,'.swift')

    def test_ai_response_is_bounded_and_remote_failures_do_not_write(self):
        from unittest.mock import patch
        import io
        from ai_auto_healer import ai_repair
        payload={'choices':[{'message':{'content':json.dumps({'edits':[{'old':'let n: Int = "1"','new':'let n: Int = 1'}]})}}]}
        with patch.dict('os.environ',{'GITHUB_TOKEN':'synthetic-test-token'}), patch('ai_auto_healer.urllib.request.urlopen',return_value=io.BytesIO(json.dumps(payload).encode())) as request:
            after=ai_repair('let n: Int = "1"',["cannot convert type"],'configured-test-model')
            self.assertEqual(after,'let n: Int = 1')
            self.assertEqual(request.call_args[0][0].full_url,'https://models.inference.ai.azure.com/chat/completions')
        payload['choices'][0]['message']['content']=json.dumps({'edits':[{'old':'let n = 1','new':'system("bad")'}]})
        with patch.dict('os.environ',{'GITHUB_TOKEN':'synthetic-test-token'}), patch('ai_auto_healer.urllib.request.urlopen',return_value=io.BytesIO(json.dumps(payload).encode())):
            with self.assertRaises(ValueError):ai_repair('let n = 1',[],'configured-test-model')

    def test_pruning_preserves_stable_drafts_and_latest_five_per_channel(self):
        rows=[dict(tag_name=f'nightly-{i}',prerelease=True,draft=False,published_at=f'2026-12-{i+1:02d}') for i in range(8)]
        rows += [dict(tag_name='v4.3.2',prerelease=False),dict(tag_name='nightly-draft',prerelease=True,draft=True)]
        self.assertEqual(candidates(rows),['nightly-2','nightly-1','nightly-0'])

    def test_four_channel_train_is_gated_and_leaves_website_alone(self):
        train=(ROOT/'.github/workflows/auto-heal-release.yml').read_text()
        entry=(ROOT/'.github/workflows/release.yml').read_text()
        ci=(ROOT/'.github/workflows/native-simulator.yml').read_text()
        publish=(ROOT/'.github/workflows/publish-release.yml').read_text()
        for channel in ['dev','nightly','beta','stable']:
            self.assertIn(channel,entry)
            self.assertIn(channel,train)
        self.assertIn('schedule:',entry)
        self.assertIn("channel = 'nightly'",entry)
        self.assertIn('needs: [simulator-qa, device-ipa]',train)
        self.assertIn('needs: build',publish)
        self.assertIn('./.github/workflows/update-repo.yml',publish)
        self.assertIn('mirror_website=False',(ROOT/'.github/scripts/sync_release.py').read_text())
        self.assertNotIn('Docs/',train)
        self.assertNotIn('refs/heads/main',train)
        self.assertNotIn('--allow-ai',train)
        self.assertNotIn('[skip ci]',train)
        self.assertIn('CODE_SIGNING_ALLOWED=NO',ci)
        self.assertIn('-workspace RyukSign.xcworkspace',ci)
        self.assertIn('-scheme RyukSignTests',ci)
        self.assertIn('runs-on: macos-latest',ci)
        self.assertNotIn('--force',train)

    def test_root_only_feed_sync_preserves_website(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory);path=ipa(root,'beta')
            (root/'app-repo.json').write_text('{"apps":[]}')
            website=root/'Docs/website/app-repo.json'
            website.parent.mkdir(parents=True);website.write_text('untouched')
            result=update(root,path,'beta','https://github.com/iyanmahbub/SofuTest/releases/download/beta-4.3.2-42/'+path.name,mirror_website=False)
            self.assertEqual(result['size'],path.stat().st_size)
            self.assertEqual(website.read_text(),'untouched')

    def test_native_audit_inventory_and_local_submodule_warning(self):
        result=audit(ROOT)
        self.assertGreater(result['files']['.swift'],300)
        self.assertEqual(result['errors'],[])

    def test_release_note_sources_have_no_pictographs(self):
        for name in ['scripts/generate_release_notes.py','RELEASE_NOTES.md']:
            text=(ROOT/name).read_text()
            self.assertFalse(any(0x1f000<=ord(c)<=0x1ffff or 0x2600<=ord(c)<=0x27bf for c in text))

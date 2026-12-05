"""Companion selectors, portable installer behavior, and non-destructive integration."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class CompanionPortalTests(unittest.TestCase):
    def test_release_selector_uses_combined_asset_only(self):
        subprocess.run(['node', '-e', r'''
const {selectRelease}=require(process.argv[1]);
const assert=require('assert');
const asset=(name='LiveContainer+SideStore.ipa',url='https://github.com/LiveContainer/LiveContainer/releases/download/3.8/LiveContainer%2BSideStore.ipa')=>({name,browser_download_url:url});
const release=(tag,pre,assets,date='2026-01-01')=>({tag_name:tag,prerelease:pre,draft:false,published_at:date,assets});
let rows=[release('nightly',true,[asset()]),release('3.8',false,[asset()]),release('old',false,[asset()],'2025-01-01')];
assert.equal(selectRelease(rows,'stable').version,'3.8');
assert.equal(selectRelease(rows,'nightly').version,'nightly');
assert.equal(selectRelease([release('new',false,[asset('LiveContainer.ipa')])],'stable'),null);
assert.equal(selectRelease([release('bad',false,[asset(undefined,'https://evil.example/LiveContainer%2BSideStore.ipa')])],'stable'),null);
assert.equal(selectRelease([{...rows[1],draft:true}],'stable'),null);
assert.equal(selectRelease({message:'rate limited'},'stable'),null);
assert.equal(selectRelease([release('nightly',true,[asset()])],'stable'),null);
''', str(ROOT / 'Docs/assets/js/companions.js')], check=True)

    def installer(self, *, mode='ok', existing=False):
        with tempfile.TemporaryDirectory(prefix='sofu test ') as directory:
            work = Path(directory)
            (work / 'Documents').mkdir()
            (work / 'bin').mkdir()
            curl = work / 'bin/curl'
            curl.write_text('''#!/bin/sh
out=''; url=''
while [ "$#" -gt 0 ]; do
 case "$1" in -o) out=$2; shift 2;; https://*) url=$1; shift;; *) shift;; esac
done
case "$url" in
 */releases/latest)
  [ "$TEST_MODE" != api-fail ] || exit 22
  printf '%s' '{"assets":[{"browser_download_url":"https://github.com/iyanmahbub/SofuTest/releases/download/v1/RyukSign.ipa"},{"browser_download_url":"https://github.com/iyanmahbub/SofuTest/releases/download/v1/SofuTest-Signed.ipa"}]}' > "$out";;
 */RyukSign.ipa) [ "$TEST_MODE" != fallback ] || exit 22; printf 'PK\\003\\004test' > "$out";;
 */SofuTest-Signed.ipa) printf 'PK\\003\\004signed' > "$out";;
 *) exit 1;;
esac
[ "$TEST_MODE" != corrupt ] || printf 'not an IPA' > "$out"
''')
            curl.chmod(0o755)
            output = work / 'Documents/SofuTest.ipa'
            if existing: output.write_text('original')
            env = {**os.environ, 'HOME':str(work), 'PATH':str(work/'bin')+':'+os.environ['PATH'], 'TEST_MODE':mode}
            result = subprocess.run(['sh',str(ROOT/'Docs/methods/install.sh')],env=env,text=True,capture_output=True,cwd=work)
            return result, output.read_bytes() if output.exists() else None

    def test_installer_documents_and_exclusive_output(self):
        result, data = self.installer()
        self.assertEqual(result.returncode,0,result.stderr)
        self.assertTrue(data.startswith(b'PK\x03\x04'))
        result, data = self.installer(existing=True)
        self.assertNotEqual(result.returncode,0)
        self.assertEqual(data,b'original')

    def test_installer_signed_fallback_and_corrupt_rejection(self):
        for mode in ['fallback','api-fail']:
            result, data = self.installer(mode=mode)
            self.assertEqual(result.returncode,0,result.stderr)
            self.assertEqual(data,b'PK\x03\x04signed')
        result, data = self.installer(mode='corrupt')
        self.assertNotEqual(result.returncode,0)
        self.assertIsNone(data)

    @unittest.skipUnless(os.name == 'posix', 'requires a local POSIX pseudo-terminal')
    def test_pairing_handoff_requires_consent_and_encodes_base64(self):
        import base64
        import pty
        import select
        import time
        from urllib.parse import urlsplit, parse_qs
        with tempfile.TemporaryDirectory(prefix='sofu pairing ') as directory:
            work = Path(directory)
            (work/'bin').mkdir()
            (work/'Documents').mkdir()
            record = bytes(range(255))  # Synthetic encoding fixture, not a real pairing identity.
            (work/'Documents/RPPairing.plist').write_bytes(record)
            (work/'bin/curl').write_text('''#!/bin/sh
out=''; url=''
while [ "$#" -gt 0 ]; do case "$1" in -o) out=$2; shift 2;; https://*) url=$1; shift;; *) shift;; esac; done
case "$url" in */releases/latest) printf '%s' '{"browser_download_url":"https://github.com/iyanmahbub/SofuTest/releases/download/v1/RyukSign.ipa"}' > "$out";; *) printf 'PK\\003\\004fixture' > "$out";; esac
''')
            (work/'bin/open').write_text('#!/bin/sh\nprintf "%s\\n" "$1" >> "$HOME/handoffs"\n')
            for name in ['curl','open']: (work/'bin'/name).chmod(0o755)
            env = {**os.environ, 'HOME': str(work), 'TERM_PROGRAM': 'a-Shell', 'PATH':str(work/'bin')+':'+os.environ['PATH']}
            pid, fd = pty.fork()
            if pid == 0:
                os.chdir(work)
                os.execve('/bin/sh',['sh',str(ROOT/'Docs/methods/install.sh'),'--pairing'],env)
            transcript=b''
            sent=False
            deadline=time.monotonic()+10
            status=None
            try:
                while time.monotonic()<deadline:
                    ready,_,_=select.select([fd],[],[],0.1)
                    if ready:
                        try: chunk=os.read(fd,65536)
                        except OSError: break
                        if not chunk: break
                        transcript+=chunk
                        if b'Type YES:' in transcript and not sent:
                            self.assertFalse((work/'handoffs').exists())
                            os.write(fd,b'YES\n');sent=True
                _,status=os.waitpid(pid,0)
            finally:
                os.close(fd)
                if status is None:
                    import signal
                    os.kill(pid,signal.SIGKILL)
                    os.waitpid(pid,0)
            self.assertEqual(os.waitstatus_to_exitcode(status),0,transcript.decode(errors='replace'))
            urls=(work/'handoffs').read_text().splitlines()
            self.assertEqual(len(urls),2)
            self.assertIn('%2B',urls[0]); self.assertIn('%2F',urls[0])
            encoded=parse_qs(urlsplit(urls[0]).query)['data'][0]
            self.assertEqual(base64.b64decode(encoded),record)
            self.assertNotIn(encoded.encode(),transcript)
            self.assertEqual(urlsplit(urls[1]).netloc,'install')

    def test_native_additions_preserve_existing_methods(self):
        import re
        manager_path = ROOT/'RyukSign/Backend/LiveContainer/LiveContainerManager.swift'
        manager = manager_path.read_text()
        for name in ['saveFolderBookmark', 'scanSavedFolder', 'launch', 'send']:
            self.assertRegex(manager, r'func\s+'+name+r'\s*\(')
        view = (ROOT/'RyukSign/Views/Library/LiveContainerSectionView.swift').read_text()
        for marker in ['LiveContainer Guest Apps', '_manager.saveFolderBookmark(url)',
                       '_manager.launch(app: app)', '.fileImporter(']:
            self.assertIn(marker, view)
        manager=(ROOT/'RyukSign/Backend/LiveContainer/LiveContainerManager.swift').read_text()
        self.assertIn('DownloadManager.shared.startDownload',manager)
        self.assertIn('$0.name == "LiveContainer+SideStore.ipa"',manager)

    def test_methods_keep_identical_published_urls(self):
        import importlib.util
        spec=importlib.util.spec_from_file_location('portal',ROOT/'scripts/build_portal.py')
        module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
        with tempfile.TemporaryDirectory() as directory:
            output=module.build(directory)
            for name in ['install.sh','manifest.plist','NovaDNS-Dynamic.mobileconfig']:
                if name == 'install.sh':
                    self.assertIn('head -c 4', (output/name).read_text())
                    self.assertIn('--store', (output/name).read_text())
                    self.assertIn('sufostore://', (output/name).read_text())
                else:
                    self.assertEqual((output/name).read_bytes(),(ROOT/'Docs/methods'/name).read_bytes())
            self.assertEqual(json.loads((output/'cert-status.json').read_text())['schemaVersion'],2)

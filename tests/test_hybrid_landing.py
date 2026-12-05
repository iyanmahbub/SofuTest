"""Non-destructive hybrid landing and portable a-Shell installer regressions."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class HybridLandingTests(unittest.TestCase):
    def test_channels_preview_sharing_and_existing_controls_coexist(self):
        html = (ROOT/'Docs/website/index.html').read_text()
        for hook in ['data-channel="stable"','data-channel="nightly"','data-channel="dev"',
                     'id="channel-download"','id="recommended-command"','id="landing-qr"',
                     'id="channel-sha"','id="portal-share"','data-walkthrough="2"',
                     'id="curl-command"','id="wget-command"','id="release-version"',
                     'id="ipa-download"','id="preview-search"','id="preferences-dialog"']:
            self.assertIn(hook,html)
        script = (ROOT/'Docs/assets/js/landing.js').read_text()
        for hook in ["./app-repo.json",'P.releaseAsset','No package published for this channel yet.',
                     'navigator.share','createElementNS','visibilitychange','prefers-reduced-motion',
                     'IntersectionObserver','sofu-preview-mode','sofutest:language']:
            self.assertIn(hook,script)
        css = (ROOT/'Docs/website/styles.css').read_text()
        self.assertIn('backdrop-filter: blur(24px)',css)
        self.assertIn('data-copy-state',css)

    def test_installer_magic_has_no_od_dependency(self):
        script = (ROOT/'Docs/methods/install.sh').read_text()
        self.assertNotIn('od -An',script)
        self.assertIn('head -c 4 "$WORK/download.ipa"',script)
        self.assertIn("EXPECTED_MAGIC=$(printf 'PK\\003\\004')",script)
        subprocess.run(['sh','-n',str(ROOT/'Docs/methods/install.sh')],check=True)

    def test_ashell_mini_creates_documents_and_downloads_without_od(self):
        with tempfile.TemporaryDirectory(prefix='sofu mini ') as directory:
            root=Path(directory);bin_dir=root/'bin';bin_dir.mkdir()
            (bin_dir/'curl').write_text('''#!/bin/sh
out=''; url=''
while [ "$#" -gt 0 ]; do case "$1" in -o) out=$2; shift 2;; https://*) url=$1; shift;; *) shift;; esac; done
case "$url" in */releases/latest) printf '%s' '{"browser_download_url":"https://github.com/iyanmahbub/SofuTest/releases/download/v1/RyukSign.ipa"}' > "$out";; *) printf 'PK\\003\\004fixture' > "$out";; esac
''')
            (bin_dir/'od').write_text('#!/bin/sh\necho unexpected-od >&2\nexit 99\n')
            (bin_dir/'open').write_text('#!/bin/sh\nexit 0\n')
            for path in bin_dir.iterdir():path.chmod(0o755)
            env={**os.environ,'HOME':str(root),'TERM_PROGRAM':'a-Shell mini','PATH':str(bin_dir)+':'+os.environ['PATH']}
            result=subprocess.run(['sh',str(ROOT/'Docs/methods/install.sh')],cwd=root,env=env,text=True,capture_output=True)
            self.assertEqual(result.returncode,0,result.stderr)
            self.assertEqual((root/'Documents/SofuTest.ipa').read_bytes(),b'PK\x03\x04fixture')
            self.assertNotIn('unexpected-od',result.stderr)

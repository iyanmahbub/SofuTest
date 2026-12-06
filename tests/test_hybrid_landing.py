"""Landing-page controls and a-Shell download tests."""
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

    def test_config_drives_build_identity_and_runtime(self):
        import importlib.util
        import json
        import tarfile
        spec=importlib.util.spec_from_file_location('portal_build',ROOT/'scripts/build_portal.py')
        module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
        config=json.loads((ROOT/'Docs/website/site-config.json').read_text())
        with tempfile.TemporaryDirectory() as directory:
            output=module.build(directory)
            self.assertIn(config['brand'],(output/'index.html').read_text())
            self.assertIn(config['scheme'],(output/'app.js').read_text())
            self.assertIn(config['baseURL'],(output/'assets/runtime-install.py').read_text())
            self.assertEqual((output/'assets/store-runtime.tar.gz').read_bytes()[4:8], b'\0' * 4)
            with tarfile.open(output/'assets/store-runtime.tar.gz') as archive:
                prefix=config['runtimeCommand']+'/'
                self.assertIn(prefix+'command.py',archive.getnames())
                self.assertIn(prefix+'certs/AppleRootCA.cer',archive.getnames())
                self.assertIn(prefix+'certs/AppleRootCAG3.cer',archive.getnames())
                server=archive.extractfile(prefix+'web.py').read().decode()
                self.assertIn('127.0.0.1',server)
                self.assertIn('if key != web.key',server)
                self.assertIn('LICENSE',archive.getnames())
                self.assertIn(config['baseURL']+config['releaseFeed'],archive.extractfile(prefix+'store.py').read().decode())
                self.assertIn('Rerun the portal install command',archive.extractfile(prefix+'update.py').read().decode())

    def test_sheet_never_claims_device_success_from_a_timer(self):
        script=(ROOT/'Docs/assets/js/sufo-store.js').read_text()
        self.assertIn('not installation confirmation',script)
        self.assertIn('store-cancel',script)
        self.assertIn('store-settings-links',script)
        self.assertNotIn('setInterval',script)
        self.assertNotIn('Apple ID password',script)
        for hook in ('local','bootstrap','certificate'):
            self.assertIn('data-store-track="'+hook+'"',script)

    def test_identity_can_change_without_editing_ui_sources(self):
        import json
        from scripts.configure_store import configure
        config=json.loads((ROOT/'Docs/website/site-config.json').read_text())
        config.update(brand='Example Store',scheme='example-store://',repository='owner/releases',baseURL='https://example.com/store/')
        config['bundles']={channel:'com.example.store'+('' if channel=='stable' else '.'+channel) for channel in ('stable','nightly','dev')}
        with tempfile.TemporaryDirectory() as directory:
            output=Path(directory);(output/'assets').mkdir()
            (output/'index.html').write_text('<title>SofuTest</title> sofutest://install ryuk2.anoxclan.com.nightly https://iyanmahbub.github.io/SofuTest/ https://github.com/iyanmahbub/SofuTest/releases/download/v1/SofuTest.ipa')
            configure(output,config)
            text=(output/'index.html').read_text()
            for expected in ('Example Store','example-store://','com.example.store.nightly','https://example.com/store/','owner/releases/releases/download/v1/SofuTest.ipa'):
                self.assertIn(expected,text)

    def test_runtime_installer_checks_archive_and_keeps_existing_data(self):
        import hashlib
        import importlib.util
        import io
        import json
        import tarfile
        from unittest.mock import patch
        spec=importlib.util.spec_from_file_location('runtime_install',ROOT/'Docs/assets/runtime-install.py')
        installer=importlib.util.module_from_spec(spec);spec.loader.exec_module(installer)
        buffer=io.BytesIO()
        with tarfile.open(fileobj=buffer,mode='w:gz') as archive:
            data=b'#!/usr/bin/env python3\nprint("local fixture")\n'
            member=tarfile.TarInfo('sufostore/command.py');member.size=len(data)
            archive.addfile(member,io.BytesIO(data))
        blob=buffer.getvalue()
        replies={'site-config.json':json.dumps({'runtimeCommand':'sufostore','brand':'SufoStore'}).encode(),
                 'assets/store-runtime.tar.gz':blob,
                 'assets/store-runtime.sha256':hashlib.sha256(blob).hexdigest().encode()}
        with tempfile.TemporaryDirectory() as directory, patch.object(installer,'fetch',side_effect=lambda name,limit:replies[name]), patch.object(installer.Path,'home',return_value=Path(directory)):
            home=Path(directory)/'Documents/.sufostore';home.mkdir(parents=True)
            (home/'pairing-private').write_text('keep locally')
            installer.main()
            self.assertTrue((Path(directory)/'Documents/bin/sufostore').is_file())
            self.assertEqual((home/'pairing-private').read_text(),'keep locally')
            replies['assets/store-runtime.sha256']=b'0'*64
            with self.assertRaisesRegex(ValueError,'checksum'):
                installer.main()

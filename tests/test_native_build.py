"""Native target structure, privacy declarations and simulator CI contracts."""
import collections
import json
from pathlib import Path
import plistlib
import re
import unittest
import xml.etree.ElementTree as ET

ROOT=Path(__file__).resolve().parents[1]


class NativeBuildTests(unittest.TestCase):
    def test_backend_top_level_type_names_are_unique(self):
        declarations=collections.defaultdict(list)
        for path in (ROOT/'RyukSign/Backend').rglob('*.swift'):
            for name in re.findall(r'^(?:(?:final|public|private|internal|open)\s+)*(?:class|struct|enum|actor|protocol)\s+(\w+)',path.read_text(),re.M):
                declarations[name].append(str(path.relative_to(ROOT)))
        self.assertEqual({name:paths for name,paths in declarations.items() if len(paths)>1},{})

    def test_app_swift_basenames_are_unique(self):
        names=collections.Counter(path.name for path in (ROOT/"RyukSign").rglob("*.swift"))
        self.assertEqual({name:count for name,count in names.items() if count>1},{})

    def test_direct_ipa_has_no_app_privacy_manifest(self):
        self.assertFalse((ROOT/'RyukSign/Resources/PrivacyInfo.xcprivacy').exists())
        project=(ROOT/'RyukSign.xcodeproj/project.pbxproj').read_text()
        self.assertIn('PBXFileSystemSynchronizedRootGroup',project)
        self.assertNotIn('PrivacyInfo.xcprivacy',project)
        self.assertNotIn('AppleTVOS18.2.sdk',project)
        self.assertNotRegex(project,r'CURRENT_PROJECT_VERSION = [a-f0-9]{40};')
        defined=set(re.findall(r'^\s*([A-F0-9]{24}) /\*.*?\*/ =',project,re.M))
        referenced=set(re.findall(r'\b([A-F0-9]{24}) /\*',project))
        self.assertEqual(referenced-defined,set())

    def test_workspace_lock_and_entitlements(self):
        canonical=ROOT/'RyukSign.xcworkspace/xcshareddata/swiftpm/Package.resolved'
        pins=json.loads(canonical.read_text())['pins']
        self.assertEqual(len(pins),len({pin['identity'] for pin in pins}))
        self.assertFalse((ROOT/'RyukSign.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved').exists())
        workspace=ET.parse(ROOT/'RyukSign.xcworkspace/contents.xcworkspacedata')
        refs={node.attrib['location'] for node in workspace.findall('FileRef')}
        for name in ['AltSourceKit','NimbleKit','IDeviceKitten']:
            self.assertIn('group:'+name,refs)
        entitlements=plistlib.loads((ROOT/'RyukSign/Supporting Files/RyukSign.entitlements').read_bytes())
        self.assertEqual(entitlements['com.apple.security.application-groups'],['group.ryuk2.anoxclan.com'])
        self.assertTrue(all(':' in domain for domain in entitlements['com.apple.developer.associated-domains']))

    def test_tests_do_not_import_missing_modules_or_fetch_live_repositories(self):
        source=(ROOT/'RyukSignTests/RyukSignTests.swift').read_text()
        self.assertNotIn('import Esign',source)
        self.assertNotIn('URLSession',source)
        scheme=ET.parse(ROOT/'RyukSign.xcodeproj/xcshareddata/xcschemes/RyukSignTests.xcscheme')
        self.assertTrue(scheme.findall('./BuildAction/BuildActionEntries/BuildActionEntry'))
        self.assertTrue(scheme.findall('./TestAction/Testables/TestableReference'))

    def test_ci_has_parallel_gates_and_cached_device_artifact(self):
        source=(ROOT/'.github/workflows/ci-test-build.yml').read_text()
        device=(ROOT/'.github/workflows/native-device.yml').read_text()
        simulator=(ROOT/'.github/workflows/native-simulator.yml').read_text()
        cache=(ROOT/'.github/actions/xcode-cache/action.yml').read_text()
        self.assertIn('cancel-in-progress: true',source)
        self.assertIn("'Docs/**'",source)
        self.assertIn('  device-ipa:', source)
        self.assertIn('  simulator-qa:', source)
        self.assertIn('actions/cache/restore@v4',cache)
        self.assertIn('git ls-tree HEAD Zsign IDeviceKitten',cache)
        self.assertIn('ARCHS="$(uname -m)" ONLY_ACTIVE_ARCH=YES',simulator)
        self.assertIn('build-for-testing',simulator)
        self.assertIn("-destination 'generic/platform=iOS'",device)
        self.assertIn('python3 scripts/package_release.py --channel stable',device)
        self.assertIn('name: device-test-ipa-${{ github.sha }}',device)
        self.assertIn('SHA256SUMS',device)

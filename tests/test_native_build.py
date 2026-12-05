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

    def test_privacy_manifest_is_an_automatic_app_resource(self):
        manifest=plistlib.loads((ROOT/'RyukSign/Resources/PrivacyInfo.xcprivacy').read_bytes())
        self.assertFalse(manifest['NSPrivacyTracking'])
        APIs={entry['NSPrivacyAccessedAPIType']:entry['NSPrivacyAccessedAPITypeReasons'] for entry in manifest['NSPrivacyAccessedAPITypes']}
        for category in ('UserDefaults','FileTimestamp','DiskSpace','SystemBootTime'):
            self.assertTrue(APIs['NSPrivacyAccessedAPICategory'+category])
        project=(ROOT/'RyukSign.xcodeproj/project.pbxproj').read_text()
        self.assertIn('PBXFileSystemSynchronizedRootGroup',project)
        self.assertNotIn('Resources/PrivacyInfo.xcprivacy,',project)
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

    def test_ci_caches_and_publishes_a_device_ipa_without_duplicate_pr_builds(self):
        source=(ROOT/'.github/workflows/ci-test-build.yml').read_text()
        self.assertIn("github.event.pull_request.head.repo.full_name != github.repository",source)
        self.assertIn('group: native-ci-${{ github.head_ref || github.ref_name }}',source)
        self.assertIn('actions/cache/restore@v5',source)
        self.assertIn('actions/cache/save@v5',source)
        self.assertIn('ARCHS=arm64 ONLY_ACTIVE_ARCH=YES',source)
        self.assertIn("-destination 'generic/platform=iOS'",source)
        self.assertIn('python3 scripts/package_release.py --channel stable',source)
        self.assertIn('name: device-test-ipa-${{ github.sha }}',source)
        self.assertIn('SHA256SUMS',source)
        self.assertNotIn('Docs/',source)

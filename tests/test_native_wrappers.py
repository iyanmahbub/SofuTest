"""Source-contract regression checks, not native runtime tests."""
import pathlib
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
def read(path):
    return (ROOT / 'RyukSign' / path).read_text()

class NativeWrapperTests(unittest.TestCase):
    def test_primary_root_and_legacy_guard(self):
        self.assertEqual(read('RyukSignApp.swift').count('SofuModularRootView(legacy:'), 2)
        self.assertIn('if legacyOnly { content }', read('Views/Modular/SofuModularRootView.swift'))
    def test_no_existing_swift_lines_removed(self):
        paths = subprocess.check_output(['git', 'diff', '--name-only', 'HEAD', '--', 'RyukSign', 'RyukSignWidgetExtension'], cwd=ROOT, text=True).splitlines()
        for path in paths:
            old = subprocess.check_output(['git', 'show', 'HEAD:' + path], cwd=ROOT, text=True)
            new = iter((ROOT / path).read_text().splitlines())
            for line in old.splitlines():
                self.assertTrue(any(candidate == line for candidate in new), (path, line))
    def test_unavailable_engines_are_explicit(self):
        self.assertIn('guard let adapter else', read('Backend/Server/JITEnablerService.swift'))
        self.assertIn('No builds or download progress are fabricated', read('Views/Sources/AppStoreFetcherView.swift'))
    def test_report_limits_and_scope(self):
        report = read('Views/Modular/IPAInspectorReportView.swift')
        for marker in ['count <= 64', '65536 - header.count', 'startAccessingSecurityScopedResource', 'No arm64', 'not a malware verdict']:
            self.assertIn(marker, report)
    def test_failover_preserves_session(self):
        self.assertIn('Date().addingTimeInterval(60)', read('Backend/AppleID/ODAnisette.swift'))
        self.assertIn('isTransientEndpointFailure(error), !isLast', read('Backend/AppleID/ODAppleIDManager.swift'))

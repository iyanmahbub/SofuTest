"""Native wiring regressions; compilation and behavior run in macOS CI."""
from pathlib import Path
import plistlib
import unittest

ROOT = Path(__file__).resolve().parents[1]


class NativeStorePolishTests(unittest.TestCase):
    def test_core_navigation_and_settings_avatar(self):
        root = (ROOT/'RyukSign/Views/Modular/SofuModularRootView.swift').read_text()
        self.assertIn('role: .search', root)
        self.assertIn('[.home, .store, .library, .certificates]', root)
        self.assertNotIn('circle("Settings"', root)
        self.assertNotIn('Section("Modular workspace")', root)
        avatar = (ROOT/'RyukSign/Views/Modular/HomeDashboardView.swift').read_text()
        self.assertIn('@ObservedObject private var manager = ODAppleIDManager.shared', avatar)
        self.assertIn('.sheet(isPresented: $settings) { SettingsView() }', avatar)

    def test_account_switch_restores_credentials_not_just_display(self):
        source = (ROOT/'RyukSign/Backend/AppleID/ODAppleIDManager.swift').read_text()
        self.assertIn('for key in Self.sessionKeys { ODKeychain.set(saved.values[key], for: key) }', source)
        for key in ['Key.authSession', 'Key.password', 'Key.account', 'Key.certificate', 'Key.p12', 'Key.p12Password']:
            self.assertIn(key, source)
        self.assertIn('UserDefaults.standard.set(saved.server, forKey: ODAnisetteServers.sessionServerKey)', source)
        self.assertIn('!isSigningOperationActive, !isWorking', source)

    def test_get_and_library_use_existing_engines(self):
        button = (ROOT/'RyukSign/Views/Odysseus/Discover/ODGetButton.swift').read_text()
        for action in ['Customize & Sign', 'Install to LiveContainer', 'Download IPA Only', 'Version History']:
            self.assertIn(action, button)
        library = (ROOT/'RyukSign/Views/Library/LibraryView.swift').read_text()
        for token in ['checklist', 'wand.and.stars', 'ellipsis.circle', 'LiveContainerSectionView()', 'BatchSigningView', 'bulkDeleteSelectedApps']:
            self.assertIn(token, library)
        pipeline = (ROOT/'RyukSign/Backend/Odysseus/ODSignPipeline.swift').read_text()
        self.assertIn('startDownload(for: app, then: .keep)', pipeline)
        self.assertIn('SofuCertificatePairReview.validate', pipeline)
        self.assertIn('volumeAvailableCapacityForImportantUsageKey', pipeline)
        self.assertIn('InstallQueue.shared.enqueue(signed, presentsSheet: false)', pipeline)
        downloads = (ROOT/'RyukSign/Backend/Observable/DownloadManager.swift').read_text()
        self.assertIn('ODSignPipeline.shared.acceptImported(uuid: uuid, downloadID: download.id)', downloads)
        self.assertIn('ODSignPipeline.shared.downloadFailed', downloads)

    def test_manifest_and_display_identity(self):
        manifest = plistlib.loads((ROOT/'RyukSign/Resources/PrivacyInfo.xcprivacy').read_bytes())
        self.assertFalse(manifest['NSPrivacyTracking'])
        self.assertTrue(manifest['NSPrivacyAccessedAPITypes'])
        project = (ROOT/'RyukSign.xcodeproj/project.pbxproj').read_text()
        self.assertIn('PBXFileSystemSynchronizedRootGroup', project)
        self.assertIn('INFOPLIST_KEY_CFBundleDisplayName = SufoStore;', project)

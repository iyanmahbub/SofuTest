from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
def read(path):
    return (ROOT / path).read_text()

class NativeIntegrationContracts(unittest.TestCase):
    def test_settings_has_one_native_automation_section(self):
        settings = read('RyukSign/Views/Settings/SettingsView.swift')
        self.assertEqual(settings.count('SofuAutomationSettingsSection()'), 1)
        self.assertLess(settings.index('SofuAutomationSettingsSection()'), settings.index('NBSection(.localized("Certificates"))'))
        for stale in ['SofuModularSettingsLinks()', 'Auto-Update Controls', 'Revoked Certificate Policy', 'Appearance & Storage']:
            self.assertNotIn(stale, settings)
        self.assertIn('Signing & Runtime', settings)
        self.assertIn('Button("Done") { dismiss() }', settings)

    def test_primary_settings_uses_symbols_not_emoji(self):
        for path in ['RyukSign/Views/Settings/SettingsView.swift', 'RyukSign/Views/Settings/UpdateSchedulingControlsSections.swift']:
            text = read(path)
            self.assertFalse(any(0x1F300 <= ord(ch) <= 0x1FAFF or 0x2600 <= ord(ch) <= 0x27BF for ch in text), path)
        self.assertIn('SufoStore Updates', read('RyukSign/Views/Settings/SettingsPage.swift'))

    def test_arrival_collection_does_not_intercept_store_get(self):
        text = read('RyukSign/Backend/Observable/DownloadManager.swift')
        self.assertLess(text.index('ODSignPipeline.shared.acceptImported'), text.index('SofuArrivalInbox.shared.collects'))
        self.assertIn('download.action == nil, SofuArrivalInbox.shared.collects', text)
        self.assertIn('BatchSigningView(apps: inbox.apps, mode: .sign)', read('RyukSign/Views/Settings/SofuArrivalSettingsView.swift'))

    def test_account_refresh_uses_existing_pipeline_and_foreground_consent(self):
        text = read('RyukSign/Backend/AppleID/SofuAccountRefreshCoordinator.swift')
        self.assertIn('UIApplication.shared.applicationState == .active', text)
        self.assertIn('ODSignPipeline.shared.sign(app, options: options, identity: .appleID, preservingBundleIdentifier: !reassigning)', text)
        self.assertIn('options.post_deleteAppAfterSigned = false', text)
        self.assertIn('manager.account?.appleID.caseInsensitiveCompare(accountID) == .orderedSame', text)
        self.assertIn('manager.switchActiveAccount(to: previous)', text)

    def test_search_orb_supports_accessibility(self):
        text = read('NimbleKit/Sources/NimbleViews/Views/NBSearchOrb.swift')
        self.assertIn('accessibilityReduceTransparency', text)
        self.assertIn('content.glassEffect', text)
        self.assertIn('content.background(.ultraThinMaterial', text)
        self.assertIn('.accessibilityLabel(Text("Search"))', text)

    def test_widget_visible_branding_and_snapshot_schema(self):
        widget = read('RyukSignWidgetExtension/ExpiryStatusWidget.swift')
        self.assertNotIn('Open SofuTest', widget)
        self.assertIn('SufoStore ·', widget)
        self.assertEqual(read('RyukSignWidgetExtension/ExpiryWidgetSnapshot.swift'), read('RyukSign/Backend/PowerTools/ExpiryWidgetSnapshot.swift'))

    def test_refresh_preserves_bundle_identity_and_ignores_superseded_records(self):
        pipeline = read('RyukSign/Backend/Odysseus/ODSignPipeline.swift')
        manager = read('RyukSign/Backend/AppleID/ODAppleIDManager.swift')
        self.assertIn('if !preservingBundleIdentifier, let base', pipeline)
        self.assertIn('if !preservingBundleIdentifier, UserDefaults.standard.bool(forKey: ODPrefs.appleIDAppendTeamID)', manager)
        self.assertIn('prior.expiration >= info.expiration', manager)
        self.assertIn('guard !signedUUID.isEmpty else', pipeline)

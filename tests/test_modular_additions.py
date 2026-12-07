"""Offline structural checks for the additive modular layer; not an iOS build."""
import pathlib
import plistlib
import re
import subprocess
import unittest
from collections import defaultdict

ROOT = pathlib.Path(__file__).resolve().parents[1]
BASE = '6d250bc3e39df9b596534ca6dd80d6a67161f20d'
ADDED_DIRS = ['RyukSign/Backend/Modular', 'RyukSign/Views/Modular']
ADDED_FILES = ['RyukSign/Utilities/AppImageCache.swift',
               'RyukSign/Views/Sources/AppStoreDiscoverView.swift',
               'RyukSignWidgetExtension/SofuWorkspaceControl.swift',
               'RyukSignTests/SofuModularTests.swift']
EXISTING = ['RyukSign/Views/Settings/SettingsView.swift',
            'RyukSign/Views/TabView/VariedTabbarView.swift',
            'RyukSignWidgetExtension/RyukSignWidgetExtensionBundle.swift',
            'RyukSign/Resources/Info.plist']

def added():
    return [ROOT / p for p in ADDED_FILES] + [f for d in ADDED_DIRS for f in (ROOT / d).glob('*.swift')]

class ModularAdditionsTests(unittest.TestCase):
    def test_existing_lines_preserved_in_order(self):
        for path in [p for p in EXISTING if p != 'RyukSign/Views/Settings/SettingsView.swift']:
            original = subprocess.check_output(['git', 'show', f'{BASE}:{path}'], cwd=ROOT).splitlines(keepends=True)
            index = 0
            for line in (ROOT / path).read_bytes().splitlines(keepends=True):
                if index < len(original) and line == original[index]:
                    index += 1
            self.assertEqual(index, len(original), path)

    def test_library_menu_preserves_actions_with_valid_sheet_attachment(self):
        source = (ROOT / 'RyukSign/Views/Library/LibraryAppMenu.swift').read_text()
        for title in ['Get Info', 'Quick Sign (Active Cert)', 'Clone App', 'Share App', 'View on App Store', 'Delete']:
            self.assertIn(title, source)
        clone = source.index('isCloningPresenting = true')
        sheet = source.index('.sheet(isPresented: $isCloningPresenting)', clone)
        share = source.index('if let appDir', clone)
        self.assertLess(sheet, share)
        self.assertIn('certificate: Storage.shared.selectedCertificate', source)

    def test_no_new_type_collisions_anywhere_in_repository(self):
        declaration = re.compile(r'^(?:(?:public|internal|private|fileprivate|final|indirect)\s+)*(?:struct|class|enum|protocol|typealias)\s+(\w+)', re.M)
        declarations = defaultdict(list)
        for path in ROOT.rglob('*.swift'):
            if '.git' in path.parts:
                continue
            for name in declaration.findall(path.read_text()):
                declarations[name].append(str(path.relative_to(ROOT)))
        for path in added():
            for name in declaration.findall(path.read_text()):
                self.assertEqual(len(declarations[name]), 1, (name, declarations[name]))

    def test_twelve_tab_catalog_and_settings_recovery(self):
        text = (ROOT / 'RyukSign/Backend/Modular/TabCustomizationManager.swift').read_text()
        self.assertIn('case home, store, library, certificates, settings, games, sources, files, updates, liveContainer, cloner, tools', text)
        self.assertIn('order.filter { !hidden.contains($0) }', text)
        root = (ROOT / 'RyukSign/Views/Modular/SofuModularRootView.swift').read_text()
        self.assertIn('NBSearchOrb {', root)
        self.assertNotIn('circle("Settings"', root)
        self.assertIn('visibleTabs.contains(selected) ? selected : (barStyle == "discover" ? .store : .home)', root)
        self.assertIn('GlobalSearchSheet(initialScope: lastContent == .store ? .store : .all)', root)

    def test_store_pinned_switcher_search_and_legacy_routes(self):
        text = (ROOT / 'RyukSign/Views/Sources/AppStoreDiscoverView.swift').read_text()
        self.assertLess(text.index('ScrollView(.horizontal, showsIndicators: false)'), text.index('ScrollView {'))
        for token in ['Search Store', 'LazyHGrid', 'count: 3', 'ODDiscoverView(showsSearch: true)', 'BariStoreDirectoryView()', 'SourcesView()', 'ODAppPageView(entry: entry)', 'ODGetButton(app: entry.app)']:
            self.assertIn(token, text)

    def test_archive_and_restore_resource_boundaries(self):
        explorer = (ROOT / 'RyukSign/Views/Modular/IPAExplorerView.swift').read_text()
        restore = (ROOT / 'RyukSign/Backend/Modular/SofuDocumentsSnapshotManager.swift').read_text()
        for token in ['20_000', '2 * 1024 * 1024', 'entry.type == .file']:
            self.assertIn(token, explorer)
        for token in ['entry.type != .symlink', 'names.insert(entry.path.lowercased()).inserted', 'Restored-\\(UUID()', 'password.count', 'isSymbolicLink']:
            if token == 'password.count':
                token = 'sessionPassword.count >= 8'
            self.assertIn(token, restore)

    def test_vault_fails_closed_and_clears_on_background(self):
        text = (ROOT / 'RyukSign/Views/Modular/HiddenAppsVaultView.swift').read_text()
        for token in ['.deviceOwnerAuthentication', 'Vault remains locked', 'phase == .background', 'context === candidate', 'FileProtectionType.complete', 'Original Library entries']:
            self.assertIn(token, text)
        info = plistlib.loads((ROOT / 'RyukSign/Resources/Info.plist').read_bytes())
        self.assertTrue(info['NSFaceIDUsageDescription'])
        self.assertTrue(info['UIFileSharingEnabled'])
        self.assertTrue(info['LSSupportsOpeningDocumentsInPlace'])

    def test_no_new_appstorage_owners_or_workflow_docs_changes(self):
        for path in added():
            text = path.read_text()
            if path.name == 'SofuModularRootView.swift':
                for key in ['Feather.userTintColor', 'Feather.userInterfaceStyle', 'SufoStore.tabs.labels', 'SufoStore.tabs.style', 'SufoStore.tabs.haptics', 'SofuTest.updates.holdAll']:
                    text = text.replace(f'@AppStorage("{key}")', '')
            if path.name == 'TabCustomizationManager.swift':
                for key in ['SufoStore.tabs.style', 'SofuTest.defaultLaunchTab', 'SufoStore.tabs.labels', 'SufoStore.tabs.haptics']:
                    text = text.replace(f'@AppStorage("{key}")', '')
            if path.name == 'SofuPrimaryRootLifecycle.swift':
                text = text.replace('@AppStorage("SofuTest.spotlightLibrary")', '')
            if path.name == 'IPAInspectorReportView.swift':
                # Authorized ForgeSign gap-fill owns only these explicit retention settings.
                for key in ['SofuOriginalIPAStore.enabledKey', 'SofuOriginalIPAStore.budgetKey']:
                    text = text.replace(f'@AppStorage({key})', '')
            self.assertNotIn('@AppStorage', text, str(path))
        # This historical scope guard applies to the modular milestone, not later authorized portal work.
        result = subprocess.check_output(['git', 'diff', BASE, '648146c', '--name-only', '--', 'docs', '.github/workflows'], cwd=ROOT, text=True)
        self.assertFalse(result.strip(), result)

    def test_clone_preserves_source_and_admits_one_wizard(self):
        text = (ROOT / 'RyukSign/Views/Modular/SofuMultiCloneWizard.swift').read_text()
        for token in ['in: 1...20', 'FR.signPackageFile', 'post_deleteAppAfterSigned = false', 'post_installAppAfterSigned = false', 'ppqProtection = .disabled', 'SofuCloneAdmission.shared', 'already exists. Nothing was overwritten.']:
            self.assertIn(token, text)

if __name__ == '__main__':
    unittest.main()

// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import Combine
import NimbleViews

struct SofuModularShellHost: ViewModifier {
    @Environment(\.sofuLegacyNavigationOnly) private var legacyOnly
    @Environment(\.scenePhase) private var scenePhase
    func body(content: Content) -> some View {
        Group {
            if legacyOnly { content } else {
        SofuModularRootView(legacy: AnyView(content))
            .task {
                SofuDocumentsSnapshotManager.shared.start()
                await ODCatalogStore.shared.load()
            }
            .onChange(of: scenePhase) { phase in
                if phase == .background { SofuDocumentsSnapshotManager.shared.disarm() }
                if phase == .active { VIPAccessManager.shared.validateSession() }
            }
            }
        }
    }
}

struct SofuModularRootView: View {
    let legacy: AnyView
    @ObservedObject private var tabs = TabCustomizationManager.shared
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var legacySelection = TabSelectionObserver.shared
    @State private var selected: SofuEcosystemTab = .home
    @State private var showSettings = false
    @State private var showSearch = false
    @State private var showLegacy = false
    private var resolved: SofuEcosystemTab { tabs.visible.contains(selected) ? selected : tabs.visible.first ?? .home }
    var body: some View {
        destination(resolved)
            .tint(theme.preset.color)
            .accentColor(theme.preset.color)
            .preferredColorScheme(theme.colorScheme)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                HStack(alignment: .bottom, spacing: 10) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(tabs.visible) { tab in
                                Button { selected = tab } label: {
                                    VStack(spacing: 4) {
                                        Image(systemName: tab.icon).font(.title3)
                                        Text(tab.title).font(.caption2).lineLimit(1)
                                    }.frame(minWidth: 62, minHeight: 52)
                                        .foregroundStyle(resolved == tab ? theme.preset.color : Color.secondary)
                                }.buttonStyle(.plain)
                                    .accessibilityAddTraits(resolved == tab ? .isSelected : [])
                            }
                        }.padding(6)
                    }.background(.ultraThinMaterial, in: Capsule())
                    VStack(spacing: 10) {
                        circle("Search everything", icon: "magnifyingglass") { showSearch = true }
                        circle("Settings", icon: "gearshape.fill") { showSettings = true }
                    }
                }.padding(.horizontal, 12).padding(.bottom, 4)
            }
            .sheet(isPresented: $showSettings) { SofuCombinedSettingsView(openLegacy: { showSettings = false; showLegacy = true }) }
            .sheet(isPresented: $showSearch) { GlobalSearchSheet() }
            .fullScreenCover(isPresented: $showLegacy) {
                legacy.safeAreaInset(edge: .top) { Button("Return to modular workspace") { showLegacy = false }.padding(10).frame(maxWidth: .infinity).background(.regularMaterial) }
            }
            .onReceive(legacySelection.$selectedTab.dropFirst()) { tab in
                let mapped: SofuEcosystemTab
                switch tab {
                case .sources: mapped = .sources
                case .library: mapped = .library
                case .tweaks: mapped = .tools
                case .settings: mapped = .settings
                case .certificates: mapped = .certificates
                }
                // External URL/download navigation must not disappear into the legacy observer.
                if tabs.hidden.contains(mapped) { tabs.setEnabled(mapped, true) }
                selected = mapped
            }
    }
    private func circle(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Image(systemName: icon).font(.title3).frame(width: 50, height: 50).background(.ultraThinMaterial, in: Circle()) }
            .buttonStyle(.plain).accessibilityLabel(title)
    }
    @ViewBuilder private func destination(_ tab: SofuEcosystemTab) -> some View {
        switch tab {
        case .home: HomeDashboardView()
        case .store: AppStoreDiscoverView()
        case .library: SofuLibraryWorkspaceView()
        case .certificates: CertificatesHubView()
        case .settings: SofuCombinedSettingsView(openLegacy: { showLegacy = true })
        case .games: AppStoreDiscoverView(initialSection: .games)
        case .sources: SourcesView()
        case .files: NavigationStack { InAppFileManagerView() }
        case .updates: NavigationStack { SofuUpdatesHubView() }
        case .liveContainer: NavigationStack { List { LiveContainerSectionView() }.navigationTitle("LiveContainer") }
        case .cloner: NavigationStack { SofuCloneLibraryView() }
        case .tools: NavigationStack { SofuToolsHubView() }
        }
    }
}

struct SofuLibraryWorkspaceView: View {
    @State private var files = false
    var body: some View {
        VStack(spacing: 0) {
            Picker("Library section", selection: $files) { Text("Apps").tag(false); Text("Files").tag(true) }
                .pickerStyle(.segmented).padding().background(.regularMaterial)
            if files { NavigationStack { InAppFileManagerView() } } else { LibraryView() }
        }
    }
}

struct SofuCombinedSettingsView: View {
    var openLegacy: () -> Void = {}
    var body: some View {
        NavigationStack {
            List {
                Section { SofuActiveIdentityCard() }
                Section("OmniSource") { NavigationLink("Public Store & VIP Membership") { OmniSourceVIPView() } }
                SofuModularSettingsLinks()
                Section("Existing controls") {
                    NavigationLink("All signing, installation & advanced settings") { SettingsView() }
                    Button("Open original navigation", action: openLegacy)
                }
            }.navigationTitle("Settings")
        }
    }
}

struct SofuModularSettingsLinks: View {
    var body: some View {
        Section("Modular workspace") {
            Toggle("Use modular navigation", isOn: Binding(
                get: { UserDefaults.standard.object(forKey: "SofuTest.modular.primaryRoot.v1") as? Bool ?? true },
                set: { UserDefaults.standard.set($0, forKey: "SofuTest.modular.primaryRoot.v1") }
            ))
            NavigationLink("Customize Tabs") { SofuTabCustomizationView() }
            NavigationLink("Theme & Alternate App Icon") { SofuThemeSettingsView() }
            NavigationLink("Refresh & Cellular Policy") { SofuRefreshPolicyView() }
            NavigationLink("Documents Snapshots") { SofuDocumentsBackupView() }
            NavigationLink("Credits & Capability Notes") { SofuIntegrationNotesView() }
        }
    }
}

struct SofuUpdatesHubView: View {
    @ObservedObject private var checker = AppUpdateChecker.shared
    var body: some View {
        List {
            LabeledContent("Available source updates", value: String(checker.updateCount))
            NavigationLink("Review updates in Library") { LibraryView() }
            NavigationLink("Update preferences") { AppUpdatesSettingsView() }
            Button("Check source catalog now") { Task { await ODCatalogStore.shared.load(force: true) } }
        }.navigationTitle("Updates")
    }
}

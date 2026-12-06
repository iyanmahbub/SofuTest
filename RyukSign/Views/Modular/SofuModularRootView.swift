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
    @ObservedObject private var pipeline = ODSignPipeline.shared
    @ObservedObject private var legacySelection = TabSelectionObserver.shared
    @State private var selected: SofuEcosystemTab = .home
    @State private var showSettings = false
    @State private var showSearch = false
    @State private var showLegacy = false
    private var resolved: SofuEcosystemTab { coreTabs.contains(selected) ? selected : .home }
    var body: some View {
        shell
            .tint(theme.preset.color)
            .preferredColorScheme(theme.colorScheme)
            .task { await AltLoadRefreshEngine.shared.monitorCatalog() }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(isPresented: $showSearch) { GlobalSearchSheet() }
            .fullScreenCover(item: $pipeline.customizationApp) { app in SigningView(app: app.base) }
            .onReceive(legacySelection.$selectedTab.dropFirst()) { tab in
                let mapped: SofuEcosystemTab
                switch tab {
                case .sources: mapped = .store
                case .library: mapped = .library
                case .tweaks: showSearch = true; return
                case .settings: showSettings = true; return
                case .certificates: mapped = .certificates
                }
                // External URL/download navigation must not disappear into the legacy observer.
                if tabs.hidden.contains(mapped) { tabs.setEnabled(mapped, true) }
                selected = mapped
            }
    }
    @ViewBuilder private var shell: some View {
        if #available(iOS 18.0, *) {
            TabView(selection: $selected) {
                ForEach(coreTabs) { tab in
                    Tab(tab.title, systemImage: tab.icon, value: tab) {
                        destination(tab)
                    }
                }
                Tab(value: SofuEcosystemTab.tools, role: .search) {
                    GlobalSearchSheet()
                }
            }
            .tabViewStyle(.sidebarAdaptable)
        } else {
            destination(resolved)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    HStack(spacing: 10) {
                        HStack(spacing: 4) {
                            ForEach(coreTabs) { tab in
                                Button { withAnimation(.spring()) { selected = tab } } label: {
                                    VStack(spacing: 4) {
                                        Image(systemName: tab.icon)
                                        Text(tab.title).font(.caption2)
                                    }.frame(maxWidth: .infinity, minHeight: 48)
                                }.buttonStyle(.plain)
                                    .accessibilityAddTraits(resolved == tab ? .isSelected : [])
                            }
                        }.padding(6).background(.ultraThinMaterial, in: Capsule())
                        circle("Search", icon: "magnifyingglass") { showSearch = true }
                    }.padding(.horizontal, 12).padding(.bottom, 4)
                }
        }
    }
    private var coreTabs: [SofuEcosystemTab] {
        let core: [SofuEcosystemTab] = [.home, .store, .library, .certificates]
        return tabs.order.filter { core.contains($0) }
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
        case .settings: SettingsView()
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
            if files { NavigationStack { InAppFileManagerView().modifier(SofuAccountToolbar()) } } else { LibraryView() }
        }
    }
}

struct SofuCombinedSettingsView: View {
    var openLegacy: () -> Void = {}
    var body: some View { SettingsView() }
}

struct SofuModularSettingsLinks: View {
    var body: some View {
        Section("Appearance & Storage") {
            NavigationLink("🎨 Theme & App Icon") { SofuThemeSettingsView() }
            NavigationLink("🧭 Customize Tabs") { SofuTabCustomizationView() }
            NavigationLink("💾 Backup & Restore") { SofuDocumentsBackupView() }
            NavigationLink("🔐 App Lock") { HiddenAppsVaultView() }
            NavigationLink("📄 Licenses & Capabilities") { SofuIntegrationNotesView() }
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

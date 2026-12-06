// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import Combine
import NimbleViews
import NimbleExtensions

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
    @AppStorage("Feather.userTintColor") private var nativeTint = "#848ef9"
    @AppStorage("Feather.userInterfaceStyle") private var nativeStyle = 0
    @ObservedObject private var pipeline = ODSignPipeline.shared
    @ObservedObject private var legacySelection = TabSelectionObserver.shared
    @State private var selected: SofuEcosystemTab = SofuEcosystemTab.launchTab(defaults: .standard)
    @State private var lastContent: SofuEcosystemTab = SofuEcosystemTab.launchTab(defaults: .standard)
    @State private var showSettings = false
    @State private var settingsCovering = false
    @State private var showSearch = false
    private var resolved: SofuEcosystemTab { visibleTabs.contains(selected) ? selected : .home }
    var body: some View {
        shell
            .environment(\.sofuSettingsPresented, $settingsCovering)
            .tint(Color(hex: nativeTint))
            .preferredColorScheme(nativeStyle == 1 ? .light : nativeStyle == 2 ? .dark : nil)
            .task { await AltLoadRefreshEngine.shared.monitorCatalog() }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(isPresented: $showSearch) { GlobalSearchSheet(initialScope: lastContent == .store ? .store : .all) }
            .fullScreenCover(item: $pipeline.customizationApp) { app in SigningView(app: app.base) }
            .onChange(of: selected) { tab in
                if tab != .tools { lastContent = tab }
            }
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
    private var shell: some View {
        destination(resolved)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !settingsCovering && !showSettings && !showSearch && pipeline.customizationApp == nil {
                    HStack(spacing: 10) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 4) {
                                ForEach(visibleTabs) { tab in
                                    Button {
                                        AppHaptics.tabTouch()
                                        if tab == .settings { showSettings = true } else { selected = tab }
                                    } label: {
                                        VStack(spacing: 4) {
                                            Image(systemName: tab.icon)
                                            Text(tab.title).font(.caption2).lineLimit(1)
                                        }.frame(width: 62, height: 48)
                                    }.buttonStyle(.plain)
                                        .accessibilityLabel(tab.title)
                                        .accessibilityAddTraits(resolved == tab ? .isSelected : [])
                                }
                            }.padding(6)
                        }.background(.ultraThinMaterial, in: Capsule())
                        NBSearchOrb { AppHaptics.navigation(); showSearch = true }
                    }.padding(.horizontal, 12).padding(.bottom, 4)
                        .accessibilityIdentifier("SufoStore.tabBar")
                }
            }
    }
    private var visibleTabs: [SofuEcosystemTab] { tabs.visible }
    @ViewBuilder private func destination(_ tab: SofuEcosystemTab) -> some View {
        switch tab {
        case .home: HomeDashboardView()
        case .store: AppStoreDiscoverView()
        case .library: SofuLibraryWorkspaceView()
        case .certificates: CertificatesHubView()
        case .settings: SettingsView()
        case .games: AppStoreDiscoverView(initialSection: .games)
        case .sources: SourcesView().modifier(SofuAccountToolbar())
        case .files: NavigationStack { InAppFileManagerView().modifier(SofuAccountToolbar()) }
        case .updates: NavigationStack { SofuUpdatesHubView().modifier(SofuAccountToolbar()) }
        case .liveContainer: NavigationStack { List { LiveContainerSectionView() }.navigationTitle("Container").modifier(SofuAccountToolbar()) }
        case .cloner: NavigationStack { SofuCloneLibraryView().modifier(SofuAccountToolbar()) }
        case .tools: NavigationStack { SofuToolsHubView().modifier(SofuAccountToolbar()) }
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

private struct SofuSettingsPresentationKey: EnvironmentKey {
    static let defaultValue: Binding<Bool> = .constant(false)
}
extension EnvironmentValues {
    var sofuSettingsPresented: Binding<Bool> {
        get { self[SofuSettingsPresentationKey.self] }
        set { self[SofuSettingsPresentationKey.self] = newValue }
    }
}

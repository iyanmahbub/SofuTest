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
    @Namespace private var activeTab
    @AppStorage("SufoStore.tabs.labels") private var showLabels = true
    @AppStorage("SufoStore.tabs.style") private var barStyle = "floating"
    @AppStorage("SufoStore.tabs.haptics") private var haptics = true
    @State private var scopedSearch = false
    @State private var scopedQuery = ""
    @State private var minimized = false
    @State private var diagnosticsPresented = false
    @ObservedObject private var diagnostics = DiagnosticLogManager.shared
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
            .environment(\.sofuScopedQuery, $scopedQuery)
            .environment(\.sofuScopedSearchVisible, scopedSearch)
            .tint(Color(hex: nativeTint))
            .preferredColorScheme(nativeStyle == 1 ? .light : nativeStyle == 2 ? .dark : nil)
            .task { await AltLoadRefreshEngine.shared.monitorCatalog() }
            .sheet(isPresented: $diagnosticsPresented) {
                NavigationStack { DiagnosticConsoleView().toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Done") { diagnosticsPresented = false } }
                } }
            }
            .overlay(alignment: .bottomTrailing) {
                if diagnostics.errorCount > 0 && !settingsCovering && !showSettings && !showSearch {
                    Button { diagnosticsPresented = true } label: {
                        Image(systemName: "exclamationmark.circle.fill").foregroundStyle(.orange)
                            .padding(10).background(.regularMaterial, in: Circle())
                    }.accessibilityLabel("Open Diagnostic Console").padding(.trailing, 18).padding(.bottom, 80)
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(isPresented: $showSearch) { GlobalSearchSheet(initialScope: lastContent == .store ? .store : .all) }
            .fullScreenCover(item: $pipeline.customizationApp) { app in SigningView(app: app.base) }
            .onChange(of: selected) { tab in
                scopedSearch = false; scopedQuery = ""; minimized = false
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
            .simultaneousGesture(DragGesture(minimumDistance: 25).onEnded { gesture in
                guard abs(gesture.translation.height) > abs(gesture.translation.width), abs(gesture.translation.height) > 45 else { return }
                withAnimation(.snappy) { minimized = gesture.translation.height < 0 }
            })
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !settingsCovering && !showSettings && !showSearch && pipeline.customizationApp == nil {
                    HStack(spacing: 10) {
                        if scopedSearch {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                TextField(resolved == .store ? "Search Store" : "Search Library", text: $scopedQuery)
                                    .autocorrectionDisabled()
                                Button { scopedQuery = ""; scopedSearch = false } label: { Image(systemName: "xmark.circle.fill") }
                                    .accessibilityLabel("Close search")
                            }.padding(15).modifier(NBFloatingGlass())
                        } else {
                        if minimized {
                            Button { withAnimation(.snappy) { minimized = false } } label: {
                                Image(systemName: resolved.icon).frame(width: 50, height: 50)
                            }.modifier(NBFloatingGlass(circle: true)).accessibilityLabel("Expand tab bar")
                            Spacer()
                        } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 4) {
                                ForEach(visibleTabs) { tab in
                                    Button {
                                        if haptics { AppHaptics.tabTouch() }
                                        if tab == .settings { showSettings = true } else { selected = tab }
                                    } label: {
                                        VStack(spacing: 4) {
                                            Image(systemName: tab.icon)
                                            if showLabels {
                                                Text(tab.title).font(.caption2).lineLimit(1).minimumScaleFactor(0.6)
                                                    .allowsTightening(true)
                                            }
                                        }.frame(width: 62, height: 48)
                                    }.buttonStyle(.plain)
                                        .background {
                                            if resolved == tab {
                                                Capsule().fill(Color.accentColor.opacity(0.16)).matchedGeometryEffect(id: "active", in: activeTab)
                                            }
                                        }
                                        .animation(.snappy, value: resolved)
                                        .accessibilityLabel(tab.title)
                                        .accessibilityAddTraits(resolved == tab ? .isSelected : [])
                                }
                            }.padding(6)
                        }.modifier(NBFloatingGlass())
                        }
                        NBSearchOrb {
                            if haptics { AppHaptics.navigation() }
                            withAnimation(.snappy) {
                                if resolved == .store || resolved == .library { scopedSearch = true; minimized = false }
                                else { showSearch = true }
                            }
                        }
                        }
                    }.padding(.horizontal, 12).padding(.vertical, barStyle == "docked" ? 10 : 4)
                        .background { if barStyle == "docked" { Rectangle().fill(.regularMaterial).ignoresSafeArea(edges: .bottom) } }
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
        Group {
            if files {
                NavigationStack {
                    InAppFileManagerView().modifier(SofuAccountToolbar())
                        .toolbar { ToolbarItem(placement: .principal) { SofuLibrarySectionPicker() } }
                }
            } else { LibraryView() }
        }.environment(\.sofuLibraryFiles, $files)
    }
}

struct SofuLibrarySectionPicker: View {
    @Environment(\.sofuLibraryFiles) private var files
    var body: some View {
        Picker("Library section", selection: files) { Text("Apps").tag(false); Text("Files").tag(true) }
            .pickerStyle(.segmented).frame(maxWidth: 150)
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

private struct SofuScopedQueryKey: EnvironmentKey {
    static let defaultValue: Binding<String> = .constant("")
}
private struct SofuScopedSearchVisibleKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var sofuScopedQuery: Binding<String> {
        get { self[SofuScopedQueryKey.self] }
        set { self[SofuScopedQueryKey.self] = newValue }
    }
    var sofuScopedSearchVisible: Bool {
        get { self[SofuScopedSearchVisibleKey.self] }
        set { self[SofuScopedSearchVisibleKey.self] = newValue }
    }
}

private struct SofuLibraryFilesKey: EnvironmentKey { static let defaultValue: Binding<Bool> = .constant(false) }
extension EnvironmentValues {
    var sofuLibraryFiles: Binding<Bool> {
        get { self[SofuLibraryFilesKey.self] }
        set { self[SofuLibraryFilesKey.self] = newValue }
    }
}

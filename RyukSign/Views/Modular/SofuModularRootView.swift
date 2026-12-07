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
    @ObservedObject private var tabs = TabCustomizationManager.shared
    @ObservedObject private var discoverTabs = TabCustomizationManager.discoverLayout
    private var activeTabs: TabCustomizationManager { barStyle == "discover" ? discoverTabs : tabs }
    @AppStorage("Feather.userTintColor") private var nativeTint = "#848ef9"
    @AppStorage("Feather.userInterfaceStyle") private var nativeStyle = 0
    @ObservedObject private var pipeline = ODSignPipeline.shared
    @ObservedObject private var installQueue = InstallQueue.shared
    @ObservedObject private var legacySelection = TabSelectionObserver.shared
    @State private var selected: SofuEcosystemTab = SofuEcosystemTab.launchTab(defaults: .standard)
    @State private var lastContent: SofuEcosystemTab = SofuEcosystemTab.launchTab(defaults: .standard)
    @State private var showSettings = false
    @State private var settingsCovering = false
    @State private var showSearch = false
    @State private var showTabCustomization = false
    private var resolved: SofuEcosystemTab { visibleTabs.contains(selected) ? selected : (barStyle == "discover" ? .store : .home) }
    var body: some View {
        adaptiveShell
            .environment(\.sofuSettingsPresented, $settingsCovering)
            .environment(\.sofuScopedQuery, $scopedQuery)
            .environment(\.sofuScopedSearchVisible, scopedSearch)
            .environment(\.sofuScopedSearchActive, $scopedSearch)
            .tint(Color(hex: nativeTint))
            .preferredColorScheme(nativeStyle == 1 ? .light : nativeStyle == 2 ? .dark : nil)
            .task { await AltLoadRefreshEngine.shared.monitorCatalog() }
            .task {
                AppHaptics.migratePreferences()
                installQueue.requestAutomaticImport(isLaunch: true)
            }
            .onReceive(installQueue.$pendingImportRequest) { pending in
                if pending { scopedSearch = false; selected = .library }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(isPresented: $showTabCustomization) {
                NavigationStack {
                    SofuTabCustomizationView()
                        .toolbar { ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { showTabCustomization = false }
                        } }
                }
            }
            .sheet(isPresented: $showSearch) { GlobalSearchSheet(initialScope: lastContent == .store ? .store : .all) }
            .fullScreenCover(item: $pipeline.customizationApp) { app in SigningView(app: app.base) }
            .onChange(of: barStyle) { _ in
                scopedSearch = false
                scopedQuery = ""
                minimized = false
            }
            .onChange(of: selected) { tab in
                scopedQuery = ""; minimized = false
                if tab != .tools { scopedSearch = false }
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
                if activeTabs.hidden.contains(mapped) { activeTabs.setEnabled(mapped, true) }
                selected = mapped
            }
    }
    @ViewBuilder private var adaptiveShell: some View {
        if #available(iOS 18.0, *), barStyle == "discover" {
            nativeShell.tabViewStyle(.sidebarAdaptable)
        } else if #available(iOS 26.0, *), barStyle == "floating" {
            nativeShell
        } else if barStyle == "discover" {
            TabView(selection: Binding(get: { resolved }, set: { selected = $0 })) {
                ForEach(visibleTabs) { tab in
                    destination(tab)
                        .tabItem { Label(tabTitle(tab), systemImage: tabIcon(tab)) }
                        .tag(tab)
                }
            }
        } else { shell }
    }

    @available(iOS 18.0, *)
    private var nativeShell: some View {
        TabView(selection: Binding(
            get: { scopedSearch ? "store-search" : resolved.rawValue },
            set: { value in
                if haptics { AppHaptics.tabTouch() }
                scopedSearch = value == "store-search"
                if let tab = SofuEcosystemTab(rawValue: value) {
                    if tab == .settings && barStyle != "discover" { showSettings = true }
                    else { selected = tab }
                }
            }
        )) {
            ForEach(visibleTabs) { tab in
                Tab(value: tab.rawValue) {
                    destination(tab)
                        .toolbar(settingsCovering || showSettings ? .hidden : .visible, for: .tabBar)
                } label: {
                    Label {
                        if showLabels { Text(tabTitle(tab)).lineLimit(1).minimumScaleFactor(0.85) }
                    } icon: { Image(systemName: tabIcon(tab)) }
                }
            }
            if barStyle == "discover" || resolved == .store || scopedSearch {
                Tab(value: "store-search", role: .search) {
                    Group {
                        if barStyle == "discover" { ODSearchView() }
                        else {
                            AppStoreDiscoverView()
                                .environment(\.sofuScopedSearchVisible, true)
                                .searchable(text: $scopedQuery, prompt: "Search Store")
                        }
                    }
                    .toolbar(settingsCovering || showSettings ? .hidden : .visible, for: .tabBar)
                } label: { Label("Search", systemImage: "magnifyingglass") }
            }
        }
        .modifier(SofuNativeTabMinimize())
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
                                            Image(systemName: tabIcon(tab))
                                            if showLabels {
                                                Text(tabTitle(tab)).font(.caption2).lineLimit(1).minimumScaleFactor(0.85)
                                                    .allowsTightening(true)
                                            }
                                        }.frame(minWidth: tab == .certificates ? 90 : 62, minHeight: 48).padding(.horizontal, 3)
                                    }.buttonStyle(.plain)
                                        .background {
                                            if resolved == tab {
                                                Capsule().fill(Color.accentColor.opacity(0.16)).matchedGeometryEffect(id: "active", in: activeTab)
                                            }
                                        }
                                        .animation(.snappy, value: resolved)
                                        .accessibilityLabel(tabTitle(tab))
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
    private var visibleTabs: [SofuEcosystemTab] { activeTabs.visible }
    private func tabTitle(_ tab: SofuEcosystemTab) -> String {
        barStyle == "discover" && tab == .store ? "Discover" : tab.title
    }
    private func tabIcon(_ tab: SofuEcosystemTab) -> String {
        guard barStyle == "discover" else { return tab.icon }
        switch tab {
        case .store: return "sparkles"
        case .sources: return "globe.desk"
        case .library: return "square.stack.3d.up.fill"
        default: return tab.icon
        }
    }
    @ViewBuilder private func destination(_ tab: SofuEcosystemTab) -> some View {
        switch tab {
        case .home: HomeDashboardView()
        case .store:
            if barStyle == "discover" { ODDiscoverView(showsSearch: true) }
            else { AppStoreDiscoverView() }
        case .library: SofuLibraryWorkspaceView()
        case .certificates: CertificatesHubView()
        case .settings:
            SettingsView()
                .safeAreaInset(edge: .top, spacing: 0) {
                    if barStyle == "discover" {
                        Button("Customize Tabs", systemImage: "slider.horizontal.3") { showTabCustomization = true }
                            .frame(maxWidth: .infinity).padding(8).background(.bar)
                    }
                }
        case .games: AppStoreDiscoverView(initialSection: .games)
        case .sources: SourcesView().modifier(SofuAccountToolbar())
        case .downloads: NavigationStack { SofuDownloadsView().modifier(SofuAccountToolbar()) }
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
            .accessibilityIdentifier("Library section")
    }
}

struct SofuCombinedSettingsView: View {
    var openLegacy: () -> Void = {}
    var body: some View { SettingsView() }
}

struct SofuUpdatesHubView: View {
    @ObservedObject private var checker = AppUpdateChecker.shared
    @AppStorage("SofuTest.updates.holdAll") private var hold = false
    @State private var updateAll = false
    @State private var route: UpdateRoute?
    var body: some View {
        List {
            Section {
                Toggle("Hold Automatic Updates", isOn: $hold)
                Text("Hold pauses automatic work, not the manual review actions below. iOS still requires install consent.").font(.caption).foregroundStyle(.secondary)
                Button("Update All · Review", systemImage: "arrow.down.circle") { updateAll = true }.disabled(checker.updates.isEmpty)
                Button("Check Source Catalog Now") { Task { await ODCatalogStore.shared.load(force: true) } }
            }
            Section("Available Updates") {
                if checker.updates.isEmpty { Label("Up to Date in Loaded Sources", systemImage: "checkmark.circle").foregroundStyle(.secondary) }
                ForEach(checker.updates) { update in
                    AppUpdateRow(update: update) { route = UpdateRoute(key: update.id, sourceIDs: nil) }
                        .contextMenu {
                            UpdateMenuItems(update: update) { route = UpdateRoute(key: update.id, sourceIDs: nil) }
                        }
                }
            }
            Section {
                NavigationLink("Review Library") { LibraryView() }
                NavigationLink("Update Preferences & Recovery") { AppUpdatesSettingsView() }
            }
        }.navigationTitle("Updates")
            .sheet(isPresented: $updateAll) { UpdateAllView(updates: checker.updates, sort: .name, ascending: true) }
            .sheet(item: $route) { selectedRoute in
                NavigationStack {
                    UpdatePickerView(route: selectedRoute)
                        .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { route = nil } } }
                }
            }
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
private struct SofuScopedSearchActiveKey: EnvironmentKey {
    static let defaultValue: Binding<Bool> = .constant(false)
}
private struct SofuScopedSearchVisibleKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var sofuScopedSearchActive: Binding<Bool> {
        get { self[SofuScopedSearchActiveKey.self] }
        set { self[SofuScopedSearchActiveKey.self] = newValue }
    }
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

private struct SofuNativeTabMinimize: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.tabBarMinimizeBehavior(.onScrollDown)
        } else {
            content
        }
    }
}

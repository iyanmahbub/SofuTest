//
//  ContentView.swift
//  RyukSign
//
//  Created by samara on 10.04.2025.
//

import SwiftUI
import CoreData
import NimbleViews
import NimbleExtensions

// MARK: - View
struct LibraryView: View {
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var installQueue = InstallQueue.shared
    @State private var showInstallation = false
    @State private var showWireless = false
    @State private var expiringCount = 0
    @AppStorage("SofuTest.preferredImportAction") private var preferredImport = "files"
    @Environment(\.sofuScopedQuery) private var scopedQuery
    @StateObject var downloadManager = DownloadManager.shared
    @ObservedObject private var tabSelection = TabSelectionObserver.shared
    @ObservedObject private var _updateChecker = AppUpdateChecker.shared
    @AppStorage("RyukSign.libraryShowsUpdates") private var _showsUpdates = true
    @State private var _updateRoute: UpdateRoute?
    
    @State private var _selectedInfoAppPresenting: AnyApp?
    @State private var _selectedSigningAppPresenting: AnyApp?
    @State private var _isDownloadingPresenting = false
    @State private var _alertDownloadString: String = "" // for _isDownloadingPresenting
    
    // MARK: Selection State
    @State private var _selectedAppUUIDs: Set<String> = []
    @State private var _editMode: EditMode = .inactive
    @State private var _batchRequest: BatchRequest?

    @State private var _searchText = ""
    @State private var _showFiles = false
    @State private var _showContainer = false
    @State private var _selectedScope: Scope = .all
    @AppStorage("RyukSign.librarySort") private var _sortRaw = ""
    @State private var _sizes: [String: Int64] = [:]

    @State private var scrollProxy: ScrollViewProxy?
    
    @Namespace private var _namespace
    
    // MARK: Fetch
    @FetchRequest(
        entity: Signed.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Signed.sortIndex, ascending: true)],
        animation: .snappy
    ) private var _signedApps: FetchedResults<Signed>

    @FetchRequest(
        entity: Imported.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \Imported.sortIndex, ascending: true)],
        animation: .snappy
    ) private var _importedApps: FetchedResults<Imported>
    
    // MARK: Computed Properties
    private var filteredSignedApps: [Signed] {
        _sorted(_signedApps.filter(_matches))
    }
    
    private var filteredImportedApps: [Imported] {
        _sorted(_importedApps.filter(_matches))
    }

    private var _canReorder: Bool {
        _searchText.isEmpty && _sortRaw.isEmpty
    }

    private func _matches(_ app: AppInfoPresentable) -> Bool {
        if _selectedScope == .updates, _update(for: app) == nil { return false }
        return _searchText.isEmpty || (app.name?.localizedCaseInsensitiveContains(_searchText) ?? false)
    }

    private func _update(for app: AppInfoPresentable) -> AppUpdate? {
        _updateChecker.update(for: app).flatMap { $0.libraryUUID == app.uuid ? $0 : nil }
    }
    
    private var shouldShowSignedSection: Bool {
        _selectedScope != .imported
    }
    
    private var shouldShowImportedSection: Bool {
        _selectedScope != .signed
    }
    
    private var hasNoContent: Bool {
        filteredSignedApps.isEmpty && filteredImportedApps.isEmpty
    }

    // MARK: Body
    var body: some View {
        NBNavigationView(.localized("Library"), displayMode: .inline) {
            Group {
                if _showContainer { List { LiveContainerSectionView() } }
                else { mainContent }
            }
                .task { await ODCertificateStatusStore.shared.checkAllIfNeeded() }
                .sheet(isPresented: $showInstallation) { InstallationView() }
                .sheet(isPresented: $showWireless) { NavigationStack { WebManagerView().toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showWireless = false } } } } }
                .onReceive(installQueue.$pendingImportRequest) { pending in
                    if pending { DispatchQueue.main.async { presentAutomaticPicker() } }
                }
                .onChange(of: scenePhase) { phase in
                    if phase == .active { presentAutomaticPicker() }
                }
                .onAppear { presentAutomaticPicker() }
                .task(id: _signedApps.map { $0.uuid ?? "" }.joined(separator: "|")) {
                    let urls = _signedApps.compactMap { Storage.shared.getAppDirectory(for: $0)?.appendingPathComponent("embedded.mobileprovision") }
                    expiringCount = await Task.detached(priority: .utility) {
                        urls.filter { url in
                            guard ((try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? Int.max) <= 5_242_880,
                                  let date = CertificateReader(url).decoded?.ExpirationDate else { return false }
                            return date > Date() && date < Date().addingTimeInterval(48 * 3600)
                        }.count
                    }.value
                }
                .safeAreaInset(edge: .top, spacing: 0) {
                    if expiringCount > 0 { Label("\(expiringCount) Library embedded profiles expire within 48h", systemImage: "clock.badge.exclamationmark").font(.caption).foregroundStyle(.orange).padding(.horizontal) }

                    if UIPasteboard.general.hasURLs || UIPasteboard.general.hasStrings {
                        HStack {
                            Text("Copied IPA link?").font(.caption).foregroundStyle(.secondary)
                            PasteButton(payloadType: String.self) { strings in
                                guard AppLockManager.shared.isUnlocked,
                                      let raw = strings.first,
                                      let c = URLComponents(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
                                      ["https", "http"].contains(c.scheme?.lowercased() ?? ""),
                                      c.host != nil, c.user == nil, c.password == nil,
                                      let url = c.url, url.pathExtension.lowercased() == "ipa" else { return }
                                _alertDownloadString = url.absoluteString
                                _isDownloadingPresenting = true
                            }
                        }.padding(.horizontal)
                    }

                    SofuLibrarySectionPicker().padding(.vertical, 8).frame(maxWidth: .infinity)
                        .background(.bar)
                }
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        if _editMode.isEditing {
                            HStack(spacing: 12) {
                                Button("Done") {
                                    withAnimation {
                                        _editMode = .inactive
                                        _selectedAppUUIDs.removeAll()
                                    }
                                }
                                Button(action: selectAllApps) {
                                    Text("Select All")
                                }
                            }
                        } else {
                            Button {
                                withAnimation {
                                    _editMode = .active
                                }
                            } label: { Image(systemName: "checklist").accessibilityLabel("Select") }
                        }
                    }

                    ToolbarItem(placement: .topBarLeading) {
                        if !_editMode.isEditing {
                            Menu {
                                importMenuActions
                                Divider()
                                Picker("Preferred Import Action", selection: $preferredImport) {
                                    Text("Import from Files").tag("files")
                                    Text("Import from URL").tag("url")
                                    Text("In-App File Manager").tag("manager")
                                }
                                Button("Installation Settings", systemImage: "arrow.down.app") { showInstallation = true }
                            } label: {
                                Image(systemName: "plus")
                                    .accessibilityLabel(String.localized("Add"))
                            } primaryAction: {
                                AppHaptics.action()
                                switch preferredImport {
                                case "url": _isDownloadingPresenting = true
                                case "manager": _showFiles = true
                                default: openIPAPicker()
                                }
                            }
                        }
                    }

                    ToolbarItem(placement: .topBarLeading) {
                        if !_editMode.isEditing {
                            Button { AppHaptics.navigation(); showInstallation = true } label: {
                                Image(systemName: "arrow.down.app")
                            }.accessibilityLabel("Installation Settings")
                        }
                    }

                    ToolbarItem(placement: .topBarTrailing) {
                        if !_editMode.isEditing {
                            Menu {
                                Picker(.localized("Show"), selection: $_selectedScope) {
                                    ForEach(Scope.allCases, id: \.displayName) { scope in
                                        Label(scope.displayName, systemImage: scope.systemImage).tag(scope)
                                    }
                                }
                                Section {
                                    Picker(.localized("Sort By"), selection: $_sortRaw) {
                                        Label(.localized("Manual"), systemImage: "hand.draw").tag("")
                                        Label("Certificate Expiry", systemImage: "clock").tag("expiry")
                                        ForEach(ItemSortOption.allCases) { option in
                                            Label(option == .dateNewest ? "Date Added / Signed (Newest)" : option == .dateOldest ? "Date Added / Signed (Oldest)" : option.label, systemImage: option.systemImage).tag(option.rawValue)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                }
                                Button("Open File Manager", systemImage: "folder") { _showFiles = true }
                                Section {
                                    Toggle(isOn: $_showsUpdates) {
                                        Label(.localized("Show Updates"), systemImage: "arrow.down.circle")
                                    }
                                }
                            } label: {
                                Image(systemName: "ellipsis.circle")
                                    .accessibilityLabel(String.localized("Sort & Files"))
                            }
                        }
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Menu {
                            ForEach(SigningPresetManager.quickPresets) { preset in
                                Button(preset.rawValue) {
                                    var options = OptionsManager.shared.options
                                    options.removeFiles.removeAll { ["PlugIns", "Extensions"].contains($0) }
                                    if preset.removeAppExtensions { options.removeFiles += ["PlugIns", "Extensions"] }
                                    options.ppqProtection = preset.ppqProtection ? .default : .disabled
                                    OptionsManager.shared.options = options
                                    OptionsManager.shared.saveOptions()
                                }
                            }
                        } label: { Label("Presets", systemImage: "wand.and.stars") }
                    }
                }
                .modifier(SofuAccountToolbar())
                .sheet(isPresented: $_showFiles) { NavigationStack { InAppFileManagerView() } }
                .safeAreaInset(edge: .top) {
                    ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(Scope.allCases.filter { $0 != .updates }, id: \.displayName) { scope in
                            Button(scope.displayName) { _showContainer = false; _selectedScope = scope }
                                .buttonStyle(.bordered).tint(!_showContainer && _selectedScope == scope ? .accentColor : .secondary)
                        }
                        Button("Container") { AppHaptics.action(); _showContainer = true; _editMode = .inactive; _selectedAppUUIDs.removeAll() }.buttonStyle(.bordered).tint(_showContainer ? .accentColor : .secondary)
                        Button("Updates") { AppHaptics.action(); _showContainer = false; _selectedScope = .updates }
                            .buttonStyle(.bordered).tint(!_showContainer && _selectedScope == .updates ? .accentColor : .secondary)
                    }.font(.caption).padding(.horizontal, 20).padding(.vertical, 6)
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    if _editMode.isEditing {
                        selectionActionBar
                    }
                }
                .environment(\.editMode, $_editMode)
                .sheet(item: $_updateRoute) { route in
                    NavigationStack {
                        UpdatePickerView(route: route)
                            .toolbar {
                                ToolbarItem(placement: .cancellationAction) {
                                    Button(.localized("Done")) { _updateRoute = nil }
                                }
                            }
                    }
                }
                .sheet(item: $_selectedInfoAppPresenting) { app in
                    LibraryInfoView(app: app.base)
                }
                .fullScreenCover(item: $_batchRequest, onDismiss: InstallCleanup.flush) { request in
                    BatchSigningView(apps: request.apps, mode: request.mode)
                }
                .fullScreenCover(item: $_selectedSigningAppPresenting) { app in
                    SigningView(app: app.base)
                        .compatNavigationTransition(id: app.base.uuid ?? "", ns: _namespace)
                }
                .alert(.localized("Import from URL"), isPresented: $_isDownloadingPresenting) {
                    urlImportAlert
                }
                .onChange(of: _editMode) { mode in
                    if mode == .inactive {
                        _selectedAppUUIDs.removeAll()
                    }
                }
                .task(id: _sort == .sizeLargest ? _signedApps.count + _importedApps.count : -1) {
                    await _loadSizes()
                }
        }
    }
    
    // MARK: Main Content View
    @ViewBuilder
    private var mainContent: some View {
        ScrollViewReader { proxy in
            NBListAdaptable {
                if !hasNoContent {
                    appsListContent
                }
            }
            .searchable(text: $_searchText, placement: .platform())
            .onChange(of: scopedQuery.wrappedValue) { _searchText = $0 }
            .onChange(of: _searchText) { scopedQuery.wrappedValue = $0 }
            .compatSearchScopes($_selectedScope) {
                ForEach(Scope.allCases, id: \.displayName) { scope in
                    Text(scope.displayName).tag(scope)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .onAppear {
                scrollProxy = proxy
            }
            .onChange(of: tabSelection.highlightedAppUUID) { newUUID in
                if let uuid = newUUID {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        proxy.scrollTo(uuid, anchor: .center)
                    }
                }
            }
        }
        .overlay {
            if hasNoContent {
                emptyStateView
            }
        }
    }
    
    // MARK: Apps List Content
    @ViewBuilder
    private var appsListContent: some View {
        if !filteredSignedApps.isEmpty, shouldShowSignedSection {
            signedAppsSection
        }

        if !filteredImportedApps.isEmpty, shouldShowImportedSection {
            importedAppsSection
        }
    }
    
    private func _cell(for app: AppInfoPresentable) -> some View {
        LibraryCellView(
            app: app,
            selectedInfoAppPresenting: $_selectedInfoAppPresenting,
            selectedSigningAppPresenting: $_selectedSigningAppPresenting,
            selectedAppUUIDs: $_selectedAppUUIDs,
            isHighlighted: app.uuid == tabSelection.highlightedAppUUID,
            update: _showsUpdates || _selectedScope == .updates ? _update(for: app) : nil,
            onUpdate: _startUpdate,
            onSelectMore: { _beginSelection(with: app) }
        )
    }

    private func _startUpdate(_ update: AppUpdate) {
        if !_updateChecker.autoUpdate(update) {
            _updateRoute = UpdateRoute(key: update.id, sourceIDs: nil)
        }
    }

    // MARK: Signed Apps Section
    @ViewBuilder
    private var signedAppsSection: some View {
        let selectedSignedCount = filteredSignedApps.filter { app in
            guard let uuid = app.uuid else { return false }
            return _selectedAppUUIDs.contains(uuid)
        }.count

        let sectionTitle = _editMode.isEditing && selectedSignedCount > 0
            ? "\(selectedSignedCount) selected"
            : filteredSignedApps.count.description

        NBSection(
            .localized("Signed"),
            secondary: sectionTitle
        ) {
            ForEach(filteredSignedApps, id: \.uuid) { app in
                _cell(for: app)
                    .compatMatchedTransitionSource(id: app.uuid ?? "", ns: _namespace)
                    .id(app.uuid)
            }
            .onMove(perform: _canReorder ? _moveSignedApps : nil)
        }
    }

    // MARK: Imported Apps Section
    @ViewBuilder
    private var importedAppsSection: some View {
        let selectedImportedCount = filteredImportedApps.filter { app in
            guard let uuid = app.uuid else { return false }
            return _selectedAppUUIDs.contains(uuid)
        }.count

        let sectionTitle = _editMode.isEditing && selectedImportedCount > 0
            ? "\(selectedImportedCount) selected"
            : filteredImportedApps.count.description

        NBSection(
            .localized("Imported"),
            secondary: sectionTitle
        ) {
            ForEach(filteredImportedApps, id: \.uuid) { app in
                _cell(for: app)
                    .compatMatchedTransitionSource(id: app.uuid ?? "", ns: _namespace)
                    .id(app.uuid)
            }
            .onMove(perform: _canReorder ? _moveImportedApps : nil)
        }
    }

    // MARK: Empty State View
    @ViewBuilder
    private var emptyStateView: some View {
        if _selectedScope == .updates {
            NBContentUnavailable(
                .localized("Up to Date"),
                systemImage: "checkmark.circle",
                description: .localized("No newer version in your sources.")
            ) {}
        } else {
            _noAppsView
        }
    }

    private var _noAppsView: some View {
        NBContentUnavailable(
            .localized("No Apps"),
            systemImage: "questionmark.app.fill",
            description: .localized("Get started by importing your first IPA file.")
        ) {
            Menu {
                importMenuActions
            } label: {
                NBButton(.localized("Import"), style: .text)
            }
        }
    }
    
    // MARK: Selection Action Bar
    @ViewBuilder
    private var selectionActionBar: some View {
        let selection = selectedApps()
        let canSign = selection.contains { !$0.isSigned }
        let canInstall = !selection.isEmpty && selection.allSatisfy { $0.isSigned }

        HStack(spacing: 10) {
            if canInstall {
                _actionButton(.localized("Install"), systemImage: "square.and.arrow.down") {
                    _startBatch(.install)
                }
            } else {
                _actionButton(.localized("Sign"), systemImage: "signature", isDisabled: !canSign) {
                    _startBatch(.sign)
                }
                _actionButton(.localized("Sign & Install"), systemImage: "square.and.arrow.down.on.square", isDisabled: !canSign) {
                    _startBatch(.signAndInstall)
                }
            }

            Button(role: .destructive) {
                bulkDeleteSelectedApps()
            } label: {
                Image(systemName: "trash")
                    .accessibilityLabel(String.localized("Delete"))
                    .font(.body.weight(.medium))
                    .frame(height: 34)
                    .padding(.horizontal, 14)
            }
            .buttonStyle(.bordered)
            .tint(.red)
            .disabled(_selectedAppUUIDs.isEmpty)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.bar)
        .reportsBottomBarHeight()
    }

    @ViewBuilder
    private func _actionButton(
        _ title: String,
        systemImage: String,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.medium))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity)
                .frame(height: 34)
        }
        .buttonStyle(.borderedProminent)
        .disabled(isDisabled || _selectedAppUUIDs.isEmpty)
    }

    private func openIPAPicker() {
        guard !installQueue.isSheetPresented, !showInstallation, !_showFiles,
              _selectedInfoAppPresenting == nil, _selectedSigningAppPresenting == nil,
              _batchRequest == nil else { return }
        DocumentPicker.open([.ipa, .tipa], multiple: true, folder: .apps) { urls in
            for url in urls { downloadManager.startArchive(from: url, id: "FeatherManualDownload_\(UUID().uuidString)") }
        }
    }

    private func presentAutomaticPicker() {
        guard installQueue.pendingImportRequest, scenePhase == .active,
              !installQueue.isSheetPresented, !showInstallation, !_showFiles,
              !_isDownloadingPresenting, _selectedInfoAppPresenting == nil,
              _selectedSigningAppPresenting == nil, _batchRequest == nil else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            guard scenePhase == .active, UIApplication.shared.applicationState == .active, installQueue.pendingImportRequest,
                  UIApplication.topViewController()?.presentedViewController == nil,
                  !(UIApplication.topViewController() is UIDocumentPickerViewController) else { return }
            installQueue.pendingImportRequest = false
            openIPAPicker()
        }
    }

    // MARK: Import Menu Actions
    @ViewBuilder
    private var importMenuActions: some View {
        Button(.localized("Import from Files"), systemImage: "folder") {
            openIPAPicker()
        }
        Button("In-App File Manager", systemImage: "folder") { _showFiles = true }
        Button("Browser / WebDAV Wireless Transfer", systemImage: "wifi") { showWireless = true }
        PasteButton(payloadType: String.self) { strings in
            guard AppLockManager.shared.isUnlocked,
                  let raw = strings.first,
                  let c = URLComponents(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
                  ["https", "http"].contains(c.scheme?.lowercased() ?? ""),
                  c.host != nil, c.user == nil, c.password == nil,
                  let url = c.url, ["ipa", "tipa"].contains(url.pathExtension.lowercased()) else {
                Toast.error("Paste an HTTP(S) IPA link without embedded credentials."); return
            }
            _alertDownloadString = url.absoluteString
            Presentation.afterDismiss { _isDownloadingPresenting = true }
        }

        Button(.localized("Import from URL"), systemImage: "globe") {
            Presentation.afterDismiss { _isDownloadingPresenting = true }
        }
    }

    // MARK: URL Import Alert
    @ViewBuilder
    private var urlImportAlert: some View {
        TextField(.localized("URL"), text: $_alertDownloadString)
            .textInputAutocapitalization(.never)
        Button(.localized("Cancel"), role: .cancel) {
            _alertDownloadString = ""
        }
        Button(.localized("OK")) {
            if let url = URL(string: _alertDownloadString) {
                _ = downloadManager.startDownload(
                    from: url,
                    id: "FeatherManualDownload_\(UUID().uuidString)"
                )
            }
        }
    }
}

// MARK: - Extension: Batch
extension LibraryView {
    struct BatchRequest: Identifiable {
        let id = UUID()
        let apps: [AppInfoPresentable]
        let mode: BatchJobRunner.Mode
    }

    private func selectedApps() -> [AppInfoPresentable] {
        getAllApps().filter { app in
            guard let uuid = app.uuid else { return false }
            return _selectedAppUUIDs.contains(uuid)
        }
    }

    private func _beginSelection(with app: AppInfoPresentable) {
        guard let uuid = app.uuid else { return }

        withAnimation {
            _editMode = .active
            _selectedAppUUIDs = [uuid]
        }
    }

    private func _startBatch(_ mode: BatchJobRunner.Mode) {
        let apps = selectedApps()
        guard !apps.isEmpty else { return }

        _batchRequest = BatchRequest(apps: apps, mode: mode)
        _selectedAppUUIDs.removeAll()
        _editMode = .inactive
    }
}

// MARK: - Extension: Reorder
extension LibraryView {
    private func _moveSignedApps(from source: IndexSet, to destination: Int) {
        var apps = filteredSignedApps
        apps.move(fromOffsets: source, toOffset: destination)

        for (index, app) in apps.enumerated() {
            app.sortIndex = Int32(index)
        }
        Storage.shared.saveContext()
    }

    private func _moveImportedApps(from source: IndexSet, to destination: Int) {
        var apps = filteredImportedApps
        apps.move(fromOffsets: source, toOffset: destination)

        for (index, app) in apps.enumerated() {
            app.sortIndex = Int32(index)
        }
        Storage.shared.saveContext()
    }
}

// MARK: - Extension: Bulk Delete
extension LibraryView {
    private func bulkDeleteSelectedApps() {
        let apps = selectedApps()
        DestructiveConfirm.present(title: "Delete Selected Library Apps?", message: "Removes \(apps.count) Library entries. Installed apps are not uninstalled. Active signing/import work blocks deletion.") {
            guard StorageWorkLease.withCleanup({ Storage.shared.trashApps(apps) }) else {
                Toast.error("Work is active. Wait for signing/import/export to finish."); return
            }
            _selectedAppUUIDs.removeAll(); _editMode = .inactive
        }
    }
    
    private func getAllApps() -> [AppInfoPresentable] {
        var allApps: [AppInfoPresentable] = []

        if shouldShowSignedSection {
            allApps.append(contentsOf: filteredSignedApps)
        }

        if shouldShowImportedSection {
            allApps.append(contentsOf: filteredImportedApps)
        }

        return allApps
    }

    private var areAllAppsSelected: Bool {
        let allApps = getAllApps()
        let allUUIDs = Set(allApps.compactMap { $0.uuid })
        return !allUUIDs.isEmpty && _selectedAppUUIDs == allUUIDs
    }

    private func selectAllApps() {
        if areAllAppsSelected {
            _selectedAppUUIDs.removeAll()
        } else {
            let allApps = getAllApps()
            _selectedAppUUIDs = Set(allApps.compactMap { $0.uuid })
        }
    }
}

// MARK: - Extension: View (Sort)
extension LibraryView {
    private struct SortableApp<T: AppInfoPresentable>: SortableItem {
        let app: T
        let sortSize: Int64
        var sortName: String { app.name ?? "" }
        var sortDate: Date { app.date ?? .distantPast }
    }

    private var _sort: ItemSortOption? {
        ItemSortOption(rawValue: _sortRaw)
    }

    private func _sorted<T: AppInfoPresentable>(_ apps: [T]) -> [T] {
        if _sortRaw == "expiry" {
            return apps.sorted {
                let a = ($0 as? Signed)?.certificate?.expiration
                let b = ($1 as? Signed)?.certificate?.expiration
                switch (a, b) {
                case let (a?, b?): return a < b
                case (_?, nil): return true
                default: return false
                }
            }
        }
        guard let sort = _sort else { return apps }
        return apps
            .map { SortableApp(app: $0, sortSize: $0.uuid.flatMap { _sizes[$0] } ?? 0) }
            .sorted(by: sort.comparator())
            .map(\.app)
    }

    private func _loadSizes() async {
        guard _sort == .sizeLargest else { return }

        let apps: [AppInfoPresentable] = Array(_signedApps) + Array(_importedApps)
        let missing = apps.compactMap { app -> (String, URL)? in
            guard let uuid = app.uuid, _sizes[uuid] == nil, let dir = Storage.shared.getUuidDirectory(for: app) else { return nil }
            return (uuid, dir)
        }
        guard !missing.isEmpty else { return }

        let sizes = await Task.detached(priority: .userInitiated) {
            missing.reduce(into: [String: Int64]()) { $0[$1.0] = FileManager.default.allocatedSize(at: $1.1) }
        }.value
        _sizes.merge(sizes) { $1 }
    }

    enum Scope: CaseIterable {
        case all
        case signed
        case imported
        case updates
        
        var displayName: String {
            switch self {
            case .all: return .localized("All")
            case .signed: return .localized("Signed")
            case .imported: return .localized("Imported")
            case .updates: return .localized("Updates")
            }
        }

        var systemImage: String {
            switch self {
            case .all: "square.grid.2x2"
            case .signed: "signature"
            case .imported: "square.and.arrow.down"
            case .updates: "arrow.down.circle"
            }
        }
    }
}

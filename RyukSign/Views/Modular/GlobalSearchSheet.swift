// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import CoreData

enum SofuSearchScope: String, CaseIterable, Identifiable {
    case all = "All", store = "Store", library = "Library"
    var id: String { rawValue }
}

struct GlobalSearchSheet: View {
    var initialScope: SofuSearchScope = .all
    @State private var scope: SofuSearchScope
    init(initialScope: SofuSearchScope = .all) {
        self.initialScope = initialScope
        _scope = State(initialValue: initialScope)
    }
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = ODCatalogStore.shared
    @FetchRequest(entity: CertificatePair.entity(), sortDescriptors: CertificatePair.sortDescriptors) private var certificates: FetchedResults<CertificatePair>
    @FetchRequest(entity: AltSource.entity(), sortDescriptors: [NSSortDescriptor(keyPath: \AltSource.name, ascending: true)]) private var sources: FetchedResults<AltSource>
    @State private var query = ""
    @State private var recents = UserDefaults.standard.stringArray(forKey: "SofuTest.globalSearch.recents") ?? []
    @State private var revision = 0
    private var library: [AppInfoPresentable] {
        Storage.shared.getAllApps().filter { query.isEmpty || ($0.name ?? "").localizedCaseInsensitiveContains(query) || ($0.identifier ?? "").localizedCaseInsensitiveContains(query) }
    }
    var body: some View {
        NavigationStack {
            List {
                Picker("Search Scope", selection: $scope) {
                    ForEach(SofuSearchScope.allCases) { Text($0.rawValue).tag($0) }
                }.pickerStyle(.segmented)
                if query.isEmpty, !recents.isEmpty {
                    Section("Recent Searches") {
                        ForEach(recents, id: \.self) { term in Button(term) { query = term } }
                        Button("Clear Recent Searches", role: .destructive) { recents = []; UserDefaults.standard.removeObject(forKey: "SofuTest.globalSearch.recents") }
                    }
                }
                if scope != .library {
                Section("Store apps & games") {
                    ForEach(Array((query.isEmpty ? store.catalog.apps : store.catalog.search(query)).prefix(50))) { entry in
                        NavigationLink(entry.app.currentName) { ODAppPageView(entry: entry) }
                    }
                }
                }
                if scope != .store {
                Section("Library") {
                    ForEach(Array(library.enumerated()), id: \.offset) { _, app in
                        NavigationLink(app.name ?? "App") { LibraryInfoView(app: app) }
                    }
                }
                }
                if scope == .all {
                Section("Sources") {
                    ForEach(sources.filter { query.isEmpty || ($0.name ?? "").localizedCaseInsensitiveContains(query) || ($0.sourceURL?.absoluteString ?? "").localizedCaseInsensitiveContains(query) }, id: \.objectID) { source in
                        NavigationLink(source.name ?? source.sourceURL?.host ?? "Source") { SourcesView() }
                    }
                    NavigationLink("Manage sources, including unloaded repositories") { SourcesView() }
                }
                Section("Certificates") {
                    ForEach(certificates.filter { query.isEmpty || ($0.nickname ?? "Certificate").localizedCaseInsensitiveContains(query) }, id: \.objectID) { cert in
                        NavigationLink(cert.nickname ?? "Certificate") { CertificatesView() }
                    }
                }
                Section("Settings") {
                    if query.isEmpty || "Store Membership".localizedCaseInsensitiveContains(query) {
                        NavigationLink("Store Membership") { OmniSourceVIPView() }
                    }
                    ForEach(SettingsPage.allCases.filter { query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) || $0.searchKeywords.contains(where: { $0.localizedCaseInsensitiveContains(query) }) || $0.settings.contains(where: { $0.localizedCaseInsensitiveContains(query) }) }, id: \.self) { page in
                        NavigationLink(page.title) { page.destination }
                    }
                    if query.isEmpty || "Customize Tabs Theme App Icon Cellular Backup Vault".localizedCaseInsensitiveContains(query) {
                        NavigationLink("Customize Tabs") { SofuTabCustomizationView() }
                        NavigationLink("Theme & App Icon") { SofuThemeSettingsView() }
                        NavigationLink("Documents snapshots") { SofuDocumentsBackupView() }
                    }
                }
                }
            }
            .navigationTitle("Search")
            .onChange(of: initialScope) { scope = $0 }
            .modifier(SofuAccountToolbar())
            .searchable(text: $query, prompt: "Apps, games, IPAs, sources, certificates, settings")
            .onSubmit(of: .search) {
                let term = String(query.trimmingCharacters(in: .whitespacesAndNewlines).prefix(200))
                guard !term.isEmpty else { return }
                recents = Array(([term] + recents.filter { $0.caseInsensitiveCompare(term) != .orderedSame }).prefix(10))
                UserDefaults.standard.set(recents, forKey: "SofuTest.globalSearch.recents")
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() } } }
            .task { await store.load() }
            .onReceive(NotificationCenter.default.publisher(for: .NSManagedObjectContextObjectsDidChange, object: Storage.shared.context)) { _ in revision += 1 }
            // Ensure library snapshots are re-read when storage changes.
            .id(revision)
        }
    }
}

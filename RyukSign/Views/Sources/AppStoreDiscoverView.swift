// SPDX-License-Identifier: GPL-3.0-or-later
// Composes the existing Odysseus catalog, Get pipeline and app detail pages.
import SwiftUI
import CoreData
import NimbleViews
import AltSourceKit

enum SofuStoreSection: String, CaseIterable, Identifiable {
    case today = "All", games = "Games", apps = "Apps", tweaked = "Tweaked", emulators = "Emulators", utilities = "Utilities", sources = "Sources"
    var id: String { rawValue }
}

struct AppStoreDiscoverView: View {
    @Environment(\.sofuScopedSearchActive) private var scopedSearchActive
    @Environment(\.sofuScopedQuery) private var scopedQuery
    @Environment(\.sofuScopedSearchVisible) private var scopedSearchVisible
    @ObservedObject private var store = ODCatalogStore.shared
    @ObservedObject private var feeds = SourcesViewModel.shared
    @ObservedObject private var updateChecker = AppUpdateChecker.shared
    @FetchRequest(entity: AltSource.entity(), sortDescriptors: [NSSortDescriptor(keyPath: \AltSource.name, ascending: true)]) private var sources: FetchedResults<AltSource>
    @State private var section: SofuStoreSection
    @State private var query = ""
    @State private var recents: [String] = UserDefaults.standard.stringArray(forKey: "SofuTest.modular.store.recentSearches.v1") ?? []
    @FocusState private var searchFocused: Bool
    init(initialSection: SofuStoreSection = .today) { _section = State(initialValue: initialSection) }
    private var entries: [ODCatalogApp] {
        let candidates = query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? store.catalog.apps : store.catalog.search(query)
        return candidates.filter { entry in
            let game = entry.category?.localizedCaseInsensitiveContains("game") == true
            if section == .tweaked { return entry.category?.localizedCaseInsensitiveContains("tweak") == true }
            if section == .emulators { return entry.category?.localizedCaseInsensitiveContains("emulat") == true }
            if section == .utilities { return entry.category?.localizedCaseInsensitiveContains("utilit") == true }
            return section == .games ? game : section == .apps ? !game : true
        }
    }
    private var suggestions: [String] {
        // Derived from this user's sources, never fabricated global popularity.
        Array(Set(store.catalog.apps.compactMap(\.category))).sorted().prefix(6).map { $0 }
    }
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Outside the scrolling content: pinned directly below the navigation header.
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(SofuStoreSection.allCases.filter { $0 != .sources }) { category in
                            Button(category.rawValue) { section = category }
                                .buttonStyle(.bordered).tint(section == category ? .accentColor : .secondary)
                        }
                    }.padding(.horizontal)
                }.padding(.vertical, 4).padding(.vertical, 8)
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 22) {
                        if section == .sources { sourceResults }
                        else {
                            if query.isEmpty && section == .today {
                                featured
                                if !combinedNews.isEmpty { SourceNewsView(news: combinedNews) }
                            }
                            if query.isEmpty { chips }
                            if query.isEmpty && !entries.isEmpty { charts }
                            Text(query.isEmpty ? "Catalog charts · recently updated" : "Search results").font(.title2.bold())
                            Text("Ordered from your configured sources, not App Store download rankings.").font(.caption).foregroundStyle(.secondary)
                            if entries.isEmpty {
                                Text(store.isLoading ? "Loading sources…" : "No matching apps. Add a source or change your search.").foregroundStyle(.secondary)
                            }
                            ForEach(entries.sorted { ($0.updatedDate ?? .distantPast) > ($1.updatedDate ?? .distantPast) }) { entry in
                                appRow(entry)
                            }
                        }
                        Divider()
                        NavigationLink("Browse all apps") { ODDiscoverView(showsSearch: true) }
                        NavigationLink("Browse source directory") { BariStoreDirectoryView() }
                        NavigationLink("App Store Fetcher · availability") { AppStoreFetcherView() }
                    }.padding(20).frame(maxWidth: 1100).frame(maxWidth: .infinity).safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 16) }
                }
                .refreshable { await store.load(force: true); _ = await updateChecker.checkNow() }
            }
            .navigationTitle(scopedSearchVisible ? "Search" : "Store")
            .toolbar {
                if scopedSearchVisible {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Done") {
                            UIApplication.shared.endEditing()
                            scopedSearchActive.wrappedValue = false
                        }
                    }
                }
                ToolbarItem(placement: .topBarLeading) { NavigationLink { SourcesView() } label: {
                    Label("Sources", systemImage: "globe").labelStyle(.titleAndIcon)
                        .font(.subheadline.weight(.semibold)).padding(.horizontal, 8).padding(.vertical, 6)
                        .background(Color.accentColor.opacity(0.1), in: Capsule())
                } }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { SofuUpdatesHubView() } label: {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .overlay(alignment: .topTrailing) {
                                if updateChecker.updateCount > 0 {
                                    Text(String(updateChecker.updateCount)).font(.caption2).padding(3).background(.red, in: Circle()).foregroundStyle(.white).offset(x: 8, y: -8)
                                }
                            }
                    }.accessibilityLabel("Updates")
                }
            }
            .modifier(SofuAccountToolbar())
            .onChange(of: scopedQuery.wrappedValue) { query = $0 }
            .onChange(of: query) { scopedQuery.wrappedValue = $0 }
            .safeAreaInset(edge: .bottom) {
                if !scopedSearchVisible {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                    TextField("Search Store", text: $query).focused($searchFocused).submitLabel(.search).onSubmit(rememberSearch)
                        .autocorrectionDisabled()
                    if !query.isEmpty { Button { query = "" } label: { Image(systemName: "xmark.circle.fill") }.accessibilityLabel("Clear Store search") }
                }.padding(15).background(.regularMaterial, in: Capsule()).padding(.horizontal, 20).padding(.vertical, 8)
            }
                }
            .onAppear { query = scopedQuery.wrappedValue }
            .task { await store.refreshIfNeeded() }
        }
    }
    private var combinedNews: [ASRepository.News] {
        guard UserDefaults.standard.object(forKey: "RyukSign.sourcesCombinedNews") as? Bool ?? true else { return [] }
        var seen = Set<String>()
        return Array(feeds.sources.values.flatMap { $0.news ?? [] }.filter { seen.insert($0.id).inserted }
            .sorted { ($0.date?.date ?? .distantPast) > ($1.date?.date ?? .distantPast) }.prefix(15).reversed())
    }
    private var charts: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Top Charts · your catalog").font(.title2.bold())
            Text("Recently updated, not download popularity.").font(.caption).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHGrid(rows: Array(repeating: GridItem(.fixed(78)), count: 3), spacing: 22) {
                    ForEach(Array(entries.sorted { ($0.updatedDate ?? .distantPast) > ($1.updatedDate ?? .distantPast) }.prefix(18))) { entry in
                        appRow(entry).frame(width: 320)
                    }
                }
            }.padding(.vertical, 4)
        }
    }
    private var chips: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !recents.isEmpty { chipRow("Recent", values: recents) }
            if !suggestions.isEmpty { chipRow("Explore your catalog", values: suggestions) }
            if !recents.isEmpty { Button("Clear recent searches") { recents = []; UserDefaults.standard.removeObject(forKey: "SofuTest.modular.store.recentSearches.v1") }.font(.caption) }
        }
    }
    private func chipRow(_ title: String, values: [String]) -> some View {
        VStack(alignment: .leading) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack { ForEach(values, id: \.self) { value in Button(value) { query = value; rememberSearch() }.buttonStyle(.bordered).clipShape(Capsule()) } }
            }.padding(.vertical, 4)
        }
    }
    private func rememberSearch() {
        let value = String(query.trimmingCharacters(in: .whitespacesAndNewlines).prefix(100))
        guard !value.isEmpty else { return }
        recents = Array(([value] + recents.filter { $0 != value }).prefix(8))
        UserDefaults.standard.set(recents, forKey: "SofuTest.modular.store.recentSearches.v1")
    }
    private var featured: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(store.catalog.featured) { entry in
                    NavigationLink { ODAppPageView(entry: entry) } label: {
                        ZStack(alignment: .bottomLeading) {
                            SofuCachedImage(url: entry.app.iconURL).blur(radius: 25).overlay(.black.opacity(0.4))
                            VStack(alignment: .leading, spacing: 10) {
                                Text("FEATURED BY YOUR SOURCE").font(.caption.bold())
                                SofuCachedImage(url: entry.app.iconURL).frame(width: 64, height: 64).clipShape(RoundedRectangle(cornerRadius: 16))
                                Text(entry.app.currentName).font(.title2.bold()).lineLimit(2).fixedSize(horizontal: false, vertical: true)
                                Text(entry.primary.sourceName).font(.caption)
                            }.foregroundStyle(.white).padding(22)
                        }.frame(width: 320, height: 280).clipShape(RoundedRectangle(cornerRadius: 26))
                    }.buttonStyle(.plain)
                }
            }
        }.padding(.vertical, 4)
    }
    private func appRow(_ entry: ODCatalogApp) -> some View {
        HStack(spacing: 14) {
            NavigationLink { ODAppPageView(entry: entry) } label: {
                HStack(spacing: 14) {
                    SofuCachedImage(url: entry.app.iconURL).frame(width: 56, height: 56).clipShape(RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.app.currentName).font(.headline).foregroundStyle(.primary)
                        Text("\(entry.sourceCount) source(s) · \(entry.category ?? "App")").font(.caption).foregroundStyle(.secondary)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
            }.buttonStyle(.plain)
            ODGetButton(app: entry.app)
        }
    }
    private var sourceResults: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(sources.filter { query.isEmpty || ($0.name ?? "").localizedCaseInsensitiveContains(query) || ($0.sourceURL?.absoluteString ?? "").localizedCaseInsensitiveContains(query) }, id: \.objectID) { source in
                NavigationLink { SourcesView() } label: {
                    Label(source.name ?? source.sourceURL?.host ?? "Source", systemImage: "globe")
                }
            }
            NavigationLink("Manage all sources / add repository / scan QR") { SourcesView() }
        }
    }
}

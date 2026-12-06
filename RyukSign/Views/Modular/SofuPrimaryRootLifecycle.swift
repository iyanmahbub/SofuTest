// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import CoreSpotlight
import CoreData
import UniformTypeIdentifiers

private struct SofuLegacyNavigationOnlyKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var sofuLegacyNavigationOnly: Bool {
        get { self[SofuLegacyNavigationOnlyKey.self] }
        set { self[SofuLegacyNavigationOnlyKey.self] = newValue }
    }
}

struct SofuPrimaryRootLifecycle: ViewModifier {
    @Environment(\.scenePhase) private var phase
    @AppStorage("SofuTest.spotlightLibrary") private var spotlight = false
    @ObservedObject private var lock = AppLockManager.shared
    func body(content: Content) -> some View {
        content.task {
            await SofuLibrarySearch.refresh()
            SofuDocumentsSnapshotManager.shared.start()
            await ODCatalogStore.shared.load()
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSManagedObjectContextDidSave)) { _ in
            Task { await SofuLibrarySearch.refresh() }
        }
        .onChange(of: spotlight) { _ in Task { await SofuLibrarySearch.refresh() } }
        .onChange(of: lock.isAppLockEnabled) { _ in Task { await SofuLibrarySearch.refresh() } }
        .onContinueUserActivity(CSSearchableItemActionType) { activity in
            guard lock.isUnlocked, spotlight,
                  let uuid = activity.userInfo?[CSSearchableItemActivityIdentifier] as? String,
                  SofuLibrarySearch.apps().contains(where: { $0.uuid == uuid }) else { return }
            TabSelectionObserver.shared.navigateToLibraryWithHighlight(uuid: uuid)
        }
        .onChange(of: phase) { value in
            if value == .background { SofuDocumentsSnapshotManager.shared.disarm() }
            if value == .active { VIPAccessManager.shared.validateSession(); Task { await SofuLibrarySearch.refresh() } }
        }
    }
}

// Independent, opt-in library metadata index. Never index certificate or source URLs.
@MainActor private enum SofuLibrarySearch {
    static var updating = false
    static var pending = false
    static func apps() -> [AppInfoPresentable] {
        let c = Storage.shared.context
        let signed = (try? c.fetch(Signed.fetchRequest())) ?? []
        let imported = (try? c.fetch(Imported.fetchRequest())) ?? []
        return signed.map { $0 as AppInfoPresentable } + imported.map { $0 as AppInfoPresentable }
    }
    static func refresh() async {
        guard CSSearchableIndex.isIndexingAvailable() else { return }
        if updating { pending = true; return }
        updating = true
        repeat {
            pending = false
            do {
                let index = CSSearchableIndex.default()
                try await index.deleteSearchableItems(withDomainIdentifiers: ["SofuTest.library"])
                if UserDefaults.standard.bool(forKey: "SofuTest.spotlightLibrary"), !AppLockManager.shared.isAppLockEnabled {
                    let items = apps().compactMap { app -> CSSearchableItem? in
                        guard let uuid = app.uuid else { return nil }
                        let a = CSSearchableItemAttributeSet(contentType: .application)
                        a.title = app.name ?? "App"
                        a.contentDescription = [app.identifier, app.version].compactMap { $0 }.joined(separator: " · ")
                        return CSSearchableItem(uniqueIdentifier: uuid, domainIdentifier: "SofuTest.library", attributeSet: a)
                    }
                    try await index.indexSearchableItems(items)
                }
            } catch { /* Retry on next library save or foreground transition. */ }
        } while pending
        updating = false
    }
}

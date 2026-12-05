// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI

private struct SofuLegacyNavigationOnlyKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var sofuLegacyNavigationOnly: Bool {
        get { self[SofuLegacyNavigationOnlyKey.self] }
        set { self[SofuLegacyNavigationOnlyKey.self] = newValue }
    }
}

struct SofuPrimaryRootLifecycle: ViewModifier {
    @Environment(\.scenePhase) private var phase
    func body(content: Content) -> some View {
        content.task {
            SofuDocumentsSnapshotManager.shared.start()
            await ODCatalogStore.shared.load()
        }.onChange(of: phase) { value in
            if value == .background { SofuDocumentsSnapshotManager.shared.disarm() }
            if value == .active { VIPAccessManager.shared.validateSession() }
        }
    }
}

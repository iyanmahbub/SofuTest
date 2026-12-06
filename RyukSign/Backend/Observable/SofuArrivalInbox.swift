import Foundation
import SwiftUI

@MainActor
final class SofuArrivalInbox: ObservableObject {
    static let shared = SofuArrivalInbox()
    static let policyKey = "SufoStore.automation.arrivalPolicy"
    private static let queueKey = "SufoStore.automation.arrivalQueue"
    @Published private(set) var uuids: [String]
    private init() { uuids = UserDefaults.standard.stringArray(forKey: Self.queueKey) ?? [] }
    var collects: Bool { UserDefaults.standard.string(forKey: Self.policyKey) == "collect" }
    var apps: [AppInfoPresentable] { Storage.shared.getAllApps().filter { uuids.contains($0.uuid ?? "") } }
    func append(_ app: AppInfoPresentable) {
        guard let uuid = app.uuid, !uuids.contains(uuid) else { return }
        uuids.append(uuid)
        save()
    }
    func clear() { uuids.removeAll(); save() }
    private func save() { UserDefaults.standard.set(uuids, forKey: Self.queueKey) }
}

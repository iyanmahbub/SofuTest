import Foundation
import UIKit
import SwiftUI
import NimbleExtensions

@MainActor
final class SofuAccountRefreshCoordinator: ObservableObject {
    static let shared = SofuAccountRefreshCoordinator()
    @Published private(set) var busy = false
    @Published private(set) var message: String?
    private init() {}

    func refresh(accountID: String, teamID: String) async {
        let candidates = ODAppleIDSignedApps.shared.refreshCandidates(
            accountID: accountID, teamID: teamID, before: Date().addingTimeInterval(2 * 86400)
        )
        await resign(uuids: candidates.keys.sorted(), accountID: accountID, reassigning: false)
    }

    func reassign(uuid: String, accountID: String) async {
        await resign(uuids: [uuid], accountID: accountID, reassigning: true)
    }

    private func resign(uuids: [String], accountID: String, reassigning: Bool) async {
        let manager = ODAppleIDManager.shared
        guard !busy, !manager.isWorking, !manager.isSigningOperationActive else { return }
        guard UIApplication.shared.applicationState == .active else {
            message = "Open SufoStore to renew apps and approve installation."
            return
        }
        guard !uuids.isEmpty else { message = "No account-owned library profiles expire in the next two days."; return }
        busy = true
        defer { busy = false; ExpiryWidgetPublisher.publish() }
        let previous = manager.account?.appleID
        manager.switchActiveAccount(to: accountID)
        guard manager.account?.appleID.caseInsensitiveCompare(accountID) == .orderedSame, manager.isSignedIn else {
            message = "Sign in to this account before renewing apps."
            return
        }
        defer {
            if let previous { manager.switchActiveAccount(to: previous) }
        }
        var queued = 0
        var failures: [String] = []
        for uuid in uuids {
            guard !Task.isCancelled, UIApplication.shared.applicationState == .active else { break }
            guard manager.account?.appleID.caseInsensitiveCompare(accountID) == .orderedSame else {
                failures.append("The active account changed. Remaining apps were not signed.")
                break
            }
            guard let app = Storage.shared.getAllApps().first(where: { $0.uuid == uuid }) else {
                failures.append("A library archive is missing; import its IPA again.")
                continue
            }
            do {
                var options = ODSignPipeline.shared.defaultOptions(for: app, certificate: nil)
                options.appIdentifier = app.identifier
                options.appName = app.name
                if reassigning, let record = ODAppleIDSignedApps.shared.info(for: uuid),
                   record.bundleIdentifier.hasSuffix("." + record.teamID) {
                    options.appIdentifier = String(record.bundleIdentifier.dropLast(record.teamID.count + 1))
                }
                options.post_deleteAppAfterSigned = false
                options.post_installAppAfterSigned = false
                let signedUUID = try await ODSignPipeline.shared.sign(app, options: options, identity: .appleID, preservingBundleIdentifier: !reassigning)
                ODSignPipeline.shared.install(signedUUID: signedUUID)
                queued += 1
            } catch { failures.append(error.localizedDescription) }
        }
        message = "\(queued) signed app(s) queued for installation. iOS consent is required."
        if !failures.isEmpty { message = (message ?? "") + " " + failures.joined(separator: " ") }
        AppHaptics.result(failures.isEmpty ? .success : .warning)
    }
}

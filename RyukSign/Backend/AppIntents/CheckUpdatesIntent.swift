//
//  CheckUpdatesIntent.swift
//  RyukSign
//
//  Ported from huzaifah1530-bot/SideKick
//

import AppIntents
import Foundation

@available(iOS 16.0, *)
struct CheckUpdatesIntent: AppIntent {
    static var title: LocalizedStringResource = "Check for App Updates"
    static var description = IntentDescription("Checks added sources and GitHub repositories for newer IPA releases.")
    static var openAppWhenRun: Bool = false

    static var authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard AppLockManager.shared.isUnlocked else { throw BatSignIntentError.locked }
        let count = await AppUpdateChecker.shared.checkNow()
        return .result(dialog: "Source check finished. \(count) pending update(s) in the loaded catalog. Unreachable sources may retain cached listings.")
    }
}

struct InstallPendingUpdatesIntent: AppIntent {
    static var title: LocalizedStringResource = "Install Pending Updates"
    static var description = IntentDescription("Downloads updates with an unambiguous source for signing. Open SufoStore to approve installation; holds and install windows are respected.")
    static var openAppWhenRun = true
    static var authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard AppLockManager.shared.isUnlocked else { throw BatSignIntentError.locked }
        _ = await AppUpdateChecker.shared.checkNow()
        let count = AppUpdateChecker.shared.installPendingUpdates()
        return .result(dialog: "Queued \(count) update download(s). Review ambiguous sources in Updates. Installation is not yet confirmed.")
    }
}

enum BatSignIntentError: LocalizedError {
    case locked
    var errorDescription: String? { "Open and unlock SufoStore before running this action." }
}

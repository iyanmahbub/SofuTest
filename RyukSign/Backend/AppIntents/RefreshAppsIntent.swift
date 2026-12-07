//
//  RefreshAppsIntent.swift
//  RyukSign
//
//  Ported from huzaifah1530-bot/SideKick
//

import AppIntents
import Foundation

@available(iOS 16.0, *)
struct RefreshAppsIntent: AppIntent {
    static var title: LocalizedStringResource = "Refresh Sideloaded Apps"
    static var description = IntentDescription("Checks OCSP certificate status and refreshes app provisioning state.")
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        await ODCertificateStatusStore.shared.checkAllIfNeeded(force: true)
        return .result(dialog: "Refreshed certificate and app status.")
    }
}

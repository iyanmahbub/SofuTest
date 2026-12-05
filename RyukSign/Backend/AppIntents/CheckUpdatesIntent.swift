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

    func perform() async throws -> some IntentResult & ProvidesDialog {
        await MainActor.run {
            NotificationCenter.default.post(name: Notification.Name("SofuTest.checkUpdatesIntent"), object: nil)
        }
        return .result(dialog: "Checked for app updates.")
    }
}

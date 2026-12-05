// SPDX-License-Identifier: GPL-3.0-or-later
// Additive iOS 18+ Control Center launcher. Never claims unattended signing.
import WidgetKit
import SwiftUI
import AppIntents

@available(iOSApplicationExtension 18.0, *)
struct SofuWorkspaceControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.sofutest.modular.open-workspace") {
            ControlWidgetButton(action: SofuOpenWorkspaceIntent()) {
                Label("Refresh / Sign", systemImage: "signature")
            }
        }.displayName("SofuTest Workspace")
            .description("Open SofuTest to review refresh status and signing actions.")
    }
}

@available(iOSApplicationExtension 18.0, *)
struct SofuOpenWorkspaceIntent: AppIntent {
    static var title: LocalizedStringResource = "Open SofuTest Workspace"
    static var openAppWhenRun: Bool = true
    func perform() async throws -> some IntentResult { .result() }
}

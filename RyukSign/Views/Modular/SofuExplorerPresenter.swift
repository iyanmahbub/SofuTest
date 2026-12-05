// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import UIKit

@MainActor
enum SofuExplorerPresenter {
    static func present() {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first(where: { $0.activationState == .foregroundActive }),
              let root = scene.windows.first(where: \.isKeyWindow)?.rootViewController else { return }
        var top = root
        while let presented = top.presentedViewController { top = presented }
        let controller = UIHostingController(rootView: SofuExplorerSheet())
        // Let context-menu dismissal complete; do not replace its presenting controller.
        DispatchQueue.main.async { top.present(controller, animated: true) }
    }
}
private struct SofuExplorerSheet: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack { IPAExplorerView().toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() } } } }
    }
}

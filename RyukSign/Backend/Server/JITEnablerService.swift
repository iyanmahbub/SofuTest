// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation
import SwiftUI
import UIKit

/// A real native debugger adapter must implement this contract; opening a VPN is not JIT.
@MainActor
protocol SofuJITAttaching: AnyObject {
    func attach(bundleID: String) async throws -> Int32
}

@MainActor
final class JITEnablerService: ObservableObject {
    static let shared = JITEnablerService()
    @Published private(set) var busy = false
    @Published private(set) var status = "No native debugger transport is linked in this build."
    private var adapter: (any SofuJITAttaching)?
    private init() {}
    func register(adapter: any SofuJITAttaching) { self.adapter = adapter }
    nonisolated static func validBundleID(_ value: String) -> Bool {
        value.utf8.count <= 255 && value.range(of: #"^[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$"#, options: .regularExpression) != nil
    }
    func attach(bundleID: String) async {
        guard !busy, Self.validBundleID(bundleID) else { status = "Invalid bundle ID, or another attachment is running."; return }
        guard let adapter else {
            status = "JIT unavailable: this build has no native process/debugserver adapter. A LocalDevVPN connection alone cannot attach a debugger. No JIT was enabled."
            return
        }
        busy = true; defer { busy = false }
        do {
            let pid = try await adapter.attach(bundleID: bundleID)
            guard pid > 0 else { status = "Debugger adapter did not confirm an attached process. No success is claimed."; return }
            status = "Debugger adapter reports attachment to PID \(pid). JIT support still depends on the target app, signing and iOS."
        } catch { status = "JIT attachment failed: \(error.localizedDescription)" }
    }
    /// External URLs always require explicit device-user approval, just like the Library menu.
    func offer(bundleID: String) {
        guard Self.validBundleID(bundleID), let controller = Self.presenter() else { return }
        let alert = UIAlertController(title: "JIT attachment", message: "Target: \(bundleID). Requires a running compatible app, valid pairing, developer services and a real debugger transport. This build currently has no linked native JIT adapter.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Check / Attach", style: .default) { _ in
            Task { @MainActor in
                await self.attach(bundleID: bundleID)
                let result = UIAlertController(title: "JIT status", message: self.status, preferredStyle: .alert)
                result.addAction(UIAlertAction(title: "OK", style: .cancel))
                Self.presenter()?.present(result, animated: true)
            }
        })
        controller.present(alert, animated: true)
    }
    private static func presenter() -> UIViewController? {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first(where: { $0.activationState == .foregroundActive }), var root = scene.windows.first(where: \.isKeyWindow)?.rootViewController else { return nil }
        while let presented = root.presentedViewController { root = presented }
        return root
    }
}

// SPDX-License-Identifier: GPL-3.0-or-later
// SideSign remains under its own AGPL-3.0 terms; no upstream implementation copied.
import Foundation
import UIKit
import LocalAuthentication

@MainActor
enum CrossAppCertificateImport {
    static func offer(data: Data, password: String) {
        guard data.count <= 256 * 1024 else { return }
        let alert = UIAlertController(title: "Use shared signing certificate?", message: "This replaces the Apple ID signing key stored by SufoStore. Sign in to the matching team first. The certificate must already exist on that team; no certificate will be created or revoked. Only accept material from an app you trust.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Authenticate & Import", style: .default) { _ in
            Task { @MainActor in
                do {
                    let context = LAContext()
                    let authorized = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Approve import of a shared signing key")
                    guard authorized else { return }
                    try await ODAppleIDManager.shared.reuseCertificate(p12: data, password: password)
                    UIAlertController.showAlertWithOk(title: "Certificate Imported", message: "Reused your existing team certificate. No portal certificate was revoked.")
                } catch { UIAlertController.showAlertWithOk(title: "Certificate Import", message: error.localizedDescription) }
            }
        })
        guard let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
              var controller = scene.windows.first(where: \.isKeyWindow)?.rootViewController else { return }
        while let presented = controller.presentedViewController { controller = presented }
        controller.present(alert, animated: true)
    }
}

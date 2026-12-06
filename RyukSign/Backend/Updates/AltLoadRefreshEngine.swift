// SPDX-License-Identifier: GPL-3.0-or-later
// Foreground-only policy coordinator; iOS controls background execution and install consent.
import Foundation
import UIKit
import Combine

@MainActor
final class AltLoadRefreshEngine: ObservableObject {
    static let shared = AltLoadRefreshEngine()
    static let selfHealKey = "SofuTest.updates.selfHeal"
    static let pendingKey = "SofuTest.updates.deferredInstalls"
    @Published private(set) var message: String?
    private var lastCheck = Date.distantPast
    private var healing = false
    private var monitoring = false
    private init() {}

    var allowMobileDataRefresh: Bool {
        get { UserDefaults.standard.bool(forKey: "SofuTest.allowMobileDataRefresh") }
        set { UserDefaults.standard.set(newValue, forKey: "SofuTest.allowMobileDataRefresh") }
    }

    static func windowAllowsInstall(at date: Date = Date(), calendar: Calendar = .current, nightOnly: Bool) -> Bool {
        !nightOnly || calendar.component(.hour, from: date) < 6
    }

    var deferredUUIDs: [String] { UserDefaults.standard.stringArray(forKey: Self.pendingKey) ?? [] }

    func enqueueAutomaticInstall(_ app: AppInfoPresentable) {
        guard let uuid = app.uuid else { return }
        var pending = deferredUUIDs
        if !pending.contains(uuid) { pending.append(uuid) }
        UserDefaults.standard.set(pending, forKey: Self.pendingKey)
        flushDeferredInstalls()
    }

    var automaticInstallAllowed: Bool {
        UIApplication.shared.applicationState == .active && AppLockManager.shared.isUnlocked &&
        !UserDefaults.standard.bool(forKey: "SofuTest.updates.holdAll") &&
        Self.windowAllowsInstall(nightOnly: UserDefaults.standard.bool(forKey: "SofuTest.updates.nightOnlyWindow"))
    }

    func didStart(uuid: String?) {
        guard let uuid else { return }
        UserDefaults.standard.set(deferredUUIDs.filter { $0 != uuid }, forKey: Self.pendingKey)
    }

    func flushDeferredInstalls() {
        guard automaticInstallAllowed else {
            if !deferredUUIDs.isEmpty { message = "Signed apps are waiting for the allowed install window. Open and unlock SufoStore; iOS consent is required." }
            return
        }
        let pending = deferredUUIDs
        for uuid in pending {
            guard let app = Storage.shared.app(withUuid: uuid) as? Signed else { continue }
            InstallQueue.shared.enqueue(app, presentsSheet: false)
        }
        UserDefaults.standard.set(pending.filter { Storage.shared.app(withUuid: $0) != nil }, forKey: Self.pendingKey)
        InstallQueue.shared.activate()
        if !pending.isEmpty { message = "Signed apps queued for installation. Installation is not yet confirmed." }
    }

    func monitorCatalog() async {
        guard !monitoring else { return }
        monitoring = true
        defer { monitoring = false }
        while !Task.isCancelled {
            let defaults = UserDefaults.standard
            let hours = max(1, min(24, defaults.object(forKey: "SufoStore.automation.checkInterval") as? Int ?? 6))
            if UIApplication.shared.applicationState == .active, AppLockManager.shared.isUnlocked {
                flushDeferredInstalls()
                if Date().timeIntervalSince(lastCheck) >= Double(hours) * 3600 {
                    lastCheck = Date()
                    if defaults.object(forKey: "Feather.selfUpdateAutoCheck") as? Bool ?? true {
                        await ODCatalogStore.shared.load(force: true)
                    }
                    await healIfEnabled()
                }
            }
            do { try await Task.sleep(nanoseconds: 60_000_000_000) }
            catch { return }
        }
    }

    /// Opt-in repair of the newest retained archive only, with fresh same-team replacement evidence.
    func healIfEnabled() async {
        guard !healing, UserDefaults.standard.bool(forKey: Self.selfHealKey),
              !UserDefaults.standard.bool(forKey: "SofuTest.updates.holdAll"),
              UIApplication.shared.applicationState == .active, AppLockManager.shared.isUnlocked else { return }
        healing = true
        defer { healing = false }
        await ODCertificateStatusStore.shared.checkAllIfNeeded()
        for app in Storage.shared.getAllApps().compactMap({ $0 as? Signed }) {
            guard !ODAppleIDManager.shared.isSigningOperationActive else { return }
            guard !Task.isCancelled, UIApplication.shared.applicationState == .active,
                  AppLockManager.shared.isUnlocked,
                  !UserDefaults.standard.bool(forKey: "SofuTest.updates.holdAll"),
                  AppCertificateContinuity.previous(for: app)?.uuid == app.uuid,
                  let old = app.certificate, old.revoked || (old.expiration.map { $0 <= Date() } ?? false),
                  let team = Storage.shared.getProvisionFileDecoded(for: old)?.TeamIdentifier.first else { continue }
            let key = "SofuTest.selfHealAttempt." + (app.uuid ?? "unknown")
            guard Date().timeIntervalSince1970 - UserDefaults.standard.double(forKey: key) > 21_600 else { continue }
            let replacement = Storage.shared.getAllCertificates().first { cert in
                guard cert != old, AppCertificateContinuity.usable(cert),
                      Storage.shared.getProvisionFileDecoded(for: cert)?.TeamIdentifier.first == team,
                      let result = ODCertificateStatusStore.shared.result(for: cert) else { return false }
                return result.status == .valid && result.isFresh()
            }
            guard let replacement else { message = "Self-Heal needs a fresh, valid same-team certificate. Import one in Certificates; no identity was changed."; continue }
            UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: key)
            do {
                var options = ODSignPipeline.shared.defaultOptions(for: app, certificate: replacement)
                options.signingOption = .default
                options.appIdentifier = app.identifier
                options.ppqProtection = .disabled
                options.post_deleteAppAfterSigned = false
                options.post_installAppAfterSigned = false
                let uuid = try await ODSignPipeline.shared.sign(app, options: options, identity: .certificate(replacement), preservingBundleIdentifier: true)
                if let signed = Storage.shared.app(withUuid: uuid) { enqueueAutomaticInstall(signed) }
                message = "Self-Heal signed a replacement. Review installation; data continuity is not guaranteed."
                ActivityTimelineStore.shared.log(.selfHeal, title: app.name ?? "App", detail: message ?? "")
            } catch {
                message = "Self-Heal could not sign: " + error.localizedDescription
                ActivityTimelineStore.shared.log(.selfHeal, title: "Self-Heal needs attention", detail: message ?? "")
            }
        }
    }
}

// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation
import CoreData
import WidgetKit

@MainActor
enum ExpiryWidgetPublisher {
    static func publish() {
        let storage = Storage.shared
        let result: ODOCSPResult?
        switch ODSignPipeline.shared.defaultIdentity {
        case .certificate(let cert): result = cert.flatMap { ODCertificateStatusStore.shared.result(for: $0) }
        case .appleID: result = ODCertificateStatusStore.shared.results[ODCertificateStatusStore.appleIDKey]
        }
        var status = "Unknown"
        if let result, result.signatureVerified {
            switch result.status {
            case .valid: status = "Valid"
            case .revoked: status = "Revoked"
            default: break
            }
        }
        let request: NSFetchRequest<Signed> = Signed.fetchRequest()
        let signed = (try? storage.context.fetch(request)) ?? []
        let apps = signed.compactMap { app -> ExpiryWidgetSnapshot.App? in
            guard let directory = storage.getAppDirectory(for: app),
                  let profile = CertificateReader(directory.appendingPathComponent("embedded.mobileprovision")).decoded else { return nil }
            return .init(id: app.uuid ?? app.objectID.uriRepresentation().absoluteString,
                         name: app.name ?? "App", expiresAt: profile.ExpirationDate)
        }.sorted { $0.expiresAt < $1.expiresAt }
        let snapshot = ExpiryWidgetSnapshot(updatedAt: Date(), certificateStatus: status,
            checkedAt: result?.checkedAt, validUntil: result?.nextUpdate, apps: Array(apps.prefix(8)))
        guard let data = try? JSONEncoder().encode(snapshot),
              let defaults = UserDefaults(suiteName: ExpiryWidgetSnapshot.suite) else { return }
        defaults.set(data, forKey: ExpiryWidgetSnapshot.key)
        WidgetCenter.shared.reloadTimelines(ofKind: "SofuTest.ExpiryStatus")
    }
}

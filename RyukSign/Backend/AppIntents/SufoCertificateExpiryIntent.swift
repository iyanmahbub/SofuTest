// SPDX-License-Identifier: GPL-3.0-only
// Adapted from NuzProjects/Quill's CertificateDaysLeftIntent; see SOURCE_AUDIT_TRACKER.md.
import AppIntents
import Foundation

struct SufoCertificateExpiryIntent: AppIntent {
    static let title: LocalizedStringResource = "Days Left on Signing Certificate"
    static let description = IntentDescription("Returns calendar days until the selected signing certificate expires. This does not verify revocation, profile eligibility or installed apps.")
    static let openAppWhenRun = false
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<Int> & ProvidesDialog {
        let expiration: Date?
        switch ODSignPipeline.shared.defaultIdentity {
        case .certificate(let certificate): expiration = certificate?.expiration
        case .appleID: expiration = ODAppleIDManager.shared.certificate?.expiration
        }
        guard let expiration else { throw SufoCertificateExpiryError.unavailable }
        let now = Date()
        let days = SufoCertificateExpiry.calendarDays(until: expiration, now: now)
        if expiration <= now {
            return .result(value: 0, dialog: "The selected signing certificate has expired. This action did not change it.")
        }
        let date = expiration.formatted(date: .abbreviated, time: .shortened)
        if days == 0 {
            return .result(value: 0, dialog: "The selected signing certificate expires today at \(date). Revocation and device eligibility were not checked.")
        }
        return .result(value: days, dialog: "The selected signing certificate has \(days) calendar days left, until \(date). Revocation and device eligibility were not checked.")
    }
}

enum SufoCertificateExpiryError: LocalizedError {
    case unavailable

    var errorDescription: String? {
        "The selected signing identity has no readable certificate expiry. Review the Certificates tab in SufoStore. No certificate was created or renewed."
    }
}

enum SufoCertificateExpiry {
    static func calendarDays(until expiration: Date, now: Date, calendar: Calendar = .current) -> Int {
        guard expiration > now else { return 0 }
        return max(0, calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: expiration)).day ?? 0)
    }
}

struct SufoCertificateShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: CheckUpdatesIntent(), phrases: ["Check updates in \(.applicationName)"], shortTitle: "Check Updates", systemImageName: "arrow.clockwise")
        AppShortcut(intent: InstallPendingUpdatesIntent(), phrases: ["Install pending updates in \(.applicationName)"], shortTitle: "Install Updates", systemImageName: "square.and.arrow.down")
        AppShortcut(
            intent: SufoCertificateExpiryIntent(),
            phrases: ["When does my \(.applicationName) signing certificate expire"],
            shortTitle: "Certificate Expiry",
            systemImageName: "calendar.badge.clock"
        )
    }
}

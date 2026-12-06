// SPDX-License-Identifier: GPL-3.0-or-later
// Non-destructive install diagnostics. Never delete an installed app automatically.
import Foundation

@MainActor
enum InstallFailureDiagnostics {
    static func preflight(_ app: AppInfoPresentable) -> Error? {
        guard let directory = Storage.shared.getAppDirectory(for: app) else { return issue("The app bundle is missing. Reimport the IPA before installing.") }
        let capacity = (try? directory.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]).volumeAvailableCapacityForImportantUsage) ?? 0
        guard capacity > max(128 * 1024 * 1024, FileManager.default.allocatedSize(at: directory) * 2) else { return issue("Not enough storage to package and install this app.") }
        let profileURL = directory.appendingPathComponent("embedded.mobileprovision")
        if let profile = CertificateReader(profileURL).decoded {
            if let identifier = profile.Entitlements?["application-identifier"]?.value as? String,
               let bundleID = app.identifier, let team = profile.ApplicationIdentifierPrefix?.first ?? profile.TeamIdentifier.first,
               !SofuCertificatePairReview.matches(profileIdentifier: identifier, team: team, bundleID: bundleID) {
                return issue("The embedded provisioning profile does not match this app’s bundle identifier. Re-sign it before installing.")
            }
            if profile.ExpirationDate <= Date() {
                return issue("The app’s embedded provisioning profile has expired. Sign the app with a fresh matching profile before installing. The certificate’s days remaining do not extend an expired app profile.")
            }
            // Use only a pairing record, not a manually entered / possibly incorrect UDID.
            if let devices = profile.ProvisionedDevices, !devices.isEmpty,
               let paired = pairingUDID(), !devices.contains(where: { $0.caseInsensitiveCompare(paired) == .orderedSame }) {
                return issue("This provisioning profile does not include the device in your imported pairing record. Verify the pairing record belongs to this iPhone, then sign with a profile that includes it. No app was removed.")
            }
        }
        if let certificate = Storage.shared.getCertificate(from: app),
           certificate.revoked, ODRevocationPolicy.current == .block {
            return issue("The app’s signing certificate is marked revoked and your revocation policy is Block. Re-sign using a valid certificate. A tunnel or DNS profile cannot repair revoked signing material.")
        }
        return nil
    }
    static func report(app: AppInfoPresentable, message: String) -> String {
        var lines = [message, "", "App: \(app.name ?? "App")", "Bundle: \(app.identifier ?? "Unknown")", "Version: \(app.version ?? "Unknown")"]
        let method = UserDefaults.standard.integer(forKey: "Feather.installationMethod")
        lines.append("Method: \(method == 1 ? "Pairing / AFC" : "OTA manifest")")
        if let dir = Storage.shared.getAppDirectory(for: app),
           let profile = CertificateReader(dir.appendingPathComponent("embedded.mobileprovision")).decoded {
            lines.append("App profile expires: \(profile.ExpirationDate.formatted())")
            lines.append("Profile distribution: \(profile.ProvisionsAllDevices == true ? "Enterprise" : "Device-limited / development")")
            if let installed = app.identifier.flatMap(InstalledAppState.current(for:)),
               let team = installed.teamID, !profile.TeamIdentifier.contains(team) {
                lines.append("The installed app appears to use a different signing team. Re-sign with the original team to preserve app data where possible.")
            }
        }
        lines += ["", "Check:",
            "• Review the app profile as well as certificate validity; a remaining-days badge alone does not prove this IPA is installable.",
            method == 1 ? "• Connect a working loopback tunnel and import a pairing record for this device. VPN connection alone does not prove pairing works." : "• Keep SufoStore open and check the installation server / TLS settings. LocalDevVPN is not a universal fix for OTA failures.",
            "• Check device storage and whether the IPA supports this iOS version and device architecture.",
            "• An existing app may have incompatible signing entitlements or a different team. Back up app data before considering removal; deleting it is not the default fix.",
            "• For the exact rejection reason, capture the device installation log. This screen cannot read an installd error from progress percentages alone."]
        return lines.joined(separator: "\n")
    }
    static func withUnderlying(_ error: Error) -> Error {
        let ns = error as NSError
        var text = "\(ns.localizedDescription)\nError: \(ns.domain) (\(ns.code))"
        if let underlying = ns.userInfo[NSUnderlyingErrorKey] as? NSError {
            text += "\nUnderlying: \(underlying.domain) (\(underlying.code)): \(underlying.localizedDescription)"
        }
        return NSError(domain: ns.domain, code: ns.code, userInfo: [NSLocalizedDescriptionKey: text, NSUnderlyingErrorKey: ns])
    }
    private static func pairingUDID() -> String? {
        guard let data = try? Data(contentsOf: URL.documentsDirectory.appendingPathComponent("pairingFile.plist")),
              let record = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else { return nil }
        return (record["UDID"] ?? record["UniqueDeviceID"]) as? String
    }
    private static func issue(_ text: String) -> Error {
        NSError(domain: "SofuTest.InstallPreflight", code: -1, userInfo: [NSLocalizedDescriptionKey: text])
    }
}

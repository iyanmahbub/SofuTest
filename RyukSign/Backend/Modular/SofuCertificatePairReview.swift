// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation
import Security

// Membership evidence only: does not validate the provisioning CMS signature,
// device eligibility, app identifier, key usage or Apple trust chain.
enum SofuCertificatePairReview {
    static func validate(p12: URL, profile: URL, password: String, bundleID: String?) throws {
        let message = membership(p12: p12, profile: profile, password: password)
        guard message.hasPrefix("Key certificate listed") else {
            throw NSError(domain: "SufoStore.Signing", code: 3, userInfo: [NSLocalizedDescriptionKey: message])
        }
        guard let decoded = CertificateReader(profile).decoded, decoded.ExpirationDate > Date() else {
            throw NSError(domain: "SufoStore.Signing", code: 4, userInfo: [NSLocalizedDescriptionKey: "The provisioning profile is expired or unreadable."])
        }
        guard let identifier = decoded.Entitlements?["application-identifier"]?.value as? String,
              let bundleID, !bundleID.isEmpty,
              let team = decoded.ApplicationIdentifierPrefix?.first ?? decoded.TeamIdentifier.first,
              !team.isEmpty,
              matches(profileIdentifier: identifier, team: team, bundleID: bundleID) else {
            throw NSError(domain: "SufoStore.Signing", code: 5, userInfo: [NSLocalizedDescriptionKey: "The provisioning profile is missing or does not match this app’s signing identifiers."])
        }
    }
    static func matches(profileIdentifier: String, team: String, bundleID: String) -> Bool {
        guard !team.isEmpty, !bundleID.isEmpty, !bundleID.contains("*"),
              profileIdentifier.hasPrefix(team + ".") else { return false }
        let expected = team + "." + bundleID
        if profileIdentifier == expected { return true }
        guard profileIdentifier.hasSuffix("*"), profileIdentifier.filter({ $0 == "*" }).count == 1 else { return false }
        return expected.hasPrefix(String(profileIdentifier.dropLast()))
    }
    static func deviceMembership(allDevices: Bool?, provisionedDevices: [String]?, udid: String?) -> Bool? {
        if allDevices == true { return true }
        guard let udid, !udid.isEmpty, let provisionedDevices, !provisionedDevices.isEmpty else { return nil }
        return provisionedDevices.contains { $0.caseInsensitiveCompare(udid) == .orderedSame }
    }

    static func membership(p12: URL, profile: URL, password: String) -> String {
        do {
            for file in [p12, profile] {
                guard (try file.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? Int.max) <= 5 * 1024 * 1024 else { return "Unknown · signing file exceeds review limit" }
            }
            var result: CFArray?
            let status = SecPKCS12Import(try Data(contentsOf: p12) as CFData, [kSecImportExportPassphrase as String: password] as CFDictionary, &result)
            guard status == errSecSuccess, let values = result as? [[String: Any]], let first = values.first,
                  let identity = first[kSecImportItemIdentity as String], CFGetTypeID(identity as CFTypeRef) == SecIdentityGetTypeID() else { return "Unknown · .p12 could not be unlocked" }
            let signingIdentity = identity as! SecIdentity
            var certificate: SecCertificate?
            guard SecIdentityCopyCertificate(signingIdentity, &certificate) == errSecSuccess, let certificate else { return "Unknown · no signing identity" }
            let der = SecCertificateCopyData(certificate) as Data
            guard let decoded = CertificateReader(profile).decoded, let members = decoded.DeveloperCertificates else { return "Unknown · profile metadata unreadable" }
            return members.contains(der) ? "Key certificate listed in profile · metadata only" : "Mismatch · key certificate not listed in profile"
        } catch { return "Unknown · \(error.localizedDescription)" }
    }
}

// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation
import Security

// Membership evidence only: does not validate the provisioning CMS signature,
// device eligibility, app identifier, key usage or Apple trust chain.
enum SofuCertificatePairReview {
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

// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation
import CryptoKit

enum SofuPackageIntegrity {
    static func verify(url: URL, expectedSHA256: String?) throws {
        guard let expectedSHA256 else { return }
        let expected = expectedSHA256.lowercased()
        guard expected.count == 64, expected.allSatisfy({ "0123456789abcdef".contains($0) }) else {
            throw failure("The source supplied an invalid SHA-256 checksum. Nothing was imported.")
        }
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        var digest = SHA256()
        while let chunk = try handle.read(upToCount: 1024 * 1024), !chunk.isEmpty { digest.update(data: chunk) }
        let actual = digest.finalize().map { String(format: "%02x", $0) }.joined()
        guard actual == expected else { throw failure("The IPA does not match the source’s SHA-256 checksum. Nothing was imported.") }
    }
    private static func failure(_ message: String) -> NSError {
        NSError(domain: "SufoStore.Integrity", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}

// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation
import CryptoKit
import ZIPFoundation

enum SofuPackageIntegrity {
    static func validateIPA(at url: URL) throws {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        guard try handle.read(upToCount: 4) == Data([0x50, 0x4b, 0x03, 0x04]) else {
            throw failure("Invalid download URL: server returned a web page instead of an IPA archive, or the file is not a ZIP archive.")
        }
        let archive: Archive
        do { archive = try Archive(url: url, accessMode: .read) }
        catch { throw failure("The IPA archive is incomplete or corrupted. Download it again.") }
        var count = 0
        var expanded: UInt64 = 0
        var names = Set<String>()
        var mainInfo: Entry?
        for entry in archive {
            count += 1
            expanded += UInt64(entry.uncompressedSize)
            let path = entry.path
            guard count <= 100_000, expanded <= 16 * 1024 * 1024 * 1024,
                  !path.hasPrefix("/"), !path.contains("\\"), !path.contains("\0"),
                  !path.split(separator: "/").contains(".."), names.insert(path.lowercased()).inserted,
                  entry.type != .symlink else { throw failure("The IPA contains unsafe paths or exceeds import limits.") }
            let parts = path.split(separator: "/")
            if parts.count == 3, parts[0] == "Payload", parts[1].hasSuffix(".app"), parts[2] == "Info.plist" {
                guard mainInfo == nil, entry.type == .file, entry.uncompressedSize <= 2 * 1024 * 1024 else {
                    throw failure("The IPA must contain one valid Payload app.")
                }
                mainInfo = entry
            }
        }
        guard let info = mainInfo else { throw failure("The IPA is missing Payload/App.app/Info.plist.") }
        var data = Data()
        _ = try archive.extract(info) { data.append($0) }
        guard let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let identifier = plist["CFBundleIdentifier"] as? String, !identifier.isEmpty else {
            throw failure("The IPA app metadata is invalid.")
        }
    }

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

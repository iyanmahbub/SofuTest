import XCTest
@testable import RyukSign

final class InstalledAppRegistryTests: XCTestCase {
    @MainActor
    func testAliasSurvivesRelaunchButRequiresInstalledEvidence() throws {
        let name = "InstalledAppRegistryTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        InstalledAppRegistry(defaults: defaults).remember(source: "source.app", installed: "source.app.TEAM")
        let restored = InstalledAppRegistry(defaults: defaults)
        let state = InstalledAppState(version: "1.2", build: "1", teamID: "TEAM", bundlePath: "/Applications/Test.app")
        let open = restored.status(source: "source.app", version: "1.2") { $0 == "source.app.TEAM" ? state : nil }
        XCTAssertEqual(open?.title, "OPEN")
        XCTAssertEqual(open?.identifier, "source.app.TEAM")
        let update = restored.status(source: "source.app", version: "1.10") { $0 == "source.app.TEAM" ? state : nil }
        XCTAssertEqual(update?.title, "UPDATE")
        XCTAssertNil(restored.status(source: "source.app", version: "1.2", lookup: { _ in nil }))
    }

    @MainActor
    func testExistingSignedLibraryIdentifierIsCheckedWithoutSavedAlias() throws {
        let name = "InstalledLibraryTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let registry = InstalledAppRegistry(defaults: defaults)
        let state = InstalledAppState(version: "3", build: "1", teamID: "TEAM", bundlePath: "/Applications/Test.app")
        let status = registry.status(source: "source", version: "4", localIdentifiers: ["signed.source"]) {
            $0 == "signed.source" ? state : nil
        }
        XCTAssertEqual(status?.identifier, "signed.source")
        XCTAssertEqual(status?.title, "UPDATE")
        XCTAssertNil(registry.status(source: "source", version: "4", localIdentifiers: ["signed.source"]) { _ in nil })
    }

    @MainActor
    func testFailedDownloadCleanupPreservesUnrelatedFilesAndSuccessfulHistory() throws {
        let manager = DownloadManager.shared
        let previous = manager.recent
        defer { manager.recent = previous }
        let root = FileManager.default.downloadStaging
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let failed = root.appendingPathComponent("failed-\(UUID().uuidString).ipa")
        let keep = root.appendingPathComponent("keep-\(UUID().uuidString).ipa")
        try Data([1]).write(to: failed)
        try Data([2]).write(to: keep)
        defer { try? FileManager.default.removeItem(at: failed); try? FileManager.default.removeItem(at: keep) }
        var record = DownloadRecord(id: UUID().uuidString, url: URL(string: "https://example.com/app.ipa")!, fileName: "Failed", appDescription: nil, origin: nil, action: nil, onlyArchiving: false, error: "Offline", expectedSHA256: nil)
        record.stagedFileURL = failed
        let success = DownloadRecord(id: UUID().uuidString, url: keep, fileName: "Success", appDescription: nil, origin: nil, action: nil, onlyArchiving: false, error: nil, expectedSHA256: nil)
        manager.recent = [record, success]
        manager.cleanFailedDownloads()
        XCTAssertFalse(FileManager.default.fileExists(atPath: failed.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: keep.path))
        XCTAssertEqual(manager.recent.map(\.id), [success.id])
    }

    func testVersionComparisonDoesNotOfferEqualOrOlderVersions() {
        XCTAssertTrue(InstalledAppRegistry.isNewer("2.0", than: "1.9"))
        XCTAssertTrue(InstalledAppRegistry.isNewer("1.10", than: "1.2"))
        XCTAssertFalse(InstalledAppRegistry.isNewer("1.0.0", than: "1.0"))
        XCTAssertFalse(InstalledAppRegistry.isNewer("1.0", than: "2.0"))
        XCTAssertFalse(InstalledAppRegistry.isNewer(nil, than: "1.0"))
        XCTAssertFalse(InstalledAppRegistry.isNewer("2.0", than: nil))
    }

    func testPairingCodeRequiresSixASCIIDigits() {
        XCTAssertTrue(PairingPiPController.isValid("012345"))
        for value in ["12345", "1234567", "abcdef", "１２３４５６", "123 56", ""] {
            XCTAssertFalse(PairingPiPController.isValid(value))
        }
    }
}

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

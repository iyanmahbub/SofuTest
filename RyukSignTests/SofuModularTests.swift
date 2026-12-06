// SPDX-License-Identifier: GPL-3.0-or-later
import XCTest
@testable import RyukSign

final class SofuModularTests: XCTestCase {
    @MainActor
    func testTwelveTabsPersistAndSettingsCanBeHidden() throws {
        let suite = "SofuModularTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let manager = TabCustomizationManager(defaults: defaults)
        XCTAssertEqual(manager.order.count, 12)
        XCTAssertEqual(manager.visible, [.home, .store, .library, .certificates])
        manager.setEnabled(.settings, true)
        XCTAssertTrue(manager.visible.contains(.settings))
        manager.setEnabled(.settings, false)
        XCTAssertFalse(manager.visible.contains(.settings))
        manager.move(from: IndexSet(integer: 11), to: 0)
        let restored = TabCustomizationManager(defaults: defaults)
        XCTAssertEqual(restored.order, manager.order)
        XCTAssertEqual(restored.hidden, manager.hidden)
        for tab in SofuEcosystemTab.allCases { restored.setEnabled(tab, false) }
        XCTAssertTrue(restored.visible.isEmpty)
        restored.reset()
        XCTAssertEqual(restored.visible, [.home, .store, .library, .certificates])
    }
    @MainActor
    func testCorruptAndDuplicateTabStorageRecovers() throws {
        let suite = "SofuModularTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(Data(#"{"order":["store","store"],"hidden":[]}"#.utf8), forKey: TabCustomizationManager.storageKey)
        let manager = TabCustomizationManager(defaults: defaults)
        XCTAssertEqual(manager.order.count, 12)
        XCTAssertEqual(Set(manager.order).count, 12)
        XCTAssertEqual(manager.order.first, .store)
        defaults.set(Data("invalid".utf8), forKey: TabCustomizationManager.storageKey)
        XCTAssertEqual(TabCustomizationManager(defaults: defaults).visible, [.home, .store, .library, .certificates])
    }
    func testProvisioningIdentifierMatch() {
        XCTAssertTrue(SofuCertificatePairReview.matches(profileIdentifier: "TEAM.com.example.app", team: "TEAM", bundleID: "com.example.app"))
        XCTAssertTrue(SofuCertificatePairReview.matches(profileIdentifier: "TEAM.com.example.*", team: "TEAM", bundleID: "com.example.app"))
        XCTAssertFalse(SofuCertificatePairReview.matches(profileIdentifier: "OTHER.*", team: "TEAM", bundleID: "com.example.app"))
        XCTAssertFalse(SofuCertificatePairReview.matches(profileIdentifier: "TEAM.com.example.app", team: "TEAM", bundleID: "com.example.app2"))
    }
    func testPublicTelegramValidation() {
        XCTAssertNotNil(SofuPublicTelegramCatalog.channelURL("https://t.me/s/example_channel"))
        for bad in ["http://t.me/s/example", "https://t.me.evil.test/s/example", "https://u:p@t.me/s/example", "https://t.me/c/123/456", "https://t.me/s/example?before=1", "https://t.me/s/../example", "https://t.me:443/s/example"] {
            XCTAssertNil(SofuPublicTelegramCatalog.channelURL(bad), bad)
        }
    }
    func testPublicTelegramLinkDiscoveryIsBoundedAndDeduplicated() throws {
        let html = #"<a href="https://example.test/app.ipa?one=1&amp;two=2">App</a><a href='https://example.test/app.ipa?one=1&amp;two=2'>Duplicate</a><a href="javascript:alert(1)">Bad</a><a href="https://u:p@example.test/private.ipa">Credentials</a><a href="https://example.test/not-an-ipa.html">Other</a>"#
        let links = try SofuPublicTelegramCatalog.links(in: html)
        XCTAssertEqual(links.map(\.absoluteString), ["https://example.test/app.ipa?one=1&two=2"])
        XCTAssertThrowsError(try SofuPublicTelegramCatalog.links(in: String(repeating: "a", count: 2 * 1024 * 1024 + 1)))
    }
}

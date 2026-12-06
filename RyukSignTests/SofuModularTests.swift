// SPDX-License-Identifier: GPL-3.0-or-later
import XCTest
@testable import RyukSign

final class SofuModularTests: XCTestCase {
    @MainActor
    func testTabsPersistAndSettingsCanBeHidden() throws {
        let suite = "SofuModularTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let manager = TabCustomizationManager(defaults: defaults)
        XCTAssertEqual(manager.order.count, SofuEcosystemTab.allCases.count)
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
        XCTAssertEqual(Set(restored.visible), Set(TabCustomizationManager.core))
        restored.reset()
        XCTAssertEqual(restored.visible, [.home, .store, .library, .certificates])
    }
    @MainActor
    func testNewDownloadsTabIsOptInAndPersists() throws {
        let suite = "DownloadsTab.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let oldOrder = SofuEcosystemTab.allCases.filter { $0 != .downloads }.map(\.rawValue)
        defaults.set(try JSONSerialization.data(withJSONObject: ["order": oldOrder, "hidden": []]), forKey: TabCustomizationManager.storageKey)
        let manager = TabCustomizationManager(defaults: defaults)
        XCTAssertTrue(manager.order.contains(.downloads))
        XCTAssertFalse(manager.visible.contains(.downloads))
        manager.setEnabled(.downloads, true)
        XCTAssertTrue(TabCustomizationManager(defaults: defaults).visible.contains(.downloads))
    }

    @MainActor
    func testLocalFileBrowserProtectsManagedDirectories() {
        XCTAssertTrue(SofuLocalFileSafety.isProtected(FileManager.default.signed.appendingPathComponent("example/Info.plist")))
        XCTAssertTrue(SofuLocalFileSafety.isProtected(FileManager.default.certificates))
        XCTAssertTrue(SofuLocalFileSafety.isProtected(URL.documentsDirectory.appendingPathComponent("Store.sqlite-wal")))
        XCTAssertFalse(SofuLocalFileSafety.isProtected(URL.documentsDirectory.appendingPathComponent("UserNotes.txt")))
    }

    @MainActor
    func testDiscoverLayoutKeepsIndependentCustomization() throws {
        let suite = "DiscoverTabs.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let original = TabCustomizationManager(defaults: defaults)
        original.setEnabled(.cloner, true)
        let originalOrder = original.order
        let originalHidden = original.hidden
        let discover = TabCustomizationManager(defaults: defaults, discoverLayout: true)
        XCTAssertEqual(discover.visible, [.store, .sources, .library, .settings])
        discover.setEnabled(.files, true)
        discover.move(from: IndexSet(integer: 0), to: 4)
        for tab in discover.primary { discover.setEnabled(tab, false) }
        let restored = TabCustomizationManager(defaults: defaults, discoverLayout: true)
        XCTAssertEqual(restored.order, discover.order)
        XCTAssertEqual(restored.hidden, discover.hidden)
        let unchanged = TabCustomizationManager(defaults: defaults)
        XCTAssertEqual(unchanged.order, originalOrder)
        XCTAssertEqual(unchanged.hidden, originalHidden)
        restored.reset()
        XCTAssertEqual(restored.visible, [.store, .sources, .library, .settings])
        defaults.set("discover", forKey: "SufoStore.tabs.style")
        XCTAssertEqual(SofuEcosystemTab.launchTab(defaults: defaults), .store)
        defaults.set("sources", forKey: "SofuTest.defaultLaunchTab")
        XCTAssertEqual(SofuEcosystemTab.launchTab(defaults: defaults), .sources)
    }

    @MainActor
    func testCorruptAndDuplicateTabStorageRecovers() throws {
        let suite = "SofuModularTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(Data(#"{"order":["store","store"],"hidden":[]}"#.utf8), forKey: TabCustomizationManager.storageKey)
        let manager = TabCustomizationManager(defaults: defaults)
        XCTAssertEqual(manager.order.count, SofuEcosystemTab.allCases.count)
        XCTAssertEqual(Set(manager.order).count, SofuEcosystemTab.allCases.count)
        XCTAssertEqual(manager.order.first, .store)
        defaults.set(Data("invalid".utf8), forKey: TabCustomizationManager.storageKey)
        XCTAssertEqual(TabCustomizationManager(defaults: defaults).visible, [.home, .store, .library, .certificates])
    }
    @MainActor
    func testNavigationMigrationOverridesLegacyOptOut() throws {
        let suite = "NavigationMigration.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(false, forKey: "SofuTest.modular.primaryRoot.v1")
        let manager = TabCustomizationManager(defaults: defaults)
        XCTAssertTrue(defaults.bool(forKey: "SofuTest.modular.primaryRoot.v1"))
        XCTAssertEqual(defaults.integer(forKey: TabCustomizationManager.migrationKey), 2)
        for tab in TabCustomizationManager.core { manager.setEnabled(tab, false) }
        XCTAssertEqual(Set(manager.visible), Set(TabCustomizationManager.core))
    }

    @MainActor
    func testGuestMetadataRejectsSigningStateAndRestoresOriginalIdentifier() throws {
        let folder = URL(fileURLWithPath: "/Applications/Example.app")
        let info: [String: Any] = ["CFBundleIdentifier": "temporary.id", "CFBundleVersion": "42"]
        let app = try XCTUnwrap(LiveContainerManager.parseGuest(folder: folder, info: info,
            supplemental: ["doUseLCBundleId": true, "LCOrignalBundleIdentifier": "com.example.original"]))
        XCTAssertEqual(app.bundleID, "com.example.original")
        XCTAssertEqual(app.version, "42")
        XCTAssertEqual(app.build, "42")
        XCTAssertNil(LiveContainerManager.parseGuest(folder: folder, info: info, supplemental: ["doUseLCBundleId": true]))
        var signing = info
        signing["LCBundleIdentifier"] = "com.example.original"
        XCTAssertNil(LiveContainerManager.parseGuest(folder: folder, info: signing, supplemental: [:]))
    }

    @MainActor
    func testContainerLaunchUsesFolderParameter() throws {
        let url = try XCTUnwrap(LiveContainerManager.launchURL(folder: "Guest & Test.app"))
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        XCTAssertEqual(components.host, "livecontainer-launch")
        XCTAssertEqual(components.queryItems, [URLQueryItem(name: "bundle-name", value: "Guest & Test.app")])
        XCTAssertNil(LiveContainerManager.launchURL(folder: "../Guest.app"))
        XCTAssertNil(LiveContainerManager.launchURL(folder: ".app"))
    }
    @MainActor
    func testUnrelatedImportsAreNotClaimedByGet() {
        let pipeline = ODSignPipeline.shared
        XCTAssertFalse(pipeline.acceptImported(uuid: UUID().uuidString, downloadID: UUID().uuidString))
        let count = InstallQueue.shared.apps.count
        pipeline.install(signedUUID: UUID().uuidString)
        XCTAssertEqual(InstallQueue.shared.apps.count, count)
    }
    func testInstallerRetriesOnlyTransientTransportErrors() {
        XCTAssertTrue(ServerInstaller.isTransient(URLError(.timedOut)))
        XCTAssertTrue(ServerInstaller.isTransient(URLError(.networkConnectionLost)))
        XCTAssertFalse(ServerInstaller.isTransient(URLError(.serverCertificateUntrusted)))
        XCTAssertFalse(ServerInstaller.isTransient(URLError(.cancelled)))
        XCTAssertFalse(ServerInstaller.isTransient(NSError(domain: "Other", code: 1)))
    }
    func testPackageChecksumFailsBeforeImport() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: url) }
        try Data("abc".utf8).write(to: url)
        XCTAssertNoThrow(try SofuPackageIntegrity.verify(url: url, expectedSHA256: "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"))
        XCTAssertThrowsError(try SofuPackageIntegrity.verify(url: url, expectedSHA256: String(repeating: "0", count: 64)))
        XCTAssertThrowsError(try SofuPackageIntegrity.verify(url: url, expectedSHA256: "invalid"))
        XCTAssertNoThrow(try SofuPackageIntegrity.verify(url: url, expectedSHA256: nil))
    }
    func testProvisioningIdentifierMatch() {
        XCTAssertTrue(SofuCertificatePairReview.matches(profileIdentifier: "TEAM.com.example.app", team: "TEAM", bundleID: "com.example.app"))
        XCTAssertTrue(SofuCertificatePairReview.matches(profileIdentifier: "TEAM.com.example.*", team: "TEAM", bundleID: "com.example.app"))
        XCTAssertFalse(SofuCertificatePairReview.matches(profileIdentifier: "OTHER.*", team: "TEAM", bundleID: "com.example.app"))
        XCTAssertFalse(SofuCertificatePairReview.matches(profileIdentifier: "TEAM.com.example.app", team: "TEAM", bundleID: "com.example.app2"))
    }
    func testLegacySigningRecordHasNoInferredOwner() throws {
        let data = Data(#"{"name":"Legacy","bundleIdentifier":"com.example.legacy","expiration":0,"teamID":"TEAM"}"#.utf8)
        let info = try JSONDecoder().decode(ODAppleIDSignedApps.Info.self, from: data)
        XCTAssertNil(info.accountID)
        XCTAssertEqual(ODAppleIDSignedApps.accountGroups(["legacy": info]).map(\.id), ["unassigned"])
    }
    func testSigningRecordsGroupByAccountNotSharedTeam() {
        let expiry = Date()
        let first = ODAppleIDSignedApps.Info(name: "A", bundleIdentifier: "com.example.a", expiration: expiry, teamID: "TEAM", accountID: "A@example.test")
        let second = ODAppleIDSignedApps.Info(name: "B", bundleIdentifier: "com.example.b", expiration: expiry, teamID: "TEAM", accountID: "b@example.test")
        let groups = ODAppleIDSignedApps.accountGroups(["first": first, "second": second])
        XCTAssertEqual(groups.map(\.id), ["a@example.test", "b@example.test"])
        XCTAssertEqual(Set(groups[0].apps.keys), ["first"])
        XCTAssertEqual(Set(groups[1].apps.keys), ["second"])
    }
    func testMalformedProfileIdentifiersFailClosed() {
        XCTAssertFalse(SofuCertificatePairReview.matches(profileIdentifier: "TEAM.*.*", team: "TEAM", bundleID: "com.example.app"))
        XCTAssertFalse(SofuCertificatePairReview.matches(profileIdentifier: "TEAM.*", team: "TEAM", bundleID: ""))
        XCTAssertFalse(SofuCertificatePairReview.matches(profileIdentifier: "TEAM.*", team: "TEAM", bundleID: "com.example.*"))
        XCTAssertFalse(SofuCertificatePairReview.matches(profileIdentifier: ".*", team: "", bundleID: "com.example.app"))
    }
    func testEntitlementDiffIsStableAndIncludesRemovedKeys() {
        let changes = SofuEntitlementChange.compare(
            original: ["removed": true, "same": ["a": 1, "b": 2]],
            proposed: ["added": "value", "same": ["b": 2, "a": 1]]
        )
        XCTAssertEqual(changes.map(\.key), ["added", "removed", "same"])
        XCTAssertNil(changes[0].before)
        XCTAssertNil(changes[1].after)
        XCTAssertFalse(changes[2].changed)
    }
    func testNetworkPermissionIsRecognized() {
        let items = AppPermissionItem.parse(from: ["NSLocalNetworkUsageDescription": "Find nearby devices"])
        XCTAssertEqual(items.map(\.title), ["Local Network"])
    }
    func testLaunchTabMigratesLegacyDestinations() throws {
        let suite = "LaunchTabTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertEqual(SofuEcosystemTab.launchTab(defaults: defaults), .home)
        defaults.set("sources", forKey: "SofuTest.defaultLaunchTab")
        XCTAssertEqual(SofuEcosystemTab.launchTab(defaults: defaults), .store)
        defaults.set("certificates", forKey: "SofuTest.defaultLaunchTab")
        XCTAssertEqual(SofuEcosystemTab.launchTab(defaults: defaults), .certificates)
        defaults.set("unknown", forKey: "SofuTest.defaultLaunchTab")
        XCTAssertEqual(SofuEcosystemTab.launchTab(defaults: defaults), .home)
    }
    func testRenewalIgnoresSupersededProfileRecords() {
        let old = ODAppleIDSignedApps.Info(name: "Old", bundleIdentifier: "com.example.app", expiration: Date(timeIntervalSince1970: 10), teamID: "TEAM", accountID: "a@example.test")
        let fresh = ODAppleIDSignedApps.Info(name: "Fresh", bundleIdentifier: "com.example.app", expiration: Date(timeIntervalSince1970: 20), teamID: "TEAM", accountID: "a@example.test")
        let records = ["old": old, "fresh": fresh]
        XCTAssertEqual(Set(ODAppleIDSignedApps.latestRecords(records, accountID: "A@example.test", teamID: "TEAM").keys), ["fresh"])
        XCTAssertTrue(ODAppleIDSignedApps.latestRecords(records, accountID: "b@example.test", teamID: "TEAM").isEmpty)
        XCTAssertTrue(ODAppleIDSignedApps.latestRecords(records, accountID: "a@example.test", teamID: "OTHER").isEmpty)
    }
    func testDeviceMembershipNeverInfersUnknownEligibility() {
        XCTAssertNil(SofuCertificatePairReview.deviceMembership(allDevices: false, provisionedDevices: nil, udid: "DEVICE"))
        XCTAssertNil(SofuCertificatePairReview.deviceMembership(allDevices: false, provisionedDevices: ["DEVICE"], udid: nil))
        XCTAssertEqual(SofuCertificatePairReview.deviceMembership(allDevices: true, provisionedDevices: nil, udid: nil), true)
        XCTAssertEqual(SofuCertificatePairReview.deviceMembership(allDevices: false, provisionedDevices: ["device"], udid: "DEVICE"), true)
        XCTAssertEqual(SofuCertificatePairReview.deviceMembership(allDevices: false, provisionedDevices: ["OTHER"], udid: "DEVICE"), false)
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

import XCTest
import AltSourceKit
import Security
import ZIPFoundation
import SwiftUI
import UIKit
import SideSign
import NimbleExtensions
@testable import RyukSign

final class NativeRuntimeTests: XCTestCase {
    private let frame = Data([0x28, 0xb5, 0x2f, 0xfd, 0x20, 5, 0x29, 0, 0] + Array("hello".utf8))

    func testAnisetteFailoverUsesNextServerOnlyForEndpointFailures() async throws {
        let first = URL(string: "https://first.example")!
        let second = URL(string: "https://second.example")!
        var attempted: [URL] = []
        let result = try await ODAnisetteServers.firstAvailable(servers: [first, second]) { server in
            attempted.append(server)
            if server == first { throw URLError(.timedOut) }
            return "fresh headers"
        }
        XCTAssertEqual(result, "fresh headers")
        XCTAssertEqual(attempted, [first, second])
        attempted = []
        do {
            let _: String = try await ODAnisetteServers.firstAvailable(servers: [first, second]) { server in
                attempted.append(server)
                throw URLError(.userAuthenticationRequired)
            }
            XCTFail("Authentication error ignored")
        } catch { XCTAssertEqual((error as? URLError)?.code, .userAuthenticationRequired) }
        XCTAssertEqual(attempted, [first])
    }

    @MainActor
    func testPortalCountsDeduplicateActiveIDsWithoutInferringInstalledSlots() {
        let now = Date(timeIntervalSince1970: 1000)
        let records = [
            AppID(identifier: "one", name: "One", bundleIdentifier: "app.one", expirationDate: now.addingTimeInterval(60)),
            AppID(identifier: "duplicate", name: "One", bundleIdentifier: "app.one"),
            AppID(identifier: "expired", name: "Expired", bundleIdentifier: "app.expired", expirationDate: now),
            AppID(identifier: "extension", name: "Extension", bundleIdentifier: "app.one.extension"),
            AppID(identifier: "empty", name: "Empty", bundleIdentifier: "")
        ]
        XCTAssertEqual(ODAppleIDManager.PortalInventory.activeIdentifiers(records, now: now), ["app.one", "app.one.extension"])
        XCTAssertEqual(ODAppleIDManager.PortalInventory.activeIdentifiers([], now: now), [])
    }

    func testIPAValidationRejectsHTMLAndTruncatedDownloads() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".ipa")
        defer { try? FileManager.default.removeItem(at: url) }
        for invalid in [Data("<!doctype html><html>Not Found</html>".utf8), Data([0x50, 0x4b, 0x03, 0x04]), Data()] {
            try invalid.write(to: url)
            XCTAssertThrowsError(try SofuPackageIntegrity.validateIPA(at: url))
        }
        try XCTUnwrap(Data(base64Encoded: "UEsDBBQAAAAIACVThl38CSP5wwAAAPoAAAAeAAAAUGF5bG9hZC9GaXh0dXJlLmFwcC9JbmZvLnBsaXN0VY7BbsIwEETP5CuM7/HCrULGiCQgRYpopIYDRxQvrUXiWPbSwN/XKVy4vp19M3Jz7zv2iz6Ywa75Uiw4Q9sO2tjvNT82+/SDb1Qi58Vn3pzqHXOdCcTqY1aVOeMpwNa5DgGKpmB1VX41LDoAdgfO+A+RWwGM4yjOU0q0Qz8FA9R+cOjpUUVZGh+EJs1jzdP+NidSbVpSyUxe8aHyfXazusNSoyVzMeglTDyeA/m4WhEGEhdzp5tHCS+YSHhaJPx3qOQPUEsBAhQDFAAAAAgAJVOGXfwJI/nDAAAA+gAAAB4AAAAAAAAAAAAAAIABAAAAAFBheWxvYWQvRml4dHVyZS5hcHAvSW5mby5wbGlzdFBLBQYAAAAAAQABAEwAAAD/AAAAAAA=" )).write(to: url)
        XCTAssertNoThrow(try SofuPackageIntegrity.validateIPA(at: url))
    }

    @MainActor
    func testSettingsBackupIncludesPortablePreferencesNotPrivateState() {
        for key in ["SofuTest.originalIPAs.megabytes", "SofuTest.updates.wifiOnly", "KorSign.haptics.actions", "Odysseus.ocsp.frequencyHours"] {
            XCTAssertTrue(BackupManager.isBackupableSettingKey(key), key)
        }
        for key in ["SofuTest.appLockEnabled", "SofuTest.updates.deferredInstalls", "SofuTest.modular.tabs.v1", "SofuTest.github.tokens", Storage.selectedCertificateKey] {
            XCTAssertFalse(BackupManager.isBackupableSettingKey(key), key)
        }
    }

    func testDiagnosticRedactsBearerQuotedSecretsAndSignedURLs() {
        let report = DiagnosticLogManager.redact(#"Authorization: Bearer privateBearer; {"token": "private token with spaces"} https://user:pass@host.example/app?signature=privateQuery"#)
        for secret in ["privateBearer", "private token", "privateQuery", "user:pass"] {
            XCTAssertFalse(report.contains(secret), secret)
        }
    }

    func testDiagnosticRedactsCredentials() {
        let report = DiagnosticLogManager.redact("token=abc password:secret authorization Bearer")
        XCTAssertFalse(report.contains("abc"))
        XCTAssertFalse(report.contains("secret"))
        XCTAssertFalse(report.contains("Bearer"))
    }

    func testZstandardRawFrameAndConcatenatedFrames() throws {
        XCTAssertEqual(try Zstandard.decompress(frame), Data("hello".utf8))
        XCTAssertEqual(try Zstandard.decompress(frame + frame), Data("hellohello".utf8))
    }

    func testZstandardCompressedBlock() throws {
        let compressed = try XCTUnwrap(Data(base64Encoded: "KLUv/WCwNbUAAHB0d2Vhay1saWJyYXJ5LwEAnzb4qQQ="))
        XCTAssertEqual(try Zstandard.decompress(compressed), Data(String(repeating: "tweak-library/", count: 1000).utf8))
    }

    func testZstandardRejectsTruncationAndOversizedOutput() {
        XCTAssertThrowsError(try Zstandard.decompress(frame, limit: 4))
        XCTAssertThrowsError(try Zstandard.decompress(Data(frame.dropLast())))
        XCTAssertThrowsError(try Zstandard.decompress(Data()))
        XCTAssertThrowsError(try Zstandard.decompress(Data("not zstd".utf8)))
    }

    func testTweakExtractionDetectsZstandardByMagic() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        var file = directory.appendingPathComponent("data.tar.gz")
        try frame.write(to: file)
        try extractFile(at: &file)
        XCTAssertEqual(try Data(contentsOf: file), Data("hello".utf8))
    }

    func testGzipAndXZPayloadsExtractBeforeInjection() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let fixtures: [(String, String)] = [
            ("gz", "H4sIAAAAAAACA+3NwQnCQBQE0C3FCnSDiVXYRIIBAwvCZj2kez+exLMI4nuXGeYy52WqY90ObV7b/rKVZUofl8Op758Z3jMMLz32rjsOOe1y+oL72sYa9+k/XedSbgkAAAAAAAAAAIBf8wALrECmACgAAA=="),
            ("xz", "/Td6WFoAAATm1rRGAgAhARYAAAB0L+Wj4Cf/AGtdACYaSEdVZdfkQEpptwqpkOZP6jClmpSOHGutj/IkeE0IigOcuRbNY+eOlguKwBVlMR8PL3psSi0zVFqgmiveng5gRFSigXMr/Z/lYOHr8DT4G8Z4Hp/4VERo342a535kYb/NqbRrLZHOMGAAAADHGU0NYUoh+AABhwGAUAAAhkFlfLHEZ/sCAAAAAARZWg==")
        ]
        for (ext, encoded) in fixtures {
            var file = directory.appendingPathComponent("data.tar." + ext)
            try XCTUnwrap(Data(base64Encoded: encoded)).write(to: file)
            try extractFile(at: &file)
            let plainTar = file
            try extractFile(at: &file)
            XCTAssertTrue(file.hasDirectoryPath)
            XCTAssertEqual(try Data(contentsOf: file.appendingPathComponent("Library/test.dylib")), Data("hello".utf8))
            var uncompressed = plainTar
            try extractFile(at: &uncompressed)
            XCTAssertTrue(uncompressed.hasDirectoryPath)
        }
    }

    func testArchivePathsCannotEscapeDestination() throws {
        let root = URL(fileURLWithPath: "/tmp/package", isDirectory: true)
        XCTAssertEqual(try DebArchiveSafety.destination(for: "./Library/test.dylib", in: root).path, root.resolvingSymlinksInPath().appendingPathComponent("Library/test.dylib").path)
        for name in ["../outside", "/absolute", "a/../../outside", "", "a\0b"] {
            XCTAssertThrowsError(try DebArchiveSafety.destination(for: name, in: root), name)
        }
    }

    func testKeychainUpdateNeverDeletesExistingSessionOnFailure() {
        var additions = 0
        let failure = ODKeychain.upsert(update: { errSecInteractionNotAllowed }, add: { additions += 1; return errSecSuccess })
        XCTAssertEqual(failure, errSecInteractionNotAllowed)
        XCTAssertEqual(additions, 0)
        XCTAssertEqual(ODKeychain.upsert(update: { errSecSuccess }, add: { XCTFail("Existing session must be updated"); return errSecDuplicateItem }), errSecSuccess)
        XCTAssertEqual(ODKeychain.upsert(update: { errSecItemNotFound }, add: { additions += 1; return errSecSuccess }), errSecSuccess)
        XCTAssertEqual(additions, 1)
    }

    func testAnisetteEndpointIsolationPreservesLegacyRootIdentity() throws {
        let root = try XCTUnwrap(URL(string: "https://example.com"))
        let path = try XCTUnwrap(URL(string: "https://example.com/custom"))
        let port = try XCTUnwrap(URL(string: "https://example.com:8443"))
        XCTAssertEqual(ODAnisetteServers.identityScope(for: root), "example.com")
        XCTAssertNotEqual(ODAnisetteServers.identityScope(for: root), ODAnisetteServers.identityScope(for: path))
        XCTAssertNotEqual(ODAnisetteServers.identityScope(for: path), ODAnisetteServers.identityScope(for: port))
        XCTAssertEqual(ODAnisetteServers.blobKey(for: root), "appleid.anisetteBlob.example.com")
        for address in ["http://example.com", "https://user:pass@example.com", "https://example.com?secret=x", "https://example.com#fragment"] {
            XCTAssertFalse(ODAnisetteServers.isValidEndpoint(address))
        }
        XCTAssertTrue(ODAnisetteServers.isValidEndpoint(path.absoluteString))
    }

    func testHybridPolicyAndReadinessFailClosed() {
        XCTAssertTrue(HybridTunnelPolicy.requiresTunnel(freeAccount: true, hasImportedCertificate: true))
        XCTAssertFalse(HybridTunnelPolicy.requiresTunnel(freeAccount: false, hasImportedCertificate: false))
        XCTAssertFalse(HybridTunnelPolicy.requiresTunnel(freeAccount: nil, hasImportedCertificate: true))
        XCTAssertTrue(HybridTunnelPolicy.requiresTunnel(freeAccount: nil, hasImportedCertificate: false))
        for flags in 0..<15 {
            XCTAssertFalse(HybridTunnelPolicy.canUseBuiltIn(profileGrant: flags & 1 != 0, embeddedProvider: flags & 2 != 0, providerGrant: flags & 4 != 0, integrated: flags & 8 != 0))
        }
        XCTAssertTrue(HybridTunnelPolicy.canUseBuiltIn(profileGrant: true, embeddedProvider: true, providerGrant: true, integrated: true))
        XCTAssertEqual(HybridTunnelReadiness.evaluate(routeReachable: false, pairingPresent: true), .routeUnavailable)
        XCTAssertEqual(HybridTunnelReadiness.evaluate(routeReachable: true, pairingPresent: false), .pairingMissing)
        XCTAssertEqual(HybridTunnelReadiness.evaluate(routeReachable: true, pairingPresent: true), .readyForHandshake)
    }
    func testZstandardDebPayloadExtraction() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let payload = try XCTUnwrap(Data(base64Encoded: "KLUv/WAAJ60CAKQDTGlicmFyeS90ZXN0LmR5bGliADAwMDA2NDQwMDAwMDA1AAAwMTEzNTAAIDAAdXN0YXIAMGhlbGxvAAkA9wXwBQEKiDekBoDkQAQwaIBj5TIdBWE="))
        func field(_ value: String, _ count: Int) -> String { value.padding(toLength: count, withPad: " ", startingAt: 0) }
        let header = field("data.tar.zst/", 16) + field("0", 12) + field("0", 6) + field("0", 6) + field("100644", 8) + field(String(payload.count), 10) + "`\n"
        var archive = Data("!<arch>\n".utf8) + Data(header.utf8) + payload
        if payload.count % 2 != 0 { archive.append(10) }
        let file = directory.appendingPathComponent("tweak.deb")
        try archive.write(to: file)
        let result = try await TweakManager.extractDeb(at: file, to: directory)
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(try Data(contentsOf: XCTUnwrap(result.first).appendingPathComponent("Library/test.dylib")), Data("hello".utf8))
        try Data([1, 2, 3]).write(to: file)
        do { _ = try await AR(with: file).extract(); XCTFail("Malformed archive accepted") } catch {}
    }

    func testOfflineProfileCacheIsBoundToIdentityAndExpiry() {
        let now = Date(timeIntervalSince1970: 1000)
        let scope = AppleIDProfileCache.Scope(account: "one@example.com", team: "TEAM", bundle: "app.example", udid: "device", p12: Data([1]))
        var storage: [String: Data] = [:]
        AppleIDProfileCache.save(.init(profile: Data([9]), expiration: now.addingTimeInterval(60)), scope: scope) { storage[$0] = $1 }
        XCTAssertEqual(AppleIDProfileCache.load(scope: scope, now: now, read: { storage[$0] })?.profile, Data([9]))
        XCTAssertNil(AppleIDProfileCache.load(scope: scope, now: now.addingTimeInterval(61), read: { storage[$0] }))
        let alternatives = [
            AppleIDProfileCache.Scope(account: "two@example.com", team: "TEAM", bundle: "app.example", udid: "device", p12: Data([1])),
            AppleIDProfileCache.Scope(account: "one@example.com", team: "OTHER", bundle: "app.example", udid: "device", p12: Data([1])),
            AppleIDProfileCache.Scope(account: "one@example.com", team: "TEAM", bundle: "app.other", udid: "device", p12: Data([1])),
            AppleIDProfileCache.Scope(account: "one@example.com", team: "TEAM", bundle: "app.example", udid: "other", p12: Data([1])),
            AppleIDProfileCache.Scope(account: "one@example.com", team: "TEAM", bundle: "app.example", udid: "device", p12: Data([2]))
        ]
        for alternative in alternatives { XCTAssertNil(AppleIDProfileCache.load(scope: alternative, now: now, read: { storage[$0] })) }
        XCTAssertTrue(AppleIDProfileCache.isOffline(URLError(.notConnectedToInternet)))
        XCTAssertFalse(AppleIDProfileCache.isOffline(URLError(.userAuthenticationRequired)))
        XCTAssertFalse(AppleIDProfileCache.isOffline(SigningFileHandlerError.signFailed))
    }

    func testExportNamesAreBoundedAndCannotEscapeArchiveDirectory() {
        XCTAssertEqual(ArchiveHandler.exportStem(name: nil, version: nil), "App")
        XCTAssertEqual(ArchiveHandler.exportStem(name: " App/Name ", version: " 2.0 "), "App_Name 2.0")
        let name = ArchiveHandler.exportStem(name: String(repeating: "é", count: 300), version: "1")
        XCTAssertLessThanOrEqual(name.decomposedStringWithCanonicalMapping.utf8.count, 180)
        XCTAssertFalse(ArchiveHandler.exportStem(name: "../a\\b:*?", version: nil).contains("/"))
    }

    func testExportsKeepExistingFilesAndPropagateFailure() throws {
        let manager = FileManager.default
        let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? manager.removeItem(at: root) }
        try manager.createDirectory(at: root, withIntermediateDirectories: true)
        let directory = root.appendingPathComponent("Exports")
        var saved: [URL] = []
        for byte in [UInt8(1), 2] {
            let package = root.appendingPathComponent(UUID().uuidString + ".ipa")
            try Data([byte]).write(to: package)
            saved.append(try ArchiveHandler.storeExport(package, in: directory, name: "App", version: "1"))
        }
        XCTAssertEqual(saved.map(\.lastPathComponent), ["App 1.ipa", "App 1 (2).ipa"])
        XCTAssertEqual(try Data(contentsOf: saved[0]), Data([1]))
        XCTAssertEqual(try Data(contentsOf: saved[1]), Data([2]))
        XCTAssertThrowsError(try ArchiveHandler.storeExport(root.appendingPathComponent("missing"), in: directory, name: "App", version: "1"))
    }

    func testImportProgressCoalescesTinyUpdatesAndIncludesCompletion() {
        let gate = ProgressGate()
        var accepted = 0
        for value in 0...10000 where gate.admit(Double(value) / 10000) { accepted += 1 }
        XCTAssertLessThanOrEqual(accepted, 102)
        XCTAssertGreaterThan(accepted, 90)
        XCTAssertTrue(gate.admit(1))
    }

    func testCatalogLayoutRejectsDuplicateAndUnknownSections() {
        let defaults = ODPrefs.DiscoverRow.defaultOrder
        let first = defaults[0].rawValue
        let restored = ODPrefs.resolvedDiscoverOrder("invalid,\(first),\(first)")
        XCTAssertEqual(restored, defaults)
        XCTAssertEqual(Set(restored).count, defaults.count)
        XCTAssertEqual(ODPrefs.resolvedDiscoverOrder(""), defaults)
    }

    func testCatalogRefreshHandlesDisabledIntervalsAndClockChanges() {
        XCTAssertFalse(ODPrefs.sourceRefreshDue(hours: 0, last: 0, now: 100))
        XCTAssertFalse(ODPrefs.sourceRefreshDue(hours: 1, last: 100, now: 3699))
        XCTAssertTrue(ODPrefs.sourceRefreshDue(hours: 1, last: 100, now: 3700))
        XCTAssertTrue(ODPrefs.sourceRefreshDue(hours: 6, last: 0, now: 100))
        XCTAssertTrue(ODPrefs.sourceRefreshDue(hours: 6, last: 200, now: 100))
    }

}


final class OdysseusPolicyWiringTests: XCTestCase {
    func testPolicyPreservesLegacyChoiceUntilSettingsOverridesIt() {
        let defaults = UserDefaults.standard
        let key = "SofuTest.ocspRevocationPolicy"
        let legacyKey = ODPrefs.ocspActionOnRevoked
        let saved = defaults.object(forKey: key)
        let legacy = defaults.object(forKey: legacyKey)
        defer {
            if let saved { defaults.set(saved, forKey: key) } else { defaults.removeObject(forKey: key) }
            if let legacy { defaults.set(legacy, forKey: legacyKey) } else { defaults.removeObject(forKey: legacyKey) }
        }
        defaults.removeObject(forKey: key)
        defaults.set(ODPrefs.RevokedAction.block.rawValue, forKey: legacyKey)
        XCTAssertEqual(ODRevocationPolicy.current, .block)
        ODRevocationPolicy.current = .allow
        XCTAssertEqual(ODRevocationPolicy.current, .allow)
        ODRevocationPolicy.current = .warn
        XCTAssertEqual(ODRevocationPolicy.current, .warn)
        ODRevocationPolicy.current = .block
        XCTAssertEqual(ODRevocationPolicy.current, .block)
    }
}


final class KorSignImportAndCleanupTests: XCTestCase {
    func testPausedImportResumesAndCancellationWakesWorker() throws {
        let control = ImportControl()
        XCTAssertTrue(control.setPaused(true))
        let entered = DispatchSemaphore(value: 0)
        let finished = DispatchSemaphore(value: 0)
        DispatchQueue.global(qos: .utility).async {
            entered.signal()
            do { try control.checkpoint() }
            catch { XCTFail("Resumed import unexpectedly failed: \(error)") }
            finished.signal()
        }
        XCTAssertEqual(entered.wait(timeout: .now() + 2), .success)
        XCTAssertEqual(finished.wait(timeout: .now() + 0.05), .timedOut)
        XCTAssertTrue(control.setPaused(false))
        XCTAssertEqual(finished.wait(timeout: .now() + 2), .success)
        XCTAssertTrue(control.setPaused(true))
        let cancelled = DispatchSemaphore(value: 0)
        DispatchQueue.global(qos: .utility).async {
            do {
                try control.checkpoint()
                XCTFail("Cancelled import did not throw")
            } catch { XCTAssertTrue(error is CancellationError) }
            cancelled.signal()
        }
        control.cancel()
        XCTAssertEqual(cancelled.wait(timeout: .now() + 2), .success)
        XCTAssertFalse(control.canControl)
    }

    func testCommitCannotBeCancelledHalfwayThroughDatabaseUpdate() throws {
        let control = ImportControl()
        try control.checkpoint(commit: true)
        control.cancel()
        XCTAssertFalse(control.isCancelled)
        XCTAssertFalse(control.setPaused(true))
        XCTAssertNoThrow(try control.checkpoint())
    }

    func testCleanupCannotRunWhileAWorkLeaseExists() throws {
        guard !StorageWorkLease.isBusy else { throw XCTSkip("App already has active work") }
        var lease: StorageWorkLease? = StorageWorkLease()
        XCTAssertNotNil(lease)
        var ran = false
        XCTAssertFalse(StorageWorkLease.withCleanup { ran = true })
        XCTAssertFalse(ran)
        lease = nil
        XCTAssertTrue(StorageWorkLease.withCleanup { ran = true })
        XCTAssertTrue(ran)
        XCTAssertEqual(StorageCategory.safeToClear, [.caches, .logs])
    }

    func testHapticCategoriesAndLegacyPreferences() throws {
        let suite = "KorSignHaptics.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(false, forKey: "KorSign.tabBarHaptics")
        AppHaptics.migratePreferences(defaults)
        XCTAssertFalse(AppHaptics.isEnabled(.navigation, defaults: defaults))
        XCTAssertTrue(AppHaptics.isEnabled(.actions, defaults: defaults))
        defaults.set(false, forKey: AppHaptics.enabledKey)
        XCTAssertFalse(AppHaptics.isEnabled(.actions, defaults: defaults))
        XCTAssertFalse(AppHaptics.isEnabled(.results, defaults: defaults))
    }

    func testRevisionComparisonAndIgnoreIdentity() {
        XCTAssertTrue(SelfUpdateManager.isSemver("4.3.2-r12"))
        XCTAssertFalse(SelfUpdateManager.isSemver("4.3.2-r0"))
        XCTAssertEqual(SelfUpdateManager.compare("4.3.2-r12", "4.3.2-r2"), .orderedDescending)
        XCTAssertEqual(SelfUpdateManager.compare("4.3.2-r1", "4.3.2"), .orderedDescending)
        XCTAssertEqual(SelfUpdateManager.compare("4.3.3", "4.3.2-r999"), .orderedDescending)
        XCTAssertFalse(Set(["4.3.2-r2"]).contains("4.3.2-r12"))
    }

    @MainActor
    func testWideGamutThemeConvertsToBoundedSRGBHex() {
        let hex = Color(uiColor: UIColor(displayP3Red: 1, green: 0.2, blue: 0, alpha: 1)).userTintHex()
        XCTAssertNotNil(hex.range(of: "^#[0-9A-F]{6}$", options: .regularExpression))
        // Semantic system red changes by OS/appearance; explicit sRGB red does not.
        XCTAssertEqual(Color(.sRGB, red: 1, green: 0, blue: 0, opacity: 1).userTintHex(), "#FF0000")
        XCTAssertNotNil(Color.red.userTintHex().range(of: "^#[0-9A-F]{6}$", options: .regularExpression))
    }

    func testControlledExtractionPreservesPayloadAndExecutablePermissions() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let source = root.appendingPathComponent("source")
        let app = source.appendingPathComponent("Payload/Fixture.app")
        try FileManager.default.createDirectory(at: app, withIntermediateDirectories: true)
        let info = try PropertyListSerialization.data(fromPropertyList: ["CFBundleIdentifier": "test.fixture", "CFBundleExecutable": "Fixture"], format: .binary, options: 0)
        try info.write(to: app.appendingPathComponent("Info.plist"))
        try Data(repeating: 0x41, count: 600_000).write(to: app.appendingPathComponent("Fixture"))
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: app.appendingPathComponent("Fixture").path)
        let ipa = root.appendingPathComponent("fixture.ipa")
        try FileManager.default.zipItem(at: source, to: ipa, shouldKeepParent: false)
        let download = Download(id: UUID().uuidString, url: ipa, onlyArchiving: true)
        let handler = AppFileHandler(file: ipa, download: download)
        do {
            try await handler.copy()
            try await handler.extract()
            let payload = try XCTUnwrap(handler.uniqueWorkDirPayload)
            let executable = payload.appendingPathComponent("Fixture.app/Fixture")
            XCTAssertEqual(try Data(contentsOf: executable).count, 600_000)
            let attrs = try FileManager.default.attributesOfItem(atPath: executable.path)
            XCTAssertEqual((attrs[.posixPermissions] as? NSNumber)?.intValue, 0o755)
            try await handler.clean()
        } catch {
            try? await handler.clean()
            throw error
        }
    }
}


final class NexStoreNativeIntegrationTests: XCTestCase {
    func testDNSProfileIsAValidRemovableHTTPSConfiguration() throws {
        let data = try NovaDNSDynamic.profileData(endpointID: " test-ID_42 ")
        let root = try XCTUnwrap(PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
        XCTAssertEqual(root["PayloadType"] as? String, "Configuration")
        XCTAssertEqual(root["PayloadRemovalDisallowed"] as? Bool, false)
        let content = try XCTUnwrap(root["PayloadContent"] as? [[String: Any]])
        XCTAssertEqual(content.count, 1)
        XCTAssertEqual(content[0]["PayloadType"] as? String, "com.apple.dnsSettings.managed")
        let dns = try XCTUnwrap(content[0]["DNSSettings"] as? [String: String])
        XCTAssertEqual(dns["DNSProtocol"], "HTTPS")
        XCTAssertEqual(dns["ServerURL"], "https://dns.novadev.vip/dns-query/test-ID_42")
        XCTAssertEqual(try NovaDNSDynamic.resolverURL(endpointID: " ").lastPathComponent, "default")
    }

    func testDNSProfileRejectsPathAndXMLInjection() {
        for id in ["../other", "x?redirect=yes", "x#fragment", "a/b", "x<&>\"", "বাংলা", String(repeating: "x", count: 129)] {
            XCTAssertThrowsError(try NovaDNSDynamic.profileData(endpointID: id), id)
            XCTAssertNil(NovaDNSDynamic.exportMobileConfig(endpointID: id))
        }
    }

    func testDNSExportsCannotOverwriteEachOther() throws {
        let first = try XCTUnwrap(NovaDNSDynamic.exportMobileConfig(endpointID: "one"))
        let second = try XCTUnwrap(NovaDNSDynamic.exportMobileConfig(endpointID: "two"))
        defer {
            try? FileManager.default.removeItem(at: first)
            try? FileManager.default.removeItem(at: second)
        }
        XCTAssertNotEqual(first, second)
        XCTAssertTrue(try String(contentsOf: first, encoding: .utf8).contains("/one"))
        XCTAssertTrue(try String(contentsOf: second, encoding: .utf8).contains("/two"))
    }

    func testProviderRequestUsesUpstreamPOSTWithoutSigningMaterial() throws {
        let request = try NovaDNSDynamic.providerRequest()
        XCTAssertEqual(request.httpMethod, "POST")
        XCTAssertEqual(request.url?.absoluteString, "https://api.novadev.vip/api/novadns-dynamic/enablePPQ")
        XCTAssertNil(request.httpBody)
        XCTAssertFalse(request.httpShouldHandleCookies)
        XCTAssertThrowsError(try NovaDNSDynamic.providerRequest(endpoint: "../unknown"))
    }

    func testOCSPFreshnessDoesNotTurnStaleOrUnverifiedEvidenceGreen() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        var result = ODOCSPResult(status: .valid, revokedAt: nil, reason: nil, checkedAt: now,
            producedAt: now, nextUpdate: now.addingTimeInterval(60), signatureVerified: true, responderURL: nil, detail: nil)
        XCTAssertTrue(result.isFresh(at: now))
        result.signatureVerified = false
        XCTAssertFalse(result.isFresh(at: now))
        result.signatureVerified = true
        XCTAssertFalse(result.isFresh(at: now.addingTimeInterval(60)))
        XCTAssertFalse(result.isFresh(at: now.addingTimeInterval(-1)))
        result.nextUpdate = nil
        XCTAssertFalse(result.isFresh(at: now.addingTimeInterval(21_600)))
        result.producedAt = now.addingTimeInterval(301)
        XCTAssertFalse(result.isFresh(at: now))
    }
}


final class KsignSourceCompatibilityTests: XCTestCase {
    private func repository(_ json: String) throws -> ASRepository {
        try JSONDecoder().decode(ASRepository.self, from: Data(json.utf8))
    }

    func testCanonicalAltStoreMetadataAndVersionsKeepPriority() throws {
        let repo = try repository(#"""
        {"name":"Canonical","apps":[{"name":"App","bundleIdentifier":"org.test.app",
        "bundleID":"ignore.alias","iconURL":"https://example.org/icon.png",
        "icon":"https://example.org/alias.png","downloadURL":"https://example.org/direct.ipa",
        "down":"https://example.org/alias.ipa","versions":[{"version":"2.0","downloadURL":"https://example.org/v2.ipa"}]}]}
        """#)
        XCTAssertEqual(repo.name, "Canonical")
        XCTAssertEqual(repo.apps[0].id, "org.test.app")
        XCTAssertEqual(repo.apps[0].iconURL?.lastPathComponent, "icon.png")
        XCTAssertEqual(repo.apps[0].currentDownloadUrl?.lastPathComponent, "v2.ipa")
    }

    func testScarletDataWrapperAndESignBareListAliases() throws {
        let app = #"{"name":"Alias App","bundleID":"org.test.alias","version":"1","down":"https://example.org/app.ipa","icon":"https://example.org/icon.png","description":"Details"}"#
        for json in ["[" + app + "]", "{\"data\":[" + app + "]}"] {
            let repo = try repository(json)
            XCTAssertEqual(repo.apps.count, 1)
            XCTAssertEqual(repo.apps[0].id, "org.test.alias")
            XCTAssertEqual(repo.apps[0].currentDownloadUrl?.lastPathComponent, "app.ipa")
            XCTAssertEqual(repo.apps[0].currentDescription, "Details")
        }
        let missingIcon = try repository(#"{"apps":[{"name":"No icon","bundleid":"org.test.noicon","download":"https://example.org/app.ipa"}]}"#)
        XCTAssertNil(missingIcon.apps[0].iconURL)
        XCTAssertEqual(missingIcon.apps[0].id, "org.test.noicon")
    }

    func testScreenshotMixedListsDecodeDeduplicateAndReachExistingUIProperty() throws {
        let repo = try repository(#"""
        {"apps":[{"name":"Gallery","screenshots":["https://example.org/one.png",
        {"url":"https://example.org/two.png","width":100},"https://example.org/one.png",
        {"url":"file:///private/x"},{"url":"javascript:alert(1)"},null,42,{},"https://user:pass@example.org/private.png"]}]}
        """#)
        XCTAssertEqual(repo.apps[0].screenshots?.iPhone?.map(\.lastPathComponent), ["one.png", "two.png"])
        XCTAssertEqual(repo.apps[0].screenshotURLs, repo.apps[0].screenshots?.iPhone)
    }

    func testScreenshotDeviceGroupsAndLegacyPrecedence() throws {
        let repo = try repository(#"""
        {"apps":[{"name":"Device gallery","screenshotURLs":["https://example.org/legacy.png"],
        "screenshots":{"iphone":[{"url":"https://example.org/phone.png"}],"ipad":["https://example.org/tablet.png"]}},
        {"name":"Tablet only","screenshots":{"ipad":["https://example.org/tablet.png"]}}]}
        """#)
        XCTAssertEqual(repo.apps[0].screenshotURLs?.first?.lastPathComponent, "legacy.png")
        XCTAssertEqual(repo.apps[0].screenshots?.iPad?.first?.lastPathComponent, "tablet.png")
        XCTAssertEqual(repo.apps[1].screenshotURLs?.first?.lastPathComponent, "tablet.png")
    }

    func testMalformedCanonicalFeedDoesNotSilentlyFallBackToAlias() {
        for json in [#"[]"#, #"{"apps":[]}"#, #"{"data":[]}"#,
                     #"{"apps":"broken","data":[{"name":"must not hide the error"}]}"#,
                     #"{"apps":[{"marketplaceID":"123","name":"PAL"}]}"#] {
            XCTAssertThrowsError(try repository(json), json)
        }
    }
}


final class BatSignCompletionTests: XCTestCase {
    func testRetryIsBoundedToTransientDomains() {
        XCTAssertTrue(SigningRetryPolicy.isTransient(URLError(.timedOut)))
        XCTAssertTrue(SigningRetryPolicy.isTransient(POSIXError(.EBUSY)))
        XCTAssertFalse(SigningRetryPolicy.isTransient(CancellationError()))
        XCTAssertFalse(SigningRetryPolicy.isTransient(SigningFileHandlerError.signFailed))
        XCTAssertFalse(SigningRetryPolicy.isTransient(NSError(domain: NSPOSIXErrorDomain, code: Int(POSIXError.Code.ENOSPC.rawValue))))
        XCTAssertFalse(SigningRetryPolicy.isTransient(NSError(domain: "certificate", code: 403)))
    }

    @MainActor
    func testNightWindowBoundariesUseLocalCalendar() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        for hour in [0, 5, 6, 12, 23] {
            let date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 4, hour: hour))!
            XCTAssertEqual(AltLoadRefreshEngine.windowAllowsInstall(at: date, calendar: calendar, nightOnly: true), hour < 6)
            XCTAssertTrue(AltLoadRefreshEngine.windowAllowsInstall(at: date, calendar: calendar, nightOnly: false))
        }
    }

    @MainActor
    func testLedgerRequiresChangedMatchingBuildAndTeam() {
        let entry = InstallLedgerEntry(id: UUID(), bundleIdentifier: "org.example.app", appName: "App", version: "2", startedAt: Date(), status: .pending,
            baselineVersion: "1", baselineBuild: "1", expectedBuild: "20", expectedTeam: "TEAM")
        XCTAssertFalse(InstallLedger.confirms(entry, current: nil))
        XCTAssertFalse(InstallLedger.confirms(entry, current: InstalledAppState(version: "2", build: "20", teamID: "OTHER", bundlePath: nil)))
        XCTAssertFalse(InstallLedger.confirms(entry, current: InstalledAppState(version: "2", build: "19", teamID: "TEAM", bundlePath: nil)))
        XCTAssertTrue(InstallLedger.confirms(entry, current: InstalledAppState(version: "2", build: "20", teamID: "TEAM", bundlePath: nil)))
        var sameBuild = entry
        sameBuild.baselineVersion = "2"; sameBuild.baselineBuild = "20"
        XCTAssertFalse(InstallLedger.confirms(sameBuild, current: InstalledAppState(version: "2", build: "20", teamID: "TEAM", bundlePath: nil)))
    }

    @MainActor
    func testLegacyLedgerDecodesWithoutInventingEvidence() throws {
        let data = Data(#"{"id":"12345678-1234-1234-1234-123456789012","bundleIdentifier":"org.test","appName":"App","version":"1","startedAt":0,"status":"pending"}"#.utf8)
        let entry = try JSONDecoder().decode(InstallLedgerEntry.self, from: data)
        XCTAssertNil(entry.expectedBuild)
        XCTAssertFalse(InstallLedger.confirms(entry, current: InstalledAppState(version: "1", build: "1", teamID: "TEAM", bundlePath: nil)))
    }

    func testRecoveryMetadataPreservesIntegrityWithoutInstallAuthorization() throws {
        let record = DownloadManager.RecoveryRecord(id: "repo/app", url: URL(string: "https://example.org/app.ipa")!, name: "App", description: nil, sha256: String(repeating: "a", count: 64))
        let data = try JSONEncoder().encode(record)
        let restored = try JSONDecoder().decode(DownloadManager.RecoveryRecord.self, from: data)
        XCTAssertEqual(restored.id, record.id)
        XCTAssertEqual(restored.sha256, record.sha256)
        let fields = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertNil(fields["password"])
        XCTAssertNil(fields["action"])
    }
}


final class ForgeGapCompletionTests: XCTestCase {
    func testWildcardICloudSanitizationPreservesConcreteCapabilities() {
        let input: [String: Any] = [
            "com.apple.developer.icloud-container-identifiers": ["iCloud.*", "iCloud.org.example.app"],
            "com.apple.developer.ubiquity-kvstore-identifier": "$(TeamIdentifierPrefix)*",
            "com.apple.developer.icloud-services": ["CloudDocuments"],
            "keychain-access-groups": ["TEAM.*"], "unrelated": "*"]
        let result = SofuICloudEntitlements.sanitized(input)
        XCTAssertEqual(result["com.apple.developer.icloud-container-identifiers"] as? [String], ["iCloud.org.example.app"])
        XCTAssertNil(result["com.apple.developer.ubiquity-kvstore-identifier"])
        XCTAssertEqual(result["com.apple.developer.icloud-services"] as? [String], ["CloudDocuments"])
        XCTAssertEqual(result["keychain-access-groups"] as? [String], ["TEAM.*"])
        XCTAssertEqual(result["unrelated"] as? String, "*")
    }

    func testOTAPageAndImagesRequireThisInstallToken() {
        let id = UUID()
        XCTAssertTrue(ServerInstaller.authorizes(path: "/\(id).ipa", token: nil, installID: id))
        XCTAssertTrue(ServerInstaller.authorizes(path: "/\(id).plist", token: nil, installID: id))
        for path in ["/install", "/app57x57.png", "/app512x512.png"] {
            XCTAssertFalse(ServerInstaller.authorizes(path: path, token: nil, installID: id))
            XCTAssertFalse(ServerInstaller.authorizes(path: path, token: UUID().uuidString, installID: id))
            XCTAssertTrue(ServerInstaller.authorizes(path: path, token: id.uuidString, installID: id))
        }
        XCTAssertFalse(ServerInstaller.authorizes(path: "/\(UUID()).ipa", token: id.uuidString, installID: id))
        XCTAssertFalse(ServerInstaller.authorizes(path: "/\(id).ipa", token: "wrong", installID: id))
    }

    func testBoundedMachOEncryptionReview() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appendingPathComponent("binary")
        var data = Data()
        func put(_ value: UInt32) { var number = value.littleEndian; withUnsafeBytes(of: &number) { data.append(contentsOf: $0) } }
        for value: UInt32 in [0xfeedfacf, 0x0100000c, 0, 2, 1, 24, 0, 0, 0x2c, 24, 0, 0, 1, 0] { put(value) }
        try data.write(to: file)
        XCTAssertEqual(SofuPreSignAudit.facts(at: file).1, true)
        data[48] = 0
        try data.write(to: file)
        XCTAssertEqual(SofuPreSignAudit.facts(at: file).1, false)
        try Data([0, 1]).write(to: file)
        XCTAssertNil(SofuPreSignAudit.facts(at: file).1)
    }
}

final class FinalRepositoryCompletionTests: XCTestCase {
    func testCustomManifestEndpointRejectsCredentialAndQueryURLs() {
        XCTAssertNotNil(ManifestService.validatedEndpoint("https://example.com/genPlist"))
        for raw in ["http://example.com", "https://user:pass@example.com", "https://example.com/?secret=1", "https://example.com/#fragment", "not a URL"] {
            XCTAssertNil(ManifestService.validatedEndpoint(raw))
        }
    }

    func testSigningCacheHashesContentAndSettingsRatherThanPaths() throws {
        let defaults = UserDefaults.standard
        let previous = defaults.object(forKey: SofuSigningResultCache.enabledKey)
        defaults.set(true, forKey: SofuSigningResultCache.enabledKey)
        let fm = FileManager.default
        let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer {
            if let previous { defaults.set(previous, forKey: SofuSigningResultCache.enabledKey) }
            else { defaults.removeObject(forKey: SofuSigningResultCache.enabledKey) }
            try? fm.removeItem(at: root)
        }
        let app = root.appendingPathComponent("Input.app")
        try fm.createDirectory(at: app, withIntermediateDirectories: true)
        let binary = app.appendingPathComponent("binary")
        let cert = root.appendingPathComponent("test.p12")
        let profile = root.appendingPathComponent("test.mobileprovision")
        try Data("binary".utf8).write(to: binary)
        try Data("identity".utf8).write(to: cert)
        try Data("profile".utf8).write(to: profile)
        func key(_ engine: String = "zsign") -> String? {
            SofuSigningResultCache.key(app: app, p12: cert.path, profile: profile.path, password: "test", entitlements: nil, engine: engine, remove: false)
        }
        let first = key()
        XCTAssertNotNil(first)
        XCTAssertEqual(first, key())
        XCTAssertNotEqual(first, key("other"))
        try Data("changed".utf8).write(to: binary)
        XCTAssertNotEqual(first, key())
        try fm.createSymbolicLink(at: app.appendingPathComponent("link"), withDestinationURL: binary)
        XCTAssertNil(key())
    }
}

final class SayoOptionsCompatibilityTests: XCTestCase {
    func testManagedGroupsRoundTripAndLegacyDefault() throws {
        var options = Options.defaultOptions
        XCTAssertNil(options.managedAppGroups)
        options.managedAppGroups = ["group.example.authorized"]
        let encoded = try JSONEncoder().encode(options)
        XCTAssertEqual(try JSONDecoder().decode(Options.self, from: encoded).managedAppGroups, options.managedAppGroups)
        var legacy = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        legacy.removeValue(forKey: "managedAppGroups")
        XCTAssertNil(try JSONDecoder().decode(Options.self, from: JSONSerialization.data(withJSONObject: legacy)).managedAppGroups)
    }
}

final class StorePolishGuardrailTests: XCTestCase {
    func testGitHubReleaseURLScope() {
        XCTAssertEqual(GitHubReleaseService.parseRepoSlug(from: "https://github.com/owner/repository/releases"), "owner/repository")
        for url in ["https://github.com.evil.example/owner/repository", "https://evilgithub.com/owner/repository", "http://github.com/owner/repository", "https://user:pass@github.com/owner/repository"] {
            XCTAssertNil(GitHubReleaseService.parseRepoSlug(from: url))
        }
    }
    func testDownloadCeiling() {
        XCTAssertEqual(DownloadManager.sourceDownloadByteLimit, 2_147_483_648)
    }
}

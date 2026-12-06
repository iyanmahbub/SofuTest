import XCTest
import Security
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

}

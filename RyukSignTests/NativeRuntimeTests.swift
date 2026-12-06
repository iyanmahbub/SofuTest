import XCTest
import Security
import NimbleExtensions
@testable import RyukSign

final class NativeRuntimeTests: XCTestCase {
    private let frame = Data([0x28, 0xb5, 0x2f, 0xfd, 0x20, 5, 0x29, 0, 0] + Array("hello".utf8))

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

    func testArchivePathsCannotEscapeDestination() throws {
        let root = URL(fileURLWithPath: "/tmp/package", isDirectory: true)
        XCTAssertEqual(try DebArchiveSafety.destination(for: "./Library/test.dylib", in: root).path, "/tmp/package/Library/test.dylib")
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
}

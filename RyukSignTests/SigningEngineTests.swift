import XCTest
import NimbleExtensions
@testable import RyukSign

final class SigningEngineTests: XCTestCase {
    private func makeApp() throws -> URL {
        let app = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".app", isDirectory: true)
        try FileManager.default.createDirectory(at: app, withIntermediateDirectories: true)
        try Data("original".utf8).write(to: app.appendingPathComponent("binary"))
        return app
    }

    func testFallbackUsesOriginalBytes() async throws {
        let app = try makeApp()
        defer { try? FileManager.default.removeItem(at: app) }
        var attempts: [SigningEngine] = []
        try await SigningEngineRunner.run(app: app, engine: .nativeLight, fallback: true) { engine, trial in
            attempts.append(engine)
            let binary = trial.appendingPathComponent("binary")
            XCTAssertEqual(try Data(contentsOf: binary), Data("original".utf8))
            if engine == .nativeLight {
                try Data("partial signature".utf8).write(to: binary)
                throw SigningFileHandlerError.signFailed
            }
            try Data("signed".utf8).write(to: binary)
        }
        XCTAssertEqual(attempts, [.nativeLight, .zsign])
        XCTAssertEqual(try Data(contentsOf: app.appendingPathComponent("binary")), Data("signed".utf8))
    }

    func testDisabledFallbackPreservesInput() async throws {
        let app = try makeApp()
        defer { try? FileManager.default.removeItem(at: app) }
        var attempts = 0
        do {
            try await SigningEngineRunner.run(app: app, engine: .zsign, fallback: false) { _, trial in
                attempts += 1
                try Data("damaged".utf8).write(to: trial.appendingPathComponent("binary"))
                throw SigningFileHandlerError.signFailed
            }
            XCTFail("Failed signing was committed")
        } catch {}
        XCTAssertEqual(attempts, 1)
        XCTAssertEqual(try Data(contentsOf: app.appendingPathComponent("binary")), Data("original".utf8))
    }

    func testCancellationDoesNotSwitchEngines() async throws {
        let app = try makeApp()
        defer { try? FileManager.default.removeItem(at: app) }
        var attempts = 0
        do {
            try await SigningEngineRunner.run(app: app, engine: .zsign, fallback: true) { _, _ in
                attempts += 1
                throw CancellationError()
            }
            XCTFail("Cancellation ignored")
        } catch { XCTAssertTrue(error is CancellationError) }
        XCTAssertEqual(attempts, 1)
    }

    func testNativeSignerRejectsMissingIdentity() throws {
        let app = try makeApp()
        defer { try? FileManager.default.removeItem(at: app) }
        XCTAssertThrowsError(try LightSigningCore.sign(app: app, p12: Data(), password: "", profile: Data()))
        XCTAssertEqual(try Data(contentsOf: app.appendingPathComponent("binary")), Data("original".utf8))
    }
}

import Foundation
import NimbleExtensions

enum SigningEngine: String, CaseIterable, Identifiable {
    case zsign
    case nativeLight

    static let preferenceKey = "SufoStore.signingEngine"
    static let fallbackKey = "SufoStore.signingEngineFallback"
    var id: String { rawValue }
    var title: String { self == .zsign ? "Zsign (Recommended)" : "Native Light Signer" }
    var shortTitle: String { self == .zsign ? "Zsign" : "Native Light" }
    var alternate: Self { self == .zsign ? .nativeLight : .zsign }
}

enum NativeLightSigner {
    static func sign(app: URL, p12: URL, password: String, profile: URL, entitlements: URL?, removeProvision: Bool) throws {
        try LightSigningCore.sign(app: app, p12: Data(contentsOf: p12), password: password,
                                  profile: Data(contentsOf: profile), entitlements: entitlements)
        if removeProvision {
            let embedded = app.appendingPathComponent("embedded.mobileprovision")
            if FileManager.default.fileExists(atPath: embedded.path) { try FileManager.default.removeItem(at: embedded) }
        }
    }
}

enum SigningEngineRunner {
    static func run(app: URL, engine: SigningEngine, fallback: Bool,
                    sign: (SigningEngine, URL) async throws -> Void) async throws {
        let files = FileManager.default
        let engines = fallback ? [engine, engine.alternate] : [engine]
        for (index, selected) in engines.enumerated() {
            let workspace = app.deletingLastPathComponent().appendingPathComponent(UUID().uuidString, isDirectory: true)
            let candidate = workspace.appendingPathComponent(app.lastPathComponent, isDirectory: true)
            try files.createDirectory(at: workspace, withIntermediateDirectories: true)
            var cleanup = true
            defer { if cleanup { try? files.removeItem(at: workspace) } }
            try files.copyItem(at: app, to: candidate)
            do {
                try await sign(selected, candidate)
            } catch {
                if error is CancellationError || Task.isCancelled { throw error }
                guard index + 1 < engines.count else { throw error }
                SigningLog.shared.info("\(selected.shortTitle) failed; retrying with \(selected.alternate.shortTitle) from the original archive.")
                continue
            }
            try Task.checkCancellation()
            let backup = workspace.appendingPathComponent("restore-" + UUID().uuidString + ".app", isDirectory: true)
            try files.moveItem(at: app, to: backup)
            do { try files.moveItem(at: candidate, to: app) }
            catch {
                // Keep the backup on disk if restoring the original also fails.
                do { try files.moveItem(at: backup, to: app) }
                catch { cleanup = false; throw SigningRecoveryError(backup: backup) }
                throw error
            }
            return
        }
    }
}

private struct SigningRecoveryError: LocalizedError {
    let backup: URL
    var errorDescription: String? { "Could not restore the signing workspace. Original retained at \(backup.path)." }
}

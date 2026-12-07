// SPDX-License-Identifier: GPL-3.0-or-later
// Original SofuTest implementation using LiveContainer's documented install URL.
import Foundation
import UIKit
import Vapor

@MainActor
final class LocalIPAHandoff {
    static let shared = LocalIPAHandoff()
    private var server: Application?
    private var directory: URL?
    private var lifetime: Task<Void, Never>?
    private var background: UIBackgroundTaskIdentifier = .invalid

    func prepare(app: AppInfoPresentable) async throws -> URL {
        stop()
        guard let appDir = Storage.shared.getAppDirectory(for: app) else {
            throw CocoaError(.fileNoSuchFile)
        }
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        directory = dir
        let ipa = dir.appendingPathComponent("Application.ipa")
        do {
            try await Task.detached(priority: .userInitiated) {
                try AppArchiver.archive(appDir: appDir, to: ipa, compression: ArchiveHandler.compressionLevel)
            }.value
            let token = UUID().uuidString
            let app = Application(ServerInstaller.env)
            app.threadPool = .init(numberOfThreads: 1)
            app.http.server.configuration.hostname = "127.0.0.1"
            let port = Int.random(in: 18000...29000)
            app.http.server.configuration.address = .hostname("127.0.0.1", port: port)
            app.get(PathComponent(stringLiteral: token), "Application.ipa") { req -> Response in
                req.fileio.streamFile(at: ipa.path)
            }
            do { try app.server.start() } catch { app.shutdown(); throw error }
            server = app
            background = UIApplication.shared.beginBackgroundTask(withName: "LiveContainer handoff") { [weak self] in
                Task { @MainActor in self?.stop() }
            }
            lifetime = Task { [weak self] in
                try? await Task.sleep(for: .seconds(120))
                guard !Task.isCancelled else { return }
                self?.stop()
            }
            return URL(string: "http://127.0.0.1:\(port)/\(token)/Application.ipa")!
        } catch { stop(); throw error }
    }

    func stop() {
        lifetime?.cancel(); lifetime = nil
        server?.server.shutdown()
        server?.shutdown(); server = nil
        if background != .invalid { UIApplication.shared.endBackgroundTask(background); background = .invalid }
        if let directory { try? FileManager.default.removeItem(at: directory) }
        directory = nil
    }
}

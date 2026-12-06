// SPDX-License-Identifier: GPL-3.0-or-later
// Separate temporary profile service; existing OTA installation routes are unchanged.
import Foundation
import Vapor
import NIOSSL
import Combine
import UIKit

extension ServerInstaller {
    /// Reuses the installer's on-device TLS authority. The user must explicitly trust
    /// that authority before Safari / Profile Service can reach the local callback.
    static func makeUDIDEnrollmentServer(port: Int) throws -> Application {
        try LocalCertificate.prepare()
        let application = Application(Self.env)
        do {
            let chain = try NIOSSLCertificate.fromPEMFile(LocalCertificate.chainURL.path)
            let key = try NIOSSLPrivateKey(file: LocalCertificate.keyURL.path, format: .pem)
            application.http.server.configuration.tlsConfiguration = .makeServerConfiguration(
                certificateChain: chain.map { .certificate($0) }, privateKey: .privateKey(key))
            application.http.server.configuration.hostname = "::1"
            application.http.server.configuration.address = .hostname("::1", port: port)
            application.routes.defaultMaxBodySize = "128kb"
            return application
        } catch { application.shutdown(); throw error }
    }
}

@MainActor
final class UDIDEnrollmentSession: ObservableObject {
    @Published private(set) var profileURL: URL?
    @Published private(set) var udid: String?
    @Published var message = "Requires the existing on-device TLS authority to be installed and trusted."
    private var server: Application?
    private var timeout: Task<Void, Never>?
    private var nonce: String?
    private var background: UIBackgroundTaskIdentifier = .invalid

    func start() {
        stop()
        guard LocalCertificate.isTrusted else {
            message = "Install and explicitly trust the existing local installer authority first. No UDID request was started."
            return
        }
        do {
            let token = UUID().uuidString
            let challenge = UUID().uuidString
            let port = Int.random(in: 30000...39000)
            let base = "https://\(LocalCertificate.host):\(port)/\(token)"
            let payload: [String: Any] = [
                "PayloadContent": ["URL": base + "/callback", "Challenge": challenge,
                                   "DeviceAttributes": ["UDID"]],
                "PayloadType": "Profile Service", "PayloadVersion": 1,
                "PayloadIdentifier": "com.sofutest.udid.\(token)",
                "PayloadUUID": UUID().uuidString,
                "PayloadDisplayName": "SufoStore · Local UDID Request",
                "PayloadDescription": "Returns only this device’s UDID to SufoStore on this device. No MDM enrollment, remote server, or signing certificate is requested."
            ]
            let profile = try PropertyListSerialization.data(fromPropertyList: payload, format: .xml, options: 0)
            let application = try ServerInstaller.makeUDIDEnrollmentServer(port: port)
            application.get(PathComponent(stringLiteral: token), "device.mobileconfig") { _ in
                Response(status: .ok, headers: ["Content-Type": "application/x-apple-aspen-config", "Cache-Control": "no-store"], body: .init(data: profile))
            }
            application.post(PathComponent(stringLiteral: token), "callback") { [weak self] request -> Response in
                guard let buffer = request.body.data, buffer.readableBytes <= 128 * 1024 else { throw Abort(.badRequest) }
                let body = Data(buffer.readableBytesView)
                // Profile Service wraps its XML response in CMS. Extract only the bounded
                // plist; this is a challenge-correlated response, NOT hardware attestation.
                guard let start = body.range(of: Data("<?xml".utf8)),
                      let end = body.range(of: Data("</plist>".utf8), in: start.lowerBound..<body.endIndex),
                      let values = try PropertyListSerialization.propertyList(from: body.subdata(in: start.lowerBound..<end.upperBound), format: nil) as? [String: Any],
                      values["CHALLENGE"] as? String == challenge,
                      let value = values["UDID"] as? String,
                      Self.isUDID(value) else { throw Abort(.badRequest) }
                Task { @MainActor in self?.receive(value, challenge: challenge) }
                return Response(status: .ok, headers: ["Content-Type": "text/plain", "Cache-Control": "no-store"], body: .init(string: "UDID received by SufoStore. Return to the app. No MDM enrollment was performed."))
            }
            do { try application.server.start() } catch { application.shutdown(); throw error }
            server = application; nonce = challenge
            background = UIApplication.shared.beginBackgroundTask(withName: "Local UDID request") { [weak self] in
                Task { @MainActor in self?.stop(); self?.message = "iOS ended background time. Retry with SufoStore open." }
            }
            profileURL = URL(string: base + "/device.mobileconfig")
            message = "Open the local request in Safari, then review the profile in Settings. Keep SufoStore running. Session expires in 5 minutes."
            timeout = Task { [weak self] in
                try? await Task.sleep(for: .seconds(300))
                guard !Task.isCancelled else { return }
                self?.stop(); self?.message = "Session expired. No further responses accepted."
            }
        } catch { message = error.localizedDescription }
    }
    nonisolated static func isUDID(_ value: String) -> Bool {
        value.range(of: "^(?:[0-9A-Fa-f]{40}|[0-9A-Fa-f]{8}-[0-9A-Fa-f]{16})$", options: .regularExpression) != nil
    }
    private func receive(_ value: String, challenge: String) {
        guard nonce == challenge else { return }
        udid = value
        nonce = nil
        message = "UDID returned by the local profile request. This response is session-matched, not cryptographically hardware-attested. Copy only if this was your own request."
        // Let the current HTTP response finish before closing the listener.
        Task { [weak self] in try? await Task.sleep(for: .seconds(2)); self?.stop() }
    }
    func stop() {
        nonce = nil; profileURL = nil
        timeout?.cancel(); timeout = nil
        server?.server.shutdown()
        server?.shutdown(); server = nil
        if background != .invalid { UIApplication.shared.endBackgroundTask(background); background = .invalid }
    }
}

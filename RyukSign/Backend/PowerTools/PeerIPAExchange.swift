// SPDX-License-Identifier: GPL-3.0-or-later
// Consent-based, encrypted nearby IPA transport. Does not impersonate lockdown pairing.
import Foundation
import MultipeerConnectivity
import SwiftUI
import UIKit

final class PeerIPAExchange: NSObject, ObservableObject, MCSessionDelegate {
    let peer = MCPeerID(displayName: String(UIDevice.current.name.prefix(40)))
    lazy var session = MCSession(peer: peer, securityIdentity: nil, encryptionPreference: .required)
    @Published var connected: [MCPeerID] = []
    @Published var status = "Not connected"
    @Published var received: URL?
    @Published var transferProgress: Progress?
    private var advertiser: MCAdvertiserAssistant?
    private var isRunning = false
    func start() {
        guard !isRunning else { return }
        isRunning = true
        session.delegate = self
        advertiser = MCAdvertiserAssistant(serviceType: "sofutest-ipa", discoveryInfo: nil, session: session)
        advertiser?.start()
        status = "Visible to nearby SufoStore devices. Accept invitations only from your friend."
    }
    func stop() {
        isRunning = false
        advertiser?.stop(); advertiser = nil
        session.disconnect(); connected = []
        transferProgress?.cancel(); transferProgress = nil
        status = "Stopped"
    }
    func send(_ url: URL, to peer: MCPeerID) {
        guard connected.contains(peer), url.pathExtension.lowercased() == "ipa" else { return }
        let access = url.startAccessingSecurityScopedResource()
        status = "Sending IPA. Keep both apps open."
        transferProgress = session.sendResource(at: url, withName: "Shared.ipa", toPeer: peer) { [weak self] error in
            if access { url.stopAccessingSecurityScopedResource() }
            DispatchQueue.main.async { self?.status = error?.localizedDescription ?? "IPA sent. Your friend must import, sign and install it on their device." }
        }
    }
    func discardReceived() {
        if let received { try? FileManager.default.removeItem(at: received.deletingLastPathComponent()) }
        received = nil
    }
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.connected = session.connectedPeers
            self.status = state == .connected ? "Connected to \(peerID.displayName)" : "Connection changed"
        }
    }
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {
        DispatchQueue.main.async { [weak self] in self?.transferProgress = progress; self?.status = "Receiving from \(peerID.displayName)…" }
    }
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {
        guard error == nil, resourceName.lowercased().hasSuffix(".ipa"), let localURL else {
            DispatchQueue.main.async { [weak self] in self?.status = error?.localizedDescription ?? "Unsupported resource" }; return
        }
        do {
            let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let file = dir.appendingPathComponent("Shared.ipa")
            try FileManager.default.copyItem(at: localURL, to: file)
            DispatchQueue.main.async { [weak self] in
                self?.discardReceived(); self?.received = file
                self?.status = "Received IPA. Review and choose Import; nothing is installed automatically."
            }
        } catch { DispatchQueue.main.async { [weak self] in self?.status = error.localizedDescription } }
    }
}

struct PeerBrowser: UIViewControllerRepresentable {
    let exchange: PeerIPAExchange
    func makeUIViewController(context: Context) -> MCBrowserViewController {
        let browser = MCBrowserViewController(serviceType: "sofutest-ipa", session: exchange.session)
        browser.delegate = context.coordinator
        return browser
    }
    func updateUIViewController(_ uiViewController: MCBrowserViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator() }
    class Coordinator: NSObject, MCBrowserViewControllerDelegate {
        func browserViewControllerDidFinish(_ browserViewController: MCBrowserViewController) { browserViewController.dismiss(animated: true) }
        func browserViewControllerWasCancelled(_ browserViewController: MCBrowserViewController) { browserViewController.dismiss(animated: true) }
    }
}

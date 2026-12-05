// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import UniformTypeIdentifiers

struct PeerWiFiInstallView: View {
    @StateObject private var exchange = PeerIPAExchange()
    @State private var showBrowser = false
    @State private var showImporter = false
    @State private var selectedIPA: URL?
    var body: some View {
        Form {
            Section("Set Up a Friend") {
                Text("Open this screen on both devices. Use local Wi-Fi and keep both apps open. Nearby transport may also use peer-to-peer connections. Confirm your friend’s device name before accepting.")
                Text(exchange.status).font(.footnote).textSelection(.enabled)
                Button("Find Nearby Devices") { exchange.start(); showBrowser = true }
                Button("Choose IPA") { showImporter = true }
                if let selectedIPA { Text(selectedIPA.lastPathComponent).font(.caption) }
                ForEach(exchange.connected, id: \.self) { peer in
                    Button("Send IPA to \(peer.displayName)") { if let selectedIPA { exchange.send(selectedIPA, to: peer) } }
                        .disabled(selectedIPA == nil)
                }
                if let progress = exchange.transferProgress { ProgressView(progress) }
                Button("Stop Sharing", role: .destructive) { exchange.stop() }
            }
            if let received = exchange.received {
                Section("Received IPA") {
                    Text("Only import software you trust. Your friend’s provisioning profile may not authorize your device.")
                    Button("Import into Library") {
                        DownloadManager.shared.startArchive(from: received, id: "PeerIPA_\(UUID().uuidString)")
                        // The archive importer consumes this file asynchronously; do not delete it here.
                        exchange.received = nil
                    }
                    Button("Discard", role: .destructive) { exchange.discardReceived() }
                }
            }
            Section("Installation Requirements") {
                Text("This screen provides encrypted IPA transfer, not remote device pairing or silent installation. The receiving device must sign for its own UDID and install using its existing signing / AFC flow. No Apple ID, certificate private key or pairing record is shared here.").font(.footnote)
            }
        }
        .navigationTitle("Set Up a Friend")
        .onAppear { exchange.start() }
        .onDisappear { exchange.stop() }
        .sheet(isPresented: $showBrowser) { PeerBrowser(exchange: exchange) }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [UTType(filenameExtension: "ipa") ?? .data]) { result in
            switch result { case .success(let url): selectedIPA = url; case .failure(let error): exchange.status = error.localizedDescription }
        }
    }
}

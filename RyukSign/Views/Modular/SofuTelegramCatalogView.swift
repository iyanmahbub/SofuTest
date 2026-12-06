// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI

struct SofuTelegramCatalogView: View {
    @State private var channel = ""
    @State private var links: [URL] = []
    @State private var status = "Public preview pages only. Discoverable external .ipa links only; no account, private channels or Telegram media bypass."
    @State private var busy = false
    @State private var selected: URL?
    @State private var confirm = false
    var body: some View {
        Form {
            Section("Public channel") {
                TextField("https://t.me/s/channel", text: $channel).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button("Inspect public page") {
                    guard !busy else { return }
                    busy = true; links = []
                    Task {
                        defer { busy = false }
                        do { links = try await SofuPublicTelegramCatalog.fetch(channel); status = "Found \(links.count) external IPA links. Links are untrusted; review the publisher and full URL before downloading." }
                        catch { status = error.localizedDescription }
                    }
                }.disabled(busy)
                if busy { ProgressView() }
                Text(status).font(.footnote)
            }
            Section("Discovered links") {
                ForEach(links, id: \.self) { url in
                    Button { selected = url; confirm = true } label: { Text(url.absoluteString).font(.caption).multilineTextAlignment(.leading) }
                }
            }
        }.navigationTitle("Public Telegram Links")
            .confirmationDialog("Download this untrusted link?", isPresented: $confirm, titleVisibility: .visible) {
                Button("Download IPA to Library") {
                    if let selected { _ = DownloadManager.shared.startDownload(from: selected, id: "FeatherManualDownload_\(UUID().uuidString)") }
                }
            } message: { Text(selected?.absoluteString ?? "") }
    }
}

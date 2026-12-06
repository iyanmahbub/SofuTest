// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI

struct SofuDownloadImportView: View {
    @State private var rawURL = ""
    @State private var repository = ""
    @State private var assets: [GitHubReleaseAssetItem] = []
    @State private var selected: URL?
    @State private var confirm = false
    @State private var busy = false
    @State private var message = "Downloads use the existing Library importer. No untrusted link is downloaded until you approve it."
    var body: some View {
        Form {
            Section("Direct IPA link") {
                TextField("https://publisher.example/app.ipa", text: $rawURL).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button("Review download") {
                    guard let url = URL(string: rawURL.trimmingCharacters(in: .whitespacesAndNewlines)), valid(url) else { message = "Use an HTTPS URL without embedded credentials."; return }
                    selected = url; confirm = true
                }
            }
            Section("GitHub Releases") {
                TextField("owner/repository or HTTPS GitHub Releases URL", text: $repository).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button("Find release IPAs") {
                    let input = repository.trimmingCharacters(in: .whitespacesAndNewlines)
                    let slug = GitHubReleaseService.parseRepoSlug(from: input) ?? input
                    guard !busy, slug.range(of: "^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", options: .regularExpression) != nil,
                          !slug.split(separator: "/").contains(where: { $0 == "." || $0 == ".." }) else { message = "Enter owner/repository or an HTTPS github.com repository/Releases URL."; return }
                    busy = true; assets = []
                    Task {
                        defer { busy = false }
                        do {
                            assets = try await GitHubReleaseService.fetchReleases(repoSlug: slug).filter { valid($0.downloadURL) && $0.downloadURL.host == "github.com" }
                            message = assets.isEmpty ? "No IPA assets returned. The repository may have no releases, require access, or be rate-limited." : "Choose an asset to review its full URL."
                        } catch { message = error.localizedDescription }
                    }
                }.disabled(busy)
                if busy { ProgressView() }
                ForEach(assets) { asset in
                    Button("\(asset.name) · \(asset.versionTag)") { selected = asset.downloadURL; confirm = true }
                }
            }
            Section {
                NavigationLink("Discover links on a public Telegram channel") { SofuTelegramCatalogView() }
                Text(message).font(.footnote).textSelection(.enabled)
            }
        }.navigationTitle("Download IPA")
            .confirmationDialog("Download this IPA?", isPresented: $confirm, titleVisibility: .visible) {
                Button("Download to Library") {
                    if let selected { _ = DownloadManager.shared.startDownload(from: selected, id: "FeatherManualDownload_\(UUID().uuidString)"); message = "Download requested. Follow progress in Library; this is not an installation confirmation." }
                }
            } message: { Text(selected?.absoluteString ?? "") }
    }
    private func valid(_ url: URL) -> Bool { url.scheme == "https" && url.host != nil && url.user == nil && url.password == nil }
}

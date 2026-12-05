// SPDX-License-Identifier: GPL-3.0-or-later
// Independent catalog UI. Public source URLs also offered by BariStore (barismd, MIT).
// No upstream implementation or proprietary app payload is redistributed.
import SwiftUI

struct BariStoreDirectoryView: View {
    struct Entry: Identifiable {
        var id: String { url }
        let name: String
        let url: String
        let detail: String
        let category: String
    }
    private let entries: [Entry] = [
        .init(name: "RyukSign", url: "https://raw.githubusercontent.com/faroukbmiled/RyukSign/refs/heads/main/app-repo.json", detail: "Upstream RyukSign releases.", category: "Official"),
        .init(name: "Feather", url: "https://raw.githubusercontent.com/claration/Feather/refs/heads/main/app-repo.json", detail: "Feather upstream source by claration.", category: "Official"),
        .init(name: "SideStore Community", url: "https://community-apps.sidestore.io/sidecommunity.json", detail: "Community-maintained directory; review each publisher.", category: "Official"),
        .init(name: "Provenance", url: "https://provenance-emu.com/apps.json", detail: "Multi-system emulator releases.", category: "Emulators"),
        .init(name: "Flycast", url: "https://raw.githubusercontent.com/chachillie/Flycast-iOS/main/flycast-ios.json", detail: "Flycast iOS releases.", category: "Emulators"),
        .init(name: "UTM", url: "https://alt.getutm.app", detail: "Virtualization and emulation tools.", category: "Emulators"),
        .init(name: "StikDebug", url: "https://stikdebug.xyz/index.json", detail: "Device debugging utility.", category: "Jailbreak & Utilities"),
        .init(name: "iTorrent", url: "https://xitrix.github.io/iTorrent/AltStore.json", detail: "Open-source download utility.", category: "Jailbreak & Utilities"),
        .init(name: "Aidoku", url: "https://raw.githubusercontent.com/Aidoku/Aidoku/altstore/apps.json", detail: "Open-source reader.", category: "Jailbreak & Utilities")
    ]
    private let categories = ["Official", "Tweaked Social", "Emulators", "Jailbreak & Utilities"]
    @State private var query = ""
    @State private var busy: String?
    @State private var message: String?
    @State private var added: Set<String> = []
    var body: some View {
        List {
            Section { Text("Sources can change their contents. Review each publisher before installing. Adding a repository never installs its apps automatically.").font(.footnote) }
            ForEach(categories, id: \.self) { category in
                Section(category) {
                    ForEach(entries.filter { $0.category == category && (query.isEmpty || ($0.name + $0.detail).localizedCaseInsensitiveContains(query)) }) { entry in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(entry.name).font(.headline)
                            Text(entry.detail).font(.caption).foregroundStyle(.secondary)
                            Text(entry.url).font(.caption2).textSelection(.enabled)
                            Button(added.contains(entry.id) ? "Added" : "Add Source") { add(entry) }
                                .disabled(busy != nil || added.contains(entry.id))
                        }.padding(.vertical, 4)
                    }
                    if category == "Tweaked Social" {
                        Text("No unverified modified social-app source is bundled. Add a publisher you trust using Add Source → Source URL.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Curated Directory")
        .searchable(text: $query)
        .onAppear { added = Set(Storage.shared.getSources().compactMap { $0.sourceURL?.absoluteString }) }
        .alert("Source Directory", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(message ?? "") }
    }
    private func add(_ entry: Entry) {
        busy = entry.id
        FR.handleSource(entry.url, showAlerts: false) { result in
            DispatchQueue.main.async {
                busy = nil
                switch result {
                case .success(let name): added.insert(entry.id); message = "Added \(name)."
                case .failure(let error): message = error.localizedDescription
                }
            }
        }
    }
}

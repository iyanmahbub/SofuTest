// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI

struct OmniSourceVIPView: View {
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var manager = VIPAccessManager.shared
    @State private var code = ""
    @State private var payload = ""
    @State private var syncingPublic = false
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SofuGlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Label("Official OmniSource", systemImage: "globe.americas.fill").font(.title2.bold())
                        Text("iyanmahbub/OmniSource").font(.headline)
                        Text("The public catalog is included by default. Apps load from the primary feed, with an automatic mirror fallback. A listing is not an independent security or compatibility guarantee.").font(.subheadline)
                        Text(manager.publicStatus).font(.caption).foregroundStyle(.secondary)
                        Button {
                            syncingPublic = true
                            Task { await manager.syncPublic(); syncingPublic = false }
                        } label: {
                            Label(syncingPublic ? "Syncing…" : "Sync OmniSource", systemImage: "arrow.triangle.2.circlepath")
                        }.buttonStyle(.borderedProminent).disabled(syncingPublic)
                        Link("View official repository", destination: URL(string: "https://github.com/iyanmahbub/OmniSource")!)
                    }
                }
                SofuGlassCard {
                    VStack(alignment: .leading, spacing: 14) {
                        Label("SufoStore VIP Membership", systemImage: "lock.shield.fill").font(.title2.bold())
                        if manager.isUnlocked {
                            Label("Private feed unlocked", systemImage: "checkmark.seal.fill").foregroundStyle(.green)
                            if let expiry = manager.expiresAt { Text("Payload expires \(expiry.formatted())").font(.caption) }
                            Button("Sync private VIP feed") { Task { await manager.syncVIP() } }.disabled(manager.busy)
                        } else {
                            SecureField("VIP Access Code (16–256 ASCII characters)", text: $code)
                                .textInputAutocapitalization(.never).autocorrectionDisabled().textContentType(.password)
                            SecureField("Owner-issued STVIP1 encrypted payload", text: $payload)
                                .textInputAutocapitalization(.never).autocorrectionDisabled()
                            Text("Paste the owner's encrypted payload and its exact access code. Code-only unlock works only when the owner bundled a matching encrypted payload. A payload alone cannot be decrypted without its code.").font(.caption)
                            Button("Unlock private VIP feed") {
                                Task {
                                    await manager.unlock(code: code, payload: payload)
                                    clearInputs()
                                }
                            }.buttonStyle(.borderedProminent).disabled(manager.busy || code.count < 16 || code.utf8.count > 256 || payload.utf8.count > 32768)
                            Button("Restore saved VIP access") { Task { await manager.restoreIfNeeded(force: true) } }.disabled(manager.busy)
                        }
                        if manager.busy { ProgressView("Checking secure feed…") }
                        Text(manager.status).font(.caption).foregroundStyle(.secondary)
                        Button("Lock / Sign Out VIP", role: .destructive) { clearInputs(); manager.lock() }
                        Text("The code is never saved. Decrypted configuration is stored in device-only, unlocked-device Keychain storage, not Sources, backups or iCloud. VIP catalog data is memory-only; locking removes it from the Store. Previously downloaded apps and links cannot be recalled.").font(.caption)
                        Text("Tokens must be fine-grained, restricted to the intended repository, with Contents: read-only. Only the feed request receives Authorization. Private images and IPA assets that require authentication are not downloaded through the public image/download pipeline.").font(.caption)
                    }
                }
            }.padding(20)
        }
        .navigationTitle("OmniSource & VIP")
        .privacySensitive()
        .onDisappear(perform: clearInputs)
        .onChange(of: scenePhase) { phase in
            if phase != .active { clearInputs() }
            if phase == .active { manager.validateSession() }
        }
    }
    private func clearInputs() { code = ""; payload = "" }
}

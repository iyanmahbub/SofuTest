// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import NimbleViews

struct DeviceUDIDSheet: View {
    @StateObject private var enrollment = UDIDEnrollmentSession()
    @State private var pairedUDID: String?
    @AppStorage(ODAppleIDManager.manualUDIDKey) private var manualUDID = ""
    @State private var reviewingAuthority = false
    private var displayedUDID: String? { enrollment.udid ?? pairedUDID ?? (manualUDID.isEmpty ? nil : manualUDID) }
    var body: some View {
        Form {
            NBSection("Device identifier") {
                if let displayedUDID {
                    HStack {
                        Text(displayedUDID).font(.footnote.monospaced()).textSelection(.enabled)
                        Spacer()
                        Button {
                            UIPasteboard.general.string = displayedUDID
                            Toast.success("UDID copied")
                        } label: { Image(systemName: "doc.on.doc") }.accessibilityLabel("Copy UDID")
                    }
                } else { Text("No device identifier available.").foregroundStyle(.secondary) }
                NBInfoCaption(pairedUDID != nil ? "Read from your pairing record." : "Manually entered identifiers are not verified.", detail: "The identifier must match the device listed in your provisioning profile. A manually entered identifier is not verified device data.")
                DisclosureGroup("Enter Manually") {
                    TextField("Device UDID", text: $manualUDID)
                        .textInputAutocapitalization(.characters).autocorrectionDisabled()
                        .font(.footnote.monospaced())
                }
            }
            Section("Local Profile Request · Advanced") {
                NBInfoCaption("Review local certificate trust before continuing.", detail: "This optional Profile Service request asks iOS for its UDID. It is not an MDM enrollment. The local installer TLS authority must already be trusted; otherwise Safari / Settings will reject the connection. No TLS validation bypass is used.").font(.footnote)
                Text(enrollment.message).font(.footnote)
                Button("Install Local Installer Authority…") { reviewingAuthority = true }
                NBInfoCaption("Review local certificate trust before continuing.", detail: "Only if you understand and accept the trust change: review the locally generated authority profile, then enable trust in Settings → General → About → Certificate Trust Settings. This is a prerequisite, not the UDID request itself.").font(.caption)
                Button("Start Temporary Local Request") { enrollment.start() }
                if let url = enrollment.profileURL {
                    Link("Open Request in Safari", destination: url)
                    NBInfoCaption("Device identifiers must match your provisioning profile.", detail: "If this device suspends SufoStore while you are in Settings, the callback may fail. Return here and retry; do not send a UDID to a public collection site.").font(.caption)
                    Button("Stop Local Request", role: .destructive) { enrollment.stop() }
                }

            }
            Section {
                NBInfoCaption("Device identifiers must match your provisioning profile.", detail: "After completing the request, remove any leftover SufoStore UDID request profile in Settings → General → VPN & Device Management. This helper never copies your private key or pairing record to the shared widget container.").font(.footnote)
            }
        }
        .navigationTitle("Device UDID")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .principal) { Text("Device UDID").font(.headline).lineLimit(1).minimumScaleFactor(0.85) } }
        .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 16) }
        .alert("Review Certificate Trust", isPresented: $reviewingAuthority) {
            Button("Cancel", role: .cancel) {}
            Button("Review Profile") {
                do { try LocalCertificateProfileServer.open() }
                catch { enrollment.message = error.localizedDescription; DiagnosticLogManager.record(error, phase: "Local authority") }
            }
        } message: {
            Text("Trusting this local authority changes device security. Continue only if you understand and accept this change. Review the profile before enabling certificate trust in Settings.")
        }
        .onAppear {
            let file = URL.documentsDirectory.appendingPathComponent("pairingFile.plist")
            if let data = try? Data(contentsOf: file),
               let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
               let value = (plist["UDID"] ?? plist["UniqueDeviceID"]) as? String,
               UDIDEnrollmentSession.isUDID(value) { pairedUDID = value }
        }
        .onDisappear { enrollment.stop() }
    }
}

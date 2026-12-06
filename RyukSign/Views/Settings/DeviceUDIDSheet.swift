// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import NimbleViews

struct DeviceUDIDSheet: View {
    @StateObject private var enrollment = UDIDEnrollmentSession()
    @State private var pairedUDID: String?
    var body: some View {
        Form {
            Section("From Imported Pairing Record") {
                if let pairedUDID {
                    Text(pairedUDID).font(.footnote.monospaced()).textSelection(.enabled)
                    Button("Copy Pairing-Record UDID") { UIPasteboard.general.string = pairedUDID }
                } else { NBInfoCaption("No pairing-record UDID found.", detail: "No UDID found in the local pairing record. A manually entered identifier is not treated as verified device data.") }
            }
            Section("Local Profile Request · Advanced") {
                NBInfoCaption("Review local certificate trust before continuing.", detail: "This optional Profile Service request asks iOS for its UDID. It is not an MDM enrollment. The local installer TLS authority must already be trusted; otherwise Safari / Settings will reject the connection. No TLS validation bypass is used.").font(.footnote)
                Text(enrollment.message).font(.footnote)
                Button("Install Local Installer Authority…") {
                    do { try LocalCertificateProfileServer.open() }
                    catch { enrollment.message = error.localizedDescription }
                }
                NBInfoCaption("Review local certificate trust before continuing.", detail: "Only if you understand and accept the trust change: review the locally generated authority profile, then enable trust in Settings → General → About → Certificate Trust Settings. This is a prerequisite, not the UDID request itself.").font(.caption)
                Button("Start Temporary Local Request") { enrollment.start() }
                if let url = enrollment.profileURL {
                    Link("Open Request in Safari", destination: url)
                    NBInfoCaption("Device identifiers must match your provisioning profile.", detail: "If this device suspends SufoStore while you are in Settings, the callback may fail. Return here and retry; do not send a UDID to a public collection site.").font(.caption)
                    Button("Stop Local Request", role: .destructive) { enrollment.stop() }
                }
                if let value = enrollment.udid {
                    Text(value).font(.footnote.monospaced()).textSelection(.enabled)
                    Button("Copy Returned UDID") { UIPasteboard.general.string = value }
                }
            }
            Section {
                NBInfoCaption("Device identifiers must match your provisioning profile.", detail: "After completing the request, remove any leftover SufoStore UDID request profile in Settings → General → VPN & Device Management. This helper never copies your private key or pairing record to the shared widget container.").font(.footnote)
            }
        }
        .navigationTitle("Device UDID")
        .navigationBarTitleDisplayMode(.inline)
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

// SPDX-License-Identifier: GPL-3.0-or-later
// The unified CertificatesHubView already lives in Modular/HomeDashboardView.swift.
// Keep that implementation and its pair-membership review intact: this is an additive entry point.
import SwiftUI
import NimbleViews

extension CertificatesHubView {
    static func unifiedRoot() -> some View { CertificatesHubView() }
}


struct CertificateOCSPSection: View {
    @ObservedObject var certificate: CertificatePair
    @ObservedObject private var store = ODCertificateStatusStore.shared

    var body: some View {
        Section {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                let result = store.result(for: certificate)
                let fresh = result?.isFresh(at: context.date) == true
                VStack(alignment: .leading, spacing: 8) {
                    NBPillView(
                        title: fresh ? result?.title ?? "Unknown" : "Unknown · stale or unchecked",
                        icon: fresh ? result?.icon ?? "questionmark.circle" : "questionmark.circle",
                        color: fresh && result?.status == .revoked ? .red : fresh && result?.status == .valid ? .accentColor : .secondary,
                        index: 0, count: 1
                    )
                    if let result {
                        LabeledContent("Checked", value: result.checkedAt.formatted()).font(.caption)
                        if let next = result.nextUpdate { LabeledContent("Next update", value: next.formatted()).font(.caption) }
                        if let responder = result.responderURL.flatMap(URL.init(string:))?.host {
                            LabeledContent("Responder", value: responder).font(.caption)
                        }
                        if result.status == .revoked {
                            if let date = result.revokedAt { LabeledContent("Last reported revoked", value: date.formatted()).font(.caption) }
                            if let reason = result.reasonName { LabeledContent("Reason", value: reason).font(.caption) }
                        }
                        if let detail = result.detail { Text(detail).font(.footnote).foregroundStyle(.secondary) }
                    }
                }
            }
            Button {
                Task { await store.check(certificate) }
            } label: {
                HStack {
                    Label("Check with Apple OCSP", systemImage: "arrow.clockwise")
                    if store.isChecking(certificate) { Spacer(); ProgressView() }
                }
            }.disabled(store.isChecking(certificate))
        } header: { Text("Certificate Status") } footer: {
            Text("Only fresh, signature-verified OCSP evidence is shown as current. DNS filtering or network failure can prevent a check; Unknown does not mean Valid. No private key or p12 password is uploaded.")
        }
        .task(id: certificate.uuid) {
            let hours = UserDefaults.standard.integer(forKey: ODPrefs.ocspFrequencyHours)
            guard hours > 0 else { return }
            if store.result(for: certificate)?.isFresh(maximumAge: min(21_600, Double(hours) * 3600)) != true {
                await store.check(certificate)
            }
        }
    }
}

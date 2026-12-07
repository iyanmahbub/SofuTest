// SPDX-License-Identifier: GPL-3.0-or-later
// The unified CertificatesHubView already lives in Modular/HomeDashboardView.swift.
// Keep that implementation and its pair-membership review intact: this is an additive entry point.
import SwiftUI
import CoreData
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

struct SofuCertificateHealthSection: View {
    @FetchRequest(entity: CertificatePair.entity(), sortDescriptors: CertificatePair.sortDescriptors) private var pairs: FetchedResults<CertificatePair>
    @ObservedObject private var status = ODCertificateStatusStore.shared
    @AppStorage(Storage.selectedCertificateKey) private var selected = ""
    @State private var checking = false
    @State private var detail: CertificatePair?
    var body: some View {
        Section {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                let revoked = pairs.filter { status.result(for: $0)?.isFresh(at: context.date) == true && status.result(for: $0)?.status == .revoked }.count
                let expiring = pairs.filter { ($0.expiration ?? .distantFuture) <= context.date.addingTimeInterval(30 * 86400) }.count
                let active = pairs.filter { ($0.expiration ?? .distantPast) > context.date && status.result(for: $0)?.isFresh(at: context.date) == true && status.result(for: $0)?.status == .valid }.count
                Text("\(active) active · \(pairs.count) imported · \(expiring) expiring/expired · \(revoked) currently reported revoked").font(.subheadline)
                Text("Counts can overlap. Active requires fresh OCSP evidence; unchecked or stale is Unknown.").font(.caption).foregroundStyle(.secondary)
                ForEach(pairs, id: \.objectID) { pair in
                    Button { detail = pair } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(pair.nickname ?? "Certificate").foregroundStyle(.primary)
                            ViewThatFits(in: .horizontal) {
                                HStack { badges(pair, now: context.date) }
                                VStack(alignment: .leading) { badges(pair, now: context.date) }
                            }
                        }
                    }.buttonStyle(.plain)
                }
            }
            Button {
                checking = true
                Task { await status.checkAllIfNeeded(force: true); checking = false }
            } label: {
                HStack { Label("Check All OCSP", systemImage: "arrow.clockwise"); if checking { ProgressView() } }
            }.disabled(checking || pairs.isEmpty)
        } header: { Text("Certificate Health") } footer: {
            Text("Expiry uses stored profile metadata; open details for leaf-certificate expiry. OCSP runs on this device against certificate responders. No p12 or password is uploaded. DNS blocking may prevent verification.")
        }
        .sheet(item: $detail) { CertificatesInfoView(cert: $0) }
    }
    @ViewBuilder private func badges(_ pair: CertificatePair, now: Date) -> some View {
        let expiry = pair.expiration
        let days = expiry.map { Int(ceil($0.timeIntervalSince(now) / 86400)) }
        NBPillView(title: days.map { $0 <= 0 ? "Expired" : "\($0)d left" } ?? "Expiry unknown", icon: "clock",
                   color: expiry.map { $0 <= now ? .red : $0 < now.addingTimeInterval(30 * 86400) ? .orange : .accentColor } ?? .secondary, index: 0, count: 1)
        if selected == pair.uuid { Label("Default", systemImage: "checkmark.seal.fill").font(.caption).foregroundStyle(Color.accentColor) }
        let result = status.result(for: pair)
        Text(result?.isFresh(at: now) == true ? result?.title ?? "Unknown" : "OCSP unknown").font(.caption).foregroundStyle(.secondary)
    }
}

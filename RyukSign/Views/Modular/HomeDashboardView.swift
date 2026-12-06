// SPDX-License-Identifier: GPL-3.0-or-later
// Original cards inspired by VexSign/SayoSign/Quill; existing views remain intact.
import SwiftUI
import CoreData
import NimbleViews
import NimbleExtensions
import IDeviceSwift

struct SofuActiveIdentityCard: View {
    @FetchRequest(entity: CertificatePair.entity(), sortDescriptors: CertificatePair.sortDescriptors) private var certificates: FetchedResults<CertificatePair>
    @ObservedObject private var appleID = ODAppleIDManager.shared
    @ObservedObject private var status = ODCertificateStatusStore.shared
    @State private var preferencesRevision = 0
    @State private var switching = false
    private var selected: CertificatePair? {
        switch ODSignPipeline.shared.defaultIdentity {
        case .certificate(let cert): return cert
        case .appleID: return nil
        }
    }
    private var expiry: Date? { selected == nil ? appleID.certificate?.expiration : selected?.expiration }
    private var days: Int? { expiry.map { max(0, Int(ceil($0.timeIntervalSinceNow / 86400))) } }
    private var result: ODOCSPResult? { selected.flatMap { status.result(for: $0) } ?? (selected == nil ? status.results[ODCertificateStatusStore.appleIDKey] : nil) }
    private var fresh: Bool {
        guard let result else { return false }
        return result.signatureVerified && result.checkedAt <= Date() && Date().timeIntervalSince(result.checkedAt) < 21600 && (result.nextUpdate ?? result.checkedAt.addingTimeInterval(21600)) > Date()
    }
    var body: some View {
        Group {
            VStack(alignment: .leading, spacing: 12) {
                HStack { Label("Store signing identity", systemImage: "person.crop.circle.badge.checkmark").font(.headline); Spacer(); Button("Switch") { switching = true } }
                Text(selected.map { $0.nickname ?? "Imported .p12" } ?? (appleID.isSignedIn ? "\(appleID.account?.displayName ?? "Apple ID")" : "Choose a signing identity")).font(.title3.bold())
                if let days {
                    Text("\(days) days remaining · profile/certificate expiry")
                    ProgressView(value: min(Double(days), 365), total: selected == nil && appleID.account?.teamIsFree == true ? 7 : 365).tint(days < 3 ? .red : days < 8 ? .orange : .green)
                } else { Text("No expiry available").foregroundStyle(.secondary) }
                Label(fresh ? "OCSP · \(result?.title ?? "Unknown")" : "OCSP · Unknown / stale", systemImage: fresh ? (result?.icon ?? "questionmark.circle") : "questionmark.circle")
                    .foregroundStyle(fresh && result?.status == .valid ? Color.green : fresh && result?.status == .revoked ? Color.red : Color.secondary)
                if let result { Text("Last checked \(result.checkedAt.formatted())").font(.caption).foregroundStyle(.secondary) }
                Button("Check OCSP now") { Task { await status.checkAllIfNeeded(force: true) } }
                    .disabled(!status.checking.isEmpty)
                NBInfoCaption("Trust checks do not guarantee device eligibility.", detail: "Library signing can use a separately selected .p12. Expiry and OCSP do not establish device eligibility or profile matching.").font(.caption).foregroundStyle(.secondary)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in preferencesRevision &+= 1 }
        .sheet(isPresented: $switching) {
            NavigationStack {
                List {
                    Picker("Store identity", selection: Binding(
                        get: { ODPrefs.signingIdentityKind },
                        set: { UserDefaults.standard.set($0.rawValue, forKey: ODPrefs.signingIdentity) }
                    )) { ForEach(ODPrefs.SigningIdentityKind.allCases) { Text($0.title).tag($0) } }
                    ForEach(Array(certificates.enumerated()), id: \.element.objectID) { index, cert in
                        Button(cert.nickname ?? "Certificate") {
                            UserDefaults.standard.set(index, forKey: ODPrefs.defaultCertificate)
                            UserDefaults.standard.set(ODPrefs.SigningIdentityKind.certificate.rawValue, forKey: ODPrefs.signingIdentity)
                        }
                    }
                    NavigationLink("Manage .p12 identities") { CertificatesView() }
                    NavigationLink("Manage Apple ID accounts") { ODAppleIDView() }
                }.navigationTitle("Switch Identity")
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { switching = false } } }
            }
        }
    }
}

struct HomeDashboardView: View {
    @ObservedObject private var tunnel = LocalLoopbackTunnelManager.shared
    @ObservedObject private var guests = LiveContainerManager.shared
    @State private var importing = false
    @State private var route: SofuQuickImportRoute?
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    SofuGlassCard {
                        HStack(spacing: 12) {
                            NBIconBadge("checkmark.shield", tint: .indigo)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("SufoStore").font(.headline)
                                Text(tunnel.readiness.label).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                            }
                            Spacer()
                            NavigationLink { CertificatesHubView() } label: {
                                Image(systemName: "chevron.right").foregroundStyle(.secondary)
                            }.accessibilityLabel("Review signing status")
                        }
                    }
                    SofuExpiryRefreshCard()
                    SofuGlassCard {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Quick Actions").font(.headline)
                            Button { importing = true } label: {
                                Label { Text("Import Apps or Signing Files") } icon: { NBIconBadge("plus", tint: .blue) }
                            }.accessibilityLabel("Quick Import")
                            NavigationLink { AppleIDSetupWizard() } label: {
                                Label { Text("Set Up Apple ID") } icon: { NBIconBadge("person.crop.circle", tint: .indigo) }
                            }
                            NavigationLink { SelfBootstrapView() } label: {
                                Label { Text("Pair Device & Enable JIT") } icon: { NBIconBadge("bolt", tint: .orange) }
                            }
                            NavigationLink { SofuDocumentsBackupView() } label: {
                                Label { Text("Backup & Migration") } icon: { NBIconBadge("externaldrive", tint: .teal) }
                            }
                        }.frame(maxWidth: .infinity, alignment: .leading)
                    }
                    SofuGlassCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Label { Text("Container Shelf").font(.headline) } icon: { NBIconBadge("shippingbox", tint: .purple) }
                            if guests.pinnedApps.isEmpty {
                                NavigationLink("Choose & Pin Apps") { List { LiveContainerSectionView() } }
                            } else {
                                ForEach(Array(guests.pinnedApps.prefix(6))) { app in
                                    Button { AppHaptics.action(); guests.launch(app: app) } label: {
                                        Label { Text(app.displayName) } icon: { NBIconBadge("play.fill", tint: .purple) }
                                    }
                                }
                            }
                            if let error = guests.errorMessage { NBInfoCaption("Couldn’t open the app.", detail: error) }
                            NavigationLink("Manage Container Apps") { List { LiveContainerSectionView() } }
                        }.frame(maxWidth: .infinity, alignment: .leading)
                    }
                }.padding(20).safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 16) }
            }.background(Color(uiColor: .systemGroupedBackground))
                .navigationTitle("Home")
                .modifier(SofuAccountToolbar())
                .task { await tunnel.refresh() }
                .confirmationDialog("Quick Import", isPresented: $importing, titleVisibility: .visible) {
                    Button("Import .ipa from Files") {
                        DocumentPicker.open([.ipa, .tipa], multiple: true, folder: .apps) { urls in
                            for url in urls { DownloadManager.shared.startArchive(from: url, id: "FeatherManualDownload_\(UUID().uuidString)") }
                        }
                    }
                    Button("Import .p12 & .mobileprovision") { route = .certificates }
                    Button("Download IPA from URL / GitHub / Telegram") { route = .download }
                    Button("Add Repo / Scan QR") { route = .sources }
                }
                .sheet(item: $route) { item in
                    NavigationStack {
                        Group {
                            switch item {
                            case .certificates: CertificatesView()
                            case .download: SofuDownloadImportView()
                            case .sources: SourcesView()
                            }
                        }.toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { route = nil } } }
                    }
                }
        }
    }
}
private enum SofuQuickImportRoute: String, Identifiable { case certificates, download, sources; var id: String { rawValue } }

struct CertificatesHubView: View {
    @ObservedObject private var appleID = ODAppleIDManager.shared
    @State private var signingIn = false
    @State private var importingIdentity = false
    @FetchRequest(entity: CertificatePair.entity(), sortDescriptors: CertificatePair.sortDescriptors) private var pairs: FetchedResults<CertificatePair>
    var body: some View {
        NavigationStack {
            NBList("Certificates") {
                SofuCertificateHealthSection()
                NBSection("Guided setup", systemName: "list.number") {
                    NavigationLink("Set Up Apple ID") { AppleIDSetupWizard() }
                }
                CertificateReadinessSection(signingIn: $signingIn, importingIdentity: $importingIdentity)
                NBSection("Signing identity", systemName: "person.crop.circle.badge.checkmark") { SofuActiveIdentityCard() }
                SofuAccountCardsSection()
                NBSection("Installation route", systemName: "point.3.connected.trianglepath.dotted") {
                    let required = HybridTunnelPolicy.requiresTunnel(freeAccount: appleID.account?.teamIsFree, hasImportedCertificate: !pairs.isEmpty)
                    Label(required ? "Required for Free Apple ID" : "Optional · JIT Only", systemImage: "network.badge.shield.half.filled")
                    NBInfoCaption("Device installation needs a verified connection.", detail: "Certificate-based OTA installation does not require a loopback VPN. Free Apple ID device installation requires a working route and an authenticated pairing handshake.").font(.caption).foregroundStyle(.secondary)
                    NavigationLink("Pairing record · import & setup") { List { TunnelView() }.navigationTitle("Tunnel & Pairing") }
                }
                NBSection("Identity settings", systemName: "gearshape") {
                    NavigationLink("Apple ID · accounts & anisette failover") { ODAppleIDView() }
                    NavigationLink(".p12 certificates · profiles & feed importer") { CertificatesView() }
                    NBInfoCaption("Device installation needs a verified connection.", detail: "Use certificate details to review profile membership. No pair-match badge is asserted without cryptographic verification.").font(.caption).foregroundStyle(.secondary)
                }
                NBSection("Profile & device", systemName: "checkmark.shield") {
                    ForEach(pairs, id: \.objectID) { SofuPairMembershipRow(certificate: $0) }
                    NBInfoCaption("Review your signing identity before installation.", detail: "Membership compares the .p12 identity's DER certificate with the profile's certificate list. Profile signature, trust chain and device eligibility are not validated by this badge.").font(.caption)
                }
                NBSection("Network & trust", systemName: "network.badge.shield.half.filled") {
                    DNSProtectionBannerView()
                    NBInfoCaption("VPN status does not verify DNS protection.", detail: "A detected VPN interface is not proof of DNS filtering or protection against certificate revocation.").font(.caption)
                }
            }
            .sheet(isPresented: $signingIn) { ODAppleIDSignInView() }
            .sheet(isPresented: $importingIdentity) { CertificatesAddView() }
            .modifier(SofuAccountToolbar())
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { importingIdentity = true } label: { Image(systemName: "plus") }.accessibilityLabel("Import Certificate")
                }
            }
        }
    }
}

private struct SofuPairMembershipRow: View {
    @ObservedObject var certificate: CertificatePair
    @State private var result = "Not reviewed"
    @State private var busy = false
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(certificate.nickname ?? "Certificate").font(.headline)
            Text(result).font(.caption)
            Button("Review Pair & Device Membership") { Task { await review() } }.disabled(busy)
        }.task { await review() }
    }
    @MainActor
    private func review() async {
        guard !busy else { return }
        guard let p12 = Storage.shared.getFile(.certificate, from: certificate),
              let profile = Storage.shared.getFile(.provision, from: certificate) else {
            result = "Unknown · signing files missing"
            return
        }
        busy = true
        defer { busy = false }
        let password = certificate.password ?? ""
        result = await Task.detached { SofuCertificatePairReview.membership(p12: p12, profile: profile, password: password) }.value
        if let decoded = CertificateReader(profile).decoded {
            let membership = SofuCertificatePairReview.deviceMembership(allDevices: decoded.ProvisionsAllDevices, provisionedDevices: decoded.ProvisionedDevices, udid: ODAppleIDManager.shared.deviceUDID)
            switch membership {
            case true?: result += " · configured device listed"
            case false?: result += " · configured device NOT listed"
            case nil: result += " · device membership unknown"
            }
            if decoded.ExpirationDate <= Date() { result += " · profile expired" }
        }
    }
}

struct SofuAccountToolbar: ViewModifier {
    @Environment(\.sofuSettingsPresented) private var covering
    @State private var settings = false
    func body(content: Content) -> some View {
        content.toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button { settings = true } label: { SofuAccountAvatar() }
                    .accessibilityLabel("Settings")
            }
        }
        .sheet(isPresented: $settings) { SettingsView() }
        .onChange(of: settings) { covering.wrappedValue = $0 }
    }
}

struct SofuAccountAvatar: View {
    @State private var revision = 0
    @ObservedObject private var manager = ODAppleIDManager.shared
    private var initials: String {
        guard let account = manager.account else { return "" }
        let letters = [account.firstName, account.lastName].compactMap { $0.first }.map(String.init).joined()
        return letters.isEmpty ? String(account.appleID.prefix(2)).uppercased() : letters.uppercased()
    }
    private var photo: UIImage? {
        guard let account = manager.account,
              let data = UserDefaults.standard.data(forKey: "SufoStore.avatar." + account.appleID.lowercased()) else { return nil }
        return UIImage(data: data)
    }
    var body: some View {
        Group {
            if let photo { Image(uiImage: photo).resizable().scaledToFill() }
            else if manager.isSignedIn {
                Text(initials).font(.system(size: 13, weight: .semibold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(LinearGradient(colors: [.indigo, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
            } else { Image(systemName: "person.crop.circle").resizable().scaledToFit().foregroundStyle(.secondary) }
        }.frame(width: 32, height: 32).clipShape(Circle()).id(revision)
            .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in revision &+= 1 }
    }
}

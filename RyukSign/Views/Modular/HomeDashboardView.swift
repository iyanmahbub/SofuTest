// SPDX-License-Identifier: GPL-3.0-or-later
// Original cards inspired by VexSign/SayoSign/Quill; existing views remain intact.
import SwiftUI
import CoreData
import NimbleViews
import NimbleExtensions
import IDeviceSwift
import AltSourceKit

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
    @State private var searching = false
    @State private var guestsExpanded = false
    @ObservedObject private var catalog = ODCatalogStore.shared
    @ObservedObject private var sources = SourcesViewModel.shared
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Button { AppHaptics.action(); searching = true } label: {
                        HStack { Image(systemName: "magnifyingglass"); Text("Search sources & Library"); Spacer() }
                            .padding().background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                    }.accessibilityLabel("Global Search")
                    SofuHomeStatusCards()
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
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 130))], alignment: .leading, spacing: 16) {
                                NavigationLink { TweaksView() } label: { Label("Tweak Vault", systemImage: "wrench.and.screwdriver") }
                                NavigationLink { CertificatesHubView() } label: { Label("Certificates", systemImage: "checkmark.seal") }
                                NavigationLink { List { DNSProtectionBannerView() }.navigationTitle("NovaDNS") } label: { Label("NovaDNS", systemImage: "network") }
                                NavigationLink { SettingsView() } label: { Label("Settings", systemImage: "gearshape") }
                            }.buttonStyle(.bordered).simultaneousGesture(TapGesture().onEnded { AppHaptics.action() })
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
                    if guests.hasSavedFolder {
                    DisclosureGroup("LiveContainer Guests", isExpanded: $guestsExpanded) {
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
                    }
                    }
                    SofuGlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Featured from Your Sources").font(.headline)
                            ForEach(Array(catalog.catalog.featured.prefix(6))) { entry in
                                NavigationLink(entry.app.currentName) { ODAppPageView(entry: entry) }
                            }
                            if catalog.catalog.apps.isEmpty { Text("Add or refresh sources to discover apps.").font(.caption).foregroundStyle(.secondary) }
                            if !combinedNews.isEmpty {
                                Text("Source News").font(.headline)
                                SourceNewsView(news: combinedNews)
                            }
                            NavigationLink("Discover All Apps") { AppStoreDiscoverView() }
                        }.frame(maxWidth: .infinity, alignment: .leading)
                    }
                }.padding(20).frame(maxWidth: 1000).frame(maxWidth: .infinity).safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: 16) }
            }.background(Color(uiColor: .systemGroupedBackground))
                .navigationTitle("Home")
                .modifier(SofuAccountToolbar())
                .task {
                    await tunnel.refresh()
                    await catalog.load()
                    _ = await AppUpdateChecker.shared.checkNow()
                    await SelfUpdateManager.shared.checkOnLaunch()
                    guests.scanSavedFolder()
                }
                .refreshable {
                    await catalog.load(force: true)
                    _ = await AppUpdateChecker.shared.checkNow()
                    await ODCertificateStatusStore.shared.checkAllIfNeeded(force: true)
                    await SelfUpdateManager.shared.check()
                    guests.scanSavedFolder()
                }
                .sheet(isPresented: $searching) { GlobalSearchSheet() }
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
    private var combinedNews: [ASRepository.News] {
        guard UserDefaults.standard.object(forKey: "RyukSign.sourcesCombinedNews") as? Bool ?? true else { return [] }
        var seen = Set<String>()
        return Array(sources.sources.values.flatMap { $0.news ?? [] }.filter { seen.insert($0.id).inserted }
            .sorted { ($0.date?.date ?? .distantPast) > ($1.date?.date ?? .distantPast) }.prefix(10).reversed())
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
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Settings")
                    .accessibilityIdentifier("Settings")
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
        // Refresh image data without recreating the toolbar/accessibility subtree.
        let _ = revision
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
        }.frame(width: 32, height: 32).clipShape(Circle())
            .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in revision &+= 1 }
    }
}

private struct SofuHomeStatusCards: View {
    @ObservedObject private var updates = AppUpdateChecker.shared
    @ObservedObject private var selfUpdate = SelfUpdateManager.shared
    @ObservedObject private var ledger = InstallLedger.shared
    @FetchRequest(entity: Signed.entity(), sortDescriptors: [NSSortDescriptor(keyPath: \Signed.date, ascending: false)]) private var signed: FetchedResults<Signed>
    @State private var updateAll = false
    @State private var pasted: URL?
    @State private var dismissedPaste: String?
    @State private var pasteError: String?
    @State private var confirm = false
    var body: some View {
        SofuGlassCard {
            VStack(alignment: .leading, spacing: 12) {
                NavigationLink { CertificatesHubView() } label: {
                    Label("Certificate Health & OCSP", systemImage: "checkmark.shield")
                }
                NavigationLink { CertificatesHubView() } label: {
                    TimelineView(.periodic(from: .now, by: 60)) { _ in SofuHomeIdentityPill() }
                }.buttonStyle(.plain)
                HStack {
                    NavigationLink { StorageView() } label: { Label("Safe Storage Cleanup", systemImage: "externaldrive") }
                    Spacer()
                    NavigationLink { SofuOriginalIPAsView() } label: { Text("Retained IPAs").font(.caption) }
                }
                NBPillView(title: storageLabel, icon: "externaldrive", color: .secondary, index: 0, count: 1)
                NavigationLink { List { DNSProtectionBannerView() }.navigationTitle("Network Protection") } label: {
                    Label("NovaDNS · protection not verified", systemImage: "network.badge.shield.half.filled").font(.caption)
                }
                if let release = selfUpdate.available {
                    NavigationLink { UpdatesSettingsView() } label: {
                        Label("SufoStore \(release.version) available · Review Update", systemImage: "arrow.down.app")
                    }
                }
                HStack {
                    Text("Paste to check for an IPA link").font(.caption)
                    PasteButton(payloadType: String.self) { values in
                        guard AppLockManager.shared.isUnlocked, let raw = values.first,
                              let c = URLComponents(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
                              ["https", "http"].contains(c.scheme?.lowercased() ?? ""), c.host != nil,
                              c.user == nil, c.password == nil, let url = c.url, url.pathExtension.lowercased() == "ipa" else {
                            pasteError = "Clipboard does not contain a valid HTTP(S) IPA link."; return
                        }
                        pasted = url; pasteError = nil
                    }
                }
                if let pasted, pasted.absoluteString != dismissedPaste {
                    HStack {
                        Button("Import copied IPA from \(pasted.host ?? "host")") { confirm = true }
                        Button("Dismiss", systemImage: "xmark") { dismissedPaste = pasted.absoluteString }
                    }
                }
                if let pasteError { Text(pasteError).font(.caption).foregroundStyle(.secondary) }
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
        .confirmationDialog("Download this IPA?", isPresented: $confirm, titleVisibility: .visible) {
            Button("Download & Import") {
                if AppLockManager.shared.isUnlocked, let pasted { _ = DownloadManager.shared.startDownload(from: pasted); dismissedPaste = pasted.absoluteString }
            }
        } message: { Text(pasted?.absoluteString ?? "") }
        SofuGlassCard {
            VStack(alignment: .leading, spacing: 12) {
                TimelineView(.periodic(from: .now, by: 60)) { context in
                    let expiring = signed.filter { app in
                        guard let expiry = app.certificate?.expiration else { return false }
                        return expiry > context.date && expiry < context.date.addingTimeInterval(48 * 3600)
                    }
                    if !expiring.isEmpty {
                        NavigationLink { LibraryView() } label: { Label("\(expiring.count) signed apps expire within 48h", systemImage: "clock.badge.exclamationmark") }
                        Text("Imported-identity profile expiry; account-owned profiles appear in the account card below.").font(.caption).foregroundStyle(.secondary)
                    }
                }
                HStack {
                    Text("Pending Updates · \(updates.updates.count)").font(.headline)
                    Spacer()
                    Button("Update All") { AppHaptics.action(); updateAll = true }.disabled(updates.updates.isEmpty)
                }
                ForEach(Array(updates.updates.prefix(5))) { update in
                    NavigationLink { LibraryView() } label: { LabeledContent(update.name, value: update.best.version) }
                }
                Text("Recently Updated").font(.headline)
                let completed = ledger.entries.filter { $0.status == .completed && $0.baselineVersion != nil && $0.expectedBuild != nil && $0.expectedTeam != nil }.sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
                if completed.isEmpty { Text("No confirmed update history yet.").font(.caption).foregroundStyle(.secondary) }
                ForEach(Array(completed.prefix(5))) { entry in
                    LabeledContent(entry.appName, value: entry.version).font(.subheadline)
                }
                Text("Only device-confirmed installation ledger entries are shown; imports/signing alone are not updates.").font(.caption).foregroundStyle(.secondary)
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
        .sheet(isPresented: $updateAll) { UpdateAllView(updates: updates.updates, sort: .name, ascending: true) }
    }
    private var storageLabel: String {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        guard let bytes = try? url.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]).volumeAvailableCapacityForImportantUsage else { return "Available storage unknown" }
        return ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file) + " available · cleanup always requires review"
    }
}

private struct SofuHomeIdentityPill: View {
    @ObservedObject private var status = ODCertificateStatusStore.shared
    var body: some View {
        let certificate = Storage.shared.selectedCertificate
        let result = certificate.flatMap { status.result(for: $0) }
        let fresh = result?.isFresh() == true
        NBPillView(title: fresh ? result?.title ?? "Unknown" : "OCSP unknown / stale", icon: "checkmark.shield",
                   color: fresh && result?.status == .revoked ? .red : fresh && result?.status == .valid ? .accentColor : .secondary, index: 0, count: 1)
        Text("Library default identity; Store identity may differ.").font(.caption).foregroundStyle(.secondary)
    }
}

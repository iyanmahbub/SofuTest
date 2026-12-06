// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import Network
import NimbleViews

struct SofuToolsHubView: View {
    @State private var search = false
    var body: some View {
        List {
            Section("Workspace") {
                NavigationLink { SofuTabCustomizationView() } label: { Label { Text("Customize Tabs") } icon: { NBIconBadge("slider.horizontal.3") } }
                Button { search = true } label: { Label { Text("Search All Sources & Library") } icon: { NBIconBadge("magnifyingglass") } }
                NavigationLink { AppStoreDiscoverView(initialSection: .games) } label: { Label { Text("Games & Apps") } icon: { NBIconBadge("gamecontroller") } }
                NavigationLink { SourcesView() } label: { Label { Text("Sources") } icon: { NBIconBadge("globe") } }
                NavigationLink { SofuUpdatesHubView() } label: { Label { Text("Updates") } icon: { NBIconBadge("arrow.down.circle") } }
                NavigationLink { SofuDownloadsView() } label: { Label { Text("Downloads") } icon: { NBIconBadge("arrow.down.to.line") } }
            }
            Section("Files & Runtime") {
                NavigationLink { InAppFileManagerView() } label: { Label { Text("Files & Inspectors") } icon: { NBIconBadge("folder") } }
                NavigationLink { WebManagerView() } label: { Label { Text("Browser / WebDAV Transfer") } icon: { NBIconBadge("wifi") } }
                NavigationLink { TweakLibraryList().navigationTitle("Tweak Vault") } label: { Label { Text("Tweak Vault") } icon: { NBIconBadge("wrench.and.screwdriver") } }
                NavigationLink { List { LiveContainerSectionView() }.navigationTitle("Container") } label: { Label { Text("Container Guest Library") } icon: { NBIconBadge("shippingbox") } }
            }
            Section("Local utilities") {
                NavigationLink("IPA Bundle Explorer") { IPAExplorerView() }
                NavigationLink("1–20 Multi-Clone Wizard") { SofuCloneLibraryView() }
                NavigationLink("Retained Original IPAs") { SofuOriginalIPAsView() }
                NavigationLink("Private IPA Vault") { HiddenAppsVaultView() }
                NavigationLink("Documents snapshots & native backup") { SofuDocumentsBackupView() }
            }
            Section("Catalog & identity engines") {
                NavigationLink("Multi-anisette server selection / failover") { ODAppleIDView() }
                NavigationLink("Public Telegram IPA link discovery") { SofuTelegramCatalogView() }
                NavigationLink("Cellular refresh policy") { SofuRefreshPolicyView() }
                NavigationLink("On-device pairing / external tools") { SelfBootstrapView() }
            }
            Section("Security & capability boundaries") {
                Text("The archive explorer exposes files and Info.plist metadata, not a malware verdict or a complete tracker/Mach-O entitlement audit. No App Store IPA purchase/download engine or native JIT provider is included in this modular layer.")
                NavigationLink("Credits & implementation status") { SofuIntegrationNotesView() }
                NavigationLink("Existing deep utilities") { SettingsView() }
            }
        }.navigationTitle("Tools")
            .sheet(isPresented: $search) { GlobalSearchSheet() }
    }
}

@MainActor
final class SofuRefreshPolicy: ObservableObject {
    static let shared = SofuRefreshPolicy()
    @Published var allowsCellular = AltLoadRefreshEngine.shared.allowMobileDataRefresh {
        didSet { AltLoadRefreshEngine.shared.allowMobileDataRefresh = allowsCellular }
    }
    @Published private(set) var cellular = false
    @Published private(set) var connected = false
    @Published private(set) var busy = false
    @Published private(set) var message = "Checks certificate status and sources only; does not renew installed apps."
    private let monitor = NWPathMonitor()
    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.cellular = path.usesInterfaceType(.cellular)
                self?.connected = path.status == .satisfied
            }
        }
        monitor.start(queue: DispatchQueue(label: "SofuTest.modular.refreshPath"))
    }
    func refreshMetadata() async {
        guard !busy else { return }
        guard connected else { message = "No usable network path is available."; return }
        guard !cellular || allowsCellular else { message = "Cellular metadata refresh is disabled. Join Wi-Fi or enable the policy."; return }
        busy = true; defer { busy = false }
        await ODCertificateStatusStore.shared.checkAllIfNeeded(force: true)
        await ODCatalogStore.shared.load(force: true)
        message = "Metadata check finished. Inspect individual OCSP/source results for failures. No app was re-signed, installed or renewed."
    }
}

struct SofuRefreshPolicyView: View {
    @ObservedObject private var policy = SofuRefreshPolicy.shared
    var body: some View {
        Form {
            Section {
                Toggle("Refresh Over Mobile Data (Cellular)", isOn: $policy.allowsCellular)
                Text("This shares the existing refresh preference. The new metadata-check action honors the current observed path before starting. Other pre-existing download/signing flows keep their own policies; this is not a global cellular firewall.").font(.footnote)
                LabeledContent("Observed path", value: policy.connected ? (policy.cellular ? "Cellular" : "Wi-Fi / other") : "Offline")
                Button("Check certificate & source metadata") { Task { await policy.refreshMetadata() } }.disabled(policy.busy)
                if policy.busy { ProgressView() }
                Text(policy.message).font(.caption)
            }
            SofuAccountCardsSection()
            Section("Loopback Connection Guidance") {
                Text("For compatible native pairing flows, connect LocalDevVPN and use a device-specific pairing record. If that tool's documentation calls for an Airplane Mode handshake, follow it there; enabling Airplane Mode disconnects cellular unless it is re-enabled. This app does not silently toggle radios or bypass trust.")
                Text("Writing a profile into an exported app directory is not proof of 0 MB renewal of an installed app. No such guarantee is made here.")
            }
        }.navigationTitle("Refresh Policy")
    }
}

struct SofuIntegrationNotesView: View {
    private let references: [(String, String)] = [
        ("VexSign · theme & utility design reference (GPL-3.0)", "raynmahbub/VexSign"),
        ("FeatherPlus · backup reference", "TomerGamerTV/FeatherPlus"),
        ("Feather · original foundation", "claration/feather"),
        ("SideStore anisette server directory", "SideStore/anisette-servers"),
        ("Anisette V3 server", "Dadoum/anisette-v3-server"),
        ("TeleStore · public channel reference (MIT)", "yazdipour/TeleStore"),
        ("StikJIT · reference only (MPL-2.0)", "StikDebug/StikJIT"),
        ("AppInspect · reference only", "iCrazeiOS/AppInspect"),
        ("IPA extract info · reference only", "nowsecure/ipa-extract-info"),
        ("ipatool · reference only", "majd/ipatool"),
        ("AltLoad", "mirazbakis/AltLoad"), ("Odysseus", "mirazbakis/Odysseus"),
        ("BatSign", "8yy/BatSign"), ("SignOs", "ihateios/SignOs"),
        ("Quill", "NuzProjects/Quill"), ("SayoSign", "murk-sus/SayoSign"),
        ("BariStore", "barismd/BariStore"), ("SideInstaller", "FrizzleM/SideInstaller"),
        ("Ksign", "Nyasami/Ksign"), ("RyukSign · faroukbmiled", "faroukbmiled/RyukSign")
    ]
    var body: some View {
        List {
            Section("Implementation notes") {
                Text("This is an independent additive implementation, not a wholesale upstream port. No external source or icon asset was copied into this module. Existing GPL-3.0 and SideSign AGPL-3.0 credits and licenses remain unchanged.")
                Text("Real-device validation remains required. System materials are used rather than private Liquid Glass APIs. No fabricated live slot count, DNS protection guarantee, zero-byte renewal, certificate/profile match badge, universal JIT, cross-signer archive compatibility, App Store IPA downloader, or global trending metrics are claimed.")
                Text("The original navigation and every legacy settings/signing action remain reachable. Private vault copies do not hide originals from Library. Control Center opens the workspace; signing still requires native review.")
            }
            Section("Upstream references & credits") {
                ForEach(references, id: \.1) { title, slug in
                    if let url = URL(string: "https://github.com/\(slug)") { Link(title, destination: url) }
                }
            }
        }.navigationTitle("Credits & Capabilities")
    }
}

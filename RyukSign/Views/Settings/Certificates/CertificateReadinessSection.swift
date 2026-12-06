import SwiftUI
import NimbleViews
import IDeviceSwift

struct CertificateReadinessSection: View {
    @Binding var signingIn: Bool
    @Binding var importingIdentity: Bool
    @ObservedObject private var appleID = ODAppleIDManager.shared
    @FetchRequest(entity: CertificatePair.entity(), sortDescriptors: CertificatePair.sortDescriptors) private var pairs: FetchedResults<CertificatePair>
    @State private var customURL = ""
    @ObservedObject private var anisette = ODAnisetteServers.shared
    @ObservedObject private var tunnel = LocalLoopbackTunnelManager.shared
    @AppStorage(ODAnisetteServers.choiceKey) private var choice = ODAnisetteServers.automatic

    var body: some View {
        NBSection("Before you sign", systemName: "checklist") {
            HStack {
                NBPillView(title: anisette.checkingHealth ? "Checking anisette" : anisetteAvailable ? "Anisette available" : "Anisette not verified",
                           icon: "server.rack", color: anisetteAvailable ? .green : .secondary, index: 0, count: 2)
                NBPillView(title: tunnel.checkingRoute ? "Checking route" : "Device route",
                           icon: "network", color: tunnel.readiness == .readyForHandshake ? .green : .secondary, index: 1, count: 2)
            }
            Picker("Anisette server", selection: $choice) {
                Text("Automatic · failover").tag(ODAnisetteServers.automatic)
                ForEach(anisette.servers) { Text(anisette.name(for: $0.address)).tag($0.address) }
                if choice != ODAnisetteServers.automatic, !anisette.servers.contains(where: { $0.address == choice }) {
                    Text(anisette.name(for: choice)).tag(choice)
                }
            }.pickerStyle(.menu)
            HStack {
                TextField("Custom HTTPS anisette URL", text: $customURL)
                    .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                Button("Use") { choice = customURL; Task { await anisette.checkHealth() } }
                    .disabled(!ODAnisetteServers.isValidEndpoint(customURL))
            }
            Button("Check Server Health", systemImage: "arrow.clockwise") {
                Task { await anisette.checkHealth() }
            }.disabled(anisette.checkingHealth)
            Label(HybridTunnelPolicy.requiresTunnel(freeAccount: appleID.account?.teamIsFree, hasImportedCertificate: !pairs.isEmpty)
                ? "Required · Free Apple ID" : "Optional · JIT Only", systemImage: "network.badge.shield.half.filled")
            Text(tunnel.readiness.label).font(.caption).foregroundStyle(.secondary)
            HStack {
                Button("Connect", systemImage: "network") {
                    Task { await tunnel.connect(); await tunnel.checkDeviceRoute() }
                }.disabled(tunnel.busy || tunnel.checkingRoute)
                Spacer()
                Button("Import Pairing", systemImage: "square.and.arrow.down") {
                    DocumentPicker.open([.xmlPropertyList, .plist, .mobiledevicepairing], folder: .pairing) { urls in
                        guard let url = urls.first else { return }
                        FR.movePairing(url)
                        Task { await tunnel.checkDeviceRoute() }
                    }
                }
            }.buttonStyle(.borderless)
            Button("Sign in with Apple ID", systemImage: "person.crop.circle") { signingIn = true }
            Button("Import .p12 & .mobileprovision", systemImage: "doc.badge.plus") { importingIdentity = true }
            NavigationLink("Server & pairing options") {
                NBList("Connection options") {
                    AnisetteHealthSection()
                    LocalTunnelModeCard()
                    NavigationLink("Pair this device") { NBList("Pairing") { TunnelView() } }
                }
            }
        } footer: {
            NBInfoCaption("Device installation needs a verified connection.", detail: "Socket reachability is not authenticated pairing. A valid imported certificate can use OTA without a VPN; free Apple ID device installation needs a working tunnel and pairing handshake.")
        }
        .task {
            await tunnel.checkDeviceRoute()
            if anisette.checkedAt == nil { await anisette.checkHealth() }
        }
    }

    private var anisetteAvailable: Bool {
        if choice == ODAnisetteServers.automatic { return anisette.health.values.contains(true) }
        return anisette.health[choice] == true
    }
}

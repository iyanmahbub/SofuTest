import SwiftUI
import NimbleViews

struct AppleIDSetupWizard: View {
    @ObservedObject private var account = ODAppleIDManager.shared
    @ObservedObject private var servers = ODAnisetteServers.shared
    @ObservedObject private var tunnel = LocalLoopbackTunnelManager.shared
    @State private var step = 0
    @State private var signingIn = false
    @State private var importing = false

    private let titles = ["Anisette v3", "Device connection", "Apple ID", "Active accounts"]
    var body: some View {
        NBList("Apple ID Setup") {
            NBSection("Step \(step + 1) of 4") {
                Label(titles[step], systemImage: ["server.rack", "network", "person.crop.circle", "checkmark.shield"][step])
                    .font(.headline)
                ProgressView(value: Double(step + 1), total: 4)
            }
            switch step {
            case 0:
                AnisetteHealthSection()
                NBSection("Verification") {
                    Button("Verify Server") { Task { await servers.checkHealth() } }.disabled(servers.checkingHealth)
                    Label(serverReady ? "Ready" : "Not verified", systemImage: serverReady ? "checkmark.circle.fill" : "questionmark.circle")
                    Button("Continue") { step = 1 }.disabled(!serverReady)
                }
            case 1:
                NBSection("Pair this device", systemName: "iphone.and.arrow.forward") {
                    Text(pairingGuidance).font(.subheadline)
                    Text(tunnel.readiness.label).font(.caption).foregroundStyle(.secondary)
                    Button("Connect Tunnel") { Task { await tunnel.connect(); await tunnel.checkDeviceRoute() } }
                        .disabled(tunnel.busy)
                    NavigationLink {
                        if #available(iOS 27.0, *) { SelfBootstrapView() }
                        else { List { TunnelView() }.navigationTitle("Import Pairing Record") }
                    } label: {
                        Label(ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 27 ? "Start On-Device Pairing" : "Import Pairing Record", systemImage: "link")
                    }
                    Button("Import .p12 Certificate") { importing = true }
                    Text("Apple login can continue before pairing. Device installation needs a verified connection.")
                        .font(.caption).foregroundStyle(.secondary)
                    Button("Continue to Sign In") { step = 2 }
                }
            case 2:
                NBSection("Apple ID", systemName: "person.crop.circle") {
                    Button("Sign in with Apple ID") { signingIn = true }
                    if account.isSignedIn { Button("Continue") { step = 3 } }
                    Text("Apple authentication and two-factor verification use the existing secure sign-in flow.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            default:
                SofuAccountCardsSection()
            }
            if step > 0 { Button("Previous Step") { step -= 1 } }
        }
        .sheet(isPresented: $signingIn) { ODAppleIDSignInView() }
        .sheet(isPresented: $importing) { CertificatesAddView() }
        .onChange(of: account.isSignedIn) { if $0 { step = 3 } }
        .task { if servers.checkedAt == nil { await servers.checkHealth() }; await tunnel.checkDeviceRoute() }
    }

    private var serverReady: Bool {
        let choice = servers.choice
        return choice == ODAnisetteServers.automatic ? servers.health.values.contains(true) : servers.health[choice] == true
    }
    private var pairingGuidance: String {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        if version.majorVersion >= 27 { return "Start the on-device pairing helper, then approve its code in Settings. Availability depends on the device and pairing service." }
        if version.majorVersion > 17 || (version.majorVersion == 17 && version.minorVersion >= 4) {
            return "Import a compatible remote pairing record and connect the local development tunnel before device installation."
        }
        return "Import your .mobiledevicepairing record, then connect the device tunnel."
    }
}

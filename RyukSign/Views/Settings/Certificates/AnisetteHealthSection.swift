import SwiftUI
import NimbleViews

struct AnisetteHealthSection: View {
    @ObservedObject private var servers = ODAnisetteServers.shared
    @AppStorage(ODAnisetteServers.choiceKey) private var choice = ODAnisetteServers.automatic
    @State private var customURL = ""
    @State private var invalidURL = false

    var body: some View {
        NBSection("Anisette v3", systemName: "server.rack") {
            Picker("Server", selection: $choice) {
                Text("Automatic · failover").tag(ODAnisetteServers.automatic)
                ForEach(servers.servers) { server in
                    Text(servers.name(for: server.address)).tag(server.address)
                }
                if choice != ODAnisetteServers.automatic, !servers.servers.contains(where: { $0.address == choice }) {
                    Text(choice).tag(choice)
                }
            }.pickerStyle(.menu)
            HStack {
                Image(systemName: healthSymbol).foregroundStyle(healthColor)
                Text(healthLabel).font(.subheadline)
            }
            if let checked = servers.checkedAt {
                Text("Last checked \(checked.formatted(date: .omitted, time: .shortened))").font(.caption).foregroundStyle(.secondary)
            }
            TextField("Custom HTTPS server", text: $customURL)
                .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
            Button("Use Custom Server") {
                let address = customURL.trimmingCharacters(in: .whitespacesAndNewlines)
                invalidURL = !ODAnisetteServers.isValidEndpoint(address)
                if !invalidURL {
                    choice = address
                    Task { await servers.checkHealth() }
                }
            }.disabled(customURL.isEmpty)
            if invalidURL { Text("Use HTTPS without credentials, query parameters or fragments.").font(.caption).foregroundStyle(.red) }
            Button("Check Anisette Health", systemImage: "arrow.clockwise") {
                Task { await servers.checkHealth() }
            }.disabled(servers.checkingHealth)
        } footer: {
            NBInfoCaption("Saved sessions stay in this device’s Keychain.", detail: "Health checks verify client-info responses, not Apple authentication. Saved sessions and signing keys stay in this device’s Keychain; new authentication and profile renewal still require Apple services.")
        }
        .task { if servers.checkedAt == nil { await servers.checkHealth() } }
    }

    private var selectedHealth: Bool? {
        choice == ODAnisetteServers.automatic ? (servers.health.isEmpty ? nil : servers.health.values.contains(true)) : servers.health[choice]
    }
    private var healthLabel: String {
        if servers.checkingHealth { return "Checking servers…" }
        switch selectedHealth {
        case true?: return "Available"
        case false?: return "Unavailable · retry or choose another server"
        case nil: return "Not checked"
        }
    }
    private var healthSymbol: String { selectedHealth == true ? "checkmark.circle.fill" : "network" }
    private var healthColor: Color { selectedHealth == true ? .green : .secondary }
}

/// Existing consumers remain authoritative: these controls only expose their local policy keys.
struct SofuNetworkTrustSettingsView: View {
    @AppStorage(ODPrefs.ocspFrequencyHours) private var frequency = 24
    @AppStorage(ODPrefs.ocspNotifyOnChange) private var notify = true
    @State private var checking = false
    var body: some View {
        NBList("Network & Certificate Policy") {
            Section("NovaDNS") { DNSProtectionBannerView() }
            AnisetteHealthSection()
            Section {
                Picker("OCSP Check Frequency", selection: $frequency) {
                    Text("Manual Only").tag(0)
                    Text("Every Hour").tag(1)
                    Text("Every 6 Hours").tag(6)
                    Text("Daily").tag(24)
                }
                Picker("Revoked Certificate Policy", selection: Binding(get: { ODRevocationPolicy.current }, set: { ODRevocationPolicy.current = $0 })) {
                    ForEach(ODRevocationPolicy.allCases) { Text($0.rawValue).tag($0) }
                }
                Toggle("Notify on Verified Status Change", isOn: $notify)
                Button("Check Certificate OCSP Now", systemImage: "arrow.clockwise") {
                    checking = true
                    Task { await ODCertificateStatusStore.shared.checkAllIfNeeded(force: true); checking = false }
                }.disabled(checking)
                if checking { ProgressView("Checking certificates…") }
            } header: { Text("Local Apple OCSP") } footer: {
                Text("Controls checks when the app is allowed to run, not a guaranteed background timer. Signed OCSP responses are verified locally. Network failures remain Unknown; DNS filtering cannot restore a revoked identity. Notification delivery depends on system permission.")
            }
        }
    }
}

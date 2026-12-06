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

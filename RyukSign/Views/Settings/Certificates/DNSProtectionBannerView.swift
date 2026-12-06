// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import Network

@MainActor
final class DNSProtectionMonitor: ObservableObject {
    static let shared = DNSProtectionMonitor()
    @Published private(set) var isVPNActive = false
    @Published private(set) var interfaceSummary = "Checking connection"
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.sofutest.dnsmonitor")

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let other = path.usesInterfaceType(.other)
            let summary = path.status != .satisfied ? "No network route" : other ? "Other interface in use" : "Direct network route"
            Task { @MainActor [weak self] in
                self?.isVPNActive = other
                self?.interfaceSummary = summary
            }
        }
        monitor.start(queue: queue)
    }
}

struct DNSProtectionBannerView: View {
    @ObservedObject private var monitor = DNSProtectionMonitor.shared
    @ObservedObject private var requestStatus = NovaDNSRequestStatus.shared
    @State private var showsConfiguration = false
    @State private var endpointID = NovaDNSDynamic.customEndpointID
    @State private var profileURL: URL?
    @State private var profileError: String?
    @AppStorage(NovaDNSDynamic.enabledKey) private var enabled = false

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "network").foregroundStyle(Color.accentColor)
            VStack(alignment: .leading, spacing: 2) {
                Text("Dynamic DNS").font(.subheadline.weight(.medium))
                Text("DNS profile status not verified").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button("Configure") { showsConfiguration = true }
                .buttonStyle(.bordered).controlSize(.small)
        }
        .padding(.vertical, 4)
        .sheet(isPresented: $showsConfiguration, onDismiss: discardExport) {
            NavigationStack {
                Form {
                    Section {
                        Toggle("Use Dynamic DNS Requests", isOn: $enabled)
                        TextField("Endpoint ID", text: $endpointID)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                        LabeledContent("Resolver", value: resolverDescription)
                            .font(.caption).textSelection(.enabled)
                    } header: { Text("Dynamic DNS") } footer: {
                        Text("Enabling this allows a third-party NovaDNS PPQ request before server installs. It does not install or activate a DNS profile. An installed profile routes DNS lookups to the configured provider. The request provider receives your IP address; no signing certificate, password or app data is sent.")
                    }
                    Section("Profile") {
                        Button("Prepare DNS Profile", systemImage: "doc.badge.gearshape") { prepareProfile() }
                            .disabled((try? NovaDNSDynamic.resolverURL(endpointID: endpointID)) == nil)
                        if let profileURL {
                            ShareLink(item: profileURL) { Label("Share DNS Profile", systemImage: "square.and.arrow.up") }
                        }
                        if let profileError { Text(profileError).font(.caption).foregroundStyle(.secondary) }
                        Text("Share or save the profile, then review and install it in iOS Settings → General → VPN & Device Management. Sharing a file is not installation confirmation.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Section("Connection & Provider") {
                        LabeledContent("Network route", value: monitor.interfaceSummary)
                        Label("DNS profile status not verified", systemImage: "questionmark.circle")
                            .foregroundStyle(.secondary)
                        Button {
                            Task { await requestStatus.refresh() }
                        } label: {
                            HStack {
                                Label("Request Provider Refresh", systemImage: "arrow.clockwise")
                                if requestStatus.isRefreshing { Spacer(); ProgressView() }
                            }
                        }.disabled(!enabled || requestStatus.isRefreshing)
                        if let error = requestStatus.error {
                            Text(error).font(.caption).foregroundStyle(.secondary)
                        } else if let date = requestStatus.acknowledgedAt {
                            LabeledContent("HTTP request acknowledged", value: date.formatted())
                                .font(.caption)
                        }
                        Text("A provider HTTP response or a tunnel interface does not prove DNS filtering, certificate validity or protection from revocation.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Section("Certificate & Network Guidance") {
                        Text("DNS cannot restore a revoked certificate. Use a valid signing identity and check its OCSP evidence. DNS filtering can prevent OCSP checks and affect Apple updates, activation or enrollment.")
                            .font(.footnote).foregroundStyle(.secondary)
                        DisclosureGroup("Domains to review with your DNS provider") {
                            ForEach(NovaDNSDynamic.blockedAppleDomains, id: \.self) { domain in
                                Text(domain).font(.caption.monospaced()).textSelection(.enabled)
                            }
                            Text("This reference list is not a live resolver test or a rule embedded in this profile.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
                .navigationTitle("Dynamic DNS")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            guard (try? NovaDNSDynamic.resolverURL(endpointID: endpointID)) != nil else {
                                profileError = "Enter a valid endpoint ID before saving."
                                return
                            }
                            NovaDNSDynamic.customEndpointID = endpointID.trimmingCharacters(in: .whitespacesAndNewlines)
                            showsConfiguration = false
                        }
                    }
                }
                .onChange(of: endpointID) { _ in discardExport() }
            }
        }
    }

    private var resolverDescription: String {
        (try? NovaDNSDynamic.resolverURL(endpointID: endpointID).absoluteString) ?? "Invalid endpoint ID"
    }

    private func prepareProfile() {
        discardExport()
        profileURL = NovaDNSDynamic.exportMobileConfig(endpointID: endpointID)
        if profileURL == nil { profileError = "The DNS profile could not be prepared. Check the endpoint ID and available storage." }
    }

    private func discardExport() {
        if let profileURL { try? FileManager.default.removeItem(at: profileURL) }
        profileURL = nil
        profileError = nil
    }
}

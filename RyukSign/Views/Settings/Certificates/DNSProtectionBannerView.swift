//
//  DNSProtectionBannerView.swift
//  RyukSign
//
//  Ported from NuzProjects/Quill
//

import SwiftUI
import Network

@MainActor
final class DNSProtectionMonitor: ObservableObject {
    static let shared = DNSProtectionMonitor()

    @Published private(set) var isVPNActive = false
    @Published private(set) var interfaceSummary = "Direct"

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.sofutest.dnsmonitor")

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let vpn = path.availableInterfaces.contains { iface in
                iface.type == .other || iface.name.hasPrefix("utun") || iface.name.hasPrefix("ppp")
            }
            Task { @MainActor [weak self] in
                self?.isVPNActive = vpn
                self?.interfaceSummary = vpn ? "VPN / DNS Tunnel Active" : "Direct Connection"
            }
        }
        monitor.start(queue: queue)
    }
}

struct DNSProtectionBannerView: View {
    @ObservedObject private var _monitor = DNSProtectionMonitor.shared
    @State private var _isDNSSheetPresented = false
    @State private var _endpointID = NovaDNSDynamic.customEndpointID

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: _monitor.isVPNActive ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                .foregroundStyle(_monitor.isVPNActive ? .green : .orange)
            VStack(alignment: .leading, spacing: 2) {
                Text(_monitor.interfaceSummary)
                    .font(.subheadline.weight(.medium))
                Text(_monitor.isVPNActive
                     ? .localized("Anti-revoke DNS / VPN tunnel detected.")
                     : .localized("No VPN/DNS tunnel detected. Enterprise certs may be exposed."))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button(.localized("DNS Profile")) {
                _isDNSSheetPresented = true
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .padding(.vertical, 4)
        .sheet(isPresented: $_isDNSSheetPresented) {
            NavigationStack {
                Form {
                    Section(.localized("NovaDNS Dynamic Endpoint")) {
                        TextField(.localized("Endpoint ID"), text: $_endpointID)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    Section(.localized("Protected Apple Domains")) {
                        ForEach(NovaDNSDynamic.blockedAppleDomains, id: \.self) { domain in
                            Text(domain)
                                .font(.caption.monospaced())
                        }
                    }
                    if let configURL = NovaDNSDynamic.exportMobileConfig(endpointID: _endpointID) {
                        Section {
                            ShareLink(item: configURL) {
                                Label(.localized("Install DNS Profile (.mobileconfig)"), systemImage: "arrow.down.doc.fill")
                            }
                        }
                    }
                }
                .navigationTitle(.localized("Anti-Revoke DNS Profile"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(.localized("Done")) {
                            NovaDNSDynamic.customEndpointID = _endpointID
                            _isDNSSheetPresented = false
                        }
                    }
                }
            }
        }
    }
}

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
        }
        .padding(.vertical, 4)
    }
}

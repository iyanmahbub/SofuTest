// SPDX-License-Identifier: GPL-3.0-or-later
// SofuTest capability-aware tunnel control. Existing external VPN support is preserved.
import Foundation
import NetworkExtension
import SwiftUI
import UIKit

@MainActor
final class LocalLoopbackTunnelManager: ObservableObject {
    static let shared = LocalLoopbackTunnelManager()
    enum Mode: String {
        case checking = "Checking"
        case builtIn = "Built-in provider"
        case external = "LocalDevVPN fallback"
    }
    @Published private(set) var mode: Mode = .checking
    @Published private(set) var status = "Checking installed signing capabilities…"
    @Published private(set) var vpnStatus: NEVPNStatus = .invalid
    @Published private(set) var busy = false
    @Published private(set) var profileAllowsTunnel = false
    private var manager: NETunnelProviderManager?
    private var provider: Bundle?
    private var observer: NSObjectProtocol?

    private init() {
        observer = NotificationCenter.default.addObserver(forName: .NEVPNStatusDidChange, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                guard let self, let manager = self.manager else { return }
                self.vpnStatus = manager.connection.status
            }
        }
    }

    /// A profile grant is necessary, not sufficient: the installed app also needs a
    /// correctly signed, embedded packet-tunnel executable. No VPN approval is requested here.
    func refresh() async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        profileAllowsTunnel = Self.allowsPacketTunnel(in: Bundle.main)
        provider = Self.embeddedLoopbackProvider()
        guard profileAllowsTunnel else {
            fallback("The installed profile does not grant packet-tunnel-provider. This is common with free Apple ID and public-certificate builds. Use LocalDevVPN.")
            return
        }
        guard let provider, Self.allowsPacketTunnel(in: provider), provider.infoDictionary?["SofuTestLoopbackCapable"] as? Bool == true else {
            fallback("This build has no signed, integrated loopback Packet Tunnel extension. An entitlement alone cannot create one. Use LocalDevVPN.")
            return
        }
        do {
            let configurations: [NETunnelProviderManager] = try await withCheckedThrowingContinuation { continuation in
                NETunnelProviderManager.loadAllFromPreferences { values, error in
                    if let error { continuation.resume(throwing: error) }
                    else { continuation.resume(returning: values ?? []) }
                }
            }
            manager = configurations.first {
                ($0.protocolConfiguration as? NETunnelProviderProtocol)?.providerBundleIdentifier == provider.bundleIdentifier
            }
            mode = .builtIn
            vpnStatus = manager?.connection.status ?? .disconnected
            status = "A signed loopback provider is available. Connect requires your approval in iOS. VPN status alone does not verify pairing or successful installation."
        } catch { fallback("Could not read VPN configuration: \(error.localizedDescription)") }
    }

    func connect() async {
        await refresh()
        guard !busy else { return }
        guard mode == .builtIn, let provider, let identifier = provider.bundleIdentifier else {
            openExternal(); return
        }
        busy = true
        defer { busy = false }
        do {
            let selected = manager ?? NETunnelProviderManager()
            if selected.protocolConfiguration == nil {
                let configuration = NETunnelProviderProtocol()
                configuration.providerBundleIdentifier = identifier
                configuration.serverAddress = "SofuTest Loopback"
                configuration.providerConfiguration = provider.infoDictionary?["SofuTestLoopbackConfiguration"] as? [String: Any]
                selected.protocolConfiguration = configuration
                selected.localizedDescription = "SofuTest Local Loopback"
            }
            selected.isEnabled = true
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                selected.saveToPreferences { error in
                    if let error { continuation.resume(throwing: error) } else { continuation.resume() }
                }
            }
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                selected.loadFromPreferences { error in
                    if let error { continuation.resume(throwing: error) } else { continuation.resume() }
                }
            }
            manager = selected
            try selected.connection.startVPNTunnel()
            vpnStatus = selected.connection.status
        } catch {
            // Do not automatically launch another VPN after a permission denial.
            fallback("Built-in connection was not started: \(error.localizedDescription). You can choose LocalDevVPN below.")
        }
    }
    func disconnect() { manager?.connection.stopVPNTunnel() }
    func openExternal() {
        guard let url = URL(string: "localdevvpn://enable?scheme=sofutest") else { return }
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url) { [weak self] opened in
                if !opened { Task { @MainActor in self?.status = "Could not open LocalDevVPN. Install or open it manually." } }
            }
        } else {
            status = "LocalDevVPN is not installed. Use the App Store link below. No VPN connection has been established."
        }
    }
    private func fallback(_ reason: String) {
        manager = nil; mode = .external; vpnStatus = .invalid; status = reason
    }
    var connectionLabel: String {
        switch vpnStatus {
        case .connected: return "Connected"
        case .connecting: return "Connecting"
        case .reasserting: return "Reconnecting"
        case .disconnecting: return "Disconnecting"
        case .disconnected: return "Disconnected"
        default: return "Not managed by SofuTest"
        }
    }
    private static func embeddedLoopbackProvider() -> Bundle? {
        guard let directory = Bundle.main.builtInPlugInsURL,
              let urls = try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) else { return nil }
        return urls.compactMap(Bundle.init(url:)).first { bundle in
            let extensionInfo = bundle.infoDictionary?["NSExtension"] as? [String: Any]
            return extensionInfo?["NSExtensionPointIdentifier"] as? String == "com.apple.networkextension.packet-tunnel"
        }
    }
    private static func allowsPacketTunnel(in bundle: Bundle) -> Bool {
        guard let url = bundle.url(forResource: "embedded", withExtension: "mobileprovision"),
              let data = try? Data(contentsOf: url),
              let begin = data.range(of: Data("<?xml".utf8)),
              let end = data.range(of: Data("</plist>".utf8), range: begin.lowerBound..<data.endIndex),
              let profile = try? PropertyListSerialization.propertyList(from: data.subdata(in: begin.lowerBound..<end.upperBound), format: nil) as? [String: Any],
              let entitlements = profile["Entitlements"] as? [String: Any],
              let grants = entitlements["com.apple.developer.networking.networkextension"] as? [String] else { return false }
        return grants.contains("packet-tunnel-provider")
    }
}

struct LocalTunnelModeCard: View {
    @ObservedObject private var tunnel = LocalLoopbackTunnelManager.shared
    @Environment(\.scenePhase) private var scenePhase
    var body: some View {
        Section("Local Tunnel Mode") {
            LabeledContent("Mode", value: tunnel.mode.rawValue)
            LabeledContent("Profile grant", value: tunnel.profileAllowsTunnel ? "Packet tunnel permitted" : "Not granted / unavailable")
            LabeledContent("Built-in connection", value: tunnel.connectionLabel)
            Text(tunnel.status).font(.footnote).foregroundStyle(.secondary)
            Button(tunnel.mode == .builtIn ? "Connect Built-In Tunnel" : "Open LocalDevVPN") {
                Task { await tunnel.connect() }
            }.disabled(tunnel.busy)
            if tunnel.mode == .builtIn {
                Button("Disconnect Built-In Tunnel", role: .destructive) { tunnel.disconnect() }
            }
            Button("Use LocalDevVPN Instead") { tunnel.openExternal() }
            Link("Get LocalDevVPN", destination: URL(string: "https://apps.apple.com/app/id6755608044")!)
            Button("Refresh Tunnel Status") { Task { await tunnel.refresh() } }.disabled(tunnel.busy)
        }
        .task { await tunnel.refresh() }
        .onChange(of: scenePhase) { phase in if phase == .active { Task { await tunnel.refresh() } } }
    }
}

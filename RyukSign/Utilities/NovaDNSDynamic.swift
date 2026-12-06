// SPDX-License-Identifier: GPL-3.0-or-later
// NovaDNS request protocol adapted from NexSideloading/NexStore.
import Foundation
import Combine

public enum NovaDNSDynamic {
    public static let enabledKey = "SofuTest.useNovaDNSDynamic"
    public static var customEndpointID: String {
        get { UserDefaults.standard.string(forKey: "SofuTest.novaDNSEndpointID") ?? "default" }
        set { UserDefaults.standard.set(newValue, forKey: "SofuTest.novaDNSEndpointID") }
    }

    public static let blockedAppleDomains = [
        "ocsp.apple.com", "ocsp2.apple.com", "valid.apple.com", "crl.apple.com",
        "certs.apple.com", "ppq.apple.com", "mesu.apple.com", "swscan.apple.com",
        "gdmf.apple.com", "guzzoni.apple.com", "axm-adm-enroll.apple.com",
        "axm-adm-mdm.apple.com", "axm-adm-scep.apple.com"
    ]

    public static func resolverURL(endpointID: String) throws -> URL {
        let trimmed = endpointID.trimmingCharacters(in: .whitespacesAndNewlines)
        let id = trimmed.isEmpty ? "default" : trimmed
        guard id.utf8.count <= 128,
              id.utf8.allSatisfy({ (65...90).contains($0) || (97...122).contains($0) || (48...57).contains($0) || $0 == 45 || $0 == 95 }) else {
            throw configurationError("Use an endpoint ID containing only letters, numbers, hyphens or underscores (up to 128 characters).")
        }
        return URL(string: "https://dns.novadev.vip/dns-query/")!.appendingPathComponent(id)
    }

    public static func profileData(endpointID: String = customEndpointID) throws -> Data {
        let resolver = try resolverURL(endpointID: endpointID)
        let dnsUUID = UUID().uuidString
        let payload: [String: Any] = [
            "DNSSettings": ["DNSProtocol": "HTTPS", "ServerURL": resolver.absoluteString],
            "PayloadDescription": "Configures a third-party DNS-over-HTTPS resolver. Does not verify or restore certificate validity.",
            "PayloadDisplayName": "Dynamic DNS",
            "PayloadIdentifier": "com.sofutest.novadns.\(dnsUUID)",
            "PayloadType": "com.apple.dnsSettings.managed",
            "PayloadUUID": dnsUUID,
            "PayloadVersion": 1
        ]
        let profile: [String: Any] = [
            "PayloadContent": [payload],
            "PayloadDisplayName": "SofuTest Dynamic DNS",
            "PayloadIdentifier": "com.sofutest.novadns.profile",
            "PayloadRemovalDisallowed": false,
            "PayloadType": "Configuration",
            "PayloadUUID": UUID().uuidString,
            "PayloadVersion": 1
        ]
        return try PropertyListSerialization.data(fromPropertyList: profile, format: .xml, options: 0)
    }

    public static func generateMobileConfig(endpointID: String = customEndpointID) -> String {
        guard let data = try? profileData(endpointID: endpointID) else { return "" }
        return String(decoding: data, as: UTF8.self)
    }

    public static func exportMobileConfig(endpointID: String = customEndpointID) -> URL? {
        do {
            let data = try profileData(endpointID: endpointID)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("Dynamic-DNS-\(UUID().uuidString).mobileconfig")
            try data.write(to: url, options: [.atomic, .completeFileProtection])
            return url
        } catch { return nil }
    }

    public static func providerRequest(endpoint: String = "enablePPQ") throws -> URLRequest {
        guard endpoint == "enablePPQ" else { throw configurationError("Unsupported DNS provider operation.") }
        let url = URL(string: "https://api.novadev.vip/api/novadns-dynamic/enablePPQ")!
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 8)
        request.httpMethod = "POST"
        request.httpShouldHandleCookies = false
        return request
    }

    public static func sendRequest(endpoint: String) async {
        _ = try? await refreshProvider(endpoint: endpoint)
    }

    static func refreshProvider(endpoint: String = "enablePPQ", session: URLSession = .shared) async throws -> Date {
        let request = try providerRequest(endpoint: endpoint)
        let (_, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw configurationError("The DNS provider did not acknowledge the request. This does not indicate certificate or DNS profile status.")
        }
        return Date()
    }

    private static func configurationError(_ message: String) -> NSError {
        NSError(domain: "SofuTest.DynamicDNS", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}

@MainActor
final class NovaDNSRequestStatus: ObservableObject {
    static let shared = NovaDNSRequestStatus()
    @Published private(set) var isRefreshing = false
    @Published private(set) var acknowledgedAt: Date?
    @Published private(set) var error: String?
    private var inFlight: Task<Void, Never>?

    func refresh() async {
        if let inFlight { await inFlight.value; return }
        guard UserDefaults.standard.bool(forKey: NovaDNSDynamic.enabledKey) else { return }
        isRefreshing = true
        error = nil
        let task = Task {
            do { acknowledgedAt = try await NovaDNSDynamic.refreshProvider() }
            catch { self.error = error.localizedDescription }
            isRefreshing = false
        }
        inFlight = task
        await task.value
        inFlight = nil
    }
}

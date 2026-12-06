// SPDX-License-Identifier: GPL-3.0-or-later
// Independent zero-server VIP payload format. Credentials never enter ordinary Sources/CoreData.
import Foundation
import CryptoKit
import Security
import CoreData
import AltSourceKit

struct SofuVIPConfiguration: Codable, Sendable {
    let version: Int
    let feedURL: String
    let token: String
    let expiresAt: Int64?
    var expired: Bool { expiresAt.map { Date().timeIntervalSince1970 >= Double($0) } ?? false }
    func validated() throws -> SofuVIPConfiguration {
        guard version == 1, !expired, expiresAt.map({ $0 <= 4102444800 }) ?? true, token.utf8.count >= 16, token.utf8.count <= 512,
              token.utf8.allSatisfy({ $0 >= 33 && $0 <= 126 }) else { throw SofuVIPFailure.invalidPayload }
        return SofuVIPConfiguration(version: 1, feedURL: try SofuVIPCodec.canonicalFeedURL(feedURL).absoluteString, token: token, expiresAt: expiresAt)
    }
}

enum SofuVIPFailure: LocalizedError {
    case invalidPayload, invalidURL, transport, accessDenied, keychain(OSStatus), noPayload
    var errorDescription: String? {
        switch self {
        case .invalidPayload: return "Invalid, expired or damaged VIP payload, or incorrect access code."
        case .invalidURL: return "VIP feeds must be GitHub repository contents URLs without credentials."
        case .accessDenied: return "GitHub denied access to this private feed. Check PAT permissions, expiry and repository access."
        case .transport: return "Feed unavailable. Check network, repository path and read-only PAT access."
        case .keychain(let status): return "Secure storage is unavailable (\(status)). Unlock the device and retry."
        case .noPayload: return "No owner-issued payload is available. Paste the encrypted token as well as its access code."
        }
    }
}

enum SofuVIPCodec {
    static let prefix = "STVIP1."
    static let authenticatedData = Data("SofuTest.VIP.v1".utf8)
    static func decrypt(_ payload: String, code: String) throws -> SofuVIPConfiguration {
        guard code.count >= 16, code.utf8.count <= 256, code.utf8.allSatisfy({ $0 >= 33 && $0 <= 126 }), payload.hasPrefix(prefix), payload.utf8.count <= 32768 else { throw SofuVIPFailure.invalidPayload }
        var encoded = String(payload.dropFirst(prefix.count)).replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        encoded += String(repeating: "=", count: (4 - encoded.count % 4) % 4)
        guard let data = Data(base64Encoded: encoded), data.count >= 28, data.count <= 16384 else { throw SofuVIPFailure.invalidPayload }
        do {
            let key = SymmetricKey(data: SHA256.hash(data: Data(code.precomposedStringWithCanonicalMapping.utf8)))
            let plaintext = try AES.GCM.open(AES.GCM.SealedBox(combined: data), using: key, authenticating: authenticatedData)
            return try JSONDecoder().decode(SofuVIPConfiguration.self, from: plaintext).validated()
        } catch { throw SofuVIPFailure.invalidPayload }
    }
    /// Accept GitHub repo roots, raw file URLs or Contents API URLs. Always return
    /// a single canonical api.github.com GET target; never send a PAT to raw/CDN URLs.
    static func canonicalFeedURL(_ raw: String) throws -> URL {
        guard let url = URL(string: raw), url.scheme == "https", url.user == nil, url.password == nil, url.port == nil, url.fragment == nil,
              !url.path.contains("%"), !url.path.contains("\\") else { throw SofuVIPFailure.invalidURL }
        let parts = url.path.split(separator: "/", omittingEmptySubsequences: false).dropFirst().map(String.init)
        guard !parts.contains(where: { $0.isEmpty || $0 == "." || $0 == ".." }) else { throw SofuVIPFailure.invalidURL }
        let owner: String; let repository: String; let file: [String]; let ref: String?
        switch url.host {
        case "github.com":
            guard url.query == nil, parts.count == 2 else { throw SofuVIPFailure.invalidURL }
            owner = parts[0]; repository = parts[1]; file = ["apps.json"]; ref = "main"
        case "raw.githubusercontent.com":
            guard url.query == nil, parts.count >= 4 else { throw SofuVIPFailure.invalidURL }
            owner = parts[0]; repository = parts[1]; ref = parts[2]; file = Array(parts.dropFirst(3))
        case "api.github.com":
            guard parts.count >= 5, parts[0] == "repos", parts[3] == "contents" else { throw SofuVIPFailure.invalidURL }
            let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
            guard query.count <= 1, query.allSatisfy({ $0.name == "ref" && !($0.value ?? "").isEmpty }) else { throw SofuVIPFailure.invalidURL }
            owner = parts[1]; repository = parts[2]; file = Array(parts.dropFirst(4)); ref = query.first?.value
        default: throw SofuVIPFailure.invalidURL
        }
        let component = try NSRegularExpression(pattern: "^[A-Za-z0-9_.-]+$")
        guard ([owner, repository] + file).allSatisfy({ component.firstMatch(in: $0, range: NSRange($0.startIndex..., in: $0)) != nil }),
              ref.map({ !$0.isEmpty && $0.count <= 200 && !$0.contains("..") && $0.range(of: "^[A-Za-z0-9_./-]+$", options: .regularExpression) != nil }) ?? true,
              file.last?.lowercased().hasSuffix(".json") == true else { throw SofuVIPFailure.invalidURL }
        var target = URLComponents()
        target.scheme = "https"; target.host = "api.github.com"
        target.path = "/repos/\(owner)/\(repository)/contents/\(file.joined(separator: "/"))"
        if let ref { target.queryItems = [URLQueryItem(name: "ref", value: ref)] }
        guard let result = target.url else { throw SofuVIPFailure.invalidURL }
        return result
    }
}

private enum SofuVIPKeychain {
    private static let service = "com.sofutest.vip.configuration.v1"
    private static var query: [String: Any] { [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: "active", kSecAttrSynchronizable as String: false] }
    static func read() throws -> SofuVIPConfiguration? {
        var search = query; search[kSecReturnData as String] = true; search[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        let status = SecItemCopyMatching(search as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = item as? Data else { throw SofuVIPFailure.keychain(status) }
        return try JSONDecoder().decode(SofuVIPConfiguration.self, from: data).validated()
    }
    static func save(_ configuration: SofuVIPConfiguration) throws {
        let data = try JSONEncoder().encode(configuration)
        let values: [String: Any] = [kSecValueData as String: data, kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly]
        var status = SecItemUpdate(query as CFDictionary, values as CFDictionary)
        if status == errSecItemNotFound { status = SecItemAdd(query.merging(values) { _, new in new } as CFDictionary, nil) }
        guard status == errSecSuccess else { throw SofuVIPFailure.keychain(status) }
    }
    static func remove() throws {
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw SofuVIPFailure.keychain(status) }
    }
}

// Never follow a redirect with an authenticated request, even to another GitHub path.
private final class SofuFeedRedirectBlocker: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) { completionHandler(nil) }
}

enum SofuOmniSourceHTTP {
    static let publicURL = URL(string: "https://raw.githubusercontent.com/iyanmahbub/OmniSource/main/apps.json")!
    static let mirrorURL = URL(string: "https://raynmahbub.github.io/OmniSource/apps.json")!
    static func request(_ url: URL, token: String? = nil) async throws -> Data {
        try Task.checkCancellation()
        var request = URLRequest(url: url)
        request.setValue("application/vnd.github.raw+json", forHTTPHeaderField: "Accept")
        if let token {
            guard try SofuVIPCodec.canonicalFeedURL(url.absoluteString) == url else { throw SofuVIPFailure.invalidURL }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        } else { guard [publicURL, mirrorURL].contains(url) else { throw SofuVIPFailure.invalidURL } }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil; configuration.httpCookieStorage = nil; configuration.urlCredentialStorage = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.timeoutIntervalForRequest = 25; configuration.timeoutIntervalForResource = 60
        let session = URLSession(configuration: configuration, delegate: SofuFeedRedirectBlocker(), delegateQueue: nil)
        defer { session.invalidateAndCancel() }
        let (bytes, response) = try await session.bytes(for: request)
        let limit = 12 * 1024 * 1024
        guard let response = response as? HTTPURLResponse else { throw SofuVIPFailure.transport }
        if token != nil && [401, 403, 404].contains(response.statusCode) { throw SofuVIPFailure.accessDenied }
        guard response.statusCode == 200, response.url == url, response.expectedContentLength <= Int64(limit) else { throw SofuVIPFailure.transport }
        var data = Data()
        for try await byte in bytes {
            try Task.checkCancellation()
            guard data.count < limit else { throw SofuVIPFailure.transport }
            data.append(byte)
        }
        // Never permit a feed that echoes the PAT into its app/source metadata.
        if let token, data.range(of: Data(token.utf8)) != nil { throw SofuVIPFailure.invalidPayload }
        return data
    }
    static func publicRepository() async throws -> ASRepository {
        for url in [publicURL, mirrorURL] {
            do {
                let data = try await request(url)
                let repo = try JSONDecoder().decode(ASRepository.self, from: data)
                if SourceCache.isEnabled { SourceCache.store(data, for: publicURL) } // Public data only.
                await MainActor.run { VIPAccessManager.shared.recordPublicSync(count: repo.apps.count, mirror: url == mirrorURL) }
                return repo
            } catch is CancellationError { throw CancellationError() }
            catch { if Task.isCancelled { throw CancellationError() }; continue }
        }
        await MainActor.run { VIPAccessManager.shared.recordPublicFailure() }
        throw SofuVIPFailure.transport
    }
}

extension Notification.Name { static let sofuVIPCatalogChanged = Notification.Name("SofuTest.vipCatalogChanged.v1") }

@MainActor
final class VIPAccessManager: ObservableObject {
    static let shared = VIPAccessManager()
    static let publicSourceID = "SofuTest.OmniSource.Public"
    static let privateSourceID = "SofuTest.OmniSource.VIP"
    @Published private(set) var privateRepository: ASRepository?
    @Published private(set) var busy = false
    @Published private(set) var status = "VIP locked. Obtain an encrypted payload and its access code from the owner."
    @Published private(set) var publicStatus = "OmniSource will sync when the catalog loads."
    private var configuration: SofuVIPConfiguration?
    private var restored = false
    private var generation = 0
    private var request: Task<ASRepository, Error>?
    private var expiryTask: Task<Void, Never>?
    var isUnlocked: Bool { configuration != nil && configuration?.expired == false && privateRepository != nil }
    var expiresAt: Date? { configuration?.expiresAt.map { Date(timeIntervalSince1970: Double($0)) } }
    private init() {}

    func registerPublicSourceIfNeeded() {
        let sources = Storage.shared.getSources()
        if sources.contains(where: { $0.sourceURL.map { [SofuOmniSourceHTTP.publicURL, SofuOmniSourceHTTP.mirrorURL].contains($0) } ?? false }) { return }
        // A third-party source may already use this identifier; never overwrite it.
        let identifier = sources.contains(where: { $0.identifier == Self.publicSourceID }) ? Self.publicSourceID + "." + UUID().uuidString : Self.publicSourceID
        Storage.shared.addSource(SofuOmniSourceHTTP.publicURL, name: "OmniSource", identifier: identifier) { error in
            if error != nil { self.publicStatus = "Could not register OmniSource. Retry sync." }
        }
    }
    func syncPublic() async {
        registerPublicSourceIfNeeded()
        await ODCatalogStore.shared.load(force: true)
    }
    func recordPublicSync(count: Int, mirror: Bool) { publicStatus = "\(count) catalog apps loaded\(mirror ? " via fallback mirror" : ""). Listing is not a security audit." }
    func recordPublicCache(count: Int) { publicStatus = "\(count) cached public catalog apps available. Tap Sync for current primary/mirror data." }
    func recordPublicFailure() { publicStatus = "Primary and mirror unavailable. Previously cached public listings may still be shown; retry sync." }
    func restoreIfNeeded(force: Bool = false) async {
        validateSession()
        guard (!restored || force), !busy else { return }
        do {
            guard let saved = try SofuVIPKeychain.read() else { restored = true; return }
            restored = true
            await activate(saved)
        } catch {
            status = "VIP remains locked. Secure storage is unavailable or the saved payload expired; unlock the device or enter a new payload."
        }
    }
    func unlock(code: String, payload: String) async {
        guard !busy else { return }
        let entered = payload.trimmingCharacters(in: .whitespacesAndNewlines)
        let candidates: [String]
        if !entered.isEmpty { candidates = [entered] }
        else if let url = (Bundle.main.url(forResource: "vip-payloads", withExtension: "json") ?? Bundle.main.url(forResource: "vip-payloads", withExtension: "json", subdirectory: "Resources")),
                let data = try? Data(contentsOf: url), data.count <= 512 * 1024,
                let bundle = try? JSONDecoder().decode(SofuBundledVIPPayloads.self, from: data), bundle.schemaVersion == 1 { candidates = Array(bundle.tokens.prefix(64)) }
        else { candidates = [] }
        guard !candidates.isEmpty else { status = SofuVIPFailure.noPayload.localizedDescription; return }
        for candidate in candidates {
            if let decoded = try? SofuVIPCodec.decrypt(candidate, code: code) { await activate(decoded); return }
        }
        status = SofuVIPFailure.invalidPayload.localizedDescription
    }
    private func activate(_ value: SofuVIPConfiguration) async {
        guard !busy else { return }
        busy = true; let current = generation
        defer { busy = false; request = nil }
        do {
            let candidate = try value.validated()
            let target = try SofuVIPCodec.canonicalFeedURL(candidate.feedURL)
            let task = Task {
                let data = try await SofuOmniSourceHTTP.request(target, token: candidate.token)
                return try JSONDecoder().decode(ASRepository.self, from: data)
            }
            request = task
            let repo = try await task.value
            guard current == generation, !candidate.expired else { return }
            try SofuVIPKeychain.save(candidate) // Replace only after decryption AND successful authorized fetch.
            configuration = candidate; privateRepository = repo; restored = true
            status = "VIP unlocked · \(repo.apps.count) apps. Credentials are stored only in this device's Keychain."
            NotificationCenter.default.post(name: .sofuVIPCatalogChanged, object: nil)
            scheduleExpiry()
        } catch {
            if current == generation {
                if let failure = error as? SofuVIPFailure, case .accessDenied = failure,
                   value.token == configuration?.token, value.feedURL == configuration?.feedURL {
                    configuration = nil; privateRepository = nil
                    expiryTask?.cancel()
                    NotificationCenter.default.post(name: .sofuVIPCatalogChanged, object: nil)
                    status = "GitHub denied VIP access. The feed is locked in memory. Check permissions or rate limits, then Restore saved VIP access; saved credentials were not deleted."
                } else {
                    status = "VIP could not be activated. Check code/payload, expiry, connection and read-only repository access. Existing access was not replaced."
                }
            }
        }
    }
    func permits(_ offer: ODCatalogOffer) -> Bool {
        guard offer.sourceID == Self.privateSourceID else { return true }
        return isUnlocked && (privateRepository?.apps.contains(offer.app) ?? false)
    }
    func syncVIP() async { if let configuration { await activate(configuration) } }
    func lock() {
        generation += 1; request?.cancel(); expiryTask?.cancel()
        configuration = nil; privateRepository = nil; restored = true
        NotificationCenter.default.post(name: .sofuVIPCatalogChanged, object: nil)
        do { try SofuVIPKeychain.remove(); status = "VIP locked and credentials removed from Keychain. Already downloaded apps are unchanged." }
        catch { status = "VIP locked in memory, but Keychain deletion failed. Unlock the device and tap Lock again before relaunching." }
    }
    func validateSession() { if configuration?.expired == true { lock(); status = "VIP payload expired. Obtain a new payload from the owner." } }
    private func scheduleExpiry() {
        expiryTask?.cancel()
        guard let expiration = expiresAt else { return }
        expiryTask = Task {
            while !Task.isCancelled {
                let remaining = expiration.timeIntervalSinceNow
                if remaining <= 0 { validateSession(); return }
                do { try await Task.sleep(nanoseconds: UInt64(min(remaining, 86400) * 1_000_000_000)) } catch { return }
            }
        }
    }
    /// Detached NSManagedObject: never inserted into Storage.context or any persistent store.
    func catalogSource() -> (source: AltSource, repository: ASRepository)? {
        guard isUnlocked, let repo = privateRepository else { return nil }
        let source = AltSource(entity: AltSource.entity(), insertInto: nil)
        source.identifier = Self.privateSourceID; source.name = "SufoStore VIP"
        return (source, repo)
    }
}
private struct SofuBundledVIPPayloads: Decodable { let schemaVersion: Int; let tokens: [String] }

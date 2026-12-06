import Foundation
import CryptoKit

enum AppleIDProfileCache {
    struct Scope {
        let account: String
        let team: String
        let bundle: String
        let udid: String
        let p12: Data

        var key: String {
            let identity = SHA256.hash(data: p12).map { String(format: "%02x", $0) }.joined()
            let value = [account.lowercased(), team, bundle, udid.lowercased(), identity].joined(separator: "\n")
            return "SufoStore.profile." + SHA256.hash(data: Data(value.utf8)).map { String(format: "%02x", $0) }.joined()
        }
    }

    struct Entry: Codable {
        let profile: Data
        let expiration: Date
    }

    static func isOffline(_ error: Error) -> Bool {
        guard let error = error as? URLError else { return false }
        return [.notConnectedToInternet, .networkConnectionLost, .timedOut, .cannotConnectToHost, .cannotFindHost].contains(error.code)
    }

    static func load(scope: Scope, now: Date = Date(), read: (String) -> Data? = { ODKeychain.data(for: $0) }) -> Entry? {
        guard let data = read(scope.key), let entry = try? JSONDecoder().decode(Entry.self, from: data),
              entry.expiration > now, !entry.profile.isEmpty else { return nil }
        return entry
    }

    static func save(_ entry: Entry, scope: Scope, write: (String, Data) -> Void = { _ = ODKeychain.set($1, for: $0) }) {
        guard let data = try? JSONEncoder().encode(entry) else { return }
        write(scope.key, data)
    }
}

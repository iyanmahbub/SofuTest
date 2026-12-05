//
//  GitHubTokenManager.swift
//  RyukSign
//
//  Ported from huzaifah1530-bot/SideKick
//

import Foundation
import Security

struct GitHubTokenEntry: Codable, Identifiable, Hashable {
    var id: String
    var label: String
    var createdAt: Date
}

@MainActor
final class GitHubTokenManager: ObservableObject {
    static let shared = GitHubTokenManager()

    @Published private(set) var tokens: [GitHubTokenEntry] = []
    @Published var defaultTokenID: String? {
        didSet {
            UserDefaults.standard.set(defaultTokenID, forKey: Self.defaultTokenKey)
        }
    }
    @Published var perRepoOverrides: [String: String] = [:] {
        didSet {
            if let data = try? JSONEncoder().encode(perRepoOverrides) {
                UserDefaults.standard.set(data, forKey: Self.overridesKey)
            }
        }
    }

    private static let entriesKey = "SofuTest.github.tokenEntries"
    private static let defaultTokenKey = "SofuTest.github.defaultTokenID"
    private static let overridesKey = "SofuTest.github.repoOverrides"
    private static let keychainService = "com.sofutest.github.tokens"

    private init() {
        defaultTokenID = UserDefaults.standard.string(forKey: Self.defaultTokenKey)
        if let data = UserDefaults.standard.data(forKey: Self.entriesKey),
           let decoded = try? JSONDecoder().decode([GitHubTokenEntry].self, from: data) {
            tokens = decoded
        }
        if let data = UserDefaults.standard.data(forKey: Self.overridesKey),
           let decoded = try? JSONDecoder().decode([String: String].self, from: data) {
            perRepoOverrides = decoded
        }
    }

    func addToken(label: String, secret: String) {
        let trimmed = secret.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let id = UUID().uuidString
        _saveSecret(trimmed, for: id)
        let entry = GitHubTokenEntry(
            id: id,
            label: label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "GitHub Token" : label,
            createdAt: Date()
        )
        tokens.append(entry)
        if defaultTokenID == nil {
            defaultTokenID = id
        }
        _persistEntries()
    }

    func removeToken(id: String) {
        _deleteSecret(for: id)
        tokens.removeAll { $0.id == id }
        if defaultTokenID == id {
            defaultTokenID = tokens.first?.id
        }
        perRepoOverrides = perRepoOverrides.filter { $0.value != id }
        _persistEntries()
    }

    func token(for repoSlug: String? = nil) -> String? {
        if let slug = repoSlug, let overrideID = perRepoOverrides[slug], let val = _readSecret(for: overrideID) {
            return val
        }
        if let defaultID = defaultTokenID, let val = _readSecret(for: defaultID) {
            return val
        }
        return nil
    }

    private func _persistEntries() {
        if let data = try? JSONEncoder().encode(tokens) {
            UserDefaults.standard.set(data, forKey: Self.entriesKey)
        }
    }

    private func _saveSecret(_ value: String, for account: String) {
        let data = Data(value.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.keychainService,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
        var add = query
        add[kSecValueData as String] = data
        SecItemAdd(add as CFDictionary, nil)
    }

    private func _readSecret(for account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.keychainService,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    private func _deleteSecret(for account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.keychainService,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}

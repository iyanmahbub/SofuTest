//
//  ODKeychain.swift
//  Odysseus
//
//  Small generic-password Keychain wrapper (this device only).
//

import Foundation
import Security

enum ODKeychain {
	private static let _service = "com.mirazbakis.Odysseus"

	@discardableResult
	static func set(_ data: Data?, for key: String) -> OSStatus {
		let query: [String: Any] = [
			kSecClass as String: kSecClassGenericPassword,
			kSecAttrService as String: _service,
			kSecAttrAccount as String: key
		]
        guard let data else { return SecItemDelete(query as CFDictionary) }
        let values: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        return upsert(update: { SecItemUpdate(query as CFDictionary, values as CFDictionary) }, add: {
            SecItemAdd(query.merging(values) { _, new in new } as CFDictionary, nil)
        })
	}

    static func upsert(update: () -> OSStatus, add: () -> OSStatus) -> OSStatus {
        let status = update()
        return status == errSecItemNotFound ? add() : status
    }

	static func data(for key: String) -> Data? {
		let query: [String: Any] = [
			kSecClass as String: kSecClassGenericPassword,
			kSecAttrService as String: _service,
			kSecAttrAccount as String: key,
			kSecReturnData as String: true,
			kSecMatchLimit as String: kSecMatchLimitOne
		]
		var item: CFTypeRef?
		guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess else { return nil }
		return item as? Data
	}

	static func setString(_ string: String?, for key: String) {
		set(string.flatMap { $0.data(using: .utf8) }, for: key)
	}

	static func string(for key: String) -> String? {
		data(for: key).flatMap { String(data: $0, encoding: .utf8) }
	}

	static func setCodable<T: Encodable>(_ value: T?, for key: String) {
		guard let value else { set(nil, for: key); return }
		let encoder = JSONEncoder()
		encoder.dateEncodingStrategy = .iso8601
		guard let encoded = try? encoder.encode(value) else { return }
        set(encoded, for: key)
	}

	static func codable<T: Decodable>(_ type: T.Type, for key: String) -> T? {
		guard let data = data(for: key) else { return nil }
		let decoder = JSONDecoder()
		decoder.dateDecodingStrategy = .iso8601
		return try? decoder.decode(type, from: data)
	}
}

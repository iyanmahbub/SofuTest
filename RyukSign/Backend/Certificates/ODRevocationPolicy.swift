//
//  ODRevocationPolicy.swift
//  RyukSign
//
//  Configurable OCSP revoked-certificate signing policy & check frequency
//  inspired by Odysseus (mirazbakis/Odysseus).
//

import Foundation

enum ODRevocationPolicy: String, CaseIterable, Identifiable {
	case warn = "Warn"
	case block = "Block"
	case allow = "Allow"

	var id: String { rawValue }

	static var current: ODRevocationPolicy {
		get {
			if let raw = UserDefaults.standard.string(forKey: "SofuTest.ocspRevocationPolicy") {
                return ODRevocationPolicy(rawValue: raw) ?? .warn
            }
            switch ODPrefs.revokedAction {
            case .warn: return .warn
            case .block: return .block
            case .allow: return .allow
            }
		}
		set {
			UserDefaults.standard.set(newValue.rawValue, forKey: "SofuTest.ocspRevocationPolicy")
		}
	}
}

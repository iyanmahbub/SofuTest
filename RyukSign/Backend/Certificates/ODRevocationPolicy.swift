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
			let raw = UserDefaults.standard.string(forKey: "SofuTest.ocspRevocationPolicy") ?? Self.warn.rawValue
			return ODRevocationPolicy(rawValue: raw) ?? .warn
		}
		set {
			UserDefaults.standard.set(newValue.rawValue, forKey: "SofuTest.ocspRevocationPolicy")
		}
	}
}

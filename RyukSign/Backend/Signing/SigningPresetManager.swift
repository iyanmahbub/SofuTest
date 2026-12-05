//
//  SigningPresetManager.swift
//  RyukSign
//
//  One-tap smart signing profiles inspired by Quill (NuzProjects/Quill).
//

import Foundation

enum QuickSigningPreset: String, CaseIterable, Identifiable {
	case `default` = "Default"
	case ppqSafe = "PPQ-Safe / Stealth"
	case gaming = "Gaming / Performance"
	case minimal = "Minimal / Extension-Stripped"

	var id: String { rawValue }

	var subtitle: String {
		switch self {
		case .default:
			return String.localized("Balanced signing with standard bundle ID")
		case .ppqSafe:
			return String.localized("Enables PPQ protection & random bundle suffix")
		case .gaming:
			return String.localized("Preserves game frameworks & minimum iOS")
		case .minimal:
			return String.localized("Strips app extensions for fast Free Apple ID signing")
		}
	}

	var removeAppExtensions: Bool {
		self == .minimal
	}

	var ppqProtection: Bool {
		self == .ppqSafe
	}
}

// Keep persistence and stored state in Backend/Observable/SigningPresetManager.swift.
// This file supplies the smart-profile catalog without redeclaring the manager.
extension SigningPresetManager {
    static var quickPresets: [QuickSigningPreset] { QuickSigningPreset.allCases }
}

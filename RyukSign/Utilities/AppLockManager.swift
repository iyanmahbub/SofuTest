//
//  AppLockManager.swift
//  RyukSign
//
//  Face ID / Touch ID / Passcode app lock inspired by BatSign (8yy/BatSign).
//

import Foundation
import LocalAuthentication
import Combine

@MainActor
final class AppLockManager: ObservableObject {
	static let shared = AppLockManager()

	@Published var isUnlocked: Bool = true
	@Published var isAppLockEnabled: Bool {
		didSet {
			UserDefaults.standard.set(isAppLockEnabled, forKey: "SofuTest.appLockEnabled")
		}
	}

    private var authentication: LAContext?
	private init() {
		let enabled = UserDefaults.standard.bool(forKey: "SofuTest.appLockEnabled")
		self.isAppLockEnabled = enabled
		self.isUnlocked = !enabled
	}

	func lockIfEnabled() {
        authentication?.invalidate()
        authentication = nil
		if isAppLockEnabled {
			isUnlocked = false
		}
	}

	func authenticate() async -> Bool {
		guard isAppLockEnabled else {
			isUnlocked = true
			return true
		}

        guard authentication == nil else { return false }
		let context = LAContext()
        authentication = context
        defer { if authentication === context { authentication = nil } }
		var error: NSError?
		let reason = String.localized("Unlock SufoStore")

		guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            isUnlocked = false
            return false
		}

		do {
			let success = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)
            guard authentication === context else { return false }
			isUnlocked = success
			return success
		} catch {
			isUnlocked = false
			return false
		}
	}
}

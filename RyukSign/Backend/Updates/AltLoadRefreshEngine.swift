//
//  AltLoadRefreshEngine.swift
//  RyukSign
//
//  Refresh policy and local profile-file replacement.
//

import Foundation

@MainActor
final class AltLoadRefreshEngine {
	static let shared = AltLoadRefreshEngine()
	private init() {}

	var allowMobileDataRefresh: Bool {
		get { UserDefaults.standard.bool(forKey: "SofuTest.allowMobileDataRefresh") }
		set { UserDefaults.standard.set(newValue, forKey: "SofuTest.allowMobileDataRefresh") }
	}

    func monitorCatalog() async {
        while !Task.isCancelled {
            let defaults = UserDefaults.standard
            let hour = Calendar.current.component(.hour, from: Date())
            let inWindow = !defaults.bool(forKey: "SofuTest.updates.nightOnlyWindow") || hour < 6
            if defaults.object(forKey: "Feather.selfUpdateAutoCheck") as? Bool ?? true, inWindow {
                await ODCatalogStore.shared.load(force: true)
            }
            let hours = max(1, min(24, defaults.object(forKey: "SufoStore.automation.checkInterval") as? Int ?? 6))
            do { try await Task.sleep(nanoseconds: UInt64(hours) * 3_600_000_000_000) }
            catch { return }
        }
    }

	func renewProfileInPlace(appDirectory: URL, newProvisionData: Data) throws {
		let embedded = appDirectory.appendingPathComponent("embedded.mobileprovision")
		try newProvisionData.write(to: embedded, options: .atomic)
	}
}

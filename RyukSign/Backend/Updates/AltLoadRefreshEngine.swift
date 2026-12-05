//
//  AltLoadRefreshEngine.swift
//  RyukSign
//
//  0MB In-Place Profile Renewal & Mobile Data refresh fallback inspired by AltLoad.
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

	func renewProfileInPlace(appDirectory: URL, newProvisionData: Data) throws {
		let embedded = appDirectory.appendingPathComponent("embedded.mobileprovision")
		try newProvisionData.write(to: embedded, options: .atomic)
	}
}

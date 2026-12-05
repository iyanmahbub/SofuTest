//
//  IPASlimmerService.swift
//  RyukSign
//
//  IPA Size Reducer & Asset Stripper (unused .lproj & Watch/ bundles).
//

import Foundation

enum IPASlimmerService {
	static var stripUnusedLocalizations: Bool {
		get { UserDefaults.standard.bool(forKey: "SofuTest.slim.stripLocalizations") }
		set { UserDefaults.standard.set(newValue, forKey: "SofuTest.slim.stripLocalizations") }
	}

	static var stripWatchBundles: Bool {
		get { UserDefaults.standard.bool(forKey: "SofuTest.slim.stripWatch") }
		set { UserDefaults.standard.set(newValue, forKey: "SofuTest.slim.stripWatch") }
	}

	static func slimAppBundle(at appURL: URL, keepLanguages: Set<String> = ["en", "Base"]) {
		let fm = FileManager.default

		if stripWatchBundles {
			let watchDir = appURL.appendingPathComponent("Watch", isDirectory: true)
			if fm.fileExists(atPath: watchDir.path) {
				try? fm.removeItem(at: watchDir)
			}
		}

		if stripUnusedLocalizations,
		   let contents = try? fm.contentsOfDirectory(at: appURL, includingPropertiesForKeys: nil) {
			for item in contents where item.pathExtension == "lproj" {
				let lang = item.deletingPathExtension().lastPathComponent
				if !keepLanguages.contains(lang) {
					try? fm.removeItem(at: item)
				}
			}
		}
	}
}

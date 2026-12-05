//
//  CertificateFeedImporter.swift
//  RyukSign
//
//  Community Certificate Feed Auto-Importer.
//

import Foundation

struct CertificateFeedEntry: Codable, Identifiable {
	var id: String { name + p12URL.absoluteString }
	let name: String
	let p12URL: URL
	let mobileprovisionURL: URL
	let password: String?
}

@MainActor
final class CertificateFeedImporter {
	static let shared = CertificateFeedImporter()
	static var defaultFeedURL: URL? {
		let raw = UserDefaults.standard.string(forKey: "SofuTest.defaultCertFeedURL") ?? ""
		return URL(string: raw)
	}
	private init() {}

	func fetchFeed(from url: URL) async throws -> [CertificateFeedEntry] {
		let (data, _) = try await URLSession.shared.data(from: url)
		return try JSONDecoder().decode([CertificateFeedEntry].self, from: data)
	}
}

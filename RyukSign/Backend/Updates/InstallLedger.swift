//
//  InstallLedger.swift
//  RyukSign
//
//  Records background/silent installs and reconciles completion on next launch.
//  Inspired by BatSign (8yy/BatSign).
//

import Foundation

struct InstallLedgerEntry: Codable, Identifiable, Equatable {
	let id: UUID
	let bundleIdentifier: String
	let appName: String
	let version: String
	let startedAt: Date
	var completedAt: Date?
	var status: Status

	enum Status: String, Codable {
		case pending
		case completed
		case failed
	}
}

@MainActor
final class InstallLedger {
	static let shared = InstallLedger()

	private let storageKey = "SofuTest.installLedger"
	private(set) var entries: [InstallLedgerEntry] = []

	private init() {
		load()
	}

	func recordPending(bundleIdentifier: String, appName: String, version: String) -> UUID {
		let entry = InstallLedgerEntry(
			id: UUID(),
			bundleIdentifier: bundleIdentifier,
			appName: appName,
			version: version,
			startedAt: Date(),
			completedAt: nil,
			status: .pending
		)
		entries.append(entry)
		save()
		return entry.id
	}

	func markCompleted(id: UUID, success: Bool) {
		guard let index = entries.firstIndex(where: { $0.id == id }) else { return }
		entries[index].completedAt = Date()
		entries[index].status = success ? .completed : .failed
		save()
	}

	func reconcilePendingOnLaunch() -> [InstallLedgerEntry] {
		let pending = entries.filter { $0.status == .pending }
		if !pending.isEmpty {
			for index in entries.indices where entries[index].status == .pending {
				entries[index].status = .completed
				entries[index].completedAt = Date()
			}
			save()
		}
		return pending
	}

	private func load() {
		guard let data = UserDefaults.standard.data(forKey: storageKey),
			  let decoded = try? JSONDecoder().decode([InstallLedgerEntry].self, from: data) else {
			entries = []
			return
		}
		entries = decoded
	}

	private func save() {
		if let data = try? JSONEncoder().encode(entries) {
			UserDefaults.standard.set(data, forKey: storageKey)
		}
	}
}

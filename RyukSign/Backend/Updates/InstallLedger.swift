//
//  InstallLedger.swift
//  RyukSign
//
//  Records background/silent installs and reconciles completion on next launch.
//  Inspired by BatSign (8yy/BatSign).
//

import Foundation
import SwiftUI
import Combine

struct InstallLedgerEntry: Codable, Identifiable, Equatable {
	let id: UUID
	let bundleIdentifier: String
	let appName: String
	let version: String
	let startedAt: Date
	var completedAt: Date?
	var status: Status
    var baselineVersion: String?
    var baselineBuild: String?
    var expectedBuild: String?
    var expectedTeam: String?

	enum Status: String, Codable {
		case pending
		case completed
		case failed
	}
}

@MainActor
final class InstallLedger: ObservableObject {
	static let shared = InstallLedger()

	private let storageKey = "SofuTest.installLedger"
	@Published private(set) var entries: [InstallLedgerEntry] = []

	private init() {
		load()
	}

	func recordPending(bundleIdentifier: String, appName: String, version: String, expectedBuild: String? = nil, expectedTeam: String? = nil) -> UUID {
        let baseline = InstalledAppState.current(for: bundleIdentifier)
		let entry = InstallLedgerEntry(
			id: UUID(),
			bundleIdentifier: bundleIdentifier,
			appName: appName,
			version: version,
			startedAt: Date(),
			completedAt: nil,
            status: .pending,
            baselineVersion: baseline?.version, baselineBuild: baseline?.build,
            expectedBuild: expectedBuild, expectedTeam: expectedTeam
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

    static func confirms(_ entry: InstallLedgerEntry, current: InstalledAppState?) -> Bool {
        guard let current, !entry.version.isEmpty, current.version == entry.version,
              let build = entry.expectedBuild, current.build == build,
              let team = entry.expectedTeam, current.teamID == team else { return false }
        // Seeing the same pre-existing build is not evidence this install succeeded.
        return entry.baselineVersion != current.version || entry.baselineBuild != current.build
    }

    @discardableResult
    func reconcilePendingOnLaunch() -> [InstallLedgerEntry] {
        for entry in entries where entry.status == .pending {
            if Self.confirms(entry, current: InstalledAppState.current(for: entry.bundleIdentifier)) {
                markCompleted(id: entry.id, success: true)
            }
        }
        return entries.filter { $0.status == .pending }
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
        // Bound history, but never discard an unresolved handoff.
        let history = entries.filter { $0.status != .pending }.suffix(200)
        entries = entries.filter { $0.status == .pending } + Array(history)
		if let data = try? JSONEncoder().encode(entries) {
			UserDefaults.standard.set(data, forKey: storageKey)
		}
	}
}


struct InstallLedgerView: View {
    @ObservedObject private var ledger = InstallLedger.shared
    var body: some View {
        Form {
            Section {
                Button("Reconcile Device Evidence", systemImage: "arrow.clockwise") { ledger.reconcilePendingOnLaunch() }
            } footer: {
                Text("Only a changed installed version/build matching the expected version, build and team is confirmed. Same-version reinstalls and unavailable device evidence remain unverified. Relaunch alone never means success.")
            }
            ForEach(ledger.entries.reversed()) { entry in
                Section(entry.appName) {
                    LabeledContent("Version", value: entry.version)
                    LabeledContent("Status", value: entry.status == .pending ? "Unverified · review Home Screen" : entry.status.rawValue.capitalized)
                    Text(entry.startedAt, style: .date).font(.caption).foregroundStyle(.secondary)
                }
            }
        }.navigationTitle("Install Ledger")
    }
}

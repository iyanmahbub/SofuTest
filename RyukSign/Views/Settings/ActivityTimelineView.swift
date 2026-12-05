//
//  ActivityTimelineView.swift
//  RyukSign
//
//  Visual timestamped activity timeline inspired by BatSign (8yy/BatSign).
//

import SwiftUI

struct ActivityTimelineEvent: Codable, Identifiable, Equatable {
	let id: UUID
	let timestamp: Date
	let category: Category
	let title: String
	let detail: String

	enum Category: String, Codable {
		case updateCheck
		case silentInstall
		case certRenewal
		case selfHeal

		var icon: String {
			switch self {
			case .updateCheck: return "arrow.triangle.2.circlepath"
			case .silentInstall: return "arrow.down.circle.fill"
			case .certRenewal: return "checkmark.seal.fill"
			case .selfHeal: return "wand.and.stars"
			}
		}

		var color: Color {
			switch self {
			case .updateCheck: return .blue
			case .silentInstall: return .green
			case .certRenewal: return .purple
			case .selfHeal: return .orange
			}
		}
	}
}

@MainActor
final class ActivityTimelineStore: ObservableObject {
	static let shared = ActivityTimelineStore()

	@Published private(set) var events: [ActivityTimelineEvent] = []
	private let storageKey = "SofuTest.activityTimeline"

	private init() {
		load()
	}

	func log(_ category: ActivityTimelineEvent.Category, title: String, detail: String = "") {
		let event = ActivityTimelineEvent(
			id: UUID(),
			timestamp: Date(),
			category: category,
			title: title,
			detail: detail
		)
		events.insert(event, at: 0)
		if events.count > 200 {
			events = Array(events.prefix(200))
		}
		save()
	}

	func clear() {
		events.removeAll()
		save()
	}

	private func load() {
		guard let data = UserDefaults.standard.data(forKey: storageKey),
			  let decoded = try? JSONDecoder().decode([ActivityTimelineEvent].self, from: data) else {
			events = []
			return
		}
		events = decoded
	}

	private func save() {
		if let data = try? JSONEncoder().encode(events) {
			UserDefaults.standard.set(data, forKey: storageKey)
		}
	}
}

struct ActivityTimelineView: View {
	@ObservedObject private var store = ActivityTimelineStore.shared

	var body: some View {
		List {
			if store.events.isEmpty {
				ContentUnavailableView(
					.localized("No Activity Yet"),
					systemImage: "clock.arrow.circlepath",
					description: Text(.localized("Background update checks, silent installs, certificate renewals, and Self-Heal events will appear here."))
				)
			} else {
				ForEach(store.events) { event in
					HStack(alignment: .top, spacing: 12) {
						Image(systemName: event.category.icon)
							.foregroundStyle(event.category.color)
							.font(.title3)
							.frame(width: 24)

						VStack(alignment: .leading, spacing: 4) {
							Text(event.title)
								.font(.headline)
							if !event.detail.isEmpty {
								Text(event.detail)
									.font(.subheadline)
									.foregroundStyle(.secondary)
							}
							Text(event.timestamp, style: .relative)
								.font(.caption)
								.foregroundStyle(.tertiary)
						}
					}
					.padding(.vertical, 4)
				}
			}
		}
		.navigationTitle(.localized("Activity Timeline"))
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			if !store.events.isEmpty {
				ToolbarItem(placement: .topBarTrailing) {
					Button(.localized("Clear"), role: .destructive) {
						store.clear()
					}
				}
			}
		}
	}
}

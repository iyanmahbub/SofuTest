//
//  AppPermissionsGridView.swift
//  RyukSign
//
//  Privacy permission badge grid inspired by Quill (NuzProjects/Quill).
//

import SwiftUI

struct AppPermissionItem: Identifiable, Hashable {
	let id: String
	let title: String
	let icon: String
	let description: String

	static let knownKeys: [(key: String, title: String, icon: String)] = [
		("NSLocalNetworkUsageDescription", "Local Network", "network"),
        ("NSLocationAlwaysAndWhenInUseUsageDescription", "Background Location", "location.circle"),
        ("NSCameraUsageDescription", "Camera", "camera.fill"),
		("NSMicrophoneUsageDescription", "Microphone", "mic.fill"),
		("NSLocationWhenInUseUsageDescription", "Location", "location.fill"),
		("NSPhotoLibraryUsageDescription", "Photos", "photo.fill"),
		("NSContactsUsageDescription", "Contacts", "person.crop.circle.fill"),
		("NSFaceIDUsageDescription", "Face ID", "faceid"),
		("NSBluetoothAlwaysUsageDescription", "Bluetooth", "antenna.radiowaves.left.and.right")
	]

	static func parse(from infoPlist: [String: Any]) -> [AppPermissionItem] {
		knownKeys.compactMap { entry in
			guard let desc = infoPlist[entry.key] as? String, !desc.isEmpty else { return nil }
			return AppPermissionItem(id: entry.key, title: entry.title, icon: entry.icon, description: desc)
		}
	}
}

struct AppPermissionsGridView: View {
	let permissions: [AppPermissionItem]

	private let columns = [GridItem(.adaptive(minimum: 110), spacing: 8)]

	var body: some View {
		if !permissions.isEmpty {
			LazyVGrid(columns: columns, spacing: 8) {
				ForEach(permissions) { item in
					HStack(spacing: 6) {
						Image(systemName: item.icon)
							.font(.caption)
							.foregroundStyle(.tint)
						Text(item.title)
							.font(.caption.weight(.medium))
							.lineLimit(1)
					}
					.padding(.horizontal, 10)
					.padding(.vertical, 6)
					.frame(maxWidth: .infinity, alignment: .leading)
					.background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8))
				}
			}
		}
	}
}

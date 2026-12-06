//
//  InAppFileManagerView.swift
//  RyukSign
//
//  ESign-style in-app file browser inspired by Ksign (Nyasami/Ksign).
//

import SwiftUI

struct InAppFileItem: Identifiable {
	let id: URL
	let url: URL
	let name: String
	let isDirectory: Bool
	let size: Int64
}

struct InAppFileManagerView: View {
	let directoryURL: URL

	@State private var sortBySize = false
	@State private var items: [InAppFileItem] = []
	@State private var isNewFolderPresented = false
	@State private var newFolderName = ""

	init(directoryURL: URL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first ?? FileManager.default.temporaryDirectory) {
		self.directoryURL = directoryURL
	}

	var body: some View {
		List {
			if items.isEmpty {
				NativeEmptyStateView(
					.localized("Empty Folder"),
					systemImage: "folder",
					description: Text(.localized("No files or folders in this directory."))
				)
			} else {
				ForEach(items) { item in
					if item.isDirectory {
						NavigationLink {
							InAppFileManagerView(directoryURL: item.url)
						} label: {
							Label(item.name, systemImage: "folder.fill")
						}
					} else {
						HStack {
							Label(item.name, systemImage: icon(for: item.url))
							Spacer()
							Text(ByteCountFormatter.string(fromByteCount: item.size, countStyle: .file))
								.font(.caption)
								.foregroundStyle(.secondary)
						}
					}
				}
				.onDelete(perform: deleteItems)
			}
		}
		.navigationTitle(directoryURL.lastPathComponent)
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("Sort by Name", systemImage: "textformat") { sortBySize = false; reload() }
                    Button("Sort by Size", systemImage: "externaldrive") { sortBySize = true; reload() }
                    Button(.localized("New Folder"), systemImage: "folder.badge.plus") {
                        newFolderName = ""
                        isNewFolderPresented = true
                    }
                } label: { Image(systemName: "ellipsis.circle").accessibilityLabel("Sort & Files") }
			}
		}
		.alert(.localized("New Folder"), isPresented: $isNewFolderPresented) {
			TextField(.localized("Folder Name"), text: $newFolderName)
			Button(.localized("Create")) {
				createFolder()
			}
			Button(.localized("Cancel"), role: .cancel) {}
		}
		.onAppear(perform: reload)
	}

	private func reload() {
		let fm = FileManager.default
		guard let urls = try? fm.contentsOfDirectory(
			at: directoryURL,
			includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey],
			options: [.skipsHiddenFiles]
		) else {
			items = []
			return
		}

		items = urls.map { url in
			let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey])
			return InAppFileItem(
				id: url,
				url: url,
				name: url.lastPathComponent,
				isDirectory: values?.isDirectory ?? false,
				size: Int64(values?.fileSize ?? 0)
			)
		}
		.sorted { lhs, rhs in
			if lhs.isDirectory != rhs.isDirectory { return lhs.isDirectory }
            if sortBySize && lhs.size != rhs.size { return lhs.size > rhs.size }
			return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
		}
	}

	private func createFolder() {
		let clean = newFolderName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, clean != ".", clean != "..", !clean.contains("/"), !clean.contains("\\") else { return }
		let target = directoryURL.appendingPathComponent(clean, isDirectory: true)
		try? FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
		reload()
	}

	private func deleteItems(at offsets: IndexSet) {
		for index in offsets {
			try? FileManager.default.removeItem(at: items[index].url)
		}
		reload()
	}

	private func icon(for url: URL) -> String {
		switch url.pathExtension.lowercased() {
		case "ipa": return "app.badge.fill"
		case "p12": return "key.fill"
		case "mobileprovision": return "checkmark.seal.fill"
		case "dylib", "deb": return "wrench.and.screwdriver.fill"
		case "zip": return "doc.zipper"
		default: return "doc.fill"
		}
	}
}

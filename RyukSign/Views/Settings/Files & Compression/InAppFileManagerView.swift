//
//  InAppFileManagerView.swift
//  RyukSign
//
//  ESign-style in-app file browser inspired by Ksign (Nyasami/Ksign).
//

import SwiftUI
import CoreData
import NimbleViews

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
            if directoryURL.standardizedFileURL == URL.documentsDirectory.standardizedFileURL {
                Section("Managed Library") {
                    NavigationLink("Imported Apps") { InAppFileManagerView(directoryURL: FileManager.default.unsigned) }
                    NavigationLink("Signed Apps") { InAppFileManagerView(directoryURL: FileManager.default.signed) }
                    NavigationLink("Browser / WebDAV Transfer") { WebManagerView() }
                    Text("Managed app, certificate and database files are read-only here. Use Library or Storage for managed deletion.").font(.caption).foregroundStyle(.secondary)
                }
            }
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
                        NavigationLink { SofuLocalFilePreview(url: item.url) } label: {
                        HStack {
							Label(item.name, systemImage: icon(for: item.url))
							Spacer()
							Text(ByteCountFormatter.string(fromByteCount: item.size, countStyle: .file))
								.font(.caption)
								.foregroundStyle(.secondary)
						}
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
        guard !SofuLocalFileSafety.isProtected(target) else { Toast.error("Managed directories are read-only here."); return }
        guard StorageWorkLease.withCleanup({ try? FileManager.default.createDirectory(at: target, withIntermediateDirectories: true) }) else {
            Toast.error("Wait for active file work to finish."); return
        }
		reload()
	}

	private func deleteItems(at offsets: IndexSet) {
        let urls = offsets.compactMap { items.indices.contains($0) ? items[$0].url : nil }
        guard !urls.isEmpty, urls.allSatisfy({ !SofuLocalFileSafety.isProtected($0) }) else {
            Toast.error("Managed files cannot be deleted here. Use Library or Storage."); return
        }
        DestructiveConfirm.present(title: "Delete \(urls.count) Files?", message: "These local files will be removed.") {
            guard StorageWorkLease.withCleanup({
                for url in urls where !SofuLocalFileSafety.isProtected(url) { try? FileManager.default.removeItem(at: url) }
            }) else { Toast.error("Wait for active import, signing or download work to finish."); return }
            reload()
        }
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


enum SofuLocalFileSafety {
    static func isProtected(_ url: URL) -> Bool {
        let path = url.resolvingSymlinksInPath().standardizedFileURL.path
        let fm = FileManager.default
        let roots = [fm.signed, fm.unsigned, fm.certificates, fm.tweaksLibrary, fm.entitlementsLibrary] + Storage.shared.container.persistentStoreDescriptions.compactMap(\.url)
        if roots.contains(where: { root in
            let protected = root.resolvingSymlinksInPath().standardizedFileURL.path
            return path == protected || path.hasPrefix(protected + "/") || protected.hasPrefix(path + "/")
        }) { return true }
        return ["sqlite", "sqlite-wal", "sqlite-shm"].contains(url.pathExtension.lowercased())
    }
}

private struct SofuLocalFilePreview: View {
    let url: URL
    @State private var text = "Loading bounded preview…"
    var body: some View {
        Group {
            if ["ipa", "tipa", "zip"].contains(url.pathExtension.lowercased()) { IPAExplorerView(initialURL: url) }
            else {
                ScrollView { Text(text).font(.caption.monospaced()).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading).padding() }
                    .navigationTitle(url.lastPathComponent)
                    .task(id: url) {
                        text = await Task.detached(priority: .utility) {
                            do {
                                guard let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize, size <= 2 * 1024 * 1024 else { return "Preview limited to files of 2 MB or less." }
                                let handle = try FileHandle(forReadingFrom: url)
                                defer { try? handle.close() }
                                let data = try handle.read(upToCount: 2 * 1024 * 1024 + 1) ?? Data()
                                guard data.count <= 2 * 1024 * 1024 else { return "File exceeds preview limit." }
                                if url.pathExtension.lowercased() == "plist" {
                                    let value = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
                                    let xml = try PropertyListSerialization.data(fromPropertyList: value, format: .xml, options: 0)
                                    return String(data: xml, encoding: .utf8) ?? "Unsupported plist encoding"
                                }
                                return String(data: data, encoding: .utf8) ?? data.prefix(4096).map { String(format: "%02x", $0) }.joined(separator: " ")
                            } catch { return error.localizedDescription }
                        }.value
                    }
            }
        }
    }
}

//
//  LiveContainerManager.swift
//  RyukSign
//
//  Ported from huzaifah1530-bot/SideKick
//

import Foundation
import UIKit

struct LiveContainerGuestApp: Identifiable, Hashable {
    var id: String { bundleID }
    var bundleID: String
    var displayName: String
    var version: String
    var build: String
    var folderURL: URL
}

@MainActor
final class LiveContainerManager: ObservableObject {
    static let shared = LiveContainerManager()

    @Published private(set) var guestApps: [LiveContainerGuestApp] = []
    @Published private(set) var isScanning = false
    @Published var errorMessage: String?
    @Published private(set) var isExporting = false

    private static let bookmarkKey = "SofuTest.liveContainer.bookmark"

    private init() {
        scanSavedFolder()
    }

    var hasSavedFolder: Bool {
        UserDefaults.standard.data(forKey: Self.bookmarkKey) != nil
    }

    func saveFolderBookmark(_ url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        do {
            let data = try url.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil)
            UserDefaults.standard.set(data, forKey: Self.bookmarkKey)
            errorMessage = nil
            scanSavedFolder()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func scanSavedFolder() {
        guard let data = UserDefaults.standard.data(forKey: Self.bookmarkKey) else {
            guestApps = []
            return
        }
        var isStale = false
        guard let url = try? URL(resolvingBookmarkData: data, options: [], relativeTo: nil, bookmarkDataIsStale: &isStale) else {
            errorMessage = .localized("Unable to resolve LiveContainer folder bookmark.")
            return
        }
        isScanning = true
        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed { url.stopAccessingSecurityScopedResource() }
            isScanning = false
        }

        do {
            let contents = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles])
            var found: [LiveContainerGuestApp] = []
            for item in contents where item.pathExtension == "app" {
                let infoURL = item.appendingPathComponent("Info.plist")
                guard let plistData = try? Data(contentsOf: infoURL),
                      let plist = try? PropertyListSerialization.propertyList(from: plistData, format: nil) as? [String: Any],
                      let bundleID = plist["CFBundleIdentifier"] as? String else { continue }
                let name = (plist["CFBundleDisplayName"] as? String) ?? (plist["CFBundleName"] as? String) ?? item.deletingPathExtension().lastPathComponent
                let version = (plist["CFBundleShortVersionString"] as? String) ?? "1.0"
                let build = (plist["CFBundleVersion"] as? String) ?? "1"
                found.append(LiveContainerGuestApp(bundleID: bundleID, displayName: name, version: version, build: build, folderURL: item))
            }
            guestApps = found.sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func launch(app: LiveContainerGuestApp) {
        let encoded = app.bundleID.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? app.bundleID
        if let url = URL(string: "livecontainer://livecontainer-launch?bundle-id=\(encoded)") {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Multi-slot export (does not guarantee compatibility or unlimited iOS resources)
extension LiveContainerManager {
    enum Slot: String, CaseIterable, Identifiable {
        case primary = "livecontainer", second = "livecontainer2", third = "livecontainer3"
        var id: String { rawValue }
        var title: String {
            switch self { case .primary: return "LiveContainer"; case .second: return "LiveContainer2"; case .third: return "LiveContainer3" }
        }
    }

    func send(_ app: AppInfoPresentable, to slot: Slot) async {
        guard !isExporting else { return }
        isExporting = true
        defer { isExporting = false }
        do {
            let ipa = try await LocalIPAHandoff.shared.prepare(app: app)
            var components = URLComponents()
            components.scheme = slot.rawValue
            components.host = "install"
            components.queryItems = [URLQueryItem(name: "url", value: ipa.absoluteString)]
            guard let url = components.url, await UIApplication.shared.open(url) else {
                LocalIPAHandoff.shared.stop()
                errorMessage = "Could not open \(slot.title). Install and trust that slot first, or export the IPA using Files."
                return
            }
            errorMessage = nil
        } catch { errorMessage = error.localizedDescription }
    }
}

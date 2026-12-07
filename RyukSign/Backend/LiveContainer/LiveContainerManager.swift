//
//  LiveContainerManager.swift
//  RyukSign
//
//  Read-only container integration; see Docs/NATIVE-INTEGRATIONS.md.
//

import Foundation
import UIKit

struct LiveContainerGuestApp: Identifiable, Hashable {
    var id: String { folderURL.lastPathComponent }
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
    @Published private(set) var isFetchingCompanion = false
    @Published private(set) var companionMessage: String?

    @Published private(set) var pinnedIDs = Set(UserDefaults.standard.stringArray(forKey: "SufoStore.guestPins") ?? [])
    var pinnedApps: [LiveContainerGuestApp] { guestApps.filter { pinnedIDs.contains($0.id) } }

    func togglePin(_ app: LiveContainerGuestApp) {
        if !pinnedIDs.insert(app.id).inserted { pinnedIDs.remove(app.id) }
        UserDefaults.standard.set(pinnedIDs.sorted(), forKey: "SufoStore.guestPins")
    }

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
            guard url.lastPathComponent == "Applications" else {
                errorMessage = "Select the container’s Applications folder."
                return
            }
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
            guestApps = []
            errorMessage = .localized("Unable to resolve LiveContainer folder bookmark.")
            return
        }
        guestApps = []
        isScanning = true
        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed { url.stopAccessingSecurityScopedResource() }
            isScanning = false
        }

        do {
            guard url.lastPathComponent == "Applications" else {
                errorMessage = "Select the container’s Applications folder again."
                return
            }
            if isStale {
                let renewed = try url.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil)
                UserDefaults.standard.set(renewed, forKey: Self.bookmarkKey)
            }
            let contents = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles])
            var found: [LiveContainerGuestApp] = []
            for item in contents where item.pathExtension == "app" {
                guard let values = try? item.resourceValues(forKeys: [.isSymbolicLinkKey, .isDirectoryKey]), values.isSymbolicLink != true, values.isDirectory == true,
                      let plist = Self.readMetadata(item.appendingPathComponent("Info.plist")) else { continue }
                let supplementalURL = item.appendingPathComponent("LCAppInfo.plist")
                let metadata = Self.readMetadata(supplementalURL)
                if FileManager.default.fileExists(atPath: supplementalURL.path), metadata == nil { continue }
                let supplemental = metadata ?? [:]
                guard let app = Self.parseGuest(folder: item, info: plist, supplemental: supplemental) else { continue }
                found.append(app)
            }
            guestApps = found.sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private static func readMetadata(_ url: URL) -> [String: Any]? {
        guard let values = try? url.resourceValues(forKeys: [.isSymbolicLinkKey, .isRegularFileKey, .fileSizeKey]),
              values.isSymbolicLink != true, values.isRegularFile == true,
              let size = values.fileSize, size > 0, size <= 1_048_576,
              let data = try? Data(contentsOf: url), data.count <= 1_048_576 else { return nil }
        return (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [String: Any]
    }

    static func parseGuest(folder: URL, info: [String: Any], supplemental: [String: Any]) -> LiveContainerGuestApp? {
        guard info["LCBundleIdentifier"] == nil else { return nil }
        let usesContainerID = supplemental["doUseLCBundleId"] as? Bool == true
        let identifier = usesContainerID
            ? supplemental["LCOrignalBundleIdentifier"] as? String
            : info["CFBundleIdentifier"] as? String
        guard let identifier, !identifier.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let build = info["CFBundleVersion"] as? String ?? "Unknown"
        let version = info["CFBundleShortVersionString"] as? String ?? build
        let name = info["CFBundleDisplayName"] as? String ?? info["CFBundleName"] as? String ?? folder.deletingPathExtension().lastPathComponent
        return LiveContainerGuestApp(bundleID: identifier, displayName: name, version: version, build: build, folderURL: folder)
    }

    static func launchURL(folder: String) -> URL? {
        guard folder.hasSuffix(".app"), folder != ".app", !folder.contains("/"), !folder.contains("\\") else { return nil }
        var components = URLComponents()
        components.scheme = "livecontainer"
        components.host = "livecontainer-launch"
        components.queryItems = [URLQueryItem(name: "bundle-name", value: folder)]
        return components.url
    }

    func launch(app: LiveContainerGuestApp) {
        guard guestApps.contains(where: { $0.folderURL == app.folderURL }), let url = Self.launchURL(folder: app.folderURL.lastPathComponent) else {
            errorMessage = "Rescan the Container folder before launching this app."
            return
        }
        UIApplication.shared.open(url) { [weak self] accepted in
            if !accepted { Task { @MainActor in self?.errorMessage = "The Container app did not accept the launch request." } }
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

// MARK: - Companion quick-fetch (additive; guest scanning and exports are unchanged)
extension LiveContainerManager {
    enum CompanionChannel: String { case stable, nightly }

    private struct CompanionRelease: Decodable {
        struct Asset: Decodable {
            let name: String
            let browser_download_url: String
        }
        let tag_name: String
        let prerelease: Bool
        let draft: Bool
        let published_at: String?
        let assets: [Asset]
    }

    func fetchCompanion(_ channel: CompanionChannel) async {
        guard !isFetchingCompanion else { return }
        isFetchingCompanion = true
        companionMessage = .localized("Checking upstream releases…")
        defer { isFetchingCompanion = false }
        do {
            guard let endpoint = URL(string: "https://api.github.com/repos/LiveContainer/LiveContainer/releases?per_page=30") else { return }
            var request = URLRequest(url: endpoint, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 25)
            request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200, data.count <= 5 * 1024 * 1024 else {
                companionMessage = .localized("Release service unavailable or rate limited. Try again later.")
                return
            }
            let releases = try JSONDecoder().decode([CompanionRelease].self, from: data)
            let candidates = releases.filter { release in
                let nightly = release.prerelease || release.tag_name.localizedCaseInsensitiveContains("nightly")
                return !release.draft && (channel == .nightly ? nightly : !nightly)
            }.sorted { ($0.published_at ?? "") > ($1.published_at ?? "") }
            for release in candidates {
                guard let asset = release.assets.first(where: { $0.name == "LiveContainer+SideStore.ipa" }),
                      let url = URL(string: asset.browser_download_url),
                      url.scheme == "https", url.host == "github.com", url.user == nil, url.password == nil,
                      url.port == nil, url.query == nil, url.fragment == nil,
                      url.path.hasPrefix("/LiveContainer/LiveContainer/releases/download/"),
                      url.lastPathComponent == "LiveContainer+SideStore.ipa" else { continue }
                _ = DownloadManager.shared.startDownload(from: url, id: "SofuCompanion_\(UUID().uuidString)")
                companionMessage = "\(release.tag_name): " + .localized("Download requested. Follow progress in Library; signing and installation are separate steps.")
                return
            }
            companionMessage = .localized("No combined LiveContainer + SideStore IPA is published for this channel.")
        } catch {
            companionMessage = .localized("Could not load companion releases. Check your connection and try again.")
        }
    }

    func fetchZeusCompanion() {
        // Publisher-linked release at getzeus.app; do not scrape or execute remote scripts.
        guard let url = URL(string: "https://repo.getzeus.app/assets/apps/zeus/Zeus-3.6-25.ipa") else { return }
        _ = DownloadManager.shared.startDownload(from: url, id: "SofuCompanion_\(UUID().uuidString)")
        companionMessage = .localized("Zeus 3.6 download requested. Visit getzeus.app for newer releases. Signing and installation are separate steps.")
    }
}

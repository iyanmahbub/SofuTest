//
//  GitHubReleaseService.swift
//  RyukSign
//
//  Ported from huzaifah1530-bot/SideKick
//

import Foundation

struct GitHubReleaseAssetItem: Identifiable, Hashable {
    var id: String
    var name: String
    var downloadURL: URL
    var size: Int64
    var versionTag: String
    var runID: Int?
}

enum GitHubReleaseService {
    static func parseRepoSlug(from urlString: String) -> String? {
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme?.lowercased() == "https", url.host?.lowercased() == "github.com",
              url.user == nil, url.password == nil, url.query == nil, url.fragment == nil else {
            return nil
        }
        let parts = url.pathComponents.filter { $0 != "/" }
        guard parts.count >= 2, parts.prefix(2).allSatisfy({ $0.range(of: "^[A-Za-z0-9_.-]+$", options: .regularExpression) != nil && $0 != "." && $0 != ".." }) else { return nil }
        return "\(parts[0])/\(parts[1].replacingOccurrences(of: ".git", with: ""))"
    }

    static func fetchReleases(repoSlug: String, wildcard: String = "*.ipa") async throws -> [GitHubReleaseAssetItem] {
        guard repoSlug.range(of: "^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", options: .regularExpression) != nil,
              !repoSlug.split(separator: "/").contains(where: { $0 == "." || $0 == ".." }),
              let url = URL(string: "https://api.github.com/repos/\(repoSlug)/releases?per_page=10") else {
            return []
        }
        var request = URLRequest(url: url)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        if let token = await GitHubTokenManager.shared.token(for: repoSlug) {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let (data, _) = try await URLSession.shared.data(for: request)
        guard let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return []
        }
        var items: [GitHubReleaseAssetItem] = []
        for release in json {
            let tag = release["tag_name"] as? String ?? "latest"
            let assets = release["assets"] as? [[String: Any]] ?? []
            for asset in assets {
                guard let name = asset["name"] as? String,
                      let urlStr = asset["browser_download_url"] as? String,
                      let dlURL = URL(string: urlStr),
                      _matchesWildcard(name, pattern: wildcard) else { continue }
                let size = (asset["size"] as? NSNumber)?.int64Value ?? 0
                let id = "\(asset["id"] ?? UUID().uuidString)"
                items.append(GitHubReleaseAssetItem(id: id, name: name, downloadURL: dlURL, size: size, versionTag: tag, runID: nil))
            }
        }
        return items
    }

    private static func _matchesWildcard(_ text: String, pattern: String) -> Bool {
        let escaped = NSRegularExpression.escapedPattern(for: pattern)
            .replacingOccurrences(of: "\\*", with: ".*")
            .replacingOccurrences(of: "\\?", with: ".")
        return text.range(of: "^\(escaped)$", options: [.regularExpression, .caseInsensitive]) != nil
    }
}

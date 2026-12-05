// SPDX-License-Identifier: GPL-3.0-or-later
// Independent public HTML link discovery. TeleStore (yazdipour, MIT) is a design reference.
import Foundation

enum SofuPublicTelegramCatalog {
    enum Failure: LocalizedError {
        case invalidChannel, invalidResponse, tooLarge
        var errorDescription: String? {
            switch self {
            case .invalidChannel: return "Use a public https://t.me/s/channel URL (letters, digits and underscores only)."
            case .invalidResponse: return "The public channel page could not be loaded. Private channels, login and Telegram attachment downloads are unsupported."
            case .tooLarge: return "Channel HTML exceeded the 2 MB inspection limit."
            }
        }
    }
    static func channelURL(_ raw: String) -> URL? {
        guard let url = URL(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)), url.scheme == "https", url.host == "t.me", url.user == nil, url.password == nil, url.port == nil,
              url.query == nil, url.fragment == nil else { return nil }
        let parts = url.path.split(separator: "/")
        guard parts.count == 2, parts[0] == "s", parts[1].count >= 5, parts[1].count <= 32,
              parts[1].range(of: "^[A-Za-z][A-Za-z0-9_]+$", options: .regularExpression) != nil else { return nil }
        return url
    }
    static func links(in html: String) throws -> [URL] {
        guard html.utf8.count <= 2 * 1024 * 1024 else { throw Failure.tooLarge }
        let expression = try NSRegularExpression(pattern: #"href\s*=\s*["'](https://[^"'<>\s]+)["']"#, options: .caseInsensitive)
        var seen = Set<URL>()
        return expression.matches(in: html, range: NSRange(html.startIndex..., in: html)).compactMap { match in
            guard let range = Range(match.range(at: 1), in: html), let url = URL(string: String(html[range]).replacingOccurrences(of: "&amp;", with: "&")),
                  url.scheme == "https", url.host != nil, url.user == nil, url.password == nil,
                  url.pathExtension.lowercased() == "ipa", seen.insert(url).inserted else { return nil }
            return url
        }
    }
    static func fetch(_ raw: String) async throws -> [URL] {
        guard let url = channelURL(raw) else { throw Failure.invalidChannel }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 20
        configuration.httpCookieStorage = nil; configuration.urlCredentialStorage = nil
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        let (bytes, response) = try await session.bytes(from: url)
        guard let response = response as? HTTPURLResponse, response.statusCode == 200, response.url?.host == "t.me", response.url?.scheme == "https", response.mimeType == "text/html" else { throw Failure.invalidResponse }
        var data = Data()
        for try await byte in bytes {
            try Task.checkCancellation()
            guard data.count < 2 * 1024 * 1024 else { throw Failure.tooLarge }
            data.append(byte)
        }
        return try links(in: String(decoding: data, as: UTF8.self))
    }
}

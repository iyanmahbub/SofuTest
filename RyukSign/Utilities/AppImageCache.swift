// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation
import CryptoKit
import SwiftUI
import UIKit
import ImageIO

actor AppImageCache {
    static let shared = AppImageCache()
    private let memory = NSCache<NSURL, NSData>()
    private let directory: URL
    private let session: URLSession
    private var pending: [URL: Task<Data, Error>] = [:]
    private let maximumImageBytes = 12 * 1024 * 1024
    init() {
        directory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("SofuModularImages", isDirectory: true)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpCookieStorage = nil
        configuration.urlCredentialStorage = nil
        configuration.timeoutIntervalForRequest = 25
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        session = URLSession(configuration: configuration)
        memory.totalCostLimit = 32 * 1024 * 1024
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }
    func data(for url: URL) async throws -> Data {
        guard url.scheme?.lowercased() == "https", url.host != nil, url.user == nil, url.password == nil else { throw URLError(.unsupportedURL) }
        if let cached = memory.object(forKey: url as NSURL) { return cached as Data }
        let path = directory.appendingPathComponent(SHA256.hash(data: Data(url.absoluteString.utf8)).map { String(format: "%02x", $0) }.joined())
        if let cached = try? Data(contentsOf: path), cached.count <= maximumImageBytes {
            memory.setObject(cached as NSData, forKey: url as NSURL, cost: cached.count)
            return cached
        }
        if let task = pending[url] { return try await task.value }
        let session = session
        let limit = maximumImageBytes
        let task = Task<Data, Error> {
            let (bytes, response) = try await session.bytes(from: url)
            guard let response = response as? HTTPURLResponse, (200...299).contains(response.statusCode), response.url?.scheme == "https", response.mimeType?.hasPrefix("image/") == true, response.expectedContentLength <= Int64(limit) else { throw URLError(.badServerResponse) }
            var data = Data()
            for try await byte in bytes {
                guard data.count < limit else { throw URLError(.dataLengthExceedsMaximum) }
                data.append(byte)
            }
            return data
        }
        pending[url] = task
        defer { pending[url] = nil }
        let data = try await task.value
        memory.setObject(data as NSData, forKey: url as NSURL, cost: data.count)
        try? data.write(to: path, options: .atomic)
        trimDisk()
        return data
    }
    private func trimDisk() {
        let keys: Set<URLResourceKey> = [.fileSizeKey, .contentModificationDateKey]
        let urls = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: Array(keys))) ?? []
        let entries = urls.map { ($0, try? $0.resourceValues(forKeys: keys)) }.sorted { ($0.1?.contentModificationDate ?? .distantPast) < ($1.1?.contentModificationDate ?? .distantPast) }
        var size = entries.reduce(0) { $0 + ($1.1?.fileSize ?? 0) }
        for (url, values) in entries where size > 80 * 1024 * 1024 {
            if (try? FileManager.default.removeItem(at: url)) != nil { size -= values?.fileSize ?? 0 }
        }
    }
}

struct SofuCachedImage: View {
    let url: URL?
    @State private var image: UIImage?
    var body: some View {
        Group {
            if let image { Image(uiImage: image).resizable().scaledToFill() }
            else {
                RoundedRectangle(cornerRadius: 14).fill(LinearGradient(colors: [.accentColor, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay { Image(systemName: "app.fill").font(.title2).foregroundStyle(.white) }
            }
        }.clipped().task(id: url) {
            image = nil
            guard let url else { return }
            if let data = try? await AppImageCache.shared.data(for: url), !Task.isCancelled { image = SofuImageDecoder.thumbnail(data) }
        }
    }
}

// Decode bounded thumbnails rather than expanding arbitrary source dimensions in memory.
enum SofuImageDecoder {
    static func thumbnail(_ data: Data) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceThumbnailMaxPixelSize: 1200,
                kCGImageSourceCreateThumbnailWithTransform: true
              ] as CFDictionary) else { return nil }
        return UIImage(cgImage: image)
    }
}

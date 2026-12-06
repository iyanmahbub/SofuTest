// SPDX-License-Identifier: GPL-3.0-or-later
// Original read-only inspector; inspiration: raynmahbub/VexSign, iCrazeiOS/AppInspect.
import SwiftUI
import ZIPFoundation
import UniformTypeIdentifiers

struct SofuIPAEntry: Identifiable, Sendable {
    var id: String { path }
    let path: String
    let bytes: UInt64
}

enum SofuIPAInspection {
    enum Failure: LocalizedError {
        case invalid, tooLarge, tooManyEntries
        var errorDescription: String? {
            switch self {
            case .invalid: return "The archive is invalid or contains an unsafe path."
            case .tooLarge: return "Preview is limited to regular files no larger than 2 MB."
            case .tooManyEntries: return "Archive inspection is limited to 20,000 entries."
            }
        }
    }
    static func entries(at url: URL) throws -> [SofuIPAEntry] {
        let archive = try Archive(url: url, accessMode: .read)
        var result: [SofuIPAEntry] = []
        for entry in archive {
            guard result.count < 20_000 else { throw Failure.tooManyEntries }
            guard !entry.path.hasPrefix("/"), !entry.path.contains("\\"), !entry.path.split(separator: "/").contains("..") else { throw Failure.invalid }
            result.append(SofuIPAEntry(path: entry.path, bytes: UInt64(entry.uncompressedSize)))
        }
        return result.sorted { $0.path < $1.path }
    }
    static func preview(at url: URL, path: String) throws -> Data {
        let archive = try Archive(url: url, accessMode: .read)
        guard let entry = archive[path], entry.type == .file, entry.uncompressedSize <= 2 * 1024 * 1024 else { throw Failure.tooLarge }
        var data = Data()
        _ = try archive.extract(entry) { chunk in
            guard data.count + chunk.count <= 2 * 1024 * 1024 else { throw Failure.tooLarge }
            data.append(chunk)
        }
        return data
    }
}

struct IPAExplorerView: View {
    var initialURL: URL? = nil
    @State private var url: URL?
    @State private var entries: [SofuIPAEntry] = []
    @State private var query = ""
    @State private var showingReport = false
    @State private var importing = false
    @State private var busy = false
    @State private var error: String?
    var body: some View {
        VStack(spacing: 0) {
            Picker("Explorer section", selection: $showingReport) { Text("Files").tag(false); Text("Audit Report").tag(true) }
                .pickerStyle(.segmented).padding()
            if showingReport, let url { IPAInspectorReportView(url: url) } else {
        List {
            Section {
                if initialURL == nil { Button("Choose IPA archive") { importing = true }.disabled(busy) }
                if busy { ProgressView("Inspecting directory…") }
                if let url { Text(url.lastPathComponent).font(.caption) }
                if let error { Text(error).foregroundStyle(.red) }
                Text("Read-only. No extraction to disk, execution, signature validation or malware verdict. Select Info.plist for permissions, URL schemes and metadata; binary previews show a bounded hex sample.").font(.caption)
            }
            Section("Archive entries") {
                ForEach(entries.filter { query.isEmpty || $0.path.localizedCaseInsensitiveContains(query) }) { entry in
                    if let url {
                        NavigationLink { SofuIPAEntryPreview(url: url, entry: entry) } label: {
                            VStack(alignment: .leading) { Text(entry.path).font(.caption); Text(ByteCountFormatter.string(fromByteCount: Int64(entry.bytes), countStyle: .file)).font(.caption2).foregroundStyle(.secondary) }
                        }
                    }
                }
            }
            }
        }
        }.navigationTitle("IPA Explorer").searchable(text: $query)
            .task { if let initialURL, url == nil { await load(initialURL) } }
            .fileImporter(isPresented: $importing, allowedContentTypes: [UTType(filenameExtension: "ipa") ?? .archive, .zip]) { result in
                switch result {
                case .success(let selected): Task { await load(selected) }
                case .failure(let failure): error = failure.localizedDescription
                }
            }
    }
    private func load(_ selected: URL) async {
        guard !busy else { return }
        busy = true; error = nil; entries = []; url = nil
        defer { busy = false }
        let scoped = selected.startAccessingSecurityScopedResource()
        defer { if scoped { selected.stopAccessingSecurityScopedResource() } }
        do {
            entries = try await Task.detached(priority: .userInitiated) { try SofuIPAInspection.entries(at: selected) }.value
            url = selected
        } catch { self.error = error.localizedDescription }
    }
}

private struct SofuIPAEntryPreview: View {
    let url: URL
    let entry: SofuIPAEntry
    @State private var text = "Loading…"
    @State private var image: UIImage?
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let image { Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 300) }
                Text(text).font(.system(.caption, design: .monospaced)).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
            }.padding()
        }.navigationTitle((entry.path as NSString).lastPathComponent)
            .task {
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                do {
                    let data = try await Task.detached { try SofuIPAInspection.preview(at: url, path: entry.path) }.value
                    if let plist = try? PropertyListSerialization.propertyList(from: data, format: nil),
                       let xml = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) {
                        text = String(decoding: xml, as: UTF8.self)
                    } else {
                        if data.count < 1024 * 1024 { image = SofuImageDecoder.thumbnail(data) }
                        text = data.prefix(4096).enumerated().map { index, byte in String(format: "%02x%@", byte, index % 16 == 15 ? "\n" : " ") }.joined()
                        if data.count > 4096 { text += "\n… first 4096 bytes only" }
                    }
                } catch { text = error.localizedDescription }
            }
    }
}

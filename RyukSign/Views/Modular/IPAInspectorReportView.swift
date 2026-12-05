// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import ZIPFoundation

struct SofuIPAAuditReport: Sendable {
    var bundleID: String
    var minimumOS: String
    var permissions: [String]
    var schemes: [String]
    var frameworks: [String]
    var trackerHints: [String]
    var architecture: String
}

enum SofuIPAReportEngine {
    private enum PrefixStop: Error { case complete }
    static func headerArchitecture(_ data: Data) -> String {
        func word(_ offset: Int, little: Bool) -> UInt32? {
            guard offset >= 0, offset + 4 <= data.count else { return nil }
            return (0..<4).reduce(UInt32(0)) { $0 | UInt32(data[offset + $1]) << UInt32((little ? $1 : 3 - $1) * 8) }
        }
        guard let magic = word(0, little: false) else { return "Unknown · truncated header" }
        if magic == 0xcffaedfe || magic == 0xfeedfacf {
            return word(4, little: magic == 0xcffaedfe) == 0x0100000c ? "arm64 declared · thin Mach-O header" : "No arm64 CPU type in thin Mach-O header"
        }
        let fat = [UInt32(0xcafebabe), 0xcafebabf, 0xbebafeca, 0xbfbafeca]
        guard fat.contains(magic) else { return "Unknown · unsupported executable header" }
        let little = magic == 0xbebafeca || magic == 0xbfbafeca
        let stride = (magic == 0xcafebabf || magic == 0xbfbafeca) ? 32 : 20
        guard let count = word(4, little: little), count > 0, count <= 64, 8 + Int(count) * stride <= data.count else { return "Unknown · malformed fat header" }
        for index in 0..<Int(count) where word(8 + index * stride, little: little) == 0x0100000c {
            return "arm64 declared · universal Mach-O slice table (slice contents not verified)"
        }
        return "No arm64 CPU type in universal slice table"
    }
    static func inspect(_ url: URL) throws -> SofuIPAAuditReport {
        let entries = try SofuIPAInspection.entries(at: url)
        let roots = entries.filter { $0.path.range(of: #"^Payload/[^/]+\.app/Info\.plist$"#, options: .regularExpression) != nil }
        guard roots.count == 1, let infoPath = roots.first?.path else { throw SofuIPAInspection.Failure.invalid }
        let infoData = try SofuIPAInspection.preview(at: url, path: infoPath)
        guard let plist = try PropertyListSerialization.propertyList(from: infoData, format: nil) as? [String: Any] else { throw SofuIPAInspection.Failure.invalid }
        let prefix = String(infoPath.dropLast("Info.plist".count))
        let frameworks = Array(Set(entries.compactMap { entry -> String? in
            guard entry.path.hasPrefix(prefix + "Frameworks/") else { return nil }
            let relative = String(entry.path.dropFirst((prefix + "Frameworks/").count))
            guard let name = relative.split(separator: "/").first.map(String.init), name.hasSuffix(".framework") || name.hasSuffix(".dylib") else { return nil }
            return name
        })).sorted()
        let knownHints = ["firebaseanalytics", "fbsdk", "appsflyer", "adjust", "amplitude", "mixpanel", "onesignal"]
        let hints = frameworks.filter { name in knownHints.contains { name.lowercased().contains($0) } }
        let permissions = plist.keys.filter { $0.hasPrefix("NS") && $0.hasSuffix("UsageDescription") }.sorted().map { "\($0): \(String(describing: plist[$0] ?? ""))" }
        let schemes = ((plist["CFBundleURLTypes"] as? [[String: Any]]) ?? []).flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }.sorted()
        var architecture = "Unknown · CFBundleExecutable missing or unsafe"
        if let executable = plist["CFBundleExecutable"] as? String, !executable.isEmpty, !executable.contains("/"), !executable.contains("\\"), executable != ".", executable != ".." {
            let archive = try Archive(url: url, accessMode: .read)
            if let entry = archive[prefix + executable], entry.type == .file {
                var header = Data()
                do {
                    _ = try archive.extract(entry, bufferSize: 65536, skipCRC32: true) { chunk in
                        header.append(chunk.prefix(max(0, 65536 - header.count)))
                        if header.count >= 65536 { throw PrefixStop.complete }
                    }
                } catch PrefixStop.complete { /* Deliberately bounded header read; no full-file CRC claim. */ }
                architecture = headerArchitecture(header)
            }
        }
        return SofuIPAAuditReport(bundleID: plist["CFBundleIdentifier"] as? String ?? "Unknown", minimumOS: plist["MinimumOSVersion"] as? String ?? "Not declared", permissions: permissions, schemes: schemes, frameworks: Array(frameworks.prefix(500)), trackerHints: hints, architecture: architecture)
    }
}

struct IPAInspectorReportView: View {
    let url: URL
    @State private var report: SofuIPAAuditReport?
    @State private var error: String?
    var body: some View {
        List {
            Section { Text("Read-only metadata audit, not a malware verdict. Tracker hints are framework-name heuristics, not proof of tracking. Mach-O headers do not validate complete slices, signatures or entitlements.").font(.caption) }
            if let report {
                Section("App metadata") {
                    LabeledContent("Bundle ID", value: report.bundleID)
                    LabeledContent("Minimum iOS", value: report.minimumOS)
                    Text(report.architecture)
                }
                rows("Privacy usage descriptions", values: report.permissions)
                rows("Registered URL schemes", values: report.schemes)
                rows("Embedded frameworks / dylibs (up to 500)", values: report.frameworks)
                rows("Potential analytics / tracker frameworks", values: report.trackerHints)
            } else if let error { Text(error).foregroundStyle(.red) }
            else { ProgressView("Auditing archive…") }
        }.task(id: url) {
            report = nil; error = nil
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            do {
                let result = try await Task.detached(priority: .userInitiated) { try SofuIPAReportEngine.inspect(url) }.value
                if !Task.isCancelled { report = result }
            } catch { if !Task.isCancelled { self.error = error.localizedDescription } }
        }
    }
    private func rows(_ title: String, values: [String]) -> some View {
        Section(title) {
            if values.isEmpty { Text("None found in inspected metadata").foregroundStyle(.secondary) }
            ForEach(Array(values.enumerated()), id: \.offset) { _, value in Text(value).font(.caption).textSelection(.enabled) }
        }
    }
}

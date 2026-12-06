// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import NimbleViews
import ZIPFoundation
import CryptoKit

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

// Independent local metadata review. No ForgeSign application source is reused.
struct SofuPreSignRow: Identifiable, Sendable {
    var id: String { path }
    let path: String
    let bundleID: String
    let architecture: String
    let encrypted: Bool?
    let issues: [String]
    let missingGroups: Bool
    let profileExpiry: Date?
}

struct SofuPreSignProfile: Sendable {
    let identifier: String
    let team: String
    let groups: [String]
    let expiration: Date
}

enum SofuPreSignAudit {
    static func facts(at url: URL) -> (String, Bool?) {
        guard let file = try? FileHandle(forReadingFrom: url) else { return ("Unreadable executable", nil) }
        defer { try? file.close() }
        guard let header = try? file.read(upToCount: 65536), header.count >= 32 else { return ("Truncated executable", nil) }
        let architecture = SofuIPAReportEngine.headerArchitecture(header)
        var offsets: [UInt64] = [0]
        if let magic = MachOReader.u32(header, at: 0, bigEndian: true), [0xcafebabe, 0xcafebabf, 0xbebafeca, 0xbfbafeca].contains(magic) {
            let big = magic == 0xcafebabe || magic == 0xcafebabf
            let wide = magic == 0xcafebabf || magic == 0xbfbafeca
            guard let count = MachOReader.u32(header, at: 4, bigEndian: big), count > 0, count <= 64 else { return (architecture, nil) }
            offsets = []
            for index in 0..<Int(count) {
                let start = 8 + index * (wide ? 32 : 20) + 8
                guard let first = MachOReader.u32(header, at: start, bigEndian: big) else { return (architecture, nil) }
                if wide {
                    guard let second = MachOReader.u32(header, at: start + 4, bigEndian: big) else { return (architecture, nil) }
                    offsets.append(big ? UInt64(first) << 32 | UInt64(second) : UInt64(second) << 32 | UInt64(first))
                } else { offsets.append(UInt64(first)) }
            }
        }
        var unknown = false
        var cpus = Set<String>()
        for offset in offsets {
            guard (try? file.seek(toOffset: offset)) != nil, let data = try? file.read(upToCount: 65536), data.count >= 28 else { unknown = true; continue }
            guard let magic = MachOReader.u32(data, at: 0, bigEndian: false), [0xfeedfacf, 0xcffaedfe, 0xfeedface, 0xcefaedfe].contains(magic) else { unknown = true; continue }
            let big = magic == 0xcffaedfe || magic == 0xcefaedfe
            let wide = magic == 0xfeedfacf || magic == 0xcffaedfe
            let cpu = MachOReader.u32(data, at: 4, bigEndian: big) ?? 0
            cpus.insert(cpu == 0x0100000c ? "arm64" : cpu == 12 ? "arm" : cpu == 0x01000007 ? "x86_64" : "CPU \(cpu)")
            guard let count = MachOReader.u32(data, at: 16, bigEndian: big), count <= 4096,
                  let bytes = MachOReader.u32(data, at: 20, bigEndian: big), Int(bytes) <= data.count - (wide ? 32 : 28) else { unknown = true; continue }
            var cursor = wide ? 32 : 28
            let end = cursor + Int(bytes)
            for _ in 0..<Int(count) {
                guard let cmd = MachOReader.u32(data, at: cursor, bigEndian: big),
                      let size = MachOReader.u32(data, at: cursor + 4, bigEndian: big), size >= 8, Int(size) <= end - cursor else { unknown = true; break }
                if cmd == 0x21 || cmd == 0x2c {
                    guard size >= 20, let crypt = MachOReader.u32(data, at: cursor + 16, bigEndian: big) else { unknown = true; break }
                    if crypt != 0 { return (cpus.sorted().joined(separator: ", "), true) }
                }
                cursor += Int(size)
            }
        }
        return (cpus.isEmpty ? architecture : cpus.sorted().joined(separator: ", "), unknown ? nil : false)
    }

    static func inspect(directory: URL, options: Options, profile: SofuPreSignProfile?) throws -> [SofuPreSignRow] {
        let fm = FileManager.default
        let root = directory.resolvingSymlinksInPath().standardizedFileURL
        let keys: [URLResourceKey] = [.isSymbolicLinkKey, .isDirectoryKey]
        guard let iterator = fm.enumerator(at: root, includingPropertiesForKeys: keys, options: [.skipsHiddenFiles]) else { throw SofuIPAInspection.Failure.invalid }
        var bundles = [root]
        var count = 0
        for case let url as URL in iterator {
            count += 1
            guard count <= 20_000 else { throw SofuIPAInspection.Failure.tooManyEntries }
            let values = try url.resourceValues(forKeys: Set(keys))
            if values.isSymbolicLink == true { iterator.skipDescendants(); continue }
            if values.isDirectory == true, ["app", "appex"].contains(url.pathExtension.lowercased()) { bundles.append(url) }
        }
        guard bundles.count <= 256 else { throw SofuIPAInspection.Failure.tooManyEntries }
        let rootInfo = root.appendingPathComponent("Info.plist")
        guard (try rootInfo.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? Int.max) <= 2_097_152 else { throw SofuIPAInspection.Failure.tooLarge }
        let original = (NSDictionary(contentsOf: rootInfo)?["CFBundleIdentifier"] as? String) ?? ""
        let target = options.infoPlistRemovals?.contains("CFBundleIdentifier") == true ? "" : (options.infoPlistOverrideDict["CFBundleIdentifier"] as? String ?? options.appIdentifier ?? original)
        return try bundles.compactMap { bundle in
            let relative = bundle == root ? "." : String(bundle.path.dropFirst(root.path.count + 1))
            if options.removeFiles.contains(where: { relative == $0 || relative.hasPrefix($0 + "/") }) || (IPASlimmerService.stripWatchBundles && relative.hasPrefix("Watch/")) { return nil }
            let infoURL = bundle.appendingPathComponent("Info.plist")
            guard (try infoURL.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? Int.max) <= 2_097_152,
                  let info = NSDictionary(contentsOf: infoURL),
                  let id = info["CFBundleIdentifier"] as? String,
                  let executable = info["CFBundleExecutable"] as? String,
                  !executable.isEmpty, !executable.contains("/"), !executable.contains("\\"), executable != ".", executable != ".." else { throw SofuIPAInspection.Failure.invalid }
            let resolved = bundle == root ? target : (id.hasPrefix(original + ".") ? target + id.dropFirst(original.count) : id)
            let binary = bundle.appendingPathComponent(executable).resolvingSymlinksInPath()
            guard binary.path.hasPrefix(root.path + "/") else { throw SofuIPAInspection.Failure.invalid }
            let facts = facts(at: binary)
            let entitlements = MachOEntitlements.read(forExecutableAt: binary)
            let groups = options.removeAppGroups ? [] : (bundle == root ? options.managedAppGroups : nil) ?? entitlements?["com.apple.security.application-groups"] as? [String] ?? []
            let missing = groups.filter { group in !(profile?.groups.contains(group) ?? false) }
            var issues: [String] = []
            if facts.1 == true { issues.append("Encrypted executable cannot be re-signed for use") }
            if facts.1 == nil { issues.append("Encryption status unknown") }
            if let profile {
                if profile.expiration <= Date() { issues.append("Selected profile expired") }
                if !SofuCertificatePairReview.matches(profileIdentifier: profile.identifier, team: profile.team, bundleID: resolved) { issues.append("Selected profile does not cover this bundle ID") }
                if !missing.isEmpty { issues.append("App Groups not granted: " + missing.joined(separator: ", ")) }
            } else { issues.append("No readable selected profile") }
            if entitlements == nil { issues.append("Original entitlement requirements unknown") }
            let embeddedURL = bundle.appendingPathComponent("embedded.mobileprovision")
            let embedded = ((try? embeddedURL.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? Int.max) <= 5_242_880 ? CertificateReader(embeddedURL).decoded?.ExpirationDate : nil
            return SofuPreSignRow(path: relative, bundleID: resolved, architecture: facts.0, encrypted: facts.1, issues: issues, missingGroups: !missing.isEmpty, profileExpiry: embedded)
        }
    }
}

struct SofuSigningPreflightSection: View {
    let app: AppInfoPresentable
    @Binding var options: Options
    let certificate: CertificatePair?
    var sign: () -> Void
    @State private var rows: [SofuPreSignRow] = []
    @State private var error: String?
    @State private var loading = false
    @State private var groupDraft = ""
    @State private var groupError: String?
    @State private var membership = "Not reviewed"
    @State private var device = "Unknown"
    private var key: String { (app.uuid ?? "") + (certificate?.uuid ?? "") + String(describing: options.appIdentifier) + options.removeFiles.joined() + String(options.removeAppGroups) + String(describing: options.managedAppGroups) }
    var body: some View {
        Section {
            Text("Typical signing takes tens of seconds to several minutes; large apps, many files, injection and compression take longer. This is a broad estimate, not a device benchmark. Encrypted apps require a decrypted input; removing extensions or App Groups can disable features.")
                .font(.caption).foregroundStyle(.secondary)
            if loading { ProgressView("Reviewing bundles…") }
            LabeledContent("Selected key/profile", value: membership).font(.caption)
            LabeledContent("Profile device membership", value: device).font(.caption)
            if let error { Text(error).font(.caption).foregroundStyle(.secondary) }
            ForEach(rows) { row in
                DisclosureGroup(row.path == "." ? "Main App" : row.path) {
                    Text(row.bundleID).font(.caption).textSelection(.enabled)
                    LabeledContent("Architectures", value: row.architecture).font(.caption)
                    LabeledContent("Encryption", value: row.encrypted.map { $0 ? "Encrypted" : "Not flagged in inspected load commands" } ?? "Unknown").font(.caption)
                    if let expiry = row.profileExpiry {
                        Text("Embedded profile expires \(expiry.formatted())").font(.caption)
                        Text(expiry, style: .relative).font(.caption).foregroundStyle(.secondary)
                    }
                    ForEach(row.issues, id: \.self) { Text($0).font(.caption).foregroundStyle(.secondary) }
                    if row.issues.isEmpty { Label("Selected profile metadata matches", systemImage: "checkmark.circle").font(.caption).foregroundStyle(.secondary) }
                }
            }
            if rows.contains(where: { $0.path.hasPrefix("Watch/") && !$0.issues.isEmpty }) {
                Button("Sign Without Watch App") { fallback(["Watch"]) }
            }
            if rows.contains(where: { $0.path.hasSuffix(".appex") && !$0.issues.isEmpty }) {
                Button("Sign Without App Extensions") { fallback(["PlugIns", "Extensions"]) }
            }
            if rows.contains(where: \.missingGroups) {
                Button("Sign Without App Groups") { options.managedAppGroups = nil; options.removeAppGroups = true; sign() }
            }
            Toggle("Choose Main App Groups", isOn: Binding(
                get: { options.managedAppGroups != nil },
                set: { options.managedAppGroups = $0 ? [] : nil; if $0 { options.removeAppGroups = false } }))
            if options.managedAppGroups != nil {
                let grants = certificate.flatMap { Storage.shared.getProvisionFileDecoded(for: $0) }?.Entitlements?["com.apple.security.application-groups"]?.value as? [String] ?? []
                TextField("Custom group ID", text: $groupDraft).textInputAutocapitalization(.never).autocorrectionDisabled()
                Button("Validate and Add Group") {
                    let group = groupDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard grants.contains(group), !group.contains("*"), !group.contains("$(") else {
                        groupError = "This exact group is not authorized by the selected profile."; return
                    }
                    if options.managedAppGroups?.contains(group) != true { options.managedAppGroups?.append(group) }
                    groupDraft = ""; groupError = nil
                }
                if let groupError { Text(groupError).font(.caption).foregroundStyle(.secondary) }
                ForEach(grants.filter { !$0.contains("*") && !$0.contains("$(") }, id: \.self) { group in
                    Toggle(group, isOn: Binding(
                        get: { options.managedAppGroups?.contains(group) == true },
                        set: { on in
                            var selected = options.managedAppGroups ?? []
                            selected.removeAll { $0 == group }; if on { selected.append(group) }
                            options.managedAppGroups = selected
                        }))
                }
                Text("Only exact profile-authorized IDs are allowed. Select another profile to authorize a different group. Managed groups block signing if nested apps/extensions remain: this engine bridge cannot preserve independent profiles. Remove extensions or turn management off; this is not multi-profile signing.").font(.caption).foregroundStyle(.secondary)
            }
            NavigationLink("Retained Original IPAs") { SofuOriginalIPAsView() }
        } header: { Text("Pre-Sign Bundle Review") } footer: {
            Text("Metadata review only: profile signature, device eligibility, trust chain and all entitlement capabilities are not validated. This signer uses the selected profile, not automatically chosen per-extension profiles. Unknown is not a pass. Fallbacks affect this run only and remove Watch/extension/shared-group functionality; review app data before proceeding.")
        }
        .task(id: key) {
            rows = []; error = nil; loading = true
            defer { loading = false }
            guard let directory = Storage.shared.getAppDirectory(for: app) else { error = "Library bundle unavailable"; return }
            let profile = certificate.flatMap { Storage.shared.getProvisionFileDecoded(for: $0) }.map {
                SofuPreSignProfile(identifier: $0.Entitlements?["application-identifier"]?.value as? String ?? "", team: $0.ApplicationIdentifierPrefix?.first ?? $0.TeamIdentifier.first ?? "", groups: $0.Entitlements?["com.apple.security.application-groups"]?.value as? [String] ?? [], expiration: $0.ExpirationDate)
            }
            if let certificate, let provision = Storage.shared.getProvisionFileDecoded(for: certificate) {
                let belongs = SofuCertificatePairReview.deviceMembership(allDevices: provision.ProvisionsAllDevices, provisionedDevices: provision.ProvisionedDevices, udid: ODAppleIDManager.shared.deviceUDID)
                device = belongs.map { $0 ? "Listed / all devices" : "Device not listed" } ?? "Unknown · device or profile list unavailable"
                if let p12 = Storage.shared.getFile(.certificate, from: certificate), let mobile = Storage.shared.getFile(.provision, from: certificate) {
                    let password = certificate.password ?? ""
                    let evidence = await Task.detached { SofuCertificatePairReview.membership(p12: p12, profile: mobile, password: password) }.value
                    if !Task.isCancelled { membership = evidence }
                }
            }
            let snapshot = options
            do {
                let result = try await Task.detached { try SofuPreSignAudit.inspect(directory: directory, options: snapshot, profile: profile) }.value
                if !Task.isCancelled { rows = result }
            } catch { if !Task.isCancelled { self.error = error.localizedDescription } }
        }
    }
    private func fallback(_ paths: [String]) {
        for path in paths where !options.removeFiles.contains(path) { options.removeFiles.append(path) }
        sign()
    }
}

// Original archives are an opt-in restore source, separate from the private vault.
// No automatic installed-app mutation or data-survival promise.
enum SofuOriginalIPAStore {
    static let enabledKey = "SofuTest.originalIPAs.enabled"
    static let budgetKey = "SofuTest.originalIPAs.megabytes"
    private static let lock = NSLock()
    static var directory: URL { FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("OriginalIPAs", isDirectory: true) }
    static var budget: Int64 {
        let value = UserDefaults.standard.integer(forKey: budgetKey)
        return Int64([256, 512, 1024, 2048].contains(value) ? value : 1024) * 1_048_576
    }
    static func files() -> [URL] {
        ((try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey])) ?? [])
            .filter { $0.pathExtension == "ipa" }.sorted { $0.lastPathComponent < $1.lastPathComponent }
    }
    static func keep(_ source: URL, name: String) throws {
        guard UserDefaults.standard.bool(forKey: enabledKey) else { return }
        lock.lock(); defer { lock.unlock() }
        let size = Int64(try source.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0)
        guard size > 0, size <= budget else { return }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var folder = directory
        var resource = URLResourceValues(); resource.isExcludedFromBackup = true
        try folder.setResourceValues(resource)
        for partial in (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? [] where partial.pathExtension == "partial" {
            try? FileManager.default.removeItem(at: partial)
        }
        let safe = String(name.filter { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }.prefix(60))
        let handle = try FileHandle(forReadingFrom: source)
        defer { try? handle.close() }
        var hash = SHA256()
        while let bytes = try handle.read(upToCount: 1_048_576), !bytes.isEmpty { hash.update(data: bytes) }
        let digest = hash.finalize().map { String(format: "%02x", $0) }.joined()
        if files().contains(where: { $0.lastPathComponent.hasSuffix(digest + ".ipa") }) { return }
        let target = directory.appendingPathComponent(safe + "-" + digest + ".ipa")
        let temporary = directory.appendingPathComponent(UUID().uuidString + ".partial")
        defer { try? FileManager.default.removeItem(at: temporary) }
        try FileManager.default.copyItem(at: source, to: temporary)
        try FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication], ofItemAtPath: temporary.path)
        try FileManager.default.moveItem(at: temporary, to: target)
        try trimLocked()
    }
    static func trim() throws { lock.lock(); defer { lock.unlock() }; try trimLocked() }
    private static func trimLocked() throws {
        let entries = files().map { ($0, (try? $0.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey]))) }
            .sorted { ($0.1?.contentModificationDate ?? .distantPast) < ($1.1?.contentModificationDate ?? .distantPast) }
        var bytes = entries.reduce(Int64(0)) { $0 + Int64($1.1?.fileSize ?? 0) }
        for (url, values) in entries where bytes > budget {
            try FileManager.default.removeItem(at: url)
            bytes -= Int64(values?.fileSize ?? 0)
        }
    }
    static func restoreCopy(_ source: URL) throws -> URL {
        lock.lock(); defer { lock.unlock() }
        guard source.deletingLastPathComponent().standardizedFileURL == directory.standardizedFileURL else { throw SofuIPAInspection.Failure.invalid }
        let work = FileManager.default.uniqueTemporaryDirectory("OriginalIPARestore")
        try FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
        let target = work.appendingPathComponent(source.lastPathComponent)
        do { try FileManager.default.copyItem(at: source, to: target); return target }
        catch { try? FileManager.default.removeItem(at: work); throw error }
    }
}

struct SofuOriginalIPAsView: View {
    var targetApp: AppInfoPresentable? = nil
    @AppStorage(SofuOriginalIPAStore.enabledKey) private var enabled = false
    @AppStorage(SofuOriginalIPAStore.budgetKey) private var megabytes = 1024
    @State private var files: [URL] = []
    @State private var busy = false
    @State private var message: String?
    var body: some View {
        Form {
            Section {
                Toggle("Keep Original Imported IPAs", isOn: $enabled)
                Picker("Storage Budget", selection: $megabytes) {
                    ForEach([256, 512, 1024, 2048], id: \.self) { Text("\($0) MB").tag($0) }
                }
                if let message { Text(message).font(.caption).foregroundStyle(.secondary) }
            } footer: {
                Text("Applies to future successful imports. Oldest retained copies are evicted over budget; files larger than the budget are not retained. Reimport an original to review and sign with the existing team and bundle ID. This cannot guarantee installed app data or keychain survival. Turning retention off stops new copies; existing copies remain until evicted.")
            }
            if let targetApp { Section("Refresh Target") { Text(targetApp.name ?? "App"); Text("Choose the matching original below. Bundle ID must match before import; signing preserves this entry’s certificate and exact installed identity.").font(.caption).foregroundStyle(.secondary) } }
            Section("Retained Originals") {
                ForEach(files, id: \.self) { file in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(file.lastPathComponent).font(.caption).lineLimit(2)
                        Button("Reimport to Library") { restore(file) }
                        Button("Refresh with Existing Signing Identity") { restore(file, refresh: true) }
                    }
                }
            }
        }.navigationTitle("Original IPAs").disabled(busy)
        .onAppear { files = SofuOriginalIPAStore.files() }
        .onChange(of: megabytes) { _ in
            Task {
                do { try await Task.detached { try SofuOriginalIPAStore.trim() }.value; files = SofuOriginalIPAStore.files() }
                catch { message = error.localizedDescription }
            }
        }
    }
    private func restore(_ file: URL, refresh: Bool = false) {
        busy = true
        Task {
            do {
                let copy = try await Task.detached { try SofuOriginalIPAStore.restoreCopy(file) }.value
                if refresh, let targetApp {
                    let expected = targetApp.originalIdentifier ?? targetApp.identifier
                    let report = try await Task.detached { try SofuIPAReportEngine.inspect(copy) }.value
                    guard report.bundleID == expected else {
                        try? FileManager.default.removeItem(at: copy.deletingLastPathComponent())
                        busy = false; message = "This original does not match the selected app’s original bundle ID."; return
                    }
                }
                FR.handlePackageFile(copy) { result in
                    try? FileManager.default.removeItem(at: copy.deletingLastPathComponent())
                    busy = false
                    switch result {
                    case .success(let app):
                        if refresh { refreshExisting(app) }
                        else { message = "Original added to Library. Review its identity before signing; nothing was installed." }
                    case .failure(let error): message = error.localizedDescription
                    }
                }
            } catch { busy = false; message = error.localizedDescription }
        }
    }
    private func refreshExisting(_ app: AppInfoPresentable) {
        guard let previous = (targetApp as? Signed) ?? AppCertificateContinuity.previous(for: app),
              let certificate = previous.certificate, AppCertificateContinuity.usable(certificate),
              let identifier = previous.identifier else {
            message = "No valid existing library signing identity was found. Original remains in Library for manual review."
            return
        }
        busy = true
        Task {
            defer { busy = false }
            do {
                var options = ODSignPipeline.shared.defaultOptions(for: app, certificate: certificate)
                options.signingOption = .default
                options.appIdentifier = identifier
                options.ppqProtection = .disabled
                options.post_deleteAppAfterSigned = false
                options.post_installAppAfterSigned = false
                let uuid = try await ODSignPipeline.shared.sign(app, options: options, identity: .certificate(certificate), preservingBundleIdentifier: true)
                ODSignPipeline.shared.install(signedUUID: uuid)
                message = "Signed with the retained identity and exact ID; installation queued for review. Data and keychain survival are not guaranteed."
            } catch { message = error.localizedDescription }
        }
    }

}

struct SofuEmbeddedProfileExpiryView: View {
    let app: AppInfoPresentable
    @State private var expiration: Date?
    var body: some View {
        Group {
            if let expiration {
                TimelineView(.periodic(from: .now, by: 60)) { context in
                    let seconds = max(0, Int(expiration.timeIntervalSince(context.date)))
                    let due = seconds < 48 * 3600
                    VStack(alignment: .leading, spacing: 3) {
                        Text(seconds == 0 ? "Embedded profile expired" : "Expires in \(seconds / 86400)d \((seconds % 86400) / 3600)h").font(.caption2)
                        NBPillView(title: seconds == 0 ? "Action Needed" : due ? "Refresh Due" : "Profile Current", icon: "clock", color: seconds == 0 ? .red : due ? .orange : .secondary, index: 0, count: 1)
                    }
                }
            } else { Text("Action Needed · embedded profile unavailable").font(.caption2).foregroundStyle(.secondary) }
        }.task(id: app.uuid) {
            expiration = nil
            guard let file = Storage.shared.getAppDirectory(for: app)?.appendingPathComponent("embedded.mobileprovision") else { return }
            let value = await Task.detached { () -> Date? in
                guard ((try? file.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? Int.max) <= 5_242_880 else { return nil }
                return CertificateReader(file).decoded?.ExpirationDate
            }.value
            if !Task.isCancelled { expiration = value }
        }
    }
}

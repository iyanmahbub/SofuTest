// SPDX-License-Identifier: GPL-3.0-or-later
// Original additive Files snapshots. Existing BackupManager owns native backup format.
import Foundation
import CoreData
import Combine
import ZIPFoundation

@MainActor
final class SofuDocumentsSnapshotManager: ObservableObject {
    static let shared = SofuDocumentsSnapshotManager()
    static let enabledKey = "SofuTest.modular.backup.autoChanges.v1"
    @Published var autoEnabled = UserDefaults.standard.bool(forKey: enabledKey) {
        didSet { UserDefaults.standard.set(autoEnabled, forKey: Self.enabledKey) }
    }
    @Published var sessionPassword = ""
    @Published private(set) var busy = false
    @Published private(set) var status = "Automatic snapshots require an in-memory password for this foreground session."
    @Published private(set) var snapshots: [URL] = []
    private var observation: AnyCancellable?
    private var pending: Task<Void, Never>?
    private var lastAutomatic = Date.distantPast
    var directory: URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("Backups", isDirectory: true) }
    private init() { reload() }
    func start() {
        guard observation == nil else { return }
        observation = NotificationCenter.default.publisher(for: .NSManagedObjectContextDidSave, object: Storage.shared.context)
            .receive(on: RunLoop.main).sink { [weak self] note in
                let objects = [NSInsertedObjectsKey, NSUpdatedObjectsKey, NSDeletedObjectsKey].flatMap { (note.userInfo?[$0] as? Set<NSManagedObject>).map(Array.init) ?? [] }
                guard objects.contains(where: { $0 is CertificatePair || $0 is AltSource }) else { return }
                self?.schedule()
            }
    }
    func disarm() { sessionPassword = ""; pending?.cancel(); pending = nil }
    private func schedule() {
        guard autoEnabled, sessionPassword.count >= 8, !busy else { return }
        pending?.cancel()
        pending = Task {
            do { try await Task.sleep(nanoseconds: 3_000_000_000) } catch { return }
            guard !Task.isCancelled, autoEnabled, sessionPassword.count >= 8, Date().timeIntervalSince(lastAutomatic) > 300 else { return }
            await create(automatic: true)
        }
    }
    func create(automatic: Bool = false) async {
        guard !busy, sessionPassword.count >= 8 else { status = "Use a password of at least 8 characters before creating a snapshot."; return }
        busy = true; status = "Creating encrypted snapshot…"
        defer { busy = false; reload() }
        let password = sessionPassword
        let fm = FileManager.default
        let work = fm.temporaryDirectory.appendingPathComponent("SofuSnapshot-\(UUID().uuidString)", isDirectory: true)
        let destination = directory.appendingPathComponent("Snapshot-\(Int(Date().timeIntervalSince1970))-\(UUID().uuidString)", isDirectory: true)
        defer { try? fm.removeItem(at: work) }
        do {
            try fm.createDirectory(at: work, withIntermediateDirectories: true, attributes: [.protectionKey: FileProtectionType.complete])
            let documents = fm.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let stage = work.appendingPathComponent("Documents", isDirectory: true)
            try fm.createDirectory(at: stage, withIntermediateDirectories: true)
            // Copy only regular files/directories, never symlinks. Bounded to 256 MB.
            let limit = 256 * 1024 * 1024
            try await Task.detached(priority: .utility) {
                var budget = limit
                try Self.copyTree(from: documents, to: stage, excluding: ["Backups"], budget: &budget)
                try fm.zipItem(at: stage, to: work.appendingPathComponent("documents.zip"), shouldKeepParent: false)
                let data = try Data(contentsOf: work.appendingPathComponent("documents.zip"))
                let sealed = try BackupCrypto.seal(data, password: password)
                try sealed.write(to: work.appendingPathComponent("Documents.sofudocs"), options: [.atomic, .completeFileProtection])
            }.value
            // Native identity/source/settings data stays in its existing encrypted format.
            let native = try await BackupManager.shared.makeBackup(password: password, components: [.sources, .certificates, .settings])
            try fm.createDirectory(at: directory, withIntermediateDirectories: true)
            try fm.createDirectory(at: destination, withIntermediateDirectories: false)
            do {
                try fm.copyItem(at: native, to: destination.appendingPathComponent("Identity.ryukbackup"))
                try fm.copyItem(at: work.appendingPathComponent("Documents.sofudocs"), to: destination.appendingPathComponent("Documents.sofudocs"))
                try Data("SufoStore snapshot v1. Both files require your password. Restore Documents to a NEW folder; import Identity.ryukbackup using Backup & Restore.\n".utf8).write(to: destination.appendingPathComponent("README.txt"), options: .atomic)
            } catch { try? fm.removeItem(at: destination); throw error }
            if automatic { lastAutomatic = Date() }
            status = "Snapshot saved in Files → this app → Backups. Original files were not changed."
        } catch { status = "Snapshot failed: \(error.localizedDescription)" }
    }
    nonisolated private static func copyTree(from source: URL, to target: URL, excluding: Set<String> = [], budget: inout Int) throws {
        let fm = FileManager.default
        for url in try fm.contentsOfDirectory(at: source, includingPropertiesForKeys: [.isRegularFileKey, .isDirectoryKey, .isSymbolicLinkKey, .fileSizeKey]) {
            if excluding.contains(url.lastPathComponent) { continue }
            let values = try url.resourceValues(forKeys: [.isRegularFileKey, .isDirectoryKey, .isSymbolicLinkKey, .fileSizeKey])
            guard values.isSymbolicLink != true else { continue }
            let destination = target.appendingPathComponent(url.lastPathComponent)
            if values.isDirectory == true {
                try fm.createDirectory(at: destination, withIntermediateDirectories: false)
                try copyTree(from: url, to: destination, budget: &budget)
            } else if values.isRegularFile == true {
                budget -= values.fileSize ?? 0
                guard budget >= 0 else { throw CocoaError(.fileWriteOutOfSpace) }
                try fm.copyItem(at: url, to: destination)
            }
        }
    }
    func restoreDocuments(from url: URL, password: String) async {
        guard !busy else { return }
        busy = true; defer { busy = false }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let fm = FileManager.default
        let work = fm.temporaryDirectory.appendingPathComponent("SofuRestore-\(UUID().uuidString)")
        let restored = directory.deletingLastPathComponent().appendingPathComponent("Restored-\(UUID().uuidString)")
        defer { try? fm.removeItem(at: work) }
        do {
            try await Task.detached(priority: .utility) {
                guard (try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? Int.max) <= 300 * 1024 * 1024 else { throw CocoaError(.fileReadTooLarge) }
                let clear = try BackupCrypto.unseal(Data(contentsOf: url), password: password)
                try fm.createDirectory(at: work, withIntermediateDirectories: true, attributes: [.protectionKey: FileProtectionType.complete])
                let zip = work.appendingPathComponent("documents.zip")
                try clear.write(to: zip, options: .completeFileProtection)
                let archive = try Archive(url: zip, accessMode: .read)
                var total: UInt64 = 0; var count = 0; var names = Set<String>()
                for entry in archive {
                    total += UInt64(entry.uncompressedSize); count += 1
                    guard total <= 256 * 1024 * 1024, count <= 20000, entry.type != .symlink,
                          !entry.path.hasPrefix("/"), !entry.path.contains("\\"), !entry.path.split(separator: "/").contains(".."), names.insert(entry.path.lowercased()).inserted else { throw SofuIPAInspection.Failure.invalid }
                }
                let extracted = work.appendingPathComponent("Restored")
                try fm.createDirectory(at: extracted, withIntermediateDirectories: false)
                for entry in archive { _ = try archive.extract(entry, to: extracted.appendingPathComponent(entry.path)) }
                try fm.moveItem(at: extracted, to: restored)
            }.value
            status = "Documents restored to a new folder: \(restored.lastPathComponent). No existing files were replaced."
        } catch { status = "Restore failed: \(error.localizedDescription)" }
    }
    func reload() { snapshots = ((try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []).filter { $0.lastPathComponent.hasPrefix("Snapshot-") }.sorted { $0.lastPathComponent > $1.lastPathComponent } }
}

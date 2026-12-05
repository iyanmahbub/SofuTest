// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import UniformTypeIdentifiers

struct SofuDocumentsBackupView: View {
    @ObservedObject private var manager = SofuDocumentsSnapshotManager.shared
    @State private var restoring = false
    var body: some View {
        Form {
            Section("Encrypted Documents snapshot") {
                SecureField("Snapshot password (8+ characters)", text: $manager.sessionPassword)
                Text("Password stays in memory until the app backgrounds. Snapshots include Documents (up to 256 MB, excluding Backups and symlinks) plus a native identity/source/settings backup. Keep your password safe; there is no password recovery.").font(.footnote)
                Button("Save snapshot to Files → this app → Backups") { Task { await manager.create() } }.disabled(manager.busy)
                Toggle("Auto-Backup on Source/Cert Change", isOn: $manager.autoEnabled)
                Text("While foregrounded and armed with a password; debounced and limited to one automatic snapshot per five minutes. iOS background execution is not guaranteed. No snapshots are automatically deleted.").font(.caption)
                if manager.busy { ProgressView() }
                Text(manager.status).font(.caption).textSelection(.enabled)
            }
            Section("Non-destructive restore") {
                Button("Import Documents.sofudocs into a new folder") { restoring = true }.disabled(manager.busy)
                NavigationLink("Import identity backup / existing Backup & Restore") { BackupView() }
                Text("Feather, FeatherPlus and Ksign archive schemas have not been validated here. They are not silently treated as native backups. Export compatible sources/certificates in their original app, then import with the existing controls.").font(.caption)
            }
            Section("Snapshots") {
                ForEach(manager.snapshots, id: \.self) { url in NavigationLink(url.lastPathComponent) { InAppFileManagerView(directoryURL: url) } }
                NavigationLink("Browse Backups folder") { InAppFileManagerView(directoryURL: manager.directory) }
            }
        }.navigationTitle("Documents Backups").task { manager.start(); manager.reload() }
            .fileImporter(isPresented: $restoring, allowedContentTypes: [.data]) { result in
                if case .success(let url) = result { Task { await manager.restoreDocuments(from: url, password: manager.sessionPassword) } }
            }
    }
}

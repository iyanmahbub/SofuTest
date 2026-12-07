// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import LocalAuthentication
import UniformTypeIdentifiers

struct HiddenAppsVaultView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var unlocked = false
    @State private var authenticating = false
    @State private var importing = false
    @State private var inspecting: SofuVaultInspectionRoute?
    @State private var files: [URL] = []
    @State private var error: String?
    @State private var context: LAContext?
    private var directory: URL { FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("SofuPrivateVault", isDirectory: true) }
    var body: some View {
        Group {
            if unlocked && scenePhase == .active {
                List {
                    Section {
                        Button("Copy IPA into private vault") { importing = true }
                        Button("Lock vault") { lock() }
                        Text("Private copies only. Original Library entries and source files are unchanged and remain visible outside this vault. Device file protection is used; this is not a separate encrypted container.").font(.caption)
                    }
                    ForEach(files, id: \.self) { url in
                        Button(url.lastPathComponent) { inspecting = SofuVaultInspectionRoute(url: url) }
                    }
                }.privacySensitive()
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "lock.shield.fill").font(.largeTitle)
                    Text("Private IPA Vault").font(.title2)
                    Button("Unlock with Face ID / device passcode") { Task { await authenticate() } }.disabled(authenticating || scenePhase != .active)
                }.frame(maxWidth: .infinity, maxHeight: .infinity).background(.regularMaterial)
            }
        }
        .navigationTitle("Private Vault")
        .sheet(item: $inspecting) { route in
            // Gate the entire navigation stack, including any pushed hex/plist preview.
            Group {
                if unlocked && scenePhase == .active {
                    NavigationStack {
                        IPAExplorerView(initialURL: route.url)
                            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { inspecting = nil } } }
                    }
                } else {
                    Label("Vault locked", systemImage: "lock.shield.fill")
                        .frame(maxWidth: .infinity, maxHeight: .infinity).background(.regularMaterial)
                }
            }.transaction { $0.disablesAnimations = true }
        }
        .onChange(of: scenePhase) { phase in if phase == .background || (phase == .inactive && !authenticating) { lock() } }
        .onDisappear { lock() }
        .fileImporter(isPresented: $importing, allowedContentTypes: [UTType(filenameExtension: "ipa") ?? .archive]) { result in
            guard unlocked, scenePhase == .active else { return }
            do {
                let source = try result.get()
                let scoped = source.startAccessingSecurityScopedResource()
                defer { if scoped { source.stopAccessingSecurityScopedResource() } }
                try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true, attributes: [.protectionKey: FileProtectionType.complete])
                let destination = directory.appendingPathComponent(UUID().uuidString + ".ipa")
                try FileManager.default.copyItem(at: source, to: destination)
                try FileManager.default.setAttributes([.protectionKey: FileProtectionType.complete], ofItemAtPath: destination.path)
                var values = URLResourceValues(); values.isExcludedFromBackup = true
                var protected = destination; try protected.setResourceValues(values)
                reload()
            } catch { self.error = error.localizedDescription }
        }
        .alert("Vault", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) { Button("OK", role: .cancel) {} } message: { Text(error ?? "") }
    }
    private func authenticate() async {
        guard !authenticating else { return }
        authenticating = true
        let candidate = LAContext(); context = candidate
        defer { authenticating = false; context = nil }
        var failure: NSError?
        guard candidate.canEvaluatePolicy(.deviceOwnerAuthentication, error: &failure) else { error = failure?.localizedDescription ?? "Device authentication is unavailable. Vault remains locked."; return }
        do {
            let approved = try await candidate.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock private IPA files")
            guard approved, context === candidate else { return }
            unlocked = true; reload()
        } catch { unlocked = false; self.error = error.localizedDescription }
    }
    private func lock() { context?.invalidate(); context = nil; unlocked = false; files = [] }
    private func reload() { files = ((try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []).filter { $0.pathExtension == "ipa" }.sorted { $0.lastPathComponent < $1.lastPathComponent } }
}

private struct SofuVaultInspectionRoute: Identifiable { let id = UUID(); let url: URL }

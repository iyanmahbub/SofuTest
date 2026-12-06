// SPDX-License-Identifier: GPL-3.0-or-later
// Independent multi-clone coordinator around the existing FR signer.
import SwiftUI
import UIKit

struct SofuCloneLibraryView: View {
    @State private var apps: [AppInfoPresentable] = []
    var body: some View {
        List {
            Section { Text("Choose a library app to sign 1–20 separately identified copies. Original apps are never deleted. Each clone still needs a compatible provisioning profile.").font(.footnote) }
            ForEach(Array(apps.enumerated()), id: \.offset) { _, app in
                NavigationLink(app.name ?? "App") { SofuMultiCloneWizard(app: app) }
            }
        }.navigationTitle("Multi-Clone").onAppear { apps = Storage.shared.getAllApps() }
    }
}

struct SofuMultiCloneWizard: View {
    let app: AppInfoPresentable
    @State private var count = 1
    @State private var badges = true
    @ObservedObject private var admission = SofuCloneAdmission.shared
    private var busy: Bool { admission.busy }
    @State private var cancelRequested = false
    @State private var completed = 0
    @State private var message = ""
    @State private var confirm = false
    private var identifiers: [String] { (1...count).map { "\(app.identifier ?? "com.example.app").clone\($0)" } }
    var body: some View {
        Form {
            Section("Copies") {
                Stepper("\(count) cloned copies", value: $count, in: 1...20)
                Toggle("Numbered icon badges", isOn: $badges)
                ForEach(identifiers, id: \.self) { Text($0).font(.caption).textSelection(.enabled) }
            }.disabled(busy)
            Section {
                Text("Uses the currently selected .p12 identity and existing signing options. PPQ identifier rewriting is disabled for numbered IDs. No automatic installation or source deletion. An occupied clone identifier stops the run rather than replacing it.").font(.footnote)
                Button("Sign cloned copies") { confirm = true }.disabled(busy || app.identifier == nil || Storage.shared.selectedCertificate == nil)
                if busy {
                    ProgressView(value: Double(completed), total: Double(count))
                    Button("Stop after current clone", role: .cancel) { cancelRequested = true }
                }
                Text(message).font(.caption)
            }
            Section("Custom Single Clone") {
                NavigationLink("Review Bundle ID, Name, Version & Icon") {
                    SigningView(app: app, initialOptions: SofuCloneConfiguration.options(for: app))
                }.disabled(busy)
                Text("Opens the existing signing customization editor with a distinct identifier. Review provisioning compatibility, version and icon before signing. Original files are retained; no install is automatic.").font(.caption).foregroundStyle(.secondary)
            }
        }.navigationTitle("Clone \(app.name ?? "App")")
            .interactiveDismissDisabled(busy)
            .confirmationDialog("Sign \(count) new copies?", isPresented: $confirm, titleVisibility: .visible) {
                Button("Sign copies with active identity") { Task { await run() } }
            }
    }
    @MainActor private func run() async {
        guard !busy, let certificate = Storage.shared.selectedCertificate else { return }
        admission.busy = true; cancelRequested = false; completed = 0
        defer { admission.busy = false }
        let planned = identifiers
        do {
            for (offset, identifier) in planned.enumerated() {
                if cancelRequested || Task.isCancelled { message = "Stopped. \(completed) signed clones retained in Library."; return }
                guard !Storage.shared.getAllApps().contains(where: { $0.identifier == identifier }) else { throw SofuCloneFailure.occupied(identifier) }
                var options = OptionsManager.shared.options
                options.appName = "\(app.name ?? "App") \(offset + 1)"
                options.appIdentifier = identifier
                options.ppqProtection = .disabled
                options.dynamicProtection = false
                options.post_deleteAppAfterSigned = false
                options.post_installAppAfterSigned = false
                message = "Signing clone \(offset + 1) of \(planned.count)…"
                let icon = badges ? numberedIcon(offset + 1) : nil
                let _: Signed = try await withCheckedThrowingContinuation { continuation in
                    FR.signPackageFile(app, using: options, icon: icon, certificate: certificate) { result in continuation.resume(with: result) }
                }
                completed += 1
            }
            message = "Signed \(completed) copies into Library. Installation and device eligibility are separate steps."
        } catch { message = "Stopped after \(completed) completed copies: \(error.localizedDescription)" }
    }
    @MainActor private func numberedIcon(_ number: Int) -> UIImage {
        let base = Storage.shared.getAppDirectory(for: app).flatMap { iconTest($0) }
        return UIGraphicsImageRenderer(size: CGSize(width: 180, height: 180)).image { context in
            UIColor.secondarySystemBackground.setFill(); context.fill(CGRect(x: 0, y: 0, width: 180, height: 180))
            base?.draw(in: CGRect(x: 0, y: 0, width: 180, height: 180))
            UIColor.systemBlue.setFill(); UIBezierPath(ovalIn: CGRect(x: 110, y: 110, width: 68, height: 68)).fill()
            let text = String(number) as NSString
            let attributes: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 32), .foregroundColor: UIColor.white]
            let size = text.size(withAttributes: attributes)
            text.draw(at: CGPoint(x: 144 - size.width / 2, y: 144 - size.height / 2), withAttributes: attributes)
        }
    }
}
private enum SofuCloneFailure: LocalizedError {
    case occupied(String)
    var errorDescription: String? { if case .occupied(let id) = self { return "\(id) already exists. Nothing was overwritten." }; return nil }
}

// Prevent two copies of the new wizard from starting concurrent FR jobs.
@MainActor
private final class SofuCloneAdmission: ObservableObject {
    static let shared = SofuCloneAdmission()
    @Published var busy = false
}

/// Seed review without mutating global signing defaults or silently replacing an app.
enum SofuCloneConfiguration {
    static func options(for app: AppInfoPresentable) -> Options {
        var options = Options.batchBase.resolved(for: app)
        let base = app.identifier ?? "com.example.app"
        let occupied = Set(Storage.shared.getAllApps().compactMap(\.identifier))
        var index = 1
        while occupied.contains("\(base).clone\(index)") { index += 1 }
        options.appIdentifier = "\(base).clone\(index)"
        options.appName = (app.name ?? "App") + " Clone"
        options.ppqProtection = .disabled
        options.dynamicProtection = false
        options.post_deleteAppAfterSigned = false
        options.post_installAppAfterSigned = false
        return options
    }
}

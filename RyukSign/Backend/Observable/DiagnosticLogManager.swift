import Foundation
import SwiftUI
import UIKit
import NimbleViews

@MainActor
final class DiagnosticLogManager: ObservableObject {
    static let shared = DiagnosticLogManager()
    @Published private(set) var errorCount = 0
    @Published private(set) var latest = ""

    nonisolated static func record(_ error: Error, phase: String, url: URL? = nil, status: Int? = nil, file: URL? = nil) {
        let size = file.flatMap { try? $0.resourceValues(forKeys: [.fileSizeKey]).fileSize }
        var endpoint = url.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false) }
        endpoint?.query = nil
        endpoint?.fragment = nil
        endpoint?.user = nil
        endpoint?.password = nil
        let failure = error as NSError
        let message = "\(phase): \(failure.domain) (\(failure.code)) · \(failure.localizedDescription)"
        let context = "URL=\(endpoint?.string ?? "unavailable") HTTP=\(status.map(String.init) ?? "unavailable") bytes=\(size.map(String.init) ?? "unavailable")"
        Task { @MainActor in
            let device = UIDevice.current
            FileLogger.error(redact("\(device.model) · \(device.systemName) \(device.systemVersion)\n\(message)\n\(context)\n\(String(reflecting: error))"), category: "diagnostic")
            shared.latest = redact(message)
            shared.errorCount += 1
            Toast.error(String(shared.latest.prefix(180)))
        }
    }

    nonisolated static func redact(_ text: String) -> String {
        text.replacingOccurrences(of: #"(?i)(password|token|authorization|cookie|secret)([\s:=]+)[^\s,;]+"#,
                                  with: "$1$2[redacted]", options: .regularExpression)
    }
}

struct DiagnosticConsoleView: View {
    @ObservedObject private var diagnostics = DiagnosticLogManager.shared
    @State private var report = ""
    @State private var exportURL: URL?
    var body: some View {
        NBList("Diagnostic Console") {
            NBSection("History", systemName: "clock.arrow.circlepath") {
                NavigationLink("Browse Activity History") { LogsHistoryView() }
            }
            NBSection("Report", systemName: "waveform.path.ecg") {
                if report.isEmpty { Text("No diagnostics recorded.").foregroundStyle(.secondary) }
                else { Text(report).font(.caption.monospaced()).textSelection(.enabled) }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button { UIPasteboard.general.string = report } label: { Image(systemName: "doc.on.doc") }
                    .accessibilityLabel("Copy Report")
                if let exportURL {
                    ShareLink(item: exportURL) { Image(systemName: "square.and.arrow.up") }
                        .accessibilityLabel("Export .log")
                }
            }
        }
        .task { report = DiagnosticLogManager.redact(FileLogger.readAll()) }
        .onChange(of: diagnostics.errorCount) { _ in
            Task { try? await Task.sleep(for: .milliseconds(150)); report = DiagnosticLogManager.redact(FileLogger.readAll()) }
        }
        .refreshable { report = DiagnosticLogManager.redact(FileLogger.readAll()) }
        .onChange(of: report) { text in
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("SufoStore-diagnostics.log")
            do { try Data(text.utf8).write(to: url, options: .atomic); exportURL = url }
            catch { exportURL = nil }
        }
    }
}

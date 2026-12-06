// SPDX-License-Identifier: GPL-3.0-or-later
import WidgetKit
import SwiftUI

private struct ExpiryEntry: TimelineEntry {
    var date: Date
    var snapshot: ExpiryWidgetSnapshot?
    var health: String {
        guard let snapshot, let checked = snapshot.checkedAt else { return "Unknown" }
        if snapshot.certificateStatus == "Revoked" { return "Revoked" }
        let freshness = snapshot.validUntil ?? checked.addingTimeInterval(6 * 3600)
        return date < freshness ? snapshot.certificateStatus : "Check needed"
    }
}
private struct ExpiryProvider: TimelineProvider {
    func placeholder(in context: Context) -> ExpiryEntry { .init(date: Date(), snapshot: nil) }
    func getSnapshot(in context: Context, completion: @escaping (ExpiryEntry) -> Void) { completion(read()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<ExpiryEntry>) -> Void) {
        let entry = read()
        let refresh = Date().addingTimeInterval(900)
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }
    private func read() -> ExpiryEntry {
        let data = UserDefaults(suiteName: ExpiryWidgetSnapshot.suite)?.data(forKey: ExpiryWidgetSnapshot.key)
        let snapshot = data.flatMap { try? JSONDecoder().decode(ExpiryWidgetSnapshot.self, from: $0) }
        return .init(date: Date(), snapshot: snapshot)
    }
}
private struct ExpiryWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ExpiryEntry
    var body: some View {
        Group {
            if family == .accessoryInline {
                Text("SufoStore · \(entry.health)")
            } else if family == .accessoryCircular {
                VStack { Image(systemName: "checkmark.seal"); Text(entry.health).font(.caption2) }
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    Label(entry.health, systemImage: entry.health == "Revoked" ? "xmark.seal.fill" : "checkmark.seal")
                        .font(.headline).foregroundStyle(entry.health == "Revoked" ? .red : .primary)
                    if let apps = entry.snapshot?.apps, !apps.isEmpty {
                        ForEach(Array(apps.prefix(family == .systemMedium ? 3 : 1))) { app in
                            HStack {
                                Text(app.name).lineLimit(1)
                                Spacer(minLength: 4)
                                if app.expiresAt > entry.date { Text(app.expiresAt, style: .relative).monospacedDigit() }
                                else { Text("Expired").foregroundStyle(.red) }
                            }.font(.caption)
                        }
                    } else { Text("Open SufoStore to sync your signed library.").font(.caption) }
                    if family == .systemSmall || family == .systemMedium {
                        Text("Library profiles · not a device installation scan").font(.system(size: 9)).foregroundStyle(.secondary)
                    }
                }
            }
        }.containerBackground(.background, for: .widget)
    }
}
struct ExpiryStatusWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "SofuTest.ExpiryStatus", provider: ExpiryProvider()) { ExpiryWidgetView(entry: $0) }
            .configurationDisplayName("App expiry & certificate health")
            .description("Last verified OCSP status and profile expiry in your signed library. Open SufoStore to refresh.")
            .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline, .accessoryCircular])
    }
}

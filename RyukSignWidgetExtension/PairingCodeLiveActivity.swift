// SPDX-License-Identifier: GPL-3.0-or-later
import ActivityKit
import WidgetKit
import SwiftUI

struct PairingCodeLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PairingCodeAttributes.self) { context in
            VStack(alignment: .leading, spacing: 8) {
                Label("SufoStore pairing", systemImage: "link")
                if context.isStale {
                    Text("Code expired. Return to SufoStore.")
                } else {
                    Text(context.state.code).font(.largeTitle.monospaced().bold()).privacySensitive()
                    Text("Settings → Privacy & Security → Developer Mode").font(.caption)
                    Text(context.state.expiresAt, style: .timer).font(.caption.monospacedDigit())
                }
            }.padding().activityBackgroundTint(.black.opacity(0.85)).foregroundStyle(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    VStack {
                        Text("SufoStore pairing")
                        Text(context.isStale ? "Expired" : context.state.code)
                            .font(.title.monospaced().bold()).privacySensitive()
                        Text("Enter in Settings › Developer Mode").font(.caption)
                    }
                }
            } compactLeading: { Image(systemName: "link")
            } compactTrailing: {
                Text(context.isStale ? "—" : context.state.code).font(.caption.monospaced()).privacySensitive()
            } minimal: { Image(systemName: "link") }
        }
    }
}

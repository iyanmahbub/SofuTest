// SPDX-License-Identifier: GPL-3.0-or-later
// SofuTest additions. Preserve RyukSign/faroukbmiled and upstream credits.
import ActivityKit
import Foundation

// Kept identical in the app and extension targets (file-system synchronized groups).
@available(iOS 16.1, *)
struct PairingCodeAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var code: String
        var expiresAt: Date
    }
    var deviceName: String
}

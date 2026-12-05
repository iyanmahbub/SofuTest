// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation

// Public metadata only. Never store keys, certificates, passwords or pairing records here.
struct ExpiryWidgetSnapshot: Codable {
    static let suite = "group.ryuk2.anoxclan.com"
    static let key = "SofuTest.expiryWidget.v1"
    struct App: Codable, Identifiable {
        var id: String
        var name: String
        var expiresAt: Date
    }
    var updatedAt: Date
    var certificateStatus: String
    var checkedAt: Date?
    var validUntil: Date?
    var apps: [App]
}

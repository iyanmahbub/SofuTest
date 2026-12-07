// SPDX-License-Identifier: GPL-3.0-or-later
import ActivityKit
import Foundation

@available(iOS 16.2, *)
@MainActor
final class PairingCodeActivityController {
    static let shared = PairingCodeActivityController()
    private var activity: Activity<PairingCodeAttributes>?
    private(set) var lastError: String?

    func show(code: String) {
        guard code.count == 6, code.allSatisfy({ $0.isASCII && $0.isNumber }),
              ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let state = PairingCodeAttributes.ContentState(code: code, expiresAt: Date().addingTimeInterval(600))
        let content = ActivityContent(state: state, staleDate: state.expiresAt)
        do {
            if let activity {
                Task { await activity.update(content) }
            } else {
                activity = try Activity.request(attributes: PairingCodeAttributes(deviceName: "SufoStore"), content: content, pushType: nil)
            }
            lastError = nil
        } catch { lastError = error.localizedDescription }
    }

    func end() {
        let old = Activity<PairingCodeAttributes>.activities
        activity = nil
        Task { for item in old { await item.end(nil, dismissalPolicy: .immediate) } }
    }
}

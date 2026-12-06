// SPDX-License-Identifier: GPL-3.0-or-later
// Preserve the existing sequential runner, cancellation, overrides and installer queue.
import SwiftUI

struct BatchSigningView: View {
    let apps: [AppInfoPresentable]
    let mode: BatchJobRunner.Mode
    var body: some View { BatchSignView(apps: apps, mode: mode) }
}

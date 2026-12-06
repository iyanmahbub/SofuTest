// SPDX-License-Identifier: GPL-3.0-or-later
// Reuse RyukSign's typed editor and the existing pre-sign InfoPlistPlan pipeline.
import SwiftUI

struct SigningPlistEditorView: View {
    let app: AppInfoPresentable
    @Binding var options: Options
    var body: some View {
        SigningInfoPlistView(app: app, options: $options)
    }
}

// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI

/// Does not reuse developer-portal credentials as an App Store commerce session.
struct AppStoreFetcherView: View {
    var body: some View {
        List {
            Section("App Store downloads · unavailable") {
                Label("No App Store commerce engine is linked", systemImage: "exclamationmark.triangle")
                Text("Apple-ID bundle search, owned-build enumeration, purchase authorization and authenticated IPA downloads are not implemented in this build. No builds or download progress are fabricated.")
                Text("The Apple ID screen manages developer signing identities; it is not an App Store purchase session. Do not enter commerce credentials into source URLs.").font(.caption)
            }
            Section("Available alternatives") {
                NavigationLink("Browse configured IPA sources") { AppStoreDiscoverView(initialSection: .sources) }
                Text("Use a source's existing Get action for an available IPA, or import an IPA you are authorized to use through Library. Store-encrypted downloads are not automatically sideloadable.").font(.caption)
            }
        }.navigationTitle("App Store Fetcher")
    }
}

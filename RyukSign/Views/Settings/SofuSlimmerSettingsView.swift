import SwiftUI

struct SofuSlimmerSettingsView: View {
    @AppStorage("SofuTest.slim.stripLocalizations") private var localizations = false
    @AppStorage("SofuTest.slim.stripWatch") private var watch = false
    var body: some View {
        List {
            Section {
                Toggle(isOn: $localizations) { Label("Remove Unused Languages", systemImage: "character.bubble") }
                Toggle(isOn: $watch) { Label("Remove Watch Companion", systemImage: "applewatch") }
            } footer: {
                Text("Applies to the working copy before signing. English and Base resources are retained. Architecture stripping is not enabled; removing binary slices requires device-specific compatibility checks.")
            }
        }.navigationTitle("IPA Slimmer")
    }
}

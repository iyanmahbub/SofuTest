import SwiftUI
import NimbleViews

struct SigningEngineControls: View {
    @AppStorage(SigningEngine.preferenceKey) private var selection = SigningEngine.zsign.rawValue
    @AppStorage(SigningEngine.fallbackKey) private var fallback = false

    var body: some View {
        Picker("Signing Engine", selection: $selection) {
            ForEach(SigningEngine.allCases) { engine in Text(engine.title).tag(engine.rawValue) }
        }
        Toggle("Auto-Fallback on Error", isOn: $fallback)
        Text("Native Light uses Security.framework for RSA and a separate native signing core. Some PKCS#12 formats and app extensions may require Zsign. Fallback retries from an untouched workspace; Apple authentication errors are not retried by this switch.")
            .font(.caption).foregroundStyle(.secondary)
    }
}

struct SigningEnginePill: View {
    @AppStorage(SigningEngine.preferenceKey) private var selection = SigningEngine.zsign.rawValue
    var body: some View {
        Menu {
            Picker("Signing Engine", selection: $selection) {
                ForEach(SigningEngine.allCases) { Text($0.title).tag($0.rawValue) }
            }
        } label: {
            NBPillView(title: "Engine · " + (SigningEngine(rawValue: selection) ?? .zsign).shortTitle,
                       icon: "cpu", color: .accentColor, index: 0, count: 1)
        }.accessibilityLabel("Signing Engine")
    }
}

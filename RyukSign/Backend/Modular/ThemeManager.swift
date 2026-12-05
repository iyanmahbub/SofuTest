// SPDX-License-Identifier: GPL-3.0-or-later
// Original implementation inspired by raynmahbub/VexSign (GPL-3.0).
// No upstream code or icon assets copied. Materials fall back on supported iOS versions.
import SwiftUI
import UIKit

@MainActor
final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    enum Preset: String, CaseIterable, Identifiable {
        case storeBlue = "Store Blue", skyMint = "Sky Mint", berrySunset = "Berry Sunset", obsidianFrost = "Obsidian Frost"
        var id: String { rawValue }
        var color: Color {
            switch self {
            case .storeBlue: return .blue
            case .skyMint: return .mint
            case .berrySunset: return .pink
            case .obsidianFrost: return Color(red: 0.55, green: 0.64, blue: 0.76)
            }
        }
    }
    enum Surface: String, CaseIterable, Identifiable {
        case light = "Light", dark = "Dark", clear = "Clear", tinted = "Tinted"
        var id: String { rawValue }
    }
    @Published var preset: Preset { didSet { UserDefaults.standard.set(preset.rawValue, forKey: Self.presetKey) } }
    @Published var surface: Surface { didSet { UserDefaults.standard.set(surface.rawValue, forKey: Self.surfaceKey) } }
    static let presetKey = "SofuTest.modular.theme.preset.v1"
    static let surfaceKey = "SofuTest.modular.theme.surface.v1"
    private init() {
        preset = Preset(rawValue: UserDefaults.standard.string(forKey: Self.presetKey) ?? "") ?? .storeBlue
        surface = Surface(rawValue: UserDefaults.standard.string(forKey: Self.surfaceKey) ?? "") ?? .clear
    }
    var colorScheme: ColorScheme? { surface == .light ? .light : surface == .dark ? .dark : nil }
}

struct SofuGlassCard<Content: View>: View {
    @ObservedObject private var theme = ThemeManager.shared
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @ViewBuilder var content: () -> Content
    var body: some View {
        content().padding(18)
            .background(reduceTransparency ? AnyShapeStyle(Color(uiColor: .secondarySystemBackground)) : AnyShapeStyle(.ultraThinMaterial), in: RoundedRectangle(cornerRadius: 24))
            .background(theme.surface == .tinted ? theme.preset.color.opacity(0.15) : .clear, in: RoundedRectangle(cornerRadius: 24))
            .overlay { RoundedRectangle(cornerRadius: 24).strokeBorder(theme.preset.color.opacity(0.2)) }
    }
}

struct SofuThemeSettingsView: View {
    @ObservedObject private var theme = ThemeManager.shared
    @State private var iconError: String?
    @State private var changingIcon = false
    private var availableIcons: [String] {
        let key = UIDevice.current.userInterfaceIdiom == .pad ? "CFBundleIcons~ipad" : "CFBundleIcons"
        let dictionary = (Bundle.main.object(forInfoDictionaryKey: key) as? [String: Any]) ?? (Bundle.main.object(forInfoDictionaryKey: "CFBundleIcons") as? [String: Any])
        return ((dictionary?["CFBundleAlternateIcons"] as? [String: Any]) ?? [:]).keys.sorted()
    }
    var body: some View {
        Form {
            Section("Theme") {
                Picker("Accent", selection: $theme.preset) { ForEach(ThemeManager.Preset.allCases) { Text($0.rawValue).tag($0) } }
                Picker("Surface", selection: $theme.surface) { ForEach(ThemeManager.Surface.allCases) { Text($0.rawValue).tag($0) } }
                SofuGlassCard { Label("Live surface preview", systemImage: "sparkles").foregroundStyle(theme.preset.color) }
                Text("Uses adaptive system materials. Clear and Tinted follow system appearance; Reduce Transparency is respected.").font(.footnote)
            }
            Section("Bundled app icons") {
                Button("Primary icon") { setIcon(nil) }
                ForEach(availableIcons, id: \.self) { name in Button(name) { setIcon(name) } }
            }.disabled(!UIApplication.shared.supportsAlternateIcons || changingIcon)
        }
        .navigationTitle("Theme & App Icon")
        .tint(theme.preset.color).preferredColorScheme(theme.colorScheme)
        .alert("App icon", isPresented: Binding(get: { iconError != nil }, set: { if !$0 { iconError = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(iconError ?? "") }
    }
    private func setIcon(_ name: String?) {
        guard UIApplication.shared.supportsAlternateIcons, !changingIcon else { return }
        changingIcon = true
        UIApplication.shared.setAlternateIconName(name) { error in
            Task { @MainActor in changingIcon = false; iconError = error?.localizedDescription }
        }
    }
}

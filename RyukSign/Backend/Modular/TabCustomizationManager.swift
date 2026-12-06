// SPDX-License-Identifier: GPL-3.0-or-later
// Persist the native shell independently of legacy tab preferences.
import SwiftUI

enum SofuEcosystemTab: String, CaseIterable, Codable, Identifiable {
    case home, store, library, certificates, settings, games, sources, files, updates, liveContainer, cloner, tools, downloads
    var id: String { rawValue }
    var title: String {
        switch self {
        case .liveContainer: return "Container"
        default: return rawValue.prefix(1).uppercased() + rawValue.dropFirst()
        }
    }
    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .store: return "bag.fill"
        case .library: return "square.stack.fill"
        case .certificates: return "person.text.rectangle"
        case .settings: return "gearshape.fill"
        case .games: return "gamecontroller.fill"
        case .sources: return "globe"
        case .files: return "folder.fill"
        case .updates: return "arrow.down.circle.fill"
        case .liveContainer: return "shippingbox.fill"
        case .cloner: return "doc.on.doc.fill"
        case .tools: return "wrench.and.screwdriver.fill"
        case .downloads: return "arrow.down.to.line.circle.fill"
        }
    }
}

extension SofuEcosystemTab {
    static func launchTab(defaults: UserDefaults) -> Self {
        if defaults.string(forKey: "SufoStore.tabs.style") == "discover" {
            switch defaults.string(forKey: "SofuTest.defaultLaunchTab") {
            case "sources": return .sources
            case "library": return .library
            case "settings": return .settings
            default: return .store
            }
        }
        switch defaults.string(forKey: "SofuTest.defaultLaunchTab") {
        case "store", "discover", "sources": return .store
        case "library": return .library
        case "certificates": return .certificates
        default: return .home
        }
    }
}

@MainActor
final class TabCustomizationManager: ObservableObject {
    static let shared = TabCustomizationManager()
    static let discoverLayout = TabCustomizationManager(discoverLayout: true)
    static let discoverCore: [SofuEcosystemTab] = [.store, .sources, .library, .settings]
    static let storageKey = "SofuTest.modular.tabs.v1"
    static let core: [SofuEcosystemTab] = [.home, .store, .library, .certificates]
    static let migrationKey = "SufoStore.navigation.schema"
    let primary: [SofuEcosystemTab]
    private let preferenceKey: String
    private struct Saved: Codable { var order: [SofuEcosystemTab]; var hidden: Set<SofuEcosystemTab> }
    @Published private(set) var order: [SofuEcosystemTab]
    @Published private(set) var hidden: Set<SofuEcosystemTab>
    var visible: [SofuEcosystemTab] { order.filter { !hidden.contains($0) } }
    init(defaults: UserDefaults = .standard, discoverLayout: Bool = false) {
        self.defaults = defaults
        let primaryTabs = discoverLayout ? Self.discoverCore : Self.core
        primary = primaryTabs
        let key = discoverLayout ? Self.storageKey + ".discover" : Self.storageKey
        preferenceKey = key
        let saved = defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(Saved.self, from: $0) }
        var seen = Set<SofuEcosystemTab>()
        let restored = (saved?.order ?? []).filter { seen.insert($0).inserted }
        let initialOrder = discoverLayout ? Self.discoverCore + SofuEcosystemTab.allCases.filter { !Self.discoverCore.contains($0) } : SofuEcosystemTab.allCases
        order = restored + initialOrder.filter { !seen.contains($0) }
        hidden = saved?.hidden ?? Set(SofuEcosystemTab.allCases.filter { !primaryTabs.contains($0) })
        hidden.formUnion(SofuEcosystemTab.allCases.filter { !restored.contains($0) && !primary.contains($0) })
        hidden.subtract(primary)
        if defaults.integer(forKey: Self.migrationKey) < 2 {
            defaults.set(true, forKey: "SofuTest.modular.primaryRoot.v1")
            defaults.set(2, forKey: Self.migrationKey)
            save()
        }
    }
    private let defaults: UserDefaults
    func setEnabled(_ tab: SofuEcosystemTab, _ enabled: Bool) {
        if primary.contains(tab) { hidden.remove(tab) }
        else if enabled { hidden.remove(tab) } else { hidden.insert(tab) }
        save()
    }
    func move(from offsets: IndexSet, to destination: Int) { order.move(fromOffsets: offsets, toOffset: destination); save() }
    func reset() {
        order = primary + SofuEcosystemTab.allCases.filter { !primary.contains($0) }
        hidden = Set(order.filter { !primary.contains($0) })
        save()
    }
    private func save() {
        if let data = try? JSONEncoder().encode(Saved(order: order, hidden: hidden)) { defaults.set(data, forKey: preferenceKey) }
    }
}

struct SofuTabCustomizationView: View {
    @ObservedObject private var tabs = TabCustomizationManager.discoverLayout
    @AppStorage("SufoStore.tabs.style") private var style = "floating"
    @AppStorage("SofuTest.defaultLaunchTab") private var launch = "home"
    @AppStorage("SufoStore.tabs.labels") private var labels = true
    @AppStorage("SufoStore.tabs.haptics") private var haptics = true

    var body: some View {
        Group {
            if style == "discover" {
                List {
                    Section("Appearance") {
                        layoutToggle
                        Toggle("Show Tab Labels", isOn: $labels)
                        Toggle("Tab Switch Haptics", isOn: $haptics)
                        Picker("Default Launch Tab", selection: $launch) {
                            Text("Discover (default)").tag("home")
                            ForEach(tabs.primary) { Text($0.title).tag($0.rawValue) }
                        }
                    }
                    Section {
                        ForEach(tabs.order) { tab in
                            if tabs.primary.contains(tab) {
                                Label(tab.title, systemImage: tab.icon)
                            } else {
                                Toggle(isOn: Binding(get: { !tabs.hidden.contains(tab) }, set: { tabs.setEnabled(tab, $0) })) {
                                    Label(tab.title, systemImage: tab.icon)
                                }
                            }
                        }.onMove(perform: tabs.move)
                    } header: { Text("Tab order") } footer: {
                        Text("Discover, Sources, Library and Settings stay available. Extra tabs are optional. Your other layout is saved separately.")
                    }
                    Button("Reset Discover Layout", role: .destructive) { tabs.reset() }
                }
                .environment(\.editMode, .constant(.active))
                .navigationTitle("Tab Bar")
            } else {
                TabBarSettingsView()
                    .safeAreaInset(edge: .top, spacing: 0) {
                        layoutToggle.padding().background(.bar)
                    }
            }
        }
    }

    private var layoutToggle: some View {
        Toggle("Discover Navigation Layout", isOn: Binding(
            get: { style == "discover" },
            set: { style = $0 ? "discover" : "floating" }
        ))
    }
}

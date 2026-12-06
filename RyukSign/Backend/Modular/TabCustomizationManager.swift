// SPDX-License-Identifier: GPL-3.0-or-later
// Additive SofuTest shell. Does not mutate the legacy TabEnum/preferences.
import SwiftUI

enum SofuEcosystemTab: String, CaseIterable, Codable, Identifiable {
    case home, store, library, certificates, settings, games, sources, files, updates, liveContainer, cloner, tools
    var id: String { rawValue }
    var title: String {
        switch self {
        case .liveContainer: return "LiveContainer"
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
        }
    }
}

@MainActor
final class TabCustomizationManager: ObservableObject {
    static let shared = TabCustomizationManager()
    static let storageKey = "SofuTest.modular.tabs.v1"
    private struct Saved: Codable { var order: [SofuEcosystemTab]; var hidden: Set<SofuEcosystemTab> }
    @Published private(set) var order: [SofuEcosystemTab]
    @Published private(set) var hidden: Set<SofuEcosystemTab>
    var visible: [SofuEcosystemTab] { order.filter { !hidden.contains($0) } }
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let saved = defaults.data(forKey: Self.storageKey).flatMap { try? JSONDecoder().decode(Saved.self, from: $0) }
        var seen = Set<SofuEcosystemTab>()
        let restored = (saved?.order ?? []).filter { seen.insert($0).inserted }
        order = restored + SofuEcosystemTab.allCases.filter { !seen.contains($0) }
        hidden = saved?.hidden ?? Set(SofuEcosystemTab.allCases.filter { ![.home, .store, .library, .certificates].contains($0) })
    }
    private let defaults: UserDefaults
    func setEnabled(_ tab: SofuEcosystemTab, _ enabled: Bool) {
        if enabled { hidden.remove(tab) } else { hidden.insert(tab) }
        save()
    }
    func move(from offsets: IndexSet, to destination: Int) { order.move(fromOffsets: offsets, toOffset: destination); save() }
    func reset() {
        order = SofuEcosystemTab.allCases
        hidden = Set(order.filter { ![.home, .store, .library, .certificates].contains($0) })
        save()
    }
    private func save() {
        if let data = try? JSONEncoder().encode(Saved(order: order, hidden: hidden)) { defaults.set(data, forKey: Self.storageKey) }
    }
}

struct SofuTabCustomizationView: View {
    @ObservedObject private var manager = TabCustomizationManager.shared
    var body: some View {
        List {
            Section {
                ForEach(manager.order) { tab in
                    Toggle(isOn: Binding(get: { !manager.hidden.contains(tab) }, set: { manager.setEnabled(tab, $0) })) {
                        Label(tab.title, systemImage: tab.icon)
                    }
                }.onMove(perform: manager.move)
            } footer: { Text("The four core tabs can be reordered. Additional destinations remain available through search and Settings. The account avatar always opens Settings. If all tabs are hidden, Home is displayed as a recovery screen.") }
            Button("Restore default layout") { manager.reset() }
        }
        .navigationTitle("Customize Tabs")
        .toolbar { EditButton() }
    }
}

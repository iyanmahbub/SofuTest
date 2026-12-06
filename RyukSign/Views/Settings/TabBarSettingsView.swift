import SwiftUI
import NimbleViews

struct TabBarSettingsView: View {
    @ObservedObject private var tabs = TabCustomizationManager.shared
    @AppStorage("SofuTest.defaultLaunchTab") private var launch = "home"
    private var core: [SofuEcosystemTab] { tabs.order.filter { [.home, .store, .library, .certificates].contains($0) } }
    var body: some View {
        NBList(.localized("Tab Bar"), type: .list) {
            Section {
                Picker(selection: Binding(
                    get: { SofuEcosystemTab.launchTab(defaults: .standard).rawValue },
                    set: { launch = $0 }
                )) {
                    ForEach(core) { Text($0.title).tag($0.rawValue) }
                } label: { Label("Default Launch Tab", systemImage: "house") }
                .settingsAnchor(.localized("Open On Launch"))
            }
            Section {
                ForEach(core) { tab in Label(tab.title, systemImage: tab.icon) }
                    .onMove { offsets, destination in
                        var reordered = core
                        reordered.move(fromOffsets: offsets, toOffset: destination)
                        for (index, tab) in reordered.enumerated() {
                            if let current = tabs.order.firstIndex(of: tab), current != index {
                                tabs.move(from: IndexSet(integer: current), to: current < index ? index + 1 : index)
                            }
                        }
                    }
            } header: { Text("Core Tabs") } footer: {
                Text("Home, Store, Library and Certificates stay available. Search remains separate; Settings opens from the account avatar.")
            }
            NBSection("More tabs") {
                ForEach(tabs.order.filter { !TabCustomizationManager.core.contains($0) }) { tab in
                    Toggle(isOn: Binding(get: { !tabs.hidden.contains(tab) }, set: { tabs.setEnabled(tab, $0) })) {
                        Label(tab.title, systemImage: tab.icon)
                    }
                }.onMove { offsets, destination in
                    var extras = tabs.order.filter { !TabCustomizationManager.core.contains($0) }
                    extras.move(fromOffsets: offsets, toOffset: destination)
                    for (offset, tab) in extras.enumerated() {
                        let index = core.count + offset
                        if let current = tabs.order.firstIndex(of: tab), current != index {
                            tabs.move(from: IndexSet(integer: current), to: current < index ? index + 1 : index)
                        }
                    }
                }
            }
        }
        .toolbar { EditButton() }
    }
}

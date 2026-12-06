import SwiftUI
import NimbleViews

struct TabBarSettingsView: View {
    @ObservedObject private var tabs = TabCustomizationManager.shared
    @AppStorage("SofuTest.defaultLaunchTab") private var launch = "home"
    @AppStorage("SufoStore.tabs.labels") private var labels = true
    @AppStorage("SufoStore.tabs.style") private var style = "floating"
    @AppStorage("SufoStore.tabs.haptics") private var haptics = true

    var body: some View {
        NBList(.localized("Tab Bar"), type: .list) {
            NBSection("Appearance") {
                Toggle("Show Tab Labels", isOn: $labels)
                Picker("Bar Style", selection: $style) {
                    Text("Floating Liquid Glass").tag("floating")
                    Text("Docked").tag("docked")
                }
                Toggle("Tab Switch Haptics", isOn: $haptics)
                Picker("Default Launch Tab", selection: $launch) {
                    ForEach(TabCustomizationManager.core) { Text($0.title).tag($0.rawValue) }
                }.settingsAnchor(.localized("Open On Launch"))
            }
            NBSection("Tab order") {
                ForEach(tabs.order) { tab in
                    if TabCustomizationManager.core.contains(tab) {
                        Label(tab.title, systemImage: tab.icon)
                    } else {
                        Toggle(isOn: Binding(get: { !tabs.hidden.contains(tab) }, set: { tabs.setEnabled(tab, $0) })) {
                            Label(tab.title, systemImage: tab.icon)
                        }
                    }
                }.onMove(perform: tabs.move)
            } footer: {
                Text("Drag to reorder. The four primary tabs stay available; extra tabs are optional.")
            }
            Button("Reset to Default Layout", role: .destructive) {
                tabs.reset(); labels = true; style = "floating"; haptics = true; launch = "home"
            }
        }
        .environment(\.editMode, .constant(.active))
    }
}

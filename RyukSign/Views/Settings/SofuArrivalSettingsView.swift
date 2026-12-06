import SwiftUI

struct SofuArrivalSettingsView: View {
    @AppStorage(SofuArrivalInbox.policyKey) private var policy = "immediate"
    @ObservedObject private var inbox = SofuArrivalInbox.shared
    @State private var batch = false
    var body: some View {
        List {
            Section {
                Picker(selection: $policy) {
                    Text("Process Individually").tag("immediate")
                    Text("Collect for Batch Review").tag("collect")
                } label: { Label("When Apps Arrive", systemImage: "tray.and.arrow.down") }
            } footer: { Text("Collection pauses automatic signing for ordinary imports. Store GET and explicit download actions retain their chosen behavior. Review the collected apps before starting the existing batch signer.") }
            Section("Collected Imports") {
                ForEach(inbox.apps.indices, id: \.self) { index in
                    Text(inbox.apps[index].name ?? "App")
                }
                Button("Review & Batch Sign", systemImage: "signature") { batch = true }.disabled(inbox.apps.isEmpty)
                Button("Clear Collection", systemImage: "tray", role: .destructive) { inbox.clear() }.disabled(inbox.uuids.isEmpty)
            }
        }.navigationTitle("When Apps Arrive")
            .sheet(isPresented: $batch) { BatchSigningView(apps: inbox.apps, mode: .sign) }
    }
}

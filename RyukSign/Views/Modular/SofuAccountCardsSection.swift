import SwiftUI
import NimbleViews

struct SofuAccountCardsSection: View {
    @ObservedObject private var manager = ODAppleIDManager.shared
    @ObservedObject private var refresh = SofuAccountRefreshCoordinator.shared
    @State private var revision = 0
    private var records: [String: ODAppleIDSignedApps.Info] { ODAppleIDSignedApps.shared.all() }
    var body: some View {
        NBSection("Apple ID & Accounts", systemName: "person.2") {
            ForEach(manager.savedAccounts, id: \.appleID) { account in
                VStack(alignment: .leading, spacing: 10) {
                    Label(account.displayName, systemImage: "person.crop.circle")
                        .font(.headline)
                    Text(account.appleID).font(.caption).foregroundStyle(.secondary)
                    let owned = ODAppleIDSignedApps.latestRecords(records, accountID: account.appleID, teamID: account.teamID)
                    let active = Set(owned.values.filter { $0.expiration > Date() }.map(\.bundleIdentifier)).count
                    NBPillView(title: "\(active) active library profiles", icon: "app.badge", color: .accentColor, index: 0, count: 1)
                    if account.teamIsFree {
                        LabeledContent("Free app slots", value: "Not verified · limit 3")
                            .font(.caption)
                    }
                    if let inventory = manager.portalInventories[account.appleID.lowercased()], inventory.teamID == account.teamID {
                        LabeledContent("Registered App IDs", value: String(inventory.appIDs.count))
                        LabeledContent("Development certificates", value: String(inventory.certificateCount))
                        Text("Portal checked \(inventory.checkedAt.formatted(date: .abbreviated, time: .shortened))")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Button("Check Developer Portal", systemImage: "arrow.clockwise.circle") {
                        manager.switchActiveAccount(to: account.appleID)
                        Task { await manager.refreshPortalInventory() }
                    }
                    if let expiry = owned.values.map(\.expiration).min() {
                        Text("Earliest library expiry: \(expiry.formatted(date: .abbreviated, time: .omitted))").font(.caption)
                    }
                    HStack {
                        Button("Refresh Now", systemImage: "arrow.clockwise") {
                            Task { await refresh.refresh(accountID: account.appleID, teamID: account.teamID) }
                        }
                        Menu {
                            ForEach(records.keys.sorted(), id: \.self) { uuid in
                                if let record = records[uuid], record.accountID?.caseInsensitiveCompare(account.appleID) != .orderedSame {
                                    Button(record.name) { Task { await refresh.reassign(uuid: uuid, accountID: account.appleID) } }
                                }
                            }
                        } label: { Label("Re-Assign App", systemImage: "person.2.arrow.trianglehead.counterclockwise") }
                    }.buttonStyle(.borderless)
                }.padding(.vertical, 4)
            }
            .disabled(refresh.busy || manager.isWorking || manager.isSigningOperationActive)
            NavigationLink { ODAppleIDView() } label: { Label("Manage Accounts", systemImage: "person.crop.circle.badge.plus") }
            if let error = manager.portalInventoryError { Text(error).font(.caption).foregroundStyle(.secondary) }
            if refresh.busy { ProgressView("Signing account-owned apps…") }
            if let message = refresh.message { Text(message).font(.caption).foregroundStyle(.secondary) }
            NBInfoCaption("Installed free-app slots are not verified.", detail: "Portal App IDs and certificates are not installed-app slots. Library profiles are not a live installed-app slot count. Refresh signs retained archives and queues the native installer. Re-assignment needs an authenticated target account and does not automatically remove an old installation.")
                .font(.caption).foregroundStyle(.secondary)
        }
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in revision &+= 1 }
    }
}

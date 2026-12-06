import SwiftUI

struct SofuExpiryRefreshCard: View {
    @ObservedObject private var manager = ODAppleIDManager.shared
    @ObservedObject private var refresh = SofuAccountRefreshCoordinator.shared
    @State private var revision = 0
    private var expiring: [ODAppleIDSignedApps.Info] {
        guard let account = manager.account else { return [] }
        return ODAppleIDSignedApps.latestRecords(ODAppleIDSignedApps.shared.all(), accountID: account.appleID, teamID: account.teamID)
            .values.filter { $0.expiration <= Date().addingTimeInterval(2 * 86400) }
            .sorted { $0.expiration < $1.expiration }
    }
    var body: some View {
        SofuGlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("Expiring Soon", systemImage: "clock.badge.exclamationmark").font(.headline)
                if manager.isSignedIn {
                    if expiring.isEmpty { Text("No account-owned library profiles expire in the next two days.").font(.caption).foregroundStyle(.secondary) }
                    ForEach(Array(expiring.enumerated()), id: \.offset) { _, app in
                        HStack { Text(app.name); Spacer(); Text(app.expiration, style: .relative).font(.caption).foregroundStyle(.secondary) }
                    }
                    Button("Refresh All", systemImage: "arrow.clockwise") {
                        guard let account = manager.account else { return }
                        Task { await refresh.refresh(accountID: account.appleID, teamID: account.teamID) }
                    }.disabled(refresh.busy || expiring.isEmpty)
                } else {
                    NavigationLink { ODAppleIDView() } label: { Label("Set Up Signing Account", systemImage: "person.crop.circle.badge.plus") }
                }
                if refresh.busy { ProgressView() }
                if let message = refresh.message { Text(message).font(.caption).foregroundStyle(.secondary) }
                Text("Refresh signs retained archives for the active account. Approve the queued native installations to renew apps on this device.").font(.caption).foregroundStyle(.secondary)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in revision &+= 1 }
    }
}

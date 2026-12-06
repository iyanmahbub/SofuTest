//
//  UpdatesSettingsView.swift
//  RyukSign
//
//  Granular auto-update controls inspired by BatSign (8yy/BatSign).
//

import SwiftUI
import UserNotifications

struct UpdateSchedulingControlsSections: View {
	@AppStorage("SofuTest.updates.wifiOnly") private var wifiOnlyDownloads = true
	@AppStorage("SofuTest.updates.nightOnlyWindow") private var nightOnlyInstallWindow = false
	@AppStorage("SofuTest.updates.holdAll") private var holdAllUpdates = false
	@AppStorage("SofuTest.updates.pinCertificate") private var pinCertificateForUpdates = true

	var body: some View {
		Group {
			Section {
				Toggle(.localized("Wi-Fi Only Downloads"), isOn: $wifiOnlyDownloads)
				Toggle(.localized("Night-Only Install Window (12 AM – 6 AM)"), isOn: $nightOnlyInstallWindow)
				Toggle(.localized("Hold All Updates"), isOn: $holdAllUpdates)
			} header: {
				Text(.localized("Auto-Update Schedule"))
			} footer: {
				Text(.localized("Control automatic checks. iOS still requires installation consent."))
			}

			Section {
				Toggle(.localized("Pin App Certificate on Update"), isOn: $pinCertificateForUpdates)
			} header: {
				Text(.localized("Certificate Continuity"))
			} footer: {
				Text(.localized("Reuse the newest library copy’s certificate and exact bundle ID for automatic updates. Invalid pins stop signing. Data and keychain continuity depend on iOS, team and entitlements; back up before replacing an app."))
			}
		}
	}
}

struct SofuAutomationSettingsSection: View {
    @AppStorage("Feather.selfUpdateAutoCheck") private var automatic = true
    @AppStorage("SofuTest.updates.wifiOnly") private var wifiOnly = true
    @AppStorage("SofuTest.updates.nightOnlyWindow") private var nightOnly = false
    @AppStorage(AutoSignManager.enabledKey) private var autoSign = false
    @AppStorage(InstallCleanup.otherVersionsKey) private var cleanup = "ask"
    @AppStorage("SufoStore.automation.checkInterval") private var interval = 6
    var body: some View {
        Section("Automation") {
            Toggle(isOn: $automatic) { Label("Update Automatically", systemImage: "arrow.triangle.2.circlepath") }
            Picker(selection: $interval) {
                Text("Every Hour").tag(1)
                Text("Every 6 Hours").tag(6)
                Text("Every 12 Hours").tag(12)
                Text("Daily").tag(24)
            } label: { Label("Check Interval", systemImage: "clock") }
            Picker(selection: $wifiOnly) {
                Text("Any Connection").tag(false)
                Text("Wi-Fi Only").tag(true)
            } label: { Label("Download Over", systemImage: "wifi") }
            Toggle(isOn: $nightOnly) { Label("Active Window · Midnight–6 AM", systemImage: "moon") }
            NavigationLink { SofuArrivalSettingsView() } label: { Label("When Apps Arrive", systemImage: "tray.and.arrow.down") }
            Toggle(isOn: $autoSign) { Label("Auto-Sign Imported Apps", systemImage: "signature") }
            NavigationLink { SofuRefreshPolicyView() } label: { Label("Keep Apps Signed", systemImage: "calendar.badge.clock") }
            Picker(selection: Binding(get: { ODRevocationPolicy.current }, set: { ODRevocationPolicy.current = $0 })) {
                ForEach(ODRevocationPolicy.allCases) { Text($0.rawValue).tag($0) }
            } label: { Label("Revoked App Policy", systemImage: "exclamationmark.shield") }
            .accessibilityIdentifier("Settings.revocationPolicy")
            Picker(selection: $cleanup) {
                Text("Keep").tag("keep")
                Text("Ask Each Time").tag("ask")
                Text("Delete Library Copies").tag("delete")
            } label: { Label("Replace Old Versions", systemImage: "arrow.triangle.2.circlepath") }
            Text("iOS controls background execution and installation consent. Revocation policy does not repair a revoked certificate; renewal requires a valid identity and device connection.").font(.footnote).foregroundStyle(.secondary)
        }
    }
}


struct BatSignPolicySection: View {
    @AppStorage("SofuTest.updates.holdAll") private var hold = false
    @AppStorage("SofuTest.updates.pinCertificate") private var pin = true
    @AppStorage(AltLoadRefreshEngine.selfHealKey) private var heal = false
    @AppStorage(AppUpdateChecker.badgeKey) private var badge = false
    @ObservedObject private var engine = AltLoadRefreshEngine.shared
    var body: some View {
        Section {
            Toggle("Hold Automatic Updates", isOn: $hold)
            Toggle("Reuse App Signing Identity", isOn: $pin)
            Toggle("Self-Heal Invalid Certificates", isOn: $heal)
            Toggle("Home Screen Update Badge", isOn: $badge)
                .onChange(of: badge) { value in
                    if value {
                        UNUserNotificationCenter.current().requestAuthorization(options: [.badge]) { _, _ in
                            Task { @MainActor in AppUpdateChecker.shared.refreshBadge() }
                        }
                    } else { AppUpdateChecker.shared.refreshBadge() }
                }
            Button("Run Self-Heal Check", systemImage: "arrow.clockwise") { Task { await engine.healIfEnabled() } }
                .disabled(!heal)
            Button("Install Ready Apps in Allowed Window") { engine.flushDeferredInstalls() }
            if let message = engine.message { Text(message).font(.footnote).foregroundStyle(.secondary) }
        } header: { Text("Continuity & Recovery") } footer: {
            Text("Self-Heal is opt-in and runs while open/unlocked. It requires a retained IPA and a fresh valid replacement certificate from the same team. Existing archives are kept. iOS consent is required; app data and keychain survival are not guaranteed. Night-only installs wait until midnight–6 AM with SufoStore open. Holds block automatic work, not manual installs.")
        }
    }
}

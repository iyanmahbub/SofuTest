//
//  UpdatesSettingsView.swift
//  RyukSign
//
//  Granular auto-update controls inspired by BatSign (8yy/BatSign).
//

import SwiftUI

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
				Text(.localized("Re-sign updated apps using their previously bound certificate to preserve app container data and logins."))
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

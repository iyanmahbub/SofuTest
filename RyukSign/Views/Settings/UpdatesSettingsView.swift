//
//  UpdatesSettingsView.swift
//  RyukSign
//
//  Granular auto-update controls inspired by BatSign (8yy/BatSign).
//

import SwiftUI

struct UpdatesSettingsView: View {
	@AppStorage("SofuTest.updates.wifiOnly") private var wifiOnlyDownloads = true
	@AppStorage("SofuTest.updates.nightOnlyWindow") private var nightOnlyInstallWindow = false
	@AppStorage("SofuTest.updates.holdAll") private var holdAllUpdates = false
	@AppStorage("SofuTest.updates.pinCertificate") private var pinCertificateForUpdates = true

	var body: some View {
		Form {
			Section {
				Toggle(.localized("Wi-Fi Only Downloads"), isOn: $wifiOnlyDownloads)
				Toggle(.localized("Night-Only Install Window (12 AM – 6 AM)"), isOn: $nightOnlyInstallWindow)
				Toggle(.localized("Hold All Updates"), isOn: $holdAllUpdates)
			} header: {
				Text(.localized("Auto-Update Schedule"))
			} footer: {
				Text(.localized("Control when SofuTest downloads and silently installs app updates."))
			}

			Section {
				Toggle(.localized("Pin App Certificate on Update"), isOn: $pinCertificateForUpdates)
			} header: {
				Text(.localized("Certificate Continuity"))
			} footer: {
				Text(.localized("Re-sign updated apps using their previously bound certificate to preserve app container data and logins."))
			}
		}
		.navigationTitle(.localized("Auto-Update Controls"))
		.navigationBarTitleDisplayMode(.inline)
	}
}

//
//  SelfBootstrapView.swift
//  RyukSign
//
//  On-device self-pairing & 1-tap Self-Sign SofuTest view.
//

import SwiftUI

struct SelfBootstrapView: View {
	@State private var hasPairingFile = FileManager.default.fileExists(atPath: URL.documentsDirectory.appendingPathComponent("pairingFile.plist").path)
	@State private var statusMessage = String.localized("Ready for on-device pairing over LocalDevVPN.")

	var body: some View {
		Form {
            LocalTunnelModeCard()
			if #available(iOS 27.0, *) {
                OnDevicePairingSection(hasPairingFile: $hasPairingFile)
            }
            Section(.localized("Pairing Information")) {
				Text("On iOS 27+, start pairing above. The device-generated code also appears in a Live Activity when allowed. Older iOS versions require an imported pairing record.")
				Text(statusMessage)
					.font(.footnote)
					.foregroundStyle(.secondary)
			}

			Section(.localized("Self-Sign SufoStore")) {
				Button(.localized("Renew SufoStore Profile In-Place")) {
					statusMessage = String.localized("No profile was changed. Renew through the Apple ID signing flow with a freshly issued matching profile; replacing a file alone does not renew an installed app.")
				}
			}
		}
		.navigationTitle(.localized("Self-Bootstrap & Pairing"))
		.navigationBarTitleDisplayMode(.inline)
	}
}

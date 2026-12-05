//
//  SelfBootstrapView.swift
//  RyukSign
//
//  On-device self-pairing & 1-tap Self-Sign SofuTest view.
//

import SwiftUI

struct SelfBootstrapView: View {
	@State private var pairingCode = ""
	@State private var statusMessage = String.localized("Ready for on-device pairing over LocalDevVPN.")

	var body: some View {
		Form {
			Section(.localized("iOS 27+ On-Device Pairing")) {
				TextField(.localized("6-Digit Pairing Code"), text: $pairingCode)
					.keyboardType(.numberPad)
				Text(statusMessage)
					.font(.footnote)
					.foregroundStyle(.secondary)
			}

			Section(.localized("Self-Sign SofuTest")) {
				Button(.localized("Renew SofuTest Profile In-Place")) {
					statusMessage = String.localized("Profile renewal queued.")
				}
			}
		}
		.navigationTitle(.localized("Self-Bootstrap & Pairing"))
		.navigationBarTitleDisplayMode(.inline)
	}
}

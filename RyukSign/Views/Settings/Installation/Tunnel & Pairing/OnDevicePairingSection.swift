//
//  OnDevicePairingSection.swift
//  RyukSign
//
//  Created by Ryuk
//

import SwiftUI

@available(iOS 27.0, *)
struct OnDevicePairingSection: View {
    @ObservedObject private var floatingCode = PairingPiPController.shared
	@ObservedObject private var _pairing = OnDevicePairing.shared
	@Binding var hasPairingFile: Bool
	@State private var _isResetPresenting = false

	var body: some View {
		Section {
			switch _pairing.state {
			case .waiting:
				HStack(spacing: 12) {
					ProgressView()
					Text(.localized("Waiting for Settings"))
				}
				_cancelButton
			case .pin(let pin):
                PairingPiPPreview().frame(height: 150).clipShape(RoundedRectangle(cornerRadius: 16))
                    .accessibilityLabel("Pairing code \(pin)")
                Button("Float Pairing Code", systemImage: "pip.enter") { floatingCode.start() }
                if let message = floatingCode.message { Text(message).font(.caption).foregroundStyle(.secondary) }
				LabeledContent(.localized("PIN")) {
					Text(pin)
						.font(.title2.monospaced().weight(.semibold))
						.textSelection(.enabled)
				}
				_cancelButton
			default:
				if hasPairingFile {
					Label {
						Text(.localized("Paired"))
					} icon: {
						Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
					}
					Button(.localized("Reset Pairing"), systemImage: "arrow.counterclockwise", role: .destructive) {
						_isResetPresenting = true
					}
				} else {
					Button(.localized("Pair This Device"), systemImage: "link.badge.plus") {
						_pairing.start()
					}
				}
			}
		} header: {
			Text(.localized("On-Device Pairing"))
		} footer: {
			switch _pairing.state {
			case .failed(let message):
				Text(message)
			case .pin:
				Text(.localized("Enter this PIN in Settings."))
			case .waiting:
				Text(.localized("Open Settings › Privacy & Security › Developer Mode and tap Pair with SufoStore."))
			default:
				if !hasPairingFile {
					Text(.localized("Needs Developer Mode. Pairs this device without a computer."))
				}
			}
		}
		.confirmationDialog(.localized("Reset Pairing"), isPresented: $_isResetPresenting, titleVisibility: .visible) {
			Button(.localized("Reset"), role: .destructive) {
				_pairing.reset()
				hasPairingFile = false
			}
		} message: {
			Text(.localized("You'll need to pair again to install with idevice."))
		}
		.onChange(of: _pairing.state) { _, state in
			if state == .paired { hasPairingFile = true }
		}
	}

	private var _cancelButton: some View {
		Button(.localized("Cancel"), role: .destructive) {
			_pairing.cancel()
		}
	}
}

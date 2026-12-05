//
//  LocationSpooferView.swift
//  RyukSign
//
//  MapKit GPS Location Spoofer & GPX/KML route playback over LocalDevVPN.
//

import SwiftUI
import MapKit

struct LocationSpooferView: View {
	@State private var position: MapCameraPosition = .automatic
	@State private var latitudeText = "37.3346"
	@State private var longitudeText = "-122.0090"
	@State private var isSpoofingActive = false

	var body: some View {
		Form {
			Section(.localized("Target Coordinates")) {
				TextField(.localized("Latitude"), text: $latitudeText)
					.keyboardType(.decimalPad)
				TextField(.localized("Longitude"), text: $longitudeText)
					.keyboardType(.decimalPad)
				Toggle(.localized("Enable Location Spoofing"), isOn: $isSpoofingActive)
			}

			Section(.localized("Map Preview")) {
				Map(position: $position)
					.frame(height: 220)
					.clipShape(RoundedRectangle(cornerRadius: 12))
			}
		}
		.navigationTitle(.localized("Location Spoofer"))
		.navigationBarTitleDisplayMode(.inline)
	}
}

//
//  LocationSpooferView.swift
//  RyukSign
//
//  MapKit GPS Location Spoofer & GPX/KML route playback over LocalDevVPN.
//

import SwiftUI
import MapKit
import UniformTypeIdentifiers

struct LocationSpooferView: View {
    var body: some View {
        if #available(iOS 17.0, *) {
            LocationRoutePreviewView()
        } else {
            Text("Map route previews require iOS 17 or later.")
                .padding()
                .navigationTitle(.localized("Location Spoofer"))
        }
    }
}

@available(iOS 17.0, *)
private struct LocationRoutePreviewView: View {
	@State private var position: MapCameraPosition = .automatic
	@State private var latitudeText = "37.3346"
	@State private var longitudeText = "-122.0090"
	@State private var isSpoofingActive = false
    @StateObject private var route = LocationRoutePlayback()
    @State private var showRouteImporter = false
    @State private var routeError: String?

	var body: some View {
		Form {
			Section(.localized("Target Coordinates")) {
				TextField(.localized("Latitude"), text: $latitudeText)
					.keyboardType(.decimalPad)
				TextField(.localized("Longitude"), text: $longitudeText)
					.keyboardType(.decimalPad)
				Toggle(.localized("Enable Location Spoofing"), isOn: $isSpoofingActive)
                        .disabled(true)
                    Text("Device location simulation is not connected in this build. Route playback below is a map preview only; LocalDevVPN alone does not change GPS.").font(.footnote).foregroundStyle(.secondary)
                    Button("Save Coordinate") {
                        do {
                            guard let lat = Double(latitudeText), let lon = Double(longitudeText) else { throw RouteError.invalidCoordinate }
                            route.save(try RouteCoordinate(latitude: lat, longitude: lon))
                        } catch { routeError = error.localizedDescription }
                    }
			}

			Section(.localized("Map Preview")) {
				Map(position: $position) {
                        if let current = route.current { Marker("Route preview", coordinate: current.coordinate) }
                        if route.points.count > 1 { MapPolyline(coordinates: route.points.map(\.coordinate)).stroke(.blue, lineWidth: 3) }
                    }
					.frame(height: 220)
					.clipShape(RoundedRectangle(cornerRadius: 12))
			}
            Section("Route Playback · Preview Only") {
                Button("Import GPX / KML / GeoJSON") { showRouteImporter = true }
                Picker("Speed", selection: $route.speed) {
                    ForEach(LocationRoutePlayback.Speed.allCases) { Text($0.rawValue).tag($0) }
                }
                Text("\(route.points.count) route points")
                Button(route.running ? "Stop Preview" : "Play Preview") { if route.running { route.stop() } else { route.play() } }
                    .disabled(route.points.isEmpty)
                if let current = route.current { Text("\(current.latitude), \(current.longitude)").font(.caption.monospaced()).textSelection(.enabled) }
            }
            Section("Saved Places") {
                ForEach(route.favorites) { place in
                    Button("\(place.latitude), \(place.longitude)") {
                        latitudeText = String(place.latitude); longitudeText = String(place.longitude)
                        route.current = place
                        position = .region(MKCoordinateRegion(center: place.coordinate, span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)))
                    }
                }.onDelete(perform: route.remove)
            }
		}
        .fileImporter(isPresented: $showRouteImporter, allowedContentTypes: ["gpx", "kml", "geojson"].compactMap { UTType(filenameExtension: $0) }, allowsMultipleSelection: false) { result in
            do {
                guard let url = try result.get().first else { return }
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
                guard size <= 5 * 1024 * 1024 else { throw RouteError.tooLarge }
                let points = try LocationRouteParser.parse(Data(contentsOf: url), extension: url.pathExtension)
                route.stop(); route.points = points; route.current = points.first
                if let point = points.first { position = .region(MKCoordinateRegion(center: point.coordinate, span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03))) }
            } catch { routeError = error.localizedDescription }
        }
        .alert("Route", isPresented: Binding(get: { routeError != nil }, set: { if !$0 { routeError = nil } })) { Button("OK", role: .cancel) {} } message: { Text(routeError ?? "") }
        .onDisappear { route.stop() }
		.navigationTitle(.localized("Location Spoofer"))
		.navigationBarTitleDisplayMode(.inline)
	}
}

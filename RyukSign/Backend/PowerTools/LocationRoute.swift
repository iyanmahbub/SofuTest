// SPDX-License-Identifier: GPL-3.0-or-later
import Foundation
import CoreLocation
import SwiftUI

struct RouteCoordinate: Codable, Identifiable {
    var id: UUID = UUID()
    var latitude: Double
    var longitude: Double
    var coordinate: CLLocationCoordinate2D { .init(latitude: latitude, longitude: longitude) }
    init(latitude: Double, longitude: Double) throws {
        guard latitude.isFinite, longitude.isFinite, (-90...90).contains(latitude), (-180...180).contains(longitude) else {
            throw RouteError.invalidCoordinate
        }
        self.latitude = latitude; self.longitude = longitude
    }
}
enum RouteError: LocalizedError {
    case invalidCoordinate, emptyRoute, tooLarge, malformed
    var errorDescription: String? {
        switch self {
        case .invalidCoordinate: return "The route contains an invalid latitude or longitude."
        case .emptyRoute: return "No supported route coordinates found."
        case .tooLarge: return "Routes are limited to 5 MB and 50,000 points."
        case .malformed: return "The route is malformed or uses an unsupported geometry."
        }
    }
}
enum LocationRouteParser {
    static func parse(_ data: Data, extension suffix: String) throws -> [RouteCoordinate] {
        guard data.count <= 5 * 1024 * 1024 else { throw RouteError.tooLarge }
        var points: [RouteCoordinate]
        if ["geojson", "json"].contains(suffix.lowercased()) {
            let object = try JSONSerialization.jsonObject(with: data)
            points = try geometry(object)
        } else if ["gpx", "kml"].contains(suffix.lowercased()) {
            let delegate = RouteXMLReader()
            let parser = XMLParser(data: data)
            parser.shouldResolveExternalEntities = false
            parser.delegate = delegate
            guard parser.parse(), delegate.error == nil else { throw delegate.error ?? RouteError.malformed }
            points = delegate.points
        } else { throw RouteError.malformed }
        guard !points.isEmpty else { throw RouteError.emptyRoute }
        guard points.count <= 50_000 else { throw RouteError.tooLarge }
        // Do not retain repeated, stationary vertices.
        points = points.enumerated().filter { index, point in
            index == 0 || point.latitude != points[index - 1].latitude || point.longitude != points[index - 1].longitude
        }.map(\.element)
        return points
    }
    private static func geometry(_ value: Any) throws -> [RouteCoordinate] {
        guard let dict = value as? [String: Any], let type = dict["type"] as? String else { throw RouteError.malformed }
        if type == "Feature" {
            guard let item = dict["geometry"] else { throw RouteError.malformed }
            return try geometry(item)
        }
        if type == "FeatureCollection", let list = dict["features"] as? [Any] {
            // Avoid silently drawing a drive between disconnected route segments.
            guard list.count == 1, let first = list.first else { throw RouteError.malformed }
            return try geometry(first)
        }
        guard type == "LineString", let coordinates = dict["coordinates"] as? [[Double]] else { throw RouteError.malformed }
        return try coordinates.map {
            guard $0.count >= 2 else { throw RouteError.malformed }
            return try RouteCoordinate(latitude: $0[1], longitude: $0[0])
        }
    }
}
private final class RouteXMLReader: NSObject, XMLParserDelegate {
    var points: [RouteCoordinate] = []
    var error: Error?
    private var buffer = ""
    private var collecting = false
    func parser(_ parser: XMLParser, didStartElement element: String, namespaceURI: String?, qualifiedName: String?, attributes: [String: String]) {
        do {
            if ["trkpt", "rtept", "wpt"].contains(element) {
                guard let lat = attributes["lat"].flatMap(Double.init), let lon = attributes["lon"].flatMap(Double.init) else { throw RouteError.malformed }
                points.append(try RouteCoordinate(latitude: lat, longitude: lon))
            }
            if element == "coordinates" || element == "gx:coord" { collecting = true; buffer = "" }
            if points.count > 50_000 { throw RouteError.tooLarge }
        } catch { self.error = error; parser.abortParsing() }
    }
    func parser(_ parser: XMLParser, foundCharacters string: String) { if collecting { buffer += string } }
    func parser(_ parser: XMLParser, didEndElement element: String, namespaceURI: String?, qualifiedName: String?) {
        guard element == "coordinates" || element == "gx:coord" else { return }
        collecting = false
        do {
            let tuples = element == "gx:coord" ? [buffer.trimmingCharacters(in: .whitespacesAndNewlines)] : buffer.split(whereSeparator: { $0.isWhitespace }).map(String.init)
            for tuple in tuples {
                let values = element == "gx:coord" ? tuple.split(whereSeparator: { $0.isWhitespace }).map(String.init) : tuple.components(separatedBy: ",")
                guard values.count >= 2, let lon = Double(values[0]), let lat = Double(values[1]) else { throw RouteError.malformed }
                points.append(try RouteCoordinate(latitude: lat, longitude: lon))
                if points.count > 50_000 { throw RouteError.tooLarge }
            }
        } catch { self.error = error; parser.abortParsing() }
    }
}

@MainActor
final class LocationRoutePlayback: ObservableObject {
    enum Speed: String, CaseIterable, Identifiable {
        case walk = "Walk", cycle = "Cycle", drive = "Drive"
        var id: String { rawValue }
        var metersPerSecond: Double { switch self { case .walk: return 1.4; case .cycle: return 5.5; case .drive: return 13.9 } }
    }
    @Published var points: [RouteCoordinate] = []
    @Published var current: RouteCoordinate?
    @Published var running = false
    @Published var speed: Speed = .walk
    @Published var favorites: [RouteCoordinate] = []
    private var job: Task<Void, Never>?
    init() {
        if let data = UserDefaults.standard.data(forKey: "SofuTest.savedPlaces.v1"),
           let stored = try? JSONDecoder().decode([RouteCoordinate].self, from: data) {
            favorites = stored.filter { CLLocationCoordinate2DIsValid($0.coordinate) }
        }
    }
    func save(_ coordinate: RouteCoordinate) {
        guard !favorites.contains(where: { $0.latitude == coordinate.latitude && $0.longitude == coordinate.longitude }) else { return }
        favorites.append(coordinate); persist()
    }
    func remove(_ offsets: IndexSet) { favorites.remove(atOffsets: offsets); persist() }
    private func persist() { if let data = try? JSONEncoder().encode(favorites) { UserDefaults.standard.set(data, forKey: "SofuTest.savedPlaces.v1") } }
    func stop() { job?.cancel(); job = nil; running = false }
    func play() {
        stop()
        guard let first = points.first else { return }
        current = first; running = true
        let route = points
        job = Task { [weak self] in
            guard let self else { return }
            defer { self.running = false }
            for next in route.dropFirst() {
                guard let start = current else { break }
                let distance = CLLocation(latitude: start.latitude, longitude: start.longitude)
                    .distance(from: CLLocation(latitude: next.latitude, longitude: next.longitude))
                var traveled = 0.0
                while traveled < distance {
                    do { try await Task.sleep(for: .seconds(1)) } catch { return }
                    guard !Task.isCancelled else { return }
                    traveled += speed.metersPerSecond
                    let fraction = min(1, traveled / max(distance, 0.001))
                    var deltaLongitude = next.longitude - start.longitude
                    if deltaLongitude > 180 { deltaLongitude -= 360 }
                    if deltaLongitude < -180 { deltaLongitude += 360 }
                    let longitude = (start.longitude + deltaLongitude * fraction + 540).truncatingRemainder(dividingBy: 360) - 180
                    current = try? RouteCoordinate(latitude: start.latitude + (next.latitude - start.latitude) * fraction, longitude: longitude)
                }
                current = next
            }
        }
    }
}

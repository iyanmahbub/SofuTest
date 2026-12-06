import Foundation
import Combine

@MainActor
final class InstalledAppRegistry: ObservableObject {
    static let shared = InstalledAppRegistry()
    private static let key = "SufoStore.installedBundleAliases.v1"
    @Published private(set) var revision = 0
    private let defaults: UserDefaults
    private var aliases: [String: String]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        aliases = defaults.dictionary(forKey: Self.key) as? [String: String] ?? [:]
    }
    func remember(source: String, installed: String) {
        guard !source.isEmpty, !installed.isEmpty else { return }
        aliases[source] = installed
        defaults.set(aliases, forKey: Self.key)
        revision += 1
    }
    struct Status: Equatable {
        let identifier: String
        let updateAvailable: Bool
        var title: String { updateAvailable ? "UPDATE" : "OPEN" }
    }
    func status(source: String, version: String?, localIdentifiers: [String] = [], lookup: (String) -> InstalledAppState? = InstalledAppState.current) -> Status? {
        var candidates = aliases[source].map { [$0] } ?? []
        for identifier in localIdentifiers where !candidates.contains(identifier) { candidates.append(identifier) }
        if !candidates.contains(source) { candidates.append(source) }
        for candidate in candidates {
            guard let installed = lookup(candidate) else { continue }
            return Status(identifier: candidate, updateAvailable: Self.isNewer(version, than: installed.version))
        }
        return nil
    }
    nonisolated static func isNewer(_ source: String?, than installed: String?) -> Bool {
        guard let source, let installed, !source.isEmpty, !installed.isEmpty else { return false }
        func components(_ value: String) -> [Int]? {
            let parts = value.split(separator: ".", omittingEmptySubsequences: false)
            let result = parts.compactMap { Int($0) }
            return result.count == parts.count && result.allSatisfy { $0 >= 0 } ? result : nil
        }
        if let left = components(source), let right = components(installed) {
            for index in 0..<max(left.count, right.count) {
                let a = index < left.count ? left[index] : 0
                let b = index < right.count ? right[index] : 0
                if a != b { return a > b }
            }
            return false
        }
        return source.compare(installed, options: [.numeric, .caseInsensitive]) == .orderedDescending
    }
}

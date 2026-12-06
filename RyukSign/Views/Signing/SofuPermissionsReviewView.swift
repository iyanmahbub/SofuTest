import SwiftUI

struct SofuEntitlementChange: Identifiable {
    var id: String { key }
    let key: String
    let before: String?
    let after: String?
    var changed: Bool { before != after }

    static func compare(original: [String: Any], proposed: [String: Any]) -> [Self] {
        Set(original.keys).union(proposed.keys).sorted().map { key in
            Self(key: key, before: original[key].map(render), after: proposed[key].map(render))
        }
    }
    private static func render(_ value: Any) -> String {
        if JSONSerialization.isValidJSONObject([value]),
           let data = try? JSONSerialization.data(withJSONObject: [value], options: [.sortedKeys]),
           let text = String(data: data, encoding: .utf8) { return text }
        return String(describing: value)
    }
}

struct SofuPermissionsReviewView: View {
    let app: AppInfoPresentable
    @State private var permissions: [AppPermissionItem] = []
    @State private var changes: [SofuEntitlementChange] = []
    @State private var status = "Reading bundle metadata…"
    var body: some View {
        List {
            Section("Requested Permissions") {
                ForEach(permissions) { permission in
                    Label {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(permission.title)
                            Text(permission.description).font(.caption).foregroundStyle(.secondary)
                        }
                    } icon: { Image(systemName: permission.icon).foregroundStyle(.tint) }
                }
                if permissions.isEmpty { Text("No recognized usage descriptions found.").foregroundStyle(.secondary) }
            }
            Section("Entitlements Comparison") {
                Text(status).font(.caption).foregroundStyle(.secondary)
                ForEach(changes) { change in
                    VStack(alignment: .leading, spacing: 4) {
                        Label(change.key, systemImage: change.changed ? "arrow.left.arrow.right" : "equal")
                            .font(.subheadline).foregroundStyle(change.changed ? Color.accentColor : .primary)
                        Text("Current: \(change.before ?? "Absent")").font(.caption).textSelection(.enabled)
                        if change.changed { Text("Custom file: \(change.after ?? "Absent")").font(.caption).textSelection(.enabled) }
                    }
                }
            }
        }.navigationTitle("Permissions & Entitlements")
            .task { load() }
    }
    private func load() {
        guard let directory = Storage.shared.getAppDirectory(for: app), let bundle = Bundle(url: directory) else {
            status = "The retained app bundle is unavailable. Import its IPA again."
            return
        }
        permissions = AppPermissionItem.parse(from: bundle.infoDictionary ?? [:])
        let original = bundle.executableURL.flatMap(MachOEntitlements.read(forExecutableAt:))
        var proposed = original ?? [:]
        if let url = OptionsManager.shared.options.appEntitlementsFile {
            guard let data = try? Data(contentsOf: url),
                  let values = (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [String: Any] else {
                status = "The configured custom entitlements file is unreadable."
                return
            }
            proposed = values
            status = "Current embedded keys compared with the configured custom file. The signer and provisioning profile may change the final result."
        } else {
            status = "Current embedded keys; no custom entitlements file selected. This is not a prediction of final signed entitlements."
        }
        if original == nil { status += " Embedded entitlements could not be decoded." }
        changes = SofuEntitlementChange.compare(original: original ?? [:], proposed: proposed)
    }
}

import Foundation

enum HybridTunnelReadiness: Equatable {
    case notChecked
    case routeUnavailable
    case pairingMissing
    case readyForHandshake

    static func evaluate(routeReachable: Bool, pairingPresent: Bool) -> Self {
        guard routeReachable else { return .routeUnavailable }
        return pairingPresent ? .readyForHandshake : .pairingMissing
    }

    var label: String {
        switch self {
        case .notChecked: return "Not checked"
        case .routeUnavailable: return "Device route unavailable"
        case .pairingMissing: return "Route reachable · import pairing record"
        case .readyForHandshake: return "Route reachable · pairing handshake still required"
        }
    }
}

enum HybridTunnelPolicy {
    static func requiresTunnel(freeAccount: Bool?, hasImportedCertificate: Bool) -> Bool {
        if let freeAccount { return freeAccount }
        return !hasImportedCertificate
    }

    static func canUseBuiltIn(profileGrant: Bool, embeddedProvider: Bool, providerGrant: Bool, integrated: Bool) -> Bool {
        profileGrant && embeddedProvider && providerGrant && integrated
    }
}

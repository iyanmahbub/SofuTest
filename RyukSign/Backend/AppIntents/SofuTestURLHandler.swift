//
//  SofuTestURLHandler.swift
//  RyukSign
//
//  Custom URL scheme handler (sofutest://) inspired by BariStore / AltLoad / SideInstaller.
//

import Foundation

enum SofuTestURLAction {
	case install(URL)
	case addSource(URL)
	case pairingFile(Data)
	case certificate(data: Data, password: String)
	case jit(bundleID: String)
	case refresh
}

enum SofuTestURLHandler {
    static func validatedJITTarget(from action: SofuTestURLAction) -> String? {
        guard case .jit(let bundleID) = action, JITEnablerService.validBundleID(bundleID) else { return nil }
        return bundleID
    }
	static func parse(_ url: URL) -> SofuTestURLAction? {
		guard url.scheme?.lowercased() == "sofutest" else { return nil }
		let host = url.host?.lowercased() ?? ""
		let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        guard url.absoluteString.utf8.count <= 512 * 1024 else { return nil }
        var query: [String: String] = [:]
        for item in components?.queryItems ?? [] where query[item.name] == nil {
            query[item.name] = item.value
        }

		switch host {
		case "install":
			guard let raw = query["url"], let target = URL(string: raw) else { return nil }
			return .install(target)
		case "source":
			guard let raw = query["url"], let target = URL(string: raw) else { return nil }
			return .addSource(target)
		case "pairingfile":
			guard let b64 = query["data"], let data = Data(base64Encoded: b64) else { return nil }
			return .pairingFile(data)
		case "certificate":
			guard let b64 = query["data"], let data = Data(base64Encoded: b64) else { return nil }
			return .certificate(data: data, password: query["password"] ?? "")
		case "jit":
			guard let bundleID = query["bundleID"], !bundleID.isEmpty else { return nil }
			return .jit(bundleID: bundleID)
		case "refresh":
			return .refresh
		default:
			return nil
		}
	}
}

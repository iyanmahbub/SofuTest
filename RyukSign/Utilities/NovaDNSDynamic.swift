//
//  NovaDNSDynamic.swift
//  RyukSign
//
//  Ported from NexSideloading/NexStore
//

import Foundation

public enum NovaDNSDynamic {
	public static var customEndpointID: String {
		get { UserDefaults.standard.string(forKey: "SofuTest.novaDNSEndpointID") ?? "default" }
		set { UserDefaults.standard.set(newValue, forKey: "SofuTest.novaDNSEndpointID") }
	}

	public static let blockedAppleDomains: [String] = [
		"ocsp.apple.com",
		"ocsp2.apple.com",
		"valid.apple.com",
		"crl.apple.com",
		"certs.apple.com",
		"ppq.apple.com",
		"mesu.apple.com",
		"swscan.apple.com",
		"gdmf.apple.com",
		"guzzoni.apple.com",
		"axm-adm-enroll.apple.com",
		"axm-adm-mdm.apple.com",
		"axm-adm-scep.apple.com"
	]

	public static func sendRequest(endpoint: String) async {
		guard let url = URL(string: "https://api.novadev.vip/api/novadns-dynamic/\(endpoint)") else {
			return
		}
		var request = URLRequest(url: url)
		request.httpMethod = "GET"
		request.timeoutInterval = 8
		_ = try? await URLSession.shared.data(for: request)
	}

	public static func generateMobileConfig(endpointID: String = customEndpointID) -> String {
		let cleanID = endpointID.trimmingCharacters(in: .whitespacesAndNewlines)
		let id = cleanID.isEmpty ? "default" : cleanID
		let dohURL = "https://dns.novadev.vip/dns-query/\(id)"
		let payloadUUID = UUID().uuidString
		let dnsUUID = UUID().uuidString

		return """
		<?xml version="1.0" encoding="UTF-8"?>
		<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
		<plist version="1.0">
		<dict>
			<key>PayloadContent</key>
			<array>
				<dict>
					<key>DNSSettings</key>
					<dict>
						<key>DNSProtocol</key>
						<string>HTTPS</string>
						<key>ServerURL</key>
						<string>\(dohURL)</string>
					</dict>
					<key>PayloadDescription</key>
					<string>Configures NovaDNS Dynamic anti-revoke DNS-over-HTTPS.</string>
					<key>PayloadDisplayName</key>
					<string>NovaDNS Dynamic</string>
					<key>PayloadIdentifier</key>
					<string>com.sofutest.novadns.\(dnsUUID)</string>
					<key>PayloadType</key>
					<string>com.apple.dnsSettings.managed</string>
					<key>PayloadUUID</key>
					<string>\(dnsUUID)</string>
					<key>PayloadVersion</key>
					<integer>1</integer>
				</dict>
			</array>
			<key>PayloadDisplayName</key>
			<string>SofuTest NovaDNS Dynamic</string>
			<key>PayloadIdentifier</key>
			<string>com.sofutest.novadns.profile</string>
			<key>PayloadRemovalDisallowed</key>
			<false/>
			<key>PayloadType</key>
			<string>Configuration</string>
			<key>PayloadUUID</key>
			<string>\(payloadUUID)</string>
			<key>PayloadVersion</key>
			<integer>1</integer>
		</dict>
		</plist>
		"""
	}

	public static func exportMobileConfig(endpointID: String = customEndpointID) -> URL? {
		let xml = generateMobileConfig(endpointID: endpointID)
		let url = FileManager.default.temporaryDirectory.appendingPathComponent("NovaDNS-Dynamic.mobileconfig")
		do {
			try xml.write(to: url, atomically: true, encoding: .utf8)
			return url
		} catch {
			return nil
		}
	}
}

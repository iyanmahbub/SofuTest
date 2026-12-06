//
//  S3BucketInstallService.swift
//  RyukSign
//
//  S3-compatible bucket & custom HTTPS OTA delivery inspired by wax-signer (dylldev/wax-signer).
//

import Foundation

struct S3BucketConfig: Codable, Equatable {
	var endpointURL: String = ""
	var bucketName: String = ""
	var region: String = "auto"
	var accessKeyID: String = ""
	var secretAccessKey: String = ""
	var publicBaseURL: String = ""

	static var current: S3BucketConfig {
		get {
			guard let data = UserDefaults.standard.data(forKey: "SofuTest.s3BucketConfig"),
				  let decoded = try? JSONDecoder().decode(S3BucketConfig.self, from: data) else {
				return S3BucketConfig()
			}
			return decoded
		}
		set {
			if let data = try? JSONEncoder().encode(newValue) {
				UserDefaults.standard.set(data, forKey: "SofuTest.s3BucketConfig")
			}
		}
	}
}

enum S3BucketInstallService {
	static var customHTTPSServerURL: String {
		get { UserDefaults.standard.string(forKey: "SofuTest.customHTTPSServerURL") ?? "" }
		set { UserDefaults.standard.set(newValue, forKey: "SofuTest.customHTTPSServerURL") }
	}

	static func buildOTAManifest(ipaURL: URL, bundleID: String, version: String, title: String) -> String {
		"""
		<?xml version="1.0" encoding="UTF-8"?>
		<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
		<plist version="1.0">
		<dict>
			<key>items</key>
			<array>
				<dict>
					<key>assets</key>
					<array>
						<dict>
							<key>kind</key>
							<string>software-package</string>
							<key>url</key>
							<string>\(ipaURL.absoluteString)</string>
						</dict>
					</array>
					<key>metadata</key>
					<dict>
						<key>bundle-identifier</key>
						<string>\(bundleID)</string>
						<key>bundle-version</key>
						<string>\(version)</string>
						<key>kind</key>
						<string>software</string>
						<key>title</key>
						<string>\(title)</string>
					</dict>
				</dict>
			</array>
		</dict>
		</plist>
		"""
	}
}

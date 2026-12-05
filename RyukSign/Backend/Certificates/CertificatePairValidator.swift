//
//  CertificatePairValidator.swift
//  RyukSign
//
//  Cryptographic .p12 <-> .mobileprovision match validator inspired by SwiftIPA (xsxs18-dev/SwiftIPA).
//

import Foundation
import Security

enum CertificatePairValidator {
	static func isValidPair(p12Data: Data, provisionData: Data, password: String = "") -> Bool {
		let options = [kSecImportExportPassphrase as String: password] as CFDictionary
		var items: CFArray?
		guard SecPKCS12Import(p12Data as CFData, options, &items) == errSecSuccess,
			  let array = items as? [[String: Any]],
			  let first = array.first,
			  let identityRef = first[kSecImportItemIdentity as String] else {
			return false
		}
		let identity = identityRef as! SecIdentity
		var cert: SecCertificate?
		guard SecIdentityCopyCertificate(identity, &cert) == errSecSuccess,
			  let secCert = cert else {
			return false
		}
		let certData = SecCertificateCopyData(secCert) as Data
		return provisionData.range(of: certData) != nil
	}
}

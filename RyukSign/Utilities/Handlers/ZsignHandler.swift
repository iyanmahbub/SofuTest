//
//  ZsignHandler.swift
//  RyukSign
//
//  Created by samara on 17.04.2025.
//

import Foundation
import Zsign
import UIKit

final class ZsignHandler {
	var hadError: Error?
    var appleIDMaterial: ODAppleIDSigningMaterial?
	
	private var _appUrl: URL
	private var _options: Options
	private var _certificate: CertificatePair?
	
	init(
		appUrl: URL,
		options: Options = OptionsManager.shared.options,
		cert: CertificatePair? = nil
	) {
		self._appUrl = appUrl
		self._options = options
		self._certificate = cert
	}
	
	func disinject() async throws {
		guard !_options.disInjectionFiles.isEmpty else {
			return
		}
		
		SigningLog.shared.info(.localized("Removing injected dylibs"))

		let bundle = Bundle(url: _appUrl)
		let execPath = _appUrl.appendingPathComponent(bundle?.exec ?? "").relativePath

		if !Zsign.removeDylibs(appExecutable: execPath, using: _options.disInjectionFiles) {
			throw SigningFileHandlerError.disinjectFailed
		}
	}
	
	func sign() async throws {
        guard _certificate != nil || appleIDMaterial != nil else { throw SigningFileHandlerError.missingCertifcate }
        let provisionPath = appleIDMaterial?.provisionURL.path ?? _certificate.flatMap { Storage.shared.getFile(.provision, from: $0)?.path } ?? ""
        let p12Path = appleIDMaterial?.p12URL.path ?? _certificate.flatMap { Storage.shared.getFile(.certificate, from: $0)?.path } ?? ""
        let password = appleIDMaterial?.p12Password ?? _certificate?.password ?? ""

		StdoutCapture.shared.start { SigningLog.shared.info($0) }
		defer { StdoutCapture.shared.stop() }

		let _ = Zsign.sign(
			appPath: _appUrl.relativePath,
			provisionPath: provisionPath,
			p12Path: p12Path,
			p12Password: password,
			entitlementsPath: _options.appEntitlementsFile?.path ?? "",
			removeProvision: _options.removeProvisioning,
			completion: { success in
				if !success {
					self.hadError = SigningFileHandlerError.signFailed
				}
			}
		)
	}
	
	func adhocSign() async throws {
		StdoutCapture.shared.start { SigningLog.shared.info($0) }
		defer { StdoutCapture.shared.stop() }

		let _ = Zsign.sign(
			appPath: _appUrl.relativePath,
			entitlementsPath: _options.appEntitlementsFile?.path ?? "",
			adhoc: true,
			removeProvision: _options.removeProvisioning,
			completion: { success in
				if !success {
					self.hadError = SigningFileHandlerError.signFailed
				}
			}
		)
	}
}

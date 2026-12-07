//
//  ZsignHandler.swift
//  RyukSign
//
//  Created by samara on 17.04.2025.
//

import Foundation
import CryptoKit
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

        let engine = SigningEngine(rawValue: UserDefaults.standard.string(forKey: SigningEngine.preferenceKey) ?? "") ?? .zsign
        let fallback = UserDefaults.standard.bool(forKey: SigningEngine.fallbackKey)
        let cacheKey = SofuSigningResultCache.key(app: _appUrl, p12: p12Path, profile: provisionPath, password: password,
            entitlements: _options.appEntitlementsFile, engine: engine.rawValue + String(fallback), remove: _options.removeProvisioning)
        if let cacheKey, SofuSigningResultCache.restore(cacheKey, to: _appUrl) {
            SigningLog.shared.info("Reused identical signed bundle; packaging and library registration still run")
            return
        }
        try await SigningEngineRunner.run(app: _appUrl, engine: engine, fallback: fallback) { selected, app in
            SigningLog.shared.info("Signing engine: \(selected.shortTitle)")
            switch selected {
            case .nativeLight:
                try NativeLightSigner.sign(app: app, p12: URL(fileURLWithPath: p12Path), password: password,
                                           profile: URL(fileURLWithPath: provisionPath), entitlements: self._options.appEntitlementsFile,
                                           removeProvision: self._options.removeProvisioning)
            case .zsign:
                StdoutCapture.shared.start { SigningLog.shared.info($0) }
                defer { StdoutCapture.shared.stop() }
                var failed = false
                let _ = Zsign.sign(appPath: app.path, provisionPath: provisionPath, p12Path: p12Path,
                                   p12Password: password, entitlementsPath: self._options.appEntitlementsFile?.path ?? "",
                                   removeProvision: self._options.removeProvisioning,
                                   completion: { success in failed = !success })
                if failed { throw SigningFileHandlerError.signFailed }
            }
        }
        if let cacheKey { SofuSigningResultCache.store(cacheKey, from: _appUrl) }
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

// Exact pre-engine bundle snapshots: independent of library identity and packaging.
// Unknown trees (symlinks, huge trees) bypass reuse rather than weakening the key.
enum SofuSigningResultCache {
    static let enabledKey = "SofuTest.signingResultCache"
    static let lock = NSLock()
    static var root: URL { FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("SofuSigningResults", isDirectory: true) }
    static func key(app: URL, p12: String, profile: String, password: String, entitlements: URL?, engine: String, remove: Bool) -> String? {
        guard UserDefaults.standard.bool(forKey: enabledKey) else { return nil }
        var hash = SHA256()
        func field(_ data: Data) { hash.update(data: Data("\(data.count):".utf8)); hash.update(data: data) }
        func file(_ url: URL) throws {
            let handle = try FileHandle(forReadingFrom: url); defer { try? handle.close() }
            while let chunk = try handle.read(upToCount: 1024 * 1024), !chunk.isEmpty { hash.update(data: chunk) }
        }
        do {
            field(Data(("v1|" + Bundle.main.version + "|" + engine + "|" + String(remove)).utf8))
            field(Data(password.utf8)) // Only the final digest is persisted, never credentials.
            let identityPaths: [String?] = [p12, profile, entitlements?.path]
            for path in identityPaths.compactMap({ $0 }) {
                let url = URL(fileURLWithPath: path)
                let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
                field(Data("external:\(size)".utf8)); try file(url)
            }
            guard let enumerator = FileManager.default.enumerator(at: app, includingPropertiesForKeys: [.isSymbolicLinkKey, .isRegularFileKey, .fileSizeKey]) else { return nil }
            var entries: [URL] = []
            for case let url as URL in enumerator { entries.append(url); if entries.count > 100_000 { return nil } }
            for url in entries.sorted(by: { $0.path < $1.path }) {
                let values = try url.resourceValues(forKeys: [.isSymbolicLinkKey, .isRegularFileKey, .fileSizeKey])
                guard values.isSymbolicLink != true else { return nil }
                let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
                field(Data("\(attributes[.posixPermissions] ?? 0)".utf8))
                field(Data(url.path.dropFirst(app.path.count).utf8))
                field(Data("\(values.isRegularFile == true):\(values.fileSize ?? 0)".utf8))
                if values.isRegularFile == true { try file(url) }
            }
            return hash.finalize().map { String(format: "%02x", $0) }.joined()
        } catch { return nil }
    }
    static func clear() {
        lock.lock(); defer { lock.unlock() }
        try? FileManager.default.removeItem(at: root)
    }
    static func restore(_ key: String, to app: URL) -> Bool {
        lock.lock(); defer { lock.unlock() }
        let cached = root.appendingPathComponent(key).appendingPathComponent("Result.app")
        let staged = app.deletingLastPathComponent().appendingPathComponent(UUID().uuidString + ".app")
        do {
            try FileManager.default.copyItem(at: cached, to: staged)
            _ = try FileManager.default.replaceItemAt(app, withItemAt: staged)
            return true
        } catch { try? FileManager.default.removeItem(at: staged); return false }
    }
    static func store(_ key: String, from app: URL) {
        lock.lock(); defer { lock.unlock() }
        let fm = FileManager.default
        let entry = root.appendingPathComponent(key, isDirectory: true)
        guard !fm.fileExists(atPath: entry.path) else { return }
        let staging = root.appendingPathComponent(".partial-" + UUID().uuidString, isDirectory: true)
        do {
            try fm.createDirectory(at: staging, withIntermediateDirectories: true)
            defer { try? fm.removeItem(at: staging) }
            try fm.copyItem(at: app, to: staging.appendingPathComponent("Result.app"))
            var total: Int64 = 0
            if let e = fm.enumerator(at: root, includingPropertiesForKeys: [.fileSizeKey, .isRegularFileKey]) {
                for case let u as URL in e { let v = try u.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey]); if v.isRegularFile == true { total += Int64(v.fileSize ?? 0) } }
            }
            // A cache is disposable. Keep a strict two-GiB ceiling, including the new entry.
            if total > 2 * 1024 * 1024 * 1024 { try? fm.removeItem(at: root); return }
            try fm.moveItem(at: staging, to: entry)
        } catch { /* Optional cache failures never fail signing. */ }
    }
}

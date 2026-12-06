//
//  ODSignPipeline.swift
//  Odysseus
//
//  One place for "sign this app" and "get this app":
//    - picks the signing identity (imported certificate or Apple ID),
//    - checks revocation first (warn / block / allow, from Settings),
//    - applies the bundle ID prefix/suffix,
//    - signs with zsign through the usual SigningHandler,
//    - then asks the root view to show the install sheet.
//
//  Get on Discover = download → import → sign → install, in one tap.
//

import Foundation
import SwiftUI
import CoreData
import AltSourceKit
import OSLog

extension Notification.Name {
	/// object: Signed app UUID (String). Shows the install sheet.
	static let odysseusPresentInstall = Notification.Name("Odysseus.presentInstall")
}

enum ODSigningIdentity {
	case certificate(CertificatePair?)
	case appleID
}

enum ODSignError: LocalizedError {
	case noCertificate
	case revokedBlocked(String)
	case cancelled
	case importFailed

	var errorDescription: String? {
		switch self {
		case .noCertificate:
			return .localized("Add a certificate in Library or sign in with your Apple ID in Settings first.")
		case .revokedBlocked(let name):
			return .localized("%@ is revoked, so signing is blocked. You can change this in the Certificates tab.", arguments: name)
		case .cancelled:
			return .localized("Cancelled.")
		case .importFailed:
			return .localized("The app couldn't be opened after downloading.")
		}
	}
}

@MainActor
final class ODSignPipeline: ObservableObject {
	static let shared = ODSignPipeline()

	enum GetPhase: Equatable {
		case downloading
		case signing
        case installing
        case installed
		case failed(String)
	}

	/// Download id (app unique id) → what the Get button should show.
	@Published var customizationApp: AnyApp?
    private var getTasks: [String: Task<Void, Never>] = [:]
    private var installingGets: [String: String] = [:]
    private var requestedBundleIDs: [String: String] = [:]
    @Published private(set) var installedBundleIDs: [String: String] = [:]
    private var advancedGets: [String: Bool] = [:]
	@Published private(set) var phases: [String: GetPhase] = [:]

	private var _pendingGets: Set<String> = []
	private var _observer: NSObjectProtocol?

	private init() {
		_observer = NotificationCenter.default.addObserver(
			forName: Notification.Name("odysseusDidImportApp"),
			object: nil,
			queue: .main
		) { notification in
			guard let uuid = notification.object as? String else { return }
			if notification.userInfo?["remote"] as? Bool == true {
				ODDownloadOrigin.markDownloaded(uuid)
			}
			guard let downloadID = notification.userInfo?["downloadID"] as? String else { return }
			Task { @MainActor in
				_ = ODSignPipeline.shared.acceptImported(uuid: uuid, downloadID: downloadID)
			}
		}
	}

	// MARK: Identity
	var defaultCertificate: CertificatePair? {
		let certificates = Storage.shared.getAllCertificates()
		let index = UserDefaults.standard.integer(forKey: ODPrefs.defaultCertificate)
		return certificates.indices.contains(index) ? certificates[index] : certificates.first
	}

	var defaultIdentity: ODSigningIdentity {
		if ODPrefs.signingIdentityKind == .appleID, ODAppleIDManager.shared.isSignedIn {
			return .appleID
		}
		if defaultCertificate == nil, ODAppleIDManager.shared.isSignedIn {
			return .appleID
		}
		return .certificate(defaultCertificate)
	}

	/// The usual tweaks SigningView applies when it opens.
	func defaultOptions(for app: AppInfoPresentable, certificate: CertificatePair?) -> Options {
		var options = OptionsManager.shared.options

		if options.ppqProtection != .disabled, certificate?.ppQCheck == true, let identifier = app.identifier {
			options.appIdentifier = "\(identifier).\(options.ppqString)"
		}
		if let current = app.identifier, let replacement = options.identifiers[current] {
			options.appIdentifier = replacement
		}
		if let name = app.name, let replacement = options.displayNames[name] {
			options.appName = replacement
		}
		return options
	}

	// MARK: Sign
	/// Signs `app` and returns the new Signed app's UUID.
	@discardableResult
	func sign(
		_ app: AppInfoPresentable,
		options inputOptions: Options,
		icon: UIImage? = nil,
		identity: ODSigningIdentity,
        preservingBundleIdentifier: Bool = false
	) async throws -> String {
		var options = inputOptions
        if preservingBundleIdentifier {
            var overrides = options.infoPlistOverrideDict
            overrides.removeValue(forKey: "CFBundleIdentifier")
            options.infoPlistOverrideDict = overrides
            options.infoPlistRemovals?.removeAll { $0 == "CFBundleIdentifier" }
        }
        let signingAccountID = ODAppleIDManager.shared.account?.appleID
		var certificate: CertificatePair?
		var appleIDMaterial: ODAppleIDSigningMaterial?
        defer {
            if let material = appleIDMaterial { try? FileManager.default.removeItem(at: material.p12URL.deletingLastPathComponent()) }
        }
        guard !ODAppleIDManager.shared.isSigningOperationActive else { throw ODSignError.cancelled }
        ODAppleIDManager.shared.isSigningOperationActive = true
        defer { ODAppleIDManager.shared.isSigningOperationActive = false }
        let capacity = try URL.documentsDirectory.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]).volumeAvailableCapacityForImportantUsage ?? 0
        let appSize = Storage.shared.getUuidDirectory(for: app).map { FileManager.default.allocatedSize(at: $0) } ?? 0
        guard capacity > max(256 * 1024 * 1024, appSize * 3) else {
            throw NSError(domain: "SufoStore.Signing", code: 1, userInfo: [NSLocalizedDescriptionKey: "Not enough free storage to sign this app. Free some space and try again."])
        }

		if !preservingBundleIdentifier, UserDefaults.standard.bool(forKey: ODPrefs.autoDeleteIPAs) {
			options.post_deleteAppAfterSigned = true
		}

		// Bundle ID prefix / suffix from Settings.
		if !preservingBundleIdentifier, let base = options.appIdentifier ?? app.identifier {
			let adjusted = ODPrefs.adjustedBundleID(base)
			if adjusted != base || options.appIdentifier != nil {
				options.appIdentifier = adjusted
			}
		}

		switch identity {
		case .certificate(let cert):
			guard options.signingOption != .default || cert != nil else {
				throw ODSignError.noCertificate
			}
			if let cert {
                guard let expiry = cert.expiration, expiry > Date(),
                      let profile = Storage.shared.getProvisionFileDecoded(for: cert), profile.ExpirationDate > Date() else {
                    throw NSError(domain: "SufoStore.Signing", code: 2, userInfo: [NSLocalizedDescriptionKey: "The signing certificate or provisioning profile is expired or unreadable."])
                }
                guard let p12 = Storage.shared.getFile(.certificate, from: cert), let provision = Storage.shared.getFile(.provision, from: cert) else { throw ODSignError.noCertificate }
                try SofuCertificatePairReview.validate(p12: p12, profile: provision, password: cert.password ?? "", bundleID: options.appIdentifier ?? app.identifier)
				try await _revocationGate(
					result: await _freshResult(for: cert),
					name: cert.nickname ?? Storage.shared.getProvisionFileDecoded(for: cert)?.Name ?? .localized("This certificate")
				)
			}
			certificate = cert

		case .appleID:
			let manager = ODAppleIDManager.shared
			let base = options.appIdentifier ?? app.identifier ?? "com.sufostore.app"
			let material = try await manager.prepareSigning(
				bundleIdentifier: base,
				appName: options.appName ?? app.name ?? "App",
                preservingBundleIdentifier: preservingBundleIdentifier
			)
            appleIDMaterial = material
			if let status = ODCertificateStatusStore.shared.results[ODCertificateStatusStore.appleIDKey] {
				try await _revocationGate(result: status, name: .localized("Your Apple ID certificate"))
			}
			options.appIdentifier = material.bundleIdentifier
			if UserDefaults.standard.bool(forKey: ODPrefs.appleIDRemoveExtensions) {
				// Each extension would need its own App ID and profile.
				for folder in ["PlugIns", "Extensions"] where !options.removeFiles.contains(folder) {
					options.removeFiles.append(folder)
				}
			}
		}

        var signedUUID = ""
        for attempt in 0...1 {
            try Task.checkCancellation()
            do {
                signedUUID = try await withCheckedThrowingContinuation { continuation in
			FR.signPackageFile(
				app,
				using: options,
				icon: icon,
				certificate: certificate,
                appleIDMaterial: appleIDMaterial
			) { result in
				switch result {
				case .success(let signed):
					continuation.resume(returning: signed.uuid ?? "")
				case .failure(let error):
					continuation.resume(throwing: error)
				}
			}
		}

                break
            } catch {
                guard attempt == 0, SigningRetryPolicy.isTransient(error) else { throw error }
                try await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }

        guard !signedUUID.isEmpty else { throw ODSignError.importFailed }
		if let material = appleIDMaterial {
			try? FileManager.default.removeItem(at: material.p12URL.deletingLastPathComponent())
			ODAppleIDSignedApps.shared.set(
				ODAppleIDSignedApps.Info(
					name: options.appName ?? app.name ?? "App",
					bundleIdentifier: material.bundleIdentifier,
					expiration: material.expiration,
					teamID: material.teamID,
                    accountID: signingAccountID
				),
				for: signedUUID
			)
			ODExpiryReminderScheduler.reschedule()
		}

		if options.post_deleteAppAfterSigned, !app.isSigned {
			Storage.shared.deleteApp(for: app)
		}

		return signedUUID
	}

	/// Shows the install sheet for a signed app.
	func install(signedUUID: String?, automatic: Bool = false) {
        guard let signedUUID else { return }
        let request: NSFetchRequest<Signed> = Signed.fetchRequest()
        request.predicate = NSPredicate(format: "uuid == %@", signedUUID)
        request.fetchLimit = 1
        guard let signed = try? Storage.shared.context.fetch(request).first else { return }
        if automatic { AltLoadRefreshEngine.shared.enqueueAutomaticInstall(signed) }
        else { InstallQueue.shared.enqueue(signed, presentsSheet: false) }
	}

	/// Sign with the defaults and install. Shows errors as alerts.
	func signAndInstall(_ app: AppInfoPresentable, identity: ODSigningIdentity? = nil, downloadID: String? = nil) async -> Bool {
        let previous = identity == nil && AppCertificateContinuity.isEnabled ? AppCertificateContinuity.previous(for: app) : nil
        let identity = identity ?? previous?.certificate.map { ODSigningIdentity.certificate($0) } ?? defaultIdentity
		var certificate: CertificatePair?
		if case .certificate(let cert) = identity { certificate = cert }

		var options = defaultOptions(for: app, certificate: certificate)
        options.post_installAppAfterSigned = true
        if let previous { options.appIdentifier = previous.identifier; options.ppqProtection = .disabled }

		do {
            if previous != nil, options.signingOption == .default, let certificate,
               !AppCertificateContinuity.usable(certificate) { throw ODSignError.noCertificate }
			let uuid = try await sign(app, options: options, identity: identity, preservingBundleIdentifier: previous != nil)
            try Task.checkCancellation()
			ODTheme.success()
            if let downloadID {
                installingGets[uuid] = downloadID
                phases[downloadID] = .installing
                DownloadManager.shared.reportPipelinePhase(.installing, name: app.name ?? "App")
            }
            install(signedUUID: uuid, automatic: downloadID != nil)
			return true
        } catch is CancellationError {
            return false
		} catch ODSignError.cancelled {
			return false
		} catch {
            guard !Task.isCancelled else { return false }
            DownloadManager.shared.stopPipelineActivity()
            DiagnosticLogManager.record(error, phase: "Signing")
			ODTheme.failure()
			return false
		}
	}

	// MARK: Get (download → sign → install)
	func get(_ app: ASRepository.App) {
		guard let url = app.currentDownloadUrl else { return }
		let id = app.currentUniqueId

		if case .certificate(.none) = defaultIdentity {
            let setup = UIAlertAction(title: .localized("Open Settings"), style: .default) { _ in
                Task { @MainActor in TabSelectionObserver.shared.selectedTab = .settings }
            }
            let cancel = UIAlertAction(title: .localized("Cancel"), style: .cancel)
            UIAlertController.showAlert(title: .localized("Set Up Signing"), message: .localized("Add a certificate or sign in with your Apple ID before installing. To save an unsigned IPA, long-press GET and choose Download IPA Only."), actions: [cancel, setup])
			return
		}

        if phases[id] == .installed { phases[id] = nil }
        guard phases[id] == nil, !_pendingGets.contains(id), !DownloadManager.shared.downloads.contains(where: { $0.url == url }) else { return }
        requestedBundleIDs[id] = app.id
		_pendingGets.insert(id)
		phases[id] = .downloading
        _ = DownloadManager.shared.startDownload(for: app, then: .keep)
	}

    func download(_ app: ASRepository.App, customize: Bool = false, container: Bool = false) {
        guard let url = app.currentDownloadUrl, phases[app.currentUniqueId] == nil,
              !DownloadManager.shared.downloads.contains(where: { $0.url == url }) else { return }
        if customize || container { advancedGets[app.currentUniqueId] = container }
        _ = DownloadManager.shared.startDownload(for: app, then: .keep)
    }

    func activeGet(source: String) -> String? {
        requestedBundleIDs.first { $0.value == source && phases[$0.key] != nil && phases[$0.key] != .installed }?.key
    }

	func cancelGet(_ id: String) {
        getTasks.removeValue(forKey: id)?.cancel()
        let installs = installingGets.filter { $0.value == id }.map(\.key)
        for uuid in installs { InstallQueue.shared.cancel(uuid: uuid) }
        DownloadManager.shared.stopPipelineActivity()
		_pendingGets.remove(id)
        requestedBundleIDs.removeValue(forKey: id)
        advancedGets.removeValue(forKey: id)
		phases[id] = nil
		if let download = DownloadManager.shared.getDownload(by: id) {
			DownloadManager.shared.cancelDownload(download)
		}
	}

    func installationFinished(uuid: String?, error: Error? = nil, cancelled: Bool = false) {
        guard let uuid, let downloadID = installingGets.removeValue(forKey: uuid) else { return }
        defer { requestedBundleIDs.removeValue(forKey: downloadID) }
        if cancelled { phases[downloadID] = nil; DownloadManager.shared.stopPipelineActivity() }
        else if let error { phases[downloadID] = .failed(error.localizedDescription); DownloadManager.shared.stopPipelineActivity() }
        else {
            if let app = Storage.shared.getAllApps().first(where: { $0.uuid == uuid }), let identifier = app.identifier {
                installedBundleIDs[downloadID] = identifier
                if let source = requestedBundleIDs[downloadID] ?? app.originalIdentifier {
                    InstalledAppRegistry.shared.remember(source: source, installed: identifier)
                }
            }
            phases[downloadID] = .installed
            Toast.success("App installed")
            DownloadManager.shared.reportPipelinePhase(.completed, name: "Installed")
        }
    }

    func downloadCancelled(_ id: String) {
        _pendingGets.remove(id)
        advancedGets.removeValue(forKey: id)
        phases[id] = nil
    }

    func downloadFailed(_ id: String, message: String) {
        let wasPending = _pendingGets.remove(id) != nil
        let wasAdvanced = advancedGets.removeValue(forKey: id) != nil
        if wasPending || wasAdvanced { phases[id] = .failed(message) }
    }

	func clearFailure(_ id: String) {
		if case .failed = phases[id] { phases[id] = nil }
	}

	/// The download finished; sees whether nothing else is running for it
	/// (a failed download never imports) and cleans up.
	func downloadEnded(_ id: String) {
		guard _pendingGets.contains(id) else { return }
		if DownloadManager.shared.getDownload(by: id) == nil, phases[id] == .downloading {
			// Give the import notification a moment to arrive.
			Task { @MainActor in
				try? await Task.sleep(nanoseconds: 3_000_000_000)
				if self.phases[id] == .downloading, DownloadManager.shared.getDownload(by: id) == nil {
					self._pendingGets.remove(id)
					self.phases[id] = .failed(.localized("Download failed"))
				}
			}
		}
	}

    @discardableResult
    func acceptImported(uuid: String, downloadID: String) -> Bool {
        let advanced = advancedGets.removeValue(forKey: downloadID)
        guard _pendingGets.remove(downloadID) != nil || advanced != nil else { return false }

		let request: NSFetchRequest<Imported> = Imported.fetchRequest()
		request.predicate = NSPredicate(format: "uuid == %@", uuid)
		request.fetchLimit = 1

		guard let imported = try? Storage.shared.context.fetch(request).first else {
			phases[downloadID] = .failed(ODSignError.importFailed.localizedDescription)
			return true
		}

        if let container = advanced {
            if container { Task { await LiveContainerManager.shared.send(imported, to: .primary) } }
            else { customizationApp = AnyApp(base: imported) }
            return true
        }
		phases[downloadID] = .signing
        DownloadManager.shared.reportPipelinePhase(.signing, name: imported.name ?? "App")
        getTasks[downloadID] = Task { @MainActor in
            defer { getTasks.removeValue(forKey: downloadID) }
            let ok = await signAndInstall(imported, downloadID: downloadID)
            guard !Task.isCancelled else { return }
            if !ok { phases[downloadID] = .failed(.localized("Signing failed")) }
        }
        return true
	}

	// MARK: Revocation
	private func _freshResult(for cert: CertificatePair) async -> ODOCSPResult? {
		let store = ODCertificateStatusStore.shared
		if let result = store.result(for: cert), result.isFresh(maximumAge: 3600) {
			return result
		}
		let action = ODRevocationPolicy.current
		guard action != .allow else { return store.result(for: cert) }
		return await store.check(cert)
	}

	private func _revocationGate(result: ODOCSPResult?, name: String) async throws {
		guard let result, result.status == .revoked else { return }

		switch ODRevocationPolicy.current {
		case .allow:
			return
		case .block:
			ODTheme.failure()
			throw ODSignError.revokedBlocked(name)
		case .warn:
			ODTheme.warning()
			let proceed = await _confirm(
				title: .localized("Certificate revoked"),
				message: .localized("%@ was revoked by Apple%@. Apps signed with it won't open. Sign anyway?",
					arguments: name,
					result.revokedAt.map { " " + String.localized("on %@", arguments: DateFormatter.localizedString(from: $0, dateStyle: .medium, timeStyle: .short)) } ?? ""
				)
			)
			if !proceed { throw ODSignError.cancelled }
		}
	}

	private func _confirm(title: String, message: String) async -> Bool {
		await withCheckedContinuation { continuation in
			let cancel = UIAlertAction(title: .localized("Cancel"), style: .cancel) { _ in
				continuation.resume(returning: false)
			}
			let proceed = UIAlertAction(title: .localized("Sign Anyway"), style: .destructive) { _ in
				continuation.resume(returning: true)
			}
			UIAlertController.showAlert(title: title, message: message, actions: [cancel, proceed])
		}
	}
}

// MARK: - Download origin
/// Remembers which library apps came from Discover / a link, so the
/// Library can show "Downloaded" separately from "Imported" files.
enum ODDownloadOrigin {
	private static let _key = "Odysseus.downloadedAppUUIDs"

	static func markDownloaded(_ uuid: String) {
		var set = Set(UserDefaults.standard.stringArray(forKey: _key) ?? [])
		set.insert(uuid)
		UserDefaults.standard.set(Array(set), forKey: _key)
	}

	static func isDownloaded(_ uuid: String?) -> Bool {
		guard let uuid else { return false }
		return (UserDefaults.standard.stringArray(forKey: _key) ?? []).contains(uuid)
	}
}

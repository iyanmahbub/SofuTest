//
//  AutoSignManager.swift
//  RyukSign
//
//  Created by Ryuk on 24.08.2026.
//

import Foundation
import SwiftUI

@MainActor
final class AutoSignManager {
	static let shared = AutoSignManager()

	static let enabledKey = "Feather.autoSignAfterImport"

	private var _tail: Task<Void, Never> = Task {}

	private init() {}

	nonisolated static var isEnabled: Bool {
		UserDefaults.standard.bool(forKey: enabledKey)
	}

	/// True when the saved options can produce a signed app without asking anything.
	nonisolated static var canSign: Bool {
		OptionsManager.shared.options.signingOption != .default || _certificate() != nil
	}

	/// One app at a time. Signing is memory heavy and `SigningLog` is a single shared console.
	func sign(_ app: AppInfoPresentable, installs: Bool) async -> Result<Signed, Error> {
		let previous = _tail
		let job = Task { () -> Result<Signed, Error> in
			await previous.value
			return await Self._perform(app, installs: installs)
		}

		_tail = Task { _ = await job.value }
		return await job.value
	}

	private static func _perform(_ app: AppInfoPresentable, installs: Bool) async -> Result<Signed, Error> {
        guard !ODAppleIDManager.shared.isSigningOperationActive else { return .failure(ODSignError.cancelled) }
        ODAppleIDManager.shared.isSigningOperationActive = true
        defer { ODAppleIDManager.shared.isSigningOperationActive = false }
        var options = Options.batchBase.resolved(for: app)
        let previous = AppCertificateContinuity.previous(for: app)
        let certificate = AppCertificateContinuity.isEnabled ? previous?.certificate ?? _certificate() : _certificate()
        if AppCertificateContinuity.isEnabled, let previous {
            options.appIdentifier = previous.identifier
            options.ppqProtection = .disabled
            var overrides = options.infoPlistOverrideDict
            overrides.removeValue(forKey: "CFBundleIdentifier")
            options.infoPlistOverrideDict = overrides
            options.infoPlistRemovals?.removeAll { $0 == "CFBundleIdentifier" }
        }
        if options.signingOption == .default, let certificate, !AppCertificateContinuity.usable(certificate) {
            return .failure(AutoSignError.noCertificate)
        }

		guard options.signingOption != .default || certificate != nil else {
			return .failure(AutoSignError.noCertificate)
		}

        var result: Result<Signed, Error> = .failure(AutoSignError.noCertificate)
        for attempt in 0...1 {
            if Task.isCancelled { return .failure(CancellationError()) }
            result = await withCheckedContinuation { continuation in
			FR.signPackageFile(app, using: options, icon: nil, certificate: certificate) {
				continuation.resume(returning: $0)
			}
		}

            guard case .failure(let error) = result, attempt == 0, SigningRetryPolicy.isTransient(error) else { break }
            do { try await Task.sleep(nanoseconds: 1_000_000_000) }
            catch { return .failure(error) }
        }
		guard case .success(let signed) = result else { return result }

		// The unsigned copy only existed to feed the signer.
        if app is Imported { Storage.shared.deleteApp(for: app) }

		if installs {
            AltLoadRefreshEngine.shared.enqueueAutomaticInstall(signed)
		}

		return result
	}

	nonisolated private static func _certificate() -> CertificatePair? {
		Storage.shared.selectedCertificate
	}
}

extension AutoSignManager {
	enum Action: String, CaseIterable {
		case keep, sign, install

		static var current: Self {
			guard isEnabled else { return .keep }
			return OptionsManager.shared.options.post_installAppAfterSigned ? .install : .sign
		}

		var title: String {
			switch self {
			case .keep: .localized("Add to Library")
			case .sign: .localized("Sign")
			case .install: .localized("Sign & Install")
			}
		}

		var systemImage: String {
			switch self {
			case .keep: "square.and.arrow.down"
			case .sign: "signature"
			case .install: "square.and.arrow.down.on.square"
			}
		}
	}
}

enum AutoSignError: LocalizedError {
	case noCertificate

	var errorDescription: String? {
		switch self {
		case .noCertificate: return .localized("Auto sign needs a certificate. Import one in Settings, or turn auto sign off.")
		}
	}
}


/// Reuses the newest library identity; never silently switches an invalid pinned identity.
@MainActor
enum AppCertificateContinuity {
    static var isEnabled: Bool { UserDefaults.standard.object(forKey: "SofuTest.updates.pinCertificate") as? Bool ?? true }
    static func previous(for app: AppInfoPresentable) -> Signed? {
        guard let id = app.originalIdentifier ?? app.identifier else { return nil }
        return Storage.shared.getAllApps().compactMap { $0 as? Signed }
            .filter { ($0.originalIdentifier ?? $0.identifier) == id && $0.certificate != nil }
            .sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }.first
    }
    static func usable(_ cert: CertificatePair, at date: Date = Date()) -> Bool {
        !cert.revoked && (cert.expiration.map { $0 > date } ?? false)
    }
}

enum SigningRetryPolicy {
    static func isTransient(_ error: Error, depth: Int = 0) -> Bool {
        guard depth < 3, !(error is CancellationError) else { return false }
        let e = error as NSError
        if e.domain == NSPOSIXErrorDomain {
            return [POSIXError.Code.EBUSY.rawValue, POSIXError.Code.EAGAIN.rawValue, POSIXError.Code.EINTR.rawValue].map(Int.init).contains(e.code)
        }
        if e.domain == NSURLErrorDomain {
            return [NSURLErrorTimedOut, NSURLErrorNetworkConnectionLost, NSURLErrorNotConnectedToInternet].contains(e.code)
        }
        if let underlying = e.userInfo[NSUnderlyingErrorKey] as? Error { return isTransient(underlying, depth: depth + 1) }
        return false
    }
}

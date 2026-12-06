//
//  SigningView.swift
//  RyukSign
//
//  Created by samara on 14.04.2025.
//

import SwiftUI
import CoreData
import NimbleViews
import NimbleExtensions

// MARK: - View
struct SigningView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
	@Environment(\.dismiss) var dismiss
	@State private var _temporaryOptions: Options = OptionsManager.shared.options
	@State private var _temporaryCertificate: String
	@State private var _isAddingCertificate = false
	@State private var _isSigning = false
    @State private var _isReviewing = false
	@State private var _isLogPresenting = false
	@State private var _postSignAction: (() -> Void)? = nil
	@State var appIcon: UIImage?
	@AppStorage("RyukSign.autoShowSigningLogs") private var _autoShowLogs: Bool = false
	@Environment(\.horizontalSizeClass) private var _sizeClass

	// MARK: Fetch
	@FetchRequest(
		entity: CertificatePair.entity(),
		sortDescriptors: CertificatePair.sortDescriptors,
		animation: .snappy
	) private var certificates: FetchedResults<CertificatePair>
	
	private func _selectedCert() -> CertificatePair? {
		certificates.selected(_temporaryCertificate)
	}

	private func _provisioningIdentifier() -> String? {
		guard
			let cert = _selectedCert(),
			let decoded = Storage.shared.getProvisionFileDecoded(for: cert),
			let appId = decoded.Entitlements?["application-identifier"]?.value as? String
		else {
			return nil
		}

		let bundleId = appId.drop { $0 != "." }.dropFirst()
		guard !bundleId.isEmpty, !bundleId.contains("*") else { return nil }
		return String(bundleId)
	}
	
	var app: AppInfoPresentable
	
	init(app: AppInfoPresentable, initialOptions: Options? = nil) {
		self.app = app
        __temporaryOptions = State(initialValue: initialOptions ?? Options.batchBase.resolved(for: app))
		__temporaryCertificate = State(initialValue: UserDefaults.standard.string(forKey: Storage.selectedCertificateKey) ?? "")
	}
		
	// MARK: Body
    var body: some View {
		NBNavigationView("", displayMode: .inline) {
			ScrollViewReader { proxy in
				if _sizeClass == .regular {
					HStack(spacing: 0) {
						Form {
							_identity()
                            SigningEnginePill()
							_signBarSpace
						}
						.overlay { _signBar }
						Form {
							_advanced(proxy)
						}
                    }
                    .frame(maxWidth: 1200)
                    .frame(maxWidth: .infinity)
				} else {
					Form {
						_identity()
                            SigningEnginePill()
						_advanced(proxy)
						_signBarSpace
					}
					.overlay { _signBar }
				}
			}
			.disabled(_isSigning || _isReviewing)
			.animation(reduceMotion ? nil : .smooth, value: _isSigning)
			.toolbar {
				NBToolbarButton(role: .dismiss)
				ToolbarItem(placement: .principal) {
					Image("Glyph")
						.resizable()
						.scaledToFit()
						.frame(height: 38)
						.foregroundStyle(.primary)
				}
				NBToolbarButton(
					.localized("Reset"),
					style: .text,
					placement: .topBarTrailing
				) {
					// Reset drops PPQ protection and every override, back to the app's own identity.
					_temporaryOptions = OptionsManager.shared.options
					_temporaryOptions.resetPerApp(for: app)
					appIcon = nil
				}
				ToolbarItem(placement: .topBarTrailing) {
					Menu {
						ForEach(SigningPresetManager.quickPresets) { preset in
							Button {
								_temporaryOptions.removeFiles.removeAll { ["PlugIns", "Extensions"].contains($0) }
                                if preset.removeAppExtensions {
                                    _temporaryOptions.removeFiles += ["PlugIns", "Extensions"]
                                }
								_temporaryOptions.ppqProtection = preset.ppqProtection ? .default : .disabled
							} label: {
								Label(preset.rawValue, systemImage: "wand.and.stars")
							}
						}
					} label: {
						Image(systemName: "wand.and.stars")
					}
				}
				ToolbarItem(placement: .topBarTrailing) {
					SigningPresetsMenu(options: _temporaryOptions, icon: appIcon) { preset in
						_temporaryOptions = preset.options
						appIcon = preset.icon
					}
				}
			}
			.sheet(isPresented: $_isLogPresenting, onDismiss: {
				_postSignAction?()
				_postSignAction = nil
			}) {
				SigningLogView()
					.presentationDetents([.medium, .large])
					.presentationDragIndicator(.visible)
			}
		}
        .onChange(of: app.uuid) { _ in
            _temporaryOptions = Options.batchBase.resolved(for: app)
            appIcon = nil
            _postSignAction = nil
        }
		.onDisappear { UIApplication.shared.endEditing() }
    }
}

// MARK: - Extension: View
extension SigningView {
	@ViewBuilder
	private func _identity() -> some View {
		SigningCustomizationView(
			app: app,
			options: $_temporaryOptions,
			appIcon: $appIcon,
			identifierSuggestion: _provisioningIdentifier()
		)
        NavigationLink {
            SigningPlistEditorView(app: app, options: $_temporaryOptions)
        } label: { Label("Visual Info.plist Editor", systemImage: "slider.horizontal.3") }
        _cert()
        SofuSigningPreflightSection(app: app, options: $_temporaryOptions, certificate: _selectedCert(), sign: _start)
	}

	private func _advanced(_ proxy: ScrollViewProxy) -> some View {
		SigningAdvancedView(
			app: app,
			options: $_temporaryOptions,
			certificate: _selectedCert(),
			scrollProxy: proxy
		)
	}

	private var _signBarSpace: some View {
		Rectangle()
			.foregroundStyle(.clear)
			.frame(height: 30)
			.listRowBackground(EmptyView())
	}

	private var _signBar: some View {
		VStack(spacing: 0) {
			Spacer()
			NBVariableBlurView()
				.frame(height: UIDevice.current.userInterfaceIdiom == .pad ? 60 : 80)
				.rotationEffect(.degrees(180))
				.overlay {
					Button {
						if _isSigning {
							_isLogPresenting = true
						} else {
							_start()
						}
					} label: {
						NBSheetButton(title: .localized(_isSigning ? "Show Logs" : "Start Signing"), style: .prominent)
							.overlay(alignment: .trailing) {
								if _isSigning {
									ProgressView()
										.progressViewStyle(.circular)
										.tint(.white)
										.padding(.trailing, 28)
										.allowsHitTesting(false)
								}
							}
							.padding()
					}
					.buttonStyle(.plain)
					.offset(y: UIDevice.current.userInterfaceIdiom == .pad ? -20 : -40)
				}
		}
		.ignoresSafeArea(edges: .bottom)
	}

	@ViewBuilder
	private func _cert() -> some View {
		NBSection(.localized("Signing")) {
			if let cert = _selectedCert() {
				NavigationLink {
					CertificatesView(selectedCert: $_temporaryCertificate)
				} label: {
					CertificatesCellView(
						cert: cert
					)
				}
			} else {
				Button {
					_isAddingCertificate = true
				} label: {
					Label(.localized("Add Certificate"), systemImage: "plus.circle")
				}
			}
		}
		.sheet(isPresented: $_isAddingCertificate, onDismiss: {
			if let uuid = certificates.first?.uuid { _temporaryCertificate = uuid }
		}) {
			CertificatesAddView()
				.presentationDetents([.medium])
		}
	}
	
}

// MARK: - Extension: View (import)
extension SigningView {
    private func _start() {
        guard !_isReviewing, !_isSigning else { return }
        guard _temporaryOptions.signingOption == .default, let cert = _selectedCert(),
              let profile = Storage.shared.getProvisionFileDecoded(for: cert),
              let directory = Storage.shared.getAppDirectory(for: app) else { _signReviewed(); return }
        _isReviewing = true
        let snapshot = _temporaryOptions
        let identity = app.uuid
        let auditProfile = SofuPreSignProfile(identifier: profile.Entitlements?["application-identifier"]?.value as? String ?? "", team: profile.ApplicationIdentifierPrefix?.first ?? profile.TeamIdentifier.first ?? "", groups: profile.Entitlements?["com.apple.security.application-groups"]?.value as? [String] ?? [], expiration: profile.ExpirationDate)
        Task {
            defer { _isReviewing = false }
            do {
                let rows = try await Task.detached { try SofuPreSignAudit.inspect(directory: directory, options: snapshot, profile: auditProfile) }.value
                guard app.uuid == identity, !Task.isCancelled else { return }
                let blocked = rows.filter { $0.encrypted == true || $0.missingGroups || $0.issues.contains("Selected profile expired") || $0.issues.contains("Selected profile does not cover this bundle ID") }
                guard blocked.isEmpty else {
                    Toast.error("Pre-sign review needs attention: " + blocked.map { $0.path + ": " + $0.issues.joined(separator: "; ") }.joined(separator: "\n"), duration: .sticky)
                    return
                }
                _signReviewed()
            } catch { Toast.error("Pre-sign review failed: " + error.localizedDescription, duration: .sticky) }
        }
    }

	private func _signReviewed() {
		guard
			_selectedCert() != nil || _temporaryOptions.signingOption != .default
		else {
			UIAlertController.showAlertWithCancel(
				title: .localized("No Certificate"),
				message: .localized("Import a certificate to start signing."),
				actions: [UIAlertAction(title: .localized("Add Certificate"), style: .default) { _ in
					_isAddingCertificate = true
				}]
			)
			return
		}

		AppHaptics.action()
		_isSigning = true
		if _autoShowLogs { _isLogPresenting = true }

		FR.signPackageFile(
			app,
			using: _temporaryOptions,
			icon: appIcon,
			certificate: _selectedCert()
		) { result in
			switch result {
			case .failure(let error):
				// Keep the sheet open so the user can fix and retry.
				_isSigning = false
				Toast.error(error.localizedDescription, duration: .sticky)
			case .success(let signed):
				_isSigning = false
				Toast.success(.localized("Signed successfully"), systemImage: "checkmark.seal.fill")

				let finish = {
					if
						_temporaryOptions.post_deleteAppAfterSigned,
						!app.isSigned
					{
						Storage.shared.deleteApp(for: app)
					}

					if _temporaryOptions.post_installAppAfterSigned {
						InstallQueue.shared.enqueue(signed)
					}

					dismiss()
				}

				// If the user is watching logs, hold the finish until they close the console.
				if _isLogPresenting {
					_postSignAction = finish
				} else {
					finish()
				}
			}
		}
	}
}

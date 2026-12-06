//
//  CertificatesAddView.swift
//  RyukSign
//
//  Created by samara on 15.04.2025.
//

import SwiftUI
import NimbleViews
import UniformTypeIdentifiers
import ZIPFoundation

// MARK: - View
struct CertificatesAddView: View {
	@Environment(\.dismiss) private var dismiss
	
	@State private var _p12URL: URL? = nil
	@State private var _provisionURL: URL? = nil
	@State private var _p12Password: String = ""
	@State private var review = "Select a key and profile for local validation"
    @State private var validated = false
    @State private var working = false
    @State private var packDirectory: URL?
    @State private var visible = true
	@State private var _certificateName: String = ""
	
	
	var saveButtonDisabled: Bool {
		_p12URL == nil || _provisionURL == nil || !validated || working
	}
	
	// MARK: Body
	var body: some View {
		NBNavigationView(.localized("New Certificate"), displayMode: .inline) {
			Form {
				NBSection(.localized("Files")) {
                    Button("Import Certificate ZIP Pack") {
                        DocumentPicker.open([.zip], folder: .certificates) { urls in
                            guard let url = urls.first else { return }
                            Task { await loadPack(url) }
                        }
                    }.disabled(working)
                    Text("ZIP packs must contain one p12/pfx and one mobileprovision. Enter passwords manually; pack password text is never auto-used.").font(.caption).foregroundStyle(.secondary)
					_importButton(.localized("Import Certificate File"), file: _p12URL) {
						DocumentPicker.open([.p12, UTType(filenameExtension: "pfx") ?? .p12], folder: .certificates) { urls in
							_p12URL = urls.first
						}
					}
					_importButton(.localized("Import Provisioning File"), file: _provisionURL) {
						DocumentPicker.open([.mobileProvision], folder: .certificates) { urls in
							_provisionURL = urls.first
						}
					}
				}
				NBSection(.localized("Password")) {
					SecureField(.localized("Enter Password"), text: $_p12Password)
				} footer: {
					Text(.localized("Enter the password associated with the private key. Leave it blank if theres no password required."))
				}
				
                Section("URL-scheme Import") {
                    Text("Existing feather://import-certificate links can supply base64 p12, mobileprovision and password query values. Open only links from trusted sources: the link itself contains signing secrets. Never paste it into diagnostics or share it publicly.").font(.caption).foregroundStyle(.secondary)
                }
                Section("Local Import Validation") {
                    if working { ProgressView() }
                    Text(review).font(.caption).foregroundStyle(.secondary)
                    Text("Pair membership is metadata evidence, not CMS trust or installation eligibility. No key/password upload.").font(.caption).foregroundStyle(.secondary)
                }
				Section {
					TextField(.localized("Nickname (Optional)"), text: $_certificateName)
				}
			}
            .task(id: (_p12URL?.path ?? "") + "|" + (_provisionURL?.path ?? "") + "|" + _p12Password) {
                validated = false
                do { try await Task.sleep(nanoseconds: 300_000_000) } catch { return }
                guard let key = _p12URL else { return }
                let profile = _provisionURL, password = _p12Password
                let result = await Task.detached(priority: .userInitiated) { () -> String in
                    let access = key.startAccessingSecurityScopedResource(); defer { if access { key.stopAccessingSecurityScopedResource() } }
                    guard let size = try? key.resourceValues(forKeys: [.fileSizeKey]), let bytes = size.fileSize, bytes <= 5 * 1024 * 1024 else { return "Key file unreadable or exceeds 5 MB" }
                    guard ODCertificateLoader.leafCertificate(p12: key, password: password) != nil else { return "Incorrect password or unsupported p12 identity" }
                    guard let profile else { return "Password verified · select a profile" }
                    let profileAccess = profile.startAccessingSecurityScopedResource()
                    defer { if profileAccess { profile.stopAccessingSecurityScopedResource() } }
                    return SofuCertificatePairReview.membership(p12: key, profile: profile, password: password)
                }.value
                guard !Task.isCancelled else { return }
                review = result; validated = result.hasPrefix("Key certificate listed")
                if let profile, let decoded = CertificateReader(profile).decoded {
                    let listed = SofuCertificatePairReview.deviceMembership(allDevices: decoded.ProvisionsAllDevices, provisionedDevices: decoded.ProvisionedDevices, udid: ODAppleIDManager.shared.deviceUDID)
                    review += listed.map { $0 ? " · configured device covered" : " · configured device NOT listed" } ?? " · device membership unknown"
                }
            }
            .onAppear { visible = true }
            .onDisappear { visible = false; if let packDirectory { try? FileManager.default.removeItem(at: packDirectory) } }
			.dismissableKeyboard()
			.toolbar {
				NBToolbarButton(role: .cancel)
				
				NBToolbarButton(
					.localized("Save"),
					style: .text,
					placement: .confirmationAction,
					isDisabled: saveButtonDisabled
				) {
					_saveCertificate()
				}
			}
		}
	}
}

// MARK: - Extension: View
extension CertificatesAddView {
	@ViewBuilder
	private func _importButton(
		_ title: String,
		file: URL?,
		action: @escaping () -> Void
	) -> some View {
		Button(title) {
			action()
		}
		.foregroundStyle(Color.accentColor)
		.disabled(working)
		.animation(.easeInOut(duration: 0.3), value: file != nil)
	}
}

// MARK: - Extension: View (import)
extension CertificatesAddView {
	private func _saveCertificate() {
		guard
			let p12URL = _p12URL,
			let provisionURL = _provisionURL,
			validated,
            SofuCertificatePairReview.membership(p12: p12URL, profile: provisionURL, password: _p12Password).hasPrefix("Key certificate listed")
		else {
			Toast.error(.localized("Please check the password and try again."), duration: .sticky)
			return
		}

		FR.handleCertificateFiles(
			p12URL: p12URL,
			provisionURL: provisionURL,
			p12Password: _p12Password,
			certificateName: _certificateName
		) { error in
            guard error == nil else { Toast.error("Certificate import failed"); return }
			Toast.success(.localized("Certificate added"), systemImage: "checkmark.seal.fill")
			dismiss()
		}
	}
}


extension CertificatesAddView {
    @MainActor private func loadPack(_ url: URL) async {
        working = true; defer { working = false }
        do {
            let result = try await Task.detached(priority: .userInitiated) { () throws -> (URL, URL, URL) in
                let access = url.startAccessingSecurityScopedResource(); defer { if access { url.stopAccessingSecurityScopedResource() } }
                let archive = try Archive(url: url, accessMode: .read)
                var keys: [Entry] = [], profiles: [Entry] = []
                var count = 0
                for entry in archive {
                    count += 1; guard count <= 2048 else { throw CocoaError(.fileReadTooLarge) }
                    guard entry.type == .file else { continue }
                    let ext = URL(fileURLWithPath: entry.path).pathExtension.lowercased()
                    if ["p12", "pfx"].contains(ext) { keys.append(entry) }
                    if ext == "mobileprovision" { profiles.append(entry) }
                }
                guard keys.count == 1, profiles.count == 1 else { throw CocoaError(.fileReadCorruptFile) }
                let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
                do {
                    var outputs: [URL] = []
                    for (index, entry) in [keys[0], profiles[0]].enumerated() {
                        guard entry.uncompressedSize <= 5 * 1024 * 1024 else { throw CocoaError(.fileReadTooLarge) }
                        var data = Data()
                        let crc = try archive.extract(entry) { chunk in
                            guard data.count + chunk.count <= 5 * 1024 * 1024 else { throw CocoaError(.fileReadTooLarge) }
                            data.append(chunk)
                        }
                        guard crc == entry.checksum else { throw CocoaError(.fileReadCorruptFile) }
                        let out = dir.appendingPathComponent(index == 0 ? "identity.p12" : "profile.mobileprovision")
                        try data.write(to: out, options: [.atomic, .completeFileProtectionUnlessOpen]); outputs.append(out)
                    }
                    return (dir, outputs[0], outputs[1])
                } catch { try? FileManager.default.removeItem(at: dir); throw error }
            }.value
            guard visible else { try? FileManager.default.removeItem(at: result.0); return }
            if let packDirectory { try? FileManager.default.removeItem(at: packDirectory) }
            packDirectory = result.0; _p12URL = result.1; _provisionURL = result.2
        } catch { review = "Pack import failed: " + error.localizedDescription; validated = false }
    }
}

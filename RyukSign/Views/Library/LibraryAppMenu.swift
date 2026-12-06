//
//  LibraryAppMenu.swift
//  RyukSign
//
//  Created by Ryuk
//

import SwiftUI
import NimbleViews

struct LibraryAppMenu: View {
	@ObservedObject private var skippedUpdates = SkippedUpdatesManager.shared
	@ObservedObject private var _updateChecker = AppUpdateChecker.shared

	var app: AppInfoPresentable
	@Binding var selectedInfoAppPresenting: AnyApp?
	@Binding var selectedSigningAppPresenting: AnyApp?
	var onUpdate: ((AppUpdate) -> Void)?
	var onSelectMore: (() -> Void)?
	@State private var isCloningPresenting = false
    @State private var reviewingPermissions = false
    @State private var recovery = false
    @State private var inspector = false
    @State private var updateSources = false
    @ObservedObject private var liveContainer = LiveContainerManager.shared

	var body: some View {
		_infoActions
        Button("Permissions & Entitlements", systemImage: "hand.raised") { reviewingPermissions = true }
            .sheet(isPresented: $reviewingPermissions) {
                NavigationStack { SofuPermissionsReviewView(app: app)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { reviewingPermissions = false } } }
                }
            }
        Button("JIT attachment…", systemImage: "bolt.horizontal.circle") {
            if let bundleID = app.identifier { JITEnablerService.shared.offer(bundleID: bundleID) }
        }
        .disabled(app.identifier == nil)
        Button("Inspect This Library Bundle", systemImage: "doc.text.magnifyingglass") { inspector = true }
            .sheet(isPresented: $inspector) { NavigationStack { SofuLibraryBundleInspector(app: app).toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { inspector = false } } } } }
        if app.isSigned {
            Button("In-Place Refresh · Choose Original", systemImage: "arrow.clockwise") { recovery = true }
                .sheet(isPresented: $recovery) { NavigationStack { SofuOriginalIPAsView(targetApp: app).toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { recovery = false } } } } }
            Button("Reassign Certificate / Review Re-sign", systemImage: "person.crop.circle.badge.checkmark") {
                Presentation.afterDismiss { selectedSigningAppPresenting = AnyApp(base: app) }
            }
            if let cert = Storage.shared.getCertificate(from: app), cert.revoked || (cert.expiration ?? .distantPast) < Date().addingTimeInterval(48 * 3600) {
                Button("Self-Heal · Review Replacement Identity", systemImage: "cross.case") {
                    Presentation.afterDismiss { selectedSigningAppPresenting = AnyApp(base: app) }
                }
            }
        }
        Button("GitHub / Update Source Options", systemImage: "link") { updateSources = true }
            .sheet(isPresented: $updateSources) { NavigationStack { List {
                Text("Automatic source matching and candidate selection use your existing configured repositories. A GitHub Releases download is a manual import, not a persistent Actions update binding.").font(.caption).foregroundStyle(.secondary)
                NavigationLink("GitHub Releases / Direct Import") { SofuDownloadImportView() }
                NavigationLink("Source Management") { SourcesView() }
            }.navigationTitle("Update Sources").toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { updateSources = false } } } } }
		Divider()
		_appActions
		Divider()
		if let onSelectMore {
			Button(.localized("Select"), systemImage: "checkmark.circle") {
				onSelectMore()
			}
		}
		Button(.localized("Delete"), systemImage: "trash", role: .destructive) {
			SofuLibraryActions.confirmDelete([app])
		}
	}

	@ViewBuilder
	private var _infoActions: some View {
		Button(.localized("Get Info"), systemImage: "info.circle") {
			Presentation.afterDismiss { selectedInfoAppPresenting = AnyApp(base: app) }
		}
		Button(.localized("Quick Sign (Active Cert)"), systemImage: "bolt.fill") {
			FR.signPackageFile(
				app,
				using: OptionsManager.shared.options,
				icon: nil,
				certificate: Storage.shared.selectedCertificate
			) { _ in }
		}
        Menu {
            ForEach(LiveContainerManager.Slot.allCases) { slot in
                Button(slot.title) { Task { await liveContainer.send(app, to: slot) } }
                    .disabled(liveContainer.isExporting)
            }
        } label: { Label("Send to Container", systemImage: "shippingbox") }
        .alert("Container Export", isPresented: Binding(
            get: { liveContainer.errorMessage != nil },
            set: { if !$0 { liveContainer.errorMessage = nil } }
        )) { Button("OK", role: .cancel) {} } message: { Text(liveContainer.errorMessage ?? "") }
		Button(.localized("Clone App"), systemImage: "doc.on.doc") {
			isCloningPresenting = true
		}
		.sheet(isPresented: $isCloningPresenting) {
			AppClonerView(
				originalName: app.name ?? "App",
				originalBundleID: app.identifier ?? "com.example.app"
			) { _, _, _ in
				Presentation.afterDismiss { selectedSigningAppPresenting = AnyApp(base: app) }
			}
		}
		if let appDir = Storage.shared.getAppDirectory(for: app),
		   let shareURL = FileExporter.shareableURL(for: appDir) {
			ShareLink(item: shareURL) {
				Label(.localized("Share App"), systemImage: "square.and.arrow.up")
			}
		}


		if let bundleId = app.originalIdentifier ?? app.identifier {
			Button(.localized("View on App Store"), systemImage: "bag") {
				AppStoreHelper.openAppStore(for: bundleId) { result in
					switch result {
					case .success:
						break
					case .failure(let error):
						let alert = UIAlertController(
							title: .localized("App Store"),
							message: error.localizedDescription,
							preferredStyle: .alert
						)
						alert.addAction(UIAlertAction(title: .localized("OK"), style: .default))

						if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
						   let viewController = windowScene.windows.first?.rootViewController {
							viewController.present(alert, animated: true)
						}
					}
				}
			}
		}

		if let update = _updateChecker.update(for: app), let onUpdate {
			Button(String.localized("Update to %@", arguments: update.best.version), systemImage: "arrow.up.circle") {
				Presentation.afterDismiss { onUpdate(update) }
			}
		}

		if let bundleId = app.originalIdentifier ?? app.identifier, _updateChecker.pins[bundleId] != nil {
			Button(.localized("Reset Update Source"), systemImage: "pin.slash") {
				_updateChecker.pin(nil, for: bundleId)
			}
		}

		if let bundleId = app.originalIdentifier ?? app.identifier, !bundleId.isEmpty {
			let isIgnored = skippedUpdates.isIgnored(bundleId)
			Button(
				.localized(isIgnored ? "Resume Updates" : "Ignore Updates"),
				systemImage: isIgnored ? "bell" : "bell.slash"
			) {
				SkippedUpdatesManager.shared.toggle(bundleId)
			}
		}
	}
	
	@ViewBuilder
	private var _appActions: some View {
		if app.isSigned {
			if let id = app.identifier {
				Button(.localized("Open"), systemImage: "app.badge.checkmark") {
					UIApplication.openApp(with: id)
				}
			}
			Button(.localized("Install"), systemImage: "square.and.arrow.down") {
				InstallQueue.shared.enqueue(app)
			}
			Button(.localized("Re-sign"), systemImage: "signature") {
				Presentation.afterDismiss { selectedSigningAppPresenting = AnyApp(base: app) }
			}
			Button(.localized("Export"), systemImage: "square.and.arrow.up") {
				InstallQueue.shared.enqueue(app, exporting: true)
			}
		} else {
			Button(.localized("Install"), systemImage: "square.and.arrow.down") {
				InstallQueue.shared.enqueue(app)
			}
			Button(.localized("Sign"), systemImage: "signature") {
				Presentation.afterDismiss { selectedSigningAppPresenting = AnyApp(base: app) }
			}
		}
	}
}

// UI entry-point protection supplements existing undoable trash, without deleting history silently.
enum SofuLibraryActions {
    static func confirmDelete(_ apps: [AppInfoPresentable]) {
        DestructiveConfirm.present(title: "Delete Library Apps?", message: "Removes \(apps.count) Library entries. Installed apps are not uninstalled. Undo remains available; active work blocks deletion.") {
            guard StorageWorkLease.withCleanup({ Storage.shared.trashApps(apps) }) else {
                Toast.error("Wait for active signing/import/export work to finish."); return
            }
        }
    }
}

private struct SofuLibraryBundleInspector: View {
    let app: AppInfoPresentable
    @State private var rows: [SofuPreSignRow] = []
    @State private var message = "Reviewing Library bundle…"
    var body: some View {
        List {
            Text(message).font(.caption).foregroundStyle(.secondary)
            ForEach(rows) { row in
                Section(row.path == "." ? "Main App" : row.path) {
                    LabeledContent("Identifier", value: row.bundleID)
                    LabeledContent("Architecture", value: row.architecture)
                    LabeledContent("Encryption", value: row.encrypted.map { $0 ? "Encrypted" : "Not flagged" } ?? "Unknown")
                }
            }
        }.navigationTitle("Inspect Library Bundle")
        .task(id: app.uuid) {
            guard let url = Storage.shared.getAppDirectory(for: app) else { message = "Bundle unavailable"; return }
            var options = Options.defaultOptions
            options.removeFiles = []; options.appIdentifier = nil
            do {
                let snapshot = options
                let result = try await Task.detached { try SofuPreSignAudit.inspect(directory: url, options: snapshot, profile: nil) }.value
                guard !Task.isCancelled else { return }
                rows = result; message = "Read-only bounded binary metadata. Not a trust, malware or install-eligibility verdict. Profile compatibility remains in signing review."
            } catch { message = error.localizedDescription }
        }
    }
}

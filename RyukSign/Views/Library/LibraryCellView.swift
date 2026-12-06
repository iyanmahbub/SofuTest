//
//  LibraryCellView.swift
//  RyukSign
//
//  Created by samara on 11.04.2025.
//

import SwiftUI
import NimbleExtensions
import NimbleViews

// MARK: - View
struct LibraryCellView: View {
	@Environment(\.horizontalSizeClass) private var horizontalSizeClass
	@Environment(\.editMode) private var editMode
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var pipeline = ODSignPipeline.shared
    @ObservedObject private var installQueue = InstallQueue.shared
    @ObservedObject private var installed = InstalledAppRegistry.shared
    @ObservedObject private var certificateStatus = ODCertificateStatusStore.shared
    @State private var allocatedBytes: Int64?
    @State private var installedStatus: InstalledAppRegistry.Status?

	var certInfo: Date.ExpirationInfo? {
		Storage.shared.getCertificate(from: app)?.expiration?.expirationInfo()
	}
	
	var certRevoked: Bool {
		Storage.shared.getCertificate(from: app)?.revoked == true
	}
	
	var app: AppInfoPresentable
	@Binding var selectedInfoAppPresenting: AnyApp?
	@Binding var selectedSigningAppPresenting: AnyApp?
	@Binding var selectedAppUUIDs: Set<String>
	var isHighlighted: Bool = false
	var update: AppUpdate?
	var onUpdate: ((AppUpdate) -> Void)?
	var onSelectMore: (() -> Void)?
	
	// MARK: Selections
	private var _isSelected: Bool {
		guard let uuid = app.uuid else { return false }
		return selectedAppUUIDs.contains(uuid)
	}
	
	private func _toggleSelection() {
		guard let uuid = app.uuid else { return }
		AppHaptics.navigation()
		if selectedAppUUIDs.contains(uuid) {
			selectedAppUUIDs.remove(uuid)
		} else {
			selectedAppUUIDs.insert(uuid)
		}
	}
	
	// MARK: Body
	var body: some View {
		let isRegular = horizontalSizeClass != .compact
		let isEditing = editMode?.wrappedValue == .active
		
		HStack(spacing: NBSpacing.row) {
			if isEditing {
				Button {
					_toggleSelection()
				} label: {
					Image(systemName: _isSelected ? "checkmark.circle.fill" : "circle")
						.foregroundColor(_isSelected ? .accentColor : .secondary)
						.font(.title2)
				}
				.buttonStyle(.borderless)
			}
			
			FRAppIconView(app: app, size: 57)
			
			VStack(alignment: .leading, spacing: 4) {
				NBTitleWithSubtitleView(
					title: app.name ?? .localized("Unknown"),
					subtitle: _desc,
					linelimit: 0
				)

                if let allocatedBytes { Text(ByteCountFormatter.string(fromByteCount: allocatedBytes, countStyle: .file) + " on disk").font(.caption2).foregroundStyle(.secondary) }
                if app.isSigned { certificateBadges; SofuEmbeddedProfileExpiryView(app: app) }

				if let update, let onUpdate, !isEditing {
					Button {
						AppHaptics.action()
						onUpdate(update)
					} label: {
						HStack(spacing: 4) {
							Image(systemName: "arrow.up.circle.fill")
							Text(String.localized("Update to %@", arguments: update.best.version))
						}
						.font(.caption.weight(.semibold))
						.foregroundStyle(Color.accentColor)
						.lineLimit(1)
					}
					.buttonStyle(.borderless)
				}
			}
			
			if !isEditing {
				_buttonActions(for: app)
			}
		}
        .task(id: app.uuid) {
            guard let directory = Storage.shared.getUuidDirectory(for: app) else { return }
            let bytes = await Task.detached(priority: .utility) { FileManager.default.allocatedSize(at: directory) }.value
            if !Task.isCancelled { allocatedBytes = bytes }
        }
        .onAppear(perform: refreshInstalled)
        .onChange(of: scenePhase) { if $0 == .active { refreshInstalled() } }
        .onChange(of: installed.revision) { _ in refreshInstalled() }
        .onChange(of: update?.best.version) { _ in refreshInstalled() }
		.padding(isRegular ? NBSpacing.cellPadding : 0)
		.background(_cellBackground(isRegular: isRegular, isEditing: isEditing))
		.contentShape(Rectangle())
		.onTapGesture {
			if isEditing {
				_toggleSelection()
			}
		}
		.swipeActions(edge: .trailing) {
			if !isEditing {
				Button(.localized("Delete"), systemImage: "trash", role: .destructive) {
					SofuLibraryActions.confirmDelete([app])
				}
			}
		}
		.swipeActions(edge: .leading, allowsFullSwipe: false) {
			if !isEditing {
				_actions(for: app)
			}
		}
		.contextMenu {
			if !isEditing {
				LibraryAppMenu(
					app: app,
					selectedInfoAppPresenting: $selectedInfoAppPresenting,
					selectedSigningAppPresenting: $selectedSigningAppPresenting,
					onUpdate: onUpdate,
					onSelectMore: onSelectMore
				)
			}
		}
	}

	// Single row background so highlight and card share one shape/radius.
	@ViewBuilder
	private func _cellBackground(isRegular: Bool, isEditing: Bool) -> some View {
		let radius = isRegular ? NBRadius.card : NBRadius.medium
		let fill: Color = {
			if isHighlighted { return Color.accentColor.opacity(0.3) }
			if _isSelected && isEditing { return Color.accentColor.opacity(0.1) }
			return isRegular ? Color(.quaternarySystemFill) : .clear
		}()

		RoundedRectangle(cornerRadius: radius, style: .continuous)
			.fill(fill)
			.animation(.easeInOut(duration: 0.3), value: isHighlighted)
	}
	

    @ViewBuilder
    private var certificateBadges: some View {
        if let cert = Storage.shared.getCertificate(from: app) {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                let result = certificateStatus.result(for: cert)
                let fresh = result.map {
                    $0.signatureVerified && $0.checkedAt <= context.date &&
                    context.date.timeIntervalSince($0.checkedAt) < 21_600 &&
                    ($0.nextUpdate ?? $0.checkedAt.addingTimeInterval(21_600)) > context.date
                } ?? false
                VStack(alignment: .leading, spacing: 4) {
                    ODExpiryPill(expiration: [cert.expiration, Storage.shared.getProvisionFileDecoded(for: cert)?.ExpirationDate].compactMap { $0 }.min())
                    ODPill(
                        text: fresh ? "OCSP · \(result?.title ?? "Unknown")" : "OCSP · Unknown / stale",
                        color: fresh && result?.status == .valid ? .green : fresh && result?.status == .revoked ? .red : .secondary,
                        icon: fresh ? result?.icon : "questionmark.circle"
                    )
                    if let result {
                        Text("Checked \(result.checkedAt.formatted())").font(.caption2).foregroundStyle(.secondary)
                        if fresh && result.status == .revoked {
                            if let date = result.revokedAt { Text("Revoked \(date.formatted())").font(.caption2) }
                            if let reason = result.reasonName { Text(reason).font(.caption2) }
                        }
                    }
                }
            }
        } else if let uuid = app.uuid, let record = ODAppleIDSignedApps.shared.all()[uuid] {
            ODExpiryPill(expiration: record.expiration)
        }
    }

    private func refreshInstalled() {
        guard let identifier = app.identifier else { installedStatus = nil; return }
        installedStatus = installed.status(source: app.originalIdentifier ?? identifier, version: update?.best.version ?? app.version, localIdentifiers: [identifier])
    }

	private var _desc: String {
		if let version = app.version, let id = app.identifier {
			return "\(version) • \(id)"
		} else {
			return .localized("Unknown")
		}
	}
}

// MARK: - Extension: View
extension LibraryCellView {
	@ViewBuilder
	private func _actions(for app: AppInfoPresentable) -> some View {
		if app.isSigned {
			Button(.localized("Re-sign"), systemImage: "signature") {
				selectedSigningAppPresenting = AnyApp(base: app)
			}
			.tint(.indigo)
		} else {
			Button(.localized("Install"), systemImage: "square.and.arrow.down") {
				InstallQueue.shared.enqueue(app)
			}
			.tint(.blue)
		}

		Button(.localized("Get Info"), systemImage: "info.circle") {
			selectedInfoAppPresenting = AnyApp(base: app)
		}
		.tint(.gray)
	}
	
	@ViewBuilder
	private func _buttonActions(for app: AppInfoPresentable) -> some View {
		Group {
            if installQueue.current?.base.uuid == app.uuid && !installQueue.isFinished {
                HStack(spacing: 6) {
                    ProgressView().controlSize(.small)
                    Text("Installing").font(.caption)
                    Button { if let uuid = app.uuid { installQueue.cancel(uuid: uuid) } } label: {
                        Image(systemName: "xmark.circle.fill")
                    }.accessibilityLabel("Cancel installation")
                }
            } else if let source = app.originalIdentifier ?? app.identifier,
                      let id = pipeline.activeGet(source: source),
                      let entry = ODCatalogStore.shared.catalog.apps.first(where: { $0.app.currentUniqueId == id }) {
                ODGetButton(app: entry.app)
            } else if let installedStatus {
                Button(installedStatus.title) {
                    AppHaptics.action()
                    if installedStatus.updateAvailable {
                        if let update, let onUpdate { onUpdate(update) }
                        else if app.isSigned { InstallQueue.shared.enqueue(app) }
                        else { selectedSigningAppPresenting = AnyApp(base: app) }
                    } else { UIApplication.openApp(with: installedStatus.identifier) }
                }.font(.caption.weight(.semibold)).foregroundStyle(Color.accentColor)
            } else if app.isSigned {
				Button {
					AppHaptics.action()
					InstallQueue.shared.enqueue(app)
				} label: {
					FRExpirationPillView(
						title: .localized("Install"),
						revoked: certRevoked,
						expiration: certInfo
					)
				}
			} else {
				Button {
					AppHaptics.action()
					selectedSigningAppPresenting = AnyApp(base: app)
				} label: {
					FRExpirationPillView(
						title: .localized("Sign"),
						revoked: false,
						expiration: nil
					)
				}
			}
		}
		.buttonStyle(.borderless)
	}
}

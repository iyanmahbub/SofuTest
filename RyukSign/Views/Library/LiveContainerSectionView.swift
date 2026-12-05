//
//  LiveContainerSectionView.swift
//  RyukSign
//
//  Ported from huzaifah1530-bot/SideKick
//

import SwiftUI
import UniformTypeIdentifiers
import NimbleViews

struct LiveContainerSectionView: View {
    @ObservedObject private var _manager = LiveContainerManager.shared
    @State private var _isPickingFolder = false

    var body: some View {
        Group {
        NBSection(.localized("Get LiveContainer + SideStore")) {
            Button(.localized("Download Stable IPA")) {
                Task { await _manager.fetchCompanion(.stable) }
            }
            .disabled(_manager.isFetchingCompanion)
            Button(.localized("Download Nightly IPA")) {
                Task { await _manager.fetchCompanion(.nightly) }
            }
            .disabled(_manager.isFetchingCompanion)
            Button(.localized("Download Zeus 3.6 IPA")) {
                _manager.fetchZeusCompanion()
            }
            Link(.localized("Zeus — current publisher release"), destination: URL(string: "https://getzeus.app")!)
            if _manager.isFetchingCompanion { ProgressView() }
            if let message = _manager.companionMessage {
                Text(message).font(.caption).foregroundStyle(.secondary)
            }
            Text(.localized("Nightly builds may be unstable. Downloads still require your signing identity and a compatible device."))
                .font(.caption).foregroundStyle(.secondary)
        }
        NBSection(.localized("LiveContainer Guest Apps")) {
            if _manager.isScanning {
                ProgressView()
            } else if let error = _manager.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                Button(.localized("Select LiveContainer Applications Folder")) {
                    _isPickingFolder = true
                }
            } else if _manager.guestApps.isEmpty {
                Button(.localized(_manager.hasSavedFolder ? "Rescan LiveContainer Folder" : "Select LiveContainer Applications Folder")) {
                    if _manager.hasSavedFolder {
                        _manager.scanSavedFolder()
                    } else {
                        _isPickingFolder = true
                    }
                }
            } else {
                ForEach(_manager.guestApps) { app in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(app.displayName)
                                .font(.subheadline.weight(.medium))
                            Text("\(app.bundleID) · v\(app.version) (\(app.build))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(.localized("Launch")) {
                            _manager.launch(app: app)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                    }
                }
                Button(.localized("Change Folder")) {
                    _isPickingFolder = true
                }
                .font(.footnote)
            }
        }
        }
        .fileImporter(
            isPresented: $_isPickingFolder,
            allowedContentTypes: [.folder],
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                _manager.saveFolderBookmark(url)
            }
        }
    }
}

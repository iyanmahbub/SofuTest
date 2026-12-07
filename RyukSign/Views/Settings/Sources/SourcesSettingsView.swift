//
//  SourcesSettingsView.swift
//  RyukSign
//
//  Created by Ryuk
//

import SwiftUI
import CoreData
import NimbleViews

struct SourcesSettingsView: View {
	@AppStorage(SourceCache.enabledKey) private var _cacheEnabled = true
	@AppStorage(SourceCache.refreshKey) private var _refresh = SourceCache.Refresh.halfHour.rawValue

	@AppStorage("RyukSign.sourcesShowAppCount") private var _showsAppCount = true
	@AppStorage("RyukSign.sourcesCombinedNews") private var _combinedNews = true

    @AppStorage(ODPrefs.combineDuplicates) private var combineDuplicates = true
    @AppStorage(ODPrefs.sourceAutoRefreshHours) private var refreshHours = 6
	@State private var _cacheSize: Int64 = 0

	var body: some View {
		NBList(.localized("Sources")) {
			NBSection(.localized("Display")) {
				Toggle(.localized("Show App Counts"), isOn: $_showsAppCount)
					.settingsAnchor(.localized("Show App Counts"))
				Toggle(.localized("News in All Repositories"), isOn: $_combinedNews)
					.settingsAnchor(.localized("News in All Repositories"))
			}

            NBSection("Catalog") {
                Toggle("Combine Duplicate Apps", isOn: $combineDuplicates)
                    .settingsAnchor("Combine Duplicate Apps")
                Picker("Refresh Catalog", selection: $refreshHours) {
                    Text("On Demand").tag(0)
                    ForEach([1, 6, 12, 24], id: \.self) { Text("Every \($0) hours").tag($0) }
                }.settingsAnchor("Refresh Catalog")
                NavigationLink("Catalog Visibility & Browse Layout") { CatalogLayoutSettings() }
            } footer: {
                Text("Catalog refresh checks run when Store opens. Offline cache freshness is configured separately below.")
            }

			NBSection(.localized("Cache")) {
				Toggle(.localized("Keep Sources Offline"), isOn: $_cacheEnabled)
					.settingsAnchor(.localized("Keep Sources Offline"))

				if _cacheEnabled {
					Picker(.localized("Refresh"), selection: $_refresh) {
						ForEach(SourceCache.Refresh.allCases, id: \.rawValue) { option in
							Text(option.title).tag(option.rawValue)
						}
					}
					.settingsAnchor(.localized("Refresh"))
				}

				Button(role: .destructive) {
					SourceCache.clear()
					_cacheSize = 0
				} label: {
					HStack {
						Text(.localized("Clear Cache"))
						Spacer()
						Text(_cacheSize.formattedFileSize)
							.foregroundStyle(.secondary)
					}
				}
				.disabled(_cacheSize == 0)
			} footer: {
				Text(.localized("Sources open instantly from the last copy and refresh in the background."))
			}
		}
		.task(id: _cacheEnabled) {
			if !_cacheEnabled { SourceCache.clear() }
			_cacheSize = await Task.detached { SourceCache.size() }.value
		}
	}
}

// Adapted from Odysseus's GPL-3.0 Discover layout controls.
private struct CatalogLayoutSettings: View {
    @State private var rows = ODPrefs.discoverOrder
    @State private var hidden = ODPrefs.hiddenSourceIDs
    @FetchRequest(entity: AltSource.entity(), sortDescriptors: [NSSortDescriptor(keyPath: \AltSource.name, ascending: true)]) private var sources: FetchedResults<AltSource>

    var body: some View {
        NBList("Catalog Layout", type: .list) {
            NBSection("Browse All Apps Sections") {
                ForEach(rows) { row in Label(row.title, systemImage: "line.3.horizontal") }
                    .onMove { from, to in
                        rows.move(fromOffsets: from, toOffset: to)
                        ODPrefs.setDiscoverOrder(rows)
                    }
                Button("Reset Section Order") {
                    rows = ODPrefs.DiscoverRow.defaultOrder
                    ODPrefs.setDiscoverOrder(rows)
                }
            } footer: { Text("Controls the Browse All Apps page. Drag sections to reorder them.") }
            NBSection("Visible Sources") {
                ForEach(sources.filter { $0.identifier?.isEmpty == false }, id: \.objectID) { source in
                    let id = source.identifier ?? ""
                    Toggle(source.name ?? source.sourceURL?.host ?? "Source", isOn: Binding(
                        get: { !hidden.contains(id) },
                        set: { visible in
                            if visible { hidden.remove(id) } else { hidden.insert(id) }
                            ODPrefs.hiddenSourceIDs = hidden
                        }
                    ))
                }
            } footer: { Text("Hidden sources remain installed but are excluded from the combined Store catalog.") }
        }.environment(\.editMode, .constant(.active))
    }
}

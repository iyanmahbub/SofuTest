//
//  SourcesViewModel.swift
//  RyukSign
//
//  Created by samara on 30.04.2025.
//

import Foundation
import AltSourceKit
import SwiftUI
import NimbleJSON
import OSLog

// MARK: - Class
final class SourcesViewModel: ObservableObject {
	static let shared = SourcesViewModel()

	typealias RepositoryDataHandler = Result<ASRepository, Error>

	private let _dataService = NBFetchService()

	/// `true` when no load is in progress (idle).
	@Published var isFinished = true
	@Published var sources: [AltSource: ASRepository] = [:]

    struct RefreshFailure {
        let checkedAt: Date
        let detail: String
    }
    /// In-memory only: never persist authenticated source URLs or server response bodies.
    @Published private(set) var refreshFailures: [URL: RefreshFailure] = [:]

    private static func failureDetail(_ error: Error) -> String {
        if let error = error as? NBFetchService.NBFetchServiceError {
            switch error {
            case .httpError(let code): return "HTTP \(code)"
            case .parsingError: return String.localized("Repository data could not be read.")
            case .invalidURL: return String.localized("Invalid source URL.")
            default: break
            }
        }
        return String.localized("Refresh failed. Check your connection and try again.")
    }

	/// The single in-flight load. All loads are serialized through this.
	private var currentFetchTask: Task<Void, Never>?
	/// Source URLs of the last completed load; skips re-fetching an identical set.
	private var lastLoadedKey: Set<String>?
	private var backgroundTaskManager: BackgroundTaskManager?

	private func key(for sources: [AltSource]) -> Set<String> {
		Set(sources.compactMap { $0.sourceURL?.absoluteString })
	}

	@MainActor
	func refreshStale(_ sources: [AltSource]) async {
		if currentFetchTask == nil {
			lastLoadedKey = nil
		}
		await fetchSources(sources)
	}

	/// Loads every source's repository. Concurrent calls are serialized and coalesced.
	@MainActor
	func fetchSources(_ sources: FetchedResults<AltSource>, refresh: Bool = false, batchSize: Int = 4) async {
		await fetchSources(Array(sources), refresh: refresh, batchSize: batchSize)
	}

	@MainActor
	func fetchSources(_ sourcesArray: [AltSource], refresh: Bool = false, batchSize: Int = 4) async {
		let newKey = key(for: sourcesArray)

		// Coalesce: wait out any in-flight load. The task self-clears in its own
		// defer so awaiters exit instead of busy-spinning the main actor (0x8BADF00D).
		while let running = currentFetchTask {
			await running.value
		}

		// Same source set already loaded — skip (pull-to-refresh bypasses this).
		if !refresh, newKey == lastLoadedKey {
			return
		}

		let task = Task {
			defer { self.currentFetchTask = nil }
			await self._performFetch(sourcesArray, key: newKey, force: refresh, batchSize: batchSize)
		}
		currentFetchTask = task
		await task.value
	}

	@MainActor
	private func _performFetch(_ sourcesArray: [AltSource], key: Set<String>, force: Bool, batchSize: Int) async {
		isFinished = false
        let currentURLs = Set(sourcesArray.compactMap(\.sourceURL))
        refreshFailures = refreshFailures.filter { currentURLs.contains($0.key) }

		if backgroundTaskManager == nil {
			backgroundTaskManager = BackgroundTaskManager(
				taskName: "SourcesViewModel",
				expirationTitle: .localized("Loading repositories"),
				expirationBody: .localized("Repository loading will continue when you reopen the app")
			)
			backgroundTaskManager?.start()
		}

		defer {
			lastLoadedKey = key
			isFinished = true
			backgroundTaskManager?.stop()
			backgroundTaskManager = nil
		}

		// Read CoreData (AltSource) fields on the main actor — it's not thread-safe.
		struct FetchItem {
			let source: AltSource
			let url: URL
			let headers: [String: String]
			let isPremium: Bool
			var cachedAt: Date?
		}

		var items: [FetchItem] = sourcesArray.compactMap { source in
			guard let url = source.sourceURL else {
				Logger.misc.error("Source has no URL: \(source.name ?? "Unknown", privacy: .public)")
				return nil
			}
            let official = url == SofuOmniSourceHTTP.publicURL || url == SofuOmniSourceHTTP.mirrorURL
			return FetchItem(
				source: source,
				url: official ? url : RyukSignAPI.catalogURL(for: url),
				headers: official ? [:] : RyukSignAPI.authHeaders(for: url),
				isPremium: official ? false : RyukSignAPI.isPremiumSource(url)
			)
		}

        items.sort { lhs, rhs in
            let official: (URL) -> Bool = { $0 == SofuOmniSourceHTTP.publicURL || $0 == SofuOmniSourceHTTP.mirrorURL }
            return official(lhs.url) && !official(rhs.url)
        }

		Logger.misc.info("fetchSources START: \(items.count, privacy: .public) sources")

		let service = _dataService
		// Publish into a working copy cumulatively so `sources` is never blanked mid-load.
		var working: [AltSource: ASRepository] = [:]

		let cacheEnabled = SourceCache.isEnabled

		for item in items {
			working[item.source] = sources[item.source]
		}

		if cacheEnabled {
			// Small sources shouldn't wait on huge catalogs.
			await withTaskGroup(of: (index: Int, date: Date, repo: ASRepository)?.self) { group in
				for (index, item) in items.enumerated() {
					let url = item.url
					group.addTask(priority: .userInitiated) {
						guard
							let hit = SourceCache.data(for: url),
							let repo = try? JSONDecoder().decode(ASRepository.self, from: hit.data)
						else {
							return nil
						}
						return (index, hit.date, repo)
					}
				}

				for await hit in group {
					guard let hit else { continue }
					let source = items[hit.index].source
					items[hit.index].cachedAt = hit.date
                    if items[hit.index].url == SofuOmniSourceHTTP.publicURL || items[hit.index].url == SofuOmniSourceHTTP.mirrorURL {
                        VIPAccessManager.shared.recordPublicCache(count: hit.repo.apps.count)
                    }
					if working[source] == nil {
						working[source] = hit.repo
						sources = working
					}
				}
			}
		}
		sources = working

		if cacheEnabled {
			items = items.filter { item in
				force || item.cachedAt.map(SourceCache.isStale) ?? true
			}
		}

        var networkUpdated = false
        let concurrency = max(1, min(batchSize, 8))
		for startIndex in stride(from: 0, to: items.count, by: concurrency) {
			let endIndex = min(startIndex + concurrency, items.count)
			let batch = Array(items[startIndex..<endIndex])

			// Child tasks touch only Sendable values, never the NSManagedObject.
			let fetched: [(Int, ASRepository?, String?)] = await withTaskGroup(of: (Int, ASRepository?, String?).self) { group in
				for (offset, item) in batch.enumerated() {
					let globalIndex = startIndex + offset
					let url = item.url
					let headers = item.headers
					let isPremium = item.isPremium
					let cacheURL = cacheEnabled ? url : nil

					group.addTask {
                        if url == SofuOmniSourceHTTP.publicURL || url == SofuOmniSourceHTTP.mirrorURL {
                            do { return (globalIndex, try await SofuOmniSourceHTTP.publicRepository(), nil) }
                            catch { return (globalIndex, nil, Self.failureDetail(error)) }
                        }
						let outcome: (ASRepository?, String?) = await withCheckedContinuation { continuation in
							service.fetch(from: url, headers: headers, onData: { data in
								if let cacheURL { SourceCache.store(data, for: cacheURL) }
							}) { (result: RepositoryDataHandler) in
								switch result {
								case .success(let repo):
									continuation.resume(returning: (repo, nil))
								case .failure(let error):
									Logger.misc.error("Source fetch FAILED\(isPremium ? " [PREMIUM]" : "", privacy: .public) \(url.absoluteString, privacy: .public): \(error.localizedDescription, privacy: .public)")
									continuation.resume(returning: (nil, Self.failureDetail(error)))
								}
							}
						}
						return (globalIndex, outcome.0, outcome.1)
					}
				}

				var collected: [(Int, ASRepository?, String?)] = []
				for await pair in group {
					collected.append(pair)
				}
				return collected
			}

			for (idx, repo, failure) in fetched {
                if let url = items[idx].source.sourceURL {
                    refreshFailures[url] = failure.map { RefreshFailure(checkedAt: Date(), detail: $0) }
                }
				if let repo {
                    networkUpdated = true
					working[items[idx].source] = repo
				}
			}

			self.sources = working
		}

        if networkUpdated { UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: ODPrefs.sourcesLastRefresh) }
		Logger.misc.info("fetchSources DONE: \(working.count, privacy: .public)/\(items.count, privacy: .public) loaded")
	}
}

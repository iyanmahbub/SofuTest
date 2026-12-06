//
//  DownloadManager+History.swift
//  RyukSign
//
//  Created by Ryuk on 01.12.2026.
//

import Foundation

struct DownloadRecord: Identifiable {
	let id: String
	let url: URL
	let fileName: String
	let appDescription: String?
	let origin: AppOrigin?
	let action: AutoSignManager.Action?
	let onlyArchiving: Bool
	let error: String?
    let expectedSHA256: String?
    var stagedFileURL: URL? = nil

	var failed: Bool { error != nil }

	// Local imports can only be retried while the staged file is still around.
	var canRetry: Bool {
		failed && (!onlyArchiving || FileManager.default.fileExists(atPath: url.path))
	}
}

extension DownloadManager {
	static let recentLimit = 10

	var failedDownloads: [DownloadRecord] {
		recent.filter(\.failed)
	}

	func record(_ download: Download, error: Error?) {
		var record = DownloadRecord(
			id: download.id,
			url: download.url,
			fileName: download.fileName,
			appDescription: download.appDescription,
			origin: download.origin,
			action: download.action,
			onlyArchiving: download.onlyArchiving,
			error: error?.localizedDescription,
            expectedSHA256: download.expectedSHA256
		)
        record.stagedFileURL = error == nil ? nil : download.pendingFileURL
		recent = [record] + recent.filter { $0.id != record.id }.prefix(Self.recentLimit - 1)
	}

	func retry(_ record: DownloadRecord) {
		removeRecord(record)

		if record.onlyArchiving {
			startArchive(from: record.url, id: record.id, appName: record.fileName)
		} else {
			let download = startDownload(from: record.url, id: record.id, appName: record.fileName, appDescription: record.appDescription)
			download.expectedSHA256 = record.expectedSHA256
			download.origin = record.origin
			download.action = record.action
		}
	}

	func removeRecord(_ record: DownloadRecord) {
		recent.removeAll { $0.id == record.id }
	}

    @MainActor
    func cleanFailedDownloads() {
        let fm = FileManager.default
        let staged = fm.downloadStaging.standardizedFileURL.resolvingSymlinksInPath()
        for record in failedDownloads {
            if let file = record.stagedFileURL?.standardizedFileURL.resolvingSymlinksInPath(),
               file.deletingLastPathComponent() == staged,
               !downloads.contains(where: { $0.pendingFileURL?.standardizedFileURL == file }) {
                try? fm.removeItem(at: file)
            }
            let resume = URL.documentsDirectory.appendingPathComponent("ResumeData_\(record.id).data").standardizedFileURL
            if resume.deletingLastPathComponent() == URL.documentsDirectory.standardizedFileURL,
               getDownload(by: record.id) == nil { try? fm.removeItem(at: resume) }
        }
        recent.removeAll(where: \.failed)
        Toast.success("Failed downloads cleared")
    }

	func clearRecent() {
		recent.removeAll()
	}
}

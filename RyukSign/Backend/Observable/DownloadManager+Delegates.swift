//
//  DownloadManager+Delegates.swift
//  RyukSign
//

import Foundation
import Combine
import UIKit
import UserNotifications
import BackgroundTasks
import ActivityKit

// MARK: - URLSessionDownloadDelegate

extension DownloadManager: URLSessionDownloadDelegate {
    static let sourceDownloadByteLimit: Int64 = 2 * 1024 * 1024 * 1024
	
	func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
		guard let download = getDownloadTask(by: downloadTask), !download.importControl.isCancelled else { return }
        removeRecoveryRecord(download.id)
		
		if isAppInBackground {
			let activeDownloads = downloads.filter { $0.progress > 0 && $0.progress < 1.0 && $0.id != download.id }
			if activeDownloads.isEmpty {
				UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ["merged_download_progress"])
			}
		}
		
        FileLogger.log("transfer complete received=\(downloadTask.countOfBytesReceived) expected=\(downloadTask.countOfBytesExpectedToReceive) status=\((downloadTask.response as? HTTPURLResponse)?.statusCode ?? 0)", category: "download")
		let customTempDir = FileManager.default.downloadStaging.appendingPathComponent(UUID().uuidString, isDirectory: true)
		
		do {
            if let response = downloadTask.response as? HTTPURLResponse, !(200..<300).contains(response.statusCode) {
                throw NSError(domain: "SufoStore.Download", code: response.statusCode,
                    userInfo: [NSLocalizedDescriptionKey: "Download server returned HTTP \(response.statusCode)."])
            }
            let actual = try location.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
            guard Int64(actual) <= Self.sourceDownloadByteLimit else { throw CocoaError(.fileReadTooLarge) }
            try SofuPackageIntegrity.verify(url: location, expectedSHA256: download.expectedSHA256)
			try FileManager.default.createDirectoryIfNeeded(at: customTempDir)

			let suggestedFileName = downloadTask.response?.suggestedFilename ?? download.fileName
			let destinationURL = customTempDir.appendingPathComponent((suggestedFileName as NSString).lastPathComponent)

			try FileManager.default.removeFileIfNeeded(at: destinationURL)
			try FileManager.default.moveItem(at: location, to: destinationURL)

			// ID-keyed so duplicates count correctly (drives the X/Y counter).
			finishedDownloadingIDs.insert(download.id)

			if downloadActivity != nil {
				let activeDownloads = downloads.filter {
					($0.progress > 0 && $0.progress < 1.0 && !$0.isPaused) ||
					($0.unpackageProgress > 0 && $0.unpackageProgress < 1.0)
				}
				forceNextProgressUpdate()
				updateLiveActivity(activeDownloads: activeDownloads)
			}

			try handlePackageFile(url: destinationURL, dl: download)
		} catch {
            DiagnosticLogManager.record(error, phase: "Download", url: downloadTask.originalRequest?.url,
                status: (downloadTask.response as? HTTPURLResponse)?.statusCode, file: location)
			fail(download, error: error, status: .localized("Download failed"))
		}
	}
	
	func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
		guard let download = getDownloadTask(by: downloadTask) else { return }

        if totalBytesWritten > Self.sourceDownloadByteLimit || totalBytesExpectedToWrite > Self.sourceDownloadByteLimit {
            guard downloadTask.state != .canceling else { return }
            download.importControl.cancel()
            downloadTask.cancel()
            removeRecoveryRecord(download.id)
            fail(download, error: CocoaError(.fileReadTooLarge), status: "Download exceeds the 2 GiB limit")
            return
        }

		download.bytesDownloaded = totalBytesWritten

		if totalBytesExpectedToWrite > 0 {
			download.totalBytes = totalBytesExpectedToWrite
			download.progress = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
		} else if download.totalBytes > 0 {
			// Server returned 0; fall back to the last known total.
			download.progress = Double(totalBytesWritten) / Double(download.totalBytes)
		}

		let activeDownloads = self.downloads.filter { $0.progress > 0 && $0.progress < 1.0 && !$0.isPaused }
		if !activeDownloads.isEmpty {
			if self.isAppInBackground {
				// Fresh runtime assertion per chunk keeps the download and Live Activity alive in the background.
				let taskID = UIApplication.shared.beginBackgroundTask {}

				if self.downloadActivity != nil {
					self.updateLiveActivity(activeDownloads: activeDownloads)
				} else {
					self.startLiveActivityIfNeeded()
				}

				DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
					if taskID != .invalid {
						UIApplication.shared.endBackgroundTask(taskID)
					}
				}
			} else {
				let now = Date()
				if now.timeIntervalSince(self.lastUpdateTime) >= self.updateThrottle {
					if self.downloadActivity != nil {
						self.updateLiveActivity(activeDownloads: activeDownloads)
					} else {
						self.startLiveActivityIfNeeded()
					}
				}
			}
		}
	}
	
	func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
		guard
			let error = error,
			let downloadTask = task as? URLSessionDownloadTask,
			let download = getDownloadTask(by: downloadTask)
		else {
			return
		}

		let nsError = error as NSError

		// Cancelled — stash resume data and bail, except deliberately rejected transfers.
		if nsError.code == NSURLErrorCancelled {
            if download.importControl.isCancelled { removeRecoveryRecord(download.id); return }
			if let resumeData = nsError.userInfo[NSURLSessionDownloadTaskResumeData] as? Data {
				download.resumeData = resumeData
				saveResumeData(for: download)
			}
			return
		}

		// Recoverable network errors — pause for retry instead of failing.
		if nsError.code == NSURLErrorNetworkConnectionLost ||
		   nsError.code == NSURLErrorNotConnectedToInternet ||
		   nsError.code == NSURLErrorTimedOut ||
		   nsError.code == NSURLErrorDNSLookupFailed {
			download.isPaused = true
			download.isActive = false
            recoveryPaused.insert(download.id)
            persistRecoveryRecord(download)

			if let resumeData = nsError.userInfo[NSURLSessionDownloadTaskResumeData] as? Data {
				download.resumeData = resumeData
				saveResumeData(for: download)
			}

			sendSystemNotification(
				title: .localized("Download paused"),
				body: .localized("%@ will resume when you reopen the app", arguments: download.fileName),
				identifier: "pause_\(download.id)"
			)

			DispatchQueue.main.async {
				let activeDownloads = self.downloads.filter {
					($0.progress > 0 && $0.progress < 1.0) ||
					($0.unpackageProgress > 0 && $0.unpackageProgress < 1.0)
				}

				if self.downloadActivity != nil && !activeDownloads.isEmpty {
					self.forceNextProgressUpdate()
					self.updateLiveActivityWithPausedState(activeDownloads: activeDownloads)
				}
			}

			return
		}

		let cannotConnect = [
			NSURLErrorCannotFindHost,
			NSURLErrorCannotConnectToHost,
			NSURLErrorBadURL,
			NSURLErrorUnsupportedURL,
			NSURLErrorResourceUnavailable,
			NSURLErrorFileDoesNotExist,
			NSURLErrorNoPermissionsToReadFile
		].contains(nsError.code)

		fail(download, error: nsError, status: cannotConnect ? .localized("Download failed, cannot connect to server") : .localized("Download failed"))
	}

	private func fail(_ download: Download, error: Error, status: String) {
        download.releaseWork()
        FileLogger.log("transfer failed received=\(download.bytesDownloaded) expected=\(download.totalBytes) domain=\((error as NSError).domain) code=\((error as NSError).code)", category: "download")
        Task { @MainActor in ODSignPipeline.shared.downloadFailed(download.id, message: error.localizedDescription) }
		if isAppInBackground {
			sendCompletionNotification(for: download, status: status)
		} else {
			Toast.error(status)
		}

		download.isActive = false

		DispatchQueue.main.async {
			self.allActivityDownloads.removeValue(forKey: download.id)
			self.finishedDownloadingIDs.remove(download.id)

			if let index = self.getDownloadIndex(by: download.id) {
				self.downloads.remove(at: index)
			}
			self.record(download, error: error)

			let remainingActiveDownloads = self.downloads.filter {
				($0.progress > 0 && $0.progress < 1.0 && !$0.isPaused) ||
				($0.unpackageProgress > 0 && $0.unpackageProgress < 1.0)
			}

			if !remainingActiveDownloads.isEmpty && self.downloadActivity != nil {
				self.forceNextProgressUpdate()
				self.updateLiveActivity(activeDownloads: remainingActiveDownloads)
			} else {
				self.dismissLiveActivityImmediately()
			}
		}
	}
	
	func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) {
		DispatchQueue.main.async {
			self.backgroundCompletionHandler?()
			self.backgroundCompletionHandler = nil
		}
	}
}

// MARK: - UNUserNotificationCenterDelegate

extension DownloadManager: UNUserNotificationCenterDelegate {
	func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
		completionHandler([.banner, .sound, .badge])
	}
	
	func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
		completionHandler()
	}
}

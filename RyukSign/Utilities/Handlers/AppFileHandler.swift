//
//  IPAHandler.swift
//  RyukSign
//
//  Created by samara on 11.04.2025.
//

import Foundation
import Zip
import ZIPFoundation
import SwiftUI
import OSLog

final class AppFileHandler: NSObject, @unchecked Sendable {
    private let workLease = StorageWorkLease()
	private let _fileManager = FileManager.default
	private let _uuid = UUID().uuidString
	private let _uniqueWorkDir: URL
	var uniqueWorkDirPayload: URL?

    var importedArchiveURL: URL { _ipa }
	private var _ipa: URL
	/// Captured before `copy()` relocates `_ipa`, so errors name the file the user shared.
	private let _fileName: String
	private let _install: Bool
	private let _download: Download?
	private let _appDescription: String?
	private var _didAddToDatabase = false

	init(
		file ipa: URL,
		install: Bool = false,
		download: Download? = nil
	) {
		self._ipa = ipa
		self._fileName = ipa.lastPathComponent
		self._install = install
		self._download = download
		self._appDescription = download?.appDescription
		self._uniqueWorkDir = _fileManager.temporaryDirectory
			.appendingPathComponent("FeatherImport_\(_uuid)", isDirectory: true)

		super.init()
		Logger.misc.debug("Import initiated for: \(self._ipa.lastPathComponent) with ID: \(self._uuid)")
	}

	/// Builds a detailed, copyable error tagged with the failing step.
	private func _error(_ step: ImportError.Step, reason: String, underlying: Error? = nil) -> ImportError {
		ImportError(step, fileName: _fileName, id: _uuid, reason: reason, underlying: underlying)
	}

	func copy() async throws {
		do {
			try _fileManager.createDirectoryIfNeeded(at: _uniqueWorkDir)

			let destinationURL = _uniqueWorkDir.appendingPathComponent(_ipa.lastPathComponent)

			try _fileManager.removeFileIfNeeded(at: destinationURL)

			guard _fileManager.fileExists(atPath: _ipa.path) else {
				Logger.misc.error("[\(self._uuid)] Source file does not exist: \(self._ipa.path)")
				throw _error(.copy, reason: .localized("The source file no longer exists. It may have been moved or removed before the import finished."))
			}

			// Preflight storage: fail clearly instead of mid-write on a huge IPA.
			try _checkDiskSpace()

			try _fileManager.copyItem(at: _ipa, to: destinationURL)
			_ipa = destinationURL
			Logger.misc.info("[\(self._uuid)] File copied to: \(self._ipa.path)")
		} catch let error as ImportError {
			throw error
		} catch {
			Logger.misc.error("[\(self._uuid)] Copy failed: \(error.localizedDescription)")
			throw _error(.copy, reason: error.localizedDescription, underlying: error)
		}
	}

	/// Requires headroom beyond the archive size (IPA is written several times: temp copy →
	/// unzip → Unsigned). Best-effort: proceeds if size or capacity can't be read.
	private func _checkDiskSpace() throws {
		guard
			let fileSize = try? _ipa.resourceValues(forKeys: [.fileSizeKey]).fileSize,
			fileSize > 0,
			let available = _fileManager.availableImportantCapacity(at: _uniqueWorkDir)
		else {
			return
		}

		// Copy (~1x) + extracted payload (~1x) + safety margin.
		let required = Int64(fileSize) * 3
		guard available < required else { return }

		let needMB = required / 1_048_576
		let freeMB = available / 1_048_576
		Logger.misc.error("[\(self._uuid)] Insufficient space: need ~\(needMB)MB, have \(freeMB)MB")
		throw _error(
			.diskSpace,
			reason: .localized("Not enough free storage to import this app. About %lld MB is needed but only %lld MB is free. Free up space and try again.", arguments: needMB, freeMB)
		)
	}

	// Zip's extension set isn't thread safe; register once.
	static let registerZipExtensions: Void = {
		Zip.addCustomFileExtension("ipa")
		Zip.addCustomFileExtension("tipa")
	}()

    private func _loadImportIcon(_ archive: Archive) {
        guard let download = _download,
              let info = archive.first(where: { $0.path.split(separator: "/").count == 3 && $0.path.hasPrefix("Payload/") && $0.path.hasSuffix(".app/Info.plist") }),
              info.uncompressedSize <= 2_097_152 else { return }
        do {
            var data = Data()
            let crc = try archive.extract(info) { try download.importControl.checkpoint(); data.append($0) }
            guard crc == info.checksum,
                  let plist = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else { return }
            let icons = plist["CFBundleIcons"] as? [String: Any]
            let primary = icons?["CFBundlePrimaryIcon"] as? [String: Any]
            let name = (primary?["CFBundleIconFiles"] as? [String])?.last
                ?? (plist["CFBundleIconFiles"] as? [String])?.last ?? plist["CFBundleIconFile"] as? String
            guard let name else { return }
            let stem = (name as NSString).deletingPathExtension
            let prefix = String(info.path.dropLast("Info.plist".count))
            for suffix in ["@3x.png", "@2x.png", ".png", ""] {
                guard let entry = archive[prefix + stem + suffix], entry.type == .file, entry.uncompressedSize <= 8_388_608 else { continue }
                var imageData = Data()
                let checksum = try archive.extract(entry) { try download.importControl.checkpoint(); imageData.append($0) }
                if checksum == entry.checksum, let image = UIImage(data: imageData) {
                    DispatchQueue.main.async { download.appIcon = image }
                    return
                }
            }
        } catch { /* Preview is optional; normal extraction reports archive failures. */ }
    }

	func extract() async throws {
		_ = Self.registerZipExtensions

		let download = self._download

        do {
            // Wait for the extractor before its caller can remove the working directory.
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                DispatchQueue.global(qos: .utility).async {
                    do {
                        try SofuPackageIntegrity.validateIPA(at: self._ipa)
                        let gate = ProgressGate()
                        let archive = try Archive(url: self._ipa, accessMode: .read)
                        self._loadImportIcon(archive)
                        let total = max(1, archive.reduce(Int64(0)) { $0 + Int64($1.uncompressedSize) })
                        var completed: Int64 = 0
                        let started = Date()
                        for entry in archive {
                            try download?.importControl.checkpoint()
                            let target = self._uniqueWorkDir.appendingPathComponent(entry.path)
                            guard target.standardizedFileURL.path.hasPrefix(self._uniqueWorkDir.path + "/") else {
                                throw self._error(.extract, reason: "Unsafe archive path.")
                            }
                            let progress = Progress(totalUnitCount: Int64(entry.uncompressedSize))
                            let base = completed
                            let observation = progress.observe(\.completedUnitCount, options: [.new]) { tracker, _ in
                                do { try download?.importControl.checkpoint() }
                                catch { tracker.cancel() }
                                let fraction = Double(base + tracker.completedUnitCount) / Double(total)
                                if let download, gate.admit(fraction) {
                                    DispatchQueue.main.async { download.unpackageProgress = min(0.99, fraction) }
                                }
                            }
                            defer { observation.invalidate() }
                            if entry.type == .directory, self._fileManager.fileExists(atPath: target.path) { continue }
                            let crc = try archive.extract(entry, to: target, bufferSize: 256 * 1024, progress: progress)
                            guard crc == entry.checksum else { throw self._error(.extract, reason: "Archive checksum mismatch.") }
                            completed += Int64(entry.uncompressedSize)
                        }
                        try download?.importControl.checkpoint()
                        FileLogger.log("extracted bytes=\(completed) duration=\(Date().timeIntervalSince(started))s", category: "import")
                        self.uniqueWorkDirPayload = self._uniqueWorkDir.appendingPathComponent("Payload")
                        continuation.resume()
                    } catch { continuation.resume(throwing: error) }
                }
            }
		} catch let error as ImportError {
            DiagnosticLogManager.record(error, phase: "Extract", file: _ipa)
			throw error
		} catch {
            DiagnosticLogManager.record(error, phase: "Extract", file: _ipa)
			Logger.misc.error("[\(self._uuid)] Extract failed: \(error.localizedDescription)")
			throw _error(.extract, reason: .localized("The IPA could not be extracted. It may be corrupted, incomplete, or password-protected.\nUnderlying: %@", arguments: error.localizedDescription), underlying: error)
		}
	}

	func move() async throws {
        // Do not block MainActor if the user paused between extraction and move.
        let control = _download?.importControl
        try await Task.detached(priority: .utility) { try control?.checkpoint(commit: true) }.value
		guard let payloadURL = uniqueWorkDirPayload else {
			Logger.misc.error("[\(self._uuid)] Payload URL is nil")
			throw _error(.payload, reason: .localized("The Payload folder was missing after extraction. The IPA may be malformed."))
		}

		guard _fileManager.fileExists(atPath: payloadURL.path) else {
			Logger.misc.error("[\(self._uuid)] Payload does not exist at: \(payloadURL.path)")
			throw _error(.payload, reason: .localized("The Payload folder was not found on disk after extraction. The IPA may be malformed."))
		}

		do {
			let destinationURL = try await _directory()

			try _fileManager.createDirectoryIfNeeded(at: destinationURL.deletingLastPathComponent())

			try _fileManager.removeFileIfNeeded(at: destinationURL)

			try _fileManager.moveItem(at: payloadURL, to: destinationURL)
			Logger.misc.info("[\(self._uuid)] Moved Payload to: \(destinationURL.path)")

			try? _fileManager.removeItem(at: _uniqueWorkDir)
		} catch let error as ImportError {
			throw error
		} catch {
			Logger.misc.error("[\(self._uuid)] Move failed: \(error.localizedDescription)")
			throw _error(.move, reason: error.localizedDescription, underlying: error)
		}
	}

	@discardableResult
	func addToDatabase() async throws -> AppInfoPresentable {
		let app = try await _directory()

		guard let appUrl = _fileManager.getPath(in: app, for: "app") else {
			Logger.misc.error("[\(self._uuid)] Could not find .app in Payload")
			throw _error(.database, reason: .localized("Could not find the .app bundle inside the Payload folder."))
		}

		guard let bundle = Bundle(url: appUrl) else {
			Logger.misc.error("[\(self._uuid)] Could not create bundle from: \(appUrl.path)")
			throw _error(.database, reason: .localized("The app bundle could not be read. It may be corrupted or incomplete."))
		}

		try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
			// Guard against a double-resume (slow DB completion + timeout both firing → crash).
			let lock = NSLock()
			var didResume = false
			func finish(_ result: Result<Void, Error>) {
				lock.lock()
				defer { lock.unlock() }
				guard !didResume else { return }
				didResume = true
				continuation.resume(with: result)
			}

			let timeoutTask = DispatchWorkItem {
				Logger.misc.error("[\(self._uuid)] Database operation timed out")
				finish(.failure(self._error(.database, reason: .localized("Saving to the library timed out. The app database may be busy — please try again."))))
			}

			DispatchQueue.global().asyncAfter(deadline: .now() + 10, execute: timeoutTask)

			Storage.shared.addImported(
				uuid: _uuid,
				appName: bundle.name,
				appIdentifier: bundle.bundleIdentifier,
				appVersion: bundle.version,
				appIcon: bundle.iconFileName,
				appDescription: _appDescription
			) { error in
				timeoutTask.cancel()

				if let error = error {
					Logger.misc.error("[\(self._uuid)] Database add failed: \(error.localizedDescription)")
					finish(.failure(self._error(.database, reason: error.localizedDescription, underlying: error)))
				} else {
					Logger.misc.info("[\(self._uuid)] Added to database")
					AppOrigins.shared.set(self._download?.origin, for: self._uuid)
					finish(.success(()))
				}
			}
		}

		_didAddToDatabase = true

		// The library row has to be read on the context's own queue.
		guard let imported = await MainActor.run(body: { Storage.shared.app(withUuid: _uuid) }) else {
			throw _error(.database, reason: .localized("The app was saved but could not be read back from the library."))
		}

		return imported
	}

	private func _directory() async throws -> URL {
		// Documents/Feather/Unsigned/\(UUID)
		_fileManager.unsigned(_uuid)
	}

	func clean() async throws {
		try _fileManager.removeFileIfNeeded(at: _uniqueWorkDir)
		// A moved-but-unregistered payload is unreachable from the library, so it would leak forever.
		if !_didAddToDatabase {
			try? _fileManager.removeFileIfNeeded(at: _fileManager.unsigned(_uuid))
		}
	}
}

/// Copyable error naming which import step failed; `errorDescription` is the support-friendly
/// text shown to the user, with a reference id to correlate with on-device logs.
struct ImportError: LocalizedError {
	enum Step: String {
		case copy      = "Copying file"
		case diskSpace = "Checking storage"
		case extract   = "Extracting IPA"
		case payload   = "Reading Payload"
		case move      = "Saving app files"
		case database  = "Adding to library"
	}

	let step: Step
	let fileName: String
	let id: String
	let reason: String
	/// Underlying system error, surfaced as domain/code for support.
	let underlying: NSError?

	init(_ step: Step, fileName: String, id: String, reason: String, underlying: Error? = nil) {
		self.step = step
		self.fileName = fileName
		self.id = id
		self.reason = reason
		self.underlying = underlying as NSError?
	}

	var errorDescription: String? {
		var lines: [String] = [
			reason,
			"",
			.localized("File: %@", arguments: fileName),
			.localized("Step: %@", arguments: String.localized(step.rawValue)),
		]
		if let underlying = underlying {
			lines.append(.localized("Detail: %@ (%lld)", arguments: underlying.domain, underlying.code))
		}
		lines.append(.localized("Ref: %@", arguments: id))
		return lines.joined(separator: "\n")
	}
}

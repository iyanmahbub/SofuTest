//
//  ArchiveHandler.swift
//  RyukSign
//
//  Created by samara on 22.04.2025.
//

import Foundation
import UIKit.UIApplication
import Zip
import SwiftUI
import IDeviceSwift

final class ArchiveHandler: NSObject {
	let viewModel: InstallerStatusViewModel

	private let _fileManager = FileManager.default
	private let _uuid = UUID().uuidString
	private var _payloadUrl: URL?

	private var _app: AppInfoPresentable
	private let _uniqueWorkDir: URL
	private var backgroundTaskManager: BackgroundTaskManager?
	
	init(app: AppInfoPresentable, viewModel: InstallerStatusViewModel) {
		self.viewModel = viewModel
		self._app = app
		self._uniqueWorkDir = _fileManager.temporaryDirectory
			.appendingPathComponent("FeatherInstall_\(_uuid)", isDirectory: true)
		
		super.init()
	}
	
	func move() async throws {
		guard let appUrl = Storage.shared.getAppDirectory(for: _app) else {
			throw SigningFileHandlerError.appNotFound
		}
		
		let payloadUrl = _uniqueWorkDir.appendingPathComponent("Payload")
		let movedAppURL = payloadUrl.appendingPathComponent(appUrl.lastPathComponent)

		try _fileManager.createDirectoryIfNeeded(at: payloadUrl)
		
		try _fileManager.copyItem(at: appUrl, to: movedAppURL)
		_payloadUrl = payloadUrl
	}
	
	// Installs go over localhost, so compressing them only costs time.
	func archive(forExport: Bool = false) async throws -> URL {
		let compression = forExport ? Self.compressionLevel : .NoCompression

		// Keep archiving alive in the background.
		await MainActor.run {
			if self.backgroundTaskManager == nil {
				self.backgroundTaskManager = BackgroundTaskManager(
					taskName: "ArchiveHandler",
					expirationTitle: .localized("Archiving continuing"),
					expirationBody: .localized("The archiving will continue when you reopen the app")
				)
				self.backgroundTaskManager?.start()
			}
		}

		return try await Task.detached(priority: .userInitiated) { [self] in
			defer {
				Task { @MainActor in
					self.backgroundTaskManager?.stop()
					self.backgroundTaskManager = nil
				}
			}

			guard let payloadUrl = self._payloadUrl else {
				throw SigningFileHandlerError.appNotFound
			}

			let ipaUrl = self._uniqueWorkDir.appendingPathComponent("Archive.ipa")
			let gate = ProgressGate()

			try AppArchiver.zip(
				payload: payloadUrl,
				to: ipaUrl,
				compression: compression,
				progress: { progress in
					guard gate.admit(progress) else { return }
					Task { @MainActor in
						self.viewModel.packageProgress = progress
					}
				})

			return ipaUrl
		}.value
	}
	
	func moveToArchive(_ package: URL, shouldOpen: Bool = false) async throws -> URL? {
        let destination = try Self.storeExport(package, in: _fileManager.archives, name: _app.name, version: _app.version)
        if shouldOpen {
            await MainActor.run {
                if let url = FileManager.default.archives.toSharedDocumentsURL() { UIApplication.open(url) }
            }
        }
        return destination
    }

    // Adapted from KorSign's GPL-3.0 export naming and collision handling.
    static func storeExport(_ package: URL, in directory: URL, name: String?, version: String?) throws -> URL {
        let manager = FileManager.default
        try manager.createDirectory(at: directory, withIntermediateDirectories: true)
        let stem = exportStem(name: name, version: version)
        var number = 1
        while true {
            let suffix = number == 1 ? "" : " (\(number))"
            let destination = directory.appendingPathComponent("\(stem)\(suffix).ipa")
            do { try manager.moveItem(at: package, to: destination) }
            catch let error as NSError where error.domain == NSCocoaErrorDomain && error.code == NSFileWriteFileExistsError {
                number += 1
                continue
            }
            return destination
        }
    }

    static func exportStem(name: String?, version: String?) -> String {
        let parts = [name, version].compactMap { value -> String? in
            guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
            return value
        }
        let unsafe = CharacterSet.controlCharacters.union(CharacterSet(charactersIn: "/\\:*?\"<>|"))
        var stem = ""
        for character in parts.joined(separator: " ") {
            let text = character.unicodeScalars.contains(where: unsafe.contains) ? "_" : String(character)
            guard (stem + text).decomposedStringWithCanonicalMapping.utf8.count <= 180 else { break }
            stem += text
        }
        stem = stem.trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        return stem.isEmpty ? "App" : stem
    }

	func cleanup() {
		let workDir = _uniqueWorkDir
		DispatchQueue.global(qos: .utility).async {
			try? FileManager.default.removeItem(at: workDir)
		}
	}

	static let compressionKey = "Feather.compressionLevel"

	static var compressionLevel: ZipCompression {
		let raw = UserDefaults.standard.object(forKey: compressionKey) as? Int
		return raw.flatMap(ZipCompression.init(rawValue:)) ?? .DefaultCompression
	}
}

// MARK: - Coalescing
/// Zip reports once per entry and an app bundle holds thousands of them; hopping to the main
/// actor for every one of them stalls SwiftUI for the whole archive.
final class ProgressGate {
	private let _lock = NSLock()
	private var _last = -1.0
	private let _step: Double

	init(step: Double = 0.01) {
		self._step = step
	}

	func admit(_ value: Double) -> Bool {
		_lock.lock()
		defer { _lock.unlock() }
		guard value >= 1 || value - _last >= _step else { return false }
		_last = value
		return true
	}
}

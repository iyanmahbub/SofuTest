import AVKit
import SwiftUI

@MainActor
final class PairingPiPController: NSObject, ObservableObject, AVPictureInPictureControllerDelegate {
    static let shared = PairingPiPController()
    @Published private(set) var message: String?
    let player = AVQueuePlayer()
    private var looper: AVPlayerLooper?
    private var controller: AVPictureInPictureController?
    private var observation: NSKeyValueObservation?
    private var movie: URL?
    private var attempt = UUID()
    private var wantsFloating = false
    private var priorAudio: (AVAudioSession.Category, AVAudioSession.Mode, AVAudioSession.CategoryOptions)?

    private override init() {
        super.init()
        let directory = FileManager.default.temporaryDirectory
        for url in (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
            where url.lastPathComponent.hasPrefix("pairing-") && url.pathExtension == "mp4" {
            try? FileManager.default.removeItem(at: url)
        }
    }

    func attach(_ layer: AVPlayerLayer) {
        guard AVPictureInPictureController.isPictureInPictureSupported() else {
            message = "Floating video is unavailable. Use the Live Activity or pairing notification."
            return
        }
        if controller != nil { return }
        controller = AVPictureInPictureController(playerLayer: layer)
        controller?.delegate = self
        controller?.canStartPictureInPictureAutomaticallyFromInline = true
        observation = controller?.observe(\.isPictureInPicturePossible, options: [.new]) { [weak self] _, _ in
            Task { @MainActor in self?.startIfReady() }
        }
        startIfReady()
    }

    func show(code: String) {
        guard Self.isValid(code) else { return }
        guard AVPictureInPictureController.isPictureInPictureSupported() else {
            message = "Floating video is unavailable. Use the Live Activity or pairing notification."
            return
        }
        let token = UUID()
        attempt = token
        wantsFloating = true
        message = "Preparing floating pairing code…"
        Task {
            var preparedURL: URL?
            do {
                let url = try await makeMovie(code: code)
                preparedURL = url
                guard attempt == token else { try? FileManager.default.removeItem(at: url); return }
                let session = AVAudioSession.sharedInstance()
                if priorAudio == nil { priorAudio = (session.category, session.mode, session.categoryOptions) }
                try session.setCategory(.playback, mode: .moviePlayback, options: [.mixWithOthers])
                try session.setActive(true)
                looper = nil
                player.removeAllItems()
                if let movie { try? FileManager.default.removeItem(at: movie) }
                movie = url
                looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
                player.isMuted = true
                player.play()
                message = nil
                startIfReady()
            } catch {
                guard attempt == token else { return }
                if let preparedURL { try? FileManager.default.removeItem(at: preparedURL) }
                stop()
                message = "Floating video could not start. The Live Activity and pairing notification remain available."
            }
        }
    }

    func start() { wantsFloating = true; startIfReady() }
    private func startIfReady() {
        guard wantsFloating, let controller, controller.isPictureInPicturePossible, !controller.isPictureInPictureActive else { return }
        controller.startPictureInPicture()
    }

    func stop() {
        attempt = UUID()
        wantsFloating = false
        controller?.stopPictureInPicture()
        observation = nil
        controller = nil
        player.pause()
        looper = nil
        player.removeAllItems()
        if let movie { try? FileManager.default.removeItem(at: movie) }
        movie = nil
        if let priorAudio {
            let session = AVAudioSession.sharedInstance()
            try? session.setActive(false, options: .notifyOthersOnDeactivation)
            try? session.setCategory(priorAudio.0, mode: priorAudio.1, options: priorAudio.2)
        }
        priorAudio = nil
        message = nil
    }

    nonisolated static func isValid(_ code: String) -> Bool {
        code.count == 6 && code.allSatisfy { $0.isASCII && $0.isNumber }
    }

    private func makeMovie(code: String) async throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("pairing-\(UUID().uuidString).mp4")
        var complete = false
        let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
        defer { if !complete { writer.cancelWriting(); try? FileManager.default.removeItem(at: url) } }
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 640, AVVideoHeightKey: 360
        ])
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
            kCVPixelBufferWidthKey as String: 640, kCVPixelBufferHeightKey as String: 360,
            kCVPixelBufferCGImageCompatibilityKey as String: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
        ])
        guard writer.canAdd(input) else { throw URLError(.cannotCreateFile) }
        writer.add(input)
        guard writer.startWriting() else { throw writer.error ?? URLError(.cannotWriteToFile) }
        writer.startSession(atSourceTime: .zero)
        let image = UIGraphicsImageRenderer(size: CGSize(width: 640, height: 360)).image { context in
            UIColor.black.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 640, height: 360))
            let centered = NSMutableParagraphStyle()
            centered.alignment = .center
            ("SufoStore · Pairing Code" as NSString).draw(in: CGRect(x: 20, y: 55, width: 600, height: 45), withAttributes: [
                .font: UIFont.systemFont(ofSize: 28, weight: .medium), .foregroundColor: UIColor.white, .paragraphStyle: centered
            ])
            (code as NSString).draw(in: CGRect(x: 10, y: 135, width: 620, height: 120), withAttributes: [
                .font: UIFont.monospacedDigitSystemFont(ofSize: 96, weight: .bold), .foregroundColor: UIColor.white, .paragraphStyle: centered
            ])
        }
        for index in 0..<2 {
            var retries = 0
            while !input.isReadyForMoreMediaData && writer.status == .writing && retries < 100 {
                try await Task.sleep(for: .milliseconds(20)); retries += 1
            }
            guard input.isReadyForMoreMediaData, let pool = adaptor.pixelBufferPool else { throw URLError(.cannotWriteToFile) }
            var buffer: CVPixelBuffer?
            guard CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer) == kCVReturnSuccess, let buffer else { throw URLError(.cannotCreateFile) }
            CVPixelBufferLockBaseAddress(buffer, [])
            guard let context = CGContext(data: CVPixelBufferGetBaseAddress(buffer), width: 640, height: 360,
                bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(buffer), space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue), let cgImage = image.cgImage else {
                CVPixelBufferUnlockBaseAddress(buffer, [])
                throw URLError(.cannotCreateFile)
            }
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: 640, height: 360))
            CVPixelBufferUnlockBaseAddress(buffer, [])
            guard adaptor.append(buffer, withPresentationTime: CMTime(value: Int64(index), timescale: 1)) else {
                throw writer.error ?? URLError(.cannotWriteToFile)
            }
        }
        writer.endSession(atSourceTime: CMTime(value: 2, timescale: 1))
        input.markAsFinished()
        await writer.finishWriting()
        guard writer.status == .completed else { throw writer.error ?? URLError(.cannotWriteToFile) }
        try? FileManager.default.setAttributes([.protectionKey: FileProtectionType.complete], ofItemAtPath: url.path)
        complete = true
        return url
    }

    nonisolated func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, failedToStartPictureInPictureWithError error: Error) {
        Task { @MainActor in
            self.wantsFloating = false
            self.message = "Floating video is unavailable. Use the Live Activity or pairing notification."
        }
    }
    nonisolated func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        Task { @MainActor in self.wantsFloating = false }
    }
}

struct PairingPiPPreview: UIViewRepresentable {
    final class PlayerView: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
    }
    func makeUIView(context: Context) -> PlayerView {
        let view = PlayerView()
        if let layer = view.layer as? AVPlayerLayer {
            layer.player = PairingPiPController.shared.player
            layer.videoGravity = .resizeAspect
            PairingPiPController.shared.attach(layer)
        }
        return view
    }
    func updateUIView(_ uiView: PlayerView, context: Context) {}
}

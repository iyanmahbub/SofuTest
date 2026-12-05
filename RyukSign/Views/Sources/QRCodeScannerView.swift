//
//  QRCodeScannerView.swift
//  RyukSign
//
//  AVFoundation QR code scanner for AltStore/ESign repository URLs
//  inspired by Odysseus (mirazbakis/Odysseus).
//

import SwiftUI
import AVFoundation

struct QRCodeScannerView: UIViewControllerRepresentable {
	let onScan: (String) -> Void
	@Environment(\.dismiss) private var dismiss

	func makeCoordinator() -> Coordinator {
		Coordinator(onScan: onScan, dismiss: dismiss)
	}

	func makeUIViewController(context: Context) -> UIViewController {
		let controller = UIViewController()
		let session = AVCaptureSession()

		guard let device = AVCaptureDevice.default(for: .video),
			  let input = try? AVCaptureDeviceInput(device: device),
			  session.canAddInput(input) else {
			return controller
		}

		session.addInput(input)
		let output = AVCaptureMetadataOutput()
		if session.canAddOutput(output) {
			session.addOutput(output)
			output.setMetadataObjectsDelegate(context.coordinator, queue: .main)
			output.metadataObjectTypes = [.qr]
		}

		let previewLayer = AVCaptureVideoPreviewLayer(session: session)
		previewLayer.frame = controller.view.bounds
		previewLayer.videoGravity = .resizeAspectFill
		controller.view.layer.addSublayer(previewLayer)

		context.coordinator.session = session
		DispatchQueue.global(qos: .userInitiated).async {
			session.startRunning()
		}
		return controller
	}

	func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}

	final class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
		let onScan: (String) -> Void
		let dismiss: DismissAction
		var session: AVCaptureSession?
		private var didScan = false

		init(onScan: @escaping (String) -> Void, dismiss: DismissAction) {
			self.onScan = onScan
			self.dismiss = dismiss
		}

		func metadataOutput(
			_ output: AVCaptureMetadataOutput,
			didOutput metadataObjects: [AVMetadataObject],
			from connection: AVCaptureConnection
		) {
			guard !didScan,
				  let obj = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
				  let value = obj.stringValue else { return }
			didScan = true
			session?.stopRunning()
			onScan(value)
			dismiss()
		}
	}
}

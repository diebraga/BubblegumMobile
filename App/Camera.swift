import AVFoundation
import CoreImage
import Vision
import SwiftUI

// Session configuration and frame processing run serially off the UI thread.
final class Camera: NSObject, @unchecked Sendable, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    private let queue = DispatchQueue(label: "preview")
    private let session = AVCaptureSession()
    private let context = CIContext(options: [.cacheIntermediates: false])
    private let request = VNGeneratePersonSegmentationRequest()
    private var cutout = false
    // UI state and generation are main-thread only. All capture state belongs to queue.
    @Published var enabled = false
    private var generation = 0
    private var activeID = 0
    @Published private(set) var image: CGImage?
    @Published var error: String?
    @Published var fallback = false

    @MainActor func update(enabled: Bool, transparent: Bool) {
        generation += 1
        let token = generation
        image = nil
        fallback = false
        queue.async {
            self.activeID = token
            self.cutout = transparent
            if !enabled && self.session.isRunning { self.session.stopRunning() }
        }
        guard enabled else { return }
        Task {
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            guard generation == token else { return }
            guard granted else {
                error = "Allow camera access in Settings to use the preview."
                return
            }
            queue.async {
                guard self.activeID == token else { return }
                if self.session.inputs.isEmpty && !self.configure() {
                    self.fail(token)
                    return
                }
                if !self.session.isRunning { self.session.startRunning() }
                if !self.session.isRunning { self.fail(token) }
            }
        }
    }

    private func fail(_ token: Int) {
        DispatchQueue.main.async {
            if self.generation == token { self.error = "Front camera unavailable. Try again on an iPhone." }
        }
    }

    private func configure() -> Bool {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let input = try? AVCaptureDeviceInput(device: device) else { return false }
        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: queue)
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        if session.canSetSessionPreset(.vga640x480) { session.sessionPreset = .vga640x480 }
        guard session.canAddInput(input) else { return false }
        session.addInput(input)
        guard session.canAddOutput(output) else { session.removeInput(input); return false }
        session.addOutput(output)
        if let connection = output.connection(with: .video) {
            // Use the front sensor’s native orientation for our portrait-only frame stream.
            let rotation = AVCaptureDevice.RotationCoordinator(device: device, previewLayer: nil)
            let angle = rotation.videoRotationAngleForHorizonLevelCapture
            if connection.isVideoRotationAngleSupported(angle) { connection.videoRotationAngle = angle }
            if connection.isVideoMirroringSupported {
                connection.automaticallyAdjustsVideoMirroring = false
                connection.isVideoMirrored = true
            }
        }
        request.qualityLevel = .fast
        request.outputPixelFormat = kCVPixelFormatType_OneComponent8
        return true
    }

    private func segmented(_ source: CIImage, buffer: CVPixelBuffer) -> CIImage? {
        do { try VNImageRequestHandler(cvPixelBuffer: buffer).perform([request]) }
        catch { return nil }
        guard let result = request.results?.first else { return nil }
        let mask = CIImage(cvPixelBuffer: result.pixelBuffer)
        let bounds = source.extent
        let scaled = mask.transformed(by: CGAffineTransform(scaleX: bounds.width / mask.extent.width,
                                                          y: bounds.height / mask.extent.height))
        return source.applyingFilter("CIBlendWithMask", parameters: [
            kCIInputBackgroundImageKey: CIImage(color: .clear).cropped(to: bounds),
            kCIInputMaskImageKey: scaled
        ])
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sample: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard let buffer = CMSampleBufferGetImageBuffer(sample) else { return }
        let source = CIImage(cvPixelBuffer: buffer)
        let masked = cutout ? segmented(source, buffer: buffer) : nil
        let token = activeID
        let failed = cutout && masked == nil
        guard let frame = context.createCGImage(masked ?? source, from: source.extent) else { return }
        DispatchQueue.main.async {
            guard self.generation == token else { return }
            self.image = frame
            if self.fallback != failed { self.fallback = failed }
        }
    }
}

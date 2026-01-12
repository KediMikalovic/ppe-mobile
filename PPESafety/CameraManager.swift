import AVFoundation
import SwiftUI
import Combine

class CameraManager: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate {
    @Published var pixelBuffer: CVPixelBuffer?
    
    let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "camera.queue")
    
    override init() {
        super.init()
        setupSession()
    }
    
    func setupSession() {
        session.sessionPreset = .vga640x480 // Close-ish aspect ratio, will resize later
        
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else { return }
        
        do {
            let input = try AVCaptureDeviceInput(device: device)
            if session.canAddInput(input) {
                session.addInput(input)
            }
            
            let output = AVCaptureVideoDataOutput()
            output.setSampleBufferDelegate(self, queue: queue)
            output.alwaysDiscardsLateVideoFrames = true
            output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
            
            if session.canAddOutput(output) {
                session.addOutput(output)
                // Fix orientation connection
                if let connection = output.connection(with: .video) {
                    connection.videoOrientation = .portrait
                }
            }
            
            DispatchQueue.global().async {
                self.session.startRunning()
            }
        } catch {
            print("Camera setup error: \(error)")
        }
    }
    
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        DispatchQueue.main.async {
            self.pixelBuffer = buffer
        }
    }
}

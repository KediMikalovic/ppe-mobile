import SwiftUI
import Combine

class SafetyViewModel: ObservableObject {
    @Published var detections: [Detection] = []
    @Published var cameraManager = CameraManager()
    
    private let tfliteHandler = TFLiteHandler()
    private var cancellables = Set<AnyCancellable>()
    private var isProcessing = false
    private let processingQueue = DispatchQueue(label: "inference.queue", qos: .userInteractive)
    
    init() {
        cameraManager.$pixelBuffer
            .compactMap { $0 }
            .sink { [weak self] buffer in
                self?.processFrame(buffer)
            }
            .store(in: &cancellables)
    }
    
    private func processFrame(_ buffer: CVPixelBuffer) {
        guard !isProcessing else { return }
        isProcessing = true
        
        processingQueue.async { [weak self] in
            guard let self = self else { return }
            
            // 1. Preprocess
            guard let inputData = ImageUtils.pixelBufferToFloat32Data(pixelBuffer: buffer) else {
                self.isProcessing = false
                return
            }
            
            // 2. Inference
            let results = self.tfliteHandler.runModel(on: inputData)
            
            // 3. Update UI
            DispatchQueue.main.async {
                self.detections = results
                self.isProcessing = false
            }
        }
    }
}

import Foundation
import TensorFlowLite
import CoreGraphics
import Combine


class TFLiteHandler: ObservableObject {
    private var interpreter: Interpreter?
    private let labels = ["Helmet", "Vest", "Head", "Person"]
    
    // Model Config
    private let inputWidth = 320
    private let inputHeight = 320
    private let outputChannels = 8 // cx, cy, w, h, 4 classes
    private let outputAnchors = 2100
    
    // Thresholds
    private let confidenceThreshold: Float = 0.45
    private let iouThreshold: Float = 0.5
    
    init() {
        loadModel()
    }
    
    private func loadModel() {
        guard let modelPath = Bundle.main.path(forResource: "model", ofType: "tflite") else {
            print("Failed to load model file.")
            return
        }
        
        do {
            interpreter = try Interpreter(modelPath: modelPath)
            try interpreter?.allocateTensors()
            print("Model loaded successfully.")
        } catch {
            print("Error creating interpreter: \(error)")
        }
    }
    
    func runModel(on data: Data) -> [Detection] {
        guard let interpreter = interpreter else { return [] }
        
        do {
            try interpreter.copy(data, toInputAt: 0)
            try interpreter.invoke()
            
            let outputTensor = try interpreter.output(at: 0)
            let outputData = outputTensor.data
            
            return processOutput(data: outputData)
            
        } catch {
            print("Inference error: \(error)")
            return []
        }
    }
    
    private func processOutput(data: Data) -> [Detection] {
        // Output shape: [1, 8, 2100] -> flattened
        // Format of 8 channels: [cx, cy, w, h, score0, score1, score2, score3]
        
        let floatArray = data.withUnsafeBytes {
            Array($0.bindMemory(to: Float.self))
        }
        
        var detections: [Detection] = []
        
        // Iterate over 2100 anchors
        for i in 0..<outputAnchors {
            // Calculate indices in flattened array for [1, 8, 2100]
            // Access (channel, anchor_index) -> flat_index = channel * 2100 + anchor_index
            
            let cxIndex = 0 * outputAnchors + i
            let cyIndex = 1 * outputAnchors + i
            let wIndex  = 2 * outputAnchors + i
            let hIndex  = 3 * outputAnchors + i
            
            let cx = floatArray[cxIndex]
            let cy = floatArray[cyIndex]
            let w  = floatArray[wIndex]
            let h  = floatArray[hIndex]
            
            // Find best class score
            var maxScore: Float = 0.0
            var bestClass = -1
            
            for c in 0..<4 {
                let scoreIndex = (4 + c) * outputAnchors + i
                let score = floatArray[scoreIndex]
                if score > maxScore {
                    maxScore = score
                    bestClass = c
                }
            }
            
            if maxScore > confidenceThreshold {
                // Convert center format to xymin, xymax
                // Note: The coordinates are normalized [0, 1] usually? Or dependent on input size?
                // YOLOv8 usually outputs coordinates relative to input size (320)
                // Let's assume normalized for drawing, or we normalize them now.
                // Actually YOLOv8 usually outputs ABSOLUTE pixels (0..320).
                
                let x = (cx - w/2) / Float(inputWidth)
                let y = (cy - h/2) / Float(inputHeight)
                let width = w / Float(inputWidth)
                let height = h / Float(inputHeight)
                
                let rect = CGRect(x: CGFloat(x), y: CGFloat(y), width: CGFloat(width), height: CGFloat(height))
                
                detections.append(Detection(classIndex: bestClass, score: maxScore, boundingBox: rect, label: labels[bestClass]))
            }
        }
        
        return performNMS(detections: detections)
    }
    
    private func performNMS(detections: [Detection]) -> [Detection] {
        let sorted = detections.sorted { $0.score > $1.score }
        var result: [Detection] = []
        
        var active = [Bool](repeating: true, count: sorted.count)
        
        for i in 0..<sorted.count {
            if !active[i] { continue }
            
            let a = sorted[i]
            result.append(a)
            
            for j in (i+1)..<sorted.count {
                if !active[j] { continue }
                
                let b = sorted[j]
                let iou = calculateIoU(a.boundingBox, b.boundingBox)
                if iou > iouThreshold {
                    active[j] = false
                }
            }
        }
        
        return result
    }
    
    private func calculateIoU(_ rect1: CGRect, _ rect2: CGRect) -> Float {
        let intersection = rect1.intersection(rect2)
        if intersection.isNull { return 0.0 }
        
        let unionArea = rect1.width * rect1.height + rect2.width * rect2.height - intersection.width * intersection.height
        if unionArea <= 0 { return 0.0 }
        
        return Float(intersection.width * intersection.height / unionArea)
    }
}

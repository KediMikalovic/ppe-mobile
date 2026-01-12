import UIKit
import CoreVideo
import Accelerate

class ImageUtils {
    
    /// Resizes a CVPixelBuffer to the target size (320x320) and returns a normalized Float32 Data array
    static func pixelBufferToFloat32Data(pixelBuffer: CVPixelBuffer, size: Int = 320) -> Data? {
        // 1. Resize CVPixelBuffer
        guard let resizedBuffer = resizePixelBuffer(pixelBuffer, width: size, height: size) else {
            return nil
        }
        
        // 2. Lock base address
        CVPixelBufferLockBaseAddress(resizedBuffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(resizedBuffer, .readOnly) }
        
        guard let baseAddress = CVPixelBufferGetBaseAddress(resizedBuffer) else { return nil }
        
        // Assume BGRA or ARGB format (4 bytes per pixel)
        // We need to convert to RGB Float32 normalized [0..1]
        
        let width = CVPixelBufferGetWidth(resizedBuffer)
        let height = CVPixelBufferGetHeight(resizedBuffer)
        let bytesPerRow = CVPixelBufferGetBytesPerRow(resizedBuffer)
        
        var floatData = Data(count: width * height * 3 * MemoryLayout<Float>.size)
        
        floatData.withUnsafeMutableBytes { ptr in
            guard let floatPtr = ptr.bindMemory(to: Float.self).baseAddress else { return }
            
            let bufferPtr = baseAddress.assumingMemoryBound(to: UInt8.self)
            
            var pixelIndex = 0
            for y in 0..<height {
                let rowPtr = bufferPtr.advanced(by: y * bytesPerRow)
                for x in 0..<width {
                    let offset = x * 4 // 4 bytes per pixel (BGRA)
                    
                    // BGRA layout usually on iOS
                    let b = Float(rowPtr[offset])
                    let g = Float(rowPtr[offset + 1])
                    let r = Float(rowPtr[offset + 2])
                    
                    // Normalize to [0...1]
                    floatPtr[pixelIndex] = r / 255.0
                    floatPtr[pixelIndex + 1] = g / 255.0
                    floatPtr[pixelIndex + 2] = b / 255.0
                    
                    pixelIndex += 3
                }
            }
        }
        
        return floatData
    }
    
    static func resizePixelBuffer(_ pixelBuffer: CVPixelBuffer, width: Int, height: Int) -> CVPixelBuffer? {
        var ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext(options: nil)
        
        let scaleX = CGFloat(width) / CGFloat(CVPixelBufferGetWidth(pixelBuffer))
        let scaleY = CGFloat(height) / CGFloat(CVPixelBufferGetHeight(pixelBuffer))
        
        ciImage = ciImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
        
        var newPixelBuffer: CVPixelBuffer?
        let status = CVPixelBufferCreate(nil, width, height,
                                         kCVPixelFormatType_32BGRA,
                                         nil,
                                         &newPixelBuffer)
        
        guard status == kCVReturnSuccess, let buffer = newPixelBuffer else {
            return nil
        }
        
        context.render(ciImage, to: buffer)
        return buffer
    }
}

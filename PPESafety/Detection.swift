import Foundation
import CoreGraphics

struct Detection {
    let id: UUID = UUID()
    let classIndex: Int
    let score: Float
    let boundingBox: CGRect
    let label: String
}

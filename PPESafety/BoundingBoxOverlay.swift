import SwiftUI

struct BoundingBoxOverlay: View {
    var detections: [Detection]
    
    var body: some View {
        GeometryReader { geometry in
            ForEach(detections, id: \.id) { detection in
                let rect = detection.boundingBox
                
                // Convert normalized coordinates to screen/view coordinates
                let x = rect.minX * geometry.size.width
                let y = rect.minY * geometry.size.height
                let w = rect.width * geometry.size.width
                let h = rect.height * geometry.size.height
                
                ZStack(alignment: .topLeading) {
                    // Box
                    Rectangle()
                        .path(in: CGRect(x: x, y: y, width: w, height: h))
                        .stroke(colorForClass(detection.classIndex), lineWidth: 3)
                    
                    // Label Background and Text
                    Text("\(detection.label) \(Int(detection.score * 100))%")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .padding(4)
                        .background(colorForClass(detection.classIndex))
                        .cornerRadius(4)
                        .offset(x: x, y: y - 24) // Position above the box
                }
            }
        }
    }
    
    func colorForClass(_ index: Int) -> Color {
        switch index {
        case 0: return .green  // Helmet
        case 1: return .orange // Vest
        case 2: return .red    // Head (Violation if no helmet)
        case 3: return .blue   // Person
        default: return .white
        }
    }
}

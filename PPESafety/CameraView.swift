import SwiftUI

struct CameraView: View {
    @StateObject private var viewModel = SafetyViewModel()
    @EnvironmentObject var authManager: AuthenticationManager
    
    var body: some View {
        ZStack {
            // Camera Feed
            CameraPreview(cameraManager: viewModel.cameraManager)
                .edgesIgnoringSafeArea(.all)
            
            // Detections Overlay
            BoundingBoxOverlay(detections: viewModel.detections)
                .animation(.easeInOut, value: viewModel.detections.count)
            
            // UI Controls
            VStack {
                // Top Bar
                HStack {
                    VStack(alignment: .leading) {
                        Text("Live Analysis")
                            .font(.headline)
                            .foregroundColor(.green)
                        Text("Job Site A")
                            .font(.caption)
                            .foregroundColor(.white)
                    }
                    .padding(10)
                    .background(.ultraThinMaterial)
                    .cornerRadius(10)
                    
                    Spacer()
                    
                    Button(action: {
                        authManager.logout()
                    }) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(.white)
                            .padding(10)
                            .background(Color.red.opacity(0.8))
                            .clipShape(Circle())
                    }
                }
                .padding(.top, 50)
                .padding(.horizontal)
                
                Spacer()
                
                // Bottom Bar
                VStack(spacing: 15) {
                    if !viewModel.detections.isEmpty {
                        Text("\(viewModel.detections.count) Objects Detected")
                            .font(.headline)
                            .foregroundColor(.black)
                    } else {
                        Text("Scanning...")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.thinMaterial)
                .cornerRadius(20)
                .padding()
            }
        }
    }
}

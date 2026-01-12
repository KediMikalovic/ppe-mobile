//
//  PPESafetyApp.swift
//  PPESafety
//
//  Created by Murat Polat on 12.01.2026.
//

import SwiftUI

@main
struct PPESafetyApp: App {
    @StateObject var authManager = AuthenticationManager()
    
    var body: some Scene {
        WindowGroup {
            if authManager.isAuthenticated {
                CameraView()
                    .environmentObject(authManager)
            } else {
                LoginView(authManager: authManager)
            }
        }
    }
}

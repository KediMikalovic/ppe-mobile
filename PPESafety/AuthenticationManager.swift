import Foundation
import Combine

class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var currentUser: User?
    
    // Change this to your machine's IP if running on device
    // Simulator uses localhost, but physical device needs valid network IP
    // For iOS Simulator: "http://localhost:3000"
    // For Physical Device: "http://192.168.1.136:3000"
    private let baseURL = "http://192.168.1.136:3000/api/auth"
    
    struct User: Codable {
        let id: String
        let name: String
        let email: String
        let role: String
    }
    
    struct AuthResponse: Codable {
        let token: String
        let user: User
    }
    
    func login(email: String, password: String) {
        isLoading = true
        errorMessage = nil
        
        guard let url = URL(string: "\(baseURL)/login") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: String] = ["email": email, "password": password]
        request.httpBody = try? JSONEncoder().encode(body)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = "Network error: \(error.localizedDescription)"
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    self?.errorMessage = "Invalid response"
                    return
                }
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    self?.errorMessage = "Login failed. Check credentials."
                    return
                }
                
                guard let data = data else { return }
                
                do {
                    let decoded = try JSONDecoder().decode(AuthResponse.self, from: data)
                    self?.currentUser = decoded.user
                    self?.isAuthenticated = true
                    print("Logged in as: \(decoded.user.name)")
                } catch {
                    self?.errorMessage = "Decoding error: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
    
    func register(name: String, email: String, password: String) {
        isLoading = true
        errorMessage = nil
        
        guard let url = URL(string: "\(baseURL)/register") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: String] = ["name": name, "email": email, "password": password, "role": "USER"]
        request.httpBody = try? JSONEncoder().encode(body)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = "Network error: \(error.localizedDescription)"
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                    self?.errorMessage = "Registration failed."
                    return
                }
                
                // Auto login after register or ask user to login
                self?.login(email: email, password: password)
            }
        }.resume()
    }
    
    func logout() {
        isAuthenticated = false
        currentUser = nil
    }
}

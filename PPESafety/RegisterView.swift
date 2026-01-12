import SwiftUI

struct RegisterView: View {
    @StateObject var authManager: AuthenticationManager
    @Environment(\.presentationMode) var presentationMode
    
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 25) {
                Text("Create Account")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                
                VStack(spacing: 15) {
                    CustomTextField(placeholder: "Full Name", text: $name, icon: "person")
                    CustomTextField(placeholder: "Email", text: $email, icon: "envelope")
                    CustomSecureField(placeholder: "Password", text: $password, icon: "lock")
                    
                    Button(action: {
                        authManager.register(name: name, email: email, password: password)
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Sign Up")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding(.top, 10)
                }
                .padding()
                
                Spacer()
            }
            .padding()
        }
    }
}

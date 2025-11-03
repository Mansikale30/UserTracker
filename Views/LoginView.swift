


import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @ObservedObject var authVM: AuthViewModel

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Text("Login")
                    .font(.largeTitle.bold())
                    .padding(.bottom, 10)

                // Email Field
                TextField("Email", text: $email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .padding()
                    .background(Color.gray.opacity(0.12))
                    .cornerRadius(10)
                    .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 2)

                // Password Field
                HStack {
                    if showPassword {
                        TextField("Password", text: $password)
                            .textContentType(.password)
                    } else {
                        SecureField("Password", text: $password)
                    }
                    Button(action: { showPassword.toggle() }) {
                        Image(systemName: showPassword ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.12))
                .cornerRadius(10)
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 2)

                // Login Button
                Button(action: {
                    authVM.login(email: email, password: password)
                }) {
                    Text("Login")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

                // Error Message
                if !authVM.errorMessage.isEmpty {
                    Text(authVM.errorMessage)
                        .foregroundColor(.red)
                        .font(.subheadline)
                        .padding(.top, 4)
                }

                // Navigation to Register
                NavigationLink(
                    destination: RegisterView(authVM: authVM)
                ) {
                    Text("Don't have an account? Register here")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                        .padding(.top, 20)
                }

                Spacer(minLength: 10)
            }
            .padding(.horizontal, 24)
            .padding(.top, 40)
        }
    }
}

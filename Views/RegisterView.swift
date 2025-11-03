




import SwiftUI

struct RegisterView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showSuccess = false       // ✅ Success toast state
    @ObservedObject var authVM: AuthViewModel
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        ZStack {
            VStack(spacing: 24) {
                Text("Register")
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

                // ✅ Register Button
                Button(action: {
                    authVM.register(email: email, password: password) { success in
                        if success {
                            // Show success message & dismiss to Login
                            showSuccess = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                presentationMode.wrappedValue.dismiss()
                            }
                        }
                    }
                }) {
                    Text("Register")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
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

                // Back to Login Button
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Text("Already have an account? Login")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                        .padding(.top, 20)
                }

                Spacer(minLength: 10)
            }
            .padding(.horizontal, 24)
            .padding(.top, 40)

            // ✅ Success Toast
            if showSuccess {
                VStack {
                    Spacer()
                    Text("✅ Registration Successful!")
                        .font(.subheadline.bold())
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .background(Color.green.opacity(0.9))
                        .cornerRadius(12)
                        .foregroundColor(.white)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .animation(.easeInOut(duration: 0.3), value: showSuccess)
                        .padding(.bottom, 40)
                }
            }
        }
    }
}

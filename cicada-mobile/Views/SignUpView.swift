//
//  SignUpView.swift
//  cicada-mobile
//

import SwiftUI

struct SignUpView: View {
    @Environment(AuthManager.self) var authManager
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    var body: some View {
        ZStack {
            CicadaTheme.background.ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Create Account")
                    .font(CicadaTheme.largeTitle)
                    .foregroundColor(CicadaTheme.textPrimary)

                VStack(spacing: 16) {
                    TextField("Email", text: $email)
                        .font(CicadaTheme.body)
                        .textContentType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .padding()
                        .background(CicadaTheme.cardBackground)
                        .cornerRadius(10)
                        .foregroundColor(CicadaTheme.textPrimary)

                    SecureField("Password", text: $password)
                        .font(CicadaTheme.body)
                        .textContentType(.newPassword)
                        .padding()
                        .background(CicadaTheme.cardBackground)
                        .cornerRadius(10)
                        .foregroundColor(CicadaTheme.textPrimary)

                    SecureField("Confirm Password", text: $confirmPassword)
                        .font(CicadaTheme.body)
                        .textContentType(.newPassword)
                        .padding()
                        .background(CicadaTheme.cardBackground)
                        .cornerRadius(10)
                        .foregroundColor(CicadaTheme.textPrimary)
                }

                Button {
                    Task {
                            do { try await authManager.signInWithGoogle() }
                            catch { print("Google sign-in error:", error) }
                        }
                    
                } label: {
                    Text("Sign Up")
                        .font(CicadaTheme.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(CicadaTheme.accent)
                        .cornerRadius(12)
                }

                HStack {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(CicadaTheme.textSecondary.opacity(0.3))
                    Text("or")
                        .font(CicadaTheme.subheadline)
                        .foregroundColor(CicadaTheme.textSecondary)
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(CicadaTheme.textSecondary.opacity(0.3))
                }

                Button {
                    Task {
                            do { try await authManager.signInWithGoogle() }
                            catch { print("Google sign-in error:", error) }
                        }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "g.circle.fill")
                            .font(.title2)
                        Text("Continue with Google")
                            .font(CicadaTheme.headline)
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.white)
                    .cornerRadius(12)
                }

                NavigationLink(destination: SignInView()) {
                    Text("Already have an account? Sign In")
                        .font(CicadaTheme.subheadline)
                        .foregroundColor(CicadaTheme.accent)
                }
            }
            .padding(.horizontal, 32)
        }
    }
}

#Preview {
    NavigationStack {
        SignUpView()
            .environment(AuthManager())
    }
}

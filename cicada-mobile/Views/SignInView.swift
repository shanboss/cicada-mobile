//
//  SignInView.swift
//  cicada-mobile
//

import SwiftUI
import Supabase

struct SignInView: View {
    @Environment(AuthManager.self) var authManager
    @State private var email = ""
    @State private var session: Session?
    @State private var isLoading = false
    @State private var result: Result<Void,Error>?
    @State private var password = ""

    var body: some View {
        ZStack {
            CicadaTheme.background.ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("Welcome Back")
                    .font(CicadaTheme.largeTitle)
                    .foregroundColor(CicadaTheme.textPrimary)
                
                VStack(spacing: 16) {
                    TextField("Email", text: $email)
                        .font(CicadaTheme.body)
                        .textContentType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding()
                        .background(CicadaTheme.cardBackground)
                        .cornerRadius(10)
                        .foregroundColor(CicadaTheme.textPrimary)
                    
                    SecureField("Password", text: $password)
                        .font(CicadaTheme.body)
                        .textContentType(.password)
                        .padding()
                        .background(CicadaTheme.cardBackground)
                        .cornerRadius(10)
                        .foregroundColor(CicadaTheme.textPrimary)
                }
                
                Button {
                    signInButtonTapped()
                } label: {
                    Text("Sign In")
                        .font(CicadaTheme.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(CicadaTheme.accent)
                        .cornerRadius(12)
                }
                if isLoading{
                    ProgressView()
                }
                
                if let result{
                    Section{
                        switch result {
                        case .success:
                            Text("Check your inbox.").font(CicadaTheme.headline)
                        case .failure(let error):
                            Text(error.localizedDescription).foregroundStyle(.red).font(CicadaTheme.headline)
                        }
                    }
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
                .onOpenURL { url in
                    Task {
                        do {
                            let session = try await supabase.auth.session(from: url)
                            await MainActor.run {
                                self.session = session
                            }
                        } catch {
                            print(error)
                        }
                    }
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

                NavigationLink(destination: SignUpView()) {
                    Text("Don't have an account? Sign Up")
                        .font(CicadaTheme.subheadline)
                        .foregroundColor(CicadaTheme.accent)
                }
            }
            .padding(.horizontal, 32)
        }
    }
    
    func signInButtonTapped(){
        Task{
            isLoading = true
            defer {isLoading = false}
            
            do{
                try await supabase.auth.signInWithOTP(email:email, redirectTo: URL(string: "cicada://login-callback"))
                result = .success(())
                
            }
            catch{
                result = .failure(error)
            }
        }
    }
}


#Preview {
    NavigationStack {
        SignInView()
            .environment(AuthManager())
    }
}

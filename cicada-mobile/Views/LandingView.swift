//
//  LandingView.swift
//  cicada-mobile
//

import SwiftUI

struct LandingView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                CicadaTheme.background.ignoresSafeArea()

                VStack(spacing: 32) {
                    Spacer()

                    Text("CICADA")
                        .font(CicadaTheme.font(42))
                        .foregroundColor(CicadaTheme.textPrimary)

                    Text("Live events. Your way.")
                        .font(CicadaTheme.title3)
                        .foregroundColor(CicadaTheme.textSecondary)

                    Spacer()

                    VStack(spacing: 16) {
                        NavigationLink(destination: SignInView()) {
                            Text("Sign In")
                                .font(CicadaTheme.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(CicadaTheme.accent)
                                .cornerRadius(12)
                        }

                        NavigationLink(destination: SignUpView()) {
                            Text("Sign Up")
                                .font(CicadaTheme.headline)
                                .foregroundColor(CicadaTheme.accent)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(CicadaTheme.accent, lineWidth: 2)
                                )
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 48)
                }
            }
        }
    }
}

#Preview {
    LandingView()
        .environment(AuthManager())
}

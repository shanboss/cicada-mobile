//
//  AccountView.swift
//  cicada-mobile
//

import SwiftUI

struct AccountView: View {
    @Environment(AuthManager.self) var authManager

    var body: some View {
        NavigationStack {
            ZStack {
                CicadaTheme.background.ignoresSafeArea()

                VStack(spacing: 16) {
                    Image(systemName: "gearshape")
                        .font(.system(size: 48))
                        .foregroundColor(CicadaTheme.accent)

                    Text("Account")
                        .font(CicadaTheme.title2)
                        .foregroundColor(CicadaTheme.textPrimary)

                    Text("Manage your account settings.")
                        .font(CicadaTheme.body)
                        .foregroundColor(CicadaTheme.textSecondary)

                    Spacer().frame(height: 32)

                    Button {
                        Task{
                            await authManager.signOut()
                        }
                    } label: {
                        Text("Sign Out")
                            .font(CicadaTheme.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.8))
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 32)
                }
            }
            .navigationTitle("Account")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

#Preview {
    AccountView()
        .environment(AuthManager())
}

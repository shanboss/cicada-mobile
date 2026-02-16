import SwiftUI

struct RootView: View {
    @Environment(AuthManager.self) private var auth

    var body: some View {
        Group {
            if auth.isInitializing {
                SplashLoadingView()
            } else if auth.session != nil {
                MainTabView()
            } else {
                NavigationStack { SignInView() }
            }
        }
    }
}

private struct SplashLoadingView: View {
    var body: some View {
        ZStack {
            CicadaTheme.background.ignoresSafeArea()
            VStack(spacing: 16) {
                ProgressView()
                    .tint(CicadaTheme.accent)
                    .scaleEffect(1.2)
                Text("Loading…")
                    .font(CicadaTheme.subheadline)
                    .foregroundColor(CicadaTheme.textSecondary)
            }
        }
    }
}

#Preview {
    RootView()
        .environment(AuthManager())
}
